extends RefCounted
## Performances laid over the hero's gait: being hit, winning, stopping short
## and the small things somebody does when nobody asks them to do anything.
const FLINCH = .56
const JOY = 2.1
const HABITS = [2.6,2.4,1.9]
var flinch = 0.0
var blow = Vector3.BACK
var joy = 0.0
var bored = 0.0
var habit = -1
var habit_time = 0.0
var skid = 0.0
var next = 0

func reset():
	flinch = 0.0
	joy = 0.0
	bored = 0.0
	habit = -1
	skid = 0.0

# "from" is where the blow came from, in the world.
func wound(s,from):
	flinch = FLINCH
	var way = from.rotated(Vector3.UP,-s.face)
	blow = way.normalized() if way.length()>.1 else Vector3.BACK
	joy = 0.0
	habit = -1

func rejoice():
	if flinch<=0: joy = JOY
	habit = -1

func attend():
	bored = 0.0
	habit = -1

func idle(): return habit>=0

static func hump(t,a,b,c,d): return smoothstep(a,b,t)*(1.0-smoothstep(c,d,t))

func perform(s,dt,move,airborne,braking):
	flinch = maxf(0,flinch-dt)
	joy = maxf(0,joy-dt)
	skid = lerpf(skid,braking*(1.0-airborne),1-exp(-dt*16))
	var still = move.length()<.1 and airborne<.05 and s.cast<=0 and s.charge<=0 and flinch<=0 and joy<=0 and s.dodge_weight<.05
	if still: bored += dt
	else:
		bored = 0.0
		habit = -1
	if habit<0 and bored>6.0:
		habit = next%HABITS.size()
		next += 1
		habit_time = 0.0
	if habit>=0:
		habit_time += dt
		if habit_time>=HABITS[habit]:
			habit = -1
			bored = 1.5
	if skid>.02: brake(s)
	if flinch>0: stagger(s)
	if joy>0: cheer(s)
	elif habit>=0: fidget(s)

# Heels in, weight thrown back, both arms out in front to say sorry.
func brake(s):
	var k = clampf(skid,0,1)
	s.body.rotation.x -= .42*k
	s.body.position += Vector3(0,-.035,-.05)*k
	s.head.rotation.x += .26*k
	for j in 2:
		var side = j*2-1
		s.arms[j].rotation.x -= .75*k
		s.arms[j].rotation.z += side*.55*k
		s.elbows[j].rotation.x -= .3*k
	s.steps.brace(s,.5,.9,k*.8)

# Thrown the way the blow went, caught on one foot, and shaken off.
func stagger(s):
	var t = 1.0-flinch/FLINCH
	var hit = smoothstep(0,.10,t)*(1.0-smoothstep(.30,.92,t))
	var rock = sin(t*17.0)*(1.0-t)*.16
	s.body.rotation.x += blow.z*-.30*hit+rock
	s.body.rotation.z += blow.x*.62*hit
	s.body.rotation.y += .5*blow.x*hit
	s.body.position += Vector3(-blow.x*.10,-.075,-blow.z*.13)*hit
	# The head stays behind for an instant, then whips after the body.
	var late = smoothstep(.06,.24,t)*(1.0-smoothstep(.40,1.0,t))
	s.head.rotation.x += blow.z*(.30*hit-.42*late)
	s.head.rotation.z += -blow.x*(.3*hit-.45*late)
	for j in 2:
		var side = j*2-1
		s.arms[j].rotation.x -= 1.25*hit+.5*sin(t*24+j*2)*late
		s.arms[j].rotation.z += side*1.25*hit
		s.elbows[j].rotation.x -= .5*hit
		s.ears[j].rotation.x -= .7*hit*blow.z
	s.steps.brace(s,.95,-1.5*blow.z if absf(blow.z)>.4 else 1.1*blow.x,hit)

# Down, up into a turn, and hold the weapon to the sky.
func cheer(s):
	var t = JOY-joy
	var dip = hump(t,0,.13,.15,.26)
	var fly = clampf((t-.18)/.52,0,1)
	var high = sin(PI*fly)
	var pose = smoothstep(.45,.68,t)*(1.0-smoothstep(1.72,JOY,t))
	var bounce = absf(sin((t-.72)*8.5))*exp(-(t-.72)*2.6) if t>.72 else 0.0
	# Finish the turn towards whoever is watching.
	var eye = s.get_viewport().get_camera_3d()
	var home = 0.0
	if eye:
		var gap = eye.global_position-s.global_position
		home = angle_difference(s.face,atan2(gap.x,gap.z)+.35)
	s.rotation.y += (TAU+home)*smoothstep(0,1,fly)-home*smoothstep(1.72,JOY,t)
	s.body.position.y += .62*high-.10*dip-.03*bounce*pose
	for leg in s.legs: leg.position.y += .60*high
	s.body.scale *= Vector3(1+.10*dip-.05*high,1-.16*dip+.10*high,1+.10*dip-.05*high)
	s.body.rotation.x -= .10*pose-.20*dip
	s.body.rotation.z += .10*pose
	s.head.rotation.x -= .22*pose
	s.head.rotation.z += .12*pose*sin(t*7)
	var lift = maxf(high,pose)
	for j in 2:
		var side = j*2-1
		if j==1:
			s.arms[j].rotation = s.arms[j].rotation.lerp(Vector3(-2.85,0,.22),lift)
			s.elbows[j].rotation = s.elbows[j].rotation.lerp(Vector3(-.12-.25*bounce,0,0),lift)
		else:
			s.arms[j].rotation = s.arms[j].rotation.lerp(Vector3(-2.6 if fly<1 else .35,0,-.5 if fly<1 else -.95),lift)
			s.elbows[j].rotation = s.elbows[j].rotation.lerp(Vector3(-1.55 if fly>=1 else -.2,0,0),lift)
		s.ears[j].rotation.x += .5*high-.25*pose*bounce
		s.ears[j].rotation.z -= side*.16*pose
	if t>.65: s.steps.brace(s,.1,.5,pose)

func fidget(s):
	var t = habit_time
	match habit:
		0:
			# A long stretch, up on the toes, with a yawn in it.
			var k = hump(t,.1,.9,1.6,2.3)
			var strain = sin(t*31)*.018*hump(t,.8,1.1,1.4,1.7)
			s.body.scale *= Vector3(1-.05*k,1+.10*k,1-.05*k)
			s.body.rotation.x -= .17*k-strain
			s.head.rotation.x -= .30*k
			for j in 2:
				var side = j*2-1
				s.arms[j].rotation = s.arms[j].rotation.lerp(Vector3(-2.75+strain,0,side*(.42+strain)),k)
				s.elbows[j].rotation = s.elbows[j].rotation.lerp(Vector3(-.35,0,side*.2),k)
				s.ears[j].rotation.x -= .45*k
			if k>.35: s.paint_eyes(minf(1,k*1.5),0,0,0,.2)
		1:
			# A hand above the eyes, and a good look both ways.
			var k = hump(t,.05,.4,1.95,2.35)
			var way = smoothstep(.35,.8,t)-2.0*smoothstep(1.05,1.55,t)+smoothstep(1.95,2.35,t)
			s.body.rotation.y += .32*way
			s.body.rotation.x += .15*k
			s.head.rotation.y += .62*way
			s.arms[1].rotation = s.arms[1].rotation.lerp(Vector3(-2.15,-.35,.35),k)
			s.elbows[1].rotation = s.elbows[1].rotation.lerp(Vector3(-1.35,0,-.35),k)
			s.arms[0].rotation = s.arms[0].rotation.lerp(Vector3(.3,0,-.75),k)
			s.ears[0].rotation.x += .22*k
			s.ears[1].rotation.x += .22*k
		2:
			# A shake from the ears down, like something that has been rained on.
			var k = hump(t,.1,.35,.95,1.5)
			var w = sin(t*38)*k
			s.head.rotation.z += .30*w
			s.body.rotation.y += .22*sin(t*38-.9)*k
			s.body.rotation.x += .20*k
			for j in 2:
				var side = j*2-1
				s.ears[j].rotation.z += .55*sin(t*38-.6)*k
				s.tips[j].rotation.z += .7*sin(t*38-1.4)*k
				s.arms[j].rotation.z += side*(.35*k)+.25*w
				s.hem[j].rotation.z += .28*sin(t*38-1.6)*k
			if k>.3: s.paint_eyes(1,0,0,0,.3)
