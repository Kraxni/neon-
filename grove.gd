extends Node3D

const Map = preload("res://game/chart.gd")
const Flight = preload("res://game/flight.gd")
const Keys = preload("res://game/keys.gd")
var save_path = "user://bellwake.cfg"
const TIPS = ["Fire   •   Burst damage and splash","Water   •   Three slowing shots","Nature   •   Root foes and heal every fourth hit","Wind   •   Piercing gusts and a second jump"]
# The first player's controller.
var port = 0
var effects = preload("res://game/effects.gd").new()
var kit = preload("res://game/atelier.gd").new()
var island = preload("res://game/isles.gd").new()
var camera = preload("res://game/camera.gd").new()
var spirit = preload("res://game/spirit.gd").new()
var battle = preload("res://game/battle.gd").new()
var flair = preload("res://game/flair.gd").new()
var sound = preload("res://game/orchestra.gd").new()
var hud = preload("res://game/hud.gd").new()
var player = Node3D.new()
var config = ConfigFile.new()
var options = preload("res://game/options.gd").new()
var mode = "title"
var slot = 0
var pad = false
var exists = false
var chapter = 0
var stage = 0
var opened = 0
var verse = 0
var quiet = false
var guarding = false
var seeds = 0
var gifts = 0
var loom = preload("res://game/loom.gd").new()
var mastery = preload("res://game/mastery.gd").new()
var garden = preload("res://game/garden.gd").new()
var archive = preload("res://game/archive.gd").new()
var hollow = preload("res://game/hollow.gd").new()
var blade = preload("res://game/blade.gd").new()
var saga = preload("res://game/saga.gd").new()
var rehearsal = preload("res://game/rehearsal.gd").new()
var gems = []
var health = 5
var element = 0
var speed = Vector3.ZERO
var jump_buffer = 0.0
var short_hop = false
var jump = 0.0
var double_jump = false
const DASH_DURATION = .19
var dash_buffer = 0.0
# One dodge between landings. A rebound off somebody's head gives it back.
var air_spent = false
# In the story the mouse turns the lens by itself and its buttons fight.
var free_look = true
var flick = 0.0
var recovery_length = .79
var dodge_origin = Vector3.ZERO
var dodge_air = 0.0
var perfect_window = 0.0
var queued_cast = 0.0
var dash = 0.0
var recovery = 0.0
var invincible = 0.0
# Being knocked back, and how many rolls came without a breath in between.
var reel = 0.0
var puffs = 0
var puff_time = 0.0
var elapsed = 0.0
var title_time = 0.0
var message = ""
var message_time = 0.0
var hit_pause = 0.0
var lunge = Vector3.ZERO
var fading = 0.0
# How much of it is left when the picture begins to show.
const DARK = .56
var last_thud = 0.0
var last_save = 0.0
var save_failed = false
var melody = [0,1,2,3,0]
var played = 0
var use_buffer = false
var attack_buffer = false
var saved_end = false
var target = null
var sensitivity = 1.0
var invert_y = false
var impact_pause = true
var low = OS.has_feature("web")

func _ready():
	get_tree().auto_accept_quit=false
	add_child(island)
	island.build(kit)
	loom.build(island)
	camera.obstacles = island.blocks
	add_child(camera)
	add_child(player)
	player.add_child(spirit)
	spirit.build(kit)
	add_child(garden)
	garden.build(self)
	garden.reset(0)
	add_child(hollow)
	hollow.build(self)
	add_child(archive)
	archive.build(self)
	add_child(sound)
	add_child(battle)
	battle.setup(self)
	add_child(flair)
	flair.setup(self)
	add_child(blade)
	blade.setup(self)
	add_child(saga)
	add_child(rehearsal)
	rehearsal.setup(self)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.setup(self)
	options.game = self
	load_options()
	for i in 5:
		for j in 4:
			var pos = Map.CENTERS[i]+[Vector3(-7.3,1.92,4.8),Vector3(7.3,1.92,4.8),Vector3(-7.4,1,-3.6),Vector3(6.5,1,-7.6)][j]
			pos = Map.on_land(i,pos)
			var gem = kit.node(self,pos)
			for side in [-1,1]:
				kit.part(gem,"needle",Vector3.UP*.148*side,Vector3(.46,.31,.46),"ffce51",1,Vector3(PI if side<0 else 0.0,0,0))
			kit.part(gem,"hoop",Vector3.ZERO,Vector3.ONE*.77,"ffdc68",0,Vector3(PI/2,0,0))
			gems.append([gem,pos])
	add_child(effects)
	effects.setup(self)
	saga.setup(self)
	player.position = Map.landing(0)
	update_runes()
	saga.foyer.open()
	rehearsal.effects()

func load_options():
	config.load(save_path)
	exists = config.get_value("profile","started",false)
	saved_end = config.get_value("profile","finished",false)
	options.restore()

func change_setting(index,direction=1): options.change(index,direction)

func save_game():
	if saga.active:
		saga.save()
		return
	config.set_value("profile","started",true)
	config.set_value("profile","chapter",chapter)
	config.set_value("profile","open",opened)
	config.set_value("profile","verse",verse)
	config.set_value("profile","clear",quiet)
	config.set_value("profile","guard",guarding)
	config.set_value("profile","seeds",seeds)
	config.set_value("profile","gifts",gifts)
	config.set_value("profile","garden",garden.tier)
	hollow.save_profile()
	archive.save_profile()
	config.set_value("profile","branches",mastery.branches)
	config.set_value("profile","dye",mastery.dye)
	config.set_value("profile","forge_arts",mastery.arts)
	config.set_value("profile","show_opal",mastery.show_opal)
	config.set_value("profile","finished",saved_end)
	save_failed = config.save(save_path)!=OK
	if not save_failed:
		exists = true
		last_save = 1.4

func start(resume):
	saga.foyer.shut()
	battle.clear()
	mode = "play"
	slot = 0
	chapter = clampi(config.get_value("profile","chapter",0),0,4) if resume else 0
	stage = chapter
	opened = clampi(config.get_value("profile","open",0),chapter,chapter+1) if resume else 0
	verse = config.get_value("profile","verse",0) if resume else 0
	seeds = config.get_value("profile","seeds",0) if resume else 0
	gifts = config.get_value("profile","gifts",0) if resume else 0
	garden.reset(config.get_value("profile","garden",0) if resume else 0)
	hollow.load_profile(resume)
	archive.load_profile(resume)
	mastery.load_profile(self,resume)
	for i in 3: loom.towers[i][1].material_override=kit.material(Map.GOLD if gifts&(2<<i) else "6bffff",1)
	quiet = config.get_value("profile","clear",false) if resume else false
	guarding = config.get_value("profile","guard",false) if resume else false
	saved_end = config.get_value("profile","finished",false) if resume else false
	if chapter<4: verse = clampi(verse,0,Map.SCORES[chapter].size())
	respawn()
	save_game()

# Stand still at p with every motion, input buffer and pose cleared.
func reset_hero(p):
	blade.reset()
	player.position = p
	spirit.position.y = 0
	spirit.facing = Vector3.FORWARD
	spirit.face = PI
	spirit.hurt = 0
	spirit.reset_pose()
	speed = Vector3.ZERO
	jump = 0
	jump_buffer = 0.0
	short_hop = false
	double_jump = false
	dash = 0
	dash_buffer = 0.0
	recovery = 0
	perfect_window = 0.0
	reel = 0.0
	puffs = 0
	puff_time = 0.0
	queued_cast = 0.0
	attack_buffer = false
	use_buffer = false
	hit_pause = 0
	player.reset_physics_interpolation()
	spirit.reset_physics_interpolation()

func underfoot():
	return saga.surface() if saga.active else sound.surface(stage,player.position)

func respawn():
	if saga.active:
		saga.respawn()
		return
	effects.reset()
	island.wonders.ray.scale=Vector3.ONE
	loom.id=-1
	battle.surge=0
	battle.clear()
	stage = chapter
	garden.reset(garden.tier)
	hollow.reset()
	archive.surface()
	reset_hero(Map.landing(chapter))
	health = max_hearts()
	camera.reset_view()
	camera.follow(.01,player.position,0,false,false,true)
	invincible = 1.25
	played = 0
	fading = .48
	island.crossings.snap(opened)
	for i in gems.size(): gems[i][0].visible = not has_seed(i)
	attune(mini(chapter,3),false)
	wake()
	camera.reset_physics_interpolation()
	if not guarding: shout(Map.STORY[chapter] if opened<=chapter else "The way is open.",3.4)

func wake():
	if guarding and chapter in [1,2,3]: battle.guard(chapter)
	elif not quiet: battle.wave(chapter)
	if sound.battle != (chapter==4 and not quiet):
		sound.play_song(chapter==4 and not quiet)
	update_runes()

func max_hearts():
	if saga.active: return saga.max_hearts()
	return 5+floori(seed_count()/5.0)+options.terms().hearts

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
	# Only the first player is told about schools; the other has a badge.
	var second = saga.duo.side==1
	if announce and saga.outing and saga.outing.locked(next):
		sound.cue("warn",1.5,-16)
		return
	if next>chapter and second: return
	if next>chapter:
		shout(Map.ELEMENTS[next]+" returns in a later hour" if saga.active else Map.ELEMENTS[next]+" awakens at "+Map.PLACES[next])
		return
	var change = element!=next
	element = next
	spirit.attune(element)
	if change and announce: blade.swapped()
	if not announce: return
	if change:
		# Switching cannot skip the recovery of a previous cast.
		burst(player.position+Vector3.UP,Map.COLORS[element],17,1.94)
		battle.pulse(player.position+Vector3.UP*.15,Map.COLORS[element],2.25)
		sound.cue("shift",.88+.12*next,-10)
	if second: return
	if saga.active: saga.claim(element)
	if saga.active: shout(Map.ELEMENTS[element]+"    •    "+blade.Arsenal.NAMES[element],1.3)
	else: shout(TIPS[element],1.6)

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
		if i==2: rune.object.scale = Vector3.ONE*(1.47 if done else 1.0)
		rune.lowered = guarding and i==chapter

func needed():
	if chapter==4: return melody[mini(played,melody.size()-1)]
	if verse>=Map.SCORES[chapter].size(): return 0
	return Map.SCORES[chapter][verse][1]

func close_enough():
	if chapter==4:
		return player.position.distance_to(Map.CENTERS[4]+Vector3.FORWARD*8)<3.6
	return target!=null and player.position.distance_to(target.pos)<2.8

func ring():
	if saga.active:
		saga.interact()
		return
	if archive.interact() or hollow.interact() or garden.interact(): return
	if loom.id>0:
		loom.begin(loom.id)
		mode="loom"
		return
	if opened>chapter: return
	if chapter==4:
		if not quiet or not close_enough(): return
		if element!=needed():
			played = 0
			sound.cue("warn")
			shout("The echo broke. Start with Fire.")
			return
		spirit.chime_time = .68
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
	spirit.chime_time = .68
	effects.chime(target.pos+Vector3.UP*1.97,Map.COLORS[element])
	burst(target.pos+Vector3.UP,Map.COLORS[element],23,2.85)
	battle.pulse(target.pos+Vector3.UP*.35,Map.COLORS[element],4.3)
	sound.cue("chime",.9+verse*.15)
	verse+=1
	check_gate()
	update_runes()
	save_game()

func cleared():
	if saga.active:
		saga.wave_done()
		return
	quiet = true
	heal()
	if chapter==4:
		sound.play_song(false)
		sound.cue("win",.75)
		shout("The bell is free. Play the five notes.",3.5)
	else: check_gate()
	update_runes()
	save_game()

func check_gate():
	if verse<Map.SCORES[chapter].size(): return
	if not quiet:
		shout("Silence the remaining husks",2)
		return
	if chapter>0 and not guarding:
		guarding = true
		quiet = false
		battle.guard(chapter)
		return
	guarding = false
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

func hit_effect(p,damage,el,strong,victim=0):
	burst(p,Map.COLORS[el],7,2.4)
	# One thud is enough for a blow that catches four of them.
	if elapsed-last_thud>.05 or elapsed<last_thud:
		last_thud = elapsed
		sound.cue_at("hit_"+sound.TOOLS[clampi(el,0,3)],p,randf_range(.94,1.08)*(1.0 if strong else .9),-13)
	camera.shake = maxf(camera.shake,.036 if strong else .016)
	# Combine closely spaced streams of one Water cast into one readable value.
	var combined = false
	if el==1 or saga.active:
		for label in battle.numbers:
			if label.get("victim",-1)!=victim or label.life<(.24 if saga.active else .423) or (label.get("school",-1)!=1 and not saga.active): continue
			if saga.active: label.life = .54
			label.amount += int(damage)
			label.text = str(label.amount)+("!" if strong and not saga.active else "")
			combined = true
			break
	if not combined:
		battle.numbers.append({"pos":p+Vector3(randf_range(-.35,.35),.62,0),"text":str(int(damage))+("!" if strong and not saga.active else ""),"life":.54,"strong":strong,"victim":victim,"amount":int(damage),"school":el})
	if strong:
		hit_pause = maxf(hit_pause,.032)
		options.shake(.32,.12,.09)

# Whoever is in the way is hit, one player or two.
func test_hit(center,radius,height=INF,ring_radius=0.0,source=null):
	return saga.duo.all(contact.bind(center,radius,height,ring_radius,source))

# The same for a blow along the floor that a jump clears.
func test_low(top,center,radius,height=INF,ring_radius=0.0,source=null):
	return saga.duo.all(func(): return absf(spirit.position.y)<top and contact(center,radius,height,ring_radius,source))

# Check the vacated hitbox too, so a sidestep can earn a counter.
func contact(center,radius,height,ring_radius,source):
	var delta = player.position-center
	var inside = absf(Map.flat(delta).length()-ring_radius)<radius and absf(delta.y)<height
	var old = dodge_origin-center
	var previous_contact = absf(Map.flat(old).length()-ring_radius)<radius and absf(old.y)<height
	return test_zone(inside,previous_contact,source)

func test_zone(inside,previous_contact,source=null):
	if inside and mode=="play" and blade.parry(source): return true
	if perfect_window>0 and mode=="play" and (inside or previous_contact):
		perfect_window = 0.0
		battle.opportunity(source)
		hit_pause = .055
		sound.cue("slip",1.0,-8)
		battle.pulse(dodge_origin+Vector3.UP*.25,Map.GOLD,3.8)
		burst(player.position+Vector3.UP,Map.GOLD,16,2.7)
		return true
	if inside: hurt_player(Map.flat(source.position-player.position) if is_instance_valid(source) else Vector3.ZERO,source)
	return inside

func hurt_player(from=Vector3.ZERO,source=null):
	if mode!="play" or invincible>0 or (dash>0 and puffs<2): return
	if saga.active and saga.company.shields(from,source): return
	var story = saga.active and saga.arena!=null
	var heavy = story and is_instance_valid(source) and source.has_method("heavy_blow") and source.heavy_blow()
	var lost = options.terms().heavy if heavy else 1
	camera.shake = .22 if heavy else .154
	battle.brawl.hurt()
	sound.cue("hurt",.8 if heavy else 1.0,-3 if heavy else -5)
	sound.cue("ouch",1.0,-13)
	lost = mini(lost,health)
	health -= lost
	invincible = options.terms().mercy+(0.0 if saga.active else .4)
	options.shake(.8 if heavy else .5,.9,.28)
	spirit.hurt = .31
	spirit.acting.wound(spirit,from)
	hit_pause = (.17 if heavy else .11) if saga.active else .066
	saga.bruise(lost)
	burst(player.position+Vector3.UP,"ff5344",18 if heavy else 10,2.6 if heavy else 1.8)
	if story:
		# A blow that lands also ends whatever the hero was in the middle of.
		shove(-from.normalized() if from.length()>.05 else -spirit.facing,12.5 if heavy else 8.5,.40 if heavy else .26)
		blade.step = -1
		blade.buffered = 0
		blade.chain = 0
		battle.cancel_charge()
		flair.sparks(player.position+Vector3.UP,-from.normalized()+Vector3.UP*.4,14 if heavy else 8,"ff8a6a",9,1.0)
		if heavy: flair.wave(player.position,"ff6a5a",3.6,.34)
	if health<=0 and saga.outing and saga.outing.relight(): return
	if health<=0 and not saga.duo.falls():
		slot = 0
		mode = "lost"
		sound.cue("fall")

# Sent backwards, feet dragging. Nothing else can be done until it is over.
func shove(dir,force,seconds=.2):
	speed = Map.flat(dir)*force
	reel = seconds
	dash = 0

func move_input():
	var duo = saga.duo
	# The arrow keys belong to a second player on the same keyboard.
	var arrows = not duo.on or duo.device>=0
	var x = int(Keys.down(KEY_D) or arrows and Input.is_key_pressed(KEY_RIGHT))-int(Keys.down(KEY_A) or arrows and Input.is_key_pressed(KEY_LEFT))
	var z = int(Keys.down(KEY_S) or arrows and Input.is_key_pressed(KEY_DOWN))-int(Keys.down(KEY_W) or arrows and Input.is_key_pressed(KEY_UP))
	var stick = Vector2(Input.get_joy_axis(port,JOY_AXIS_LEFT_X),Input.get_joy_axis(port,JOY_AXIS_LEFT_Y))
	if duo.side==1:
		stick = duo.stick()
		x = duo.arrows().x
		z = duo.arrows().y
	stick = stick.normalized()*clampf((stick.length()-.18)/.82,0,1)
	return Vector3(x+stick.x,0,z+stick.y).limit_length(1).rotated(Vector3.UP,saga.bearing() if saga.active else camera.yaw)

func leap():
	jump_buffer = .145
	short_hop = false
	try_jump()

func try_jump():
	var ready = saga.coyote>0 if saga.active else spirit.position.y<=.01
	if blade.plunging: return
	if blade.hoist():
		ready = true
		saga.coyote = 1
	if ready or ((element==3 or saga.owns("sky")) and not double_jump):
		double_jump = not ready
		if saga.active:
			if ready and saga.duo.side==0: saga.world.tricks.turn()
			saga.airborne()
		jump_buffer = 0.0
		jump = 4.9 if short_hop else 8.4
		spirit.launch(double_jump)
		sound.cue("jump",1.24 if double_jump else 1.0,-14)
		if double_jump:
			flair.add(flair.RING,player.position+Vector3.UP*(spirit.position.y+.3),flair.PALE[element],.45,.3,Vector3.DOWN*1.5,2.6,1)
			flair.school(player.position+Vector3.UP*(spirit.position.y+.2),element,Vector3.DOWN,.9)
		else: flair.puff(player.position,6,2.0,"f6eadc",.30)

func dodge():
	if reel>0:
		dash_buffer = maxf(dash_buffer,.25)
		return
	if recovery>0 or (saga.active and air_spent and not saga.grounded()):
		if recovery<=(.24 if saga.active else .105): dash_buffer = .25 if saga.active else .11
		return
	dash_buffer = 0.0
	battle.cancel_charge()
	if blade.plunging: return
	blade.step = -1
	var dir = move_input()
	lunge = (dir.normalized() if dir.length()>.1 else spirit.facing)*17.0
	dodge_origin = player.position
	dodge_air = spirit.position.y
	perfect_window = .135
	dash = DASH_DURATION
	recovery = ((.36 if gifts&4 else .46) if saga.active else (.54 if gifts&4 else .79))*(1-.16*saga.gift("boots"))
	air_spent = saga.active and not saga.grounded()
	if element==3 and spirit.position.y>.1 and mastery.equipped(self,3)==0: recovery *= .5
	recovery_length = recovery
	# The third roll in a row is only a roll.
	puffs = puffs+1 if saga.active and saga.arena and puff_time>0 else 0
	puff_time = 1.05
	var tired = mini(puffs,2)
	lunge *= [1.0,.92,.78][tired]
	perfect_window = [.135,.10,0.0][tired]*(1+.3*saga.gift("blink"))
	invincible = maxf(invincible,[.32,.22,.08][tired])
	if puffs==2: battle.numbers.append({"pos":player.position+Vector3.UP*2.4,"text":"Out of breath","life":.7,"strong":false})
	sound.cue("dash",[1.0,.92,.8][tired],-10)
	spirit.dart()
	flair.puff(player.position-lunge.normalized()*.2,6,2.6,"f6eadc",.34)
	for i in 7: flair.add(flair.LINE,player.position+Vector3(randf_range(-.5,.5),randf_range(.2,1.7),randf_range(-.5,.5)),flair.PALE[element],.032,.22,-lunge*randf_range(.2,.5),.4,1.5,0,11)

# Integral of a decelerating smoothstep. Even a partial final tick travels
# exactly its share of the dodge, regardless of the simulation step.
func dash_distance(t):
	var u = clampf(t/DASH_DURATION,0,1)
	return DASH_DURATION*(1.4*u-.82*u*u*u*(1.0-.5*u))

func travel(dt):
	# The lens and any ride belong to the first player.
	var second = saga.duo.side==1
	if not second and (hollow.ride(dt) or saga.ride(dt)): return
	recovery = maxf(0,recovery-dt)
	if dash_buffer>0 and recovery<=0 and not (saga.active and air_spent and not saga.grounded()): dodge()
	dash_buffer = maxf(0,dash_buffer-dt)
	perfect_window = maxf(0,perfect_window-dt)
	reel = maxf(0,reel-dt)
	puff_time = maxf(0,puff_time-dt)
	var dash_before = dash
	dash = maxf(0,dash-dt)
	invincible -= dt
	var axis = 0 if second else int(Keys.down(KEY_E))-int(Keys.down(KEY_Q))
	var right = Vector2(Input.get_joy_axis(port,JOY_AXIS_RIGHT_X),Input.get_joy_axis(port,JOY_AXIS_RIGHT_Y))
	if second: right = Vector2(saga.duo.axis(JOY_AXIS_RIGHT_X),0)
	right = right.normalized()*smoothstep(.17,1.0,right.length())
	if axis!=0: battle.locked = null
	right.x = battle.camera_axis(right.x)
	var displacement = Vector3.ZERO
	if not second: camera.adjust((axis+right.x)*dt*2.42*sensitivity,right.y*dt*sensitivity*(-1 if invert_y else 1))
	if dash_before>0:
		var start_time = DASH_DURATION-dash_before
		speed = lunge*((dash_distance(start_time+dt)-dash_distance(start_time))/dt)
		displacement = speed*dt
		if int(dash_before*20)!=int(dash*20): flair.echo(Map.COLORS[element],.62,.24)
	else:
		var sprint = saga.duo.running() if second else Keys.down(KEY_K) or Input.get_joy_axis(port,JOY_AXIS_TRIGGER_LEFT)>.5
		var pace = 2.55 if Keys.down(KEY_CTRL) and not second else (8.55 if sprint else 6.0)*(1+.07*saga.gift("boots"))
		var desired = move_input()*pace*blade.pace()*(saga.spills.drag() if saga.active else 1.0)
		if reel<=0: speed = speed.limit_length(8.55*(1+.07*saga.gift("boots")))
		if reel>0: desired = Vector3.ZERO
		var rate = lerpf(56.0,38.0,smoothstep(0,8.55,speed.length()))
		if speed.dot(desired)<0: rate = 82.0
		if desired.is_zero_approx(): rate = 61.0
		elif spirit.position.y>.1: rate *= .87
		if reel>0: rate = 30.0
		var prior_speed = speed
		var ramp = minf(dt,prior_speed.distance_to(desired)/rate)
		speed = speed.move_toward(desired,rate*dt)
		if speed.distance_to(desired)<.06: speed = desired
		displacement = (prior_speed+speed)*(.5*ramp)+speed*(dt-ramp)+blade.glide()*dt+saga.draught*dt
	var from = player.position
	if saga.active: player.position = saga.move(displacement)
	elif archive.inside: player.position = archive.resolve(player.position+displacement)
	else: player.position = Flight.resolve(player.position+displacement,island.crossings.passable(opened,player.position),island.blocks,hollow.progress)
	# Keep the tangential component when the walkable boundary blocks motion.
	var blocked = Map.flat(displacement-(player.position-from)) if not saga.active else Vector3.ZERO
	if blocked.length_squared()>.00000001 and blocked.dot(speed)>0:
		speed -= speed.project(blocked)
	if dash_before>0 and dash<=0:
		speed = speed.limit_length(2.0 if move_input().is_zero_approx() else 6.0)
	if jump_buffer>0:
		try_jump()
		jump_buffer = maxf(0,jump_buffer-dt)
	if saga.active: saga.fall(dt)
	else:
		var air = spirit.position.y
		spirit.position.y = maxf(0,air+(jump-11.75*dt)*dt)
		jump -= dt*23.5
		if spirit.position.y<=0:
			jump = 0
			blade.land()
			if air>0:
				burst(player.position+Vector3.UP*.19,"ffe7b9",6,.84)
				sound.step(underfoot(),true,speed.length())
	var gap = battle.lock_vector()
	var friend = hollow.W.BRIN if hollow.inside else garden.C
	if archive.inside: friend = archive.T.CENTER+archive.T.GUIDE
	spirit.watch(friend-player.position if gap.is_zero_approx() else gap)
	spirit.animate(dt,speed,saga.height() if saga.active else spirit.position.y,clampf(dash/DASH_DURATION,0,1),Vector3.ZERO if blade.busy() else gap)
	blade.pose(dt)
	if spirit.footfall and dash<=0:
		if Map.wet_feet(stage,player.position):
			var waterline = player.position+Vector3.UP*(.15 if stage==0 else .07)
			battle.pulse(waterline,"b0ffff",1.45)
			burst(waterline,"a9edf6",5,.93)
		sound.step(underfoot(),false,speed.length())
	if second: return
	camera.helpful = saga.active
	if saga.duo.on: saga.duo.film(dt,saga.boss!=null,gap)
	else: camera.follow(dt,player.position,spirit.position.y,dash>0,saga.boss!=null if saga.active else stage==4 and not quiet,false,speed,gap)

func finale_camera(dt):
	var t = effects.win_clock
	var c = Map.CENTERS[4]
	camera.position = c+Vector3(0,11.8,17)
	camera.fov = 58
	camera.look_at(c+Vector3(-5,8,0))
	var ray=island.wonders.ray
	ray.position=c+Vector3(2.6+sin(t*.6),10.2+cos(t*1.36)*.54,6+sin(t*.74))
	ray.rotation=Vector3(.084*cos(t),-.65+sin(t*.85)*.26,.29*sin(t))
	ray.scale=Vector3.ONE*.81
	if int(t*22)!=int((t-dt)*22):
		var q=ray.position+Vector3(randf_range(-3,3),0,-1)
		battle.mote(q,Map.GOLD,Vector3(1.5,.33,-1.5),.17,1.6)

# The pointer belongs to the story while it plays, and to the menus otherwise.
func own_mouse():
	return saga.active and free_look and mode=="play"

func hold_mouse():
	var want = Input.MOUSE_MODE_CAPTURED if own_mouse() or mode=="photo" else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode!=want: Input.mouse_mode = want

func _physics_process(dt):
	hold_mouse()
	flick = move_toward(flick,0,dt*420)
	hud.queue_redraw()
	if rehearsal.busy():
		fading = DARK
		return
	fading = maxf(0,fading-dt)
	if mode=="coats": saga.fitting(dt)
	if mode=="album": saga.board.album.tick(dt)
	if mode=="photo": saga.darkroom.tick(dt)
	if mode=="lost":
		spirit.defeat(dt)
		if saga.outing: saga.outing.mourn(dt)
		return
	if saga.foyer.showing():
		title_time += dt
		effects.tick(dt)
		saga.foyer.tick(dt)
		return
	if mode in ["play","won"]:
		RenderingServer.global_shader_parameter_set("spirit_pos",player.position+Vector3.UP*spirit.position.y)
		effects.tick(dt)
		if not saga.active and not archive.inside: island.wonders.tick(dt,player.position,saved_end)
	if mode=="won":
		finale_camera(dt)
		island.tick(dt,opened)
		battle.animate(dt)
		return
	if mode=="read":
		saga.read_tick(dt)
		return
	if mode!="play": return
	if not impact_pause: hit_pause = 0
	if hit_pause>0:
		hit_pause -= dt
		flair.shiver(dt)
		return
	elapsed+=dt
	message_time -= dt
	last_save -= dt
	if saga.active:
		saga.world.tick(dt)
		if saga.duo.down(0):
			saga.duo.slump(dt)
			saga.duo.film(dt,saga.boss!=null,Vector3.ZERO)
		else: travel(dt)
		saga.tick(dt)
		if mode!="play": return
	else: travel(dt)
	if not saga.active and not archive.inside:
		explore()
		loom.tick(self)
		garden.tick(dt)
		hollow.tick(dt)
		island.tick(dt,opened)
	if not saga.active: archive.tick(dt)
	blade.tick(dt)
	if saga.duo.on:
		saga.duo.tick(dt)
		if mode!="play": return
	var held = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT if own_mouse() else MOUSE_BUTTON_LEFT) and not (saga.active and not free_look) or Keys.down(KEY_J) or Input.get_joy_axis(port,JOY_AXIS_TRIGGER_RIGHT)>.5
	if saga.duo.down(0): held = false
	queued_cast = .22 if attack_buffer else maxf(0,queued_cast-dt)
	battle.tick(dt,(held or queued_cast>0) and dash<=0 and hollow.riding==0 and saga.flight==null and not blade.busy())
	attack_buffer = false
	if use_buffer and mode=="play": ring()
	use_buffer = false

func menu_items():
	match mode:
		"title":
			return (["Continue story","The days"] if saga.exists() else ["New story"]+(["The days"] if saga.shelved() else []))+["Settings","Controls","Bonus: the first journey","Quit game"]
		"bonus": return (["Continue","New journey"] if exists else ["Begin journey"])+["Field notes","Back to title"]
		"pause":
			if saga.active:
				if saga.outing: return ["Resume","What you have met","Take a picture","Controls","Settings","Start again","Back to the tallies","Save and return to title","Quit game"]
				var list = ["Resume","What you have met","Take a picture","Controls","Settings","Return to lantern"]
				if saga.level>=0: list.append("Back to the landing")
				list.insert(1,"What you have found")
				if not saga.company.friends().is_empty(): list.insert(2,saga.company.card())
				list.insert(6,"Player two leaves" if saga.duo.joined else "Play with a friend")
				return list+["Save and return to title","Quit game"]
			return ["Resume","Controls","Field notes","Settings","Return to checkpoint","New journey","Quit game"]
		"confirm": return ["Keep my journey","Start over"]
		"lost": return ["Retry checkpoint"]
		"won": return ["Explore the isles","New journey"]
		"help","guide": return ["Back"]
		"settings": return options.items()
		"keys": return options.key_items()
	return saga.menu_items(mode)

var previous = "title"
var confirm_from = "title"
var right_press = 0
var right_travel = 0.0
func activate(choice):
	if mode=="settings" and choice!="Back":
		slot=menu_items().find(choice)
		if options.rows()[slot]==options.REBIND: mode = "keys"
		else: change_setting(options.rows()[slot])
		slot = 0 if mode=="keys" else slot
		sound.cue("shift",1.11,-16)
		return
	if mode=="keys":
		sound.cue("shift",1.11,-16)
		if choice=="Back":
			mode = "settings"
			slot = 0
		else: options.pick_key(slot)
		return
	sound.cue("shift",1.24,-13)
	if saga.activate(choice): return
	slot = 0
	match choice:
		"Begin journey": start(false)
		"Continue": start(true)
		"New journey":
			confirm_from = mode
			mode = "confirm"
		"Start over": start(false)
		"Keep my journey": mode = confirm_from
		"Bonus: the first journey": mode = "bonus"
		"Settings":
			previous = mode
			options.sheet = 0
			mode = "settings"
		"Controls","Field notes":
			previous = mode
			mode = "help" if choice=="Controls" else "guide"
		"Back": mode = previous
		"Return to checkpoint","Retry checkpoint":
			mode = "play"
			respawn()
		"Resume","Explore the isles":
			if mode=="won":
				effects.reset()
				camera.follow(.1,player.position,0,false,false,true)
				camera.reset_physics_interpolation()
				island.wonders.ray.scale=Vector3.ONE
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
		battle.cancel_charge()
		mode = "pause"
		slot = 0

func _unhandled_input(e):
	# Nobody chooses from a page that cannot be seen yet.
	if rehearsal.busy(): return
	if mode=="photo":
		saga.darkroom.input(e)
		return
	if e is InputEventJoypadMotion:
		if absf(e.axis_value)>.4 and not saga.duo.owns(e): pad=true
		return
	if e is InputEventMouseMotion:
		if e.relative.length_squared()>1: pad=false
		if own_mouse():
			if battle.locked:
				# With a target held, a flick of the wrist picks the next one.
				flick += e.relative.x
				if absf(flick)>150:
					battle.focus_next(1 if flick>0 else -1)
					flick = 0.0
				camera.adjust(0,e.relative.y*.0024*sensitivity*(-1 if invert_y else 1))
			else: camera.adjust(e.relative.x*.0034*sensitivity,e.relative.y*.0024*sensitivity*(-1 if invert_y else 1))
		elif mode=="play":
			if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
				right_travel += e.relative.length()
				if right_travel>=9: blade.let_go()
				if right_travel>=9 and absf(e.relative.x)>1: battle.locked = null
				camera.adjust(e.relative.x*.005*sensitivity,e.relative.y*.004*sensitivity*(-1 if invert_y else 1))
		else:
			var index = hud.button_at(e.position)
			if index>=0 and options.waiting<0 and (mode!="settings" or index<menu_items().size()): slot=index
		return
	if not e is InputEventKey and not e is InputEventMouseButton and not e is InputEventJoypadButton: return
	var guest = saga.duo.owns(e)
	if mode=="play" and guest and not (e is InputEventJoypadButton and e.button_index==JOY_BUTTON_START):
		saga.duo.input(e)
		return
	if mode=="play" and saga.active and not guest and e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_START and e.device!=port and saga.duo.join(e.device): return
	if not e.pressed and ((e is InputEventKey and Keys.source(e.physical_keycode)==KEY_L) or (e is InputEventJoypadButton and e.button_index==JOY_BUTTON_DPAD_UP)):
		if mode=="play": battle.release_charge()
		else: battle.cancel_charge()
	if not e.pressed and ((e is InputEventKey and Keys.source(e.physical_keycode)==KEY_H) or (e is InputEventJoypadButton and e.button_index==JOY_BUTTON_X) or e is InputEventMouseButton): blade.let_go()
	if not e.pressed and mode=="play":
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and not own_mouse():
			# A short right click is a stroke, or a cast in the story. A longer drag only turns the camera.
			if Time.get_ticks_msec()-right_press<230 and right_travel<9:
				if saga.active: attack_buffer = true
				else: blade.press()
		if (e is InputEventKey and Keys.source(e.physical_keycode)==KEY_SPACE) or (e is InputEventJoypadButton and e.button_index==JOY_BUTTON_A):
			short_hop = true
			jump = minf(jump,4.9)
	if not e.pressed or (e is InputEventKey and e.echo): return
	var joy = e is InputEventJoypadButton
	if not guest: pad = joy
	if mode=="invite" and joy and e.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]:
		mode = "play"
		saga.duo.join(e.device)
		return
	if mode=="lost" and saga.outing: return
	var key = e.physical_keycode if e is InputEventKey else -1
	var button = e.button_index if joy else -1
	var mouse = e.button_index if e is InputEventMouseButton else -1
	if options.waiting>=0:
		if key>=0: options.give_key(key)
		else: options.waiting = -1
		sound.cue("shift",1.3,-14)
		return
	# What the pressed key stands for, once the player's own choices are applied.
	var act = Keys.source(key) if key>=0 else -1
	if act==KEY_M or (e is InputEventKey and e.keycode==KEY_M and not Keys.owner.has(key)):
		change_setting(4)
		return
	if key==KEY_F11:
		change_setting(options.SCREEN)
		return
	var escape = key==KEY_ESCAPE or button==JOY_BUTTON_START
	var map_key = act==KEY_V or button==JOY_BUTTON_BACK
	var skills = act==KEY_P or button==JOY_BUTTON_DPAD_RIGHT
	if mode=="read":
		if escape or button==JOY_BUTTON_B: saga.shut_page()
		elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or act in [KEY_F,KEY_J,KEY_H] or button in [JOY_BUTTON_A,JOY_BUTTON_Y,JOY_BUTTON_X] or mouse==MOUSE_BUTTON_LEFT: saga.turn_page()
		return
	if mode=="mastery":
		if escape or skills or button==JOY_BUTTON_B:
			mode="play"
			slot=0
			return
		mastery.input_page(self,key,button,mouse,e)
		return
	if mode=="atlas":
		if escape or map_key or button==JOY_BUTTON_B:
			mode="play"
			slot=0
			return
		if key in [KEY_RIGHT,KEY_D] or button==JOY_BUTTON_DPAD_RIGHT:
			if slot==6: slot=0
			elif slot==1 and archive.board.visited: slot=7
			elif slot!=7 and garden.tier>0: slot=5
		if key in [KEY_LEFT,KEY_A] or button==JOY_BUTTON_DPAD_LEFT:
			if slot==5: slot=0
			elif slot==7: slot=1
			elif hollow.progress>0: slot=6
		if key in [KEY_UP,KEY_W] or button==JOY_BUTTON_DPAD_UP: slot=mini(4,slot+1) if slot<5 else 0
		if key in [KEY_DOWN,KEY_S] or button==JOY_BUTTON_DPAD_DOWN: slot=maxi(0,slot-1) if slot<5 else 0
		if key in [KEY_ENTER,KEY_SPACE] or button==JOY_BUTTON_A: warp(slot)
		if mouse==MOUSE_BUTTON_LEFT:
			var index=hud.button_at(e.position)
			if index>=0: warp(index)
		return
	if mode=="loom":
		if escape or button==JOY_BUTTON_B:
			mode="play"
			return
		var x=loom.selected%3
		var y=floori(loom.selected/3.0)
		if key in [KEY_W,KEY_UP] or button==JOY_BUTTON_DPAD_UP: y-=1
		if key in [KEY_S,KEY_DOWN] or button==JOY_BUTTON_DPAD_DOWN: y+=1
		if key in [KEY_D,KEY_RIGHT] or button==JOY_BUTTON_DPAD_RIGHT: x+=1
		if key in [KEY_A,KEY_LEFT] or button==JOY_BUTTON_DPAD_LEFT: x-=1
		loom.selected=posmod(y,3)*3+posmod(x,3)
		if key in [KEY_ENTER,KEY_SPACE,KEY_F] or button==JOY_BUTTON_A: turn_star(loom.selected)
		if mouse==MOUSE_BUTTON_LEFT: turn_star(loom.locate(e.position))
		return
	if mode!="play":
		var choices = menu_items()
		if mode=="settings" and slot<choices.size()-1:
			var inc = int(key in [KEY_D,KEY_RIGHT] or button==JOY_BUTTON_DPAD_RIGHT)-int(key in [KEY_A,KEY_LEFT] or button==JOY_BUTTON_DPAD_LEFT)
			if inc and options.rows()[slot]!=options.REBIND:
				change_setting(options.rows()[slot],inc)
				sound.cue("shift",1.11,-16)
				return
		if mode=="settings":
			var page = int(key in [KEY_E,KEY_TAB] or button==JOY_BUTTON_RIGHT_SHOULDER)-int(key==KEY_Q or button==JOY_BUTTON_LEFT_SHOULDER)
			if page:
				options.turn_page(page)
				sound.cue("shift",1.2,-15)
				return
		if mode=="keys":
			var side = int(key in [KEY_D,KEY_RIGHT] or button==JOY_BUTTON_DPAD_RIGHT)-int(key in [KEY_A,KEY_LEFT] or button==JOY_BUTTON_DPAD_LEFT)
			if side: slot = clampi(slot+13*side,0,choices.size()-1)
		if mode in ["board","album","letters"]:
			var across = int(key in [KEY_D,KEY_RIGHT] or button==JOY_BUTTON_DPAD_RIGHT)-int(key in [KEY_A,KEY_LEFT] or button==JOY_BUTTON_DPAD_LEFT)
			var down = int(key in [KEY_DOWN,KEY_S] or button==JOY_BUTTON_DPAD_DOWN)-int(key in [KEY_UP,KEY_W] or button==JOY_BUTTON_DPAD_UP)
			if across or down:
				slot = saga.page.steer(slot,across,down) if mode=="letters" else saga.board.steer(slot,across,down)
				return
		if mode=="favour":
			var side = int(key in [KEY_D,KEY_RIGHT] or button==JOY_BUTTON_DPAD_RIGHT)-int(key in [KEY_A,KEY_LEFT] or button==JOY_BUTTON_DPAD_LEFT)
			if side:
				slot = clampi(slot+side,0,choices.size()-1)
				sound.cue("shift",1.2,-16)
				return
			# There is no way out without choosing, short of leaving the night.
			if escape: return
		if mode=="smith" and slot<8:
			# Two cards to a row.
			if key in [KEY_D,KEY_RIGHT,KEY_A,KEY_LEFT] or button in [JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_LEFT]: slot ^= 1
			elif key in [KEY_DOWN,KEY_S] or button==JOY_BUTTON_DPAD_DOWN:
				slot = mini(8,slot+2)
				return
			elif key in [KEY_UP,KEY_W] or button==JOY_BUTTON_DPAD_UP:
				slot = slot-2 if slot>1 else 8
				return
		if escape or button==JOY_BUTTON_B:
			if mode=="pause": activate("Resume")
			elif mode in ["help","guide","settings","keys","stories","invite"]: activate("Back")
			elif mode=="confirm": activate("Keep my journey")
			elif mode in ["story","bonus"]: activate("Back to title")
			elif mode=="story_confirm": activate("Keep my story")
			elif mode=="shop": activate("Step away")
			elif mode=="smith": activate("Back to the slab")
			elif mode=="board": activate("Step away")
			elif mode=="coats": activate("Back to the tallies")
			elif mode=="result": activate("Back to the tallies")
			elif mode=="album": activate("Close the page")
			elif mode=="letters": activate("Put them away")
			return
		if key in [KEY_DOWN,KEY_S] or button==JOY_BUTTON_DPAD_DOWN: slot = (slot+1)%choices.size()
		if key in [KEY_UP,KEY_W] or button==JOY_BUTTON_DPAD_UP: slot = posmod(slot-1,choices.size())
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or button==JOY_BUTTON_A: activate(choices[slot])
		if mouse==MOUSE_BUTTON_LEFT:
			var index = hud.button_at(e.position)
			if mode=="settings" and index>=0 and index<choices.size()-1:
				slot = index
				var id = options.rows()[index]
				if id==options.REBIND: return activate(choices[index])
				if id in options.MIXES and e.position.x>=652 and e.position.x<=762:
					var volume = clampi(roundi((e.position.x-656)/25.0),0,4)
					change_setting(id,volume-options.volume(id))
				else: change_setting(id,-1 if e.position.x>732 and e.position.x<856 else 1)
				sound.cue("shift",1.11,-16)
			elif index>=0 and index<choices.size(): activate(choices[index])
			elif mode=="settings" and index>=0:
				options.sheet = index-choices.size()
				slot = 0
		return
	if escape:
		battle.cancel_charge()
		mode="pause"
		slot=0
		return
	if saga.duo.down(0): return
	if saga.flight and saga.flight.has("rush") and (act==KEY_SPACE or button==JOY_BUTTON_A):
		if saga.flight.rush.has_method("hop"): saga.flight.rush.hop()
		return
	if hollow.riding!=0 or saga.flight: return
	if saga.active and map_key:
		saga.hold_minute()
		return
	if saga.active and skills: return
	if skills:
		battle.cancel_charge()
		mode="mastery"
		mastery.select_page(self,element)
		return
	if map_key:
		battle.cancel_charge()
		mode="atlas"
		slot=7 if archive.inside else (6 if hollow.inside else (5 if garden.inside and garden.tier>0 else stage))
		return
	if key in [KEY_1,KEY_2,KEY_3,KEY_4]: attune(key-KEY_1)
	if act==KEY_SPACE or button==JOY_BUTTON_A: leap()
	if act==KEY_R or button==JOY_BUTTON_LEFT_STICK: battle.nova()
	if act==KEY_SHIFT or button==JOY_BUTTON_B: dodge()
	if act==KEY_X: battle.focus_next()
	if saga.active and (act==KEY_Z or button==JOY_BUTTON_DPAD_LEFT): saga.company.ring()
	if act==KEY_T or mouse==MOUSE_BUTTON_MIDDLE or button==JOY_BUTTON_DPAD_DOWN: battle.toggle_lock()
	if act==KEY_C or button==JOY_BUTTON_RIGHT_STICK:
		battle.locked = null
		camera.reset_view()
	if act==KEY_F or button==JOY_BUTTON_Y: use_buffer=true
	if act==KEY_L or button==JOY_BUTTON_DPAD_UP: battle.begin_charge()
	if act==KEY_J or mouse==(MOUSE_BUTTON_RIGHT if own_mouse() else -2 if saga.active else MOUSE_BUTTON_LEFT): attack_buffer=true
	if act==KEY_G and saga.active: blade.art()
	elif act in [KEY_H,KEY_G] or mouse in [MOUSE_BUTTON_XBUTTON1,MOUSE_BUTTON_XBUTTON2] or button==JOY_BUTTON_X or (saga.active and mouse==MOUSE_BUTTON_LEFT):
		blade.press()
		if saga.active: blade.hold()
	if mouse==MOUSE_BUTTON_RIGHT:
		right_press = Time.get_ticks_msec()
		right_travel = 0.0
	if button==JOY_BUTTON_LEFT_SHOULDER: cycle(-1)
	if button==JOY_BUTTON_RIGHT_SHOULDER or key==KEY_TAB: cycle(1)
	if mouse in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		camera.reach=clampf(camera.reach+(-.56 if mouse==MOUSE_BUTTON_WHEEL_UP else .56),5.45,10.65)

func turn_star(i):
	if i<0: return
	loom.turn(i)
	sound.cue("shift",1+loom.active.size()*.074,-14)
	if loom.solved:
		gifts |= 1<<loom.stage
		loom.towers[loom.stage-1][1].material_override=kit.material(Map.GOLD,1)
		loom.id=-1
		sound.cue("open")
		burst(Map.observatory(loom.stage)+Vector3.UP*1.32,Map.GOLD,42,4)
		shout("Constellation restored    •    "+loom.GIFTS[loom.stage],3.6)
		mode="play"
		save_game()


func warp(index):
	slot=index
	var east = index==5 and garden.tier>0
	var west = index==6 and hollow.progress>0
	var dive = index==7 and archive.board.visited and chapter>=1 and opened>=2
	if not quiet or (not east and not west and not dive and (index<0 or index>chapter)):
		sound.cue("warn",1.6,-16)
		return
	slot=0
	mode="play"
	stage=1 if dive else (0 if east or west else index)
	archive.surface()
	garden.reset(garden.tier)
	hollow.reset()
	player.position=Map.HAVEN+Vector3.LEFT*4.3 if east else Map.landing(stage)
	speed=Vector3.ZERO
	spirit.position.y=0
	spirit.facing=Vector3.RIGHT if east else Vector3.FORWARD
	spirit.face=PI/2 if east else PI
	if west:
		player.position=hollow.W.LANDING
		spirit.facing=Vector3.LEFT
		spirit.face=-PI/2
	jump_buffer=0.0
	short_hop=false
	jump=0
	dash=0
	dash_buffer=0.0
	recovery=0.0
	perfect_window=0.0
	queued_cast=0.0
	battle.reset_chain()
	battle.arts.reset()
	spirit.reset_pose()
	loom.id=-1
	effects.reset()
	camera.reset_view()
	if dive:
		battle.clear()
		archive.enter()
	if east: camera.heading = -PI/2
	if west: camera.heading = PI/2
	camera.follow(.1,player.position,0,false,false,true)
	camera.reset_physics_interpolation()
	player.reset_physics_interpolation()
	sound.cue("chime")
	if dive: shout("Nemi    •    Two shells keep your first memory. Light them both." if not archive.board.pearl else "The Drowned Archive",4.2)
	else: shout("Cinderhollow" if west else ("Lamplighter’s Garden" if east else Map.PLACES[stage]))
	fading=.54
