extends Node3D
## One story chapter. Platforms are plain records with a top surface, so the
## same data drives rendering, footing, walls, carrying and the route tests.
const Map = preload("res://game/chart.gd")
const O = Vector3(420,0,0)
const STEP = .38
const CELL = 1.7
const GOLD = "ffc45e"
var game
var saga
var kit
var look = {}
var plats = []
var props = []
var arenas = []
var goals = []
var clock = 0.0
var storm = null
var strikes = []
var storm_time = 1.5
var spawn = O
var finish_at = O
var optional = false
var route = []

# --- Building -------------------------------------------------------------

func setup(controller):
	saga = controller
	game = saga.game
	kit = game.kit
	Map.arenas.clear()

func rnd(lo,hi): return game.island.rnd(lo,hi)

func own(builder):
	# Collect one moving object's pieces under its own transform.
	var pending = kit.batches
	kit.batches = {}
	var n = kit.node(self)
	builder.call()
	kit.flush(n)
	kit.batches = pending
	return n

func record(p,size,shape,opts={}):
	var plat = {"p":p,"base":p,"size":size,"shape":shape,"solid":false,"thick":1.0,"on":true,"need":"","node":null,
		"shift":Vector3.ZERO,"travel":Vector3.ZERO,"period":5.0,"phase":0.0,"orbit":0.0,"crumble":false,"wear":0.0,"beat":0.0,"safe":true,"rise":1.0}
	plat.merge(opts,true)
	plats.append(plat)
	if not optional and not (opts.get("prop",false)): route.append({"plat":plat})
	return plat

func island(x,y,z,r,opts={}):
	var p = O+Vector3(x,y,z)
	var plat = record(p,Vector2(r,r),"disc",{"solid":true,"thick":5.0})
	plat.merge(opts,true)
	kit.add("disc",p-Vector3.UP*.5,Vector3(r*2,1,r*2),look.turf,2)
	kit.add("disc",p-Vector3.UP*.8,Vector3(r*2+.22,.42,r*2+.22),look.trim)
	kit.add("peak",p-Vector3.UP*(1+r*.55),Vector3(2*r,r*1.2,2*r),look.rock,0,Vector3(PI,0,0))
	kit.add("disc",p+Vector3.UP*.012,Vector3(r*.9,.03,r*.9),look.path)
	kit.add("line",p+Vector3.UP*.05,Vector3(r*1.02,1,r*1.02),GOLD)
	# Every island is a clock face.
	for j in 12:
		var a = j*TAU/12
		kit.add("box",p+Vector3(sin(a),0,-cos(a))*r*.41+Vector3.UP*.03,Vector3(.09 if j%3 else .16,.03,r*(.05 if j%3 else .09)),look.trim,0,Vector3(0,-a,0))
	for j in int(r*3):
		var a = rnd(0,TAU)
		var q = p+Vector3(cos(a),0,sin(a))*r*rnd(.56,.9)
		kit.add("StarBloom" if j%3==0 else "GrassFan",q,Vector3.ONE*(rnd(.4,.62) if j%3==0 else rnd(.35,.6)),look.leaf[j%look.leaf.size()],9 if j%3==0 else 8,Vector3(0,a*3,0))
	for j in int(r*3.2):
		var a = j*TAU/int(r*3.2)
		var d = Vector3(cos(a),0,sin(a))
		var q = p+d*(r-.15)
		kit.add("HewnStone",q-Vector3.UP*rnd(1.1,1.9),Vector3(1.5,rnd(1.8,3.4),1.5),look.stones[j%look.stones.size()],0,Vector3(PI,j,0))
		if absf(d.x)>.45 and j%2==0:
			kit.add("GrassFan" if j%4 else "TeaBush",q-d*.55,Vector3.ONE*rnd(.5,.9),look.leaf[j%look.leaf.size()],8,Vector3(0,j,0))
	return plat

func slab(x,y,z,w,d,opts={}):
	var p = O+Vector3(x,y,z)
	var plat = record(p,Vector2(w,d)*.5,"box",opts)
	var dynamic = plat.travel!=Vector3.ZERO or plat.orbit!=0 or plat.crumble or plat.beat>0 or plat.need!=""
	var paint = func():
		var c = Vector3.ZERO if dynamic else p
		var tint = look.slab
		if plat.crumble: tint = look.weak
		elif plat.beat>0: tint = look.ghost
		kit.add("box",c-Vector3.UP*.17,Vector3(w,.34,d),tint,7 if plat.beat>0 else 0)
		kit.add("box",c-Vector3.UP*.36,Vector3(w-.3,.16,d-.3),look.trim)
		for sx in [-1,1]:
			kit.add("box",c+Vector3(sx*(w*.5-.06),.02,0),Vector3(.13,.1,d),GOLD)
			for sz in [-1,1]: kit.add("bud",c+Vector3(sx*(w*.5-.08),.07,sz*(d*.5-.08)),Vector3.ONE*.26,look.glow,1)
		for sz in [-1,1]: kit.add("box",c+Vector3(0,.02,sz*(d*.5-.06)),Vector3(w,.1,.13),GOLD)
		kit.add("peak",c-Vector3.UP*.95,Vector3(w*.7,1.1,d*.7),look.rock,0,Vector3(PI,0,0))
		if plat.travel!=Vector3.ZERO or plat.orbit!=0:
			kit.add("CopperWheel",c-Vector3.UP*.52,Vector3(1.6,1.4,1.6),"e2934a")
		if plat.crumble:
			for j in 5: kit.add("box",c+Vector3(rnd(-.3,.3)*w,.012,rnd(-.3,.3)*d),Vector3(rnd(.5,1.1),.02,.07),"3b2545",0,Vector3(0,j*1.3,0))
	if dynamic:
		plat.node = own(paint)
		plat.node.position = p
	else: paint.call()
	if plat.need!="":
		plat.on = saga.has(plat.need)
		plat.rise = 1.0 if plat.on else 0.0
	return plat

func mover(x,y,z,w,d,travel,period,phase=0.0):
	return slab(x,y,z,w,d,{"travel":travel,"period":period,"phase":phase,"safe":false})

func orbiter(x,y,z,w,radius,period,phase):
	return slab(x,y,z,w,w,{"orbit":radius,"period":period,"phase":phase,"safe":false})

func crumble(x,y,z,w):
	return slab(x,y,z,w,w,{"crumble":true,"safe":false})

func blink(x,y,z,w,phase,need=""):
	return slab(x,y,z,w,w,{"beat":4.4,"phase":phase,"safe":false,"need":need})

# A deck that unfolds when its flag is earned. Runs along Z only.
func bridge(need,x,y,z0,z1,w=3.2):
	return slab(x,y,(z0+z1)*.5,w,absf(z1-z0)+.6,{"need":need,"safe":false})

func block(p,w,h,d,tint,opts={}):
	# A solid prop measured from its base.
	var plat = record(p+Vector3.UP*h,Vector2(w,d)*.5,"box",{"solid":true,"thick":h,"safe":false,"prop":true})
	plat.merge(opts,true)
	return plat

func prop(kind,p,extra={}):
	var item = {"kind":kind,"p":p,"on":true,"node":null}
	item.merge(extra,true)
	props.append(item)
	if not optional: route.append({"prop":item})
	return item

func coins(x0,y0,z0,x1,y1,z1,n,arch=0.0):
	for i in n:
		var t = float(i)/maxf(1,n-1)
		var p = O+Vector3(x0,y0,z0).lerp(Vector3(x1,y1,z1),t)+Vector3.UP*(.75+arch*sin(PI*t))
		var node = kit.node(self,p)
		for s in [-1,1]: kit.part(node,"needle",Vector3.UP*.1*s,Vector3(.29,.2,.29),"8ef6ff",1,Vector3(PI if s<0 else 0.0,0,0))
		prop("coin",p,{"node":node})

func letter(index,x,y,z):
	var p = O+Vector3(x,y+1.0,z)
	var node = kit.node(self,p)
	kit.part(node,"box",Vector3.ZERO,Vector3(.95,.62,.07),"fff1d6",1)
	for s in [-1,1]: kit.part(node,"box",Vector3(.21*s,.1,.045),Vector3(.56,.045,.03),"d9925c",0,Vector3(0,0,.55*s))
	kit.part(node,"bud",Vector3(0,-.02,.06),Vector3(.2,.2,.08),"ff5a5a",1)
	game.effects.halo(node,Vector3.ZERO,2.4,"ffb45e")
	prop("letter",p,{"node":node,"index":index})

func lantern(id,x,y,z):
	var p = O+Vector3(x,y,z)
	kit.add("CarvenPier",p,Vector3(.8,1.05,.8),look.trim)
	kit.add("hoop",p+Vector3.UP*.06,Vector3(1.9,.8,1.9),GOLD)
	var node = kit.node(self,p+Vector3.UP*1.55)
	kit.part(node,"PearLantern",Vector3.ZERO,Vector3(.7,.9,.7),"58628a")
	var flame = kit.part(node,"PearLantern",Vector3.ZERO,Vector3(.72,.92,.72),"ffc24e",1)
	var glow = game.effects.halo(node,Vector3.ZERO,3.4,"ffb347")
	prop("lantern",p,{"id":id,"node":node,"flame":flame,"glow":glow})

func arena(id,x,y,z,r,waves,rank,opts={}):
	island(x,y,z,r)
	var p = O+Vector3(x,y,z)
	kit.add("line",p+Vector3.UP*.07,Vector3(r*1.86,2,r*1.86),"ff7f6e")
	for j in 10:
		var d = Vector3.RIGHT.rotated(Vector3.UP,j*TAU/10)
		if absf(d.x)<.4: continue
		kit.add("Pennant",p+d*(r-.3)+Vector3.UP*1.5,Vector3(.9,1.5,.9),look.banner,10,Vector3(0,-j*TAU/10,0))
		kit.add("disc",p+d*(r-.3)+Vector3.UP*1.2,Vector3(.12,2.4,.12),GOLD)
	var ring = kit.part(self,"line",p+Vector3.UP*.1,Vector3(r*1.9,30,r*1.9),"ff5d6c",1)
	ring.hide()
	var data = {"id":id,"center":p,"radius":r,"rank":rank,"waves":waves,"ring":ring,"mesh":null,"boss":"","actor":"","intro":"","outro":""}
	data.merge(opts,true)
	arenas.append(data)
	if not optional: route.append({"arena":data})
	Map.arenas.append(data)
	return data

func crystal(group,x,y,z,el,opts={}):
	var p = O+Vector3(x,y,z)
	kit.add("CarvenPier",p-Vector3.UP*1.2,Vector3(.9,.8,.9),look.trim)
	var node = kit.node(self,p)
	for s in [-1,1]: kit.part(node,"needle",Vector3.UP*.33*s,Vector3(.72,.7,.72),Map.COLORS[el],0,Vector3(PI if s<0 else 0.0,0,0))
	var lit = kit.part(node,"needle",Vector3.ZERO,Vector3(.86,1.5,.86),Map.COLORS[el],1)
	kit.part(node,"hoop",Vector3.ZERO,Vector3(1.3,.8,1.3),GOLD)
	var glow = game.effects.halo(node,Vector3.ZERO,2.7,Map.COLORS[el])
	var item = prop("crystal",p,{"node":node,"flame":lit,"glow":glow,"group":group,"el":el,"lit":saga.has(group),"time":0.0,"limit":0.0})
	item.merge(opts,true)

func crate(x,y,z,tag="crate"):
	var p = O+Vector3(x,y,z)
	var plat = block(p,1.1,1.05,1.1,"")
	plat.node = own(func():
		kit.add("box",Vector3.DOWN*.53,Vector3(1.05,1.02,1.05),"a86440")
		for s in [-1,1]:
			kit.add("box",Vector3(0,-.53+s*.44,0),Vector3(1.14,.13,1.14),"e8a75a")
			kit.add("box",Vector3(s*.5,-.53,0),Vector3(.13,1.05,1.14),"e8a75a")
		kit.add("bud",Vector3(0,-.5,.56),Vector3.ONE*.24,GOLD,1))
	plat.node.position = plat.p
	prop("crate",plat.p-Vector3.UP*.5,{"node":plat.node,"plat":plat,"tag":tag})

func shroom(x,y,z,power):
	var p = O+Vector3(x,y,z)
	var node = kit.node(self,p)
	kit.part(node,"CandleStem",Vector3.ZERO,Vector3(1.7,.55,1.7),"e8dfc4")
	kit.part(node,"CandleCap",Vector3.UP*.3,Vector3(2.1,.75,2.1),"ff5f86")
	kit.part(node,"hoop",Vector3.UP*.42,Vector3(1.5,1,1.5),"ffe9a3",1)
	prop("shroom",p,{"node":node,"power":power,"squash":0.0})

func spinner(x,y,z,length,rate,arms=1):
	var p = O+Vector3(x,y,z)
	kit.add("bell",p+Vector3.UP*.3,Vector3(1.1,.7,1.1),look.trim)
	var node = own(func():
		kit.add("bud",Vector3.ZERO,Vector3.ONE*.62,"ff6157",1)
		for a in arms:
			var d = Vector3.RIGHT.rotated(Vector3.UP,a*TAU/arms)
			kit.beam("disc",d*.2,d*length,.24,"8c2f4e")
			kit.beam("disc",d*length*.35,d*length*.98,.29,"ff6157",1)
			kit.add("bud",d*length,Vector3.ONE*.46,"ffd08a",1))
	node.position = p+Vector3.UP*.52
	prop("spinner",p,{"node":node,"length":length,"rate":rate,"arms":arms,"angle":0.0})

func jet(x,y,z,r,period,phase):
	var p = O+Vector3(x,y,z)
	kit.add("disc",p+Vector3.UP*.03,Vector3(r*2,.07,r*2),"3d2c49")
	kit.add("hoop",p+Vector3.UP*.08,Vector3(r*2,1.4,r*2),"e58a45")
	var node = kit.node(self,p)
	kit.part(node,"drop",Vector3.UP*1.25,Vector3(r*1.5,2.5,r*1.5),"ff7a3d",13)
	kit.part(node,"drop",Vector3.UP*.95,Vector3(r*.9,1.9,r*.9),"ffe58c",1)
	prop("jet",p,{"node":node,"r":r,"period":period,"phase":phase})

func updraft(x,y,z,r,height):
	var p = O+Vector3(x,y,z)
	var node = kit.node(self,p)
	for j in 6:
		var ring = kit.part(node,"line",Vector3.UP*j,Vector3(r*2,2,r*2),"d9c8ff",1)
		ring.name = "Ring%d"%j
	kit.add("Windrose",p+Vector3.UP*.1,Vector3(r*.7,r*.7,1),"b48cf0",0,Vector3(PI/2,0,0))
	prop("updraft",p,{"node":node,"r":r,"height":height})

# Pneumatic post. Parcels, letters and small spirits only.
func tube(id,x,y,z,tx,ty,tz,need=""):
	var p = O+Vector3(x,y,z)
	var to = O+Vector3(tx,ty,tz)
	var node = kit.node(self,p)
	var barrel = kit.node(node,Vector3.UP*.75)
	var gap = to-p
	node.rotation.y = atan2(gap.x,gap.z)
	barrel.rotation.x = .75
	kit.part(barrel,"HollowUrn",Vector3.ZERO,Vector3(1.4,1.9,1.4),"c96a3c")
	kit.part(barrel,"hoop",Vector3.UP*1.75,Vector3(1.5,2.4,1.5),GOLD)
	for s in [-1,1]: kit.part(node,"CopperWheel",Vector3(s*.8,.5,0),Vector3(1,1.6,1),"8b4a4e",0,Vector3(0,0,PI/2))
	prop("tube",p,{"id":id,"node":node,"to":to,"need":need})

func person(who,x,y,z,yaw,scene):
	var model = saga.cast.make(who,self)
	model.position = O+Vector3(x,y,z)
	model.rotation.y = yaw
	prop("person",model.position,{"node":model,"who":who,"scene":scene})
	return model

func scene(id,x,y,z,r,need=""):
	prop("scene",O+Vector3(x,y,z),{"id":id,"r":r,"need":need})

func finish(x,y,z):
	finish_at = O+Vector3(x,y,z)
	kit.add("LaurelArch",finish_at+Vector3(-2.2,.31,0),Vector3(.95,.8,.6),"5a7f7a")
	var node = kit.node(self,finish_at+Vector3.UP*1.7)
	kit.part(node,"line",Vector3.ZERO,Vector3(2.6,3,2.6),GOLD,1,Vector3(PI/2,0,0))
	kit.part(node,"line",Vector3.ZERO,Vector3(2.1,3,2.1),"fff3c2",1,Vector3(PI/2,0,0))
	game.effects.halo(node,Vector3.ZERO,5,"ffcf6b")
	prop("finish",finish_at,{"node":node})

func side_start(): optional = true

func side_end(): optional = false

func guest(who,p,yaw,quiet=false):
	# Late arrivals step in while the chapter is running.
	var model = saga.cast.make(who,self)
	model.position = p
	model.rotation.y = yaw
	prop("person",p,{"node":model,"who":who,"scene":"","guest":true})
	if not quiet: game.burst(p+Vector3.UP,"ffe2a4",26,4)

func dismiss_guests():
	for item in props.filter(func(q): return q.get("guest",false)):
		item.node.queue_free()
		props.erase(item)

# Reaching this ground settles a movement objective.
func flagpost(flag,x,y,z,r):
	prop("flagpost",O+Vector3(x,y,z),{"id":flag,"r":r})

func updraft_need(flag,x,y,z,r,height):
	updraft(x,y,z,r,height)
	props.back().need = flag

func door(index,x,y,z,angle):
	var p = O+Vector3(x,y,z)
	var open = index<=saga.done
	var tint = ["ffb7a0","ffe272","e89a55","8fa6e8","a07af0"][index]
	kit.add("LacquerDoor",p+Vector3(-.92*cos(-angle),0,-.92*sin(angle)),Vector3(1.8,2.7,1.2),tint if open else "5b5266",0,Vector3(0,-angle,0))
	kit.add("RedEaves",p+Vector3.UP*2.85,Vector3(2.7,.8,1.5),look.trim,0,Vector3(0,-angle,0))
	for s in [-1,1]:
		var q = p+Vector3(cos(angle)*1.12*s,0,sin(angle)*1.12*s)
		kit.add("CarvenPier",q,Vector3(.4,2.9,.4),GOLD)
	var node = kit.node(self,p+Vector3.UP*3.7)
	kit.part(node,"disc",Vector3.ZERO,Vector3(.95,.1,.95),"fff3d4",1 if open else 0,Vector3(PI/2,0,0))
	kit.part(node,"hoop",Vector3.ZERO,Vector3(1.1,1.6,1.1),GOLD,0,Vector3(PI/2,0,0))
	# Each clock face shows the hour behind the door.
	var hour = [6.0,12.0,3.5,5.0,11.98][index]
	for hand in [[hour/12.0,.24,.07],[fposmod(hour,1.0),.36,.045]]:
		var a = hand[0]*TAU
		kit.part(node,"box",Vector3(sin(a)*hand[1]*.5,cos(a)*hand[1]*.5,.09),Vector3(hand[2],hand[1],.03),"3b2348",0,Vector3(0,0,-a))
	node.rotation.y = -angle
	if open: game.effects.halo(node,Vector3.DOWN*2.2,3.6,tint)
	prop("door",p,{"index":index})

func shop(x,y,z):
	var p = O+Vector3(x,y,z)
	block(p,2.6,1.0,1.0,"")
	kit.add("box",p+Vector3.UP*.5,Vector3(2.6,1.0,1.0),"8a4a4c")
	kit.add("box",p+Vector3.UP*1.02,Vector3(2.9,.12,1.25),GOLD)
	for i in 3: kit.add(["PearLantern","ChaliceBell","HollowUrn"][i],p+Vector3(-.8+i*.8,1.35-.3*int(i==2),0),Vector3.ONE*.5,["ffc24e","ff8f6b","6fd3e8"][i],1 if i==0 else 0)
	prop("shop",p+Vector3(-.2,0,-1.1),{})

func lounge():
	# Mismatched seats, an enormous ticket and a clock that disagrees with itself.
	for i in 7:
		var a = PI*.5+lerpf(-.62,.62,i/6.0)
		var p = O+Vector3(cos(a)*5.4,0,sin(a)*5.4-1.4)
		if i==3: continue
		block(p,.9,.5,.9,"")
		kit.add("bud",p+Vector3.UP*.3,Vector3(1.05,.55,1.05),["d9566b","4f9aa8","e2a03f"][i%3])
		kit.add("box",p+Vector3(cos(a)*.42,.72,sin(a)*.42),Vector3(.95,.8,.18),["a83d58","37747f","b87a2c"][i%3],0,Vector3(0,PI/2-a,0))
	kit.add("Colonnade",O+Vector3(0,1.6,0),Vector3(1.5,3.2,1.5),look.trim)
	block(O,1.5,3.2,1.5,"")
	var node = kit.node(self,O+Vector3.UP*4.1)
	for k in 4:
		var face = kit.node(node)
		face.rotation.y = k*PI/2
		kit.part(face,"disc",Vector3(0,0,.72),Vector3(1.5,.1,1.5),"fff3d4",1,Vector3(PI/2,0,0))
		kit.part(face,"hoop",Vector3(0,0,.76),Vector3(1.75,2,1.75),GOLD,0,Vector3(PI/2,0,0))
		var a = k*1.7+.4
		kit.part(face,"box",Vector3(sin(a)*.24,cos(a)*.24,.8),Vector3(.09,.5,.03),"3b2348",0,Vector3(0,0,-a))
	kit.part(node,"RedEaves",Vector3.UP*.75,Vector3(2.3,1,2.3),"7d3f5f")
	prop("sign",O+Vector3.UP*4.1,{"node":node})
	kit.add("disc",O+Vector3.UP*.03,Vector3(8.4,.05,8.4),"8a4460")
	kit.add("line",O+Vector3.UP*.08,Vector3(7.8,1,7.8),GOLD)

func lectern(x,y,z):
	var p = O+Vector3(x,y,z)
	block(p,1.0,1.1,.8,"")
	kit.add("CarvenPier",p,Vector3(.9,1.1,.9),look.trim)
	for s in [-1,1]: kit.add("box",p+Vector3(.36*s,1.24,0),Vector3(.74,.1,.95),"fff2d8",1,Vector3(0,0,.17*s))

func shelves(x,y,z):
	# Tall cases down both sides, books leaning every which way.
	for s in [-1,1]:
		for j in 3:
			var p = O+Vector3(x+5.45*s,y,z+3.0-j*3.0)
			block(p,.8,3.2,2.4,"")
			kit.add("box",p+Vector3.UP*1.6,Vector3(.7,3.2,2.4),"5f3430")
			for shelf in 4:
				kit.add("box",p+Vector3(-.12*s,.1+shelf*.82,0),Vector3(.8,.09,2.5),"d18a4a")
				for b in 7:
					kit.add("box",p+Vector3(-.3*s,.46+shelf*.82,-1.0+b*.33),Vector3(.34,rnd(.44,.66),.2),["d9566b","4f9aa8","e2a03f","7f5aa0","86a45c"][(b+shelf*3+j)%5],0,Vector3(rnd(-.12,.12),0,0))

func great_clock(x,y,z):
	var p = O+Vector3(x,y+9,z)
	kit.add("disc",p,Vector3(19,.6,19),"241c52",0,Vector3(PI/2,0,0))
	kit.add("line",p+Vector3.BACK*.5,Vector3(19.4,9,19.4),GOLD,1,Vector3(PI/2,0,0))
	kit.add("line",p+Vector3.BACK*.5,Vector3(15.6,6,15.6),"b8874f",0,Vector3(PI/2,0,0))
	for i in 12:
		var a = i*TAU/12
		kit.add("box",p+Vector3(sin(a)*8.5,cos(a)*8.5,.5),Vector3(.34,1.3 if i%3 else 2.0,.2),"fff0c0",1,Vector3(0,0,-a))
	for hand in [[-.012,7.2,.42],[-.0014,5.0,.6]]:
		var a = hand[0]*TAU
		kit.add("needle",p+Vector3(sin(a)*hand[1]*.5,cos(a)*hand[1]*.5,.8),Vector3(hand[2],hand[1],.2),"ff9a6b",1,Vector3(0,0,-a))

# Batches are cut into bands along the route so distance culling still works.
# A loose second over every still stepping stone marks the way ahead.
func trail():
	for r in route.duplicate():
		if not r.has("plat"): continue
		var plat = r.plat
		if plat.shape=="disc" or plat.size.x>4 or plat.travel!=Vector3.ZERO or plat.orbit!=0: continue
		if props.any(func(q): return q.kind=="coin" and q.p.distance_to(plat.p)<2.2 or q.kind=="trace" and q.tiles.any(func(t): return t.plat==plat)): continue
		var p = plat.p-O
		coins(p.x-.55,p.y,p.z,p.x+.55,p.y,p.z,2)

func seal():
	trail()
	for plat in plats.duplicate():
		if plat.shape=="disc" and plat.size.x>=4.3: decorate(plat)
	scenery()
	var bands = {}
	for key in kit.batches:
		var batch = kit.batches[key]
		for i in batch[2].size():
			var band = floori((batch[2][i].origin.z-O.z)/26.0)
			if not bands.has(band): bands[band] = {}
			if not bands[band].has(key): bands[band][key] = [batch[0],batch[1],[],[]]
			bands[band][key][2].append(batch[2][i])
			bands[band][key][3].append(batch[3][i])
	for band in bands:
		kit.batches = bands[band]
		kit.flush(self)
	kit.batches = {}

# Furniture of the hour, set back from the path and clear of anything useful.
func decorate(plat):
	var r = plat.size.x
	var rim = false
	for a in arenas: rim = rim or a.center==plat.p
	var count = 4 if rim else int(r*1.25)
	for j in count:
		var a = (j+.5)*TAU/count+rnd(-.12,.12)
		var d = Vector3(cos(a),0,sin(a))
		if absf(d.x)<.52: continue
		var q = plat.p+d*(r-(-.9 if rim else 1.0))
		if rim: q = plat.p+d*(r+1.5)-Vector3.UP*.1
		var free = true
		for item in props:
			if Map.flat(item.p-q).length()<(2.6 if item.kind in ["person","shroom","letter"] else 1.7) and absf(item.p.y-q.y)<6: free = false
		for other in plats:
			if other!=plat and other.shape!="disc" and over(other,q,.9) and absf(other.p.y-q.y)<5: free = false
		if not free: continue
		if rim:
			# Arena fighters need the floor, so its scenery floats beside it.
			kit.add("peak",q-Vector3.UP*.6,Vector3(2.2,1.2,2.2),look.rock,0,Vector3(PI,0,0))
			kit.add("disc",q-Vector3.UP*.05,Vector3(2.25,.16,2.25),look.turf,2)
		else: block(q,.7,2.2,.7,"")
		furnish(q,j+int(absf(plat.p.z)),atan2(-d.x,-d.z))

func furnish(p,j,yaw):
	var up = Vector3.UP
	var out = Vector3(sin(yaw),0,cos(yaw))
	match look.far:
		"kettle":
			match j%3:
				0: tree(p,["f7a8b8","ffc3a8","f58fa6"][j%2],2.9)
				1: # A teacup as tall as the hero.
					kit.add("disc",p+up*.08,Vector3(1.7,.14,1.7),"fff4e8")
					kit.add("bell",p+up*.68,Vector3(1.35,1.1,1.35),"fff4e8",0,Vector3(PI,0,0))
					kit.add("hoop",p+up*1.18,Vector3(1.4,1.2,1.4),"ff9d8a")
					kit.add("disc",p+up*1.16,Vector3(1.14,.05,1.14),"b9744a")
					kit.add("hoop",p+up*.72+Vector3(.72,0,0),Vector3(.7,1.6,.7),"fff4e8",0,Vector3(PI/2,0,0))
				2: # Toast in a rack.
					for k in 3: kit.add("box",p+up*.72+out*(.34*k-.34),Vector3(1.15,1.15,.2),["d99a56","e8b06a"][k%2],0,Vector3(.09*k-.09,yaw,0))
					kit.add("box",p+up*.1,Vector3(1.4,.14,1.3),GOLD,0,Vector3(0,yaw,0))
		"gear":
			match j%3:
				0:
					tree(p,"7fae3c",2.7)
					for k in 4: kit.add("orb",p+Vector3(cos(k*1.7)*.95,2.3+.32*(k%3),sin(k*1.7)*.95),Vector3.ONE*.4,"ffa02e",1)
				1:
					kit.add("CopperWheel",p+up*1.0,Vector3(2.0,2.2,2.0),"e2934a",0,Basis.from_euler(Vector3(PI/2,yaw,0)))
					kit.add("CopperWheel",p+up*2.0+Vector3(.5,0,0),Vector3(1.1,2.2,1.1),"f0bd5a",0,Basis.from_euler(Vector3(PI/2,yaw,.3)))
				2: # Sundials, all insisting on noon.
					kit.add("CarvenPier",p,Vector3(.9,.95,.9),look.trim)
					kit.add("disc",p+up*1.0,Vector3(1.3,.1,1.3),"fff0cf")
					kit.add("needle",p+up*1.3,Vector3(.16,.62,.5),GOLD)
		"book":
			match j%3:
				0:
					for k in 5: kit.add("box",p+up*(.16+.3*k),Vector3(1.35-.1*k,.27,1.0),["d9566b","4f9aa8","e2a03f","7f5aa0","86a45c"][(k+j)%5],0,Vector3(0,yaw+rnd(-.35,.35),0))
				1: # Standing lamp.
					kit.add("disc",p+up*1.05,Vector3(.1,2.1,.1),GOLD)
					kit.add("disc",p+up*.05,Vector3(.7,.1,.7),"8a4f3a")
					kit.add("LampSilk",p+up*2.25,Vector3(1.05,.8,1.05),"ffd58a",1)
				2: # Armchair under a blanket.
					kit.add("bud",p+up*.42,Vector3(1.5,.8,1.4),"7f5aa0")
					kit.add("bud",p-out*.5+up*.95,Vector3(1.4,1.6,.6),"6b4a92",0,Vector3(0,yaw,0))
					for s in [-1,1]: kit.add("bud",p+out.cross(up)*.68*s+up*.66,Vector3(.42,.7,1.2),"8d68ad",0,Vector3(0,yaw,0))
					kit.add("bud",p+out*.16+up*.76,Vector3(1.0,.24,.9),"ffcf7a")
		"sail":
			match j%3:
				0: # Umbrella caught mid-commute.
					kit.add("disc",p+up*1.1,Vector3(.09,2.3,.09),"b8874f",0,Vector3(.12,0,.1))
					kit.add("CandleCap",p+up*2.0,Vector3(2.2,1.3,2.2),["e8667a","ffb347","7fd0e0"][j%7%3],0,Vector3(.12,0,.1))
				1:
					for k in 3: kit.add("box",p+up*(.3+.52*k),Vector3(1.2-.2*k,.48,.7),["b8693f","4f7f9a","d9566b"][k],0,Vector3(0,yaw+[.2,-.3,.4][k],0))
					kit.add("hoop",p+up*1.68,Vector3(.4,.8,.4),GOLD,0,Vector3(PI/2,yaw,0))
				2:
					kit.add("CarvenPier",p,Vector3(.42,2.4,.42),"46507e")
					kit.add("PearLantern",p+up*2.7,Vector3(.65,.75,.65),"ffe67a",1)
					kit.add("RedEaves",p+up*3.05,Vector3(.9,.4,.9),"46507e")
		_:
			match j%3:
				0:
					for k in 4:
						var q = p+Vector3(cos(k*1.9)*.42,0,sin(k*1.9)*.42)
						var h = 1.0+.42*((k*3+j)%4)
						kit.add("CandleStem",q,Vector3(1.5,h,1.5),"efe2ff")
						kit.add("drop",q+up*(h*.84+.2),Vector3(.2,.38,.2),"ffc65a",1)
				1:
					tree(p,"7a5fd0",2.9)
					for k in 4: kit.add("needle",p+Vector3(cos(k*1.7)*1.05,2.1+.34*(k%3),sin(k*1.7)*1.05),Vector3(.2,.4,.2),"fff0a0",1)
				2: # Telescope.
					for k in 3: kit.beam("disc",p+Vector3(cos(k*TAU/3)*.5,0,sin(k*TAU/3)*.5),p+up*1.1,.08,"b8874f")
					kit.add("disc",p+up*1.4,Vector3(.42,1.7,.42),"443a78",0,Basis.from_euler(Vector3(1.0,yaw+PI,0)))
					kit.add("hoop",p+up*1.86-out*.7,Vector3(.52,1.2,.52),GOLD,0,Basis.from_euler(Vector3(1.0,yaw+PI,0)))

func tree(p,tint,h):
	kit.add("Sapwood",p+Vector3.UP*h*.36,Vector3(.95,h*.78,.95),"8a5548")
	kit.add("CrownCloud",p+Vector3.UP*h*.9,Vector3(2.5,1.7,2.3),tint,6,Vector3(0,p.z,0))
	kit.add("CrownCloud",p+Vector3(.4,h*.9+.6,.1),Vector3(1.6,1.2,1.6),Color(tint).lightened(.18).to_html(false),6,Vector3(0,p.z+2,0))

func scenery():
	var low = 0.0
	var levels = []
	for plat in plats:
		low = minf(low,plat.p.z-O.z)
		if plat.shape=="disc": levels.append(plat)
	for i in int(-low/7.5)+6:
		var s = 1 if i%2 else -1
		var z = 14-i*7.5
		var near = levels[0]
		for plat in levels:
			if absf(plat.p.z-O.z-z)<absf(near.p.z-O.z-z): near = plat
		var p = Vector3(O.x+s*rnd(24,42),near.p.y+rnd(-9,9),O.z+z)
		var r = rnd(2.5,5.5)
		kit.add("peak",p,Vector3(r*2,r*2.1,r*2),look.rock,0,Vector3(PI,0,0))
		kit.add("disc",p+Vector3.UP*r*1.05,Vector3(r*2.05,.6,r*2.05),look.turf,2)
		var top = p+Vector3.UP*(r*1.05+.3)
		match look.far:
			"kettle":
				kit.add("HollowUrn",top,Vector3(2.8,3.2,2.8),"e88f86")
				kit.add("hoop",top+Vector3(s*-1.6,1.7,0),Vector3(1.8,2,1.8),GOLD,0,Vector3(PI/2,0,0))
				for k in 3: kit.add("orb",top+Vector3(.4*k,4+k*1.2,0),Vector3.ONE*(1.1+.5*k),"fff0ea",1)
			"gear":
				kit.add("CopperWheel",top+Vector3.UP*2.4,Vector3(5.2,5,5.2),["e2934a","c9713c","f0bd5a"][i%3],0,Vector3(PI/2,.5*s,0))
			"book":
				for k in 4: kit.add("box",top+Vector3.UP*(.4+.72*k),Vector3(4.2-.3*k,.62,3.0),["d9566b","4f9aa8","e2a03f","7f5aa0"][(k+i)%4],0,Vector3(0,rnd(-.4,.4),0))
			"sail":
				kit.add("disc",top+Vector3.UP*2.6,Vector3(.2,5.2,.2),"b8874f")
				kit.add("SkySail",top+Vector3.UP*.8,Vector3(6,5,6),["ffb347","e8667a","7fd0e0"][i%3],10,Vector3(0,s*.8,0))
			"clock","star":
				kit.add("disc",top+Vector3.UP*2.4,Vector3(3.6,.3,3.6),"fff0cf" if look.far=="clock" else "ffd98a",1,Vector3(PI/2,-.5*s,0))
				kit.add("hoop",top+Vector3.UP*2.4,Vector3(4.2,4,4.2),GOLD,0,Vector3(PI/2,-.5*s,0))

func goal(flag,x,y,z,text,hint):
	goals.append({"flag":flag,"p":O+Vector3(x,y,z),"text":text,"hint":hint})

# --- Puzzles --------------------------------------------------------------

# '#' wall, 'B' block, 'x' plate, '.' floor. Struck blocks slide until stopped.
func slider(id,x,y,z,rows):
	var n = rows.size()
	var origin = O+Vector3(x,y,z)-Vector3((rows[0].length()-1)*.5,0,(n-1)*.5)*CELL
	var item = prop("slider",O+Vector3(x,y,z),{"id":id,"origin":origin,"walls":{},"plates":[],"blocks":[],"size":Vector2i(rows[0].length(),n)})
	for j in n:
		for i in rows[j].length():
			var p = origin+Vector3(i,0,j)*CELL
			var c = rows[j][i]
			kit.add("box",p+Vector3.UP*.02,Vector3(CELL-.08,.05,CELL-.08),look.path if (i+j)%2 else look.trim)
			match c:
				"#":
					item.walls[Vector2i(i,j)] = true
					block(p,CELL-.1,.8,CELL-.1,"")
					kit.add("box",p+Vector3.UP*.38,Vector3(CELL-.12,.78,CELL-.12),look.stones[0])
					kit.add("box",p+Vector3.UP*.8,Vector3(CELL-.02,.12,CELL-.02),GOLD)
				"x":
					item.plates.append(Vector2i(i,j))
					kit.add("box",p+Vector3.UP*.06,Vector3(1.34,.06,1.34),"5ef0d2",1)
					kit.add("box",p+Vector3.UP*.08,Vector3(1.04,.06,1.04),"1c3557")
					kit.add("box",p+Vector3.UP*.1,Vector3(.52,.06,.52),"5ef0d2",1,Vector3(0,PI/4,0))
				"B":
					var plat = block(p,1.35,1.2,1.35,"")
					plat.node = own(func():
						kit.add("box",Vector3.DOWN*.6,Vector3(1.32,1.16,1.32),"4e6fb0")
						for s in [-1,1]: kit.add("box",Vector3(0,-.6+s*.5,0),Vector3(1.4,.16,1.4),GOLD)
						for a in 4:
							var d = Vector3.BACK.rotated(Vector3.UP,a*PI/2)
							kit.add("box",Vector3.DOWN*.6+d*.67,Vector3(.4,.4,.06),"9ff3ff",1,Vector3(0,a*PI/2,PI/4)))
					plat.node.position = plat.p
					item.blocks.append({"plat":plat,"cell":Vector2i(i,j),"start":Vector2i(i,j)})
	var bell = origin+Vector3(-1.05,0,n-1)*CELL
	item.reset = bell
	kit.add("CarvenPier",bell,Vector3(.6,.75,.6),look.trim)
	kit.add("ChaliceBell",bell+Vector3.UP*1.1,Vector3.ONE*.65,"ff9d6b")
	if saga.has(id):
		for k in item.blocks.size(): place_block(item,item.blocks[k],item.plates[k%item.plates.size()],true)
	return item

func cell_point(item,cell): return item.origin+Vector3(cell.x,0,cell.y)*CELL

func place_block(item,b,cell,snap=false):
	b.cell = cell
	b.goal = cell_point(item,cell)+Vector3.UP*1.2
	if snap:
		b.plat.p = b.goal
		b.plat.node.position = b.goal

static func slide_to(cell,dir,walls,others,size):
	var next = cell+dir
	while next.x>=0 and next.y>=0 and next.x<size.x and next.y<size.y and not walls.has(next) and not next in others:
		cell = next
		next = cell+dir
	return cell

func shove(item,b,dir3):
	if saga.has(item.id): return false
	var dir = Vector2i(signi(roundi(dir3.x)),0) if absf(dir3.x)>absf(dir3.z) else Vector2i(0,signi(roundi(dir3.z)))
	if dir==Vector2i.ZERO: dir = Vector2i(int(signf(dir3.x)),0) if absf(dir3.x)>absf(dir3.z) else Vector2i(0,int(signf(dir3.z)))
	var others = []
	for o in item.blocks:
		if o!=b: others.append(o.cell)
	var cell = slide_to(b.cell,dir,item.walls,others,item.size)
	if cell==b.cell:
		game.sound.cue_at("plate",b.plat.p,.6,-14)
		return true
	place_block(item,b,cell)
	game.sound.cue_at("cobble",b.plat.p,.8,-4)
	for plate in item.plates:
		var covered = false
		for o in item.blocks: covered = covered or o.cell==plate
		if not covered: return true
	saga.earn(item.id,"The blocks lock into place")
	return true

# Repeat an ever longer song on four coloured bells.
func echo(id,x,y,z,lengths):
	var item = prop("echo",O+Vector3(x,y,z),{"id":id,"bells":[],"lengths":lengths,"round":0,"song":[],"heard":0,"show":-1.0,"state":"idle","rest":0.0})
	for el in 4:
		var p = O+Vector3(x,y,z)+Vector3([-3.0,-1.05,1.05,3.0][el],0,[.5,-.9,-.9,.5][el])
		var node = kit.node(self,p)
		kit.part(node,"CarvenPier",Vector3.ZERO,Vector3(.8,.7,.8),look.trim)
		var bell = kit.node(node,Vector3.UP*1.35)
		kit.part(bell,"ChaliceBell",Vector3.ZERO,Vector3(1.1,1,1.1),Map.COLORS[el])
		var lit = kit.part(bell,"ChaliceBell",Vector3.ZERO,Vector3(1.24,1.12,1.24),Map.COLORS[el],1)
		var glow = game.effects.halo(bell,Vector3.ZERO,3.0,Map.COLORS[el])
		lit.hide()
		glow.hide()
		item.bells.append({"p":p,"node":bell,"lit":lit,"glow":glow,"ring":0.0})
	return item

func begin_echo(item):
	item.song = []
	for i in item.lengths[item.round]: item.song.append(randi()%4)
	item.heard = 0
	item.show = 0.0
	item.state = "show"

func ring_bell(item,i):
	item.bells[i].ring = .42
	game.sound.cue_at("chime",item.bells[i].p,[.75,.94,1.12,1.5][i],-3)

func answer(item,i):
	if saga.has(item.id): return
	if item.state=="idle":
		begin_echo(item)
		item.show = -.8
		saga.bark("wick","Shh! It is going to sing. Watch the order.")
		return
	if item.state!="listen": return
	ring_bell(item,i)
	if item.song[item.heard]!=i:
		game.sound.cue("warn",.8,-10)
		game.shout("Not quite. Listen again.",1.6)
		item.state = "show"
		item.show = -1.1
		item.heard = 0
		return
	item.heard += 1
	if item.heard<item.song.size(): return
	item.round += 1
	if item.round>=item.lengths.size():
		saga.earn(item.id,"The bells remember you")
		return
	game.shout("Verse %d of %d"%[item.round+1,item.lengths.size()],1.6)
	begin_echo(item)
	item.show = -1.2

# Step on every tile exactly once.
func trace(id,x,y,z,rows):
	var item = prop("trace",O+Vector3(x,y,z),{"id":id,"tiles":[],"here":null})
	for j in rows.size():
		for i in rows[j].length():
			if rows[j][i]=="#": continue
			var plat = slab(x+(i-(rows[j].length()-1)*.5)*2.2,y,z+(j-(rows.size()-1)*.5)*2.2,2.05,2.05)
			var lamp = kit.part(self,"box",plat.p+Vector3.UP*.03,Vector3(1.6,.06,1.6),"ffd36b",1)
			lamp.visible = saga.has(id)
			item.tiles.append({"plat":plat,"lamp":lamp,"lit":saga.has(id)})
	return item

# '/' and '\\' mirrors on a grid, 'S' source shining east, 'R' receiver.
func beam(id,x,y,z,rows):
	var origin = O+Vector3(x,y,z)-Vector3((rows[0].length()-1)*.5,0,(rows.size()-1)*.5)*CELL
	var item = prop("beam",O+Vector3(x,y,z),{"id":id,"origin":origin,"cells":{},"size":Vector2i(rows[0].length(),rows.size()),"rays":[],"source":Vector2i.ZERO})
	for j in rows.size():
		for i in rows[j].length():
			var c = rows[j][i]
			if c==".": continue
			var p = origin+Vector3(i,0,j)*CELL
			var cell = Vector2i(i,j)
			block(p,.9,1.7,.9,"")
			kit.add("CarvenPier",p,Vector3(.95,.8,.95),look.trim)
			if c=="S":
				item.source = cell
				kit.add("OtterSpout",p+Vector3.UP*.7,Vector3(1.1,1,1),"e8a24e",0,Vector3(0,PI/2,0))
				kit.add("bud",p+Vector3.UP*1.2,Vector3.ONE*.5,"fff3a6",1)
			elif c=="R":
				item.cells[cell] = {"type":"R"}
				item.receiver = kit.part(self,"DuskOpal",p+Vector3.UP*1.25,Vector3.ONE*.95,"6a5a8a")
			else:
				var node = kit.node(self,p+Vector3.UP*1.2)
				kit.part(node,"box",Vector3.ZERO,Vector3(1.25,.85,.09),"d8fbff",1)
				kit.part(node,"box",Vector3.BACK*.0,Vector3(1.36,.96,.06),GOLD)
				item.cells[cell] = {"type":"M","slash":c=="/","node":node,"p":p}
	cast_beam(item)
	return item

static func reflect(dir,slash):
	return Vector2i(-dir.y,-dir.x) if slash else Vector2i(dir.y,dir.x)

static func beam_path(cells,source,size):
	var at = source
	var dir = Vector2i(1,0)
	var points = [source]
	for guard in 40:
		at += dir
		if at.x<0 or at.y<0 or at.x>=size.x or at.y>=size.y:
			points.append(at)
			return [points,false]
		if not cells.has(at): continue
		points.append(at)
		if cells[at].type=="R": return [points,true]
		dir = reflect(dir,cells[at].slash)
	return [points,false]

func cast_beam(item):
	for ray in item.rays: ray.queue_free()
	item.rays = []
	for cell in item.cells:
		if item.cells[cell].type=="M": item.cells[cell].node.rotation.y = PI/4 if item.cells[cell].slash else -PI/4
	var result = beam_path(item.cells,item.source,item.size)
	for i in range(1,result[0].size()):
		var a = cell_point(item,result[0][i-1])+Vector3.UP*1.22
		var b = cell_point(item,result[0][i])+Vector3.UP*1.22
		var ray = kit.part(self,"box",(a+b)*.5,Vector3(.13+absf(a.x-b.x),.13,.13+absf(a.z-b.z)),"fff2a0",1)
		item.rays.append(ray)
	if result[1]:
		item.receiver.material_override = kit.material("ffe27a",1)
		if not saga.has(item.id): saga.earn(item.id,"The light finds its way")
	return result[1]

# --- Simulation -----------------------------------------------------------

func over(plat,p,margin=0.0):
	var d = p-plat.p
	if plat.shape=="disc": return d.x*d.x+d.z*d.z<=(plat.size.x+margin)*(plat.size.x+margin)
	return absf(d.x)<=plat.size.x+margin and absf(d.z)<=plat.size.y+margin

func footing(p,feet):
	var best = null
	for plat in plats:
		if not plat.on or plat.p.y>feet+STEP or not over(plat,p,.12): continue
		if best==null or plat.p.y>best.p.y: best = plat
	return best

# Closest point of a platform to stand on, kept a little inside the rim.
func nearest(plat,p,inset=.6):
	var d = Map.flat(p-plat.p)
	if plat.shape=="disc": d = d.limit_length(plat.size.x-inset)
	else: d = Vector3(clampf(d.x,-maxf(0,plat.size.x-inset),maxf(0,plat.size.x-inset)),0,clampf(d.z,-maxf(0,plat.size.y-inset),maxf(0,plat.size.y-inset)))
	return plat.p+d

func walls(q,feet):
	const BODY = .34
	for plat in plats:
		if not plat.solid or not plat.on: continue
		if plat.p.y<=feet+STEP or plat.p.y-plat.thick>=feet+1.5: continue
		if not over(plat,q,BODY): continue
		var d = Map.flat(q-plat.p)
		if plat.shape=="disc":
			q += (d.normalized() if d.length()>.01 else Vector3.BACK)*(plat.size.x+BODY-d.length())
		else:
			var gx = plat.size.x+BODY-absf(d.x)
			var gz = plat.size.y+BODY-absf(d.z)
			if gx<gz: q.x += gx*(1 if d.x>=0 else -1)
			else: q.z += gz*(1 if d.z>=0 else -1)
	return q

func tick(dt):
	clock += dt
	for plat in plats: move_plat(plat,dt)
	for item in props:
		if item.on: tick_prop(item,dt)
	for shot in game.battle.shots:
		if shot.enemy or shot.left<=0: continue
		guide(shot,dt)
		if struck(shot.node.position,.55,shot.element,shot.direction,true): shot.left = 0
	if storm: tick_storm(dt)

# Bolts bend towards a sleeping crystal of their own element.
func guide(shot,dt):
	if is_instance_valid(shot.target): return
	for item in props:
		if item.kind!="crystal" or item.lit or item.el!=shot.element: continue
		var gap = item.p-shot.node.position
		if gap.length()<8 and Map.flat(gap).normalized().dot(Map.flat(shot.direction).normalized())>.72:
			shot.direction = shot.direction.lerp(gap.normalized(),1-exp(-dt*16)).normalized()
			return

func move_plat(plat,dt):
	var before = plat.p
	if plat.need!="":
		var ready = saga.has(plat.need)
		plat.rise = move_toward(plat.rise,1.0 if ready else 0.0,dt*1.5)
		plat.on = plat.rise>.55
	var u = (clock/plat.period+plat.phase)*TAU
	if plat.travel!=Vector3.ZERO: plat.p = plat.base+plat.travel*sin(u)
	if plat.orbit!=0: plat.p = plat.base+Vector3(cos(u),0,sin(u))*plat.orbit
	if plat.beat>0 and plat.rise>.55:
		var beat = fposmod(clock/plat.beat+plat.phase,1.0)
		plat.on = beat<.66
		plat.rise = 1.0
		if plat.node:
			# Shiver before vanishing, and leave a faint outline while away.
			plat.node.scale = Vector3.ONE*(1.0 if beat<.5 else (.97+.03*sin(clock*42) if beat<.66 else .16))
	if plat.crumble:
		if saga.stand==plat and plat.wear==0: 
			plat.wear = .01
			game.sound.cue_at("cobble",plat.p,.8,-6)
		if plat.wear>0:
			plat.wear += dt
			var fall = maxf(0,plat.wear-.95)
			plat.on = plat.wear<.95
			plat.node.position = plat.p-Vector3.UP*fall*fall*11+Vector3(sin(clock*55),0,cos(clock*47))*(.035 if plat.on else 0.0)
			plat.node.visible = plat.wear<2.2
			if plat.wear>3.6:
				plat.wear = 0
				plat.on = true
				plat.node.position = plat.p
				plat.node.visible = true
				plat.node.reset_physics_interpolation()
	elif plat.node and is_instance_valid(plat.node):
		plat.node.position = plat.p-Vector3.UP*(1.0-smoothstep(0,1,plat.rise))*2.5
		if plat.need!="":
			plat.node.visible = plat.rise>.01
			if plat.beat<=0: plat.node.scale = Vector3.ONE*maxf(.01,smoothstep(0,1,plat.rise))
	plat.shift = plat.p-before

func tick_prop(item,dt):
	var hero = game.player.position+Vector3.UP*game.spirit.position.y
	var gap = item.p-hero
	var near = gap.length_squared()<1600
	match item.kind:
		"coin":
			item.node.rotation.y = clock*2.6+item.p.z
			var q = item.p-(hero+Vector3.UP*.8)
			var pull = 4.2 if saga.owns("magnet") else 1.5
			if q.length()<pull:
				item.p -= q.normalized()*dt*(12.0 if saga.owns("magnet") else 7.0)
				item.node.position = item.p
			if q.length()<.8:
				item.on = false
				item.node.queue_free()
				saga.pay(1,item.p)
		"letter":
			item.node.rotation.y = clock*1.2
			item.node.position.y = item.p.y+.13*sin(clock*2.2)
			if (item.p-(hero+Vector3.UP*.8)).length()<1.15:
				item.on = false
				item.node.queue_free()
				saga.find_letter(item.index,item.p)
		"lantern":
			var lit = saga.checkpoint==item.id
			item.flame.visible = lit
			item.glow.visible = lit
			if not lit and gap.length()<2.5 and saga.grounded() and game.quiet: saga.light(item)
		"shroom":
			item.squash = maxf(0,item.squash-dt)
			var s = sin(PI*item.squash/.35)
			item.node.scale = Vector3(1+.3*s,1-.45*s,1+.3*s)
			if Map.flat(gap).length()<1.15 and hero.y>=item.p.y-.2 and hero.y<item.p.y+.85 and game.jump<=.5:
				game.jump = item.power
				game.double_jump = false
				saga.airborne()
				item.squash = .35
				game.spirit.launch(true)
				game.sound.cue("jump",.72,-6)
				game.burst(item.p+Vector3.UP*.6,"ff9db4",12,2.6)
		"spinner":
			item.angle += item.rate*dt
			item.node.rotation.y = item.angle
			if not near: return
			var d = Map.flat(-gap)
			if hero.y-item.p.y<.72 and hero.y-item.p.y>-.6 and d.length()<item.length+.3 and d.length()>.7:
				var a = atan2(-d.z,d.x)
				var part = TAU/item.arms
				var off = fposmod(a-item.angle+part*.5,part)-part*.5
				if absf(sin(off))*d.length()<.42 and absf(off)<1.2: game.hurt_player()
		"jet":
			var beat = fposmod(clock/item.period+item.phase,1.0)
			var hot = beat<.42
			var warn = beat>.82
			item.node.visible = hot or warn
			item.node.scale = Vector3(1,1,1)*(smoothstep(0,.05,beat) if hot else .22+.05*sin(clock*40))
			if hot and beat>.03 and Map.flat(gap).length()<item.r+.1 and hero.y-item.p.y<2.1 and hero.y-item.p.y>-.5: game.hurt_player()
		"updraft":
			item.node.visible = not item.has("need") or saga.has(item.need)
			if not item.node.visible: return
			for j in 6: item.node.get_child(j).position.y = fposmod(j*item.height/6.0+clock*4.5,item.height)
			if Map.flat(gap).length()<item.r and hero.y>item.p.y-3 and hero.y<item.p.y+item.height:
				game.jump = minf(8.8,game.jump+dt*64)
				game.double_jump = false
				saga.airborne()
				if not game.low and int(clock*14)!=int((clock-dt)*14): game.battle.mote(hero,"e6dcff",Vector3.UP*6,.09,.4)
		"crystal":
			item.node.rotation.y = clock*.8
			item.flame.visible = item.lit
			item.glow.visible = item.lit
			if item.lit and item.limit>0 and not saga.has(item.group):
				item.time -= dt
				item.flame.scale = Vector3(.86,1.5,.86)*(.45+.55*clampf(item.time/item.limit,0,1))
				if item.time<=0:
					item.lit = false
					game.sound.cue_at("shift",item.p,.7,-8)
		"slider":
			for b in item.blocks:
				if not b.has("goal"): continue
				b.plat.p = b.plat.p.move_toward(b.goal,dt*13)
			if gap.length()>18 and not saga.has(item.id): return
		"echo":
			for bell in item.bells:
				bell.ring = maxf(0,bell.ring-dt)
				bell.lit.visible = bell.ring>0 or saga.has(item.id)
				bell.glow.visible = bell.ring>0
				bell.node.rotation.z = .32*sin(bell.ring*28)*bell.ring
			if item.state=="show":
				var was = item.show
				item.show += dt
				var i = floori(item.show/.62)
				if item.show>=0 and i<item.song.size() and floori(was/.62)!=i: ring_bell(item,item.song[i])
				if i>=item.song.size():
					item.state = "listen"
					item.heard = 0
					game.shout("Your turn. Strike the bells in order.",1.7)
			elif item.state=="listen" and gap.length()>9: item.state = "idle"
		"trace":
			if saga.has(item.id): return
			var here = null
			for tile in item.tiles:
				if saga.stand==tile.plat and saga.grounded(): here = tile
			if here==null:
				if saga.grounded(): item.here = null
				return
			if here==item.here: return
			item.here = here
			if here.lit:
				for tile in item.tiles: tile.lit = false
				game.sound.cue("warn",.9,-12)
				game.shout("Each tile only once. The dream starts over.",1.8)
			here.lit = true
			var done = 0
			for tile in item.tiles:
				tile.lamp.visible = tile.lit
				done += int(tile.lit)
			game.sound.cue("seed",.8+.06*done,-9)
			if done==item.tiles.size(): saga.earn(item.id,"Every tile is awake")
		"person":
			item.node.tick(dt,-gap)
		"flagpost":
			if not saga.has(item.id) and saga.grounded() and Map.flat(gap).length()<item.r and absf(gap.y)<1: saga.earn(item.id)
		"sign": item.node.rotation.y = clock*.18
		"finish":
			item.node.scale = Vector3.ONE*(1+.05*sin(clock*3))

# Something elemental or sharp touched the scenery at p.
func struck(p,radius,el,dir,shot=false):
	var used = false
	for item in props:
		if not item.on: continue
		match item.kind:
			"crate":
				if not shot and Map.flat(item.p-p).length()<radius+.75 and absf(item.p.y-p.y)<1.9:
					item.on = false
					item.plat.on = false
					item.node.queue_free()
					item.plat.node = null
					game.burst(item.p,"e8a75a",16,3)
					game.sound.cue_at("timber",item.p,1.1,-2)
					saga.pay(3,item.p)
					saga.smashed(item.tag)
					used = true
			"crystal":
				if not item.lit and Map.flat(item.p-p).length()<radius+.6 and absf(item.p.y-p.y)<(1.1 if shot else 2.6):
					if item.el!=el:
						if not shot: game.shout("This crystal wants "+Map.ELEMENTS[item.el],1.4)
						used = true
						continue
					item.lit = true
					item.time = item.limit
					game.burst(item.p,Map.COLORS[el],20,3)
					game.sound.cue_at("chime",item.p,1.2,-3)
					used = true
					var all = true
					for other in props:
						if other.kind=="crystal" and other.group==item.group and not other.lit: all = false
					if all: saga.earn(item.group,"The crystals sing together")
			"slider":
				if shot or saga.has(item.id): continue
				for b in item.blocks:
					if Map.flat(b.plat.p-game.player.position).length()<2.5 and Map.flat(b.plat.p-game.player.position).normalized().dot(game.spirit.facing)>.55:
						used = shove(item,b,Map.flat(b.plat.p-game.player.position)) or used
						break
			"echo":
				if shot or saga.has(item.id): continue
				var best = null
				var near = 2.3
				for i in 4:
					var d = Map.flat(item.bells[i].p-game.player.position).length()
					if d<near:
						near = d
						best = i
				if best!=null:
					answer(item,best)
					used = true
			"beam":
				if shot or saga.has(item.id): continue
				if turn_mirror(item): used = true
	return used

func turn_mirror(item):
	for cell in item.cells:
		var c = item.cells[cell]
		if c.type!="M" or Map.flat(c.p-game.player.position).length()>1.75: continue
		c.slash = not c.slash
		game.sound.cue_at("shift",c.p,1.2,-3)
		cast_beam(item)
		return true
	return false

func tick_storm(dt):
	var hero = game.player.position
	storm_time -= dt
	if storm_time<=0 and hero.z-O.z<storm[0] and hero.z-O.z>storm[1] and saga.stand:
		storm_time = storm[2]
		var p = hero+Map.flat(game.speed)*.55
		var ring = kit.part(self,"line",p+Vector3.UP*.16,Vector3.ONE*3,"fff27a",1)
		strikes.append({"p":p,"age":0.0,"ring":ring,"bolt":null})
		game.sound.cue_at("warn",p,1.5,-9)
	for i in range(strikes.size()-1,-1,-1):
		var s = strikes[i]
		var was = s.age
		s.age += dt
		s.ring.scale = Vector3(3,1,3)*(1.3-.3*minf(1,s.age/.95))
		if was<.95 and s.age>=.95:
			s.bolt = kit.node(self,s.p)
			var from = Vector3(rnd(-1.5,1.5),13,0)
			for j in 5:
				var to = Vector3(rnd(-.8,.8),13-2.6*(j+1),rnd(-.5,.5)) if j<4 else Vector3.ZERO
				var rot = Quaternion(Vector3.UP,(to-from).normalized()).get_euler()
				kit.part(s.bolt,"box",(from+to)*.5,Vector3(.24,from.distance_to(to),.24),"fffbd0",1,rot)
				from = to
			game.sound.cue_at("downbeat",s.p,1.4,-2)
			game.burst(s.p+Vector3.UP*.3,"fff6a0",20,4)
			if Map.flat(hero-s.p).length()<1.45 and absf(hero.y+game.spirit.position.y-s.p.y)<2.4: game.hurt_player()
		if s.age>1.15:
			s.ring.queue_free()
			if s.bolt: s.bolt.queue_free()
			strikes.remove_at(i)

func usable():
	# The closest thing that answers F, and the words shown for it.
	var hero = game.player.position
	var best = null
	var near = 2.7
	for item in props:
		if not item.on: continue
		var p = item.p
		var text = ""
		match item.kind:
			"person": text = "Talk to "+saga.cast.NAMES[item.who] if item.scene!="" or saga.level==saga.HUB else ""
			"tube": text = "Post yourself" if item.need=="" or saga.has(item.need) else ""
			"slider":
				p = item.reset
				if not saga.has(item.id): text = "Reset the blocks"
			"finish": text = "Step through"
			"shop": text = "Browse the counter"
			"door": text = "Enter "+saga.Script_.CHAPTERS[item.index].name if item.index<=saga.done else "Not open yet"
			"beam":
				if saga.has(item.id): continue
				for cell in item.cells:
					var c = item.cells[cell]
					if c.type=="M" and Map.flat(c.p-hero).length()<Map.flat(p-hero).length(): p = c.p
				text = "Turn the mirror"
			"echo":
				if not saga.has(item.id) and item.state=="idle": text = "Wake the bells"
		if text=="": continue
		var dist = (p-hero).length()
		if dist<near:
			near = dist
			best = [item,text]
	return best
