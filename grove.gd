extends Node3D

const Map = preload("res://game/chart.gd")
const Flight = preload("res://game/flight.gd")
var save_path = "user://bellwake.cfg"
const TIPS = ["Fire   •   Burst damage and splash","Water   •   Three slowing shots","Nature   •   Root foes and heal every fourth hit","Wind   •   Piercing gusts and a second jump"]
const PAD = 0
var kit = preload("res://game/atelier.gd").new()
var island = preload("res://game/isles.gd").new()
var camera = preload("res://game/camera.gd").new()
var spirit = preload("res://game/spirit.gd").new()
var battle = preload("res://game/battle.gd").new()
var sound = preload("res://game/audio.gd").new()
var hud = preload("res://game/hud.gd").new()
var player = Node3D.new()
var config = ConfigFile.new()
var mode = "title"
var slot = 0
var pad = false
var exists = false
var chapter = 0
var stage = 0
var opened = 0
var verse = 0
var quiet = false
var seeds = 0
var gems = []
var health = 5
var element = 0
var speed = Vector3.ZERO
var jump = 0.0
var double_jump = false
var dash = 0.0
var recovery = 0.0
var invincible = 0.0
var elapsed = 0.0
var title_time = 0.0
var message = ""
var message_time = 0.0
var hit_pause = 0.0
var lunge = Vector3.ZERO
var fading = 0.0
var last_save = 0.0
var save_failed = false
var melody = [0,1,2,3,0]
var played = 0
var use_buffer = false
var attack_buffer = false
var saved_end = false
var target = null
var sensitivity = 1.0

func _ready():
	get_tree().auto_accept_quit=false
	add_child(island)
	island.build(kit)
	add_child(camera)
	add_child(player)
	player.add_child(spirit)
	spirit.build(kit)
	add_child(sound)
	add_child(battle)
	battle.setup(self)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.setup(self)
	load_options()
	for i in 5:
		for j in 4:
			var pos = Map.CENTERS[i]+[Vector3(-7.3,1.92,4.8),Vector3(7.3,1.92,4.8),Vector3(-7.4,1,-3.6),Vector3(6.5,1,-7.6)][j]
			var gem = kit.node(self,pos)
			for side in [-1,1]:
				kit.part(gem,"needle",Vector3.UP*.148*side,Vector3(.46,.31,.46),"ffce51",1,Vector3(PI if side<0 else 0,0,0))
			kit.part(gem,"hoop",Vector3.ZERO,Vector3.ONE*.77,"ffdc68",0,Vector3(PI/2,0,0))
			gems.append([gem,pos])
	player.position = Map.landing(0)
	spirit.facing = Vector3(.38,0,.92)
	spirit.face = .38
	update_runes()
	title_camera()

func load_options():
	if config.load(save_path)!=OK: return
	exists = config.get_value("profile","started",false)
	saved_end = config.get_value("profile","finished",false)
	sound.mute(config.get_value("prefs","mute",false))
	sensitivity = config.get_value("prefs","sensitivity",1.0)

func save_game():
	config.set_value("profile","started",true)
	config.set_value("profile","chapter",chapter)
	config.set_value("profile","open",opened)
	config.set_value("profile","verse",verse)
	config.set_value("profile","clear",quiet)
	config.set_value("profile","seeds",seeds)
	config.set_value("profile","finished",saved_end)
	save_failed = config.save(save_path)!=OK
	if not save_failed:
		exists = true
		last_save = 1.4

func start(resume):
	battle.clear()
	mode = "play"
	slot = 0
	chapter = clampi(config.get_value("profile","chapter",0),0,4) if resume else 0
	stage = chapter
	opened = clampi(config.get_value("profile","open",0),chapter,chapter+1) if resume else 0
	verse = config.get_value("profile","verse",0) if resume else 0
	seeds = config.get_value("profile","seeds",0) if resume else 0
	quiet = config.get_value("profile","clear",false) if resume else false
	saved_end = config.get_value("profile","finished",false) if resume else false
	if chapter<4: verse = clampi(verse,0,Map.SCORES[chapter].size())
	respawn()
	save_game()

func respawn():
	battle.clear()
	stage = chapter
	player.position = Map.landing(chapter)
	health = max_hearts()
	jump = 0
	double_jump = false
	spirit.position.y = 0
	spirit.facing = Vector3.FORWARD
	spirit.face = PI
	spirit.hurt = 0
	speed = Vector3.ZERO
	camera.reset_view()
	camera.follow(.01,player.position,0,false,false,true)
	dash = 0
	recovery = 0
	invincible = 1.25
	attack_buffer = false
	use_buffer = false
	hit_pause = 0
	played = 0
	fading = .48
	for i in island.barriers.size():
		island.barriers[i].position.y = Map.CENTERS[i].y-(5 if i<opened else 0)
	for i in gems.size(): gems[i][0].visible = not has_seed(i)
	attune(mini(chapter,3),false)
	wake()
	shout(Map.STORY[chapter] if opened<=chapter else "The way is open.",3.4)

func wake():
	if not quiet: battle.wave(chapter)
	if sound.battle != (chapter==4 and not quiet):
		sound.play_song(chapter==4 and not quiet)
	update_runes()

func max_hearts():
	return 5+floori(seed_count()/5.0)

func has_seed(i):
	return (seeds & (1<<i)) != 0

func seed_count():
	var count = 0
	for i in gems.size():
		if has_seed(i): count+=1
	return count

func heal():
	if health<max_hearts():
		health+=1
		burst(player.position,Map.COLORS[2],10,1.6)

func shout(text,duration=1.8):
	message = text
	message_time = duration

func attune(next,announce=true):
	if next>chapter:
		shout(Map.ELEMENTS[next]+" awakens at "+Map.PLACES[next])
		return
	var change = element!=next
	element = next
	spirit.attune(element)
	if not announce: return
	if change:
		# Switching cannot skip the recovery of a previous cast.
		burst(player.position+Vector3.UP,Map.COLORS[element],17,1.94)
		battle.pulse(player.position+Vector3.UP*.15,Map.COLORS[element],2.25)
		sound.cue("shift",.88+.12*next,-10)
	shout(TIPS[element],1.6)

func cycle(dir):
	attune(posmod(element+dir,mini(chapter+1,4)))

func update_runes():
	target = null
	for rune in island.runes:
		var i = rune.stage
		var active = i==chapter and i==opened and verse<Map.SCORES[i].size() and Map.SCORES[i][verse][0]==rune.slot
		var done = i<opened
		for step in (verse if i==chapter else 0):
			if Map.SCORES[i][step][0]==rune.slot: done = true
		if active: target=rune
		rune.light.visible = done
		var tint = Map.GOLD if done else "41677d"
		if active: tint=Map.COLORS[needed()]
		rune.ring.material_override = kit.material(tint,1)
		rune.ring.scale = Vector3.ONE*(2.52 if active else 1.7)
		if i==2 and done: rune.object.scale = Vector3.ONE*1.47

func needed():
	if chapter==4: return melody[mini(played,melody.size()-1)]
	if verse>=Map.SCORES[chapter].size(): return 0
	return Map.SCORES[chapter][verse][1]

func close_enough():
	if chapter==4:
		return player.position.distance_to(Map.CENTERS[4]+Vector3.FORWARD*8)<3.6
	return target!=null and player.position.distance_to(target.pos)<2.8

func ring():
	if opened>chapter: return
	if chapter==4:
		if not quiet or not close_enough(): return
		if element!=needed():
			played = 0
			sound.cue("warn")
			shout("The echo broke. Start with Fire.")
			return
		island.bell.rotation.z = .3
		sound.cue("chime",[.75,.94,1.12,1.4,1.5][played])
		burst(player.position,Map.COLORS[element],26,3.6)
		played+=1
		if played==melody.size():
			saved_end = true
			opened = 5
			mode = "won"
			slot = 0
			sound.cue("win")
			save_game()
		return
	if not close_enough():
		shout("Stand beside the marked shrine")
		return
	if needed()!=element:
		shout("Switch to "+Map.ELEMENTS[needed()]+" first")
		return
	burst(target.pos+Vector3.UP,Map.COLORS[element],23,2.85)
	battle.pulse(target.pos+Vector3.UP*.35,Map.COLORS[element],4.3)
	sound.cue("chime",.9+verse*.15)
	verse+=1
	check_gate()
	update_runes()
	save_game()

func cleared():
	quiet = true
	heal()
	if chapter==4:
		sound.play_song(false)
		sound.cue("win",.75)
		shout("The bell is free. Play the five notes.",3.5)
	else: check_gate()
	save_game()

func check_gate():
	if verse<Map.SCORES[chapter].size(): return
	if not quiet:
		shout("Silence the remaining husks",2)
		return
	opened = chapter+1
	camera.shake = .12
	sound.cue("open")
	shout("Bridge open    •    "+Map.PLACES[opened],2.85)
	burst(Map.exit_point(chapter),Map.GOLD,46,4.8)

func explore():
	for i in mini(opened+1,5):
		if Map.flat(player.position-Map.CENTERS[i]).length()<Map.RADII[i]-.62:
			stage=i
			if stage>chapter:
				chapter = stage
				verse = 0
				quiet = false
				health = max_hearts()
				battle.clear()
				attune(mini(chapter,3))
				wake()
				save_game()
				shout((Map.ELEMENTS[chapter]+" awakened    •    "+Map.STORY[chapter]) if chapter<4 else Map.STORY[chapter],4.25)
			break
	for i in gems.size():
		var gem = gems[i][0]
		if not gem.visible: continue
		gem.position.y = gems[i][1].y+.094*sin(elapsed*2.25+i)
		gem.rotation.y = elapsed*1.66+i
		if gem.position.distance_to(player.position+Vector3.UP*(.82+spirit.position.y)) < .88:
			seeds |= 1<<i
			gem.hide()
			burst(gem.position,Map.GOLD,13,2.3)
			sound.cue("seed",1.0+seed_count()*.017,-10)
			heal()
			if seed_count()%5==0: shout("Five sunseeds   •   Maximum health increased")
			save_game()

func burst(p,tint,count,force):
	battle.burst(p,tint,count,force)

func hostile_shot(p,dir,boss):
	battle.bolt(p+Vector3.UP*.83,dir,-1,true,7.3 if boss else 5.7)

func hit_effect(p,damage,el,strong):
	burst(p,Map.COLORS[el],7,2.4)
	sound.cue("hit",randf_range(.9,1.25),-13)
	camera.shake = maxf(camera.shake,.036 if strong else .016)
	battle.numbers.append({"pos":p+Vector3(randf_range(-.35,.35),.62,0),"text":str(damage)+("!" if strong else ""),"life":.54,"strong":strong})
	if strong: hit_pause = .032

func hurt_player():
	if mode!="play" or invincible>0 or dash>0: return
	camera.shake = .154
	sound.cue("ouch")
	health-=1
	invincible = 1.4
	spirit.hurt = .31
	hit_pause = .066
	burst(player.position+Vector3.UP,"ff5344",10,1.8)
	if health<=0:
		slot = 0
		mode = "lost"
		sound.cue("fall")

func move_input():
	var x = int(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var z = int(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var stick = Vector2(Input.get_joy_axis(PAD,JOY_AXIS_LEFT_X),Input.get_joy_axis(PAD,JOY_AXIS_LEFT_Y))
	if stick.length()<.21: stick = Vector2.ZERO
	return Vector3(x+stick.x,0,z+stick.y).limit_length(1).rotated(Vector3.UP,camera.yaw)

func leap():
	if spirit.position.y<=.01 or (element==3 and not double_jump):
		double_jump = spirit.position.y>.01
		jump = 8.4
		sound.cue("jump",1.24 if double_jump else 1.0,-14)
		battle.pulse(player.position+Vector3.UP*(spirit.position.y+.14),Map.COLORS[element],1.56)

func dodge():
	if recovery>0: return
	var dir = move_input()
	lunge = (dir.normalized() if dir.length()>.1 else spirit.facing)*18
	dash = .19
	recovery = .79
	invincible = maxf(invincible,.32)
	sound.cue("dash",1.0,-10)

func travel(dt):
	dash -= dt
	recovery -= dt
	invincible -= dt
	var axis = int(Input.is_physical_key_pressed(KEY_E))-int(Input.is_physical_key_pressed(KEY_Q))
	var right = Vector2(Input.get_joy_axis(PAD,JOY_AXIS_RIGHT_X),Input.get_joy_axis(PAD,JOY_AXIS_RIGHT_Y))
	if right.length()<.2: right=Vector2.ZERO
	camera.adjust((axis+right.x)*dt*2.42*sensitivity,right.y*dt*sensitivity)
	if dash>0:
		speed = lunge
		battle.mote(player.position+Vector3.UP*randf_range(.1,1.45),Map.COLORS[element],Vector3.ZERO,.21,.27)
	else:
		speed = speed.limit_length(6.0).move_toward(move_input()*6,dt*47.5)
	player.position = Flight.resolve(player.position+speed*dt,opened,island.blocks)
	jump -= dt*23.5
	var air = spirit.position.y
	spirit.position.y = maxf(0,air+jump*dt)
	if spirit.position.y<=0:
		jump = 0
		if air>0:
			burst(player.position+Vector3.UP*.19,"ffe7b9",6,.84)
			sound.cue("foot",.74,-16)
	spirit.animate(dt,speed,spirit.position.y,1 if dash>0 else 0)
	if spirit.footfall and dash<=0:
		sound.cue("foot",randf_range(.9,1.21),-20)
	camera.follow(dt,player.position,spirit.position.y,dash>0,stage==4 and not quiet)

func title_camera():
	camera.fov=48
	camera.position = Vector3(1.38+.62*sin(title_time*.26),2.07+.15*sin(title_time*.39),11.34)
	camera.look_at(Vector3(-2.57,1.56,5.8))
	spirit.facing = Vector3(.47,0,.88)

func _physics_process(dt):
	hud.queue_redraw()
	if mode in ["play","title","won"]: island.wonders.tick(dt,player.position,saved_end)
	if mode=="title":
		title_time+=dt
		island.tick(dt,0)
		spirit.animate(dt,Vector3.ZERO,0,0)
		title_camera()
		return
	if mode=="won":
		island.tick(dt,opened)
		battle.animate(dt)
		return
	if mode!="play": return
	if hit_pause>0:
		hit_pause -= dt
		return
	elapsed+=dt
	message_time -= dt
	last_save -= dt
	fading = maxf(0,fading-dt)
	travel(dt)
	explore()
	island.tick(dt,opened)
	var held = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_physical_key_pressed(KEY_J) or Input.is_joy_button_pressed(PAD,JOY_BUTTON_X) or Input.get_joy_axis(PAD,JOY_AXIS_TRIGGER_RIGHT)>.5
	battle.tick(dt,(held or attack_buffer) and dash<=0)
	attack_buffer = false
	if use_buffer and mode=="play": ring()
	use_buffer = false

func menu_items():
	match mode:
		"title":
			if exists: return ["Continue","New journey","Controls"]
			return ["Begin journey","Controls"]
		"pause": return ["Resume","Controls","Return to checkpoint","New journey","Quit game"]
		"confirm": return ["Keep my journey","Start over"]
		"lost": return ["Retry checkpoint"]
		"won": return ["Explore the isles","New journey"]
		"help": return ["Back"]
	return []

var previous = "title"
var confirm_from = "title"
func activate(choice):
	sound.cue("shift",1.24,-13)
	slot = 0
	match choice:
		"Begin journey": start(false)
		"Continue": start(true)
		"New journey":
			confirm_from = mode
			mode = "confirm"
		"Start over": start(false)
		"Keep my journey": mode = confirm_from
		"Controls":
			previous = mode
			mode = "help"
		"Back": mode = previous
		"Return to checkpoint","Retry checkpoint":
			mode = "play"
			respawn()
		"Resume","Explore the isles":
			mode = "play"
			use_buffer = false
			attack_buffer = false
		"Quit game": leave()

func leave():
	set_physics_process(false)
	sound.stop_all()
	await get_tree().create_timer(.17).timeout
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree(): leave()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play":
		mode = "pause"
		slot = 0

func _unhandled_input(e):
	if e is InputEventJoypadMotion:
		if absf(e.axis_value)>.4: pad=true
		return
	if e is InputEventMouseMotion:
		if e.relative.length_squared()>1: pad=false
		if mode=="play":
			if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
				camera.adjust(e.relative.x*.005*sensitivity,e.relative.y*.004*sensitivity)
		else:
			var index = hud.button_at(e.position)
			if index>=0: slot=index
		return
	if not e is InputEventKey and not e is InputEventMouseButton and not e is InputEventJoypadButton: return
	if not e.pressed or (e is InputEventKey and e.echo): return
	pad=e is InputEventJoypadButton
	var key = e.physical_keycode if e is InputEventKey else -1
	var button = e.button_index if pad else -1
	var mouse = e.button_index if e is InputEventMouseButton else -1
	if key==KEY_M:
		sound.mute(not sound.muted)
		config.set_value("prefs","mute",sound.muted)
		config.save(save_path)
		return
	if key==KEY_F11:
		get_window().mode = Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		return
	var escape = key==KEY_ESCAPE or button==JOY_BUTTON_START
	if mode!="play":
		var choices = menu_items()
		if escape or button==JOY_BUTTON_B:
			if mode=="pause": activate("Resume")
			elif mode=="help": activate("Back")
			elif mode=="confirm": activate("Keep my journey")
			return
		if key in [KEY_DOWN,KEY_S] or button==JOY_BUTTON_DPAD_DOWN: slot = (slot+1)%choices.size()
		if key in [KEY_UP,KEY_W] or button==JOY_BUTTON_DPAD_UP: slot = posmod(slot-1,choices.size())
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or button==JOY_BUTTON_A: activate(choices[slot])
		if mouse==MOUSE_BUTTON_LEFT:
			var index = hud.button_at(e.position)
			if index>=0 and index<choices.size(): activate(choices[index])
		return
	if escape:
		mode="pause"
		slot=0
		return
	if key in [KEY_1,KEY_2,KEY_3,KEY_4]: attune(key-KEY_1)
	if key==KEY_SPACE or button==JOY_BUTTON_A: leap()
	if key==KEY_SHIFT or button==JOY_BUTTON_B: dodge()
	if key==KEY_C or button==JOY_BUTTON_RIGHT_STICK: camera.reset_view()
	if key==KEY_F or button==JOY_BUTTON_Y: use_buffer=true
	if key==KEY_J or mouse==MOUSE_BUTTON_LEFT or button==JOY_BUTTON_X: attack_buffer=true
	if button==JOY_BUTTON_LEFT_SHOULDER: cycle(-1)
	if button==JOY_BUTTON_RIGHT_SHOULDER or key==KEY_TAB: cycle(1)
	if mouse in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		camera.reach=clampf(camera.reach+(-.56 if mouse==MOUSE_BUTTON_WHEEL_UP else .56),5.45,10.65)
