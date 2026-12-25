extends MeshInstance3D
## A tell belongs to its caster. Project the locked path over the actual island.
## Only rebuild on a new commitment, then change a single uniform per tick.
const Map = preload("res://game/chart.gd")
const INK = preload("res://art/telegraph.gdshader")
# Something that flies: how far to either side of its line it still touches.
const THREAD = .5
var distance = 0.0
var count = 0
var start = Vector3.ZERO
var goal = Vector3.ZERO
var girth = 0.0
var arc = Vector2.ZERO

func _init():
	material_override = ShaderMaterial.new()
	material_override.shader = INK
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func lane(index:int,reach:float,half_width:float,angles:Array,charge:bool):
	if top_level:
		top_level = false
		transform = Transform3D()
		reset_physics_interpolation()
	if not charge: half_width = THREAD
	var vertices = PackedVector3Array()
	var uv = PackedVector2Array()
	var ids = PackedInt32Array()
	var origin = global_transform
	start = origin.origin
	goal = start+origin.basis.z*reach
	distance = reach
	count = angles.size()
	var steps = ceili(reach*3.5)
	var across = 8 if charge else 2
	for angle in angles:
		var row = vertices.size()
		for j in steps+1:
			var t = float(j)/steps
			for k in across+1:
				var u = float(k)/across
				var local = Vector3((u*2-1)*half_width,0,t*reach).rotated(Vector3.UP,angle)
				var ground = origin*local-Map.center(index)
				local.y = .142+Map.relief(index,ground.x,ground.z)-ground.y
				vertices.append(local)
				uv.append(Vector2(u,t))
				if j>0 and k>0:
					var a = row+j*(across+1)+k
					var b = a-across-1
					ids.append_array(PackedInt32Array([a-1,b-1,a,b-1,b,a]))
	cover(vertices,uv,ids)
	girth = half_width
	arc = Vector2.ZERO
	material_override.set_shader_parameter("form",1 if charge else 0)
	material_override.set_shader_parameter("girth",half_width)
	material_override.set_shader_parameter("stretch",reach)

# A round on the floor at a place of its own, wherever its caster goes next.
func disc(index:int,at:Vector3,radius:float):
	var vertices = PackedVector3Array()
	var uv = PackedVector2Array()
	var ids = PackedInt32Array()
	top_level = true
	global_transform = Transform3D(Basis(),Vector3(at.x,0,at.z))
	reset_physics_interpolation()
	start = at
	goal = at
	distance = radius
	count = 1
	for j in 7:
		for k in 41:
			var t = j/6.0
			var p = Vector3.RIGHT.rotated(Vector3.UP,TAU*k/40)*t*radius
			var ground = Map.flat(at)+p-Map.center(index)
			p.y = .142+Map.relief(index,ground.x,ground.z)+Map.center(index).y
			vertices.append(p)
			uv.append(Vector2(.5,t))
			if j>0 and k>0:
				var a = j*41+k
				var b = a-41
				ids.append_array(PackedInt32Array([a-1,b-1,a,b-1,b,a]))
	cover(vertices,uv,ids)
	arc = Vector2.ZERO
	material_override.set_shader_parameter("form",2)

# A slice of a round, swept from one side to the other.
func fan(index:int,at:Vector3,radius:float,from:float,to:float):
	var vertices = PackedVector3Array()
	var uv = PackedVector2Array()
	var ids = PackedInt32Array()
	top_level = true
	global_transform = Transform3D(Basis(),Vector3(at.x,0,at.z))
	reset_physics_interpolation()
	start = at
	goal = at
	distance = radius
	count = 1
	arc = Vector2(from,to)
	for j in 9:
		for k in 33:
			var t = j/8.0
			var p = Vector3.BACK.rotated(Vector3.UP,lerpf(from,to,k/32.0))*t*radius
			var ground = Map.flat(at)+p-Map.center(index)
			p.y = .142+Map.relief(index,ground.x,ground.z)+Map.center(index).y
			vertices.append(p)
			uv.append(Vector2(k/32.0,t))
			if j>0 and k>0:
				var a = j*33+k
				var b = a-33
				ids.append_array(PackedInt32Array([a-1,b-1,a,b-1,b,a]))
	cover(vertices,uv,ids)
	material_override.set_shader_parameter("form",3)
	material_override.set_shader_parameter("stretch",radius)
	material_override.set_shader_parameter("girth",absf(to-from))

# Whoever it belongs to has been shoved. The mark goes along.
func shift(index:int,at:Vector3):
	if Map.flat(start-at).length_squared()<=.04: return
	if arc!=Vector2.ZERO: fan(index,at,distance,arc.x,arc.y)
	else: disc(index,at,distance)

# How much of a fan has been and gone.
func spend(amount:float): material_override.set_shader_parameter("spent",amount)

func cover(vertices,uv,ids):
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = ids
	var ribbon = ArrayMesh.new()
	ribbon.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh = ribbon
	spend(0.0)
	sweep(0.0)
	show()

func sweep(amount:float):
	material_override.set_shader_parameter("progress",clampf(amount,0,1))
