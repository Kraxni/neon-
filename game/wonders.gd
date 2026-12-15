extends Node3D
## Silhouettes, landmarks, and wildlife shared by the isles.
const Map = preload("res://game/chart.gd")
const BRASS = "e9a550"
const GOLD = "ffdf86"
const SEA = "225674"
var kit
var world
var wheels = []
var floaters = []
var fins = []
var tail = []
var ray
var pollinators = []
var roost = -1
const PETAL_WINGS = [
	["ffc750","ff865f"],["7debf0","f2a5d1"],["ff9fca","fff6b4"],
	["ecc3ff","9afeff"],["b2a0fd","ea899d"],["ffb16d","fffaba"]]
const ROOSTS = [
	Vector3(-3,0,3.5),Vector3(4.9,0,2.7),Vector3(3.7,0,-2.1),
	Vector3(-6.8,0,-3.8),Vector3(-4.1,0,5.2),Vector3(7.1,0,-5.1)]
var clock = 0.0

func build(land):
	world = land
	kit = land.kit
	for i in 5:
		var c = Map.CENTERS[i]
		match i:
			0: lanterns(c)
			1: baths(c)
			2: orchard(c)
			3: mills(c)
			4: temple(c)
		kit.flush(self)
	glider()
	for j in ROOSTS.size():
		var moth = kit.node(self)
		var size = .18+.053*(j%3)
		kit.part(moth,"PearlFruit",Vector3.ZERO,Vector3(.16,.23,.76)*size,"5f324e",0,Vector3(.19,0,0))
		kit.part(moth,"bud",Vector3.BACK*.26*size,Vector3.ONE*.29*size,"fffec0",1)
		var wings = []
		for side in [-1,1]:
			var wing = kit.part(moth,"MothWing",Vector3.ZERO,Vector3.ONE*size,GOLD,11)
			if side<0: wing.rotation.y = PI
			wings.append(wing)
		pollinators.append([moth,wings,Vector3.ZERO])
		moth.hide()

func butterflies(dt,player,won):
	var index = 5 if Map.flat(player-Map.HAVEN).length_squared()<80 else -1
	if index<0:
		for i in Map.CENTERS.size():
			if Map.flat(player-Map.CENTERS[i]).length_squared()<274:
				index = i
				break
	if index==4 and not won: index = -1
	if index!=roost:
		for j in pollinators.size():
			var bug = pollinators[j]
			bug[0].visible = index>=0
			bug[2] = Vector3.ZERO
			if index>=0:
				for wing in bug[1]:
					wing.material_override = kit.material(PETAL_WINGS[index][j%2],11)
	if index>=0:
		for j in pollinators.size():
			var bug = pollinators[j]
			var n = bug[0]
			var t = clock*(.78+.08*j)+j*1.93
			var pos = ROOSTS[j]+Vector3(1.32*sin(t),0,.68*sin(2*t+.16))
			if index==5: pos = Map.HAVEN+pos*.49
			else: pos = Map.on_land(index,Map.CENTERS[index]+pos)
			var delta = Map.flat(pos-player)
			var flee = 1-smoothstep(.35,2.31,delta.length())
			var response = (delta.normalized()*1.11+Vector3.UP*1.39)*flee
			bug[2] = bug[2].lerp(response,1-exp(-dt*(6.3 if flee>.24 else 1.42)))
			var bob = .92+.38*sin(t*1.5)+.17*sin(t*3.7)
			n.position = pos+bug[2]+Vector3.UP*bob
			n.rotation = Vector3(.18*sin(t*2.16),atan2(1.32*cos(t),1.36*cos(2*t+.16)),.26*sin(t*2.4))
			var stroke = .41+sin(t*21)*.92
			for wing in bug[1]: wing.rotation.z = stroke
			if index!=roost: n.reset_physics_interpolation()
	roost = index

func lanterns(c):
	for side in [-1,1]:
		var a = c+Vector3(7.5*side,5.9,-5.8)
		var b = c+Vector3(10.3*side,4.3,5.8)
		for start in [a,b]:
			kit.beam("disc",Vector3(start.x,c.y,start.z),start,.147,"823a3d",6)
			kit.add("bud",start,Vector3.ONE*.26,GOLD,1)
		var last = a
		for j in 11:
			var t = (j+1)/11.0
			var p = a.lerp(b,t)-Vector3.UP*sin(PI*t)*1.18
			kit.beam("disc",last,p,.034,"45273a",6)
			last = p
			if j%2: continue
			kit.beam("disc",p,p-Vector3.UP*.29,.023,GOLD)
			var q = p-Vector3.UP*.59
			kit.add("LampSilk",q,Vector3(.49,.68,.49),"ff7450",24)
			for y in [-.29,0,.29]:
				world.disk(q+Vector3.UP*y,.51-abs(y)*.64,.054,GOLD,6)
			kit.add("drop",q-Vector3.UP*.51,Vector3(.1,.33,.1),"ffc442")
	# Drifting paper lanterns leave the bridge and its normal camera arm clear.
	for i in 9:
		var side = 1. if i%2 else -1.
		var p = Vector3(-1.8+side*(4.6+2.5*sin(i*1.6)),7.9+sin(i*29)*2.4,-13-i*2)
		var n = kit.node(self,p)
		kit.part(n,"LampSilk",Vector3.ZERO,Vector3(1,1.42,1),"ff7f4d",24,Vector3(PI,0,0))
		kit.part(n,"disc",Vector3.DOWN*.71,Vector3(.74,.122,.74),GOLD)
		kit.part(n,"bud",Vector3.DOWN*.78,Vector3.ONE*.39,"fff67c",1)
		floaters.append([n,p])

func baths(c):
	for side in [-1,1]:
		var p = c+Vector3(side*6.25,0,-1)
		for i in 3:
			world.disk(p+Vector3.UP*(.018+i*.013),6.8-.39*i,.03,["214c67",BRASS,"36c0d2"][i],7 if i==2 else 0)
		for j in 10:
			var q=p+world.unit(j*TAU/10)*2.55+Vector3.UP*.067
			world.disk(q,.67,.032,"4f9881")
			kit.add("bud",q+Vector3.UP*.16,Vector3(.34,.4,.28),"ffc2ab")
		# A set of elevated viaducts spilling into the baths.
		for j in 3:
			var q=c+Vector3(side*(9.8+j*.18),0,-6.7+j*4.9)
			if side<0 and j==2: q.z+=2.5
			world.blocks.append([q,.86])
			var start=q+Vector3.UP*5.15
			kit.beam("Colonnade",q,start,1.99,"346886",6)
			for y in [0,1,4.51,5.24]:
				world.disk(q+Vector3.UP*y,2,.24,BRASS,6)
			if j==2: break
			var span=3.7 if side<0 and j==1 else 2.45
			kit.add("box",start+Vector3.BACK*span,Vector3(1.14,.93,2*span+.7),SEA,6)
			kit.add("box",start+Vector3.BACK*span+Vector3.UP*.42,Vector3(1.22,.19,2*span+.7),GOLD,6)
			var last=start-Vector3.UP*2.11
			for k in 10:
				var theta=(k+1)*PI/10
				var end=start+Vector3(0,-2.11+sin(theta)*1.91,span-cos(theta)*span)
				kit.beam("box",last,end,.49,"f3c697",6)
				last=end
			world.waterfall(start+Vector3(-side*.72,.51,2.48),1.21,PI/2)

func orchard(c):
	for j in 18:
		var p = c+world.unit(j*TAU/18)*11.1
		if absf(p.x-c.x)<5.6 or (p.x>c.x and absf(p.z-c.z-2.6)<2): continue
		var h = 2.25+sin(j*3.82)*1.01
		var top = p+Vector3(0,h,0)
		kit.beam("bell",p,top,.49,"337270",6)
		for k in 6:
			var v = world.unit(k*TAU/6)
			kit.beam("bell",top,top+v*1.12+Vector3.UP*.54,.58,"ffd583",6)
			kit.beam("drop",p+Vector3.UP*.31,p+Vector3.UP*1.3+v,.47,"7ed760",6)
		kit.add("PearlFruit",top+Vector3.UP*.39,Vector3.ONE*.86,"ff7671",1,Vector3(0,j,0))
		for k in 3:
			var v = world.unit(k*2.2)
			kit.add("Prism",top+v*.45+Vector3.UP*1.07,Vector3(.52,2.62,.52),"90ffff",6,Vector3(v.z*.45,0,-v.x*.45))
	for side in [-1,1]:
		var last = c+Vector3(side*8,0,-8)
		for j in 14:
			var t = (j+1)*PI/28
			var p = c+Vector3(side*(8*cos(t)-.4),7.84*sin(t),-8.5+2*sin(t*4))
			kit.beam("stone",last,p,1.42-j*.064,"713f66",6)
			if j>5:
				kit.add("bud",p+Vector3.UP*.36,Vector3(1.65,1,1.7),"fa7998",6)
				var q = p-Vector3.UP*world.rnd(.4,1.7)
				kit.beam("disc",p,q,.042,"7ddb92",6)
				kit.add("bud",q,Vector3(.18,.33,.18),GOLD,1)
			last=p

func mills(c):
	for side in [-1,1]:
		var p = c+Vector3(9*side,0,-6.75)
		kit.add("bell",p+Vector3.UP*3.1,Vector3(3.3,6.2,3.3),"ffe6bf",6)
		for h in [1,3,5.66,6.2]: world.disk(p+Vector3.UP*h,3.69-h*.19,.3,SEA,6)
		kit.add("Pagoda",p+Vector3.UP*7.45,Vector3(3.4,3.4,3.4),"c34852",6)
		var hub = kit.node(self,p+Vector3(0,5.53,1.87))
		wheels.append(hub)
		kit.flush(self)
		kite_rotor(hub,side)
		world.blocks.append([p,1.3])
	for j in 7:
		var p=c+Vector3(-18+6*j,11+sin(j*2.34)*3,-14-cos(j*2)*6)
		var n=kit.node(self,p)
		floaters.append([n,p])
		kit.part(n,"orb",Vector3.ZERO,Vector3(3.2,3.65,3.2),"ef574f")
		for y in [-.53,.53]:
			kit.part(n,"disc",Vector3.UP*y,Vector3(3.12,.25,3.12),GOLD)
		for side in [-1,1]:
			kit.part(n,"disc",Vector3(.46*side,-1.95,0),Vector3(.06,1.43,.06),BRASS)
		kit.part(n,"bell",Vector3.DOWN*2.55,Vector3(1.25,.81,1.25),SEA,0,Vector3(PI,0,0))

func kite_rotor(hub,side):
	var size = Vector3(2.24,3.37,1.32)
	for j in 5:
		var rot = Basis(Vector3.BACK,j*TAU/5)
		var start = rot.y*.71
		kit.add("disc",rot.y*2.03,Vector3(.126,4.06,.126),SEA,6,rot)
		kit.add("SkySail",start,size,["f57849","ed4854","ff9957","eb5953","ff7a3d"][j],23,rot)
		kit.add("SailWire",start,size,GOLD,6,rot)
		kit.add("bud",rot.y*4.12,Vector3(.17,.3,.17),GOLD,6,rot)
	kit.add("CopperWheel",Vector3.BACK*.33,Vector3.ONE*1.03,BRASS,6,Vector3(PI*.5,0,0))
	kit.add("orb",Vector3.ZERO,Vector3.ONE*.86,SEA,6)
	kit.add("orb",Vector3.BACK*.34,Vector3.ONE*.49,GOLD,1)
	kit.flush(hub)
	hub.rotation.z = side*.43

func temple(c):
	for j in 28:
		var d=world.unit(TAU*j/28)
		if d.z>.64: continue
		var p = c+d*13.05
		var h = 4.58-3.59*d.z+sin(j*8.8)*1.7
		kit.beam("Colonnade",p,p+Vector3.UP*h,1.86,"504369",6)
		for y in [.55,h*.68,h]:
			world.disk(p+Vector3.UP*y,1.69,.25,BRASS,6)
		kit.add("drop",p+Vector3.UP*(h+1),Vector3(.8,2.14,.8),"ae4d82",6)
		world.blocks.append([p,.75])
	for i in 36:
		var angle=i*TAU/36
		var p=c+world.unit(angle)*9.15+Vector3.UP*.087
		kit.add("box",p,Vector3(.54,.035,.115),GOLD,1,Vector3(0,-angle,0))

func glider():
	# A wind ray with jointed fins and a line of brass scales.
	ray=kit.node(self)
	kit.part(ray,"orb",Vector3.ZERO,Vector3(3.5,1.68,5.4),"28709e")
	kit.part(ray,"orb",Vector3(0,-.39,.17),Vector3(3.3,1.12,5.21),"ffe8cd")
	for side in [-1,1]:
		kit.part(ray,"orb",Vector3(1.12*side,.11,1.8),Vector3(.38,.34,.48),SEA)
		kit.part(ray,"orb",Vector3(1.18*side,.16,1.94),Vector3.ONE*.24,GOLD,1)
		kit.part(ray,"drop",Vector3(1.02*side,0,2.46),Vector3(.4,1.97,.52),GOLD,0,Vector3(1.39,0,-side*.21))
		var wing=kit.node(ray,Vector3(1.08*side,0,0))
		fins.append(wing)
		for j in 5:
			var width=4.57-j*.54
			kit.part(wing,"orb",Vector3(side*width*.41,.03,-.62*j+.72),Vector3(width,.45-j*.039,.96),["2399b7","3b89b0","2468a3","39437e","ffc275"][j],0,Vector3(0,side*.39,0))
	for i in 6:
		kit.part(ray,"box",Vector3(0,.83-.011*i*i,1.11-i*.6),Vector3(.39,.11,.39),GOLD,0,Vector3(0,PI/4,0))
	var end = kit.node(ray,Vector3.FORWARD*1.9)
	for j in 10:
		var joint = kit.node(end,Vector3.FORWARD*.53)
		tail.append(joint)
		kit.part(joint,"orb",Vector3.ZERO,Vector3(.75-j*.063,.56-j*.047,.97),SEA if j%3 else GOLD)
		end=joint
	for side in [-1,1]:
		kit.part(end,"drop",Vector3(.54*side,0,0),Vector3(.31,1.83,.67),"4c8ba1",0,Vector3(0,.67*side,PI/2))

	kit.pack(ray)
	for fin in fins: kit.pack(fin)

func tick(dt,player,won):
	clock+=dt
	butterflies(dt,player,won)
	for hub in wheels:
		hub.rotate_z(-dt*.58)
	for f in floaters:
		var n=f[0]
		n.position.y = f[1].y+.5*sin(clock*.67+f[1].x)
		n.rotation.z = .12*sin(clock*.42+f[1].x)
	var t = clock*.19
	var destination = Vector3(23*sin(t),player.y+7.9+2.6*sin(t*2),player.z-21+8*cos(t))
	if won: destination=player+Vector3(sin(t)*12,6+sin(t*2),cos(t)*12)
	if clock<.1: ray.position=destination
	ray.position=ray.position.lerp(destination,1-exp(-dt*.94))
	ray.rotation = Vector3(.14*sin(t*2.1),atan2(cos(t),-.55*sin(t)),.21*sin(t))
	for i in 2:
		fins[i].rotation.z = (i*2-1)*(.32*sin(clock*1.82)+.07)
	for j in tail.size():
		tail[j].rotation.x=.092*cos(clock*2-j*.49)
		tail[j].rotation.y=.124*sin(clock*2-j*.34)
