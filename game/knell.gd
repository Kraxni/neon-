extends Node3D
## The bell. One thing hangs in the sky of every hour, always as far away, and
## each hour has done something else to it. Look at it long enough and there is
## a line in the margin; nobody says what follows from the seven of them.
const FAR = 76.0
# bearing from the way ahead, height of the lip, size, lean, how solid, foot of the mist, what hangs on it
const HOURS = [
	{"turn":-.40,"lip":-5.0,"size":12.5,"lean":Vector3(.05,.4,-.05),"body":0.6,"foot":-.10,"with":["Chains"]},
	{"turn":.46,"lip":-8.0,"size":16.0,"lean":Vector3(.16,.9,.34),"body":0.56,"foot":.05,"with":["Weed"]},
	{"turn":-.44,"lip":-6.0,"size":13.0,"lean":Vector3(.0,.2,.03),"body":0.62,"foot":-.15,"with":["Roots"]},
	{"turn":.42,"lip":-3.5,"size":12.0,"lean":Vector3(-.06,.3,-.26),"body":0.62,"foot":-.25,"with":["Bolt","Chains"]},
	{"turn":-.42,"lip":-4.0,"size":11.5,"lean":Vector3(.0,.0,.0),"body":0.66,"foot":-.4,"with":["Halo"]},
	{"turn":.40,"lip":-5.0,"size":13.0,"lean":Vector3(.0,.0,.0),"body":1.0,"foot":-.5,"with":["Chains"]},
	{"turn":-.36,"lip":-6.0,"size":17.0,"lean":Vector3(-.22,.0,.10),"body":0.66,"foot":-.45,"with":["Broken"]},
]
const LONG = 2.4
var game
var saga
var level = 0
var card
var paint
var held = 0.0
var near = 0.0
var clock = 0.0
var swing = 0.0

func setup(world):
	saga = world.saga
	game = world.game
	level = saga.level
	card = HOURS[level]
	paint = ShaderMaterial.new()
	paint.shader = preload("res://art/knell.gdshader")
	paint.set_shader_parameter("deep",Color(saga.ZENITH[level]).lerp(Color(saga.HORIZON[level]),.22))
	paint.set_shader_parameter("lamp",Color(saga.LAMPS[level][0]))
	paint.set_shader_parameter("body",card.body)
	paint.set_shader_parameter("foot",card.foot)
	paint.set_shader_parameter("missing",float(level==5))
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var root = load("res://art/story/knell.glb").instantiate()
	for n in root.get_children():
		if n.name!="Bell" and not String(n.name) in card.with: continue
		root.remove_child(n)
		n.owner = null
		add_child(n)
		n.material_override = paint
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 16000.0
	root.free()
	place()

# Which way it lies from wherever the lens is.
func bearing(): return Vector3(sin(card.turn),0,-cos(card.turn))

# From the top of the last stairs it stands in the empty frame, all of it.
func summit(): return smoothstep(.80,.97,near) if level==6 else 0.0

func lip(): return lerpf(card.lip,3.0,summit())-1.5*near*(1-summit())

func heart(): return bearing()*FAR+Vector3.UP*(lip()+card.size*.75)

func fade(k): paint.set_shader_parameter("seen",k)

func place():
	# Nobody gets to it. It only looks as though somebody might.
	var up = summit()
	var size = card.size*(1.0+.22*near)*lerpf(1.0,.94,up)
	var sway = Vector3(.012*sin(clock*.23),0,.030*sin(clock*.17)+swing)
	basis = Basis.from_euler(card.lean*(1-up)+sway)*Basis.from_scale(Vector3.ONE*size)
	# It swings from the beam, not from the middle.
	var beam = Vector3.UP*2.13*size
	position = bearing()*FAR+Vector3.UP*lip()+beam-Basis.from_euler(Vector3(0,0,swing))*beam

func tick(dt):
	clock += dt
	near = move_toward(near,saga.world.progress(),dt*.02)
	place()
	regard(dt)

# Nothing in the way of it, nothing going on, and not looking anywhere else.
func regard(dt):
	var tag = "bell%d"%level
	if tag in saga.bonds: return
	var lens = game.camera
	var at = heart().normalized()
	var on = saga.arena==null and saga.margin_time<=0 and game.message_time<=0 and lens.sitter==null and (-lens.global_basis.z).dot(at)>.93
	held = held+dt if on else maxf(0,held-dt*2)
	if held<LONG: return
	saga.bonds.append(tag)
	saga.note(saga.Script_.BELL[level],6.5)
	game.sound.cue("tinkle",.5,-9)
