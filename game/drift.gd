extends MultiMeshInstance3D
## What hangs in the air: ash, bubbles, seeds, rain that stopped. One thing to draw, whatever it is.
const Map = preload("res://game/chart.gd")
const AIR = {
	# Nobody's day in particular: petals.
	99:{"count":44,"form":0,"wind":Vector3(.35,-1.0,.1),"sway":.9,"size":Vector2(.05,.10),"stretch":1.7,"turning":1.0,"first":"ffbd96","second":"ff91a6"},
	-1:{"count":70,"form":2,"wind":Vector3(.05,.06,0),"sway":.8,"size":Vector2(.05,.12),"twinkle":.7,"first":"ffdca0b0","second":"c8c0ffa0","glow":Vector2(1,1)},
	0:{"count":130,"form":0,"wind":Vector3(.55,-.32,.12),"sway":.7,"size":Vector2(.018,.055),"stretch":1.3,"turning":.7,"first":"f0d9ccd0","second":"ff9a52","glow":Vector2(0,.8)},
	1:{"count":90,"form":3,"wind":Vector3(.06,.50,0),"sway":.45,"size":Vector2(.025,.11),"turning":0.0,"first":"dcfff6c8","second":"b4f0eab0","glow":Vector2(.6,.6)},
	2:{"count":90,"form":0,"wind":Vector3(.60,-.22,.18),"sway":1.1,"size":Vector2(.022,.07),"stretch":2.0,"turning":.8,"first":"e6e8b4","second":"9fb04e","glow":Vector2(.3,0)},
	# A storm somebody stopped. It is still raining; it just does not come down.
	3:{"count":520,"form":1,"wind":Vector3.ZERO,"sway":.05,"size":Vector2(.010,.021),"stretch":15.0,"twinkle":.25,"part":1.5,"first":"e4eeff","second":"c4d2fad0","glow":Vector2(.55,.55)},
	4:{"count":110,"form":2,"wind":Vector3(.03,.10,.02),"sway":1.0,"size":Vector2(.05,.14),"twinkle":1.0,"first":"ffe3a4","second":"aab4ffc0","glow":Vector2(1,1)},
	# Here the ash goes back up to where it came from.
	5:{"count":130,"form":0,"wind":Vector3(.04,.46,.02),"sway":.35,"size":Vector2(.016,.055),"stretch":1.3,"turning":.6,"first":"2e2a3ae0","second":"8d879cc0"},
	6:{"count":130,"form":2,"wind":Vector3(.25,.80,.05),"sway":.8,"size":Vector2(.045,.13),"twinkle":.5,"first":"ffb765","second":"ff7d4a","glow":Vector2(1,1)}}
var game
var paint = ShaderMaterial.new()
var hour = 1000
var clock = 0.0

func setup(world):
	game = world
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = QuadMesh.new()
	multimesh.instance_count = AIR.values().map(func(a): return a.count).max()
	for i in multimesh.instance_count: multimesh.set_instance_transform(i,Transform3D.IDENTITY)
	paint.shader = preload("res://art/drift.gdshader")
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3.ONE*-4000,Vector3.ONE*8000)

func wear(which):
	hour = which
	var air = AIR[which]
	multimesh.visible_instance_count = air.count
	for pair in [["form",0],["wind",Vector3.ZERO],["sway",.5],["size",Vector2(.03,.07)],["stretch",1.0],["turning",1.0],["twinkle",0.0],["part",0.0],["glow",Vector2.ZERO]]: paint.set_shader_parameter(pair[0],air.get(pair[0],pair[1]))
	for id in ["first","second"]: paint.set_shader_parameter(id,Color(air[id]))

func tick(dt):
	visible = not game.low
	if not visible: return
	clock += dt
	var which = game.saga.level if game.saga.active else -1 if game.saga.foyer.on else 99
	if not AIR.has(which): which = 99
	if which!=hour: wear(which)
	paint.set_shader_parameter("clock",clock)
	var lens = get_viewport().get_camera_3d()
	if lens: paint.set_shader_parameter("middle",lens.global_position-lens.global_basis.z*11.0)
