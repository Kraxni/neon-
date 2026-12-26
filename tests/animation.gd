extends RefCounted
## Test the actual nested pivots that drive the skin, including the motion
## of a planted boot in world space, across three simulation rates.
func run(t):
	var g = t.g
	var s = g.spirit
	g.start(false)
	g.battle.clear()
	g.chapter=3
	t.check(s.steps.knees.size()==2 and s.elbows.size()==2 and s.hem.size()==4,"complete articulated limbs and hem")
	for hz in [30,60,120]:
		var dt = 1./hz
		for pace in [2.55,6.,8.55]:
			s.reset_pose()
			s.face=PI
			s.facing=Vector3.FORWARD
			var contact = [null,null]
			var pairs = 0
			var slip = 0.0
			var error = 0.0
			var lowest = INF
			var steps = 0
			var flex = 0.0
			for frame in hz*3:
				s.animate(dt,Vector3.FORWARD*pace,.0,.0)
				if frame<hz: continue
				if s.footfall: steps+=1
				for j in 2:
					var sole = s.legs[j].transform*s.steps.knees[j].transform*s.steps.ankles[j].transform
					var bottom = sole*Vector3(0,-s.steps.ANKLE,.042)
					lowest = minf(lowest,bottom.y)
					error = maxf(error,sole.origin.distance_to(s.steps.targets[j]))
					flex = maxf(flex,s.steps.knees[j].quaternion.get_angle())
					if absf(bottom.y)<.0001 and absf(sole.basis.z.y)<.001:
						var point = bottom.rotated(Vector3.UP,s.face)+Vector3.FORWARD*pace*frame*dt
						if contact[j]!=null:
							pairs+=1
							slip = maxf(slip,point.distance_to(contact[j]))
						contact[j] = point
					else: contact[j] = null
			var label = "%d Hz at %.2f m/s"%[hz,pace]
			t.check(error<.0001 and lowest>-.008,"heel placement "+label+" error %.5f low %.4f"%[error,lowest])
			t.check(flex>.46 and steps>=4 and steps<14,"bent knees and audible footfalls "+label+" flex %.2f, %d steps"%[flex,steps])
			if hz>30 or pace<6:
				t.check(pairs>1 and slip<.003,"planted boots "+label+" drift %.5f over %d pairs"%[slip,pairs])
			t.check(absf(s.tails[0][0].rotation.x-s.tails[0][6].rotation.x)>.016,"scarf articulates "+label)
		s.animate(dt,Vector3.ZERO,.0,.0)
		t.check(s.sway_speed<0,"body anticipates a stop at %d Hz"%hz)
		for frame in hz:
			s.animate(dt,Vector3.ZERO,.0,.0)
		t.check(s.stride_weight<.0001 and absf(s.sway_speed)<.001,"idle settles at %d Hz"%hz)
		for n in 4:
			s.attune(n)
			for frame in 3: s.animate(dt,Vector3.ZERO,.0,.0)
		for frame in hz: s.animate(dt,Vector3.ZERO,.0,.0)
		for i in 4:
			t.check(i==3 or not s.adornments[i][0].visible and not s.adornments[i][1].visible,"single form after quick switching")
		for frame in hz:
			s.animate(dt,Vector3.RIGHT*6.,sin(PI*frame/hz)*1.41,.0)
		for frame in maxi(1,int(.10*hz)): s.animate(dt,Vector3.ZERO,0,0)
		t.check(s.compress>.36,"weighted landing at %d Hz"%hz)
		for frame in hz: s.animate(dt,Vector3.ZERO,0,0)
		t.check(is_zero_approx(s.compress),"landing resolves")
		for joint in s.controls:
			if not joint.transform.is_finite(): t.check(false,"invalid pose for "+joint.name)
	s.reset_pose()
	s.face = 0.
	s.facing = Vector3.BACK
	s.react()
	s.watch(Vector3(.94,0,1))
	for frame in 37: s.animate(1./60,Vector3.ZERO,.0,.0)
	t.check(s.curiosity>.86 and s.head.rotation.y>.26 and s.expressions.y>.66,"turn to a nearby guide and smile")
	s.hurt=.3
	s.greeting = 0.
	for frame in 6: s.animate(1./60,Vector3.ZERO,.0,.0)
	t.check(s.expressions.y<-.29 and s.expressions.x<.61,"distinct recoil expression")
	s.hurt=.0
	for frame in 45: s.defeat(1./60)
	s.reset_pose()
	t.check(s.recovery_time>0.5 and s.fallen==0,"recovery plays after defeat")
	for frame in 60: s.animate(1./60,Vector3.ZERO,.0,.0)
	t.check(s.recovery_time==0 and s.steps.soles[0].y<.003,"recover to grounded idle")
	g.start(false)
