extends MeshInstance3D
## A tell belongs to its caster. Project the locked path over the actual island.
## Only rebuild on a new commitment, then change a single uniform per tick.
const Map = preload("res://game/chart.gd")
const INK = preload("res://art/telegraph.gdshader")
var distance = 0.0
var count = 0
var start = Vector3.ZERO
var goal = Vector3.ZERO

func _init():
	material_override = ShaderMaterial.new()
	material_override.shader = INK
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func lane(index:int,reach:float,half_width:float,angles:Array,charge:bool):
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
				var ground = origin*local-Map.CENTERS[index]
				local.y = .142+Map.relief(index,ground.x,ground.z)-ground.y
				vertices.append(local)
				uv.append(Vector2(u,t))
				if j>0 and k>0:
					var a = row+j*(across+1)+k
					var b = a-across-1
					ids.append_array(PackedInt32Array([a-1,b-1,a,b-1,b,a]))
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = ids
	var ribbon = ArrayMesh.new()
	ribbon.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh = ribbon
	material_override.set_shader_parameter("lane",charge)
	sweep(0.0)
	show()

func sweep(amount:float):
	material_override.set_shader_parameter("progress",clampf(amount,0,1))
