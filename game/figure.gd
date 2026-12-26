extends RefCounted
## The hero's fighting body. Every stroke is a short list of full body keys:
## where the grip is, where the blade points, how the hips, chest and feet
## carry it. The arms are then solved to reach the grip, so the weapon leads
## and the body follows, and the trail is cut by the real edge.
##
## A key is [phase, grip x, y, z, blade yaw, blade pitch, chest, lean, roll,
## crouch, lead foot, spin, ease]. Phase 1 is the moment of contact and 2 the
## end. Angles are degrees. Ease shapes the way into the key.
const GX = 0
const YAW = 3
const PITCH = 4
const CHEST = 5
const LEAN = 6
const ROLL = 7
const CROUCH = 8
const LEAD = 9
const SPIN = 10
const SIZE = 11
enum {OUT,LINE,IN,BOTH}
const CARRY = [
	[.50,.50,-.04,148,-6,6,0,0,0,0,0],
	[.50,.58,.02,163,11,6,0,0,0,0,0],
	[.54,.72,.22,166,31,4,2,0,0,0,0],
	[.50,.50,-.02,138,-9,0,4,0,0,0,0]]
const GUARD = [.05,.92,.52,-72,32,-14,-6,0,.35,.3,0]
const PLUNGE = [.12,.80,.40,0,-86,0,16,0,.2,0,0]
const STUCK = [.12,.62,.50,0,-52,-6,34,0,1.0,.9,0]
const LANCE = [.22,.64,.66,0,0,-22,30,0,.7,1.1,0]
const ALOFT = [.40,1.30,-.24,6,138,12,-20,0,-.2,-.3,0]
const WHIRL = [.56,.76,.12,78,4,24,10,0,.25,.2,0]
const KEYS = {
	# Cross cut, down and across.
	0:[[.55,.54,.92,-.24,152,34,40,-7,5,.25,-.5,0,OUT],[1.0,.32,.72,.52,28,3,-6,13,-3,.6,.9,0,IN],[1.22,-.40,.58,.36,-112,-14,-50,16,-7,.7,1.1,0,LINE],[1.5,-.47,.56,.20,-140,-16,-56,12,-6,.6,1.0,0,OUT],[2.0,-.42,.56,.22,-132,-12,-44,8,-4,.35,.7,0,BOTH]],
	# The answer, rising from the far hip.
	1:[[.5,-.48,.52,.12,-152,-14,-56,10,-6,.7,.4,0,OUT],[1.0,.06,.74,.56,-18,6,4,8,2,.5,-.8,0,IN],[1.22,.50,.98,.26,108,30,44,-4,8,.2,-1.0,0,LINE],[1.5,.55,1.02,.06,140,38,54,-7,8,.1,-1.0,0,OUT],[2.0,.54,.86,-.04,146,20,34,-3,4,.1,-.5,0,BOTH]],
	2:[[.45,.55,.66,-.12,124,-4,48,6,6,.7,-.2,30,OUT],[1.0,.56,.74,.26,62,2,10,12,-9,.45,.3,-150,IN],[1.45,.56,.78,.24,64,6,6,8,-9,.3,.3,-335,LINE],[1.7,.54,.74,.10,96,4,16,6,-3,.4,.6,-372,OUT],[2.0,.52,.62,.0,130,-2,14,4,0,.3,.4,-360,BOTH]],
	# Overhead, with everything behind it.
	3:[[.62,.42,1.34,-.28,7,146,16,-20,3,-.35,-.6,0,OUT],[1.0,.18,.80,.58,0,4,-8,28,0,.9,1.2,0,IN],[1.1,.13,.60,.62,0,-19,-10,36,0,1.1,1.3,0,LINE],[1.55,.13,.60,.61,0,-17,-10,34,0,1.05,1.3,0,OUT],[2.0,.30,.62,.42,20,-4,0,18,0,.5,.8,0,BOTH]],
	4:[[.5,.50,.90,-.36,17,2,40,-2,3,.5,-.6,0,OUT],[1.0,.34,.94,.80,5,1,-34,20,0,.6,1.4,0,IN],[1.35,.26,.90,.84,-7,-1,-38,22,0,.6,1.4,0,LINE],[2.0,.40,.70,.12,16,4,14,6,0,.3,.6,0,BOTH]],
	5:[[.5,.56,.90,-.22,136,24,0,-14,0,-.1,-.3,0,OUT],[1.0,.28,.72,.56,14,0,0,18,0,.6,1.0,0,IN],[1.2,-.10,.62,.56,-74,-10,0,28,0,.9,1.2,0,LINE],[1.55,-.16,.62,.50,-86,-10,0,26,0,.85,1.2,0,OUT],[2.0,.40,.60,.10,100,-4,0,8,0,.3,.5,0,BOTH]],
	# The one that lifts: from the heel to the sky.
	6:[[.6,.56,.44,-.34,168,-5,62,14,8,1.2,-.4,0,OUT],[1.0,.36,.62,.50,36,8,2,14,0,.8,.9,0,IN],[1.18,.16,1.14,.52,-22,72,-26,-12,-6,-.7,.9,0,LINE],[1.55,.22,1.22,.36,-30,104,-34,-18,-7,-.5,.7,0,OUT],[2.0,.46,.80,.0,120,40,0,-2,0,.1,.3,0,BOTH]],
	# The hammer: hips first, the head of it dragging behind.
	9:[[.6,.50,.62,-.42,172,8,58,-8,9,.9,-.9,0,OUT],[1.0,.30,.66,.60,34,0,6,16,-6,.9,1.1,0,IN],[1.3,-.34,.66,.46,-96,-4,-52,12,-12,.8,1.3,0,LINE],[1.65,-.44,.74,.16,-136,10,-66,4,-14,.5,1.2,0,OUT],[2.0,-.30,.70,.20,-118,4,-40,4,-4,.3,.7,0,BOTH]],
	10:[[.6,-.46,.50,-.10,-160,-18,-62,16,-9,1.2,.6,0,OUT],[1.0,.04,.74,.62,-14,10,0,6,4,.6,-.9,0,IN],[1.3,.46,1.18,.30,92,44,50,-12,12,-.2,-1.2,0,LINE],[1.7,.48,1.26,-.02,138,64,60,-16,13,-.2,-1.1,0,OUT],[2.0,.50,.9,-.04,148,28,34,-6,5,.2,-.5,0,BOTH]],
	# The spear: from the other shoulder, then with the whole body behind it.
	11:[[.5,.20,1.16,-.30,-10,-12,-34,-6,-4,.1,-.6,0,OUT],[1.0,.22,.78,.86,0,-9,24,26,3,.9,-1.3,0,IN],[1.35,.24,.76,.90,3,-10,28,28,3,.95,-1.3,0,LINE],[2.0,.40,.70,.12,16,4,10,6,0,.3,.6,0,BOTH]],
	12:[[.5,.50,.72,-.44,12,6,50,4,6,.9,-.8,0,OUT],[1.0,.30,.90,.96,0,3,-44,30,0,1.1,1.7,0,IN],[1.4,.26,.88,1.0,-4,2,-48,32,0,1.15,1.7,0,LINE],[2.0,.40,.70,.12,16,4,14,6,0,.3,.6,0,BOTH]],
	# The two blades: low to high, so four quick cuts draw two crosses.
	13:[[.5,.50,.46,-.10,150,-20,44,12,6,.9,.5,0,OUT],[1.0,.18,.86,.56,10,10,-4,6,-2,.4,1.0,0,IN],[1.25,-.30,1.16,.30,-90,46,-44,-6,-8,.0,1.1,0,LINE],[1.6,-.36,1.2,.14,-120,56,-50,-8,-8,.1,1.0,0,OUT],[2.0,-.2,.8,.2,-110,10,-30,2,-2,.3,.6,0,BOTH]],
	# A thrust on the run.
	7:[[.3,.44,.86,.0,16,3,20,18,0,.5,.8,0,OUT],[1.0,.30,.88,.84,4,0,-38,28,0,.7,1.5,0,OUT],[1.5,.22,.86,.86,-9,-2,-38,26,0,.7,1.5,0,LINE],[2.0,.42,.64,.1,90,0,10,8,0,.3,.6,0,BOTH]],
	# Full stop: a whole turn, then everything at once.
	8:[[.35,.56,.60,-.10,130,0,50,4,5,.9,-.3,40,OUT],[.72,.44,1.32,-.20,8,140,16,-18,0,-.7,-.5,-240,BOTH],[1.0,.18,.76,.60,0,0,-10,32,0,1.0,1.3,-360,IN],[1.08,.13,.58,.62,0,-20,-10,38,0,1.2,1.4,-360,LINE],[1.7,.13,.58,.62,0,-18,-10,36,0,1.15,1.4,-360,OUT],[2.0,.30,.62,.42,20,-4,0,18,0,.5,.8,-360,BOTH]]}
# Base and tip of the cutting part, along the blade. The last is the classic bell blade.
# Strokes a weapon performs in its own way: weapon, then stroke, then keys.
const OWN = {1:{1:11,3:12},2:{0:9,1:10},3:{2:13,3:13}}
const EDGE = [[.55,2.12],[1.25,2.42],[1.15,2.02],[.35,1.58],[.3,1.28]]
var now = []
var from = []
var weight = 0.0

func _init():
	now = CARRY[0].duplicate()
	from = now.duplicate()

static func mix(a,b,t):
	var out = []
	out.resize(SIZE)
	for i in SIZE: out[i] = lerpf(a[i],b[i],t)
	return out

static func shape(u,ease_kind):
	match ease_kind:
		OUT: return 1.0-(1.0-u)*(1.0-u)*(1.0-u)
		IN: return u*u*(1.6-.6*u)
		BOTH: return u*u*(3.0-2.0*u)
	return u

func remember():
	from = now.duplicate()
	from[SPIN] = 0.0

# Where the body is at this phase of a stroke.
func at(stance,phase):
	var keys = KEYS[stance]
	var last = from
	var start = 0.0
	for key in keys:
		if phase<=key[0]:
			return mix(last,key.slice(1,12),shape(clampf((phase-start)/maxf(.001,key[0]-start),0,1),key[12]))
		last = key.slice(1,12)
		start = key[0]
	return last

static func direction(p,side=1.0):
	var yaw = deg_to_rad(p[YAW])
	var pitch = deg_to_rad(p[PITCH])
	return Vector3(sin(yaw)*cos(pitch)*side,sin(pitch),cos(yaw)*cos(pitch))

# The keys were posed round a shoulder at .71; this is where it is now, and how
# far the longer arms carry.
const SHOULDER = 1.112
static func grip(p,side=1.0):
	var up = p[1]-.712
	return Vector3(p[0]*side*.90,SHOULDER+up*(.80 if up>0 else 1.45)-.09*maxf(0,p[CROUCH]),p[2]*.86)

# The blade in the hero's own space, turned by the spin of the stroke.
static func edge(p,kind,side=1.0):
	# Two blades share one spin, whichever hand holds this one.
	var turn = Basis(Vector3.UP,deg_to_rad(p[SPIN]))
	var hold = grip(p,side)
	var dir = direction(p,side)
	return [turn*(hold+dir*EDGE[kind][0]),turn*(hold+dir*EDGE[kind][1])]

static func frame(p,side):
	# Blade along Y, cutting edge along the way it travels.
	var y = direction(p,side)
	var yaw = deg_to_rad(p[YAW])
	var across = Vector3(cos(yaw)*side,0,-sin(yaw))
	var upright = absf(sin(deg_to_rad(p[PITCH])))
	var z = y.cross(across)
	if z.length()<.05: z = Vector3.UP
	z = z.normalized()
	# In an overhead blow the edge turns to face down.
	if upright>.3 and absf(yaw)<.5: z = z.rotated(y,PI*.5*smoothstep(.3,.8,upright))
	return Basis(y.cross(z).normalized(),y,z)

static func aim(rest,to):
	var a = rest.normalized()
	var b = to.normalized()
	if a.dot(b)<-.9999: return Basis(Vector3.RIGHT,PI)
	return Basis(Quaternion(a,b))

# Two bones and a grip. Short arms stretch a little rather than let go.
func reach(s,j,hold,basis,amount):
	if amount<=.001: return
	var tool = s.grips[j]
	var body = s.body.transform
	var inside = body.basis.orthonormalized().transposed()
	var palm = inside*basis*tool.basis.orthonormalized().transposed()
	var target = body.affine_inverse()*hold-palm*tool.position
	var root = s.arms[j].position
	var d0 = s.arm_rest[j][0]
	var d1 = s.arm_rest[j][1]
	var a = d0.length()
	var b = d1.length()
	var gap = target-root
	var far = maxf(.05,gap.length())
	var stretch = clampf(far/((a+b)*.985),1.0,3.4)
	a *= stretch
	b *= stretch
	far = clampf(far,absf(a-b)+.005,a+b-.0005)
	var axis = gap.normalized()
	var side = -1.0 if j==0 else 1.0
	var pole = Vector3(side*.8,-.75,-.35)
	pole = (pole-axis*pole.dot(axis)).normalized()
	var along = (a*a-b*b+far*far)/(2.0*far)
	var elbow = axis*along+pole*sqrt(maxf(0,a*a-along*along))
	var upper = aim(d0,elbow)
	var lower = aim(d1,axis*far-elbow)
	var arm = Transform3D(upper,root)
	var fore = Transform3D(upper.transposed()*lower,d0*stretch)
	var wrist = Transform3D(lower.transposed()*palm,d1*stretch)
	s.arms[j].transform = s.arms[j].transform.interpolate_with(arm,amount)
	s.elbows[j].transform = s.elbows[j].transform.interpolate_with(fore,amount)
	s.wrists[j].transform = s.wrists[j].transform.interpolate_with(wrist,amount)

# Side says which hand leads, other is what the second blade is doing.
func apply(s,p,amount,tool,side=1.0,other=null):
	if amount<=.001: return
	var chest = deg_to_rad(p[CHEST])*amount*side
	var lean = deg_to_rad(p[LEAN])*amount
	s.rotation.y = s.face+deg_to_rad(p[SPIN])*side
	s.body.rotation.y += chest
	s.body.rotation.x += lean
	s.body.rotation.z += deg_to_rad(p[ROLL])*amount*side
	s.body.position += Vector3(.03*sin(chest),-.105*p[CROUCH],.08*p[LEAD])*amount
	# The mask keeps looking at the work.
	s.head.rotation.y -= chest*.78
	s.head.rotation.x -= lean*.62
	s.steps.brace(s,p[CROUCH],p[LEAD]*side,amount)
	var hold = grip(p,side)
	var basis = frame(p,side)
	reach(s,1 if side>0 else 0,hold,basis,amount)
	if other!=null:
		reach(s,0 if side>0 else 1,grip(other,-side),frame(other,-side),amount)
	elif tool in [1,2]:
		# The other hand steadies the shaft.
		var second = hold-basis.y*(.34 if tool==2 else -.42)
		reach(s,0,second,basis*Basis(Vector3.UP,PI),amount*.95)
	else:
		# A free arm thrown out for balance.
		var free = Vector3(-.30,0,-1.05-.25*sin(chest))
		s.arms[0].rotation = s.arms[0].rotation.lerp(free,amount*.8)
		s.elbows[0].rotation = s.elbows[0].rotation.lerp(Vector3(-.5,0,-.2),amount*.8)
