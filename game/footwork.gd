extends RefCounted
## Analytic legs under a long coat. The ground phase subtracts the
## distance travelled while the sole is planted. The return arc tucks the
## heel early, sweeps the toe through, then extends for the next contact.
const THIGH = .277
const SHIN = .255
const ANKLE = .100
# Where a leg hangs from, and how far apart they stand.
const HIP = .632
const APART = .094
const LONGEST = THIGH+SHIN-.0001
const DOWN = Vector3.DOWN
const UP = Vector3.UP
var knees = []
var ankles = []
var targets = [Vector3.ZERO,Vector3.ZERO]
var soles = [Vector3.ZERO,Vector3.ZERO]
var hips = [Vector3.ZERO,Vector3.ZERO]
var speed = 0.0
var course = Vector3.BACK
var spring = 0.0
var travel = 0.0
var contact = 0.0

func reset():
	speed = 0.0
	course = Vector3.BACK
	spring = 0.0
	travel = 0.0
	contact = 0.0
	stood = 0.0

func step(s,dt,move,airborne,sprint,tuck,impact):
	var pace = move.length()
	var gait_velocity = minf(8.55,pace)
	var local = move.rotated(UP,-s.face)
	if pace>.12:
		course = course.lerp(local.normalized(),1-exp(-dt*21)).limit_length(1)
	var old = s.gait
	speed = lerpf(speed,gait_velocity,1-exp(-dt*18))
	var walk = smoothstep(.0,2.7,gait_velocity)
	var omega = lerpf(6.6,12.2,smoothstep(1.6,6.15,gait_velocity))+sprint*2.2
	if pace>.11 and s.dodge_weight<.29:
		s.gait += dt*omega*lerpf(.54,1.0,walk)*(1.0-.72*airborne)
	s.footfall = int(s.gait/PI)!=int(old/PI) and airborne<.08 and pace>1.02 and tuck<.08
	var weight = smoothstep(.0,2.48,speed)*(1.0-airborne)*(1.0-tuck)
	var stride = .170+.080*walk+.085*sprint
	var stance = clampf(2.0*stride*omega/(TAU*maxf(.42,gait_velocity)),.091,.43)
	contact = 0.0
	for j in 2:
		var side = j*2-1
		var ph = fposmod(s.gait/TAU+j*.5,1.)
		var swing = clampf((ph-stance)/(1.-stance),0,1)
		var position = 1.-2.*minf(1,ph/stance)+2.*smoothstep(.09,.94,swing)
		if ph<=stance: contact = maxf(contact,sin(PI*ph/stance)*weight)
		var foot = Vector3(side*APART,ANKLE,0)+course*weight*position*stride
		foot.x += side*(.014*weight+.079*tuck+.05*airborne)
		var flex = sin(PI*swing)
		var heel = sin(PI*pow(swing,.72))
		var pitch = weight*(.55*heel-.23*flex+.36*sprint*heel-.22*sin(PI*clampf((swing-.64)/.36,0,1)))
		pitch += airborne*(.33+.21*s.float_pose+.21*side)+tuck*.32
		foot.y += weight*(heel*(.150+.085*sprint)+.070*absf(pitch))
		foot.y += airborne*(.090+.090*(side+1.)+.050*s.float_pose)+tuck*.170+airborne*(1.0-absf(s.float_pose))*.130
		foot.z += airborne*side*(.170+.12*maxf(0,s.float_pose))+airborne*(1.0-absf(s.float_pose))*.07-tuck*(.113+.041*side)
		var hip = Vector3(side*APART,HIP-.016,0)
		hip.y += (.015*flex-.045*weight-.02*weight*absf(position))-.150*impact-.060*tuck
		hip.z -= .039*impact
		# Root motion belongs to the controller. Let the hip follow a few
		# centimetres to preserve ground contact instead of stretching the shin.
		var diff = foot-hip
		if diff.length()>LONGEST: hip += diff-diff.limit_length(LONGEST)
		var axis = (foot-hip).normalized()
		var length = clampf(hip.distance_to(foot),.022,LONGEST)
		var pole = Vector3(.17*side,0,1)
		var forward = (pole-axis*axis.dot(pole)).normalized()
		var along = (THIGH*THIGH-SHIN*SHIN+length*length)/(2.*length)
		var knee = hip+axis*along+forward*sqrt(maxf(.0,THIGH*THIGH-along*along))
		var upper = Basis(Quaternion(DOWN,(knee-hip).normalized()))
		var lower = Basis(Quaternion(DOWN,(foot-knee).normalized()))
		var sole = Basis.from_euler(Vector3(pitch,.117*side+course.x*.34*weight,-.13*side*airborne))
		hips[j] = hip
		s.legs[j].transform = Transform3D(upper,hip)
		knees[j].basis = upper.transposed()*lower
		ankles[j].basis = lower.transposed()*sole
		targets[j] = foot
		soles[j] = foot+sole*Vector3(0,-ANKLE,.042)
	var wave = sin(s.gait*2.-stance*TAU)
	spring = lerpf(spring,weight*(.056-.056*cos(s.gait*2.-stance*TAU)+.017*sprint*wave),1-exp(-dt*26))
	travel = weight*position_bias(s.gait)

# A fighting stance over whatever the gait was doing: feet apart, one leading,
# the weight dropped between them.
func brace(s,crouch,lead,amount):
	for j in 2:
		var side = j*2-1
		var front = side*lead
		var goal = Vector3(side*(.135+.03*absf(lead)),ANKLE+(.05*maxf(0,-front)),.21*front)
		var foot = targets[j].lerp(goal,amount*.9)
		var hip = hips[j].lerp(Vector3(side*APART,HIP-.016-.12*maxf(0,crouch)+.02*maxf(0,-crouch),.07*lead),amount)
		plant(s,j,hip,foot,Basis.from_euler(Vector3(.45*maxf(0,-front)*amount,.18*side,0)))

# Feet for a blow. One leads and one drives, the hips go down and ahead between
# them, and whichever foot has to travel is picked up to do it.
var stood = 0.0
func stand(s,sink,lead,push,amount):
	var moved = lead-stood
	stood = lead
	if amount<=.001: return
	for j in 2:
		var side = j*2-1
		var front = side*lead
		var step_ = minf(.11,absf(moved)*.55) if absf(moved)>.03 and side*moved>0 else 0.0
		var goal = Vector3(side*(.120+.045*absf(lead)),ANKLE+.075*maxf(0,-front)+step_,push+(.27 if front>0 else .30)*front)
		var foot = targets[j].lerp(goal,amount)
		var hip = hips[j].lerp(Vector3(side*APART,HIP-.016-sink,push),amount)
		plant(s,j,hip,foot,Basis.from_euler(Vector3(.62*maxf(0,-front)*amount,side*(.14+.34*maxf(0,-front)),0)))

func plant(s,j,hip,foot,sole):
	var side = j*2-1
	var diff = foot-hip
	if diff.length()>LONGEST: hip += diff-diff.limit_length(LONGEST)
	var axis = (foot-hip).normalized()
	var length = clampf(hip.distance_to(foot),.022,LONGEST)
	var pole = Vector3(.22*side,0,1)
	var forward = (pole-axis*axis.dot(pole)).normalized()
	var along = (THIGH*THIGH-SHIN*SHIN+length*length)/(2.*length)
	var knee = hip+axis*along+forward*sqrt(maxf(.0,THIGH*THIGH-along*along))
	var upper = Basis(Quaternion(DOWN,(knee-hip).normalized()))
	var lower = Basis(Quaternion(DOWN,(foot-knee).normalized()))
	s.legs[j].transform = Transform3D(upper,hip)
	knees[j].basis = upper.transposed()*lower
	ankles[j].basis = lower.transposed()*sole

func position_bias(phase):
	return sin(phase-.45+.18*sin(2.*phase))
