extends Node3D
## A dry pocket of air under the Baths. All geometry is local to this room.
const T = preload("res://game/tidemirrors.gd")
const BLUE = "244378"
const INDIGO = "272951"
const DEEP = "2c607e"
const MINT = "46b9b8"
const GOLD = "e5ac63"
const LIGHT = "c4fff6"
const PINK = "ff88a4"
const ANEMONE = ["cb5574","e68296","e29176","9e65b3","756fcd"]
var k
var env = Environment.new()
var props = []
var lenses = []
var pearls = []
var bars = []
var curtain
var canopy
var sea
var arms = []
var frills = []
var eyes = []
var shoals = []
var ticker = 0.0
var opening = 0.0
var shine
var relic
var ring

func build(atelier):
	k=atelier
	position=T.CENTER
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.radiance_size=Sky.RADIANCE_SIZE_32
	env.sky.sky_material=ShaderMaterial.new()
	env.sky.sky_material.shader=preload("res://art/deep.gdshader")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("85ceff")
	env.ambient_light_energy=.69
	terrace()
	gallery()
	standstones()
	altar()
	wildlife()
	k.flush(self)
	curator()
	# The same emitter draws incident, reflected and terminal segments.
	for j in 18:
		var rod=k.part(self,"disc",Vector3.ZERO,Vector3.ONE,"5ffff0",31)
		rod.hide()
		bars.append(rod)
	shine=k.part(self,"bud",Vector3.ZERO,Vector3.ONE*.27,"fff5b2",28)
	hide()

func terrace():
	k.add("TideFloor",Vector3.DOWN*.055,Vector3(15.1,14,15.1),INDIGO,25)
	var radius=15.
	for band in [["TideTrim",.905],["TideOuter",.807],["TidePaver",.625],["TidePaver",.625],["TideInner",.33]]:
		for j in 24:
			var color = ["376482","366b89","446989","35768b","426183"][j%5]
			if band[0]=="TideTrim": color = BLUE
			k.add(band[0],Vector3.ZERO,Vector3(radius,1,radius),color,26,Vector3(0,(j+.5)*TAU/24,0))
		radius*=band[1]
		k.add("line",Vector3.DOWN*.026,Vector3(radius*2,.91,radius*2),GOLD,27)
	k.add("TideFloor",Vector3.ZERO,Vector3(radius,.71,radius),BLUE,26)
	k.add("Windrose",Vector3.UP*.026,Vector3.ONE*1.28,GOLD,27,Vector3(-PI*.5,0,0))
	# Continuous incline uses the same endpoints and slope as T.height().
	var width = 25.
	var slope = Vector3(0,1.32,-3.)
	var lift = Vector3.RIGHT.cross(slope.normalized())
	var bank = Basis(Vector3.RIGHT,slope.normalized(),lift)
	k.add("box",Vector3(0,.66,-10.1)-lift*.105,Vector3(width,slope.length(),.21),BLUE,26,bank)
	k.add("box",Vector3(0,.659,-13.33),Vector3(width,1.322,3.46),DEEP,26)
	for j in range(1,8):
		var tip = Vector3(0,0,-8.6)+slope*(j/8.)
		k.add("box",tip,Vector3(24,.059,.031),GOLD,26,bank)
	for j in 10:
		var x = float(j)-4.5
		k.add("box",Vector3(x*2.2,1.316,-13.28),Vector3(.037,.039,3.38),MINT,26)
	for i in 20:
		var p=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/20.)*14.74
		k.add("HewnStone",p-Vector3.UP*3.07,Vector3(4.57,5.47,3.99),BLUE,25,Vector3(PI,i,0))
	for radius_ in [1.19,1.72,2.02]:
		k.add("hoop",T.FERRY+Vector3.UP*.016,Vector3(radius_,.68,radius_),GOLD,27)
	k.add("disc",T.FERRY,Vector3(1.45,.071,1.45),"72e7f7",28)
	k.add("Windrose",T.FERRY+Vector3.UP*.052,Vector3.ONE*.65,BLUE,25,Vector3(-PI*.5,0,0))
	k.flush(self)

func gallery():
	# Successive arcs of broken masonry become silhouettes in the blue.
	for j in 22:
		var a=j*TAU/22
		var curve=Vector3(sin(a),0,cos(a))
		var p=curve*(21.77 if j in [0,1,21] else 16.7)
		p.y=T.height(p.z)
		var h=4.8+1.82*cos(j*2.6)
		if j in [9,10,11,12,13]: h=7.3
		k.add("NacrePier",p-Vector3.UP*.82,Vector3(1.9,h+.82,1.9),DEEP,25)
		for y in [.53,h*.71,h]:
			k.add("disc",p+Vector3.UP*y,Vector3(1.71,.27,1.71),GOLD,27)
		if j<13 and j>=9:
			var a2=(j+.5)*TAU/22.
			var q=Vector3(sin(a2),0,cos(a2))*16.54+Vector3.UP*8.49
			k.add("AbyssArch",q,Vector3(2.41,2.13,1.64),MINT,25,Vector3(0,a2,0))
		k.add("DuskOpal",p+Vector3.UP*(h+1.19),Vector3(.79,2.76,.79),"79eaff",28)
	for j in 46:
		var yaw=j*TAU/46
		var p=Vector3(sin(yaw),0,cos(yaw))*(25.3+sin(j*2.19)*4.11)
		var h=5.47+5.08*cos(j*4.44)
		k.add("CoalPillar",p-Vector3.UP*5.67,Vector3(6.1,h+6,6.31),INDIGO,25,Vector3(.12,yaw,.08))
		if j%3==0:
			k.add("NacrePier",p,Vector3(3.64,13.7,3.65),DEEP,25,Vector3(.14,yaw,.15))
			k.add("AbyssArch",p+Vector3.UP*12.71,Vector3(5.43,4.19,2.46),BLUE,25,Vector3(0,yaw,0))
	for j in 55:
		var theta = j*TAU/55.
		var p=Vector3(sin(theta),0,cos(theta))*(14.12+sin(j*4.14)*.53)
		p.y=T.height(p.z)
		if absf(p.x)<3.23: continue
		var size=1.16+.48*sin(j*2.41)
		k.add("HewnStone",p-Vector3.UP*.21,Vector3(2.37,1.01,1.93),BLUE,25,Vector3(.19,j,0))
		if j%2: k.add("Staghorn",p,Vector3.ONE*size,ANEMONE[j%5],25,Vector3(0,theta,.16))
		for n in range(3):
			var q=p+Vector3(cos(n*2.23)*.89,.037,sin(n*2.27)*.71)
			k.add("Tidegrass",q,Vector3(.98,size+.56*n,.98),[MINT,"3d7a9d","52c391"][n],29,Vector3(0,j+n,0))
		k.add("bud",p+Vector3.UP*.72,Vector3.ONE*.22,"ffb89c",28)
	k.flush(self)

func standstones():
	for j in 6:
		var p=T.position_at(j)
		props.append([p,.54,1.94])
		k.add("TidePlinth",p,Vector3(1.51,.62,1.51),INDIGO,25)
		for y in [.11,.53]:
			k.add("disc",p+Vector3.UP*y,Vector3(1.44,.084,1.44),GOLD,27)
		for i in 4:
			var v=Vector3.FORWARD.rotated(Vector3.UP,i*PI*.5)
			k.add("box",p+v*1.019+Vector3.UP*.032,Vector3(.157,.057,.157),LIGHT,28,Vector3(0,PI/4,0))
		k.add("line",p+Vector3.UP*.041,Vector3(2.49,1.04,2.49),MINT,27)
		k.flush(self)
		var pivot=k.node(self,p+Vector3.UP*.66)
		var mirror=k.node(pivot)
		k.add("box",Vector3.UP*.56,Vector3(1.69,.97,.109),MINT,28)
		for s in [-1,1]:
			k.add("NacrePier",Vector3(s*.848,-.036,0),Vector3(.21,1.24,.21),GOLD,27)
			k.add("DuskOpal",Vector3(s*.848,1.31,0),Vector3(.14,.269,.14),PINK,28)
			k.add("disc",Vector3(0,.56+s*.471,0),Vector3(.082,1.78,.082),GOLD,27,Vector3(0,0,PI/2))
		k.add("WaveRing",Vector3(0,.56,.074),Vector3(.366,.376,.467),LIGHT,28)
		k.flush(mirror)
		var lens=k.part(pivot,"orb",Vector3.UP*.482,Vector3.ONE*.412,LIGHT,28)
		lenses.append([pivot,mirror,lens])
	var well=T.point(T.SOURCE)
	props.append([well,.45,1.46])
	k.add("TidePlinth",well,Vector3(1.51,.79,1.51),GOLD,27)
	k.add("DuskOpal",well+Vector3.UP*1.17,Vector3(.73,1.34,.73),LIGHT,28)
	for i in 2:
		k.add("WaveRing",well+Vector3.UP*1.17,Vector3.ONE*(.81-.14*i),GOLD,27,Vector3(.0,PI*.5+i*.81,0))
	k.flush(self)

func shell(parent,p,s,tint):
	var frame=k.node(parent,p)
	frame.scale=Vector3.ONE*s
	k.part(frame,"EchoShell",Vector3.ZERO,Vector3.ONE,tint,28)
	k.part(frame,"ShellGilt",Vector3.ZERO,Vector3.ONE,"ffd699",27)
	return frame

func altar():
	for i in range(6,9):
		var p=T.position_at(i)
		var side=i-6
		var yaw=[1.26,-1.26,0.][side]
		var facing=Vector3.BACK.rotated(Vector3.UP,yaw)
		var origin=p-facing*.79
		var size=1.78 if i<8 else 2.48
		var frame=shell(self,origin+Vector3.UP*.3,size,["ff668b","819aff","eeac82"][side])
		frame.rotation.y=yaw
		props.append([p,.56,2.06])
		k.add("WaveRing",p-facing*.281+Vector3.UP*1.16,Vector3.ONE*.73,LIGHT,28,Vector3(0,yaw,0))
		k.add("TidePlinth",p,Vector3(1.91,.53,1.91),INDIGO,25)
		k.add("disc",p+Vector3.UP*.51,Vector3(1.66,.088,1.66),GOLD,27)
		var pearl=k.part(self,"orb",p+Vector3.UP*1.16,Vector3.ONE*.89,LIGHT,28)
		pearls.append(pearl)
		for s in [-1,1]:
			var q=p+facing.cross(Vector3.UP)*s*size*.78
			k.add("Staghorn",q,Vector3.ONE*1.13,PINK if s>0 else MINT,25,Vector3(0,yaw,0))
	k.flush(self)
	for s in [-1,1]:
		var p=Vector3(s*5.5,.0,-8.6)
		k.add("NacrePier",p,Vector3(1.61,5.5,1.61),BLUE,25)
		props.append([p,.64,5.64])
		for y in [.6,3.98,5.39]:
			k.add("disc",p+Vector3.UP*y,Vector3(1.69,.173,1.69),GOLD,27)
	k.add("AbyssArch",Vector3(0,5.43,-8.6),Vector3(5.48,3.17,1.48),DEEP,25)
	k.flush(self)
	curtain=k.node(self,Vector3(0,0,-8.59))
	k.part(curtain,"box",Vector3(0,1.32,0),Vector3(24.48,2.86,.079),"1ea6b6",32)
	k.part(curtain,"line",Vector3(0,1.53,.089),Vector3.ONE*2.13,GOLD,27,Vector3(PI/2,0,0))
	k.part(curtain,"Windrose",Vector3(0,1.53,.109),Vector3.ONE*.83,LIGHT,28)
	relic=k.node(self,Vector3(0,6.42,-14.3))
	ring=k.part(relic,"WaveRing",Vector3.ZERO,Vector3.ONE*3.3,GOLD,27)
	k.part(relic,"WaveRing",Vector3.FORWARD*.21,Vector3.ONE*2.81,MINT,28)
	k.part(relic,"FirstRay",Vector3.BACK*.17,Vector3.ONE*2.08,"ffbd75",27)
	for s in [-1,1]:
		k.part(relic,"bud",Vector3(.39*s,.61,.67),Vector3.ONE*.22,LIGHT,28)
	for j in 6:
		k.part(relic,"DuskOpal",Vector3(0,1.51-j*.43,.72),Vector3(.33,.48,.34),"fff2c2",28)

func wildlife():
	for j in 134:
		var p=Vector3(sin(j*3.96)*15.71,fposmod(j*4.62,10.)+.58,cos(j*7.28)*16.81)
		k.add("pebble",p,Vector3.ONE*(.043+.028*cos(j*5.83)),LIGHT,33)
	k.flush(self)
	sea=k.node(self)
	for j in 5:
		var pod=k.node(sea)
		for i in 13:
			var p=Vector3(2.65*cos(i*5.17),.69*sin(i*7.42),2.97*sin(i*4.38))
			var s=.42+.21*cos(3.1*i)
			k.add("ReefDart",p,Vector3.ONE*s,["ffe69a","72dbed","ffb6a0"][i%3],30,Vector3(.1,.23*sin(i*2.68),.15))
		k.flush(pod)
		shoals.append(pod)

func curator():
	canopy=k.node(self,T.GUIDE+Vector3.UP*1.71)
	k.part(canopy,"InklingHood",Vector3.ZERO,Vector3.ONE*1.33,"ff998e",28)
	k.part(canopy,"orb",Vector3(0,-.034,.372),Vector3(1.22,.86,.75),INDIGO,25)
	k.part(canopy,"WaveRing",Vector3(0,.11,.39),Vector3(.729,.62,.83),GOLD,27)
	for s in [-1,1]:
		k.part(canopy,"PearlCoil",Vector3(.63*s,.31,.057),Vector3.ONE*.59,"ffe6ba",27,Vector3(0,s*.66,0))
		eyes.append(k.part(canopy,"orb",Vector3(.218*s,-.027,.738),Vector3(.102,.23,.095),LIGHT,28))
		k.part(canopy,"bud",Vector3(.397*s,-.17,.628),Vector3(.14,.048,.083),PINK,28)
		var fin=k.node(canopy,Vector3(.41*s,.14,.0))
		fin.scale=Vector3(s,1,1)
		k.part(fin,"InklingFrill",Vector3.ZERO,Vector3(1.,1.47,1.81),MINT,28)
		frills.append(fin)
	for i in 7:
		var t=i*TAU/7.
		var start=Vector3(cos(t)*.31,-.29,sin(t)*.31)
		arms.append(k.part(canopy,"RibbonArm",start,Vector3(1.,.89+.29*sin(i*4.25),1.),"ffb396" if i%2 else "c590d4",28,Vector3(.17,t,0)))
	k.part(canopy,"DuskOpal",Vector3(0,.67,.432),Vector3(.24,.47,.24),MINT,28)
	k.part(canopy,"line",Vector3(0,1.12,0),Vector3.ONE*.88,GOLD,27,Vector3(-.184,0,.11))

func align(board,snap,dt=.0,unlocked=false):
	for j in 6:
		var mirror = lenses[j][1]
		var pivot = lenses[j][0]
		var mode = board.facets[j]
		var f=1. if snap else 1.-exp(-dt*22.)
		pivot.rotation.y=lerp_angle(pivot.rotation.y,[0.,PI*.25,-PI*.25][mode],f)
		mirror.scale.y=lerpf(mirror.scale.y,.027 if mode==0 else 1.,f)
		lenses[j][2].material_override=k.material("ffea96" if board.path.has(T.LOCATIONS[j]) else DEEP,28)
	for j in 3:
		var active=(board.memories&(1<<j))!=0 if j<2 else board.open()
		pearls[j].material_override=k.material(["fff1a1","ffcca5","9bffff"][j],28) if active else k.material("59678f",28)
	var target=1. if (board.open() if snap else unlocked) else .0
	opening=target if snap else move_toward(opening,target,dt*1.46)
	curtain.scale.y=1.-.994*smoothstep(.0,1.,opening)
	curtain.visible=opening<.994

func beam(board,travel):
	var budget=travel
	var endpoint=T.point(board.path[0])+Vector3.UP*1.16
	for j in bars.size():
		var rod=bars[j]
		rod.visible=j+1<board.path.size() and budget>.018
		if not rod.visible: continue
		var a=T.point(board.path[j])+Vector3.UP*1.16
		var b=T.point(board.path[j+1])+Vector3.UP*1.16
		var length=minf(a.distance_to(b),budget)
		budget-=length
		var v=(b-a).normalized()
		endpoint=a+v*length
		var orient=Basis(Quaternion(Vector3.UP,v))
		rod.transform=Transform3D(orient.scaled_local(Vector3(.12,length,.12)),(a+endpoint)*.5)
	shine.position=endpoint
	shine.scale=Vector3.ONE*(.26+.083*sin(ticker*6.4))

func tick(dt,board,hero,travel,low,unlocked):
	ticker+=dt
	align(board,false,dt,unlocked)
	beam(board,travel)
	sea.visible=not low
	if not low:
		for i in shoals.size():
			var t=ticker*(.22+i*.013)+i*1.86
			shoals[i].position=Vector3(14.9*sin(t),5.43+sin(2*t+i)*1.67,15.7*cos(t))
			shoals[i].rotation=Vector3(.17*sin(t),t,.09*cos(t*2))
	for j in 3:
		pearls[j].position.y=T.position_at(j+6).y+1.21+.127*sin(ticker*2.63+j)
	ring.rotation.z+=dt*.17
	relic.position.y=6.36+.21*sin(ticker*1.62)
	var v=hero-T.GUIDE
	var watching=1.-smoothstep(2.,8.,v.length())
	canopy.rotation.y=lerp_angle(canopy.rotation.y,lerp_angle(-.81,atan2(v.x,v.z),watching),1.-exp(-dt*4.5))
	canopy.rotation.z=.126*sin(2.42*ticker)+.12*watching
	canopy.position.y=1.68+.145*sin(ticker*2.94)-.18*watching
	for j in 2:
		frills[j].rotation.z=.63*sin(ticker*5.11)*(1-2*j)
		var blink=smoothstep(.0,.116,absf(fmod(ticker,2.87)-1.74))
		eyes[j].scale.y=.046+blink*.18
	for j in arms.size():
		var t=j*TAU/7.
		arms[j].rotation.x=.31+.18*sin(3.19*ticker+t)
		arms[j].rotation.z=.37+.16*sin(4.03*ticker+t)
