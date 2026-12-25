extends Node3D
## Two at once. Everything that belongs to one hero, from the feet to the
## weapon, lives in the three lists below. swap() puts the second player's set
## in their place, so walking, fighting and being hit need no second version.
## With nobody else playing, `on` stays false and none of this runs.
const Map = preload("res://game/chart.gd")
const Keys = preload("res://game/keys.gd")
const BODY: Array[StringName] = [&"player",&"spirit",&"blade",&"health",&"element",&"speed",&"jump_buffer",&"short_hop",&"jump",&"double_jump",&"dash_buffer",&"air_spent",
	&"recovery_length",&"dodge_origin",&"dodge_air",&"perfect_window",&"queued_cast",&"dash",&"recovery",&"invincible",&"lunge",&"attack_buffer",&"use_buffer",&"reel",&"puffs",&"puff_time"]
const FEET: Array[StringName] = [&"stand",&"rooted",&"coyote",&"over_ground",&"safe_plat",&"safe_point",&"owed",&"repaid"]
const HANDS: Array[StringName] = [&"locked",&"flick_armed",&"reticle",&"aim",&"last_element",&"charging",&"charge_time",&"heavy_ready",&"heavy_rest",&"combo",&"chain_time",
	&"counter",&"challenger",&"cooldown",&"surge",&"life_sap"]
# Keys of a second player on the same keyboard, by where they sit on it.
const BOARD = {KEY_N:"jump",KEY_U:"dodge",KEY_I:"strike",KEY_O:"cast",KEY_B:"next",KEY_Y:"nova",KEY_COMMA:"use",
	KEY_KP_0:"jump",KEY_KP_3:"dodge",KEY_KP_1:"strike",KEY_KP_2:"cast",KEY_KP_6:"next",KEY_KP_4:"prev",KEY_KP_5:"nova",KEY_KP_ENTER:"use"}
const PAD = {JOY_BUTTON_A:"jump",JOY_BUTTON_B:"dodge",JOY_BUTTON_X:"strike",JOY_BUTTON_Y:"use",JOY_BUTTON_LEFT_STICK:"nova",JOY_BUTTON_LEFT_SHOULDER:"prev",
	JOY_BUTTON_RIGHT_SHOULDER:"next",JOY_BUTTON_DPAD_UP:"charge",JOY_BUTTON_DPAD_DOWN:"lock",JOY_BUTTON_RIGHT_STICK:"lock"}
const CLOTH = {"BellIvory":"5a4290","BellShadow":"b9764e","BellGold":"f5bd5c","BellMask":"241a52","BellBoot":"4e2c40","BellCoat":"dd9a30",
	"BellScarf":"ff7848","BellStitch":"fff2c4","BellSleeve":"f0b957","BellPlum":"642245","BellLining":"5a2c48",
	"panel":"f4e2c4","trim":"f2b14a","dip":Vector3(.8,-.6,-.165)}
const TETHER = 15.0
const HELP = 1.4
const WAIT = 13.0
const TOUGHER = 1.45
const TOGETHER = 1.6
var saga
var game
var joined = false
var on = false
# Which hero the game is looking at right now: 0 the first, 1 the second.
var side = 0
# A controller, or -1 for the keyboard.
var device = -1
var mine = []
var out = [false,false]
var help = [0.0,0.0]
var wait = [0.0,0.0]
var carried = false
var carry_time = 0.0
var unseen = 0.0
var due = false
var soak = 0.0
var share = 0.0
var bubble
var shade
var rang = [-9.0,-9.0]
var fetches = 0
# How long the keys are still spelled out beside the hearts.
var fresh = 0.0

func setup(controller):
	saga = controller
	game = saga.game
	Input.joy_connection_changed.connect(func(which,here):
		if joined and which==device and not here:
			leave()
			game.shout("The second controller has gone",2.6))

# --- One hero or the other --------------------------------------------------

func swap():
	var n = 0
	for pair in [[game,BODY],[saga,FEET],[game.battle,HANDS]]:
		for key in pair[1]:
			var was = pair[0].get(key)
			pair[0].set(key,mine[n])
			mine[n] = was
			n += 1
	side = 1-side

# Do something as the second hero.
func within(what):
	if side==1: return what.call()
	swap()
	var r = what.call()
	swap()
	return r

# Do something once for everybody who can be hurt. Alone, that is just you.
func all(what):
	var r = what.call()
	if not on or not standing(1-side): return r
	swap()
	var q = what.call()
	swap()
	return r or q

func each(what):
	what.call()
	if not on: return
	swap()
	what.call()
	swap()

func hero(i): return game.player if i==side else mine[0]

func soul(i): return game.spirit if i==side else mine[1]

# Something of the hero who is not in charge just now.
func their(key):
	var n = BODY.find(key)
	if n<0: n = BODY.size()+FEET.find(key)
	return mine[n]

func their_hands(key): return mine[BODY.size()+FEET.size()+HANDS.find(key)]

func at(i): return hero(i).position+Vector3.UP*soul(i).position.y

func down(i): return on and out[i]

func standing(i): return not out[i] and not (i==1 and carried)

func nearest(p): return minf(p.distance_to(hero(0).position),p.distance_to(hero(1).position)) if on else p.distance_to(game.player.position)

func bears(plat): return on and is_same(their(&"stand"),plat)

func wields(el): return on and their(&"element")==el

# --- Coming and going -------------------------------------------------------

func build():
	for pair in [[game,BODY],[saga,FEET],[game.battle,HANDS]]:
		for key in pair[1]: mine.append(pair[0].get(key))
	mine[0] = Node3D.new()
	mine[1] = preload("res://game/spirit.gd").new()
	mine[2] = preload("res://game/blade.gd").new()
	game.add_child(mine[0])
	mine[0].add_child(mine[1])
	mine[1].wear = preload("res://art/dally.glb")
	mine[1].cloth = CLOTH
	mine[1].sheet = preload("res://art/dally_sheet.webp")
	mine[1].build(game.kit)
	mine[1].spark.hide()
	game.add_child(mine[2])
	within(func(): game.blade.setup(game))
	shade = game.effects.shadow_pad(mine[0])
	shade.position.y = .08
	shade.scale = Vector3(1,.1,.84)*.78
	bubble = game.kit.node(self)
	var skin = MeshInstance3D.new()
	skin.mesh = SphereMesh.new()
	skin.mesh.radius = 1.05
	skin.mesh.height = 2.1
	skin.material_override = ShaderMaterial.new()
	skin.material_override.shader = preload("res://art/bubble.gdshader")
	skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bubble.add_child(skin)
	bubble.hide()

func allowed(): return saga.active and saga.outing==null

func join(which):
	if joined or not allowed(): return false
	device = which
	joined = true
	fresh = 16.0
	# Whoever was there first keeps every other controller.
	game.port = 0
	if which==0:
		var rest = Input.get_connected_joypads().filter(func(d): return d!=0)
		game.port = rest[0] if rest.size()>0 else 7
		if rest.is_empty(): game.pad = false
	if mine.is_empty(): build()
	arrive()
	within(func():
		game.element = -1
		game.attune(mini(game.chapter,saga.arms.max()),false)
		game.battle.surge = 0.0)
	game.sound.cue("answer",1.1,-6)
	game.battle.pulse(hero(1).position+Vector3.UP*.3,"ffd27a",7.0)
	game.burst(hero(1).position+Vector3.UP,"ffd27a",30,3.6)
	game.shout("Dally joins in",2.4)
	if not "met_dally" in saga.bonds and saga.wick_here():
		saga.bonds.append("met_dally")
		saga.bark_rest = 0
		saga.bark("wick","THERE you are! Everybody, this is Dally. Dally was invited to yesterday.",5.6)
	return true

func leave():
	if not joined: return
	if side==1: swap()
	if out[0] and saga.active: rise(0,1)
	joined = false
	on = false
	out = [false,false]
	carried = false
	device = -1
	game.port = 0
	if not mine.is_empty():
		mine[0].hide()
		bubble.hide()
	game.camera.wide = 0.0
	share = 0.0

# A fresh start for both, side by side: after a retry, or in a new hour.
func arrive():
	if side==1: swap()
	on = joined and allowed()
	out = [false,false]
	help = [0.0,0.0]
	carried = false
	due = false
	unseen = 0.0
	share = 0.0
	game.camera.wide = 0.0
	if mine.is_empty(): return
	bubble.hide()
	mine[0].visible = on
	if not on: return
	within(func():
		game.health = saga.max_hearts()
		game.battle.surge = 0.0
		saga.owed = 0.0)
	beside()

# Forget whoever is no longer there.
func disarm():
	if mine.is_empty() or side==1: return
	within(func():
		game.battle.locked = null
		game.battle.aim = null
		game.battle.cooldown = 0
		game.battle.reset_chain()
		game.blade.prey = null)

func forget(foe):
	if mine.is_empty(): return
	for n in range(BODY.size()+FEET.size(),mine.size()):
		if mine[n] is Object and mine[n]==foe: mine[n] = null

# Next to the first hero, if there is floor. True when there was.
func beside():
	var p = hero(0).position
	var way = soul(0).facing
	var right = way.cross(Vector3.UP).normalized()
	for spot in [right*1.35-way*.9,-right*1.35-way*.9,right*.9,-right*.9,-way*1.0]:
		var q = p+spot
		var plat = saga.world.footing(q,q.y+.5)
		if plat==null or absf(plat.p.y-p.y)>.6 or not saga.world.over(plat,q,-.35): continue
		q.y = plat.p.y
		if saga.world.walls(q,q.y).distance_to(q)>.05: continue
		put(q,way)
		return true
	put(p,way)
	return false

func put(p,way):
	within(func():
		saga.place_hero(p)
		game.spirit.facing = way
		game.spirit.face = atan2(way.x,way.z)
		game.invincible = 1.2)

# --- What the second player presses -----------------------------------------

func owns(e):
	if not on: return false
	if device>=0: return (e is InputEventJoypadButton or e is InputEventJoypadMotion) and e.device==device
	return e is InputEventKey and BOARD.has(e.physical_keycode)

func input(e):
	if e is InputEventKey and e.echo: return
	var act = PAD.get(e.button_index,"") if e is InputEventJoypadButton else BOARD.get(e.physical_keycode,"")
	if act=="" or out[1]: return
	if saga.flight:
		# Aboard anything with a rail, both can make it hop.
		if act=="jump" and e.pressed and saga.flight.has("rush") and saga.flight.rush.has_method("hop"): saga.flight.rush.hop()
		return
	if carried: return
	within(perform.bind(act,e.pressed))

func perform(act,pressed):
	if not pressed:
		match act:
			"strike": game.blade.let_go()
			"charge": game.battle.release_charge()
			"jump":
				game.short_hop = true
				game.jump = minf(game.jump,4.9)
		return
	match act:
		"jump": game.leap()
		"dodge": game.dodge()
		"strike":
			game.blade.press()
			game.blade.hold()
		"cast": game.attack_buffer = true
		"charge": game.battle.begin_charge()
		"nova": game.battle.nova()
		"lock": game.battle.toggle_lock()
		"next": game.cycle(1)
		"prev": game.cycle(-1)
		"use": game.use_buffer = true

func key(code): return Input.is_physical_key_pressed(code)

func axis(which): return Input.get_joy_axis(device,which) if device>=0 else 0.0

func stick():
	if device>=0: return Vector2(axis(JOY_AXIS_LEFT_X),axis(JOY_AXIS_LEFT_Y))
	return Vector2.ZERO

func arrows():
	if device>=0: return Vector2.ZERO
	return Vector2(int(key(KEY_RIGHT))-int(key(KEY_LEFT)),int(key(KEY_DOWN))-int(key(KEY_UP)))

# Nobody has a finger left for running on half a keyboard, so it runs by itself.
func running(): return axis(JOY_AXIS_TRIGGER_LEFT)>.5 if device>=0 else saga.arena==null

# On a ride both lean, and the ride follows the sum.
func steer():
	var way = game.move_input()
	return (way+within(game.move_input)).limit_length(1) if on else way

func casting(): return axis(JOY_AXIS_TRIGGER_RIGHT)>.5 if device>=0 else key(KEY_O) or key(KEY_KP_2)

# A comma is easier to find as "," than as a word, and it moves between keyboards.
static func sign_on(code):
	var shown = DisplayServer.keyboard_get_label_from_physical(code) if DisplayServer.get_name()!="headless" else code
	return char(shown) if shown>32 and shown<127 else Keys.label(code)

# What to press, for the page that asks and the first few seconds after it.
func keys(which=device):
	if which>=0: return [["Left stick","Move"],["A  /  B","Jump  /  Dodge"],["X","Strike  /  Hold: art"],["RT","Cast"],["LB  /  RB","Element"],["Left stick press","Nova"],["Y","Use"]]
	var k = Keys.label
	return [["Arrows","Move"],[k.call(KEY_N)+"  /  "+k.call(KEY_U),"Jump  /  Dodge"],[k.call(KEY_I),"Strike  /  Hold: art"],[k.call(KEY_O),"Cast"],[k.call(KEY_B),"Element"],[k.call(KEY_Y),"Nova"],[sign_on(KEY_COMMA),"Use"]]

# --- Every tick -------------------------------------------------------------

func tick(dt):
	if not on: return
	fresh = maxf(0,fresh-dt)
	if due: settle()
	mend(dt)
	if saga.flight: carried = true
	if carried: carry(dt)
	else:
		swap()
		if out[1]: slump(dt)
		else: walk(dt)
		if side==1: swap()
		if not carried and not out[1]: leash(dt)
	bubble.visible = carried
	shade.visible = not carried and their(&"over_ground")

func walk(dt):
	game.travel(dt)
	if carried: return
	touch(dt)
	saga.owed = maxf(0,saga.owed-dt)
	soak = soak+dt if saga.spills.wading() else maxf(0,soak-dt*2)
	if soak>saga.spills.GRACE:
		soak = .25
		game.hurt_player()
	game.blade.tick(dt)
	game.queued_cast = .22 if game.attack_buffer else maxf(0,game.queued_cast-dt)
	game.battle.wind(dt)
	game.battle.loose((casting() or game.queued_cast>0) and game.dash<=0 and not game.blade.busy())
	game.attack_buffer = false
	if game.use_buffer: use()
	game.use_buffer = false

# Scenery that answers to whoever steps on it.
func touch(dt):
	var p = game.player.position
	for item in saga.world.props:
		if not item.on or item.p.distance_squared_to(p)>900: continue
		match item.kind:
			"coin","updraft": saga.world.tick_prop(item,dt)
			"letter","shroom","spinner","jet","lantern","flagpost","trace": saga.world.tick_prop(item,0.0)
			"weapon","keep":
				# Presents are unwrapped by the hero of the story.
				if Map.flat(item.p-p).length()<1.6 and absf(item.p.y-p.y)<1.6:
					swap()
					item.on = false
					item.node.queue_free()
					if item.kind=="weapon": saga.take_weapon(item)
					else: saga.find_keep(item)
					swap()
		if game.mode!="play": return

func use():
	if saga.arena or saga.flight: return
	var found = saga.world.usable()
	if found==null: return
	if found[0].kind in ["slider","beam","echo"]: saga.use(found[0])
	else: game.shout("That one is for player one",1.5)

# Too far away, or out of the picture: a bubble brings the straggler home.
func leash(dt):
	var gap = hero(1).position-hero(0).position
	var view = game.camera
	var p = at(1)+Vector3.UP
	unseen = 0.0 if not view.is_position_behind(p) and view.is_position_in_frustum(p) else unseen+dt
	if saga.arena: return
	if Map.flat(gap).length()>TETHER or absf(gap.y)>10 or unseen>1.6: fetch()

func fetch():
	if carried or not on: return
	var was = side
	if side==0: swap()
	carried = true
	carry_time = 0.0
	fetches += 1
	soak = 0.0
	saga.airborne()
	game.battle.cancel_charge()
	game.blade.reset()
	game.speed = Vector3.ZERO
	game.jump = 0
	game.dash = 0
	game.spirit.reset_pose()
	game.sound.cue("tinkle",.8,-10)
	if was==0: swap()

func carry(dt):
	carry_time += dt
	var lead = hero(0)
	var goal = lead.position+Vector3.UP*soul(0).position.y+lead.basis*(Vector3(1.5,.45,1.2) if saga.flight else Vector3(.9,1.35,.7))
	var me = hero(1)
	if me.position.distance_to(goal)>26:
		me.position = goal+Vector3.UP*4
		me.reset_physics_interpolation()
	me.position = me.position.lerp(goal,1-exp(-dt*(13.0 if saga.flight else 6.0)))
	var mate = soul(1)
	mate.position.y = 0
	mate.facing = soul(0).facing
	mate.animate(dt,Vector3.ZERO,1.0+.1*sin(game.elapsed*3),0)
	bubble.position = me.position+Vector3.UP*.75
	bubble.scale = Vector3.ONE*(minf(1,carry_time*5)+.03*sin(game.elapsed*7))
	if saga.flight or carry_time<.55 or me.position.distance_to(goal)>1.2 or not saga.rooted or saga.stand==null: return
	carried = false
	unseen = 0.0
	beside()
	game.burst(me.position+Vector3.UP,"bff4ff",14,2.6)
	game.sound.cue("tinkle",1.5,-10)

# --- Going down, and being helped up -----------------------------------------

# True when the other one is still up, so the day is not lost yet.
func falls():
	if not on or out[1-side] or saga.pursuit: return false
	out[side] = true
	help[side] = 0.0
	wait[side] = WAIT
	game.dash = 0
	game.speed = Vector3.ZERO
	game.battle.cancel_charge()
	game.blade.reset()
	saga.owed = 0.0
	game.sound.cue("fall",1.2,-7)
	game.shout("Stand close to help them up",2.6)
	return true

func slump(dt):
	game.invincible = 1.0
	game.speed = Vector3.ZERO
	game.player.position = saga.move(Vector3.ZERO)
	saga.fall(dt)
	game.spirit.defeat(dt)

func mend(dt):
	for i in 2:
		if not out[i]: continue
		wait[i] -= dt
		var near = standing(1-i) and hero(0).position.distance_to(hero(1).position)<2.4
		help[i] = help[i]+dt if near else maxf(0,help[i]-dt*.5)
		if near and int(help[i]*16)!=int((help[i]-dt)*16): game.battle.mote(hero(i).position+Vector3(randf_range(-.7,.7),.1,randf_range(-.7,.7)),"ffe7a4",Vector3.UP*2.6,.13,.6)
		if help[i]>=HELP: rise(i,2)
		elif wait[i]<=0: rise(i,1)

func rise(i,hearts):
	if not out[i]: return
	out[i] = false
	help[i] = 0.0
	var up = func():
		game.health = mini(hearts,saga.max_hearts())
		game.invincible = 1.8
		game.spirit.reset_pose()
	if i==side: up.call()
	else:
		swap()
		up.call()
		swap()
	var p = hero(i).position
	game.burst(p+Vector3.UP,"ffe7a4",26,3.4)
	game.battle.pulse(p+Vector3.UP*.2,"ffe7a4",5.4)
	game.sound.cue("back",1.1,-7)
	game.battle.numbers.append({"pos":p+Vector3.UP*2.6,"text":"Up you get","life":.95,"strong":true})

# --- Scenes ------------------------------------------------------------------

# Whoever set it off, both are there and on their feet when people talk.
func settle():
	due = false
	if not on: return
	for i in 2: rise(i,1)
	carried = false
	bubble.hide()
	each(func():
		game.battle.cancel_charge()
		game.blade.reset()
		game.speed = Vector3.ZERO)
	mine[0].visible = beside()

func listen(dt):
	if not on: return
	if due: settle()
	soul(1).facing = soul(0).facing
	soul(1).animate(dt,Vector3.ZERO,0,0)

func resume():
	if on: mine[0].show()

# --- The fight -----------------------------------------------------------------

# Everybody in the ring picks one of the two, and thinks again now and then.
func drive(foes,pace,dt):
	var sorted = [[],[]]
	for foe in foes:
		var eye = foe.get_meta("eye",0)
		var left = foe.get_meta("eye_left",0.0)-dt
		if not standing(eye): eye = 1-eye if standing(1-eye) else eye
		elif left<=0 and standing(1-eye) and not foe.state in ["tell","charge","swoop","leap","blow","serve","mound","inhale","gust"]:
			var a = foe.position.distance_to(hero(eye).position)
			var b = foe.position.distance_to(hero(1-eye).position)
			if b+1.2<a or randf()<.22: eye = 1-eye
			left = randf_range(.9,1.8)
		foe.set_meta("eye",eye)
		foe.set_meta("eye_left",left)
		sorted[eye].append(foe)
	for i in 2:
		if sorted[i].is_empty(): continue
		if i==1: swap()
		for foe in sorted[i]:
			if is_instance_valid(foe): foe.step(maxf(pace,dt*.35) if foe.guardian else pace,foes)
		if i==1: swap()

# One lays the note, the other answers it. That is worth more than either.
func answered(foe):
	if not on: return false
	return foe.get_meta("noted",side)!=side

func reward(foe):
	each(func(): game.battle.surge = minf(1.0,game.battle.surge+.14))
	game.battle.brawl.flourish("together",.9)
	game.battle.numbers.append({"pos":foe.position+Vector3.UP*3.4,"text":"Together!","life":1.0,"strong":true})
	game.flair.add(game.flair.RING,foe.position+Vector3.UP,"ffe39a",.6,.4,Vector3.ZERO,5.0,0)
	game.sound.cue("answer",1.25,-9)

# Two novas on one breath: the whole ring hears it.
func chorus():
	if not on: return
	rang[side] = game.elapsed
	if game.elapsed-rang[1-side]>1.5: return
	rang = [-9.0,-9.0]
	var middle = (hero(0).position+hero(1).position)*.5
	game.battle.numbers.append({"pos":middle+Vector3.UP*3.2,"text":"Double time!","life":1.3,"strong":true})
	for i in 3: game.flair.wave(middle,["fff2d8","ffd27a","9fe8ff"][i],9.0+3*i,.6+.2*i)
	game.flair.quake(middle,game.element,2.0)
	game.flair.rush(1.0)
	game.camera.punch(Vector3.DOWN,.9)
	game.sound.cue("win",1.3,-8)
	game.battle.brawl.slow_motion(1.2)
	for foe in game.battle.enemies:
		if foe.hp>0 and Map.flat(foe.position-middle).length()<16: foe.take_hit(70,game.element,Map.flat(foe.position-middle).normalized())

# --- The lens --------------------------------------------------------------------

func film(dt,boss,gap):
	share = move_toward(share,0.0 if carried else 1.0,dt*2.2)
	var k = .5*smoothstep(0,1,share)
	var a = hero(0).position
	var b = hero(1).position
	var far = Map.flat(b-a).length()
	var cam = game.camera
	cam.wide = lerpf(cam.wide,clampf((far-3.0)*.66,0,8.5)*2*k,1-exp(-dt*4))
	cam.follow(dt,a.lerp(b,k),lerpf(soul(0).position.y,soul(1).position.y,k),game.dash>0,boss,false,game.speed*(1-k),gap)
