extends Node3D
## Local +Z points through the mask. All gait and cloth motion uses local joints.
const Map = preload("res://game/chart.gd")
const INK = "202043"
const IVORY = "f9e1bf"
const GOLD = "ffbc4b"
var kit
var body
var head
var trim := []
var eyes := []
var ears := []
var arms := []
var legs := []
var tails := []
var spark
var wings := []
var charge = 0.0
var focus_orb
var float_pose = 0.0
var elapsed = 0.0
var gait = 0.0
var bank = 0.0
var stride_weight = 0.0
var previous_air = 0.0
var landing = 0.0
var beat = 1
var cast = 0.0
var hurt = 0.0
var face = PI
var facing = Vector3.FORWARD
var footfall = false
var steps = preload("res://game/footwork.gd").new()
var acting = preload("res://game/acting.gd").new()
var elbows = []
var wrists = []
var hem = []
var tips = []
var expressions = Vector3(1,0,1)
var curiosity = 0.0
var greeting = 0.0
var gaze = Vector3.ZERO
var sway_speed = 0.0
var previous_speed = 0.0
var ear_flex = 0.0
var compress = 0.0
var settle_time = 0.0
var recovery_time = 0.0
var was_defeated = false
var materials = {}
const FABRIC_SHADER = preload("res://art/bellweave.gdshader")
const EYE_SHADER = preload("res://art/light_eyes.gdshader")
const SURFACES = {"BellIvory":1,"BellGold":2,"BellMask":3,"BellScarf":4,"BellStitch":5}
var adornments = []
var form = 0
var turning = 0.0
var chime_time = 0.0
var fallen = 0.0
var form_motes = []

func part(parent,mesh,x,y,z,w,h,d,tint,lit=0,rz=0.0):
	return kit.part(parent,mesh,Vector3(x,y,z),Vector3(w,h,d),tint,lit,Vector3(0,0,rz))

func silk(parent,mesh,x,y,z,w,h,d,rz=0.0):
	var n = part(parent,mesh,x,y,z,w,h,d,Map.COLORS[0],0,rz)
	trim.append(n)
	return n

const EYE = Vector3(.130,-.022,.424)
const SKIN = preload("res://art/spirit.glb")
# Which body to put on. The second player brings another.
var wear = SKIN
var cloth = FABRIC
const FABRIC = {
	"BellIvory":"ffeaca", "BellShadow":"a6583e", "BellGold":"ffb94e",
	"BellMask":"27336f", "BellBoot":"1d2347", "BellCoat":"233c79",
	"BellScarf":"ff7848", "BellStitch":"fff2c4", "BellSleeve":"304d90",
	"BellPlum":"642245", "BellLining":"142753"
}
var rig: Skeleton3D
var skin: MeshInstance3D
var surfaces = {}
var controls = []
var ribbon_angles = []
var ribbon_velocity = []
var ear_swing = 0.0
var look = Vector2.ZERO
var flourish = 0.0
var old_form = 0
var scarf_material: ShaderMaterial
var previous_tint = Color.WHITE
var leap_time = 0.0
var lift_strength = 0.0
var aim_weight = 0.0
var dodge_weight = 0.0
# Whatever the hands hold, and the arms' own rest lengths, for figure.gd.
var grips = [null,null]
var arm_rest = []
# Somersaults: how far through a turn the whole body is.
var tumble = 0.0
var flips = 0.0
var rolls = 0.0

func joint(name_key,parent):
	var index = rig.find_bone(name_key)
	assert(index>=0,"Missing spirit joint "+name_key)
	var control = kit.node(parent,rig.get_bone_rest(index).origin)
	control.name = name_key
	controls[index] = control
	return control

func sync_rig():
	# All imported rest bases are identity. Gameplay animates matching local pivots.
	for i in controls.size():
		rig.set_bone_pose(i,controls[i].transform)

# Roll the finished pose over as one piece, about its middle.
func somersault():
	if tumble<=0: return
	var a = TAU*smoothstep(0,1,tumble)
	var middle = Vector3(0,.72,0)
	# A roll along the floor needs room for the head on its way round.
	var room = Vector3.UP*(.24*sin(PI*smoothstep(0,1,tumble)) if flips<=0 else 0.0)
	var roll = Transform3D(Basis(Vector3.RIGHT,a),middle+room-Basis(Vector3.RIGHT,a)*middle)
	for part_ in [body,legs[0],legs[1]]: part_.transform = roll*part_.transform
	sync_rig()

func dye(color):
	materials.BellCoat.set_shader_parameter("dye",Color(color))

# Cloth, sleeves and lining. Without colours the coat is the one it was made as.
func robe(tint=null):
	for i in 3:
		var label = ["BellCoat","BellSleeve","BellLining"][i]
		materials[label].set_shader_parameter("dye",Color(tint[i] if tint else FABRIC[label]))

func eye_surface(side):
	var mat = ShaderMaterial.new()
	mat.shader = EYE_SHADER
	var mesh = QuadMesh.new()
	mesh.size = Vector2(.236,.268)
	var iris = MeshInstance3D.new()
	iris.mesh = mesh
	iris.material_override = mat
	iris.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	head.add_child(iris)
	iris.position = Vector3(EYE.x*side,EYE.y,EYE.z)
	iris.rotation.y = .33*side
	return iris

func paint_eyes(blink,intent,joy,injury,dt):
	var startled = smoothstep(.21,.82,-float_pose)
	var opening = (1.-.98*blink)*(1.-.49*intent)*(1.-.86*injury)
	opening = lerpf(opening,.042,joy)
	var arch = joy*.78-injury*.71+.136*blink+.086*intent
	var width = 1.+.38*joy+.07*blink+.19*injury+.16*startled
	expressions = expressions.lerp(Vector3(opening,arch,width),1-exp(-dt*52))
	for j in 2:
		var eye = eyes[j]
		var sign_x = j*2-1
		eye.position = Vector3(sign_x*EYE.x+look.x,EYE.y+look.y,EYE.z-sign_x*look.x*.25)
		eye.rotation.z = sign_x*(.35*intent-.091*joy-.226*injury)
		eye.material_override.set_shader_parameter("opening",expressions.x)
		eye.material_override.set_shader_parameter("arch",expressions.y)
		eye.material_override.set_shader_parameter("width",expressions.z)
		eye.material_override.set_shader_parameter("focus",intent)

func react():
	greeting = 1.22

func watch(gap):
	gaze = gap if gap.length_squared()<15.2 else Vector3.ZERO

func build(atelier):
	kit = atelier
	var model = wear.instantiate()
	add_child(model)
	rig = model.get_node("SpiritRig/Skeleton3D")
	skin = rig.get_node("SpiritSkin")
	skin.extra_cull_margin = 1.5
	for i in skin.mesh.get_surface_count():
		var label = skin.mesh.surface_get_material(i).resource_name
		surfaces[label] = i
		var mat = ShaderMaterial.new()
		mat.shader = FABRIC_SHADER
		mat.set_shader_parameter("surface",SURFACES.get(label,0))
		mat.set_shader_parameter("dye",Color(cloth[label]))
		mat.set_shader_parameter("surfaces",preload("res://art/surfaces.png"))
		materials[label] = mat
		skin.set_surface_override_material(i,mat)
	scarf_material = materials.BellScarf
	controls.resize(rig.get_bone_count())
	body = joint("Body",self)
	head = joint("Head",body)
	for key in ["Left","Right","Front","Back"]: hem.append(joint("Hem"+key,body))
	focus_orb = kit.node(body,Vector3(0,.77,.62))
	part(focus_orb,"orb",0,0,0,.69,.69,.69,"fff7bd",1)
	for side in [-1,1]:
		var ring = part(focus_orb,"hoop",0,0,0,1.08,.5,1.08,GOLD,1)
		ring.rotation.x = side*.88
		part(focus_orb,"bud",side*.64,0,0,.19,.19,.19,"fff8da",1)
	focus_orb.hide()
	ribbon_angles.resize(14)
	ribbon_angles.fill(Vector3.ZERO)
	ribbon_velocity.resize(14)
	ribbon_velocity.fill(Vector3.ZERO)
	for side in [-1,1]:
		var key = "Left" if side<0 else "Right"
		eyes.append(eye_surface(side))
		part(head,"orb",side*.222,-.118,.372,.062,.030,.022,"ff8f86",1)
		ears.append(joint("Ear"+key,head))
		arms.append(joint("Arm"+key,body))
		legs.append(joint("Leg"+key,self))
		tips.append(joint("Ear"+key+"Tip",ears.back()))
		elbows.append(joint("Arm"+key+"Elbow",arms.back()))
		wrists.append(joint("Arm"+key+"Wrist",elbows.back()))
		steps.knees.append(joint("Leg"+key+"Knee",legs.back()))
		steps.ankles.append(joint("Leg"+key+"Ankle",steps.knees.back()))
		var chain = []
		var parent = body
		for i in 7:
			parent = joint("Ribbon"+key+str(i),parent)
			chain.append(parent)
		tails.append(chain)
		arm_rest.append([elbows.back().position,wrists.back().position])
	# The travelling companion carries the current note.
	spark = kit.node(self)
	part(spark,"orb",0,0,0,.206,.238,.202,"fffed9",1)
	for side in [-1,1]:
		var pivot = kit.node(spark)
		silk(pivot,"bud",side*.149,.06,0,.275,.116,.09,side*.59)
		wings.append(pivot)
	build_forms()
	sync_rig()
	rotation.y = face

func build_forms():
	kit.meshes.flicker = preload("res://art/flicker.obj")
	kit.meshes.tidefin = preload("res://art/tidefin.obj")
	kit.meshes.roseleaf = preload("res://art/roseleaf.obj")
	kit.meshes.quill = preload("res://art/quill.obj")
	for el in 4:
		var pair = []
		var shape = ["flicker","tidefin","roseleaf","quill"][el]
		var base = ["f0673e","3f9fd0","4fa860","a08ce0"][el]
		for side in [-1,1]:
			var pivot = kit.node(body,Vector3(.21*side,.84,-.27))
			pair.append(pivot)
			for j in 2:
				var length = [1.14,.85,.63][j]
				var root = kit.node(pivot,Vector3(side*.036*j,0,-.056*j))
				root.rotation = Vector3([-.38,-.35,-.57,-.51][el],-.24*side,-side*(.46+.47*j))
				kit.part(root,shape,Vector3.ZERO,Vector3.ONE*length,base if j==1 else ["ff9455","62c8ea","84c65e","b7a2f0"][el],1)
				kit.part(root,shape,Vector3(0,.02,-.035),Vector3(.3,.83,.77)*length,["ffdb72","bcffff","fff397","fff8f8"][el],1)
				if el==2:
					part(root,"bud",0,.06,-.05,.10,.12,.10,GOLD,1)
			if el==1:
				for k in 3:
					part(pivot,"orb",side*(.17+.1*k),.09-.13*k,-.21,.083,.109,.083,"aef9ff",1)
		adornments.append(pair)
	for j in 6:
		form_motes.append(part(self,"bud",0,0,0,.04,.04,.04,GOLD,1))
	attune(0)

func attune(element):
	if form!=element:
		previous_tint = scarf_material.get_shader_parameter("dye")
		old_form = form
		turning = .45
	form = element
	for eye in eyes: eye.material_override.set_shader_parameter("glow",Color(Map.COLORS[form]))
	for label in ["BellIvory","BellMask"]: materials[label].set_shader_parameter("accent",Color(Map.COLORS[form]))
	if turning<=0: scarf_material.set_shader_parameter("dye",Color(Map.COLORS[form]))
	for i in 4:
		for root in adornments[i]:
			root.visible = i==form or (i==old_form and turning>.28)
	for mote in form_motes:
		mote.material_override = kit.material(Map.COLORS[form],1)
	for orbit in focus_orb.get_children():
		if orbit.mesh==kit.meshes.hoop:
			orbit.material_override = kit.material(Map.COLORS[element],1)
	for n in trim:
		n.material_override = kit.material(Map.COLORS[element],0)

func animate_form(running,release):
	var shift = sin(PI*turning/.45)
	var growth = smoothstep(.018,.26,.45-turning)
	for label in ["BellIvory","BellGold","BellScarf","BellMask"]:
		materials[label].set_shader_parameter("magic",.52*shift+.21*charge+.25*release)
	if turning>0 or old_form!=form:
		scarf_material.set_shader_parameter("dye",previous_tint.lerp(Color(Map.COLORS[form]),growth))
		if old_form!=form:
			for old in adornments[old_form]:
				old.visible = turning>.28
				old.scale = Vector3.ONE*maxf(.01,.88*smoothstep(.28,.45,turning))
		if turning<=.28: old_form = form
	for j in 2:
		var root = adornments[form][j]
		var wave = sin(elapsed*[9.0,3.4,2.8,5.4][form]+j*.8)
		root.rotation.x = -.34*running+.12*wave-.75*shift
		root.rotation.z = (2*j-1)*(.12*wave-.35*release-.18*charge)
		root.scale = Vector3.ONE*maxf(.006,growth)*(.87+.16*release+.12*charge+.29*shift)
		if form==0: root.scale.y *= 1+.085*wave
	for i in 6:
		var p = form_motes[i]
		p.visible = turning>0 or i<2 or running>.65
		if not p.visible: continue
		var age = fposmod(elapsed*[1.55,.81,.63,1.15][form]+i/6.0,1)
		var a = age*TAU+i*2.4
		var r = .46+.32*shift
		var height = [.56+age*1.15,1.04-.56*age+.26*sin(age*PI),.68+.45*age,.89+.26*sin(a)][form]
		p.position = Vector3(cos(a)*r,height,-.35+sin(a)*r*.46-running*age*.57)
		if turning>0: p.position.y = 2.2*(1-turning/.45)+.17*sin(a)
		p.scale = Vector3.ONE*(.008+.054*sin(age*PI))*(1+shift*.72)
		if form==0: p.scale.y *= 1.65
		if form==1: p.scale.y *= 1.36
		if form==2: p.scale.z *= 2.2
		if form==3: p.scale.x *= 3.0
		p.rotation = Vector3(a,elapsed*4+i,a*.5)

func defeat(dt):
	fallen = minf(1,fallen+dt*1.6)
	visible = true
	focus_orb.hide()
	var drop = smoothstep(0,1,fallen)
	body.rotation.x = lerpf(body.rotation.x,.76,drop)
	body.position.y = -.15*drop
	head.rotation.x = drop*.41
	paint_eyes(drop,0.,0.,drop,dt)
	was_defeated = true
	for arm in arms: arm.rotation.x = lerpf(arm.rotation.x,-.15,drop)
	for mote in form_motes: mote.hide()
	for j in 2:
		ears[j].rotation.z = (1-j*2)*(.6+.71*drop)
	sync_rig()

func reset_pose():
	fallen = 0.0
	recovery_time = .86 if was_defeated else 0.
	was_defeated = false
	previous_speed = 0.0
	gait = 0.0
	sway_speed = 0.0
	ear_flex = 0.0
	compress = 0.0
	settle_time = 0.0
	gaze = Vector3.ZERO
	greeting = 0.0
	curiosity = 0.0
	footfall = false
	steps.reset()
	acting.reset()
	turning = 0.0
	chime_time = 0.0
	visible = true
	cast = 0.0
	float_pose = 0.0
	charge = 0.0
	focus_orb.hide()
	landing = 0.0
	bank = 0.0
	previous_air = 0.0
	stride_weight = 0.0
	ear_swing = 0.0
	look = Vector2.ZERO
	flourish = 0.0
	leap_time = 0.0
	lift_strength = 0.0
	aim_weight = 0.0
	dodge_weight = 0.0
	old_form = form
	attune(form)
	ribbon_angles.fill(Vector3.ZERO)
	ribbon_velocity.fill(Vector3.ZERO)
	tumble = 0.0
	flips = 0.0
	rolls = 0.0
	for i in controls.size(): controls[i].transform = rig.get_bone_rest(i)
	paint_eyes(0.,0.,0.,0.,1.0)
	animate_form(0.,0.)
	sync_rig()

const ROLL = .30
func dive_roll(): rolls = ROLL

func launch(second):
	leap_time = .24
	lift_strength = 1.25 if second else 1.0
	if second: flips = .42

func cast_pose(index):
	beat = index
	cast = .32 if beat==3 else .20
	flourish = .48 if beat==3 else .30

func animate(dt,move,air,burst,target_gap=Vector3.ZERO):
	elapsed += dt
	cast = maxf(0,cast-dt)
	hurt = maxf(0,hurt-dt)
	stride_weight = lerpf(stride_weight,minf(move.length()/5.7,1),1-exp(-dt*23))
	var running = stride_weight
	var sprint = smoothstep(6.0,8.55,move.length())
	var acceleration = (minf(move.length(),8.55)-previous_speed)/maxf(dt,.001)
	previous_speed = minf(move.length(),8.55)
	sway_speed = lerpf(sway_speed,clampf(acceleration/46.0,-1,1),1.-exp(-dt*13))
	if previous_air>0 and air<=0:
		landing = clampf(.29-.91*float_pose,.25,1.0)
		settle_time = .34
	float_pose = lerpf(float_pose,clampf((air-previous_air)/maxf(dt,.001)/6,-1,1),1-exp(-dt*17))
	previous_air = air
	settle_time = maxf(0,settle_time-dt)
	recovery_time = maxf(0,recovery_time-dt)
	var settle_phase = clampf((.34-settle_time)/.34,0,1)
	var grounded = landing*smoothstep(.0,.17,settle_phase)*(1-smoothstep(.17,.73,settle_phase))
	var rebound = .26*landing*sin(PI*smoothstep(.49,1.,settle_phase))
	if settle_time<=0: landing = 0.0
	compress = grounded-rebound
	var rise = smoothstep(0,.77,recovery_time)
	var rebound_pose = sin(PI*smoothstep(0,.44,recovery_time))
	greeting = maxf(0,greeting-dt)
	leap_time = maxf(0,leap_time-dt)
	var coil = smoothstep(.17,.24,leap_time)*lift_strength
	var lift = sin(PI*leap_time/.24)*lift_strength
	flourish = maxf(0,flourish-dt)
	flips = maxf(0,flips-dt)
	rolls = maxf(0,rolls-dt)
	tumble = 1.0-flips/.42 if flips>0 else (1.0-rolls/ROLL if rolls>0 else 0.0)
	var settle = sin(PI*flourish/(.48 if beat==3 else .30))
	var t = 1.0-cast/(.32 if beat==3 else .20)
	var release = smoothstep(0.0,.22,t)*(1.0-smoothstep(.22,1.0,t))
	var twist = (1.0 if beat==1 else -1.0)*release
	var heavy = release if beat==3 else 0.0
	turning = maxf(0,turning-dt)
	chime_time = maxf(0,chime_time-dt)
	var salute = sin(PI*chime_time/.68)
	animate_form(running,release)
	dodge_weight = lerpf(dodge_weight,sin(PI*burst),1-exp(-dt*32))
	var tuck = dodge_weight
	var shift = sin(PI*turning/.45)
	aim_weight = lerpf(aim_weight,charge,1-exp(-dt*22))
	var squash = .101*compress+.098*tuck-.034*heavy+.111*coil-.042*lift+.017*sway_breath()+.08*rise
	body.scale = Vector3(1+squash*.5,1-squash,1+squash*.5)
	body.rotation.y = twist*.37+.37*aim_weight+.33*sin(TAU*turning/.45)-.15*settle
	focus_orb.visible = charge>.02
	focus_orb.rotation = Vector3(elapsed*3.2,elapsed*5,elapsed*2.6)
	focus_orb.scale = Vector3.ONE*(.01+charge*(.41+.03*sin(elapsed*31)))
	if target_gap.length()>.25 and burst==0:
		facing = target_gap.normalized()
	elif move.length()>.1 and cast<.06:
		facing = move.normalized()
	var desired_face = atan2(facing.x,facing.z)
	var turn = clampf(angle_difference(face,desired_face),-.8,.8)
	bank = lerpf(bank,turn*running,1-exp(-dt*12))
	face = lerp_angle(face,desired_face,1-exp(-dt*21))
	rotation.y = face
	var airborne = smoothstep(.0,.46,air)
	var up_ = airborne*maxf(0,float_pose)
	var down_ = airborne*maxf(0,-float_pose)
	var curl = airborne*(1.0-absf(float_pose))
	# Long on the way up and down, round at the top.
	body.scale *= Vector3(1-.06*(up_+down_)+.05*curl,1+.11*up_+.07*down_-.07*curl,1-.06*(up_+down_)+.05*curl)
	steps.step(self,dt,move,airborne,sprint,tuck,maxf(grounded,.61*coil))
	var stand = (1.-running)*(1.-airborne)*(1.-aim_weight)
	var attention = gaze.rotated(Vector3.UP,-face)
	var watching = not attention.is_zero_approx() and attention.z>-.08
	curiosity = lerpf(curiosity,stand if watching else 0.,1.-exp(-dt*6.4))
	var inspect = curiosity*clampf(atan2(attention.x,attention.z),-1.19,1.19)
	var hello = sin(PI*smoothstep(.0,1.22,greeting))*stand*(1.-smoothstep(.0,.19,hurt))
	var wave_hand = hello*hello*(1.-smoothstep(.0,.21,cast))*(1.-tuck)
	var sway = sin(elapsed*3.9)
	var stride = steps.travel
	var roll = cos(gait)*running*(1.-airborne)*(1.-tuck)
	var rush = sin(gait+.13*sin(gait*2.))*running
	var lean = maxf(.0,-sway_speed)
	body.position = Vector3(.026*roll+.014*stand*sin(elapsed*1.64),.014*sway+steps.spring+.067*shift-.028*grounded+.049*rebound_pose,-.038*lean)
	body.rotation.x = running*.23+sprint*.17+tuck*.67-release*.195-heavy*.11-hurt*.92-aim_weight*.18+.11*float_pose+.12*settle-.13*shift+.13*compress+.17*up_-.20*down_+.24*curl+.61*rise-.081*rebound_pose+.124*sway_speed
	body.rotation.z = -.075*roll+.13*twist-.34*bank-.029*stand*sin(elapsed*1.64)
	body.rotation.y += .235*rush*(1.-tuck)-.124*bank+.094*inspect
	head.rotation.y = .33*bank-.2*twist+.089*sin(elapsed*1.7)*stand+.55*inspect-.17*rush
	head.rotation.x = -.23*salute-.046*sway-.19*running-.12*sprint-.32*tuck+.12*release+.15*rise+.096*hello*sin(greeting*TAU*1.75)-.068*sway_speed
	ear_swing = lerpf(ear_swing,compress*.36-.22*float_pose-.22*charge-.41*running-.27*lean,1-exp(-dt*12))
	look = look.lerp(Vector2(.016*sin(elapsed*1.7)+.029*bank+.031*inspect,.014*salute+.013*float_pose+.012*hello),1-exp(-dt*9))
	var cycle = fmod(elapsed,9.4)
	var blink = 1-smoothstep(0,.099,minf(absf(cycle-2.73),minf(absf(cycle-6.18),absf(cycle-6.46))))
	var intent = maxf(charge,release)
	head.rotation.z = .08*bank-.065*intent+.086*salute+.055*sin(elapsed*2.1)*(1-running)
	head.rotation.z += .23*hurt
	head.rotation.x += .124*compress-.15*lift+.1*shift
	head.rotation.z += .113*hello+.107*curiosity*sin(elapsed*2.2)
	paint_eyes(blink,intent,maxf(maxf(hello,salute*.89),smoothstep(0,.3,acting.joy)*float(acting.joy<1.7)),smoothstep(.012,.24,hurt),dt)
	var lag = ear_swing-ear_flex
	ear_flex = lerpf(ear_flex,ear_swing,1-exp(-dt*9))
	var flick = sin(PI*clampf((cycle-4.45)/.46,0,1))
	var drift = sin(gait+.61)*running
	for j in 2:
		var sign_x = j*2-1
		var swing = -sign_x*(roll*1.02+stride*.34)*(1.-aim_weight)*(1.-.72*sprint)+1.18*sprint*running*(1.-airborne)*(1.-tuck)
		var reach = .56*twist*sign_x+release*.68+heavy*.41+aim_weight*.76
		arms[j].rotation.x = swing+tuck*1.03-reach-salute*1.63+.21*settle+.37*lift+.12*sway_speed-.1*lean
		arms[j].rotation.z = sign_x*(.19+.15*running+.12*sprint+salute*.59+airborne*(1.08-.52*float_pose)-.24*aim_weight+.74*shift+.26*hurt+.17*lean)
		arms[j].rotation.y = -sign_x*(.44*charge+.21*heavy)
		# Swing up with the leap, hug the knees, spread out for the landing.
		arms[j].rotation.x += -1.45*up_*(1.0 if j==0 else .35)+.75*up_*float(j==1)-.55*curl-.35*down_
		arms[j].rotation.z += sign_x*(.42*down_*(1.0+.35*sin(elapsed*24+j*2.4))-.55*curl)
		elbows[j].rotation.x = -.75*curl-.35*up_-.15-.78*running+.62*sprint-.36*charge-.36*aim_weight-.26*salute+.114*drift*sign_x+.24*tuck-.18*compress
		elbows[j].rotation.z = sign_x*(.074*airborne-.19*charge-.1*heavy)
		wrists[j].rotation.x = .15*stand+.23*release+.21*running*sign_x-.36*aim_weight-.3*salute
		wrists[j].rotation.z = sign_x*(.23*settle-.22*tuck+.137*lift)
		if j==1 and wave_hand>.001:
			var wave = sin(greeting*TAU*2.27)
			arms[j].rotation.z += (1.02+.119*wave)*wave_hand
			arms[j].rotation.x -= .644*wave_hand
			elbows[j].rotation.z += (1.12+.24*wave)*wave_hand
			wrists[j].rotation.z += .32*wave_hand*sin(greeting*TAU*2.27+.41)
		ears[j].rotation.z = -sign_x*(.427+.083*sway+.072*stride+.11*hello*sign_x+.17*lean+.192*rise)
		tips[j].rotation.x = -.52*lag+.091*sin(elapsed*5.14+j*.7)+.183*flick-.17*tuck
		tips[j].rotation.z = sign_x*(.096*drift+.26*flick*(1-j)+.12*bank-.1*hello)
		hem[j].rotation.z = sign_x*(.09+.13*airborne+.11*absf(bank)+.07*lean+.052*sign_x*drift+.09*release)
		hem[j].rotation.x = .092*running+.24*stride*sign_x+.061*sin(elapsed*2.88+j)-.12*compress
		elbows[j].position = arm_rest[j][0]
		wrists[j].position = arm_rest[j][1]
		arms[j].scale = Vector3.ONE
		ears[j].rotation.x = -.23-.32*tuck+ear_swing+.075*cos(gait+j*.31)
		sway_scarf(dt,j,running,sprint,twist,tuck)
		wings[j].rotation.z = sign_x*.68*sin(elapsed*24)
	hem[2].rotation.x = -.056-.141*absf(stride)-.166*compress-.143*airborne-.15*tuck
	hem[3].rotation.x = .079+.22*running+.187*airborne-.23*sway_speed+.16*tuck+.075*sin(gait*2.)*running
	acting.perform(self,dt,move,airborne,smoothstep(.30,.85,-sway_speed)*(1.-smoothstep(.2,1.4,move.length())))
	spark.position = Vector3(.948+.125*sin(elapsed*2.3),1.37+.117*sway,-.22-.096*running)
	spark.position.y += .117*salute+.16*hello
	spark.position.x += .137*salute+.16*aim_weight-.11*lean
	sync_rig()

func sway_breath():
	return sin(elapsed*3.9+.62)*(1-stride_weight)

func sway_scarf(dt,side,running,sprint,twist,tuck):
	# Each trailing joint reacts more slowly. The collar leads, the tips overshoot.
	var substeps = maxi(1,ceili(dt*120.0))
	var step = dt/substeps
	var pulse = sin(PI*turning/.45)
	var braking = maxf(.0,-sway_speed)
	for k in 7:
		var i = side*7+k
		var freq = 26.0-1.47*k
		var trail = k/6.0
		var phase = elapsed*(5.36+running*3.2)-k*.86+side*1.21
		var pitch = -.61+.34*running+.071*sprint-.27*float_pose-.28*tuck if k==0 else .021
		if k==0:
			pitch += .15*aim_weight+.18*twist-.18*compress+.19*sway_speed-.11*braking
		else:
			pitch += -.128*running*sin(PI*trail)+.082*cos(phase-.51)+.08*pulse
		var yaw = (1-2*side)*(.32 if k==0 else .009)-bank*(.14-.08*trail)
		var roll = (.085+.036*running)*sin(phase+.86)+.11*bank-.075*twist
		var goal = Vector3(pitch+(.054+.05*running)*sin(phase),yaw+.069*cos(phase*.76)+.079*twist*cos(k*.64),roll)
		if form==3: goal.x += .049*cos(phase*.42)+.036
		if form==1: goal.z += .042*sin(phase*.67+.71)
		for count in substeps:
			ribbon_velocity[i] += ((goal-ribbon_angles[i])*freq*freq-1.39*freq*ribbon_velocity[i])*step
			ribbon_angles[i] += ribbon_velocity[i]*step
		tails[side][k].rotation = ribbon_angles[i]
