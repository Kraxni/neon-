extends RefCounted
## Whatever stands between the lens and the hero turns to gauze: real glass for
## as long as it is in the way, and its own solid self again afterwards.
const TWINS = {
	"res://art/clay.gdshader":preload("res://art/clay_sheer.gdshader"),
	"res://art/isles.gdshader":preload("res://art/isles_sheer.gdshader"),
}

static func veil(n,amount):
	n.set_instance_shader_parameter("veil",amount)
	if amount>.004:
		if not n.has_meta("solid"): thin(n)
	elif n.has_meta("solid"):
		n.material_override = n.get_meta("solid")
		n.remove_meta("solid")

static func thin(n):
	var mat = n.material_override
	if not mat is ShaderMaterial or not TWINS.has(mat.shader.resource_path): return
	var glass = mat.get_meta("glass") if mat.has_meta("glass") else null
	if glass==null:
		glass = ShaderMaterial.new()
		glass.shader = TWINS[mat.shader.resource_path]
		# After the marks on the floor, which have to be read straight through it.
		glass.render_priority = 6
		mat.set_meta("glass",glass)
	for u in mat.shader.get_shader_uniform_list(): glass.set_shader_parameter(u.name,mat.get_shader_parameter(u.name))
	n.set_meta("solid",mat)
	n.material_override = glass
