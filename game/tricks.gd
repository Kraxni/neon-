extends RefCounted
## What the floor of each hour can do besides being a floor. One idea an hour:
## kitchen scales, moving belts, pages that turn whenever somebody jumps, decks
## under thistledown, glass that holds only while its star burns, and paper that
## carries one school at a time. The last hour uses all of them.
const Map = preload("res://game/chart.gd")
const PANS = 1.05
const LIFT = 1.9
const FLIP = .16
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

# One piece from the workshop, drawn for a deck 3.2 wide and stretched to this one.
func cast(piece,wide,deep,tall=1.0): kit.add(piece,Vector3.ZERO,Vector3(wide/3.2,tall,deep/3.2),"ffffff",40)

# --- Six: scales ----------------------------------------------------------

func pan(plat,wide,deep):
	ride(plat,func(): cast("PropPan",wide,deep))
	plat.weight = 0.0

# Two pans on one beam: whoever stands on this one lifts the other.
func couple(a,b):
	var mid = (a.base+b.base)*.5
	var side = -1.0 if mid.x-w.O.x>.2 else 1.0
	var foot = mid+Vector3(side*(maxf(a.size.x,b.size.x)+absf(a.base.x-b.base.x)*.5+.7),0,0)
	kit.add("PropYoke",foot,Vector3.ONE,"ffffff",40)
	var arm = kit.node(w,foot+Vector3.UP*1.72)
	var reach = absf(a.base.z-b.base.z)*.5
	kit.part(arm,"PropBeam",Vector3.ZERO,Vector3(1,1,reach/2.5),"ffffff",40)
	var cords = []
	for plat in [a,b]:
		for s in [-1,1]:
			var cord = kit.part(w,"box",Vector3.ZERO,Vector3(.06,1,.06),"ffffff",40)
			cord.set_instance_shader_parameter("wash",Color("6e5638"))
			cords.append([cord,plat,Vector3(side*plat.size.x*.97,.13,s*plat.size.y*.7),signf(plat.base.z-mid.z)])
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
		c[0].basis = Basis(Quaternion(Vector3.UP,(top-low).normalized())).scaled_local(Vector3(.045,top.distance_to(low),.045))

# --- Noon: belts ----------------------------------------------------------

func belt(plat,wide,deep):
	var way = plat.flow.normalized()
	var along = absf(way.z)>absf(way.x)
	var span = deep if along else wide
	var broad = wide if along else deep
	var bed = kit.node(plat.node)
	bed.rotation.y = atan2(-way.x,-way.z)
	ride(plat,func():
		kit.add("box",Vector3.DOWN*.135,Vector3(broad-.3,.24,span-.1),"5d5563")
		for s in [-1,1]:
			kit.add("PropRail",Vector3(s*(broad*.5-.12),0,0),Vector3(1,1,span/3.2),"ffffff",40)
			kit.add("PropSill",Vector3(0,0,s*(span*.5-.10)),Vector3((broad-.4)/3.0,1,1),"ffffff",40),bed)
	plat.train = ride(plat,func():
		var n = maxi(1,int(span/1.2)-1)
		for i in n: kit.add("PropSlat",Vector3(0,0,(i-(n-1)*.5)*1.2),Vector3((broad-.5)/3.02,1,1),"ffffff",40),bed)

func run_belt(plat):
	plat.train.position.z = .6-fposmod(w.clock*plat.flow.length()+.6,1.2)

# --- Half past three: pages -----------------------------------------------

func page(plat,wide,deep):
	plat.hinge = kit.node(plat.node,Vector3(-wide*.5,0,0))
	var sheet = ride(plat,func(): cast("PropLeaf%d"%plat.face,wide,deep),plat.hinge)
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

# --- Five: thistledown ----------------------------------------------------

func balloon(plat,wide,deep):
	plat.lift = 0.0
	ride(plat,func():
		tiles("SlabMove",wide,deep))
	plat.bags = []
	# Four seeds with their feet in the stone, none of them quite the same height.
	for i in 4:
		var s = -1 if i%2==0 else 1
		var q = -1 if i<2 else 1
		var tall = [1.12,.92,.84,1.0][i]
		var seed_ = ride(plat,func(): kit.add("PropThistle",Vector3.ZERO,Vector3.ONE*tall,"ffffff",40,Vector3(0,i*1.3,0)))
		seed_.position = Vector3(s*(wide*.5+.10),.02,q*deep*.40)
		seed_.rotation = Vector3(q*.16,0,-s*.20)
		plat.bags.append(seed_)

func rise(plat,dt):
	var tall = plat.climb.length()
	var on = w.saga.bears(plat)
	var was = plat.lift
	plat.lift = move_toward(plat.lift,1.0 if on else 0.0,dt*(LIFT if on else 1.5)/tall)
	if on and was==0: w.game.sound.cue_at("wind",plat.p,1.5,-14)
	plat.p = plat.base+plat.climb*smoothstep(0,1,plat.lift)
	# Slack until somebody stands there, then all four pull.
	var pull = .35+.65*smoothstep(0,.12,plat.lift)
	for i in plat.bags.size():
		var s = -1 if i%2==0 else 1
		var q = -1 if i<2 else 1
		plat.bags[i].rotation = Vector3(q*.16*pull+.05*sin(w.clock*1.7+i*2),0,-s*.20*pull+.06*sin(w.clock*1.3+i*1.4))

# --- Nearly midnight: starlight -------------------------------------------

func star(plat,wide,deep):
	ride(plat,func(): cast("PropPane",wide,deep))
	# No two of them are the same piece of sky.
	plat.node.rotation.y = PI*.5*(int(absf(plat.p.z)*.7)%4) if is_equal_approx(wide,deep) else 0.0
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
	ride(plat,func(): cast("PropNook%d"%plat.school,wide,deep))
	plat.fill = ride(plat,func(): cast("PropHue%d"%plat.school,wide,deep))
	plat.badge = kit.node(plat.node,Vector3(wide*.5-.1,.95,-deep*.5+.1))
	kit.part(plat.badge,"PropSign%d"%plat.school,Vector3.ZERO,Vector3.ONE,"ffffff",kit.CLAY)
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
