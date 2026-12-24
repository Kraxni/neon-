extends RefCounted
## How the great ones move. Every attack has its own wind-up, its own blow and
## its own recovery, shared by the machines and by the people. Nothing here
## changes when or where a blow lands: it only makes it readable.
enum { RUSH, VOLLEY, WHEEL, RAIN, FAN, PULSE, STAFF, DOUBLE, CROSS, CUT, HANDS, BOOK, TRAFFIC, SQUARES }
const REST = .62
var after = 0.0
var last = 0
var clock = 0.0
var side = 1.0
var struck = false
# Results, read by whoever is wearing them.
var shift = Vector3.ZERO
var lean = Vector3.ZERO
var squash = 0.0
var arms = [Vector3.ZERO,Vector3.ZERO]
var weight = 0.0

static func ease_out(t): return 1-pow(1-clampf(t,0,1),3)

func tick(foe,dt):
	clock += dt
	after = maxf(0,after-dt)
	var telling = foe.state=="tell"
	if telling:
		if not struck: side = -side
		struck = true
		last = foe.attack
		after = 0
	elif struck:
		struck = false
		if foe.release>0 or foe.state=="charge": after = REST
	var p = clampf(1-foe.timer/maxf(.01,foe.windup),0,1) if telling else 0.0
	var q = 1-after/REST
	shift = Vector3.ZERO
	lean = Vector3.ZERO
	squash = 0
	arms = [Vector3.ZERO,Vector3.ZERO]
	weight = move_toward(weight,1.0 if telling or after>0 or foe.state=="charge" else 0.0,dt*(9.0 if telling else 4.0))
	if foe.dazed>0 or foe.stagger>0 or foe.stun>0: weight = 0
	if telling: ready(p)
	elif after>0: follow(q)
	if foe.state=="charge":
		lean = Vector3(.42,0,.05*sin(clock*30))
		arms = [Vector3(.9,0,-.45),Vector3(.9,0,.45)]
	if foe.guardian and foe.guardian.scored and foe.dazed<=0:
		if foe.guardian.open_now(): slump(foe.guardian)
		elif foe.guardian.watching: conduct()
	if foe.guardian and foe.guardian.shift>0 and foe.dazed<=0:
		# Losing patience: rear up, arms wide, shaking.
		var t = 1-foe.guardian.shift/.94
		var k = sin(PI*t)
		weight = 1
		shift = Vector3(.05*sin(clock*70)*k,.35*k,0)
		lean = Vector3(-.42*k,0,.05*sin(clock*55)*k)
		squash = -.10*k
		arms = [Vector3(-1.2*k,0,-1.35*k),Vector3(-1.2*k,0,1.35*k)]

# Down on one knee, shoulders heaving, then a last deep breath before it rises.
func slump(actor):
	var gone = actor.winded_full-actor.winded
	var down = ease_out(gone*3.2)*smoothstep(0.0,.42,actor.winded)
	var breath = sin(clock*5.4)
	weight = maxf(weight,down)
	shift = Vector3(0,-.34*down+.03*breath*down,.05*down)
	lean = Vector3((.46+.07*breath)*down,.10*sin(clock*1.3)*down,.10*side*down)
	squash = (.13+.045*breath)*down
	arms = [Vector3(.35*down,0,-.16*down),Vector3((-.95+.05*breath)*down,0,.30*down)]

# Watching its company at work, beating time with one hand.
func conduct():
	weight = maxf(weight,.8)
	lean = Vector3(-.12,.08*sin(clock*1.4),.03*sin(clock*2.8))
	shift = Vector3(0,.05*sin(clock*2.8),0)
	arms = [Vector3(-.5,0,-.95),Vector3(-1.7+.45*sin(clock*5.6),0,.35+.25*cos(clock*2.8))]

func ready(p):
	var e = ease_out(p*1.7)
	var tight = smoothstep(.72,1.0,p)*.03*sin(clock*62)
	match last:
		RUSH:
			# Sit back on the heels and paw at the ground.
			shift = Vector3(0,-.10*e,-.45*e)
			lean = Vector3(-.30*e,.10*side*e,tight)
			squash = .12*e
			arms = [Vector3(.7*e,0,-.4*e),Vector3(.7*e,0,.4*e)]
		VOLLEY,FAN:
			# Draw one arm right across the body, like dealing cards.
			var far = 1.0 if last==FAN else .6
			lean = Vector3(-.06*e,.85*far*side*e,tight)
			for i in 2: arms[i] = Vector3(-1.35*e,(-.9 if (i*2-1)==side else .2)*(i*2-1)*e,.25*(i*2-1)*e)
		WHEEL:
			shift.y = -.06*e
			lean = Vector3(.10*e,-1.1*side*e,tight)
			squash = .14*e
			arms = [Vector3(-.4*e,0,-1.45*e),Vector3(-.4*e,0,1.45*e)]
		RAIN,CROSS,HANDS:
			# Reach up and hold the weather there.
			shift.y = .42*e+.05*sin(clock*7)
			lean = Vector3(-.24*e,0,tight)
			squash = -.10*e
			for i in 2: arms[i] = Vector3(-2.85*e,0,(i*2-1)*(.35+.16*sin(clock*8+i))*e)
		PULSE,DOUBLE:
			# Crouch, spring, and be at the top of it just before the blow.
			var low = sin(PI*clampf(p/.5,0,1))
			var up = smoothstep(.48,.86,p)
			shift.y = -.16*low+1.35*up
			lean = Vector3(.12*low-.22*up,0,tight)
			squash = .22*low-.12*up
			for i in 2: arms[i] = Vector3(.8*low-2.7*up,0,(i*2-1)*(.3+.3*up))
		STAFF:
			# A conductor, giving the bar before the music starts.
			var beat = sin(p*TAU*1.5)
			lean = Vector3(-.10*e,.22*side*e,.14*beat+tight)
			arms = [Vector3(-1.75*e+.5*beat,0,-.5*e),Vector3(-1.75*e-.5*beat,0,.5*e)]
		BOOK,TRAFFIC,SQUARES:
			# One arm up, pointing at the whole room, then down it comes.
			shift.y = .18*e
			lean = Vector3(-.26*e,.18*side*e,tight)
			for i in 2: arms[i] = Vector3(-2.7*e,0,.2*(i*2-1)) if (i*2-1)==side else Vector3(.3*e,0,.7*(i*2-1)*e)
		CUT:
			var snip = absf(sin(p*PI*3.5))
			lean = Vector3(.10*e,.25*side*e,tight)
			arms = [Vector3(-1.5*e,.5*e*snip,-.35*snip),Vector3(-1.5*e,-.5*e*snip,.35*snip)]

func follow(q):
	var hit = ease_out(q*3.4)
	var calm = smoothstep(.45,1.0,q)
	var k = 1-calm
	match last:
		VOLLEY,FAN:
			var far = 1.0 if last==FAN else .65
			lean = Vector3(.16*k,lerpf(.85,-.95,hit)*far*side*k,0)
			for i in 2: arms[i] = Vector3(-1.45*k,(.9 if (i*2-1)==side else -.2)*(i*2-1)*k,.6*(i*2-1)*k)
		WHEEL:
			# All the way round, and a little too far.
			lean = Vector3(.05*k,side*(-1.1+(TAU+1.1)*ease_out(q*1.15)),0)
			arms = [Vector3(-.3*k,0,-1.5*k),Vector3(-.3*k,0,1.5*k)]
			squash = -.05*k
		BOOK,TRAFFIC,SQUARES:
			shift.y = .18*(1-hit)
			lean = Vector3(.30*hit*k,-.12*side*k,0)
			for i in 2: arms[i] = Vector3(lerpf(-2.7,-.5,hit)*k,0,.35*(i*2-1)*k)
		RAIN,CROSS,HANDS:
			shift.y = .42*(1-hit)
			lean = Vector3(.36*hit*k,0,0)
			squash = .12*sin(PI*clampf(q*2.2,0,1))
			for i in 2: arms[i] = Vector3(lerpf(-2.85,.25,hit)*k,0,(i*2-1)*.45*k)
		PULSE,DOUBLE:
			shift.y = 1.35*(1-ease_out(q*6))
			lean = Vector3(.20*k,0,0)
			squash = .30*exp(-q*5.5)*cos(q*15)
			for i in 2: arms[i] = Vector3(lerpf(-2.7,.35,ease_out(q*6))*k,0,(i*2-1)*.7*k)
		STAFF:
			lean = Vector3(.10*k,-.3*side*hit*k,-.10*side*k)
			arms = [Vector3(-1.0*k,0,-1.2*hit*k),Vector3(-1.0*k,0,1.2*hit*k)]
		CUT:
			lean = Vector3(.32*hit*k,0,0)
			arms = [Vector3(-1.55*k,.75*k,0),Vector3(-1.55*k,-.75*k,0)]
		RUSH:
			lean = Vector3(-.28*sin(PI*q),0,0)
