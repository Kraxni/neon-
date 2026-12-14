extends RefCounted
## Shared geometry and materials. Static scenery is submitted in batches per island.
const PAINT = preload("res://art/isles.gdshader")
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
	for pair in [["orb",16],["bud",8],["pebble",5]]:
		var m = SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = pair[1]
		m.rings = pair[1]/2
		meshes[pair[0]] = m
	var box = BoxMesh.new()
	meshes["box"] = box
	for pair in [["disc",32,0.5],["stone",7,0.39],["bell",16,0.29],["peak",7,0.0],["drop",12,0.1],["needle",4,0.0]]:
		var m = CylinderMesh.new()
		m.radial_segments = pair[1]
		m.rings = 0
		m.top_radius = pair[2]
		m.bottom_radius = 0.5
		m.height = 1.0
		meshes[pair[0]] = m
	for pair in [["hoop",0.41],["line",0.483]]:
		var m = TorusMesh.new()
		m.inner_radius = pair[1]
		m.outer_radius = 0.5
		m.rings = 40
		m.ring_segments = 6
		meshes[pair[0]] = m

func node(parent, p = Vector3.ZERO):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func material(tint, mode):
	var key = str(tint,"/",mode)
	if not materials.has(key):
		var mat = ShaderMaterial.new()
		mat.shader = PAINT
		mat.set_shader_parameter("finish",mode)
		mat.set_shader_parameter("dye",Color(tint))
		materials[key] = mat
	return materials[key]

func part(parent, mesh, pos, size, tint, mode = 0, rot = Vector3.ZERO):
	var n = MeshInstance3D.new()
	n.mesh = meshes[mesh]
	n.material_override = material(tint,mode)
	if mode in [LIT, SPARK]:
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

func flush(parent):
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
		if batch[1] in [LIT,LEAF,FALL,SPARK]:
			n.cast_shadow = 0
	batches.clear()
