extends RefCounted
## The title page: the Waiting Room, before anybody has pressed anything. Two
## of them are waiting on either side of an empty chair. Who else is in the
## room, which doors are lit and whose chair is empty come from the open book.
const World = preload("res://game/saga_world.gd")
const Levels = preload("res://game/saga_levels.gd")
const Map = preload("res://game/chart.gd")
const PAGES = ["title","story","story_confirm","stories","bonus"]
const SEAT = .60
const CHAIRS = [Vector3(1.15,0,4.7),Vector3(2.75,0,4.45),Vector3(4.35,0,4.7)]
var saga
var game
var on = false
var wick = null
var clock = 0.0
# 1 when there is nobody in the third chair, only what she left on it.
var alone = false

func setup(owner):
	saga = owner
	game = saga.game

# Anywhere that was reached from the title still has the room behind it.
func showing(): return on and (game.mode in PAGES or game.mode in ["help","guide","settings","keys","confirm"])

func open():
	if on: shut()
	on = true
	clock = 0.0
	saga.done = clampi(saga.read("done",0),0,saga.LAST+1)
	saga.level = saga.HUB
	saga.world = World.new()
	saga.add_child(saga.world)
	saga.world.setup(saga)
	Levels.new().build(saga.world,Levels.FOYER)
	saga.world.seal()
	Map.arenas.clear()
	alone = saga.done in [5,6]
	wick = null
	if not alone:
		wick = saga.cast.make("wick",saga.world)
		wick.turn = false
		wick.scale = Vector3.ONE*.62
	game.stage = 0
	game.camera.obstacles = []
	game.spirit.spark.hide()
	game.spirit.position.y = SEAT
	game.player.position = World.O+CHAIRS[0]+Vector3(0,0,.12)
	game.spirit.facing = Vector3(.16,0,.98)
	game.spirit.face = .16
	game.effects.last_band = -1.0
	for i in 2: tick(1/60.0)
	game.player.reset_physics_interpolation()
	game.camera.reset_physics_interpolation()

func shut():
	if not on: return
	on = false
	wick = null
	if saga.world:
		saga.world.free()
		saga.world = null
	game.spirit.spark.show()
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
	if wick:
		wick.position = World.O+CHAIRS[2]+Vector3(0,.92+.05*sin(clock*1.7),.10)
		wick.rotation = Vector3(0,-.28+.10*sin(clock*.41),.05*sin(clock*1.1))
		wick.tick(dt,Vector3.ZERO)
	film()

# Feet off the floor, and one of them cannot keep still.
func sit(s):
	for j in 2:
		s.legs[j].rotation.x = -1.32
		s.legs[j].rotation.z = (j*2-1)*.10
		s.steps.knees[j].rotation.x = 1.12+.24*sin(clock*2.1+j*2.4)
		s.steps.ankles[j].rotation.x = .16
		s.arms[j].rotation.x = -.46
		s.arms[j].rotation.z = (j*2-1)*.10
		s.elbows[j].rotation.x = -.62
	s.sync_rig()

func film():
	var c = game.camera
	c.fov = 40
	var way = .5*sin(clock*.16)
	c.position = World.O+Vector3(1.1+way,1.75+.10*sin(clock*.23),13.1)
	c.look_at(World.O+Vector3(.12+way*.3,2.02,0))
	RenderingServer.global_shader_parameter_set("view_arm",0.0)
	RenderingServer.global_shader_parameter_set("story_floor",0.0)
