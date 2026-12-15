extends RefCounted
## The foundry at the roots of Lantern Rise. Everything uses the coordinates
## and slopes of the playable route. Flush moving mechanisms independently.
const W = preload("res://game/west.gd")
const BASALT = ["473957","5d3d59","553857","383556","593649"]
const COPPER = "ca7441"
const BRASS = "ffcb76"
const PATINA = "298e8d"
const WET = "50e9ff"
const MOSS = ["48938a","549873","b3b953","b96a45","da7837"]
var rng = RandomNumberGenerator.new()
var h
var k

func build(hollow):
	h = hollow
	k = h.game.kit
	rng.seed = 64383
	for i in 3:
		shelf(i)
		k.flush(h)
	dock()
	cave()
	k.flush(h)
	plumbing()
	living_bridge()
	for point in [W.VENT,W.RETURN]: chimney(point)
	shrine()
	guide()
	k.flush(h)

func pick(colors):
	return colors[rng.randi_range(0,colors.size()-1)]

func strut(p,r,t,solid=false,spire=false):
	k.add("CoalSpire" if spire else "CoalPillar",p,Vector3(r,t,r*1.13),pick(BASALT),17,Vector3(0,rng.randf()*TAU,0))
	if solid: h.game.island.blocks.append([p,r*.358,t*.95])

func fern(p,size):
	k.add("FurnaceFern",p,Vector3.ONE*size,pick(MOSS),8,Vector3(0,rng.randf()*TAU,0))

func candle(p,size):
	var cap = p+Vector3(0,.72,.045)*size
	k.add("CandleStem",p,Vector3.ONE*size,"b6b99b")
	k.add("disc",cap-Vector3.UP*.042*size,Vector3(.87,.086,.87)*size,"ffd990",1)
	k.add("CandleCap",cap,Vector3.ONE*size,pick(["ff813f","ff5a44","52d7bd"]),22)
	for j in 3:
		k.add("bud",cap+Vector3(.31,.18,0).rotated(Vector3.UP,TAU*j/3)*size,Vector3(.131,.088,.13)*size,"fff4ce",1)

func shelf(i):
	var c = W.CENTERS[i]
	var radius = W.RADII[i]
	var diameter = radius*2
	k.add("disc",c-Vector3.UP*.57,Vector3(diameter,1.14,diameter),["775267","874f49","697590"][i],18)
	k.add("stone",c-Vector3.UP*3.88,Vector3(diameter*.74,6.4,diameter*.74),"584862",17,Vector3(PI,0,0))
	for j in int(radius*4):
		var angle = j*TAU/int(radius*4)
		var side = Vector3(cos(angle),0,sin(angle))
		var edge = c+side*(radius-.27)
		var depth = rng.randf_range(2.1,6.7)
		strut(edge-Vector3.UP*depth,2.15,depth-.32)
		strut(edge-side*1.35-Vector3.UP*depth*1.46,2.52,depth*1.32)
		if absf(edge.z-W.DOCK.z)<2.2 or edge.distance_to(W.RETURN)<3: continue
		var height = rng.randf_range(.32,1.7)
		if i==0 and absf(side.z)>.48: height += rng.randf_range(.45,4.63)
		if i==2 and side.z<-.43: height += rng.randf_range(.65,2.45)
		strut(edge-Vector3.UP*.26,1.76,height+.26,true)
		for n in 3:
			fern(edge-side*rng.randf_range(.55,1.42)+Vector3(rng.randf()-.5,0,0),rng.randf_range(.5,1.45))
		if j%3==1: candle(edge-side*1.19,.77)
	for j in int(radius*11):
		var v = Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
		var p = c+v*rng.randf_range(.75,radius-.6)
		var s = rng.randf_range(.31,1.34)
		k.add("PathStone",p-Vector3.UP*.018,Vector3(.8,.066,1.17)*s,pick(["896357","7f5a56","996758","694b56"] if i<2 else ["80869e","8d89a4"]),0,Vector3(0,s*9,0))
		if absf(v.z)>.41 and p.distance_to(c)>.63*radius and j%3==0:
			fern(p,s)
			candle(p+Vector3.FORWARD*.28,s*.41)
	# A broken ring of molten rock deep below the cave. Stacked polygons and
	# pools carry the silhouette past the floating island's playable rim.
	if i==0:
		k.add("disc",c-Vector3.UP*5.72,Vector3(32,.42,31),"ff8127",19)
		for j in 42:
			var p = c+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/42)*rng.randf_range(14.6,16.3)
			if absf(p.z-c.z)<2.6: continue
			strut(p-Vector3.UP*8.96,rng.randf_range(1.55,3.78),rng.randf_range(3.2,10.8),false,j%4==0)

func dock():
	var gate = W.DOCK
	h.pier = k.node(h)
	for i in 23:
		var p = gate.lerp(W.RAMP,i*.5) if i<2 else W.RAMP.lerp(W.PIER,(i-2)/20.0)
		k.add("HewnStone",p-Vector3.UP*.16,Vector3(.57,.32,3.34),pick(["a16b4a","c48658","8f624a"]),0,Vector3(0,0,0.0 if i<2 else .157))
		if i%5==1:
			for signum in [-1,1]:
				var q = p+Vector3.BACK*signum*1.48
				k.add("HollowUrn",q-Vector3.UP*.83,Vector3(.49,1.44,.49),"6d4643")
				k.add("disc",q+Vector3.UP*.62,Vector3(.52,.13,.52),BRASS)
				k.add("bud",q+Vector3.UP*.78,Vector3(.25,.35,.25),"ffdb76",1)
	for signum in [-1,1]:
		for y in [-.28,.42]:
			var offset = Vector3(0,y,signum*1.47)
			k.beam("BraidRoot",gate+offset,W.PIER+offset,.26 if y<0 else .115,COPPER)
	k.flush(h.pier)
	h.gate = k.node(h,gate)
	for side in [-1,1]:
		var post = Vector3(-.25,-.26,side*1.64)
		strut(post,.92,2.21)
		k.add("CandleCap",post+Vector3.UP*2.13,Vector3.ONE*.85,"fc8e42",22)
		for i in 3:
			var start = post+Vector3.UP*(.36+i*.34)
			var end = Vector3(-.23,1.76-i*.65,-side*1.5)
			k.beam("BraidRoot",start,end,.39,"432642")
			k.beam("BridgeStem",start,end,.18,"e85837",1)
			for n in 4:
				k.add("needle",start.lerp(end,.13+.21*n),Vector3(.22,.64,.22),"c1434b",0,Vector3(side*.53,.08,.2))
	k.add("CopperWheel",Vector3(.21,1.31,0),Vector3.ONE*1.1,BRASS,0,Vector3(0,0,-PI/2))
	k.add("drop",Vector3(.32,1.38,0),Vector3(.37,.61,.39),"ff6927",1)
	k.flush(h.gate)

func cave():
	# Columns frame two player-height passages through the ribs of the forge.
	for i in 6:
		var a = Vector3(-26.23-i*1.36,-1.54,3.9)
		var rib = ["SpringRib","CrossRib","VaultRib","VaultRib","WhaleArch","WhaleArch"][i]
		k.add(rib,a,Vector3(5.19,6.86+sin(i*.98)*.56,6.85),pick(BASALT),17)
		for s in [-1,1]:
			var p = a+Vector3.BACK*s*6.57
			if i in [1,2,3] and s>0: continue # an opening to the crystal vault
			if i in [0,1] and s<0: continue
			strut(p,2.4,rng.randf_range(4.92,8.5),true)
			strut(p-Vector3.BACK*s*.93,1.08,rng.randf_range(1.59,4.45),true)
			for j in 3:
				candle(p-Vector3.BACK*s*(1.61+j*.27),rng.randf_range(.35,.96))
		for j in 7:
			var p = a+Vector3(rng.randf()- .45,6.48,rng.randf_range(-4.63,4.63))
			k.add("CoalSpire",p,Vector3(.97,rng.randf_range(.51,2.61),.78),pick(BASALT),17,Vector3(PI,rng.randf()*2,0))
			strut(p-Vector3.UP*.21,rng.randf_range(1.5,3.01),rng.randf_range(1.38,4.1))
	var vault = W.GEODE+Vector3.FORWARD*.49
	k.add("WhaleArch",vault,Vector3(3.92,4.71,2.69),"553761",17,Vector3(0,PI/2,0))
	for side in [-1,1]:
		var jamb = vault+Vector3.RIGHT*side*2.49
		strut(jamb,1.31,2.92,true)
		for n in 4:
			candle(jamb+Vector3(-.72*side,0,-.55+n*.39),rng.randf_range(.47,1.2))
	# Gold ribs and bell lanterns lead to the root at the far end.
	for x in [-26.64,-31.55]:
		for side in [-1,1]:
			var anchor = Vector3(x,3.76,3.82+side*3.53)
			k.beam("BraidRoot",anchor,anchor-Vector3.UP*1.73,.093,BRASS)
			k.add("LampSilk",anchor-Vector3.UP*1.81,Vector3(.73,.87,.73),"ffc365",1)
			k.add("hoop",anchor-Vector3.UP*2.02,Vector3.ONE*.64,COPPER)
			k.add("drop",anchor-Vector3.UP*2.29,Vector3(.113,.36,.113),BRASS)
	# The spring spills from a hanging copper mouth down into the first line.
	var spring = W.SPRING
	strut(spring+Vector3(0,-.36,-.87),3.56,5.63,true)
	k.add("HollowUrn",spring+Vector3(0,3.47,-.32),Vector3(1.53,.97,1.53),COPPER,0,Vector3(.6,0,0))
	for j in 3:
		k.add("disc",spring+Vector3((j-1)*.22,1.93,.25),Vector3(.29,3.66,.32),"8becff",4)
	k.add("disc",spring+Vector3.UP*.047,Vector3(2.33,.09,1.84),WET,20)
	for j in 10:
		var pos = W.GEODE+Vector3.RIGHT.rotated(Vector3.UP,PI*j/9+PI)*1.48
		k.add("CoalSpire",pos,Vector3(.46,rng.randf_range(.47,1.85),.41),pick(["777fce","d1a0fa","66c5d6"]),22,Vector3(rng.randf()*.33,j*1.73,.25))
	for side in [-1,1]:
		var a = Vector3(-23.59,-1.44,3.82+side*4.79)
		strut(a,1.42,2.61,true)
		candle(a+Vector3.UP*2.2,1.01)
		for n in 6: fern(a+Vector3.RIGHT.rotated(Vector3.UP,n*TAU/6)*.69,rng.randf_range(.6,1.58))

func trough(a,b,active):
	var axis = W.flat(b-a).normalized()
	var orient = Basis(axis.cross(Vector3.UP),axis,Vector3.UP)
	var p = a+axis*.75
	var q = b-axis*.52
	var mid = (p+q)*.5+Vector3.UP*.147
	var length = p.distance_to(q)
	k.add("CopperTrough",mid,Vector3(.66,length,.46),"ad6a3f",0,orient)
	for i in 3:
		k.add("CopperTrough",p.lerp(q,.06+i*.44)+Vector3.UP*.151,Vector3(.71,.105,.51),BRASS,0,orient)
	k.flush(h)
	k.add("box",mid-Vector3.UP*.065,Vector3(.42,length+.12,.071),WET,20,orient)
	for i in 5: k.add("bud",p.lerp(q,i*.21)+Vector3.UP*.115,Vector3(.1,.177,.035),"e1ffff",1,orient)
	k.flush(active)

func plumbing():
	for i in 2:
		var p = W.WHEELS[i]
		h.game.island.blocks.append([p,.33,1.56])
		var turret = k.node(h,p+Vector3.UP*.19)
		h.spouts.append(turret)
		k.add("disc",p+Vector3.UP*.064,Vector3(1.97,.18,1.97),"6f4945")
		k.add("CopperWheel",p+Vector3.UP*.19,Vector3.ONE*1.54,COPPER)
		k.add("line",p+Vector3.UP*.196,Vector3.ONE*2.0,BRASS)
		k.add("HollowUrn",p+Vector3.UP*.16,Vector3(.89,.64,.89),PATINA)
		k.flush(h)
		k.add("OtterSpout",Vector3.UP*.41,Vector3.ONE*1.14,COPPER)
		k.add("hoop",Vector3(0,1.05,.77),Vector3.ONE*.51,BRASS,0,Vector3(.74,0,0))
		k.add("CopperWheel",Vector3.UP*1.35,Vector3.ONE*.62,BRASS)
		for s in [-1,1]:
			k.add("orb",Vector3(s*.2,1.21,.36),Vector3.ONE*.142,"193450")
			k.add("orb",Vector3(s*.21,1.23,.41),Vector3.ONE*.08,"baefff",1)
		k.flush(turret)
		h.jets.append(k.part(turret,"disc",Vector3(0,.49,.91),Vector3(.172,.832,.193),WET,20))
		var wet = []
		for j in 3:
			var end = W.OUTLETS[i][j]
			if j!=1 and (i==1 or j==0):
				k.add("disc",end+Vector3.UP*.035,Vector3(1.58,.12,1.58),"41354b")
				k.add("hoop",end+Vector3.UP*.07,Vector3.ONE*1.62,COPPER)
			var flow = k.node(h)
			k.add("disc",end+Vector3.UP*.127,Vector3(1.38,.046,1.38),WET,20)
			k.flush(flow)
			trough(p,end,flow)
			wet.append(flow)
		h.flows.append(wet)
	trough(W.SPRING,W.WHEELS[0],h)
	h.game.island.blocks.append([W.GEODE,.32,1.34])
	k.add("HollowUrn",W.GEODE,Vector3(1.16,.76,1.16),PATINA)
	h.geode = k.node(h,W.GEODE+Vector3.UP*1.82)
	k.part(h.geode,"DuskOpal",Vector3.ZERO,Vector3.ONE*1.05,"d599ff",22)
	k.part(h.geode,"line",Vector3.ZERO,Vector3.ONE*.95,"ffefb6",1,Vector3(1.04,.6,0))
	k.flush(h)

func living_bridge():
	var plant = W.SEED
	h.game.island.blocks.append([plant,.27,.84])
	k.add("HollowUrn",plant,Vector3(1.08,.71,1.08),"884533")
	k.add("hoop",plant+Vector3.UP*.65,Vector3.ONE*1.08,BRASS)
	k.flush(h)
	h.sapling = k.node(h,plant+Vector3.UP*.67)
	for j in 6:
		var theta = TAU*j/6
		k.add("drop",Vector3.BACK.rotated(Vector3.UP,theta)*.31+Vector3.UP*.24,Vector3(.31,.86,.28),pick(["4da47f","75bc6b","cbde65"]),8,Vector3(.95,theta,0))
	k.add("bud",Vector3.UP*.5,Vector3(.54,.73,.56),"e1ff76",1)
	k.flush(h.sapling)
	h.roots = k.node(h,W.FOOT)
	var end = W.TIP-W.FOOT
	for s in [-1,0,1]:
		var a = Vector3(.8,-.91,s*.96)
		var b = end+Vector3(-.6,-.34,s*1.14)
		k.beam("BridgeStem",a,b,1.35,"734334")
		k.beam("BraidRoot",a,b,1.63,"598347")
	for i in 16:
		var p = end*(i/15.0)
		k.add("HewnStone",p-Vector3.UP*.112,Vector3(.48,.25,3.01),pick(["7f9b55","8fba65","a6c771"]),0,Vector3(0,0,-atan2(end.y,-end.x)))
		for s in [-1,1]:
			var q = p+Vector3.BACK*1.48*s
			fern(q,rng.randf_range(.43,1.31))
			if i%3==0: candle(q,.49)
			if i<15: k.beam("BraidRoot",q,q+end/15.0,.38,"acb253")
	k.flush(h.roots)

func chimney(p):
	k.add("disc",p+Vector3.UP*.046,Vector3(2.9,.124,2.9),"373450")
	k.add("CopperWheel",p+Vector3.UP*.116,Vector3.ONE*2.53,"d59551")
	k.add("hoop",p+Vector3.UP*.15,Vector3.ONE*1.77,"ad95ed",1)
	k.flush(h)
	var airflow = k.node(h,p)
	h.vents.append(airflow)
	for j in 3:
		var a = j*TAU/3.0
		for n in 11:
			var t = n/11.0
			var b = a+3.56*t
			var offset = Vector3(cos(b),0,sin(b))*(1.09-.3*t)
			var pos = offset+Vector3.UP*(.33+t*2.68)
			k.add("bud",pos,Vector3(.088-.041*t,.25,.108-.051*t),"ccbaff",21,Vector3(.51,b,0))
	k.flush(airflow)

func shrine():
	var p = W.ALTAR
	h.game.island.blocks.append([p,.54,1.39])
	k.add("HollowUrn",p,Vector3(1.76,1.09,1.76),"513858")
	k.add("CopperWheel",p+Vector3.UP*1.1,Vector3.ONE*1.53,BRASS)
	for s in [-1,1]:
		var q = p+Vector3(s*2.42,0,-.46)
		k.add("HollowUrn",q,Vector3(1.52,3.77,1.52),PATINA)
		for i in 3:
			k.add("hoop",q+Vector3.UP*(2.96+i*.23),Vector3.ONE*(1.31+.145*i),BRASS)
		k.add("CoalSpire",q+Vector3.UP*3.64,Vector3(1.14,2.41,1.14),"ffd373",22)
		h.game.island.blocks.append([q,.6,5.31])
	k.add("WhaleArch",p+Vector3.FORWARD*.6,Vector3(2.02,5.09,2.77),"765260",17,Vector3(0,PI/2,0))
	k.add("ChaliceBell",p+Vector3(0,3.94,-.45),Vector3.ONE*1.36,COPPER)
	k.add("hoop",p+Vector3(0,3.62,-.45),Vector3.ONE*1.04,BRASS)
	k.add("bud",p+Vector3(0,3.22,-.45),Vector3.ONE*.25,BRASS,1)
	h.lens = k.node(h,p+Vector3.UP*1.98)
	k.part(h.lens,"CopperWheel",Vector3.ZERO,Vector3.ONE*1.22,BRASS,0,Vector3(PI/2,0,0))
	k.part(h.lens,"orb",Vector3.ZERO,Vector3(.58,.58,.35),"ffed8a",22)
	for n in 8:
		var a = TAU*n/8
		k.part(h.lens,"needle",Vector3(cos(a),sin(a),0)*.736,Vector3(.21,.32,.19),"ffda80",1,Vector3(0,0,a-PI/2))

func guide():
	h.brin = k.node(h,W.BRIN+Vector3.UP*1.41)
	var n = h.brin
	k.part(n,"orb",Vector3(0,-.32,-.033),Vector3(.6,.66,.53),"763743")
	k.part(n,"BrinHead",Vector3.ZERO,Vector3.ONE*1.05,"db7848")
	k.part(n,"orb",Vector3(0,-.119,.252),Vector3(.66,.41,.427),"ffdea1")
	k.part(n,"bud",Vector3(0,-.104,.473),Vector3(.157,.093,.098),"4c2334")
	k.part(n,"hoop",Vector3(0,-.29,0),Vector3(.74,.99,.69),"56cdb4")
	k.part(n,"line",Vector3(0,-.399,.313),Vector3.ONE*.26,BRASS,1,Vector3(PI/2,0,0))
	k.part(n,"box",Vector3(0,-.56,.31),Vector3(.047,.21,.039),BRASS)
	k.part(n,"box",Vector3(.042,-.635,.31),Vector3(.103,.06,.042),BRASS)
	for side in [-1,1]:
		var pivot = k.node(n,Vector3(side*.27,.19,-.032))
		pivot.scale.x = side
		h.ears.append(pivot)
		k.part(pivot,"BrinEar",Vector3.ZERO,Vector3.ONE,"7e3740")
		k.part(pivot,"BrinEar",Vector3(.013,.02,.054),Vector3(.72,.76,.93),"f6a559")
		var wing = k.node(n,Vector3(side*.24,-.32,-.12))
		wing.scale.x = side
		h.wings.append(wing)
		k.part(wing,"BrinWing",Vector3.ZERO,Vector3.ONE*.88,"286779",11)
		k.part(wing,"BrinWing",Vector3(0,.043,.04),Vector3(.79,.62,.85),"74d8c3",11)
		var eye = Vector3(side*.214,.049,.403)
		k.part(n,"hoop",eye,Vector3.ONE*.385,BRASS,0,Vector3(PI/2,.23*side,0))
		k.part(n,"orb",eye,Vector3(.333,.33,.136),"28273c")
		h.eyes.append(k.part(n,"orb",eye+Vector3(.01*side,.013,.069),Vector3(.098,.172,.042),"b4ffff",1))
		k.part(n,"orb",Vector3(.166*side,-.58,.082),Vector3(.201,.192,.21),"532f42")
	k.pack(n,h.eyes)
