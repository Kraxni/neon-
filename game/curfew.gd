extends Node
## How the day ends, once somebody has decided. The rope and its one stroke, or
## the door. It plays by itself, can be hurried, and the page comes after.
const Figure = preload("res://game/figure.gd")
const Likeness = preload("res://game/likeness.gd")
const Map = preload("res://game/chart.gd")
const HOLD = [.05,1.54,.36,0,88,0,0,-8,0,-.2,.2,0,0,1]
const PULL = [.05,.84,.38,0,88,0,0,26,0,1.15,.45,0,0,1]
const STROKE = 3.35
const OVER = {"rope":10.2,"way":6.6}
const TINTS = ["ff8a4a","7fd8f0","a8d85a","cfc4ff"]
const DAWN = {"horizon":"ffe4bc","zenith":"86aed6","lamp":"ffe2ae","ambient":"e8e2ea"}
const NIGHT = {"horizon":"3a2c3c","zenith":"0c0a1a","lamp":"a88a90","ambient":"8f86a4"}
var game
var saga
var kind = ""
var act = ""
var age = 0.0
var then = Callable()
var over = false
var rung = false
var gone = false
var fig = Figure.new()
var spot = Vector3.ZERO
var start = Vector3.ZERO
var eye = Vector3.ZERO
var turn = Quaternion.IDENTITY
var lens = 54.0
var before = {}
var double = null
var others = []
var voice = null

func setup(owner_,what,next):
	saga = owner_
	game = saga.game
	kind = what
	then = next
	act = "way" if what=="keep" else "rope"
	for item in saga.world.props:
		if item.kind==act: spot = item.p
		if item.kind=="gathered": others.append(item.node)
	start = game.player.position
	eye = game.camera.global_position
	turn = game.camera.global_basis.get_rotation_quaternion()
	lens = game.camera.fov
	var fx = game.effects.palette
	for key in ["horizon","zenith","lamp","night","lamp_size"]: before[key] = fx.get_shader_parameter(key)
	before.ambient = game.island.environment.ambient_light_color
	before.sun = game.island.sun.light_color
	before.energy = game.island.sun.light_energy
	before.haze = Color(saga.HORIZON[saga.level])
	fx.set_shader_parameter("toll_dir",(saga.world.knell.heart()).normalized())
	game.sound.story.hush = OVER[act]
	if game.sound.effects_level>0 and not game.sound.silent_driver and act=="rope":
		voice = AudioStreamPlayer.new()
		voice.stream = preload("res://audio/story/knell.ogg")
		add_child(voice)

func skip():
	if age>.6: finish()

func finish():
	if over: return
	over = true
	if act=="rope" and not rung: age = OVER[act]
	then.call()

func span(a,b): return smoothstep(a,b,age)

func tick(dt):
	if over:
		# The light stays where it got to while it is being read.
		light()
		return
	age += dt
	RenderingServer.global_shader_parameter_set("view_arm",.4)
	RenderingServer.global_shader_parameter_set("spirit_pos",game.player.position)
	if act=="rope": pull(dt)
	else: leave(dt)
	light()
	if age>=OVER[act]: finish()

func stand(to,dt,by):
	var was = game.player.position
	var k = span(0,by)
	var p = start.lerp(to,k)
	game.player.position = p
	game.player.reset_physics_interpolation()
	var go = (p-was)/maxf(dt,.001)
	if go.length()>.3: game.spirit.facing = Map.flat(go).normalized()
	return go

func look_to(way,dt):
	var f = game.spirit.facing
	game.spirit.facing = Vector3.BACK.rotated(Vector3.UP,lerp_angle(atan2(f.x,f.z),atan2(way.x,way.z),1-exp(-dt*9)))

func pull(dt):
	var at = spot+Vector3(-.03,0,.37)
	var go = stand(at,dt,.8)
	if age>.6: look_to(Vector3.FORWARD,dt)
	game.spirit.animate(dt,go,0,0)
	# Up on the toes, down with everything, and it takes the arms back up.
	var down = span(1.75,2.35)*(1-.78*span(2.9,3.8))
	fig.now = fig.mix(HOLD,PULL,down)
	var grip = span(.7,1.25)*(1-span(6.2,7.0))
	if grip>0: fig.apply(game.spirit,fig.now,grip,0)
	game.spirit.sync_rig()
	saga.world.cord.position.y = -.62*down*grip
	if age>1.75 and age-dt<=1.75: game.sound.cue("plate",.55,-10)
	var bell = saga.world.knell
	bell.near = move_toward(bell.near,1.0,dt*.4)
	# It answers late. Something that size has to think about it.
	bell.swing = .30*span(2.2,3.3)*sin((age-2.2)*2.35)*exp(-maxf(0,age-STROKE)*.16)
	if age>=STROKE and not rung: stroke()
	if rung: ripple(dt)
	if kind=="back" and age>6.7: spend(dt)
	var hero = game.player.position
	var k = span(1.9,3.7)
	var high = span(3.2,5.6)
	var a = [hero+Vector3(2.35,.72,1.25),hero+Vector3(-.25,1.35,-.42)]
	# With the other four there it has to look in from the gap they leave.
	if not others.is_empty(): a = [hero+Vector3(-.25,1.05,4.1),hero+Vector3(0,1.45,0)]
	var b = [hero+Vector3(.9,.42,5.6+1.2*high),hero+Vector3(.15,2.6+.5*high,0)]
	aim(a[0].lerp(b[0],k),a[1].lerp(b[1],k),lerpf(46,58,k),span(0,1.0))

func stroke():
	rung = true
	if voice:
		voice.volume_db = game.sound.gain_db(game.sound.effects_level)-1.0
		voice.play()
	if not game.camera.still_view: game.camera.shake = .3
	var hero = game.player.position
	for i in 4: game.flair.add(game.flair.RING,hero+Vector3.UP*.1,TINTS[i],.6,1.1+.3*i,Vector3.ZERO,9.0,0)

func ripple(dt):
	var since = age-STROKE
	for i in 4:
		var due = .55+.42*i
		if since>=due and since-dt<due:
			var hero = game.player.position
			game.flair.wave(hero,TINTS[i],3.4,1.1)
			for j in 14:
				var a = j*TAU/14+i
				game.flair.add(game.flair.LINE,hero+Vector3(cos(a)*.7,.25,sin(a)*.7),TINTS[i],.05,.8,Vector3(cos(a)*2.4,3.2+1.3*sin(j*2.1),sin(a)*2.4),.5,1.2,-1.0,6)
			if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.12)
			# Whoever has a hand on the rope beside you is you, from then on.
			if i<others.size():
				others[i].want = 1.0
				others[i].pace = .8
				game.flair.lance(others[i].position+Vector3.UP,(hero-others[i].position).normalized(),1.8,i)
	for other in others: other.tick(dt)

# To ring is to be spent.
func spend(dt):
	var hero = game.player.position
	if double==null:
		double = Likeness.new()
		saga.world.add_child(double)
		double.setup(game,"ffe9b8",-1)
		double.position = hero
		double.rotation.y = atan2(-game.spirit.facing.x,-game.spirit.facing.z)+PI
		double.pace = 3.0
		double.want = .12
	if double.gone<.2 and not gone:
		gone = true
		game.spirit.visible = false
		double.want = 1.0
		double.pace = .42
	double.tick(dt)
	if gone and double.visible and Engine.get_physics_frames()%2==0:
		var p = hero+Vector3(randf_range(-.3,.3),randf_range(.1,1.5),randf_range(-.25,.25))
		game.flair.add(game.flair.GLOW,p,"fff0c4",randf_range(.05,.13),randf_range(.9,1.7),Vector3(randf_range(-.3,.3),randf_range(.8,2.0),randf_range(-.3,.3)),.5,.6)

func leave(dt):
	var door = spot-Vector3(0,0,1.0)
	var to = door+Vector3(0,0,-.05)
	var side = door+Vector3(0,0,2.6)
	var was = game.player.position
	# Round the rope, then straight on. Nobody looks back.
	var p = start.lerp(side,span(0,2.0)).lerp(to,smoothstep(1.5,4.0,age))
	game.player.position = p
	game.player.reset_physics_interpolation()
	var go = (p-was)/maxf(dt,.001)
	if go.length()>.3: game.spirit.facing = Map.flat(go).normalized()
	game.spirit.animate(dt,go,0,0)
	game.spirit.sync_rig()
	if p.z<door.z+.16: game.spirit.visible = false
	var lit = saga.world.threshold
	if lit: lit.scale.x = maxf(.004,1.9*(1-span(4.2,4.9)))
	if age>4.8 and age-dt<=4.8: game.sound.cue("plate",.5,-6)
	saga.world.knell.fade(1-span(4.6,6.2))
	aim(door+Vector3(2.3,1.0,8.6-.9*span(1,5)),door+Vector3(0,2.5,0),52,span(0,1.6))

func aim(from,at,wide,k):
	var c = game.camera
	c.shake = maxf(0,c.shake-.011)
	var way = Basis.looking_at(at-from).get_rotation_quaternion()
	var jolt = way*Vector3(sin(age*51),cos(age*59),0)*c.shake*.5
	c.global_position = eye.lerp(from,k)+jolt
	c.global_basis = Basis(turn.slerp(way,k))
	c.fov = lerpf(lens,wide,k)

func light():
	var fx = game.effects.palette
	var env = game.island.environment
	var sun = game.island.sun
	var to = DAWN if act=="rope" else NIGHT
	var k = span(STROKE+1.9,OVER.rope-.6) if act=="rope" else .92*span(4.0,OVER.way)
	fx.set_shader_parameter("horizon",before.horizon.lerp(Color(to.horizon),k))
	fx.set_shader_parameter("zenith",before.zenith.lerp(Color(to.zenith),k))
	fx.set_shader_parameter("lamp",before.lamp.lerp(Color(to.lamp),k))
	fx.set_shader_parameter("night",lerpf(before.night,0.0 if act=="rope" else 1.0,k))
	fx.set_shader_parameter("lamp_size",before.lamp_size*(1-.25*k if act=="rope" else 1-.6*k))
	fx.set_shader_parameter("toll",age-STROKE if rung else -1.0)
	env.ambient_light_color = before.ambient.lerp(Color(to.ambient),k)
	RenderingServer.global_shader_parameter_set("story_haze",before.haze.lerp(Color(to.horizon),k))
	var tint = before.sun.lerp(Color(to.lamp),k)
	if rung:
		# Each of the four goes over the ground in its own colour.
		for i in 4:
			var near = age-STROKE-.55-.42*i
			if near>-.2 and near<.7: tint = tint.lerp(Color(TINTS[i]),.75*smoothstep(-.2,0,near)*(1-smoothstep(0,.7,near)))
		saga.world.knell.fade(1-.8*span(STROKE+3.2,OVER.rope-.5))
	sun.light_color = tint
	sun.light_energy = before.energy*lerpf(1.0,1.35 if act=="rope" else .30,k)

# Everything as it was, for whoever comes up here again.
func restore():
	game.spirit.visible = true
	game.effects.last_band = 0
	game.effects.palette.set_shader_parameter("toll",-1.0)
