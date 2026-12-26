extends Node3D
## It went wrong. Whatever was about to land goes out, the lens comes down to
## the one who fell, and a dial opens on the floor round them, running the wrong
## way. Nobody has to wait for any of it. When a ring is won the same dial opens,
## the right way round, and goes out by itself.
var game
var saga
var age = 0.0
var on = false
var cheer = -1.0
const CHEER = 3.0
var from = Transform3D.IDENTITY
var lens = 54.0
var dial = MeshInstance3D.new()
var paint = ShaderMaterial.new()
# What the hero was holding, standing in the floor beside them.
var left = null
var rest = Transform3D.IDENTITY
var sunk = 0.0
# Which way up each weapon stays standing: point first, or on its heel.
const POINT = [true,false,false,true]

func setup(owner_):
	saga = owner_
	game = saga.game
	paint.shader = preload("res://art/undone.gdshader")
	paint.render_priority = 6
	var sheet = PlaneMesh.new()
	sheet.size = Vector2(4.8,4.8)
	dial.mesh = sheet
	dial.material_override = paint
	dial.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dial.hide()
	add_child(dial)

func here(): return game.mode=="lost" and saga.active and saga.outing==null

func _physics_process(dt):
	if here(): sink(dt)
	elif on: rise()
	# Not while everybody is looking at a champion coming apart.
	elif cheer>=0 and game.camera.sitter==null: shine(dt)

func ring(big):
	if on: return
	cheer = 0.0
	dial.scale = Vector3.ONE*(1.75 if big else 1.15)
	paint.set_shader_parameter("way",1.0)
	paint.set_shader_parameter("tint",Color(game.Map.COLORS[game.element]).lerp(Color("fff0cc"),.62))

func shine(dt):
	if cheer==0:
		dial.global_position = game.player.position+Vector3.UP*.10
		dial.rotation.y = game.camera.global_rotation.y
		dial.show()
	cheer += dt
	paint.set_shader_parameter("age",cheer*1.5)
	paint.set_shader_parameter("gone",smoothstep(CHEER-1.0,CHEER,cheer))
	if cheer<CHEER: return
	cheer = -1.0
	dial.hide()

func rise():
	on = false
	age = 0.0
	dial.hide()
	if left: left.queue_free()
	left = null

# Let go of. It comes down beside them and stands there, shaking.
func plant():
	var blade = game.blade
	var tool = game.element
	blade.hand.hide()
	blade.twin.hide()
	blade.stow(false)
	left = game.kit.node(self,Vector3.ZERO)
	var ahead = game.spirit.facing.normalized()
	var turn = atan2(ahead.x,ahead.z)
	for side in ([1,-1] if tool==3 else [1]):
		var n = blade.forged(tool,left)
		var box = n.mesh.get_aabb()
		var down = box.end.y if POINT[tool] else -box.position.y
		var tip = Basis(Vector3.FORWARD,PI) if POINT[tool] else Basis.IDENTITY
		var lean = Basis.from_euler(Vector3(-.10,.5*side,-.17*side))
		var way = Basis(Vector3.UP,turn)*lean
		var at = Basis(Vector3.UP,turn)*Vector3(-.62*side,0,.16)
		n.transform = Transform3D(way*tip*n.basis,at+way*Vector3.UP*(down*n.scale.y-.10))
	left.global_position = game.player.position+Vector3.UP*.9
	left.hide()

func stick(dt):
	if left==null or age<.10: return
	left.show()
	var fall = clampf((age-.10)/.22,0,1)
	left.global_position = game.player.position+Vector3.UP*.9*(1-fall*fall)
	if fall>=1:
		if sunk==0: game.sound.cue("plate",1.5,-12)
		sunk += dt
		left.rotation.z = .035*sin(sunk*38)*exp(-sunk*5.5)

func sink(dt):
	var view = game.camera
	if not on:
		on = true
		cheer = -1.0
		age = 0.0
		dial.scale = Vector3.ONE
		paint.set_shader_parameter("way",-1.0)
		paint.set_shader_parameter("gone",0.0)
		paint.set_shader_parameter("tint",Color("ffdf9e"))
		from = view.global_transform
		lens = view.fov
		game.battle.numbers.clear()
		for foe in game.battle.enemies:
			if not is_instance_valid(foe): continue
			foe.tell.hide()
			foe.trace.hide()
		dial.global_position = game.player.position+Vector3.UP*.10
		dial.rotation.y = view.global_rotation.y
		dial.show()
		sunk = 0.0
		plant()
	age += dt
	paint.set_shader_parameter("age",age)
	stick(dt)
	if view.still_view: return
	var at = game.player.position+Vector3.UP*.6
	var back = ((from.origin-at)*Vector3(1,0,1)).normalized()
	if back==Vector3.ZERO: back = Vector3.BACK
	var k = 1.0-pow(1.0-minf(1.0,age/1.5),3)
	var eye = at+back.rotated(Vector3.UP,.10*k+.012*age)*lerpf(5.9,5.2,minf(1,age/9.0))+Vector3.UP*3.3
	view.global_position = from.origin.lerp(eye,k)
	view.global_basis = Basis(from.basis.get_rotation_quaternion().slerp(Basis.looking_at(at-Vector3.UP*.06-eye).get_rotation_quaternion(),k))
	view.fov = lerpf(lens,48.0,k)
