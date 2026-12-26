extends RefCounted
## What figures are made of: one clay for all of them, and the body each hour's
## champion is given.
const CLAY = preload("res://art/clay.gdshader")
const SURFACES = preload("res://art/surfaces.png")
static var skins = {}

# Godot thins a mesh out as it gets smaller on screen, and faces go ragged first. Figures keep their detail for longer.
const DETAIL = 6.0

static func skin(scenery=false):
	if not skins.has(scenery):
		var mat = ShaderMaterial.new()
		mat.shader = CLAY
		mat.set_shader_parameter("scenery",scenery)
		mat.set_shader_parameter("surfaces",SURFACES)
		skins[scenery] = mat
	return skins[scenery]

# The same clay for a figure that brings its own painted texture.
static func painted(texture):
	if not skins.has(texture):
		var mat = ShaderMaterial.new()
		mat.shader = CLAY
		mat.set_shader_parameter("textured",true)
		mat.set_shader_parameter("surfaces",SURFACES)
		mat.set_shader_parameter("picture",texture)
		skins[texture] = mat
	return skins[texture]

# Champions borrow the sentry rig and are given the body of the hour they swallowed.
func dress(foe,title):
	foe.guardian.name_tag = title
	for n in foe.body.get_children(): n.visible = false
	var model = load("res://game/champion.gd").new()
	foe.add_child(model)
	model.setup(foe,title)
	foe.set_meta("figure",model)
