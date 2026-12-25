extends RefCounted
## No two rings alike. Each arena gets a pattern let into its floor and a crowd
## of large, silly, hour-shaped things leaning in to watch the fight.
var w
var hour = 0
var c
var r = 8.0
var high = .055

func dress(world,index,data):
	w = world
	hour = index
	c = data.center
	r = data.radius
	match data.id:
		"husks1": breakfast()
		"husks2": ramparts()
		"duel1": piste()
		"bombs2": cog()
		"overwinder": dial()
		"sleepers": rug()
		"hushkeeper": theatre()
		"gulls": crossing()
		"rushhour": rails()
		"shadows": moon()
		"evening": star(12,Color("ffd98a"),Color("6f5fc0"))
		"shadow6": page()
		"unfiled": calendar(false)
		"noon7": sun()
		"almanac": calendar(true)
		"toast0": gingham()
		"brunch0": plate()
		"boiler1": dials()
		"shift1": hazard()
		"margin2": writing()
		"stacks2": spines()
		"vane3": compass()
		"gale3": pennants()
		"dark4": candles()
		"vigil4": orbits()
		"paper5": dolls()
		"fold5": creases()
		"tempo6": pendulum()
		"parade6": wheel()
		_: if String(data.id).begins_with("gap"): crack()

# --- Floor ----------------------------------------------------------------

func tile(x,z,sx,sz,tint,yaw=0.0):
	if Vector2(x,z).length()+maxf(sx,sz)*.5>r*.93: return
	w.put("Tile",c+Vector3(x,high,z),Vector3(sx,.45,sz),tint,yaw)

func polar(a,d,wide,deep,tint): tile(sin(a)*d,cos(a)*d,wide,deep,tint,a)

func band(d,n,deep,tints,turn=0.0):
	for i in n: polar(TAU*(i+turn)/n,d,TAU*d/n*.93,deep,tints[i%tints.size()])

func grid(step,choose):
	var n = int(r/step)
	for i in range(-n,n+1):
		for j in range(-n,n+1):
			var tint = choose.call(i,j)
			if tint!="": tile(i*step,j*step,step*.93,step*.93,tint)

# --- Onlookers ------------------------------------------------------------

func seat(angle,reach,piece,size,drop=0.0,twist=0.0):
	# An islet of its own, unless the way on or a side path needs the room.
	var d = Vector3(sin(angle),0,cos(angle))
	var p = c+d*(r+reach)-Vector3.UP*drop
	for plat in w.plats:
		if plat.p==c: continue
		var gap = plat.p-p
		if Vector2(gap.x,gap.z).length()<size*1.5+maxf(plat.size.x,plat.size.y)+plat.travel.length()+absf(plat.orbit)+.8 and absf(gap.y)<9: return null
	w.kit.add(w.land+"IsleF",p-Vector3.UP*.1,Vector3(size*1.5,size*1.7,size*1.5),"ffffff",40,Vector3(0,angle*3,0))
	var yaw = angle+PI+twist
	if piece!="": w.kit.add(w.land+piece,p,Vector3.ONE*size,"ffffff",40,Vector3(0,yaw,0))
	return p

func crowd(list,from=.62,to=5.66,reach=3.4,drop=.4):
	# Pieces in a horseshoe, open towards the way in.
	for i in list.size():
		var t = lerpf(from,to,(i+.5)/list.size())
		if absf(angle_difference(t,PI))<.3: continue
		# The far side brings different things to watch from.
		var piece = list[i][0] if t<PI else {"Decor0":"Decor4","Decor1":"Decor5","Far0":"Far3","Far1":"Far3","Far2":"Far3"}.get(list[i][0],list[i][0])
		seat(t,reach+list[i][1]*1.1+.8*(i%2),piece,list[i][1],drop+.5*(i%3))

func turner(p,piece,size,rate,tilt=Vector3.ZERO,axis=Vector3.UP):
	var node = w.kit.node(w,p)
	node.rotation = tilt
	var leaf = w.kit.node(node)
	w.kit.part(leaf,w.land+piece,Vector3.ZERO,Vector3.ONE*size,"ffffff",40)
	w.prop("turner",p,{"node":leaf,"rate":rate,"axis":axis})

# --- Six ------------------------------------------------------------------

func breakfast():
	# A tablecloth, freshly ironed, and the breakfast things all round it.
	grid(1.15,func(i,j): return "a9dccb" if (i+j)%2==0 else "fff3e2")
	crowd([["Decor1",2.3],["Far1",1.1],["Decor0",1.5],["Far0",1.25],["Far0",1.05],["Decor2",2.4],["Far1",.95],["Decor1",2.0]])

func ramparts():
	# Slices of toast shoulder to shoulder.
	band(r*.78,34,.8,["f2c48d","d99a5e"])
	band(r*.3,12,1.1,["ffd9a0","8fcfb4"])
	for i in 4: polar(TAU*i/4+PI/4,r*.54,.9,2.6,"ffe9c0")
	crowd([["Far2",.95],["Decor2",2.2],["Far2",1.05],["Decor2",2.4],["Far2",1.1],["Far2",1.0],["Decor2",2.2],["Far2",.95]],.7,5.58,2.6,.3)

func piste():
	# A fencing strip with its line marks. The eggs have come to see.
	for i in range(-7,8): tile(0,i*1.12,3.4,1.04,"f6ead8" if i%2 else "efd9c6")
	for i in [-6,-3,3,6]: tile(0,i*1.12+.02,3.6,.2,"5fa8b8")
	for s in [-1,1]:
		for i in range(-6,7): tile(s*2.0,i*1.12,.3,1.0,"e0a94e")
	crowd([["Far1",.75],["Far1",.62],["Far1",.85],["Decor0",1.4],["Far1",.9],["Far1",.9],["Decor0",1.4],["Far1",.85],["Far1",.62],["Far1",.75]],.6,5.68,2.0,.2)

# --- Noon -----------------------------------------------------------------

func cog():
	band(r*.8,16,1.3,["c9713c","e2a052"])
	band(r*.58,28,.7,["f3dfb4"])
	band(r*.28,10,1.0,["3f9aa8","ffcf6b"])
	crowd([["Decor1",2.4],["Decor0",1.7],["Far0",.75],["Decor3",2.4],["Decor3",2.2],["Far0",.8],["Decor0",1.7],["Decor1",2.3]])
	mill()

func mill():
	for s in [-1,1]:
		var p = seat(PI+s*1.05,5.6,"",1.9,1.4)
		if p: turner(p+Vector3.UP*2.4,"Far0",.85,.35*s,Vector3(0,-s*.5,0),Vector3.BACK)

func dial():
	# He fights on his own face.
	band(r*.86,60,.42,["fff0c8","e2a052","e2a052","e2a052","e2a052"])
	for i in 12: polar(TAU*i/12,r*.7,.75 if i%3==0 else .42,1.9 if i%3==0 else 1.1,"8a4a30" if i%3==0 else "b9743c")
	band(r*.2,10,.8,["ffcf6b","3f9aa8"])
	for i in 4: polar(2.2,r*.24+i*1.0,.5,.95,"3b4a7c")
	for i in 3: polar(5.6,r*.24+i*1.0,.72,.95,"3b4a7c")
	crowd([["Decor3",2.6],["Far1",.9],["Decor1",2.6],["Far1",1.0],["Far1",1.0],["Decor1",2.6],["Far1",.9],["Decor3",2.6]])
	mill()

# --- Half past three ------------------------------------------------------

func rug():
	for k in 4: band(r*(.24+.19*k),[10,20,28,38][k],1.05,[["7f5aa0","4f9a94"],["efd3b0","b98b3e"],["8a4f6a","7f5aa0"],["efd3b0","8a4f3a"]][k])
	crowd([["Decor2",1.8],["Far1",.85],["Decor1",1.8],["Far2",.8],["Far2",.8],["Decor1",1.8],["Far1",.9],["Decor3",2.0]])

func theatre():
	# Boards, footlights, and a front row that has nodded off.
	var n = int(r/.78)
	for i in range(-n,n+1):
		for j in range(-3,4): tile(i*.78,j*2.5+(1.25 if i%2 else 0.0),.73,2.4,["a8683e","b9794a","9a5c38"][posmod(i+j*2,3)])
	band(r*.88,40,.4,["ffd98a","7f3a5a"])
	crowd([["Decor3",2.2],["Decor2",2.0],["Far2",.9],["Far0",1.0],["Far0",1.0],["Far2",.9],["Decor2",2.0],["Decor3",2.2]])

# --- Five -----------------------------------------------------------------

func crossing():
	for i in range(-4,5):
		tile(i*1.25,0,.72,4.6,"e8edf6")
		tile(0,i*1.25+signf(i)*2.9 if i else 99,.3,.95,"ffcf6b")
	band(r*.86,44,.4,["ffcf6b","2f3558"])
	crowd([["Decor2",1.9],["Decor0",2.0],["Far1",.8],["Decor3",1.9],["Decor3",1.9],["Far1",.8],["Decor0",2.0],["Decor2",1.9]])

func rails():
	# Two lines cross here. Neither has ever given way.
	for turn in [.42,-1.1]:
		for i in range(-9,10):
			var a = Vector2.from_angle(turn)
			var p = a*i*1.05
			tile(p.x,p.y,.34,2.5,"4b4668",-turn)
			for s in [-1,1]:
				var q = p+a.orthogonal()*s*.8
				tile(q.x,q.y,1.06,.17,"cfd8ea",-turn)
	crowd([["Decor1",2.4],["Decor3",2.0],["Far0",.85],["Decor2",2.0],["Decor2",2.0],["Far0",.85],["Decor3",2.0],["Decor1",2.4]])

# --- Midnight -------------------------------------------------------------

func moon():
	# Whatever a big disc covers and a smaller one does not.
	grid(.62,func(i,j):
		var p = Vector2(i,j)*.62
		if p.length()<r*.66 and p.distance_to(Vector2(r*.3,-r*.12))>r*.52: return "ffe9b0" if (i*7+j*3)%5 else "ffd27a"
		return "8f86e0" if (i*13+j*29)%23==0 else "")
	crowd([["Decor1",2.1],["Decor0",1.6],["Far1",.9],["Decor2",2.1],["Decor2",2.1],["Far1",.9],["Decor0",1.6],["Decor1",2.1]])

func star(points,light,dark):
	for i in points:
		var a = TAU*i/points
		var far = .84 if i%3==0 else .6
		var n = 7 if i%3==0 else 5
		for k in n:
			var t = (k+.5)/n
			polar(a,r*lerpf(.22,far,t),lerpf(1.25,.2,t),r*(far-.22)/n*.95,(light if i%3==0 else light.lerp(dark,.45)).to_html(false))
	band(r*.87,60,.36,[light.to_html(false),dark.to_html(false),dark.to_html(false)])
	band(r*.12,6,.9,[light.to_html(false)])
	crowd([["Decor2",2.4],["Decor0",1.8],["Far1",1.0],["Decor1",2.4],["Decor1",2.4],["Far1",1.0],["Decor0",1.8],["Decor2",2.4]])

# --- Thirteen -------------------------------------------------------------

func page():
	# Ruled, with a margin and a very large tick.
	for i in range(-7,8): for k in range(-4,5): tile(k*1.7,i*1.05,1.66,.09,"8fa6d8")
	for i in range(-9,10): tile(-r*.52,i*.95,.12,.93,"e2566c")
	for i in 4: tile(-1.9+i*.52,.1+i*.6,.5,.95,"e2566c",.75)
	for i in 8: tile(.1+i*.42,1.7-i*.66,.5,.95,"e2566c",-.55)
	crowd([["Decor0",2.0],["Decor1",2.0],["Far0",.9],["Decor2",2.1],["Decor2",2.1],["Far0",.9],["Decor1",2.0],["Decor0",2.0]])

func calendar(found):
	# Thirty-odd square days. One of them is marked at last.
	var cell = r*.235
	for i in range(-3,4):
		for j in range(-2,3):
			var tint = ["f7efe2","efe2d2"][posmod(i+j,2)] if hour==6 else ["e6e0f4","d6cdea"][posmod(i+j,2)]
			if i in [-3,3]: tint = "f2b8a8" if hour==6 else "b9b0dc"
			if not found and (i*5+j*3)%7==2: continue
			tile(i*cell,j*cell+.35,cell*.93,cell*.93,tint)
	for i in range(-2,3): tile(i*cell,-2.95*cell+.35,cell*.93,cell*.7,"7a4a94" if hour==6 else "5a59a0")
	# Her crayon went over this one twice. Squared, so nobody takes it for a warning.
	if found:
		high += .03
		tile(-cell,.35,cell*.8,cell*.8,"d8263e")
		tile(-cell,.35+.01,cell*.5,cell*.5,"ffe6d8")
		high -= .03
	crowd([["Decor0",2.2],["Decor3",2.1],["Far1",.95],["Decor1",2.2],["Decor1",2.2],["Far1",.95],["Decor3",2.1],["Decor0",2.2]])

# --- The last minute ------------------------------------------------------

func sun():
	star(16,Color("ffd27a"),Color("7a5aa8"))

func crack():
	# Between the minutes: a floor that never quite joined up.
	var a = .4
	for k in 9:
		var t = (k-4)/4.5
		tile(sin(k*2.1)*.7,t*r*.82,.55-.3*absf(t),1.5,"e9dcff",a*(1 if k%2 else -1))
	crowd([["Decor0",1.6],["Decor1",1.7],["Decor2",1.7],["Decor3",1.6]],.9,5.38,2.2,.5)

# --- The second acts ------------------------------------------------------

func round_table(a,b,c_,d,from=.62): crowd([[a,2.1],[b,1.8],[c_,.9],[d,2.0],[d,2.0],[c_,.9],[b,1.8],[a,2.1]],from,TAU-from)

func gingham():
	# A tea towel, folded twice, with a scorch mark in the shape of toast.
	for i in range(-9,10):
		for s in [-1,1]:
			tile(i*.82,s*r*.32,.76,.5,"8fc7dc" if i%2 else "fff0e2")
			tile(s*r*.32,i*.82,.5,.76,"8fc7dc" if i%2 else "fff0e2")
	band(1.5,8,1.2,["c98a4e","b9743c"])
	round_table("Decor2","Decor1","Far1","Decor0")

func plate():
	# The good china.
	band(r*.84,44,.5,["7fa8d8","fff3e2"])
	band(r*.7,36,.3,["7fa8d8"])
	for i in 10: polar(TAU*i/10,r*.52,.5,1.5,"7fa8d8" if i%2 else "a9dccb")
	band(r*.2,9,1.1,["ffd27a","ffc05a"])
	round_table("Decor1","Decor2","Far0","Decor2")

func dials():
	# Three gauges, all of them well past what it says on the plate.
	for k in 3:
		var a = TAU*k/3+PI
		var q = Vector2(sin(a),cos(a))*r*.45
		for i in 12:
			var t = TAU*i/12
			tile(q.x+sin(t)*r*.25,q.y+cos(t)*r*.25,.75,.34,"4f93a0" if i<4 else "f3dfb4",t)
		for i in 3: tile(q.x+sin(.9)*(.3+i*.55),q.y+cos(.9)*(.3+i*.55),.24,.56,"3b4a7c",.9)
	band(r*.87,52,.36,["e2a052","8a4a30"])
	round_table("Decor3","Decor0","Far1","Decor1")
	mill()

func hazard():
	for i in 40: polar(TAU*i/40,r*.84,.62,1.1,"ffcf6b" if i%2 else "5f4a4c")
	for i in range(-5,6): tile(i*1.05,0,.98,1.5,"8a5a4a" if i%2 else "a8683e")
	for i in range(-2,3): for s in [-1,1]: tile(i*2.0+.2*s,s*.24,.9,.2,"ffe08a",.72*s)
	round_table("Decor1","Decor3","Far0","Decor3")
	mill()

func writing():
	# Notes in the margin, in more than one hand.
	for i in range(-6,7):
		var wide = [5.2,3.4,4.6,2.6][posmod(i,4)]
		tile(.8-(5.2-wide)*.5,i*1.0,wide,.2,"7f5aa0" if posmod(i,5) else "c86f5a")
	for i in range(-7,8): tile(-r*.5,i*.95,.12,.93,"c86f5a")
	for i in 7: tile(-r*.66,-2.6+i*.62,.5,.16,"7f5aa0",.3*sin(i*2.0))
	round_table("Decor1","Decor0","Far2","Decor2")

func spines():
	# Shelved flat, by colour, by somebody very tired.
	var tints = ["7f5aa0","4f9a94","b98b3e","6a5a9a","7d9a52","efd3b0"]
	for j in range(-3,4):
		for i in range(-9,10):
			var tall = 1.7-.3*posmod(i*7+j*3,3)
			tile(i*.86,j*2.15+(1.7-tall)*.5,.8,tall,tints[posmod(i*5+j*2,6)])
	round_table("Decor2","Decor1","Far0","Decor3")

func compass():
	# Every direction is home for somebody.
	for i in 8:
		for k in 6: polar(TAU*i/8,r*(.16+.11*k*(1.0 if i%2==0 else .72)),lerpf(1.1,.16,k/5.0),r*.11*.95,("ffb347" if i%2==0 else "7f8fc0") if (k+i)%2 else "e8edf6")
	band(r*.86,48,.34,["cfd8ea","46507e"])
	round_table("Decor0","Decor2","Far1","Decor3")

func pennants():
	for i in 24:
		var a = TAU*i/24
		for k in 3: polar(a,r*.88-k*.42,.95-.32*k,.4,["ffb347","e86f6a","6fc3e8","cfd8ea"][i%4])
	for i in range(-4,5): tile(i*.62,0,.58,.58,"e8edf6" if i%2 else "2f3558")
	for i in range(-4,5): tile(i*.62,.62,.58,.58,"2f3558" if i%2 else "e8edf6")
	round_table("Decor3","Decor1","Far2","Decor2")

func candles():
	# A ring of saucers, one for every light that ought to be here.
	for i in 12:
		var a = TAU*i/12
		var q = Vector2(sin(a),cos(a))*r*.66
		for k in 6: tile(q.x+sin(k*TAU/6)*.52,q.y+cos(k*TAU/6)*.52,.5,.3,"b8874f",k*TAU/6)
		tile(q.x,q.y,.42,.42,"ffe9b0" if i%3 else "8f86e0")
	band(r*.3,16,.4,["8f86e0","ffd98a"])
	round_table("Decor0","Decor1","Far0","Decor2")

func orbits():
	for k in 4: band(r*(.24+.2*k),[14,28,42,56][k],.16,["a7a2ff"])
	for k in 4:
		var a = 1.1+k*1.9
		for i in 6: tile(sin(a)*r*(.24+.2*k)+sin(i*TAU/6)*.4,cos(a)*r*(.24+.2*k)+cos(i*TAU/6)*.4,.5,.5,["ffd98a","ff9d8a","6fc3e8","c86fd0"][k],i*TAU/6)
	band(.8,8,.8,["ffe9b0"])
	round_table("Decor2","Decor0","Far1","Decor1")

func dolls():
	# A chain of them, all the way round, holding hands.
	for i in 14:
		var a = TAU*i/14
		var tint = "e2566c" if i==5 else "8f84bc"
		polar(a,r*.8,.5,.5,tint)
		polar(a,r*.8-.62,.62,.7,tint)
		polar(a,r*.8-1.2,1.0,.45,tint)
		polar(a+PI/14,r*.8-.5,1.1,.16,tint)
	for i in range(-3,4): tile(0,i*.8,.12,.5,"8fa6d8")
	round_table("Decor1","Decor2","Far0","Decor0")

func creases():
	# Unfolded so many times it has forgotten what it was.
	for i in 8: for k in range(1,9): polar(TAU*i/8,r*.1*k,.12,r*.085,"8f84bc")
	for k in [.45,.8]:
		for i in 8:
			var a = TAU*(i+.5)/8
			for q in range(-4,5): tile(sin(a)*r*k*.92+cos(a)*q*r*k*.085,cos(a)*r*k*.92-sin(a)*q*r*k*.085,r*k*.075,.12,"e2566c" if k<.5 else "8fa6d8",a)
	round_table("Decor2","Decor0","Far1","Decor1")

func pendulum():
	# Where the weight has worn a groove, left and right, for years.
	for i in range(-12,13):
		var a = PI+i*.055
		for k in 2: tile(sin(a)*r*1.1,cos(a)*r*1.1+r*.62-k*.62,.5,.56,"ffd27a" if (i+k)%2 else "c04a4e",a)
	for i in range(-6,7): tile(i*.95,-r*.3,.12,.9 if i%3 else 1.7,"f0d9c2")
	band(r*.87,48,.34,["c04a4e","f0d9c2"])
	round_table("Decor0","Decor2","Far0","Decor3")

func wheel():
	# Seven slices of week. One was left white until now.
	for i in 7:
		var a = TAU*i/7
		var tint = ["e8745e","fff3e2","ffcf6b","8fbf45","6fc3e8","8f86e0","c86fd0"][i]
		for k in 5:
			var d = r*(.2+.155*k)
			var wide = TAU*d/7*.9
			polar(a,d,wide,r*.145,tint)
	band(r*.1,6,.8,["7a2f45"])
	round_table("Decor3","Decor1","Far2","Decor2")
