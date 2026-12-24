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
	w.kit.add(w.land+"IsleS",p-Vector3.UP*.1,Vector3(size*1.5,size*1.7,size*1.5),"ffffff",40,Vector3(0,angle*3,0))
	var yaw = angle+PI+twist
	if piece!="": w.kit.add(w.land+piece,p,Vector3.ONE*size,"ffffff",40,Vector3(0,yaw,0))
	return p

func crowd(list,from=.62,to=5.66,reach=3.4,drop=.4):
	# Pieces in a horseshoe, open towards the way in.
	for i in list.size():
		var t = lerpf(from,to,(i+.5)/list.size())
		if absf(angle_difference(t,PI))<.3: continue
		seat(t,reach+list[i][1]*1.1+.8*(i%2),list[i][0],list[i][1],drop+.5*(i%3))

func turner(p,piece,size,rate,tilt=Vector3.ZERO,axis=Vector3.UP):
	var node = w.kit.node(w,p)
	node.rotation = tilt
	var leaf = w.kit.node(node)
	w.kit.part(leaf,w.land+piece,Vector3.ZERO,Vector3.ONE*size,"ffffff",40)
	w.prop("turner",p,{"node":leaf,"rate":rate,"axis":axis})

# --- Six ------------------------------------------------------------------

func breakfast():
	# A tablecloth, freshly ironed, and the breakfast things all round it.
	grid(1.15,func(i,j): return "ff9d8a" if (i+j)%2==0 else "fff3e2")
	crowd([["Decor1",2.3],["Far1",1.1],["Decor0",1.5],["Far0",1.25],["Far0",1.05],["Decor2",2.4],["Far1",.95],["Decor1",2.0]])

func ramparts():
	# Slices of toast shoulder to shoulder.
	band(r*.78,34,.8,["f2c48d","d99a5e"])
	band(r*.3,12,1.1,["ffd9a0","e8745e"])
	for i in 4: polar(TAU*i/4+PI/4,r*.54,.9,2.6,"ffe9c0")
	crowd([["Far2",.95],["Decor2",2.2],["Far2",1.05],["Decor2",2.4],["Far2",1.1],["Far2",1.0],["Decor2",2.2],["Far2",.95]],.7,5.58,2.6,.3)

func piste():
	# A fencing strip with its line marks. The eggs have come to see.
	for i in range(-7,8): tile(0,i*1.12,3.4,1.04,"f6ead8" if i%2 else "efd9c6")
	for i in [-6,-3,3,6]: tile(0,i*1.12+.02,3.6,.2,"e8606c")
	for s in [-1,1]:
		for i in range(-6,7): tile(s*2.0,i*1.12,.3,1.0,"e0a94e")
	crowd([["Far1",.75],["Far1",.62],["Far1",.85],["Decor0",1.4],["Far1",.9],["Far1",.9],["Decor0",1.4],["Far1",.85],["Far1",.62],["Far1",.75]],.6,5.68,2.0,.2)

# --- Noon -----------------------------------------------------------------

func cog():
	band(r*.8,16,1.3,["c9713c","e2a052"])
	band(r*.58,28,.7,["f3dfb4"])
	band(r*.28,10,1.0,["e2553f","ffcf6b"])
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
	band(r*.2,10,.8,["ffcf6b","e2553f"])
	for i in 4: polar(2.2,r*.24+i*1.0,.5,.95,"7a3a2c")
	for i in 3: polar(5.6,r*.24+i*1.0,.72,.95,"7a3a2c")
	crowd([["Decor3",2.6],["Far1",.9],["Decor1",2.6],["Far1",1.0],["Far1",1.0],["Decor1",2.6],["Far1",.9],["Decor3",2.6]])
	mill()

# --- Half past three ------------------------------------------------------

func rug():
	for k in 4: band(r*(.24+.19*k),[10,20,28,38][k],1.05,[["7f5aa0","c86f5a"],["efd3b0","b98b3e"],["8a4f6a","7f5aa0"],["efd3b0","8a4f3a"]][k])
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
	for i in range(-2,3): tile(i*cell,-2.95*cell+.35,cell*.93,cell*.7,"b0304e" if hour==6 else "5a59a0")
	# Her crayon went over this one twice. Squared, so nobody takes it for a warning.
	if found:
		high += .03
		tile(-cell,.35,cell*.8,cell*.8,"d8263e")
		tile(-cell,.35+.01,cell*.5,cell*.5,"ffe6d8")
		high -= .03
	crowd([["Decor0",2.2],["Decor3",2.1],["Far1",.95],["Decor1",2.2],["Decor1",2.2],["Far1",.95],["Decor3",2.1],["Decor0",2.2]])

# --- The last minute ------------------------------------------------------

func sun():
	star(16,Color("ffd27a"),Color("c04a4e"))

func crack():
	# Between the minutes: a floor that never quite joined up.
	var a = .4
	for k in 9:
		var t = (k-4)/4.5
		tile(sin(k*2.1)*.7,t*r*.82,.55-.3*absf(t),1.5,"e9dcff",a*(1 if k%2 else -1))
	crowd([["Decor0",1.6],["Decor1",1.7],["Decor2",1.7],["Decor3",1.6]],.9,5.38,2.2,.5)
