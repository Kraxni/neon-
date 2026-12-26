extends RefCounted
## Shared geometry and materials. Static scenery is submitted in batches per island.
const REEF = preload("res://art/reef.gdshader")
const FORGE = preload("res://art/forge.gdshader")
const HEARTFIRE = preload("res://art/heartfire.gdshader")
const PAINT = preload("res://art/isles.gdshader")
const FOLIAGE = preload("res://art/foliage.gdshader")
const LIBRARIES = [preload("res://art/isle_meshes.glb"),preload("res://art/husk_meshes.glb"),preload("res://art/west_meshes.glb"),preload("res://art/crossings.glb"),preload("res://art/tidevault.glb")]
const CLAY = 40
# The same clay underfoot, kept quieter than whoever fights on it.
const POOL = 42
const FALLS = 43
const TREAD = 41
const LIT = 1
const TURF = 2
const LEAF = 3
const FALL = 4
const SPARK = 5
const CANOPY = 6
var meshes := {}
var materials := {}
var batches := {}

func _init():
	for pack_scene in LIBRARIES:
		var library = pack_scene.instantiate()
		for piece in library.find_children("*","MeshInstance3D",true,false):
			meshes[String(piece.name)] = piece.mesh
		library.free()
	for pair in [["orb",28],["bud",16],["pebble",10]]:
		var m = SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = pair[1]
		m.rings = pair[1]/2
		meshes[pair[0]] = m
	for id in ["roseleaf","tidefin"]: meshes[id] = load("res://art/%s.obj"%id)
	var box = BoxMesh.new()
	meshes["box"] = box
	for pair in [["disc",64,0.5],["stone",18,0.39],["bell",32,0.29],["peak",18,0.0],["drop",24,0.1],["needle",8,0.0]]:
		var m = CylinderMesh.new()
		m.radial_segments = pair[1]
		m.rings = 0
		m.top_radius = pair[2]
		m.bottom_radius = 0.5
		m.height = 1.0
		meshes[pair[0]] = m
	for pair in [["hoop",0.41],["line",0.483],["thread",0.4955]]:
		var m = TorusMesh.new()
		m.inner_radius = pair[1]
		m.outer_radius = 0.5
		m.rings = 128
		m.ring_segments = 8
		meshes[pair[0]] = m

func learn(path,prefix):
	# Sculpted sets are large, so each story hour brings only its own.
	if meshes.has(prefix+({"Prop":"Crate","Ride":"Saucer"}.get(prefix,"Ring"))): return
	for key in meshes.keys():
		if prefix.begins_with("Land") and key.begins_with("Land"): meshes.erase(key)
	var library = load(path).instantiate()
	for piece in library.find_children("*","MeshInstance3D",true,false): meshes[prefix+String(piece.name).get_slice("_",0)] = piece.mesh
	library.free()

func node(parent, p = Vector3.ZERO):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func material(tint, mode):
	var key = str(tint,"/",mode)
	if not materials.has(key) and mode in [CLAY,TREAD]:
		var clay = ShaderMaterial.new()
		clay.shader = preload("res://art/clay.gdshader")
		clay.set_shader_parameter("scenery",true)
		clay.set_shader_parameter("surfaces",preload("res://art/surfaces.png"))
		clay.set_shader_parameter("swell",.035)
		if mode==TREAD: clay.set_shader_parameter("tread",1.0)
		materials[key] = clay
	if not materials.has(key) and mode in [POOL,FALLS]:
		var water = ShaderMaterial.new()
		water.shader = preload("res://art/pool.gdshader")
		water.set_shader_parameter("falling",mode==FALLS)
		water.set_shader_parameter("dye",Color(tint))
		materials[key] = water
	if not materials.has(key):
		var mat = ShaderMaterial.new()
		mat.shader = FOLIAGE if mode in [8,9,10,11,23] else PAINT
		if mode>=13 and mode<=16: mat.shader = HEARTFIRE
		if mode>=17 and mode<=22: mat.shader = FORGE
		if mode>=25: mat.shader = REEF
		mat.set_shader_parameter("finish",mode)
		mat.set_shader_parameter("dye",Color(tint))
		materials[key] = mat
	return materials[key]

func part(parent, mesh, pos, size, tint, mode = 0, rot = Vector3.ZERO):
	var n = MeshInstance3D.new()
	n.mesh = meshes[mesh]
	n.visibility_range_end = 47 if size.length()<1.8 else 66
	n.material_override = material(tint,mode)
	if mode>=27 or mode in [LIT,SPARK,13,14,15,16,19,20,21,22,24] or size.length()<.39:
		n.cast_shadow = 0
	parent.add_child(n)
	n.transform = Transform3D(Basis.from_euler(rot).scaled_local(size),pos)
	return n

func add(mesh, pos, size, tint, mode = 0, rot = Vector3.ZERO):
	var key = mesh+str(mode)
	if not batches.has(key):
		batches[key] = [mesh,mode,[],[]]
	var basis = rot if rot is Basis else Basis.from_euler(rot)
	batches[key][2].append(Transform3D(basis.scaled_local(size),pos))
	batches[key][3].append(Color(tint))

func beam(mesh,a,b,w,tint,mode = 0,depth = 0.0):
	var basis = Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	add(mesh,(a+b)*0.5,Vector3(w,a.distance_to(b),depth if depth else w),tint,mode,basis)

func flush(parent, distant = false):
	for batch in batches.values():
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = meshes[batch[0]]
		mm.instance_count = batch[2].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batch[2][i])
			mm.set_instance_color(i,batch[3][i])
		var n = MultiMeshInstance3D.new()
		parent.add_child(n)
		n.multimesh = mm
		n.material_override = material("ffffff",batch[1])
		if not distant:
			n.visibility_range_end = 37 if batch[1] in [LEAF,8,9] or batch[0]=="pebble" else (130 if batch[1] in [CLAY,TREAD] else 76)
		if distant or (batch[1]>=27 and not batch[1] in [CLAY,TREAD]) or batch[1] in [LIT,LEAF,FALL,SPARK,8,9,19,20,21,22,24] or batch[0] in ["pebble","PathStone"]:
			n.cast_shadow = 0
	batches.clear()

func pack(parent, exclude=[]):
	# Identical rigid pieces can share an instanced draw even on a moving joint.
	# Leave independently animated or re-tinted meshes under their own transforms.
	var pending = batches
	batches = {}
	var groups = {}
	for n in parent.get_children():
		if not n is MeshInstance3D or n in exclude: continue
		var mat = n.material_override
		var key = meshes.find_key(n.mesh)
		if not key or not mat is ShaderMaterial or mat.shader!=PAINT: continue
		var mode = mat.get_shader_parameter("finish")
		var group = key+str(mode)
		if not groups.has(group): groups[group]=[]
		groups[group].append(n)
	for group in groups:
		var nodes=groups[group]
		if nodes.size()<2: continue
		var batch = [meshes.find_key(nodes[0].mesh),nodes[0].material_override.get_shader_parameter("finish"),[],[]]
		for n in nodes:
			batch[2].append(n.transform)
			batch[3].append(n.material_override.get_shader_parameter("dye"))
			n.free()
		batches[group]=batch
	flush(parent)
	batches = pending
