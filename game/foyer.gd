extends RefCounted
## The title page: the landing, before anybody has pressed anything. One of you
## sits on the step under the bell. How many corners of the figure over it are
## lit, and which doors stand open, come from the open book.
const World = preload("res://game/saga_world.gd")
const Levels = preload("res://game/saga_levels.gd")
const Map = preload("res://game/chart.gd")
const PAGES = ["title","story","story_confirm","stories","bonus"]
const SEAT = -.22
const STEP = Vector3(1.9,0,4.7)
var saga
var game
var on = false
var clock = 0.0

func setup(owner):
	saga = owner
	game = saga.game

# Anywhere that was reached from the title still has the landing behind it.
func showing(): return on and (game.mode in PAGES or game.mode in ["help","guide","settings","keys","confirm"])

func open():
	if on: shut()
	on = true
	clock = 0.0
	saga.done = clampi(saga.read("done",0),0,saga.LAST+1)
	saga.corners = int(saga.read("corners",0))
	saga.level = saga.HUB
	saga.world = World.new()
	saga.add_child(saga.world)
	saga.world.setup(saga)
	Levels.new().build(saga.world,Levels.FOYER)
	saga.world.seal()
	Map.arenas.clear()
	game.stage = 0
	game.camera.obstacles = []
	game.spirit.spark.hide()
	game.blade.sheath.hide()
	game.blade.hand.hide()
	game.spirit.position.y = SEAT
	game.player.position = World.O+STEP+Vector3(0,0,.12)
	game.spirit.facing = Vector3(-.22,0,.97)
	game.spirit.face = -.22
	game.effects.last_band = -1.0
	for i in 2: tick(1/60.0)
	game.player.reset_physics_interpolation()
	game.camera.reset_physics_interpolation()

func shut():
	if not on: return
	on = false
	if saga.world:
		saga.world.free()
		saga.world = null
	game.spirit.spark.show()
	game.blade.show_blade()
	game.spirit.reset_pose()
	game.spirit.position.y = 0
	game.camera.obstacles = game.island.blocks
	# Tells the sky to go back to being the isles' own.
	game.effects.last_band = 100.0

func tick(dt):
	clock += dt
	saga.world.tick(dt)
	game.effects.ripple.hide()
	var s = game.spirit
	s.animate(dt,Vector3.ZERO,0,0)
	sit(s)
	film()

# Forearms on the knees, and the head lifted now and then towards the bell.
func sit(s):
	for j in 2:
		s.legs[j].rotation.x = -1.32
		s.legs[j].rotation.z = (j*2-1)*.12
		s.steps.knees[j].rotation.x = 1.26
		s.steps.ankles[j].rotation.x = .10
		s.arms[j].rotation.x = -.70
		s.arms[j].rotation.z = (j*2-1)*.06
		s.elbows[j].rotation.x = -.50
	s.sync_rig()

func film():
	var c = game.camera
	c.fov = 40
	var way = .5*sin(clock*.10)
	c.position = World.O+Vector3(-1.2+way,1.75+.08*sin(clock*.17),14.6)
	c.look_at(World.O+Vector3(-3.0+way*.3,3.25,0))
	RenderingServer.global_shader_parameter_set("view_arm",0.0)
	RenderingServer.global_shader_parameter_set("story_floor",0.0)
