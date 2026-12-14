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
var cloak
var hem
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

func build(atelier):
	kit = atelier
	body = kit.node(self)
	head = kit.node(body,Vector3.UP*1.2)
	kit.meshes["bellcoat"] = preload("res://art/bellcoat.obj")
	kit.meshes["sunear"] = preload("res://art/sunear.obj")
	cloak = part(body,"bellcoat",0,0,0,1,1,1,"233c79")
	hem = part(body,"bellcoat",0,-.038,0,.966,1,.966,GOLD)
	focus_orb = kit.node(body,Vector3(0,.77,.62))
	part(focus_orb,"orb",0,0,0,.69,.69,.69,"fff7bd",1)
	for side in [-1,1]:
		var ring = part(focus_orb,"hoop",0,0,0,1.08,.5,1.08,GOLD,1)
		ring.rotation.x = side*.88
		part(focus_orb,"bud",side*.64,0,0,.19,.19,.19,"fff8da",1)
	focus_orb.hide()
	part(body,"orb",0,.78,0,.81,.3,.71,"75294d")
	silk(body,"orb",0,.84,0,.86,.29,.79)
	# Brass star clasp and the matching embroidered compass on the back.
	for side in [-1,1]:
		part(body,"box",0,.62,side*.326,.2,.2,.045,GOLD,0,PI/4)
		part(body,"box",0,.62,side*.354,.104,.104,.03,"fff9b3",1,PI/4)
	part(head,"orb",0,0,-.025,.99,.91,.92,IVORY)
	# A brass eclipse and three painted beads run down the back of the hood.
	part(head,"hoop",0,.05,-.459,.279,.38,.279,"b76b3e").rotation.x=PI/2
	part(head,"box",0,.05,-.49,.097,.097,.031,"462d45",0,PI/4)
	for j in 3:
		part(head,"orb",0,-.128-.051*j,-.47+.021*j,.039,.04,.029,"a95534")
	part(head,"orb",0,-.04,.162,.951,.808,.714,"874431")
	part(head,"orb",0,-.04,.19,.92,.78,.732,INK)
	part(head,"box",0,.27,.452,.112,.112,.049,GOLD,0,PI/4)
	for side in [-1,1]:
		var eye = part(head,"orb",side*.168,.005,.534,.094,.213,.065,"fffadb",1)
		eyes.append(eye)
		part(head,"orb",side*.263,-.092,.499,.095,.033,.039,"ff9b73",1)
		var ear = kit.node(head,Vector3(side*.28,.25,0))
		part(ear,"sunear",0,0,0,1,1,1,IVORY)
		silk(ear,"sunear",0,.08,.064,.66,.76,.61)
		silk(ear,"orb",0,.27,-.109,.088,.178,.035)
		part(ear,"box",0,.275,-.131,.049,.049,.02,GOLD,0,PI/4)
		part(ear,"disc",0,.155,0,.255,.063,.25,GOLD)
		ears.append(ear)
		# Little swept tufts by the cheek.
		part(head,"drop",side*.441,-.115,.02,.137,.315,.16,IVORY,0,-side*1.73)
		var arm = kit.node(body,Vector3(side*.293,.705,.035))
		part(arm,"orb",side*.051,-.158,.018,.216,.35,.22,"294073")
		part(arm,"disc",side*.053,-.218,.024,.225,.069,.219,GOLD)
		part(arm,"orb",side*.052,-.292,.028,.201,.205,.205,INK)
		arms.append(arm)
		var leg = kit.node(self,Vector3(side*.155,.32,0))
		part(leg,"orb",0,-.13,0,.18,.34,.18,INK)
		part(leg,"orb",0,-.226,.043,.216,.178,.33,"17203c")
		legs.append(leg)
		var tail = kit.node(body,Vector3(side*.101,.825,-.32))
		var chain = []
		for i in 6:
			var joint = kit.node(tail)
			if i==5:
				var tip = silk(joint,"drop",0,0,-.12,.115,.24,.046)
				tip.rotation.x = -PI/2
			else:
				silk(joint,"box",0,0,-.086,.169-i*.011,.048,.185)
			if i==4: part(joint,"box",0,0,-.09,.124,.064,.052,IVORY)
			chain.append(joint)
			tail = kit.node(joint,Vector3.FORWARD*.158)
		tails.append(chain)
	# The travelling companion carries the current note.
	spark = kit.node(self)
	part(spark,"orb",0,0,0,.206,.238,.202,"fffed9",1)
	for side in [-1,1]:
		var pivot = kit.node(spark)
		silk(pivot,"bud",side*.149,.06,0,.275,.116,.09,side*.59)
		wings.append(pivot)
	build_forms()
	kit.pack(head,eyes)
	kit.pack(body,trim+[cloak])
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
	if form!=element: turning = .45
	form = element
	for i in 4:
		for root in adornments[i]: root.visible = i==form
	for mote in form_motes:
		mote.material_override = kit.material(Map.COLORS[form],1)
	for orbit in focus_orb.get_children():
		if orbit.mesh==kit.meshes.hoop:
			orbit.material_override = kit.material(Map.COLORS[element],1)
	for n in trim:
		n.material_override = kit.material(Map.COLORS[element],0)

func animate_form(running,release):
	var shift = sin(PI*turning/.45)
	for j in 2:
		var root = adornments[form][j]
		var wave = sin(elapsed*[9.0,3.4,2.8,5.4][form]+j*.8)
		root.rotation.x = -.34*running+.12*wave-.75*shift
		root.rotation.z = (2*j-1)*(.12*wave-.35*release-.18*charge)
		root.scale = Vector3.ONE*(.87+.16*release+.12*charge+.29*shift)
		if form==0: root.scale.y *= 1+.085*wave
	for i in 6:
		var p = form_motes[i]
		p.visible = turning>0 or i<2 or running>.65
		if not p.visible: continue
		var age = fposmod(elapsed*[1.55,.81,.63,1.15][form]+i/6.0,1)
		var a = age*TAU+i*2.4
		var r = .46+.32*shift
		p.position = Vector3(cos(a)*r,.65+age*.91,-.35+sin(a)*r*.46-running*age*.57)
		if turning>0: p.position.y = 2.2*(1-turning/.45)+.17*sin(a)
		p.scale = Vector3.ONE*(.008+.072*sin(age*PI))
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
	body.scale = Vector3.ONE

func cast_pose(index):
	beat = index
	cast = .32 if beat==3 else .20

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
	var t = 1.0-cast/(.32 if beat==3 else .20)
	var release = smoothstep(0.0,.22,t)*(1.0-smoothstep(.22,1.0,t))
	var twist = (1.0 if beat==1 else -1.0)*release
	var heavy = release if beat==3 else 0.0
	turning = maxf(0,turning-dt)
	chime_time = maxf(0,chime_time-dt)
	var salute = sin(PI*chime_time/.68)
	animate_form(running,release)
	var tuck = sin(PI*burst)
	var squash = .14*landing+.12*tuck-.07*heavy
	body.scale = Vector3(1+squash*.5,1-squash,1+squash*.5)
	body.rotation.y = twist*.37+.48*charge+.36*sin(TAU*turning/.45)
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
	var stride = sin(gait+.16*sin(2*gait))*running
	var step_side = 0.0
	if not target_gap.is_zero_approx() and burst==0:
		step_side = stride*move.normalized().dot(facing.cross(Vector3.UP))
		stride *= move.normalized().dot(facing)
	var airborne = clampf(air*3,0,1)
	body.position.y = .026*sway+.059*abs(stride)
	body.rotation.x = running*.16+sprint*.13+tuck*.72-release*.22-heavy*.13-hurt*.95-charge*.21+.12*float_pose
	body.rotation.z = -.052*stride+.13*twist-.22*bank
	head.rotation.y = .33*bank-.2*twist+.094*sin(elapsed*1.7)*(1-running)
	head.rotation.x = -.23*salute-.046*sway-.11*running-.32*tuck+.12*release
	cloak.scale.z = 1.0+running*.09+.08*landing
	hem.scale.z = cloak.scale.z*.966
	var blink = 1.0-smoothstep(.0,.078,absf(fmod(elapsed,4.1)-.12))
	var intent = maxf(charge,release)
	head.rotation.z = .08*bank-.065*intent
	for j in 2:
		var sign_x = j*2-1
		eyes[j].scale.y = .213*(1-.87*blink)*(1-.35*intent)
		eyes[j].rotation.z = sign_x*.28*intent
		arms[j].rotation.x = sign_x*stride*.8+tuck*1.2-release*1.08-sign_x*twist*.67-heavy*.69-charge*1.48-salute*2.03
		arms[j].rotation.z = sign_x*(.22+salute*.46+airborne*(1.08-.52*float_pose)-.3*charge)
		arms[j].rotation.y = -sign_x*.44*charge
		legs[j].rotation.z = sign_x*step_side*.73
		legs[j].rotation.x = sign_x*(stride*(.86+.23*sprint)+airborne*.5)+tuck*.8+.38*float_pose
		ears[j].rotation.z = -sign_x*(.49+.093*sway+.1*stride)
		ears[j].rotation.x = -.29-.5*running-.42*tuck+.22*landing-.22*charge-.2*float_pose+.1*cos(gait)
		for k in 6:
			var joint = tails[j][k]
			joint.rotation.x = (.66*running+.14*sprint-.49-.34*float_pose if k==0 else 0.0)+.055*twist*cos(k*.64)+(.095+.066*running)*sin(elapsed*7-k*.76+j)
			joint.rotation.y = (-sign_x*.24 if k==0 else 0.0)-.067*bank+.09*sin(elapsed*4+j+k*.54)
		wings[j].rotation.z = sign_x*.68*sin(elapsed*24)
	spark.position = Vector3(.84+.1*sin(elapsed*2.3),1.41+.125*sway,-.34)
	visible = hurt<.04 or int(hurt*30)%2==0
