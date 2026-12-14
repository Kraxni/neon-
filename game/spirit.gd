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

const SKIN = preload("res://art/spirit.glb")
const FABRIC = {
	"BellIvory":"ffeaca", "BellShadow":"a6583e", "BellGold":"ffb94e",
	"BellMask":"18162f", "BellBoot":"1d2347", "BellCoat":"233c79",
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

func dye(color):
	skin.set_surface_override_material(surfaces.BellCoat,kit.material(color,0))

func build(atelier):
	kit = atelier
	var model = SKIN.instantiate()
	add_child(model)
	rig = model.get_node("SpiritRig/Skeleton3D")
	skin = rig.get_node("SpiritSkin")
	skin.extra_cull_margin = 1.5
	for i in skin.mesh.get_surface_count():
		var label = skin.mesh.surface_get_material(i).resource_name
		surfaces[label] = i
		var luminous = label in ["BellStitch","BellMask"]
		skin.set_surface_override_material(i,kit.material(FABRIC[label],1 if luminous else 0))
	scarf_material = kit.material(Map.COLORS[0],0).duplicate()
	skin.set_surface_override_material(surfaces.BellScarf,scarf_material)
	controls.resize(rig.get_bone_count())
	body = joint("Body",self)
	head = joint("Head",body)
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
		eyes.append(part(head,"orb",side*.151,.0,.479,.087,.197,.056,"fffadb",1))
		part(head,"orb",side*.24,-.094,.447,.081,.027,.032,"ff9b73",1)
		ears.append(joint("Ear"+key,head))
		arms.append(joint("Arm"+key,body))
		legs.append(joint("Leg"+key,self))
		var chain = []
		var parent = body
		for i in 7:
			parent = joint("Ribbon"+key+str(i),parent)
			chain.append(parent)
		tails.append(chain)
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
		var base = ["d54337","1476ad","247444","7863c3"][el]
		for side in [-1,1]:
			var pivot = kit.node(body,Vector3(.21*side,.84,-.27))
			pair.append(pivot)
			for j in [3,2,3,3][el]:
				var length = [1.14,.85,.63][j]
				var root = kit.node(pivot,Vector3(side*.036*j,0,-.056*j))
				root.rotation = Vector3([-.38,-.35,-.57,-.51][el],-.24*side,-side*(.46+.47*j))
				kit.part(root,shape,Vector3.ZERO,Vector3.ONE*length,base if j==1 else Map.COLORS[el],0)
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
	for eye in eyes: eye.scale.y = lerpf(.20,.018,drop)
	for arm in arms: arm.rotation.x = lerpf(arm.rotation.x,-.15,drop)
	for mote in form_motes: mote.hide()
	for j in 2:
		ears[j].rotation.z = (1-j*2)*(.6+.71*drop)
	sync_rig()

func reset_pose():
	fallen = 0.0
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
	for i in controls.size(): controls[i].transform = rig.get_bone_rest(i)
	sync_rig()

func launch(second):
	leap_time = .24
	lift_strength = 1.25 if second else 1.0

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
	if previous_air>0 and air<=0: landing = 1.0
	float_pose = lerpf(float_pose,clampf((air-previous_air)/maxf(dt,.001)/6,-1,1),1-exp(-dt*17))
	previous_air = air
	landing *= exp(-dt*15)
	leap_time = maxf(0,leap_time-dt)
	var coil = smoothstep(.17,.24,leap_time)*lift_strength
	var lift = sin(PI*leap_time/.24)*lift_strength
	flourish = maxf(0,flourish-dt)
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
	var squash = .15*landing+.109*tuck-.059*heavy+.18*coil-.074*lift+.026*sway_breath()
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
	var old = gait
	gait += dt*(14+4*sprint)*running
	footfall = int(gait/PI)!=int(old/PI) and air < .07
	var sway = sin(elapsed*3.9)
	var stride = sin(gait+.13*sin(2*gait))*running
	var roll = cos(gait)*running
	var step_side = 0.0
	if not target_gap.is_zero_approx() and burst==0:
		step_side = stride*move.normalized().dot(facing.cross(Vector3.UP))
		stride *= move.normalized().dot(facing)
	var airborne = clampf(air*3,0,1)
	body.position = Vector3(.033*roll, .014*sway+.064*stride*stride+.067*shift,0)
	body.rotation.x = running*.14+sprint*.10+tuck*.67-release*.195-heavy*.11-hurt*.92-aim_weight*.18+.11*float_pose+.12*settle-.13*shift+.19*landing
	body.rotation.z = -.052*stride+.13*twist-.22*bank
	head.rotation.y = .33*bank-.2*twist+.094*sin(elapsed*1.7)*(1-running)
	head.rotation.x = -.23*salute-.046*sway-.11*running-.32*tuck+.12*release
	ear_swing = lerpf(ear_swing,landing*.36-.22*float_pose-.22*charge-.48*running,1-exp(-dt*12))
	look = look.lerp(Vector2(.022*sin(elapsed*1.7)+.032*bank,.014*salute+.01*float_pose),1-exp(-dt*9))
	var cycle = fmod(elapsed,9.4)
	var blink = 1-smoothstep(0,.099,minf(absf(cycle-2.73),minf(absf(cycle-6.18),absf(cycle-6.46))))
	var intent = maxf(charge,release)
	head.rotation.z = .08*bank-.065*intent+.086*salute+.055*sin(elapsed*2.1)*(1-running)
	head.rotation.z += .23*hurt
	head.rotation.x += .15*landing-.18*lift+.1*shift
	for j in 2:
		var sign_x = j*2-1
		eyes[j].position = Vector3(sign_x*.151+look.x,look.y,.48-sign_x*look.x*.29)
		eyes[j].scale.y = .197*(1-.87*blink)*(1-.35*intent)*(1-.66*smoothstep(.04,.26,hurt))
		eyes[j].rotation.z = sign_x*(.28*intent-.26*salute+.19*hurt)
		eyes[j].scale.x = .087+.021*salute+.02*blink
		arms[j].rotation.x = sign_x*stride*.8*(1-aim_weight)+tuck*1.2-release*1.08-sign_x*twist*.67-heavy*.69-aim_weight*1.48-salute*2.03+.25*settle+.48*lift
		arms[j].rotation.z = sign_x*(.22+salute*.46+airborne*(1.08-.52*float_pose)-.3*aim_weight+.74*shift+.26*hurt)
		arms[j].rotation.y = -sign_x*.44*charge
		legs[j].position.y = .32+.10*pow(maxf(0,sign_x*roll),2)+.073*lift
		legs[j].rotation.z = sign_x*(step_side*.73+.19*tuck)
		legs[j].rotation.x = sign_x*(stride*(.86+.23*sprint)+airborne*.5)+tuck*.8+.38*float_pose
		ears[j].rotation.z = -sign_x*(.49+.093*sway+.1*stride)
		ears[j].rotation.x = -.23-.32*tuck+ear_swing+.075*cos(gait+j*.31)
		sway_scarf(dt,j,running,sprint,twist,tuck)
		wings[j].rotation.z = sign_x*.68*sin(elapsed*24)
	spark.position = Vector3(.84+.1*sin(elapsed*2.3),1.41+.125*sway,-.34)
	spark.position.y += .23*salute
	sync_rig()

func sway_breath():
	return sin(elapsed*3.9+.62)*(1-stride_weight)

func sway_scarf(dt,side,running,sprint,twist,tuck):
	# Each trailing joint reacts more slowly. The collar leads, the tips overshoot.
	var step = minf(dt,.025)
	for k in 7:
		var i = side*7+k
		var freq = 29.0-1.65*k
		var phase = elapsed*(5.2+running*1.6)-k*.74+side*1.1
		var pitch = -.415+.31*running+.035*sprint-.19*float_pose-.50*tuck if k==0 else 0.0
		if k==0: pitch += .23*aim_weight+.24*twist-.14*landing
		if k>=4: pitch += .04*sin(PI*turning/.45)
		var yaw = (1-2*side)*(.25 if k==0 else .015)-bank*.08
		var goal = Vector3(pitch+(.061+.044*running)*sin(phase),yaw+.06*cos(phase*.8)+.07*twist*cos(k*.64),.036*sin(phase+1.0))
		if form==3: goal.x += .042*cos(phase*.42)
		ribbon_velocity[i] += ((goal-ribbon_angles[i])*freq*freq-1.45*freq*ribbon_velocity[i])*step
		ribbon_angles[i] += ribbon_velocity[i]*step
		tails[side][k].rotation = ribbon_angles[i]
