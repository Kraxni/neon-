extends Node3D
## The empty three-beat interval is the opening. Warning, moving sheet
## and hit test share the same axis, offset, width and speed.
const Map = preload("res://game/chart.gd")
const STAFF = preload("res://art/staff.gdshader")
const OPEN = 1.76
const SPEED = 6.74
const LEAD = .86
const HALF = .43
var game
var caster
var stage
var origin
var direction
var cross_axis
var gap
var paint
var sheet
var mesh = ImmediateMesh.new()
var markers = []
var age = -LEAD
var spent = false
var distance = 0.0
var length = 18.0

func setup(host,source,dir,side):
	game = host.game
	caster = source
	stage = source.stage
	direction = Map.flat(dir).normalized()
	cross_axis = direction.cross(Vector3.UP)
	var p = game.player.position
	var reach = clampf(Map.flat(p-source.position).length(),6.4,11.4)
	origin = p-direction*reach
	gap = side*2.48
	# Favor the inboard side when a player is hugging the outer edge.
	var off = Map.flat(p-Map.center(stage))
	if off.dot(cross_axis)*gap>0 and (off+cross_axis*gap).length()>Map.radius(stage)-1.76:
		gap = -gap
	length = reach+7.0
	paint = host.overlay(self,origin,1,stage)
	paint.set_shader_parameter("axis",Vector2(direction.x,direction.z))
	paint.set_shader_parameter("gap",gap)
	paint.set_shader_parameter("opening",OPEN)
	sheet = MeshInstance3D.new()
	add_child(sheet)
	sheet.mesh = mesh
	sheet.cast_shadow = 0
	sheet.extra_cull_margin = 2
	sheet.material_override = ShaderMaterial.new()
	sheet.material_override.shader = STAFF
	for sign_x in [-1,1]:
		var bell = host.kit.node(self)
		host.kit.part(bell,"disc",Vector3.UP*.89,Vector3(.082,1.76,.082),"fff7ac",1)
		host.kit.part(bell,"LampSilk",Vector3.UP*1.85,Vector3(.42,.59,.42),"ffda52",1)
		host.kit.part(bell,"hoop",Vector3.UP*1.85,Vector3(.521,.44,.521),"885035",0)
		host.kit.part(bell,"drop",Vector3.UP*2.27,Vector3(.28,.45,.28),"ffeab3",1)
		markers.append(bell)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	update_sheet()

func at_surface(axis,along):
	var p = origin+cross_axis*axis+direction*along
	p.y = Map.center(stage).y
	return Map.on_land(stage,p)+Vector3.UP*.115

func update_sheet():
	mesh.clear_surfaces()
	var center = Map.center(stage)
	var delta = Map.flat(center-origin)
	var near = delta.dot(direction)-distance
	var radius = Map.radius(stage)
	var width = sqrt(maxf(0,radius*radius-near*near))
	var line = delta.dot(cross_axis)
	var progress = smoothstep(-LEAD,.08,age)
	paint.set_shader_parameter("travel",distance)
	sheet.material_override.set_shader_parameter("height",.32+1.17*progress)
	sheet.material_override.set_shader_parameter("warning",1.0-progress)
	for j in 2:
		var slot = gap+OPEN*(j*2-1)
		var marker = markers[j]
		marker.position = at_surface(slot,distance)
		marker.visible = absf(slot-line)<width+.28
		marker.scale.y = .39+.61*progress
		var left = line-width if j==0 else maxf(slot,line-width)
		var right = minf(slot,line+width) if j==0 else line+width
		if left>=right: continue
		var steps = ceili((right-left)*2.45)
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for k in steps+1:
			var x = lerpf(left,right,float(k)/steps)
			var p = at_surface(x,distance)
			for y in 2:
				mesh.surface_set_uv(Vector2(x,y))
				mesh.surface_add_vertex(p)
		mesh.surface_end()

func danger(p,was):
	var q = Map.flat(p-origin)
	if absf(q.dot(cross_axis)-gap)<=OPEN: return false
	var front = q.dot(direction)
	if front<was-HALF or front>distance+HALF: return false
	return Map.flat(p-Map.center(stage)).length()<Map.radius(stage)

func tick(dt):
	var was = distance
	var previous = age
	age += dt
	distance = maxf(0.0,age*SPEED)
	if age>=0 and previous<0: game.sound.cue_at("downbeat",origin,.86,-8)
	update_sheet()
	if age>=0 and not spent:
		spent = game.saga.duo.all(func(): return game.test_zone(danger(game.player.position,was),danger(game.dodge_origin,was),caster))
	return distance>length
