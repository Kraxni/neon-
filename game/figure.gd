extends RefCounted
## The hero's fighting body. Every stroke is a short list of full body keys:
## where the hand is, where the weapon points and which way its edge faces, how
## the hips, chest and feet carry it. The arms are then solved to reach the
## grip, the fist turns inside what a wrist can do, and the handle pivots in
## the fist for the rest, so a weapon is always held and never just attached.
##
## A key is [phase, hand x, y, z, yaw, pitch, twist, chest, lean, roll, crouch,
## lead foot, push, spin, both hands, ease]. Metres and degrees, in the hero's
## own space: +z is ahead and +x the side of the weapon. Yaw 0 points ahead, 90
## out to the side, 180 behind. The edge leads a sweep from side to side at
## twist 0, a blow from above at 90. Phase 1 is the moment of contact and 2 the
## end. Ease shapes the way into the key.
enum {GX,GY,GZ,YAW,PITCH,TWIST,CHEST,LEAN,ROLL,CROUCH,LEAD,PUSH,SPIN,TWO,SIZE}
enum {OUT,LINE,IN,BOTH}
const Footwork = preload("res://game/footwork.gd")
# The body: hips, shoulders from the hips, and how far a hand goes from one.
const SEAT = Vector3(0,.640,0)
const SHOULDER = Vector3(.198,.472,-.004)
const FAR = .545
const SINK = .17
# In the hand: where the palm is, how the handle lies in it, how far a wrist bends.
const PALM = Vector3(.004,-.055,.012)
const CANT = 1.75
const BEND = .62

# Standing with it drawn, and running with it.
const IDLE = [
	[.42,.86,.06,64,-20,0,8,2,0,.12,.45,0,0,0],
	[.47,1.02,.15,90,88,0,5,0,0,0,.25,0,0,0],
	[.47,.95,.15,90,87,-96,5,0,0,0,.25,0,0,0],
	[.44,.86,.12,58,-34,0,0,4,0,.18,.35,0,0,0]]
const RUN = [
	[.40,.84,-.16,164,-7,0,6,0,0,0,0,0,0,0],
	[.40,.90,.02,8,13,0,4,0,0,0,0,0,0,0],
	[.42,.90,-.10,164,-2,-14,8,0,0,0,0,0,0,0],
	[.38,.82,-.18,164,-9,0,0,0,0,0,0,0,0,0]]
const CARRY = IDLE
# Over the shoulder, where it is kept.
const STOW = [.30,1.40,-.12,-104,-50,0,16,4,2,0,0,0,0,0]
# The second blade, waiting for its turn.
const COCK = [.44,1.10,-.10,140,30,0,0,0,0,0,0,0,0,0]
const GUARD = [.12,1.20,.50,-74,26,0,-18,-8,0,.45,.5,-.06,0,.6]
const PLUNGE = [.09,1.18,.36,0,-88,90,0,16,0,.3,.2,0,0,1]
const STUCK = [.10,.90,.52,0,-64,90,-6,32,0,1.35,1.3,.12,0,1]
const LANCE = [.17,1.02,.92,0,0,0,-38,30,0,.75,1.5,.26,0,1]
const ALOFT = [.16,1.60,-.06,6,130,90,12,-20,0,-.4,-.3,-.06,0,1]
const WHIRL = [.52,1.06,.24,72,4,0,16,13,0,.4,.5,.04,0,0]
const KEYS = {
	# Cross cut, down and across.
	0:[[.50,.36,1.34,-.20,158,46,16,50,-7,7,.30,-.5,-.10,0,0,OUT],[1.0,.20,1.04,.62,22,-2,16,-12,15,-4,.65,1.0,.16,0,0,IN],[1.20,-.26,.82,.46,-104,-30,16,-54,20,-9,.85,1.25,.20,0,0,LINE],[1.50,-.32,.80,.34,-136,-34,16,-62,18,-9,.80,1.2,.19,0,0,OUT],[2.0,-.30,.86,.28,-128,-26,16,-48,11,-6,.45,.8,.10,0,0,BOTH]],
	# The answer, rising from the far hip.
	1:[[.45,-.36,.86,.16,-152,-26,16,-64,14,-8,.90,.6,.05,0,0,OUT],[1.0,.06,1.04,.62,-14,6,16,2,10,2,.50,-.9,.15,0,0,IN],[1.22,.50,1.34,.22,108,36,16,50,-6,9,.15,-1.15,.17,0,0,LINE],[1.55,.46,1.42,.0,142,46,16,60,-9,10,.10,-1.1,.15,0,0,OUT],[2.0,.42,1.10,-.06,148,14,10,38,-3,5,.20,-.6,.05,0,0,BOTH]],
	2:[[.42,.46,1.04,-.04,118,-6,0,52,8,7,.80,-.3,0,34,0,OUT],[1.0,.52,1.04,.34,56,0,0,2,14,-10,.50,.4,.05,-150,0,IN],[1.45,.52,1.08,.30,60,4,0,0,10,-10,.30,.4,.05,-335,0,LINE],[1.70,.48,1.02,.10,96,0,0,22,8,-4,.55,.7,.05,-376,0,OUT],[2.0,.44,.94,.0,122,-8,0,16,5,0,.30,.4,0,-360,0,BOTH]],
	# Overhead, both hands, with everything behind it.
	3:[[.60,.12,1.62,-.06,4,138,90,12,-20,3,-.40,-.7,-.10,0,1,OUT],[1.0,.08,1.08,.66,0,2,90,-6,28,0,.90,1.25,.22,0,1,IN],[1.10,.06,.86,.64,0,-24,90,-8,36,0,1.15,1.35,.24,0,1,LINE],[1.55,.06,.86,.63,0,-22,90,-8,34,0,1.10,1.35,.24,0,1,OUT],[2.0,.26,.88,.34,26,-14,50,0,15,0,.50,.8,.10,0,.2,BOTH]],
	4:[[.50,.30,1.10,-.04,8,0,0,44,0,4,.50,-.6,-.12,0,1,OUT],[1.0,.16,1.05,.96,2,0,0,-44,20,0,.65,1.5,.26,0,1,OUT],[1.30,.16,1.03,.92,-3,-1,0,-46,21,0,.65,1.5,.25,0,1,LINE],[2.0,.32,.98,.24,14,8,0,8,7,0,.30,.6,.05,0,1,BOTH]],
	# Both at once, closing.
	5:[[.50,.52,1.24,-.16,134,30,0,0,-16,0,-.20,-.4,-.12,0,0,OUT],[1.0,.30,1.03,.62,22,0,0,0,20,0,.65,1.1,.20,0,0,IN],[1.20,-.08,.88,.52,-74,-18,0,0,28,0,.95,1.3,.24,0,0,LINE],[1.55,-.14,.86,.44,-92,-20,0,0,27,0,.95,1.3,.24,0,0,OUT],[2.0,.38,.90,.10,94,-18,0,0,8,0,.30,.6,.05,0,0,BOTH]],
	# The one that lifts: from the heel to the sky.
	6:[[.60,.38,.68,-.22,166,-20,-30,64,18,9,1.15,-.5,-.08,0,.5,OUT],[1.0,.22,.92,.60,26,2,-50,4,16,0,.80,1.0,.16,0,.6,IN],[1.18,.04,1.56,.46,-16,74,-90,-30,-12,-6,-.60,1.0,.18,0,.4,LINE],[1.55,.08,1.64,.20,-28,112,-90,-38,-18,-8,-.50,.8,.12,0,.2,OUT],[2.0,.40,1.14,.04,96,34,-20,4,-2,0,.10,.3,0,0,0,BOTH]],
	# A thrust on the run.
	7:[[.30,.40,1.06,.04,18,2,0,24,16,0,.50,.8,.05,0,0,OUT],[1.0,.22,1.06,.96,2,0,0,-46,28,0,.75,1.6,.28,0,0,OUT],[1.5,.20,1.04,.92,-6,-3,0,-46,26,0,.70,1.6,.26,0,0,LINE],[2.0,.44,.90,.10,88,-14,0,10,7,0,.30,.6,.03,0,0,BOTH]],
	# Full stop: a whole turn, then everything at once.
	8:[[.35,.46,.98,-.04,128,0,0,54,4,6,.90,-.3,0,40,0,OUT],[.72,.14,1.62,-.04,8,138,90,14,-18,0,-.70,-.5,-.08,-240,1,BOTH],[1.0,.08,1.08,.66,0,0,90,-8,32,0,1.0,1.35,.22,-360,1,IN],[1.08,.06,.84,.64,0,-26,90,-10,38,0,1.30,1.45,.25,-360,1,LINE],[1.70,.06,.84,.63,0,-24,90,-10,36,0,1.25,1.45,.25,-360,1,OUT],[2.0,.26,.88,.34,24,-12,50,0,17,0,.50,.8,.10,-360,.2,BOTH]],
	# The spear: from over the shoulder, then with the whole body behind it.
	11:[[.50,.28,1.46,-.06,2,-8,0,38,-6,-4,.10,.6,-.08,0,1,OUT],[1.0,.18,1.18,.94,0,-13,0,-38,25,3,.85,-1.4,.24,0,1,OUT],[1.35,.18,1.13,.91,3,-15,0,-40,27,3,.90,-1.4,.24,0,1,LINE],[2.0,.32,.98,.24,14,8,0,6,7,0,.30,-.6,.05,0,1,BOTH]],
	12:[[.50,.36,1.0,-.16,10,3,0,58,4,6,.90,-.8,-.16,0,1,OUT],[1.0,.12,1.03,1.10,0,2,0,-58,27,0,1.0,1.8,.34,0,.15,OUT],[1.40,.12,1.01,1.06,-3,1,0,-60,28,0,1.05,1.8,.33,0,.15,LINE],[2.0,.32,.98,.24,14,8,0,12,7,0,.30,.6,.05,0,1,BOTH]],
	# All the way round over the head, and down like something breaking.
	14:[[.58,.16,1.50,.02,4,-226,90,18,-18,3,-.45,-.7,-.10,0,1,OUT],[1.0,.10,1.10,.70,0,-360,90,-8,28,0,.95,1.4,.24,0,1,IN],[1.10,.08,.92,.68,0,-374,90,-10,35,0,1.20,1.45,.26,0,1,LINE],[1.60,.08,.92,.67,0,-373,90,-10,33,0,1.15,1.45,.25,0,1,OUT],[2.0,.32,.98,.24,12,-352,30,8,8,0,.30,.6,.05,0,1,BOTH]],
	# The two blades: low to high, so four quick cuts draw two crosses.
	13:[[.50,.48,.80,-.12,152,-24,-16,46,14,7,.95,.5,-.05,0,0,OUT],[1.0,.18,1.04,.62,16,8,-16,-6,10,-2,.45,1.05,.15,0,0,IN],[1.25,-.24,1.34,.38,-92,40,-16,-48,-4,-8,.05,1.15,.17,0,0,LINE],[1.60,-.30,1.38,.22,-124,50,-16,-56,-7,-9,.10,1.0,.15,0,0,OUT],[2.0,-.16,1.06,.22,-110,14,0,-32,3,-2,.30,.6,.06,0,0,BOTH]],
	# The scythe. Hips first, and the head of it comes round behind them.
	9:[[.60,.44,1.04,-.14,150,2,0,60,5,8,.75,-.9,-.10,0,1,OUT],[1.0,.30,.88,.52,44,-13,0,8,21,-5,.90,1.1,.14,0,1,IN],[1.28,-.18,.86,.48,-84,-10,0,-56,19,-12,.85,1.4,.19,0,1,LINE],[1.62,-.30,.94,.28,-126,-2,0,-68,12,-13,.60,1.3,.16,0,1,OUT],[2.0,-.26,.98,.22,-118,2,30,-50,7,-5,.40,.8,.08,0,1,BOTH]],
	10:[[.60,-.34,.94,.10,-150,-4,180,-68,14,-10,1.05,.7,0,0,1,OUT],[1.0,.02,.98,.60,-24,-4,180,-4,15,4,.65,-1.0,.14,0,1,IN],[1.30,.48,1.26,.28,86,24,180,54,-8,12,.10,-1.35,.17,0,1,LINE],[1.66,.46,1.36,.02,130,36,180,64,-12,12,0,-1.2,.12,0,1,OUT],[2.0,.46,1.10,.02,130,12,90,36,-4,5,.20,-.6,.03,0,1,BOTH]],
	15:[[.50,.46,1.02,.0,116,-8,0,58,11,8,.95,-.3,0,42,1,OUT],[1.0,.46,1.0,.40,52,-9,0,4,17,-11,.65,.5,.06,-165,1,IN],[1.45,.46,1.06,.38,54,-1,0,2,12,-11,.35,.5,.06,-345,1,LINE],[1.70,.46,1.04,.14,92,2,0,26,8,-4,.60,.8,.05,-384,1,OUT],[2.0,.46,1.02,.06,112,4,0,20,4,0,.30,.5,0,-360,1,BOTH]],
	# Into the ground with it, and lean on the handle until something answers.
	16:[[.62,.14,1.54,.0,4,126,90,14,-22,4,-.50,-.8,-.12,0,1,OUT],[1.0,.10,1.12,.64,0,14,90,-8,27,0,.95,1.35,.22,0,1,IN],[1.10,.10,.97,.62,0,4,90,-10,34,0,1.25,1.45,.24,0,1,LINE],[1.66,.10,.93,.58,0,8,90,-10,38,0,1.45,1.5,.24,0,1,OUT],[2.0,.28,.96,.34,40,22,50,6,12,0,.50,.8,.08,0,1,BOTH]]}
# Strokes a weapon performs in its own way: weapon, then step, then keys.
const OWN = {1:{1:11,3:12,4:14},2:{0:9,1:10,2:15,3:16},3:{2:13,3:13}}
# The part that cuts, base and tip, in the weapon's own space. The last is the
# classic bell blade.
const EDGE = [[Vector3(0,.62,0),Vector3(0,1.92,0)],[Vector3(0,1.02,0),Vector3(0,2.08,0)],[Vector3(.10,.86,0),Vector3(.72,1.40,0)],[Vector3(.12,.30,0),Vector3(.02,1.04,0)],[Vector3(0,.30,0),Vector3(0,1.28,0)]]
const LARGE = [.84,.84,.94,1.15,1.0]
# How far down the handle the other hand takes hold.
const SECOND = [-.145,-.42,-.49,0.0,-.13]
var now = []
var from = []
var weight = 0.0
# What the second blade is doing, and which hand leads.
var spare = []
var leader = 1.0
# How much of the body the pose has to itself. A weapon that is only being
# carried leaves the legs and the hips to whatever they were doing.
var own = 0.0
var rolls = [0.0,0.0]
# Off while something else decides where the feet go.
var feet = true

func _init():
	now = IDLE[0].duplicate()
	from = now.duplicate()
	spare = IDLE[3].duplicate()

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

# The same direction, written the way the next key writes it.
static func unwind(p):
	p[PITCH] = wrapf(p[PITCH],-180,180)
	p[YAW] = wrapf(p[YAW],-180,180)
	p[TWIST] = wrapf(p[TWIST],-180,180)
	p[SPIN] = 0.0
	return p

func remember():
	from = unwind(now.duplicate())

# The other hand takes the lead without anything jumping.
func lead(side):
	if side==leader: return
	leader = side
	var was = now
	now = spare.duplicate()
	for i in [CHEST,ROLL,LEAD,SPIN]: now[i] = -was[i]
	for i in [LEAN,CROUCH,PUSH,TWO]: now[i] = was[i]
	spare = was.duplicate()

# Where the body is at this phase of a stroke.
func at(stance,phase):
	var keys = KEYS[stance]
	var last = from
	var start = 0.0
	for key in keys:
		if phase<=key[0]:
			var to = key.slice(1,1+SIZE)
			if start==0.0:
				# Take the short way round to the first key.
				last = last.duplicate()
				for i in [YAW,TWIST]:
					if absf(to[i]-last[i])>200: last[i] += 360.0*signf(to[i]-last[i])
			return mix(last,to,shape(clampf((phase-start)/maxf(.001,key[0]-start),0,1),key[1+SIZE]))
		last = key.slice(1,1+SIZE)
		start = key[0]
	return last

static func direction(p,side=1.0):
	var yaw = deg_to_rad(p[YAW])
	var pitch = deg_to_rad(p[PITCH])
	return Vector3(sin(yaw)*cos(pitch)*side,sin(pitch),cos(yaw)*cos(pitch))

static func shift(p): return Vector3(0,-(SINK if p[CROUCH]>0 else .06)*p[CROUCH],p[PUSH])

# Where a shoulder ends up when the body does this. "arm" is whose shoulder.
static func shoulder(p,arm,side):
	var turn = Basis.from_euler(Vector3(deg_to_rad(p[LEAN]),deg_to_rad(p[CHEST])*side,deg_to_rad(p[ROLL])*side))
	return SEAT+shift(p)+turn*(SHOULDER*Vector3(arm,1,1))

static func within(root,to): return root+(to-root).limit_length(FAR)

# The edge in the hero's own space, turned by the spin of the stroke. "arm_pose"
# is for a second blade that is doing something of its own.
static func edge(p,kind,arm=1.0,side=1.0,arm_pose=null):
	var q = p if arm_pose==null else arm_pose
	var turn = Basis(Vector3.UP,deg_to_rad(p[SPIN])*side)
	var hold = within(shoulder(p,arm,side),Vector3(q[GX]*arm,q[GY],q[GZ]))
	var face = frame(q,arm)*LARGE[kind]
	return [turn*(hold+face*EDGE[kind][0]),turn*(hold+face*EDGE[kind][1])]

# Handle along Y, edge along X.
static func frame(p,side):
	var y = direction(p,side)
	var yaw = deg_to_rad(p[YAW])
	var x = Vector3(-cos(yaw)*side,0,sin(yaw))
	return Basis(x,y,x.cross(y))*Basis(Vector3.UP,deg_to_rad(p[TWIST])*side)

static func aim(rest,to):
	var a = rest.normalized()
	var b = to.normalized()
	if a.dot(b)<-.9999: return Basis(Vector3.RIGHT,PI)
	return Basis(Quaternion(a,b))

# Two bones and a fist. "to" is where the palm goes and "hold" how the weapon
# lies, both in the hero's space. No hold leaves the hand to hang. "carries" is
# whether the thing in this hand should follow the hold exactly.
func reach(s,j,to,hold,amount,carries=true):
	if amount<=.001: return
	var side = j*2-1.0
	var palm_at = Vector3(PALM.x*side,PALM.y,PALM.z)
	var handle = Vector3(0,cos(CANT),sin(CANT))
	var body = s.body.transform
	var goal = body.affine_inverse()*to
	var want = body.basis.orthonormalized().transposed()*hold if hold!=null else null
	var root = s.arms[j].position
	var d0 = s.arm_rest[j][0]
	var d1 = s.arm_rest[j][1]
	var a = d0.length()
	var b = d1.length()
	var palm = aim(d1,goal-root)
	var upper = palm
	var lower = palm
	var stretch = 1.0
	for k in 2:
		var gap = goal-palm*palm_at-root
		var far = maxf(.05,gap.length())
		stretch = clampf(far/((a+b)*.985),1.0,1.35)
		var la = a*stretch
		var lb = b*stretch
		far = clampf(far,absf(la-lb)+.005,la+lb-.0005)
		var axis = gap.normalized()
		# Elbows hang when the hand is low and open out when it is high.
		var pole = Vector3(side*.62,-.80,-.42).lerp(Vector3(side,-.10,.12),smoothstep(-.05,.42,gap.y))
		pole = (pole-axis*pole.dot(axis)).normalized()
		var along = (la*la-lb*lb+far*far)/(2.0*far)
		var elbow = axis*along+pole*sqrt(maxf(0,la*la-along*along))
		upper = aim(d0,elbow)
		var fore = (axis*far-elbow).normalized()
		lower = aim(upper*d1,fore)*upper
		palm = lower
		if want==null: continue
		# Turn the forearm until the handle can lie along the weapon...
		var h = lower*handle
		var flat_h = h-fore*h.dot(fore)
		var line = want.y
		if not carries and h.dot(line)<0: line = -line
		var flat_w = line-fore*line.dot(fore)
		if flat_w.length()>.12:
			var turn = flat_h.signed_angle_to(flat_w,fore)
			turn = rolls[j]+wrapf(turn-rolls[j],-PI,PI)
			turn = clampf(turn,-3.0,3.0)
			rolls[j] = turn
		lower = Basis(fore,rolls[j]*.5)*lower
		palm = Basis(fore,rolls[j]*.5)*lower
		# ...then bend the wrist as far as it goes.
		h = palm*handle
		var cross = h.cross(line)
		if cross.length()>.001: palm = Basis(cross.normalized(),minf(h.angle_to(line),BEND))*palm
	var arm = Transform3D(upper,root)
	var fore_ = Transform3D(upper.transposed()*lower,d0*stretch)
	var wrist = Transform3D(lower.transposed()*palm,d1*stretch)
	s.arms[j].transform = s.arms[j].transform.interpolate_with(arm,amount)
	s.elbows[j].transform = s.elbows[j].transform.interpolate_with(fore_,amount)
	s.wrists[j].transform = s.wrists[j].transform.interpolate_with(wrist,amount)
	if want!=null and carries and s.grips[j]:
		var lie = Quaternion((palm.transposed()*want).orthonormalized())
		s.grips[j].basis = Basis(Quaternion(Vector3.RIGHT,CANT).slerp(lie,amount))

# How far down the handle the second hand can actually get hold.
static func along(root,hold,way,wanted):
	var d = root-hold
	var t = d.dot(way)
	var off = (d-way*t).length()
	if off>=FAR: return t
	var half = sqrt(FAR*FAR-off*off)
	return clampf(wanted,t-half,t+half)

# How the body moves whatever it carries. A weapon has weight, so it does not
# wag with every step.
func carried(s):
	var tilt = s.body.rotation
	return Transform3D(Basis.from_euler(Vector3(tilt.x*(.8-.5*s.dodge_weight),tilt.y*.3,tilt.z*.5)),s.body.position)*Transform3D(Basis.IDENTITY,-SEAT)

# Side says which hand leads, "other" is what the second blade is doing.
func apply(s,p,amount,tool,side=1.0,other=null):
	if amount<=.001: return
	var pose = Vector3(deg_to_rad(p[LEAN]),deg_to_rad(p[CHEST])*side,deg_to_rad(p[ROLL])*side)
	s.rotation.y = s.face+deg_to_rad(p[SPIN])*side
	var gait = s.body.rotation
	var place = s.body.position
	s.body.rotation = (gait+pose*amount).lerp(pose+gait*.12,own*amount)
	s.body.position = (place+shift(p)*amount).lerp(SEAT+shift(p)+Vector3.UP*s.steps.spring*.35,own*amount)
	# The mask keeps looking at the work.
	s.head.rotation.y -= pose.y*.78*amount
	s.head.rotation.x -= pose.x*.62*amount
	s.head.rotation.z -= pose.z*.5*amount
	if feet: s.steps.stand(s,maxf(p[CROUCH]*SINK,p[CROUCH]*.06),p[LEAD]*side,p[PUSH],amount*maxf(own,1.0-smoothstep(.0,.35,s.stride_weight)))
	var body = s.body.transform
	# Carried, it goes where the body goes. In a stroke it goes where it is sent.
	var loose = Transform3D.IDENTITY.interpolate_with(carried(s),1.0-own)
	var lead_j = 1 if side>0 else 0
	var hold = within(body*s.arms[lead_j].position,loose*Vector3(p[GX]*side,p[GY],p[GZ]))
	var lie = loose.basis.orthonormalized()*frame(p,side)
	reach(s,lead_j,hold,lie,amount)
	if other!=null:
		var spot = within(body*s.arms[1-lead_j].position,loose*Vector3(-other[GX]*side,other[GY],other[GZ]))
		reach(s,1-lead_j,spot,loose.basis.orthonormalized()*frame(other,-side),amount)
		return
	var root = body*s.arms[1-lead_j].position
	if p[TWO]>.01 and SECOND[tool]!=0:
		var way = lie.y
		var spot = hold+way*along(root,hold,way,SECOND[tool]*LARGE[tool])
		var near = 1.0-smoothstep(FAR*1.02,FAR*1.35,root.distance_to(spot))
		counter(s,1-lead_j,root,hold,side,amount*own*(1.0-p[TWO]*near))
		reach(s,1-lead_j,spot,lie,amount*p[TWO]*near,false)
	else: counter(s,1-lead_j,root,hold,side,amount*own)

# A free arm goes the other way, for balance.
func counter(s,j,root,hold,side,amount):
	if amount<=.01: return
	var ahead = clampf(hold.z-root.z,-.4,.6)
	reach(s,j,root+Vector3(-side*(.30-.10*ahead),-.16-.22*clampf(hold.y-1.1,-.3,.4),-.12-.42*ahead),null,amount*.9)
