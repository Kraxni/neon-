extends RefCounted
## What the floor of each hour can do besides being a floor. One idea an hour:
## kitchen scales, moving belts, pages that turn whenever somebody jumps, decks
## under balloons, glass that holds only while its star burns, and paper that
## carries one school at a time. The last hour uses all of them.
const Map = preload("res://game/chart.gd")
const PANS = 1.05
const LIFT = 1.9
const FLIP = .16
const INKS = ["ffa195","b7daf7"]
var w
var kit
var leaf = 0
var pairs = []
var stars = {}

func setup(world):
	w = world
	kit = w.kit

func lay(p,wide,deep,opts):
	var plat = w.record(p,Vector2(wide,deep)*.5,"box",opts)
	plat.safe = false
	plat.node = kit.node(w,p)
	call(opts.trick,plat,wide,deep)
	return plat

# Pieces that ride along with a record, drawn in one go.
func ride(plat,builder,parent=null):
	var n = w.own(builder)
	w.remove_child(n)
	(parent if parent else plat.node).add_child(n)
	return n

func tiles(piece,wide,deep):
	var nx = maxi(1,roundi(wide/3.6))
	var nz = maxi(1,roundi(deep/3.6))
	for i in nx:
		for j in nz: kit.add(w.land+piece,Vector3((i+.5)/nx*wide-wide*.5,0,(j+.5)/nz*deep-deep*.5),Vector3(wide/nx/3.2,minf(1.0,wide/nx/3.0),deep/nz/3.2),"ffffff",40)

func glass(wide,deep,tint,rim):
	kit.add("box",Vector3.DOWN*.12,Vector3(wide,.24,deep),tint,7)
	frame(wide,deep,rim)

func frame(wide,deep,rim,thick=.12):
	for s in [-1,1]:
		kit.add("box",Vector3(s*(wide*.5-thick*.5),.02,0),Vector3(thick,.09,deep),rim,40)
		kit.add("box",Vector3(0,.02,s*(deep*.5-thick*.5)),Vector3(wide,.09,thick),rim,40)

# --- Six: scales ----------------------------------------------------------

func pan(plat,wide,deep):
	ride(plat,func():
		tiles("SlabMove",wide,deep)
		frame(wide+.16,deep+.16,"e0b46b",.16))
	plat.weight = 0.0

# Two pans on one beam: whoever stands on this one lifts the other.
func couple(a,b):
	var mid = (a.base+b.base)*.5
	var side = -1.0 if mid.x-w.O.x>.2 else 1.0
	var foot = mid+Vector3(side*(maxf(a.size.x,b.size.x)+absf(a.base.x-b.base.x)*.5+.7),0,0)
	kit.add("disc",foot+Vector3.DOWN*2.2,Vector3(1.3,.3,1.3),"b98255",40)
	kit.add("box",foot+Vector3.DOWN*.2,Vector3(.2,4.0,.2),"e0b46b",40)
	kit.add("orb",foot+Vector3.UP*1.95,Vector3.ONE*.5,"ffb1a1",40)
	var arm = kit.node(w,foot+Vector3.UP*1.72)
	var reach = absf(a.base.z-b.base.z)*.5
	kit.part(arm,"box",Vector3.ZERO,Vector3(.16,.2,reach*2+.3),"e0b46b",40).set_instance_shader_parameter("wash",Color("e0b46b"))
	var cords = []
	for plat in [a,b]:
		for s in [-1,1]:
			var cord = kit.part(w,"box",Vector3.ZERO,Vector3(.06,1,.06),"ffffff",40)
			cord.set_instance_shader_parameter("wash",Color("a87b6a"))
			cords.append([cord,plat,Vector3(side*(plat.size.x-.1),.05,s*plat.size.y*.7),signf(plat.base.z-mid.z)])
	pairs.append({"a":a,"b":b,"tilt":0.0,"ay":a.base.y,"by":b.base.y,"arm":arm,"reach":reach,"cords":cords})

func weigh(pair,dt):
	# With two players, one on each pan balances it.
	var goal = float(w.saga.bears(pair.a))-float(w.saga.bears(pair.b))
	var was = pair.tilt
	pair.tilt = move_toward(pair.tilt,goal,dt*(.62 if goal!=0 else .9))
	if goal!=0 and was==0 and pair.tilt!=0: w.game.sound.cue_at("plate",pair.a.p,.8,-10)
	var lean = pair.tilt*PANS
	pair.a.p.y = pair.ay-lean
	pair.b.p.y = pair.by+lean
	# The near end follows its own pan.
	var ahead = signf(pair.b.base.z-pair.a.base.z)
	pair.arm.rotation.x = -ahead*asin(clampf(lean/pair.reach,-.8,.8))
	for c in pair.cords:
		var top = pair.arm.position+Vector3(0,-lean if is_same(c[1],pair.a) else lean,c[3]*pair.reach)
		var low = c[1].p+c[2]
		c[0].position = (top+low)*.5
		c[0].basis = Basis(Quaternion(Vector3.UP,(top-low).normalized())).scaled_local(Vector3(.06,top.distance_to(low),.06))

# --- Noon: belts ----------------------------------------------------------

func belt(plat,wide,deep):
	ride(plat,func():
		kit.add("box",Vector3.DOWN*.16,Vector3(wide-.2,.32,deep),"5f4e50",40)
		for s in [-1,1]: kit.add("box",Vector3(s*(wide*.5-.08),.0,0),Vector3(.16,.4,deep+.1),"e2ad6f",40)
		for s in [-1,1]: kit.add("box",Vector3(0,-.14,s*(deep*.5)),Vector3(wide-.1,.3,.24),"c98358",40))
	var way = plat.flow.normalized()
	var along = absf(way.z)>absf(way.x)
	var span = deep if along else wide
	var n = maxi(1,int(span/1.2)-1)
	plat.train = ride(plat,func():
		for i in n:
			var at = (i-(n-1)*.5)*1.2
			for s in [-1,1]:
				var q = Vector3(s*.3,.02,at+.13) if along else Vector3(at+.13,.02,s*.3)
				# An arrowhead made of two bars, pointing the way it runs.
				var yaw = (.72*s if along else PI/2+.72*s)*1.0
				if along and way.z>0: yaw = -yaw
				if not along and way.x>0: yaw = PI/2-.72*s
				kit.add("box",q,Vector3(.8,.05,.2),"ffe6a1",40,Vector3(0,yaw,0)))

func run_belt(plat):
	plat.train.position = plat.flow.normalized()*(fposmod(w.clock*plat.flow.length()+.6,1.2)-.6)

# --- Half past three: pages -----------------------------------------------

func page(plat,wide,deep):
	plat.hinge = kit.node(plat.node,Vector3(-wide*.5,0,0))
	var ink = INKS[plat.face]
	var sheet = ride(plat,func():
		kit.add("box",Vector3.DOWN*.07,Vector3(wide,.14,deep),"fff3dc",40)
		frame(wide,deep,ink,.2)
		for i in 4: kit.add("box",Vector3(-.12*wide*(i%2),.015,(i-1.5)*deep*.17),Vector3(wide*(.56-.12*(i%2)),.02,.07),ink,40),plat.hinge)
	sheet.position = Vector3(wide*.5,0,0)
	plat.turn = 0.0 if plat.face==leaf%2 else 1.0
	plat.on = plat.turn==0

# Every jump turns the leaf: what was hanging lies flat, and the other way round.
func turn():
	leaf += 1
	if stood("page"): w.game.sound.cue("soil",1.5,-12)

func stood(kind):
	return w.movers.any(func(q): return q.get("trick","")==kind and q.p.distance_to(w.game.player.position)<16)

func turn_page(plat,dt):
	var flat = plat.face==leaf%2
	plat.turn = move_toward(plat.turn,0.0 if flat else 1.0,dt/FLIP)
	plat.on = flat
	plat.hinge.rotation.z = -1.42*smoothstep(0,1,plat.turn)

# --- Five: balloons -------------------------------------------------------

func balloon(plat,wide,deep):
	plat.lift = 0.0
	ride(plat,func():
		tiles("SlabMove",wide,deep)
		for s in [-1,1]:
			for q in [-1,1]: kit.add("box",Vector3(s*(wide*.5+.12),1.0,q*deep*.32),Vector3(.05,2.1,.05),"f3e9d1",40,Vector3(0,0,-s*.12)))
	plat.bags = []
	for s in [-1,1]:
		var bag = ride(plat,func():
			kit.add("orb",Vector3.UP*.75,Vector3(1.5,1.8,1.5),["ffa57b","a4cee1"][int(s>0)],40)
			kit.add("needle",Vector3.DOWN*.2,Vector3(.35,.5,.35),"ffeb95",40))
		bag.position = Vector3(s*(wide*.5+.35),2.2,0)
		plat.bags.append(bag)

func rise(plat,dt):
	var tall = plat.climb.length()
	var on = w.saga.bears(plat)
	var was = plat.lift
	plat.lift = move_toward(plat.lift,1.0 if on else 0.0,dt*(LIFT if on else 1.5)/tall)
	if on and was==0: w.game.sound.cue_at("wind",plat.p,1.5,-14)
	plat.p = plat.base+plat.climb*smoothstep(0,1,plat.lift)
	for i in 2: plat.bags[i].position.y = 2.2+.1*sin(w.clock*2+i*2)

# --- Nearly midnight: starlight -------------------------------------------

func star(plat,wide,deep):
	ride(plat,func(): glass(wide,deep,"cbc8f7","ffedb9"))
	plat.on = false
	plat.glow = 0.0

# The lamp that keeps a row of them there, for as long as it burns.
func lamp(id,x,y,z,seconds):
	var p = w.O+Vector3(x,y,z)
	w.put("Claw",p)
	var node = kit.node(w,p)
	w.fix(node,"GemDye",Vector3.ZERO,.95,"9e9bb2")
	var lit = kit.part(node,"PropGemDye",Vector3.ZERO,Vector3.ONE*1.05,"fff3c0",1)
	var halo = w.game.effects.halo(node,Vector3.ZERO,3.6,"ffedb9")
	stars[id] = w.prop("star",p,{"id":id,"node":node,"flame":lit,"glow":halo,"time":0.0,"limit":seconds,"lit":false})
	return stars[id]

func kindle(item):
	item.time = item.limit
	item.lit = true
	w.game.sound.cue_at("chime",item.p,1.5,-4)
	w.game.burst(item.p,"ffedb9",22,3.2)

func burn(item,dt):
	var was = item.time
	item.time = maxf(0,item.time-dt)
	item.lit = item.time>0
	item.node.rotation.y = w.clock*.8
	item.flame.visible = item.lit
	item.glow.visible = item.lit
	item.flame.scale = Vector3.ONE*1.05*(.4+.6*item.time/item.limit)
	if was<=0: return
	if item.time==0: w.game.sound.cue_at("shift",item.p,.7,-8)
	elif ceilf(was*2)!=ceilf(item.time*2) and item.time<2.6: w.game.sound.cue("tinkle",1.0+.12*int(item.time<1.3),-14)

func twinkle(plat,dt):
	var item = stars[plat.star]
	plat.on = item.time>0
	plat.glow = move_toward(plat.glow,1.0 if plat.on else 0.0,dt*6)
	var tired = item.time<1.5 and plat.on
	plat.node.scale = Vector3.ONE*((.96+.04*sin(w.clock*40) if tired else 1.0) if plat.on else lerpf(.14,1.0,plat.glow))

# --- Thirteen: one colour at a time ---------------------------------------

func hue(plat,wide,deep):
	var tint = Map.COLORS[plat.school]
	ride(plat,func():
		frame(wide,deep,tint,.16)
		for s in [-1,1]:
			for q in [-1,1]: kit.add("orb",Vector3(s*wide*.5,.05,q*deep*.5),Vector3.ONE*.34,tint,40))
	plat.fill = ride(plat,func(): kit.add("box",Vector3.DOWN*.1,Vector3(wide-.2,.2,deep-.2),Color(tint).lightened(.3).to_html(false),40))
	plat.badge = kit.node(plat.node,Vector3(wide*.5-.1,.95,-deep*.5+.1))
	kit.part(plat.badge,["WpnFire","WpnWater","WpnNature","WpnWind"][plat.school],Vector3.DOWN*.35,Vector3.ONE*.5,"ffffff",kit.CLAY)
	plat.on = w.game.element==plat.school or w.saga.duo.wields(plat.school)
	plat.full = float(plat.on)

func tint(plat,dt):
	plat.on = w.game.element==plat.school or w.saga.duo.wields(plat.school)
	plat.full = move_toward(plat.full,float(plat.on),dt*7)
	plat.fill.visible = plat.full>.02
	plat.fill.scale = Vector3(maxf(.02,plat.full),1,maxf(.02,plat.full))
	plat.badge.rotation.y = w.clock*1.6

# --------------------------------------------------------------------------

func tick(dt):
	for pair in pairs: weigh(pair,dt)

func move(plat,dt):
	match plat.trick:
		"belt": run_belt(plat)
		"page": turn_page(plat,dt)
		"balloon": rise(plat,dt)
		"star": twinkle(plat,dt)
		"hue": tint(plat,dt)
	plat.node.position = plat.p
