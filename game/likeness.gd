extends Node3D
## You, from another hour. The same body as the hero, posed by the same keys,
## with the time gone out of it. Standing figures in the distance, the ones who
## answer the bell in a fight and the ones round the rope are all of these.
const Figure = preload("res://game/figure.gd")
const Arsenal = preload("res://game/arsenal.gd")
const LOOK = preload("res://art/likeness.gdshader")
# Ways of standing about, on top of the fighting keys.
const STANCES = {"rest":[],"carry":Figure.CARRY[0],"guard":Figure.GUARD,"lance":Figure.LANCE,"aloft":Figure.ALOFT,"whirl":Figure.WHIRL}
static var paints = {}
var s
var fig = Figure.new()
var tool = -1
var goal = []
var strength = 0.0
var hands = []
# How much of it is not here, now and wanted. 1 is nobody at all.
var gone = 1.0
var want = 0.0
var pace = 1.6
var dim = 1.0
var bow = 0.0
var bowing = 0.0
var skins = []

static func paint(tint,part):
	var key = "%s/%d"%[tint,part]
	if not paints.has(key):
		var mat = ShaderMaterial.new()
		mat.shader = LOOK
		mat.set_shader_parameter("tint",Color(tint))
		mat.set_shader_parameter("part",part)
		mat.set_shader_parameter("pattern",preload("res://art/spirit_sheet.webp"))
		paints[key] = mat
	return paints[key]

func setup(game,tint,weapon=-1):
	tool = weapon
	s = preload("res://game/spirit.gd").new()
	add_child(s)
	s.build(game.kit)
	s.spark.hide()
	s.facing = Vector3.BACK
	s.face = 0.0
	for i in s.skin.mesh.get_surface_count():
		var label = s.skin.mesh.surface_get_material(i).resource_name
		s.skin.set_surface_override_material(i,paint(tint,1 if label=="BellMask" else 0))
	s.skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	skins = [s.skin]
	for pair in s.adornments:
		for root in pair: root.process_mode = Node.PROCESS_MODE_DISABLED
	for j in 2:
		var grip = game.kit.node(s.wrists[j],Figure.PALM*Vector3(2*j-1,1,1))
		grip.rotation = Vector3(Figure.CANT,0,0)
		hands.append(grip)
	s.grips = hands
	if weapon>=0:
		for j in ([0,1] if weapon==3 else [1]):
			var n = game.kit.part(hands[j],Arsenal.MESHES[weapon],Vector3.ZERO,Vector3.ONE*Figure.LARGE[weapon],tint)
			n.material_override = paint(tint,2)
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			skins.append(n)
	hold("carry" if weapon>=0 else "rest",true)
	fade()

func hold(name,at_once=false):
	goal = Array(STANCES.get(name,[])) if name!="carry" else Array(Figure.IDLE[maxi(tool,0)])
	if at_once and not goal.is_empty(): fig.now = goal.duplicate()

# A stroke of the hero's own, `phase` running from nought to two.
func stroke(stance,phase):
	fig.now = fig.at(stance,phase)
	fig.own = 1.0
	goal = []
	strength = 1.0

func fade():
	for q in skins:
		q.set_instance_shader_parameter("gone",clampf(gone,0,1))
		q.set_instance_shader_parameter("dim",dim)

func tick(dt,move=Vector3.ZERO):
	gone = move_toward(gone,want,dt*pace)
	visible = gone<.985
	if not visible: return
	fade()
	s.animate(dt,move,0,0)
	for pair in s.adornments: for root in pair: root.visible = false
	for p in s.form_motes: p.visible = false
	if not goal.is_empty(): fig.now = fig.mix(fig.now,goal,1-exp(-dt*12))
	strength = move_toward(strength,1.0 if not goal.is_empty() or strength==1.0 and tool>=0 else 0.0,dt*5)
	fig.apply(s,fig.now,strength,maxi(tool,0),1.0,(fig.now if absf(fig.now[Figure.SPIN])>1 or fig.own<.5 else Figure.COCK) if tool==3 else null)
	bow = lerpf(bow,bowing,1-exp(-dt*3.5))
	if bow>.01:
		s.body.rotation.x += .55*bow
		s.head.rotation.x += .45*bow
	s.sync_rig()
