extends RefCounted
## Throwing an element. A throw is played like a stroke of a weapon: a few keys
## for the whole body, one after the other. What is thrown gathers in the palm
## while the arm goes back and leaves from that same palm at phase 1, so the
## shot and the hand are never in two places.
##
## A key is [phase, hand x, y, z, yaw, pitch, twist, other hand x, y, z, chest,
## lean, roll, crouch, lead foot, push, spin, ease]. Hands are measured from
## their own shoulder, x outwards, z ahead, so an arm is as straight as the key
## says whatever the body is doing. Everything is written for the right hand: a
## throw with the left one is the mirror of it. Yaw, pitch and twist only matter
## to a hand with a blade in it. Phase 0 is wherever the hands were, 1 the
## moment it leaves, 2 the end.
const Figure = preload("res://game/figure.gd")
enum {HX,HY,HZ,YAW,PITCH,TWIST,OX,OY,OZ,CHEST,LEAN,ROLL,CROUCH,LEAD,PUSH,SPIN,SIZE}
# Seconds from the press to the moment it leaves, and from there to the end.
const LEAD_IN = [.066,.066,.083,.050]
const TAIL = [.42,.42,.46,.32]
const HEAVY = 1.5
const KEYS = [
	# Fire. Over the shoulder like a stone, round from the side, then with both arms.
	[[[.6,.2,.34,-.36,0,0,0,-.05,.08,.5,50,-13,7,.15,.35,-.09,0,0],[1,-.05,.06,.53,0,0,0,.22,-.34,-.24,-36,18,-4,.55,-1.05,.16,0,2],[1.25,-.3,-.34,.26,0,0,0,.3,-.22,-.34,-60,28,-8,.75,-1.2,.21,0,1],[1.48,-.3,-.4,.14,0,0,0,.3,-.24,-.32,-61,25,-7,.7,-1.18,.2,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,-16,7,-2,.25,-.55,.06,0,3]],
	 [[.58,.46,-.02,-.26,0,0,0,-.08,.04,.48,54,3,9,.6,.45,-.07,0,0],[1,-.02,.02,.53,0,0,0,.24,-.32,-.26,-34,16,-7,.6,-1,.16,0,2],[1.24,-.46,.16,.2,0,0,0,.32,-.2,-.34,-63,13,-13,.45,-1.18,.18,0,1],[1.48,-.46,.2,.08,0,0,0,.32,-.22,-.32,-65,9,-13,.4,-1.12,.17,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,-18,4,-3,.2,-.5,.05,0,3]],
	 [[.62,-.06,.5,-.18,0,0,0,-.06,.5,-.18,14,-26,0,-.45,-.45,-.13,0,0],[1,-.08,.06,.53,0,0,0,-.08,.06,.53,-6,28,0,.95,-1.35,.25,0,2],[1.14,-.04,-.36,.38,0,0,0,-.04,-.36,.38,-9,41,0,1.3,-1.45,.27,0,1],[1.48,-.02,-.42,.32,0,0,0,-.02,-.42,.32,-9,38,0,1.25,-1.45,.27,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,0,8,0,.3,-.6,.07,0,3]]],
	# Water. Scooped up from the hip, flung back the other way, then pushed out.
	[[[.58,.22,-.36,-.32,0,0,0,-.05,-.02,.48,50,14,10,1,.3,-.05,0,0],[1,-.06,-.02,.54,0,0,0,.3,-.24,-.26,-28,8,-3,.55,-1,.16,0,2],[1.28,-.22,.4,.28,0,0,0,.38,-.1,-.28,-54,-7,-7,.05,-1.05,.16,0,1],[1.48,-.26,.46,.1,0,0,0,.38,-.14,-.26,-57,-10,-8,0,-1,.15,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,-16,2,-2,.2,-.5,.05,0,3]],
	 [[.56,-.42,-.2,.2,0,0,0,.2,-.3,-.3,-54,12,-8,.85,-.35,-.04,0,0],[1,-.02,0,.54,0,0,0,.3,-.24,-.26,4,10,0,.55,1,.16,0,2],[1.28,.42,.18,.26,0,0,0,.24,-.16,.36,42,-2,8,.15,1.08,.16,0,1],[1.48,.5,.18,.08,0,0,0,.24,-.2,.34,47,-6,9,.1,1.02,.15,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,12,2,2,.2,.5,.05,0,3]],
	 [[.62,-.06,-.26,.06,0,0,0,-.06,-.26,.06,16,-8,0,.95,.4,-.14,0,0],[1,-.08,0,.55,0,0,0,-.08,0,.55,0,17,0,.85,-1.35,.28,0,2],[1.22,-.02,.02,.55,0,0,0,-.02,.02,.55,0,19,0,.95,-1.4,.29,0,1],[1.48,.3,.1,.4,0,0,0,.3,.1,.4,0,9,0,.7,-1.3,.24,0,3],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,0,3,0,.25,-.6,.07,0,3]]],
	# Leaf. Torn out of the ground, driven in with the heel of the hand, then both.
	[[[.58,.02,-.52,.16,0,0,0,.3,-.16,-.36,22,46,5,1.55,-.9,.02,0,0],[1,-.04,.06,.54,0,0,0,.26,-.3,-.3,-26,8,-3,.4,-1.05,.15,0,2],[1.26,-.04,.5,.22,0,0,0,.3,-.28,-.3,-44,-15,-5,-.3,-1,.13,0,1],[1.48,0,.53,.05,0,0,0,.3,-.3,-.28,-44,-18,-5,-.3,-.95,.12,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,-14,2,-1,.2,-.5,.05,0,3]],
	 [[.58,.1,-.22,-.2,0,0,0,-.06,.04,.5,48,-6,4,.1,.45,-.1,0,0],[1,-.08,-.02,.55,0,0,0,.14,-.26,-.2,-42,16,0,1.05,-1.3,.24,0,2],[1.12,-.08,-.02,.55,0,0,0,.14,-.26,-.22,-45,18,0,1.15,-1.35,.25,0,1],[1.48,-.08,-.03,.53,0,0,0,.14,-.26,-.22,-43,16,0,1.05,-1.3,.24,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,-14,5,-1,.3,-.6,.07,0,3]],
	 [[.62,-.04,-.52,.14,0,0,0,-.04,-.52,.14,0,50,0,1.75,-1.1,.04,0,0],[1,-.04,.1,.53,0,0,0,-.04,.1,.53,0,3,0,.3,-1.2,.17,0,2],[1.26,.12,.5,.1,0,0,0,.12,.5,.1,0,-19,0,-.35,-1.1,.12,0,1],[1.48,.18,.48,-.06,0,0,0,.18,.48,-.06,0,-22,0,-.35,-1.05,.11,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,0,0,0,.2,-.5,.05,0,3]]],
	# Wind. A flick each way, then a whole turn on the ball of the foot.
	[[[.54,-.42,.16,.22,-120,22,0,.28,-.24,-.28,-44,4,-6,.35,-.2,0,0,0],[1,0,.06,.54,-6,6,0,.3,-.26,-.26,-2,13,0,.5,.95,.13,0,2],[1.26,.48,-.04,.2,104,-6,0,.28,-.24,-.24,38,8,7,.4,1,.13,0,1],[1.48,.52,-.08,.04,122,-8,0,.28,-.26,-.22,43,5,7,.35,.95,.12,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,10,3,2,.18,.45,.03,0,3]],
	 [[.54,.38,.3,-.2,140,42,0,-.02,-.02,.44,46,-5,7,.05,.3,-.05,0,0],[1,-.04,0,.54,18,2,0,.3,-.28,-.26,-16,15,-3,.55,-1,.14,0,2],[1.26,-.42,-.3,.16,-112,-30,0,.3,-.2,-.32,-52,15,-9,.65,-1.08,.15,0,1],[1.48,-.42,-.34,.04,-130,-34,0,.3,-.22,-.3,-55,12,-9,.6,-1,.14,0,0],[2,.06,-.42,.1,40,-22,0,.06,-.42,.04,-12,4,-2,.2,-.45,.04,0,3]],
	 [[.6,.44,0,-.24,130,0,0,-.3,.02,.36,56,6,7,.75,.2,-.05,54,0],[1,.1,.04,.53,26,0,0,.42,-.04,.22,-4,14,0,.6,-1,.15,0,2],[1.55,.53,.06,0,92,4,0,.53,.02,0,0,7,-8,.35,.5,.08,-330,0],[1.7,.52,0,.04,96,0,0,.52,-.02,.02,0,6,-5,.4,.5,.07,-360,3],[2,.1,-.4,.08,60,-20,0,.08,-.4,.06,0,3,0,.18,.4,.03,-360,3]]]]
# Everything at once, from the middle outwards.
const NOVA = [[.6,-.14,-.12,.36,0,0,0,-.14,-.12,.36,0,30,0,1.3,.4,0,0,0],[1,.46,.22,.16,90,10,0,.46,.22,.16,0,-10,0,-.3,.8,.03,0,2],[1.5,.48,.24,0,96,12,0,.48,.24,0,0,-14,0,-.3,.8,.03,0,0],[2,.1,-.4,.08,60,-20,0,.1,-.4,.08,0,3,0,.2,.4,.02,0,3]]
# Where the weapon goes meanwhile, thrown back for balance: the hand from its
# shoulder, then yaw, pitch and twist.
const BEHIND = [[.26,-.30,-.24,142,-14,0],[.34,-.10,-.10,150,70,0],[.34,-.12,-.10,118,72,-96],[.28,-.28,-.28,150,-22,0]]
var on = false
# What is on its way out: whatever battle.gd wrote down when the key went down.
var order = null
var el = 0
var beat = 1
var side = 1.0
var both = false
var age = 0.0
var lead = .066
var tail = .3
var amount = 0.0
var keys = []
var from = []
var row = []
var trail = [0.0,0.0]

func reset():
	on = false
	order = null
	amount = 0.0

func begin(s,element,step,armed,what=null,quick=1.0):
	var last = side
	el = element
	beat = step
	keys = KEYS[el][beat-1]
	# With a weapon out the other hand throws. Two blades, or none, take turns.
	side = -1.0 if armed and el!=3 else (1.0 if beat!=2 else -1.0)
	both = beat==3 and (not armed or el==3)
	set_off(s,last,quick*(HEAVY if beat==3 else 1.0)*LEAD_IN[el],TAIL[el]*(1.35 if beat==3 else 1.0))
	order = what

func burst(s,element):
	var last = side
	el = element
	beat = 3
	keys = NOVA
	side = 1.0
	both = true
	order = null
	set_off(s,last,.05,.5)

func set_off(s,last,time,rest):
	from = []
	from.resize(SIZE)
	from.fill(0.0)
	if on: for i in range(CHEST,SIZE): from[i] = row[i]*(1.0 if side==last or i in [LEAN,CROUCH,PUSH] else -1.0)
	from[SPIN] = 0.0
	# From wherever the hands really are.
	for j in 2:
		var p = held(s,j)-s.body.transform*s.arms[j].position
		var mine = (j*2-1)*side>0
		var at_ = HX if mine else OX
		from[at_] = p.x*(j*2-1)
		from[at_+1] = p.y
		from[at_+2] = p.z
	on = true
	age = 0.0
	lead = time
	tail = rest

# A palm in the hero's own space.
func held(s,j): return s.body.transform*(s.arms[j].transform*(s.elbows[j].transform*(s.wrists[j].transform*(Figure.PALM*Vector3(j*2-1,1,1)))))

func phase(at_=age): return at_/lead if at_<lead else minf(2.0,1.0+(at_-lead)/tail)

func due(): return order!=null and age>=lead-.0005

func tick(dt):
	if not on: return
	age += dt
	if phase()>=2.0:
		on = false
		amount = 0.0

func at(u):
	var last = from
	var start = 0.0
	for key in keys:
		if u<=key[0]:
			var t = Figure.shape(clampf((u-start)/maxf(.001,key[0]-start),0,1),key[SIZE+1])
			var out = []
			out.resize(SIZE)
			for i in SIZE: out[i] = lerpf(last[i],key[i+1],t)
			# Hands swing round the shoulder, they do not cut through it.
			for i in [HX,OX]:
				var swing = Vector3(last[i],last[i+1],last[i+2]).slerp(Vector3(key[i+1],key[i+2],key[i+3]),t)
				for k in 3: out[i+k] = swing[k]
			return out
		last = key.slice(1,1+SIZE)
		start = key[0]
	return last

# Laid over whatever the body was doing. "figure" holds the weapon, "armed" is
# whether there is one in the hand.
func perform(s,figure,kind,armed,dt):
	if not on: return
	var u = phase(age+dt)
	row = at(u)
	trail = [phase(),u]
	var p = row
	amount = minf(amount+dt*34,1.0)*(1.0-smoothstep(1.74,2.0,u))
	# On the run and in the air the legs keep to their own business.
	var own = (1.0-smoothstep(.12,.55,s.stride_weight))*(1.0-smoothstep(.0,.35,s.previous_air))*(1.0-s.dodge_weight)
	var a = amount*(1.0-sin(PI*s.tumble) if s.tumble>0 else 1.0)
	var pose = Vector3(deg_to_rad(p[LEAN])*lerpf(.55,1.0,own),deg_to_rad(p[CHEST])*side,deg_to_rad(p[ROLL])*side)
	var gait = s.body.rotation
	var place = s.body.position
	var shift = Vector3(0,-(Figure.SINK if p[CROUCH]>0 else .06)*p[CROUCH],p[PUSH])
	s.rotation.y = s.face+deg_to_rad(p[SPIN])*side*a
	s.body.rotation = (gait+pose*a).lerp(pose+gait*.12,own*a)
	s.body.position = (place+shift*a*.4).lerp(Figure.SEAT+shift+Vector3.UP*s.steps.spring*.35,own*a)
	# The mask keeps looking at where it is going.
	s.head.rotation.y -= pose.y*.80*a
	s.head.rotation.x -= pose.x*.70*a
	s.head.rotation.z -= pose.z*.5*a
	var w = figure.weight
	var base = figure.now
	s.steps.stand(s,lerpf(maxf(base[Figure.CROUCH]*Figure.SINK,0)*w,maxf(p[CROUCH]*Figure.SINK,p[CROUCH]*.06),a),lerpf(base[Figure.LEAD]*w,p[LEAD]*side,a),lerpf(base[Figure.PUSH]*w,p[PUSH],a),maxf(a,w)*own)
	var j = 1 if side>0 else 0
	var body = s.body.transform
	var mine = body*s.arms[j].position+limit(p,HX,side)
	var other = body*s.arms[1-j].position+limit(p,OX,-side)
	if armed:
		var level = Transform3D.IDENTITY.interpolate_with(figure.carried(s),1.0-a)
		var gone = smoothstep(.15,1.05,u)*a
		for h in ([1] if el!=3 else [0,1]):
			var hs = h*2-1.0
			var rest = figure.now if h==1 else figure.spare
			var root = body*s.arms[h].position
			var hold = Figure.within(root,level*Vector3(rest[0]*hs,rest[1],rest[2]))
			var lie = rest.duplicate()
			var throws = h==j or both
			var to = (mine if h==j else other) if throws else root+limit(BEHIND[kind],0,hs)
			for i in 3: lie[3+i] = lerpf(rest[3+i],p[YAW+i] if throws else BEHIND[kind][3+i],a if throws else gone)
			figure.reach(s,h,hold.lerp(to,a if throws else gone),level.basis.orthonormalized()*Figure.frame(lie,hs),maxf(w,a))
		if el!=3: figure.reach(s,j,mine,null,a)
	else:
		figure.reach(s,j,mine,null,a)
		figure.reach(s,1-j,other,null,a*(1.0 if both else .85))

# An arm at full stretch gives a little more than it has.
static func limit(p,i,hand): return Vector3(p[i]*hand,p[i+1],p[i+2]).limit_length(Figure.FAR*1.08)

# The arm, or the blade in it, leaves its path in the air.
func trace(s,flair,armed):
	if not on: return
	var before = maxf(keys[0][0],trail[0])
	var now = minf(1.4,trail[1])
	if now<=before: return
	var j = 1 if side>0 else 0
	var root = s.body.transform*s.arms[j].position
	var n = clampi(ceili((now-before)/.05),1,10)
	for i in range(1,n+1):
		var p = at(lerpf(before,now,float(i)/n))
		var hold = root+limit(p,HX,side)
		var turn = Transform3D(Basis(Vector3.UP,s.face+deg_to_rad(p[SPIN])*side),s.global_position)
		if armed and el==3:
			var face = Figure.frame([0,0,0,p[YAW],p[PITCH],p[TWIST]],side)*Figure.LARGE[3]
			flair.swipe("throw%d"%s.get_instance_id(),turn*(hold+face*Figure.EDGE[3][0]),turn*(hold+face*Figure.EDGE[3][1]),flair.HOT[3],.95,3)
		else:
			var out = (hold-root).normalized()
			flair.swipe("throw%d"%s.get_instance_id(),turn*(hold-out*.10),turn*(hold+out*.17),flair.HOT[el],.9,el)

func show(s,flair,armed):
	if order==null: return
	flair.gather(spot(s,armed),el,lerpf(.10,.26 if beat==3 else .19,minf(1,age/lead)))

# Where it is being gathered, and where it leaves from.
func spot(s,armed):
	if armed and el==3:
		var p = Vector3.ZERO
		for j in 2:
			if both or (j==1)==(side>0): p += s.grips[j].global_transform*Vector3(0,.62,0)
		return p*(.5 if both else 1.0)
	var j = 1 if side>0 else 0
	var hand = s.wrists[j].global_transform*(Figure.PALM*Vector3(side,1.9,1))
	if not both: return hand
	return (hand+s.wrists[1-j].global_transform*(Figure.PALM*Vector3(-side,1.9,1)))*.5
