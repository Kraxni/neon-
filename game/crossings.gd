extends RefCounted
## Four mechanisms with the same approach lane, entrance plane and clearance.
const Map = preload("res://game/chart.gd")
const CREAM = "ffe6ae"
const TRIM = "dfa54e"
const WOOD = "7d3748"
const INK = "373050"
const SEA = "246775"
const BARK = "674056"
const JADE = "45aaa0"
const SAIL = "ffe3ab"
const DUSK = "585095"
const OPEN_TIME = [.78,.94,1.06,.84]
const CLEAR = [.71,.87,.76,.74]
var gates = []
var k
var clock = 0.

func build(world,i):
	k=world.kit
	bridge(i)
	k.flush(world)
	var origin = Map.exit_point(i)
	var d = Map.forward(i)
	var root = k.node(world,origin)
	root.rotation.y = atan2(-d.x,-d.z)
	var seal = k.node(root)
	var record = {"frame":root,"seal":seal,"leaves":[],"lamps":[],"clock":.0,"wheel":null}
	for side in [-1,1]:
		var hinge = k.node(root,Vector3(side*2.67,0,0))
		hinge.scale.x=-side
		world.blocks.append([origin+d.cross(Vector3.UP)*side*3.08,.64,5.23])
		var door=k.node(hinge)
		record.leaves.append(door)
		match i:
			0: red_door(door)
			1: tide_door(door)
			2: grove_door(door)
			3: feather_door(door)
	match i:
		0: rise(record)
		1: baths(record)
		2: orchard(record)
		3: kitewatch(record)
	badge(seal,i)
	k.flush(seal)
	gates.append(record)
	render(i,.0)

func pillar(p,h,w,col):
	k.add("CarvenPier",p-Vector3.UP*.16,Vector3(w,h+.16,w),col,6)
	for t in [.075,.19,.79,.91]:
		var size = w*(.84 if t<.3 else .76)
		k.add("disc",p+Vector3.UP*(t*h-.08),Vector3(size,.126,size),TRIM,6)
	k.add("FloodBasin",p+Vector3.UP*(h+.09),Vector3(w,.47,w),TRIM,6)

func badge(node,i):
	# The same bellmakers' compass fits every lock. The surrounding frame
	# and the way the two leaves open differ from one island to the next.
	k.add("disc",Vector3.ZERO,Vector3(1.47,.18,1.47),INK,6,Vector3(PI*.5,0,0))
	k.add("CopperWheel",Vector3.BACK*.073,Vector3.ONE*1.57,TRIM,6,Vector3(PI*.5,0,0))
	k.add("disc",Vector3.BACK*.164,Vector3(.84,.156,.84),Map.COLORS[i],1,Vector3(PI*.5,0,0))
	k.add("Windrose",Vector3.BACK*.28,Vector3.ONE*.49,CREAM,1,Vector3(0,0,PI*.25))
	k.add("orb",Vector3.BACK*.31,Vector3.ONE*.245,"ffb946",1)
	k.flush(node)

func red_door(door):
	k.add("LacquerDoor",Vector3.ZERO,Vector3(2.69,4.18,.89),"8c3341",6)
	for y in [.44,.74,2.98,3.53]:
		k.add("box",Vector3(1.32,y,.183),Vector3(2.71,.177,.113),WOOD,6)
		k.add("box",Vector3(1.32,y,.238),Vector3(2.74,.06,.045),TRIM,6)
		for j in 4:
			k.add("bud",Vector3(.29+.64*j,y,.262),Vector3(.087,.087,.061),CREAM,6)
	for j in 3:
		var p = Vector3(.52+.57*j,1.89,.19)
		k.add("box",p,Vector3(.092,2.12,.091),"b76947",6)
		k.add("box",p,Vector3.ONE*.251,TRIM,6,Vector3(0,0,PI*.25))
	k.flush(door)

func lamp(record,p,size,color):
	var hang = k.node(record.frame,p)
	var q = Vector3.DOWN*1.09*size
	k.beam("disc",Vector3.ZERO,q,.046*size,WOOD,6)
	k.add("PearLantern",q,Vector3(.82,1.04,.82)*size,color,24)
	for j in [-1,1]:
		k.add("disc",q+Vector3.UP*(.41*size*j),Vector3(.57,.123,.57)*size,TRIM,6)
		k.add("line",q+Vector3.UP*(.13*size*j),Vector3.ONE*.861*size,WOOD,6)
	k.add("drop",q+Vector3.DOWN*.75*size,Vector3(.113,.46,.11)*size,CREAM,6)
	k.flush(hang)
	record.lamps.append(hang)

func rise(record):
	for s in [-1,1]:
		var p = Vector3(s*3.08,0,0)
		pillar(p,4.43,1.5,WOOD)
		k.add("CrestFinial",p+Vector3(s*.89,5.48,0),Vector3(.7,1.03,.71),TRIM,6)
		for side in [-1,1]:
			var a = p+Vector3(0,2.97,.44*side)
			var end = p+Vector3(-s*1.32,4.32,.44*side)
			k.beam("HewnStone",a,end,.26,"bd6248",6)
	k.add("HewnStone",Vector3(0,4.37,0),Vector3(8.09,.41,1.14),WOOD,6)
	k.add("box",Vector3(0,4.51,0),Vector3(8.38,.13,1.28),TRIM,6)
	for level in 2:
		var p = Vector3.UP*(4.65+.81*level)
		var size = Vector3(8.74-2.63*level,1.64-.21*level,2.79-.64*level)
		k.add("RedEaves",p,size,SEA if level==0 else "264656",6)
		k.add("RoofRim",p,size,TRIM,6)
	k.add("CrestFinial",Vector3.UP*6.23,Vector3(.89,1.26,.89),TRIM,6)
	k.flush(record.frame)
	for side in [-1,1]:
		lamp(record,Vector3(side*3.89,4.58,.25),1.1,"ff6841")
		lamp(record,Vector3(side*1.86,4.52,.87),.64,"ffbd64")

func tide_door(door):
	for i in 6:
		var x = i*.459+.15
		var h = 3.64+.49*sin(i*1.1)+i*.126
		k.add("CarvenPier",Vector3(x,-.37,0),Vector3(.57,h+.38,.47),["245976","358396","29536c"][i%3],6)
		k.add("CrestFinial",Vector3(x,h-.18,0),Vector3(.58,.66,.58),TRIM,6)
		k.add("DuskOpal",Vector3(x,h+.49,0),Vector3(.25,.47,.24),"6eeeff",22)
	for y in [1.31,2.14]:
		k.add("box",Vector3(1.28,y,.18),Vector3(2.83,.19,.21),TRIM,6)
	k.flush(door)

func baths(record):
	for s in [-1,1]:
		var p=Vector3(s*3.08,0,0)
		pillar(p,3.28,1.68,SEA)
		k.add("CrestFinial",p+Vector3.UP*3.87,Vector3(.94,1.92,.94),JADE,6)
		for n in 2:
			var q=p+Vector3(1.12*s,1.23+n*2.19,0)
			k.add("FloodBasin",q,Vector3(1.92,.84,1.92),SEA,6)
			k.add("hoop",q+Vector3.UP*.32,Vector3.ONE*1.74,TRIM,6)
			k.add("disc",q+Vector3.UP*.412,Vector3(1.5,.08,1.5),"6bf5fc",20)
			k.add("disc",q+Vector3(.51*s,-1.1,.32),Vector3(.6,2.84,.54),"6de5e4",4)
	k.add("TideVault",Vector3.UP*3.52,Vector3(3.13,2.87,1.21),"80c5be",6)
	k.add("TideVault",Vector3.UP*3.52,Vector3(3.3,3.06,.62),SEA,6)
	k.add("CopperWheel",Vector3(0,6.7,0),Vector3.ONE*2.61,TRIM,6,Vector3(PI*.5,0,0))
	k.add("DuskOpal",Vector3(0,6.76,.19),Vector3(1.08,1.87,1.13),"3fb5d3",22)
	k.flush(record.frame)
	for s in [-1,1]:
		for n in 2: lamp(record,Vector3(s*(1.15+n*.77),5.92-n*.55,.13),.51,"79f5ff")

func grove_door(door):
	for i in 5:
		var x = .27+.51*i
		var p = Vector3(x,-.29,0)
		var s = Vector3(1.36,3.5+.57*cos(i*2.37)+x*.37,1.18)
		k.add("VineCable",p,s,"486546" if i%2 else "6a5245",6)
		for n in 3:
			k.add("LaurelLeaf",p+Vector3(0,s.y*(.48+.18*n),.164),Vector3.ONE*.964,"bfdd72" if n==2 else "529b70",6,Vector3(-.32,i*.44,(-1 if n%2 else 1)*.72))
	for n in 2:
		k.beam("BraidRoot",Vector3(-.18,1.09+n*.87,.17),Vector3(2.68,1.76+n*.81,.31),.45,"926043",6)
	k.flush(door)

func flower(p,size,tint):
	for j in 5:
		var a = j*TAU/5.
		k.add("LotusCup",p,Vector3.ONE*size,tint,6,Vector3(.27,0,a))
	k.add("bud",p+Vector3.BACK*.21*size,Vector3(.62,.62,.44)*size,"ffdb66",1)

func orchard(record):
	for side in [-1,1]:
		var frame=k.node(record.frame,Vector3(side*3.11,0,0))
		frame.scale.x=-side
		k.add("LaurelArch",Vector3.ZERO,Vector3.ONE,BARK,6)
		k.add("LaurelArch",Vector3(-.08,0,-.41),Vector3(.98,1.035,1.13),"4b3b53",6)
		for j in 7:
			var a=j*.59
			var p=Vector3(-.96+cos(a)*.93,3.08+sin(a)*.71,.28)
			k.add("CrownCloud",p,Vector3(1.46,1.37,1.53),["f595a9","b64272","ec6988"][j%3],12,Vector3(0,a,0))
			k.add("LaurelLeaf",p+Vector3.BACK*.53,Vector3.ONE*1.08,"529268",6,Vector3(.39,0,1.-a*.67))
		for j in 3:
			var p=Vector3(.17+j*.83,3.83+j*.51,.04)
			k.add("CrownCloud",p,Vector3(1.94,1.41,1.84),"bd4677",12)
			flower(p+Vector3.BACK*.77,.55+j*.109,"ff94af")
		k.flush(frame)
		lamp(record,Vector3(side*4.18,3.05,.12),.68,"ff9ab1")
	flower(Vector3(0,5.31,.57),1.18,"ffd3b2")
	k.flush(record.frame)

func feather_door(door):
	for j in 7:
		var p = Vector3(.14+.383*j,-.37,0)
		var scale = Vector3(1.44,3.93+j*.114,.89)
		k.add("FlightPlume",p,scale,"8772c1" if j%2 else DUSK,6,Vector3(.0,.12,.09))
		k.add("CrestFinial",p+Vector3(.0,1.,.23),Vector3(.34,2.47,.32),SAIL,6)
	k.add("HewnStone",Vector3(1.27,1.76,.07),Vector3(2.8,.29,.64),TRIM,6)
	k.flush(door)

func kitewatch(record):
	for side in [-1,1]:
		var p = Vector3(side*3.08,0,0)
		pillar(p,4.13,1.71,DUSK)
		for j in 5:
			var a = .54+j*.222
			var start = p+Vector3(-side*.12,3.13+j*.19,0)
			var scale = Vector3(2.14,4.42-j*.51,1.65)
			k.add("FlightPlume",start,scale,["bbacef","fff2df","9a80c8","ffe0ae","8867b6"][j],6,Vector3(.0,0,-side*a))
		for n in 2:
			var y = 3.92+n*.56
			k.beam("HewnStone",p+Vector3.UP*y,Vector3(0,5.73+n*.64,0),.34,SAIL if n else TRIM,6)
		k.add("CrestFinial",p+Vector3.UP*4.62,Vector3(.85,2.12,.85),TRIM,6)
	k.add("hoop",Vector3.UP*5.92,Vector3(3.42,.67,3.42),TRIM,6,Vector3(PI/2,0,0))
	k.flush(record.frame)
	record.wheel = k.part(record.frame,"Windrose",Vector3(0,5.92,.04),Vector3.ONE*1.64,SAIL,6)
	for side in [-1,1]:
		lamp(record,Vector3(side*2.18,4.27,0),.52,"dbbaff")

func render(i,progress):
	var gate = gates[i]
	gate.clock=progress
	var t = smoothstep(.075,.93,progress)
	var lift = smoothstep(0.,.72,progress)
	var overshoot = sin(PI*smoothstep(.52,1.,progress))
	gate.seal.position = Vector3(0,1.97+[2.45,3.59,3.39,3.92][i]*lift+.132*overshoot,.75)
	gate.seal.scale = Vector3.ONE*(1.-.53*lift+.106*overshoot)
	gate.seal.rotation.z = lift*PI*2.
	for door in gate.leaves:
		match i:
			0: door.rotation.y = t*PI*.51+.062*overshoot
			1:
				door.position.y = -5.35*t
				door.visible = progress<.93
			2:
				door.scale = Vector3(1.-.94*t,1.+.12*t,1.-.36*t)
				door.rotation.z = .16*t
			3: door.rotation.z = 1.49*t+.066*overshoot

func snap(opened):
	for i in gates.size():
		render(i,1. if i<opened else 0.)
		gates[i].frame.reset_physics_interpolation()

func tick(dt,opened):
	clock += dt
	for i in gates.size():
		var gate = gates[i]
		var end = 1. if i<opened else 0.
		if gate.clock!=end:
			render(i,move_toward(gate.clock,end,dt/OPEN_TIME[i]))
		if gate.wheel: gate.wheel.rotation.z += dt*(.47+.25*gate.clock)
		for j in gate.lamps.size():
			var l = gate.lamps[j]
			l.rotation.z = .134*sin(clock*1.92+j*2.1)+.053*cos(clock*3.16+j*1.66)
			l.rotation.x = .106*cos(clock*1.33+j*.57)

func passable(opened,pos):
	if opened in [1,2,3,4] and gates[opened-1].clock<CLEAR[opened-1]:
		if Map.flat(Map.exit_point(opened-1)-pos).length_squared()<16.: return opened-1
	return opened

# All four decks follow the same slope as Flight's walkable surface. Only
# their framing, plank patterns and rail ornaments change between regions.
const DECK = [
	["a04b50","c56c4c","b95345","bd6a51"],
	["5e99a1","87bec0","73aabe","72b6b1"],
	["8a5449","ac6557","865347","a56552"],
	["927595","ac94ad","8a7492","c29c9a"]]

func bridge(i):
	var pts = Map.path(i)
	var axis = (pts[1]-pts[0]).normalized()
	var right = Map.forward(i).cross(Vector3.UP)
	var base = pts[0]-axis*.34
	var length = pts[0].distance_to(pts[1])+.68
	var rot = Basis(right,axis,right.cross(axis))
	var up = rot.z
	var steps = ceili(length/(1.12 if i==1 else .61))
	var run = length/steps
	for j in steps:
		var p = base+axis*(j+.5)*run
		if i==1:
			var offset = (-.54 if j%2 else .54)
			for side in [-1,1]:
				var w = 2.43-offset*side
				k.add("box",p+right*(offset+side*w*.5)-up*.142,Vector3(w-.019,run-.024,.29),DECK[i][(j+side+1)%4],0,rot)
		else:
			k.add("box",p-up*.142,Vector3(4.86,run-.021,.29),DECK[i][j%4],0,rot)
		for side in [-1,1]:
			var q = p+right*side*1.85
			if i==1 or i==3:
				k.add("box",q,Vector3(.097,run,.032),CREAM,0,rot)
				if j%3==0: k.add("box",q,Vector3(.27,.27,.046),TRIM,0,Basis(up,PI/4)*rot)
			else:
				k.add("disc",q,Vector3(.13,.035,.13),TRIM)
	for side in [-1,1]:
		var q = base+right*side*2.33
		var beam_color = [WOOD,SEA,BARK,DUSK][i]
		k.add("box",q+axis*length*.5-up*.43,Vector3(.45,length,.5),beam_color,0,rot)
		var n = roundi(length/3.07)
		var last = Vector3.ZERO
		for j in n+1:
			var t = float(j)/n
			var foot = q+axis*t*length
			var post = foot+Vector3.UP*(.73+sin(t*PI)*[.41,.09,.12,.31][i])
			if j:
				railing(i,last,post,right*side)
			last=post
			k.beam("bell",foot-Vector3.UP*.46,post+Vector3.UP*.12,.32,beam_color,6)
			k.add("disc",post+Vector3.UP*.075,Vector3(.37,.116,.37),TRIM,6)
			match i:
				0:
					k.add("PearLantern",post+Vector3.UP*.39,Vector3(.45,.54,.45),"ff9755",24)
					k.add("disc",post+Vector3.UP*.695,Vector3(.336,.086,.336),WOOD,6)
				1:
					k.add("FloodBasin",post+Vector3.UP*.15,Vector3(.71,.35,.71),TRIM,6)
					k.add("DuskOpal",post+Vector3.UP*.58,Vector3(.36,.75,.36),"6be1ff",22)
				2:
					k.add("CrownCloud",post+Vector3.UP*.089,Vector3(1.3,.63,1.09),"6ba465",12)
					k.add("StarBloom",post+Vector3.UP*.47,Vector3.ONE*.98,"ffa2b7",6)
				3:
					for a in 2:
						k.add("FlightPlume",post,Vector3(.87,1.31-.28*a,.93),SAIL if a==0 else "c498ea",6,Vector3(.11,0,-side*(.55+.42*a)))

func railing(i,start,end,out):
	var anchor = start
	for j in range(1,7):
		var t=j/6.
		var p = start.lerp(end,t)-Vector3.UP*sin(t*PI)*[.071,.0,.26,.41][i]
		if i==2:
			k.beam("BraidRoot",anchor,p,.37,"694a45",6)
			var q = p+out*.23
			k.add("LaurelLeaf",q,Vector3.ONE*.58,"bad869" if j%2 else "48775d",6,Vector3(.25,t,-out.x*.83))
			if j%2: k.add("PearlFruit",p+Vector3.UP*.164,Vector3.ONE*.21,"ffad75",1)
		elif i==3:
			k.beam("disc",anchor,p,.092,SAIL,6)
			if j%2:
				k.beam("Pennant",p,p+Vector3.DOWN*.51,.39,"977dc9",10,.17)
		else:
			k.beam("disc",anchor,p,.191 if i==1 else .132,JADE if i else WOOD,6)
			if j%2:
				k.beam("disc",p,p+Vector3.DOWN*(1.14 if i==0 else .85),.102 if i==0 else .156,TRIM,6)
			k.beam("disc",anchor+Vector3.UP*.091,p+Vector3.UP*.091,.082,TRIM,6)
		anchor=p
