extends Node3D
## Behind the dark, before anybody may move: every light and every effect a
## fight can throw at the screen is drawn once, too small to be seen, and the
## figures of the hour are taken off the shelf. A graphics card prepares a thing
## the first time it is asked for it, and that must never be in mid-swing.
const Foe = preload("res://game/foe.gd")
const Fuse = preload("res://game/fuse.gd")
const Champion = preload("res://game/champion.gd")
const Wreck = preload("res://game/wreck.gd")
const Sinew = preload("res://game/sinew.gd")
const Sheer = preload("res://game/sheer.gd")
const Cast = preload("res://game/saga_cast.gd")
const EFFECTS = ["sheet","flair","slash","silk","telegraph","bolt","mote","ghost","blaze","spill","lull","undone","steam","bubble","echo",
	"clay","clay_sheer","isles","isles_sheer","foliage","forge","heartfire","reef","light_eyes","pool","wing","likeness","staff","rift","gloom"]
# Drawn many at a time from one list, which is a program of its own.
const CROWDS = ["flair","mote","clay","isles","foliage","forge","heartfire","reef"]
# Seconds the dark may last, however slow the machine is.
const PATIENCE = 5.0
# Microseconds of work before the next picture.
const BUSY = 30000
const SPECK = Vector3.ONE*.0008
var game
var steps = []
var props = []
var lamp
var eye
var glass
var since = 0.0
var on = false
var known = false
# Whoever has been met stays off the shelf.
static var kept = {}
# Set by whoever wants it even where nothing is shown.
var forced = false

func setup(world):
	game = world
	set_process(false)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	lamp = OmniLight3D.new()
	lamp.shadow_enabled = false
	lamp.light_energy = .002
	lamp.visible = false
	add_child(lamp)
	eye = Camera3D.new()
	eye.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(eye)

func wanted(): return forced or DisplayServer.get_name()!="headless" and not game.options.clarity.held

func busy(): return on and wanted()

# What no hour changes: once, while the title is still dark.
func effects():
	if known or not wanted(): return
	known = true
	steps.append(func(): light(1.6))
	for i in range(0,EFFECTS.size(),2):
		steps.append(func(): return effect(EFFECTS.slice(i,i+2)))
	steps.append(shapes)
	steps.append(func(): for paint in [Cast.skin(),Cast.skin(true),game.kit.material("ffffff",0)]: Sheer.twin(paint))
	steps.append(veil)
	begin()

# Who will be met here, and what breaks.
func hour():
	if not wanted(): return
	# Once round the hero, and once at whatever the first fight is fought on.
	var here = game.player.global_position+Vector3.UP*1.6
	for lit in [false,true]:
		for i in 3: steps.append(func(): return look_from(here+Vector3(sin(i*TAU/3),.5,cos(i*TAU/3))*5.0,here,lit))
		for a in game.saga.world.arenas.slice(0,2): steps.append(func(): return look_from(a.center+Vector3(0,5,9),a.center,lit))
	for look in faces():
		steps.append(func(): figure(look))
	for shape in ["crate","urn0","urn1","urn2","slab_"+game.saga.world.hour_key()]:
		steps.append(func(): Wreck.cut(shape))
	begin()

func faces():
	var found = {}
	for a in game.saga.world.arenas:
		if a.get("boss","") in Champion.LOOKS: found["boss_"+Champion.LOOKS[a.boss][0]] = true
		for wave in a.waves:
			for e in wave:
				if Foe.ROLES.has(e[2]): found["foe_"+Foe.ROLES[e[2]][0]] = true
				elif e[2]==game.saga.FUSEWICK: found["foe_fuse"] = true
	return found.keys()

func begin():
	since = 0.0
	on = true
	set_process(true)

func _process(dt):
	since += dt
	clear()
	if steps.is_empty() or since>PATIENCE or not wanted():
		steps.clear()
		lamp.visible = false
		on = false
		game.camera.make_current()
		set_process(false)
		return
	# What only the processor has to do goes together; a picture has a frame to itself.
	var from = Time.get_ticks_usec()
	while not steps.is_empty() and Time.get_ticks_usec()-from<BUSY:
		if steps.pop_front().call(): return

func clear():
	for n in props: n.queue_free()
	props.clear()
	if glass: glass.queue_free()
	glass = null

func look_from(p,at,lit):
	eye.far = game.camera.far
	eye.fov = game.camera.fov
	eye.look_at_from_position(p,at)
	eye.make_current()
	lamp.global_position = p
	lamp.omni_range = 60.0
	lamp.visible = lit
	return true

func light(far):
	lamp.global_position = game.camera.global_position-game.camera.global_basis.z
	lamp.omni_range = far
	lamp.visible = true

# The bodies the sheets are cut from, and the list all the small things share.
func shapes():
	var sheets = game.flair.sheets
	for z in [-1.0,-6.0]:
		for id in sheets.shapes: show_mesh(sheets.shapes[id],sheets.coat,z)
		for list in [game.flair.bits,game.battle.motes]:
			show_crowd(list.multimesh.mesh,list.material_override,z,list.multimesh.use_custom_data)

func show_mesh(mesh,paint,z):
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = paint
	hold(n,z)

func show_crowd(mesh,paint,z,extra=false):
	var n = MultiMeshInstance3D.new()
	n.multimesh = MultiMesh.new()
	n.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	n.multimesh.use_colors = true
	n.multimesh.use_custom_data = extra
	n.multimesh.mesh = mesh
	n.multimesh.instance_count = 1
	n.multimesh.set_instance_transform(0,Transform3D.IDENTITY)
	n.material_override = paint
	hold(n,z)

# One within reach of the light and one that is not.
func effect(list):
	for id in list: draw(id)
	return true

func draw(id):
	var paint = ShaderMaterial.new()
	paint.shader = load("res://art/%s.gdshader"%id)
	for z in [-1.0,-6.0]:
		show_mesh(game.kit.meshes.box,paint,z)
		if id in CROWDS: show_crowd(game.kit.meshes.box,paint,z)

func hold(n,z):
	add_child(n)
	n.global_transform = get_viewport().get_camera_3d().global_transform*Transform3D(Basis.from_scale(SPECK),Vector3(0,0,z))
	props.append(n)

# The one that lies over the whole picture.
func veil():
	glass = ColorRect.new()
	glass.size = Vector2.ONE*2
	glass.material = game.flair.screen.material
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.flair.screen.get_parent().add_child(glass)
	return true

func figure(look):
	if not kept.has(look): kept[look] = load("res://art/story/%s.glb"%look)
	var n = kept[look].instantiate()
	var joints = {}
	for m in n.find_children("*","Node3D",true,false):
		joints[String(m.name)] = m
		if not m is MeshInstance3D: continue
		var held = m.mesh.surface_get_material(0)
		m.material_override = Cast.painted(held.albedo_texture) if held is BaseMaterial3D and held.albedo_texture else Cast.skin()
	for id in ["arm_l_mesh","arm_r_mesh"]:
		if joints.has(id): Foe.furthest(joints[id].mesh)
	hold(n,-1.0)
	Sinew.new().wear(look,joints)
	Wreck.cut(look)
