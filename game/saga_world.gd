extends Node3D
## One story chapter. Platforms are plain records with a top surface, so the
## same data drives rendering, footing, walls, carrying and the route tests.
const Bolt = preload("res://game/bolt.gd")
const Stages = preload("res://game/stages.gd")
const Map = preload("res://game/chart.gd")
const Tricks = preload("res://game/tricks.gd")
const O = Vector3(420,0,0)
const STEP = .38
const CELL = 1.7
const GOLD = "ffc45e"
var game
var saga
var kit
var look = {}
var land = ""
# Stone and bronze take on a little of whatever hour they stand in.
var stain = "ffffff"
var plats = []
# What stands about to be broken.
var jars = []
var jar_clock = 0.0
var lulls = []
const LULL = .34
const LULL_WIDE = 3.6
const LULL_LONG = 5.0
var dice = RandomNumberGenerator.new()
var props = []
var arenas = []
var goals = []
var clock = 0.0
var storm = null
var strikes = []
var storm_time = 1.5
var spawn = O
# The way through the crack in this hour, kept apart from the hour's own route.
var secret = []
var optional = false
var route = []
# Every detour: the island it leaves from, and its ground in the order it is walked.
var spurs = []
# Filled by seal(): the few records that need work every tick or every bolt.
var movers = []
var crystals = []
# The big moments: chases, and decks that travel. While `loose` is set, every
# slab laid down belongs to that chase and may fall away.
var runs = []
var voyages = []
var loose = null
# Scales, belts, pages, thistledown, starlight and colours: see tricks.gd.
var tricks = Tricks.new()

# --- Building -------------------------------------------------------------

func setup(controller):
	saga = controller
	game = saga.game
	kit = game.kit
	tricks.setup(self)
	Map.arenas.clear()

func rnd(lo,hi): return game.island.rnd(lo,hi)

# Sculpted props: loose ones are batched, moving ones hang from a node.
func put(piece,p,size=Vector3.ONE,tint="",yaw=0.0):
	if tint=="": tint = stain
	kit.add("Prop"+piece,p,size,tint,kit.TREAD if piece=="Tile" else 40,Vector3(0,yaw,0))

func fix(parent,piece,p=Vector3.ZERO,k=1.0,tint="",rot=Vector3.ZERO):
	var n = kit.part(parent,"Prop"+piece,p,Vector3.ONE*k,"ffffff",40,rot)
	if tint=="" and not piece in ["Envelope","GlassLit","Bird"]: tint = stain
	if tint=="": tint = "ffffff"
	if tint!="ffffff": n.set_instance_shader_parameter("wash",Color(tint))
	return n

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
	var shape = "Ring" if opts.get("ring",false) else ("IsleS" if r<5 else "IsleM")
	kit.add(land+shape,p,Vector3(r,r*.92,r),"ffffff",kit.TREAD if shape=="Ring" else 40,Vector3(0,int(absf(z))%12*TAU/12,0))
	return plat

func slab(x,y,z,w,d,opts={}):
	var p = O+Vector3(x,y,z)
	if opts.has("trick"): return tricks.lay(p,w,d,opts)
	var plat = record(p,Vector2(w,d)*.5,"box",opts)
	if loose:
		plat.loose = true
		loose.plats.append(plat)
	var dynamic = loose!=null or plat.travel!=Vector3.ZERO or plat.orbit!=0 or plat.crumble or plat.beat>0 or plat.need!="" or plat.get("drawn",false)
	plat.safe = not dynamic
	var paint = func():
		var c = Vector3.ZERO if dynamic else p
		var tint = look.slab
		if plat.crumble: tint = look.weak
		elif plat.beat>0: tint = look.ghost
		if plat.beat>0:
			# Decks that only half exist stay glassy.
			kit.add("box",c-Vector3.UP*.17,Vector3(w,.34,d),tint,7)
			kit.add("PropHalf",c,Vector3(w/3.2,1,d/3.2),"ffffff",40)
			return
		var piece = land+("SlabCrack" if plat.crumble else ("SlabMove" if plat.travel!=Vector3.ZERO or plat.orbit!=0 else "Slab"))
		var nx = maxi(1,roundi(w/3.6))
		var nz = maxi(1,roundi(d/3.6))
		for i in nx:
			for j in nz:
				var q = c+Vector3((i+.5)/nx*w-w*.5,0,(j+.5)/nz*d-d*.5)
				kit.add(piece,q,Vector3(w/nx/3.2,minf(1.0,w/nx/3.0),d/nz/3.2),"ffffff",40)
	if dynamic:
		plat.node = own(paint)
		plat.node.position = p
	else: paint.call()
	if plat.need!="":
		plat.on = saga.has(plat.need)
		plat.rise = 1.0 if plat.on else 0.0
	return plat

func orbiter(x,y,z,w,radius,period,phase):
	return slab(x,y,z,w,w,{"orbit":radius,"period":period,"phase":phase})

# A deck that unfolds when its flag is earned. Runs along Z only.
func bridge(need,x,y,z0,z1,w=3.2):
	return slab(x,y,(z0+z1)*.5,w,absf(z1-z0)+.6,{"need":need})

func block(p,w,h,d,tint,opts={}):
	# A solid prop measured from its base.
	var plat = record(p+Vector3.UP*h,Vector2(w,d)*.5,"box",{"solid":true,"thick":h,"safe":false,"prop":true})
	plat.merge(opts,true)
	return plat

# Things nobody has to do anything about, so the way ahead does not count them.
const ASIDE = ["urn","stone","self","kin","relic","grave","bird","corner","figure","gathered","last_letter"]
func prop(kind,p,extra={}):
	var item = {"kind":kind,"p":p,"on":true,"node":null}
	item.merge(extra,true)
	props.append(item)
	if not optional and not kind in ASIDE: route.append({"prop":item})
	return item

func coins(x0,y0,z0,x1,y1,z1,n,arch=0.0):
	for i in n:
		var t = float(i)/maxf(1,n-1)
		var p = O+Vector3(x0,y0,z0).lerp(Vector3(x1,y1,z1),t)+Vector3.UP*(.75+arch*sin(PI*t))
		var node = kit.node(self,p)
		for s in [-1,1]: kit.part(node,"needle",Vector3.UP*.13*s,Vector3(.17,.26,.17),"ffe6b4",1,Vector3(PI if s<0 else 0.0,0,0))
		prop("coin",p,{"node":node})

func letter(index,x,y,z):
	var p = O+Vector3(x,y+1.0,z)
	if saga.outing: return saga.outing.pocket_watch(self,p)
	var node = kit.node(self,p)
	fix(node,"Envelope")
	game.effects.halo(node,Vector3.ZERO,2.4,"ffb45e")
	prop("letter",p,{"node":node,"index":index})

func lantern(id,x,y,z):
	var p = O+Vector3(x,y,z)
	put("LampPost",p)
	var node = kit.node(self,p+Vector3.UP*1.52)
	fix(node,"Glass")
	var flame = fix(node,"GlassLit",Vector3.ZERO,1.04)
	var glow = game.effects.halo(node,Vector3.ZERO,3.4,"ffb347")
	prop("lantern",p,{"id":id,"node":node,"flame":flame,"glow":glow})

# A weapon asleep on its stand until somebody is brave enough.
func weapon(el,x,y,z):
	if saga.armed(el): return
	var p = O+Vector3(x,y,z)
	put("Stand",p,Vector3(1.35,1.15,1.35))
	var node = kit.node(self,p+Vector3.UP*1.45)
	kit.part(node,["WpnFire","WpnWater","WpnNature","WpnWind"][el],Vector3.ZERO,Vector3.ONE*[1.1,.92,.95,1.3][el],"ffffff",kit.CLAY)
	var glow = game.effects.halo(node,Vector3.UP*.8,4.6,Map.COLORS[el])
	prop("weapon",p,{"el":el,"node":node,"glow":glow})
	goal("arm%d"%el,x,y+2,z,"Take the "+["sword","spear","scythe","two blades"][el],"weapon")

func arena(id,x,y,z,r,waves,rank,opts={}):
	var p = O+Vector3(x,y,z)
	if opts.has("deck"):
		record(p,Vector2(r,r),"disc",{"solid":true,"thick":5.0,"deck":true})
		kit.add(opts.deck,p,Vector3.ONE*(r+.5),"ffffff",kit.TREAD)
	else: island(x,y,z,r,{"ring":true})
	for j in (0 if opts.has("deck") else 10):
		var d = Vector3.RIGHT.rotated(Vector3.UP,j*TAU/10)
		if absf(d.x)<.4: continue
		var turned = -j*TAU/10-PI/2
		put("Pole",p+d*(r-.3),Vector3.ONE*1.08,"",turned)
		put("FlagDye",p+d*(r-.3),Vector3.ONE*1.08,look.banner,turned)
	var ring = kit.part(self,"thread",p+Vector3.UP*.12,Vector3(r*1.9,9,r*1.9),"ff6f6a",1)
	ring.hide()
	var data = {"id":id,"center":p,"radius":r,"rank":rank,"waves":waves,"ring":ring,"mesh":null,"endless":false,"finale":false,"boss":"","actor":"","intro":"","outro":""}
	data.merge(opts,true)
	arenas.append(data)
	if not optional: route.append({"arena":data})
	Map.arenas.append(data)
	return data

func crystal(group,x,y,z,el,opts={}):
	var p = O+Vector3(x,y,z)
	put("Claw",p)
	var node = kit.node(self,p)
	fix(node,"GemDye",Vector3.ZERO,.95,Map.COLORS[el])
	var lit = kit.part(node,"PropGemDye",Vector3.ZERO,Vector3.ONE*1.05,Map.COLORS[el],1)
	var glow = game.effects.halo(node,Vector3.ZERO,2.7,Map.COLORS[el])
	var item = prop("crystal",p,{"node":node,"flame":lit,"glow":glow,"group":group,"el":el,"lit":saga.has(group),"time":0.0,"limit":0.0})
	item.merge(opts,true)

func crate(x,y,z,tag="crate"):
	var p = O+Vector3(x,y,z)
	var plat = block(p,1.1,1.05,1.1,"")
	plat.node = own(func(): put("Crate",Vector3.DOWN*1.05))
	plat.node.position = plat.p
	prop("crate",plat.p-Vector3.UP*.5,{"node":plat.node,"plat":plat,"tag":tag})

# Jars that seconds were kept in. They stand about in twos and threes, out of
# the way, and break under anything: a blade, a spell, a dodge, a careless foe.
const JAR = .34
const JAR_TALL = [1.05,.77,1.09]
# Every hour dips its pots in something of its own. The glass is left alone.
const GLAZE = {0:["8f3f34","5a4a52"],1:["2f6584","5f9a92"],2:["8a7034","59683e"],3:["56608c","7d7f95"],4:["54428a","2f3a68"],5:["d5cfdc","77737f"],6:["3c2c34","8c4634"]}
func glaze(form):
	if form==2 or not GLAZE.has(saga.level): return null
	var c = Color(GLAZE[saga.level][form])
	c.a = 2.0
	return c

func urn(p,form,yaw,k=1.0):
	var node = own(func(): put(["Urn0","Urn1","Urn2"][form],Vector3.ZERO,Vector3.ONE*k,"ffffff"))
	node.position = p
	node.rotation.y = yaw
	for n in node.get_children():
		if n is GeometryInstance3D:
			n.visibility_range_end = 60.0
			# Too low to hide anybody, so it is never cut open for the lens.
			n.set_instance_shader_parameter("veil",-1.0)
			if glaze(form)!=null: n.set_instance_shader_parameter("wash",glaze(form))
	jars.append(prop("urn",p+Vector3.UP*.45,{"node":node,"form":form,"foot":p,"size":k,"count":jars.size()}))

func jars_on(plat,rim):
	var r = plat.size.x
	# Its own dice, so that nothing else in the hour moves to make room.
	dice.seed = hash(Vector3i(plat.p)+Vector3i(0,saga.level*977,0))
	var glass = false
	var groups = 2 if rim or r>=8 else 1
	for j in groups:
		# Beside the way through, never on it, and never where something else is.
		for attempt in 10:
			var side = 1 if (j+attempt)%2==0 else -1
			var a = side*dice.randf_range(.55,1.05)+(PI if (attempt/2+j)%2 else 0.0)
			var d = Vector3(sin(a),0,cos(a))
			var at = plat.p+d*(r-(1.15 if rim else 1.7))
			if absf(d.x)<.48 or crowded(plat,at,1.45): continue
			var many = 2+int(dice.randf_range(0,1.99))
			for i in many:
				var form = dice.randi_range(0,2)
				if rim and not glass: form = 2
				glass = glass or form==2
				var b = TAU*i/many+a
				var q = at+Vector3(sin(b),0,cos(b))*.42
				urn(q,form,dice.randf_range(-PI,PI),dice.randf_range(.82,1.0) if i else 1.08)
			break

# One in every hour has something written on it. It gives itself away a little.
func label_one():
	if saga.outing or jars.is_empty() or "jar%d"%saga.level in saga.bonds: return
	var item = jars[(saga.level*5+7)%jars.size()]
	item.label = true
	game.effects.halo(item.node,Vector3.UP*.7,1.5,"ffd58a")

func crowded(plat,q,room):
	for item in props:
		if item.kind=="urn": 
			if Map.flat(item.p-q).length()<room+.6: return true
		elif Map.flat(item.p-q).length()<(2.7 if item.kind in ["self","kin","shroom","letter","relic","rope","finish","lantern","stone"] else room+.5) and absf(item.p.y-q.y)<6: return true
	for other in plats:
		if other==plat or absf(other.p.y-q.y)>5: continue
		if over(other,q,.75): return true
	for spur in spurs:
		if spur.home!=plat: continue
		var way = Map.flat(spur.plats[0].p-plat.p)
		var along = clampf(Map.flat(q-plat.p).dot(way.normalized()),0,way.length())
		if Map.flat(q-plat.p).distance_to(way.normalized()*along)<1.9: return true
	return false

func smash(item,dir):
	item.on = false
	jars.erase(item)
	var at = item.foot
	if game.flair:
		game.flair.wreck.fall_apart("urn%d"%item.form,{"root":item.node,"body":item.node},item.size,Map.flat(dir)*3.4,at,{"life":1.5,"force":.85}.merged({"wash":glaze(item.form)} if glaze(item.form)!=null else {}))
		game.flair.add(game.flair.GLOW,item.p,"ffd98a",.5,.35,Vector3.UP*.4,2.0,1)
		# Whatever was kept inside goes up, a second or two of it.
		for i in 5: game.flair.add(game.flair.BEAD,item.p+Vector3(randf_range(-.2,.2),randf_range(-.1,.3),randf_range(-.2,.2)),"ffe2a0",randf_range(.05,.09),randf_range(.7,1.3),Vector3(randf_range(-.5,.5),randf_range(1.4,2.8),randf_range(-.5,.5)),.8,1,-1)
	item.node.queue_free()
	# An hourglass had a whole minute in it. In a fight that is worth something.
	if item.form==2 and saga.arena: let_out(at)
	game.sound.cue_at("crack",item.p,randf_range(1.5,1.9),-9)
	game.sound.cue_at("tinkle",item.p,randf_range(1.2,1.6),-15)
	saga.jar_broken(item)

# --- A minute, let out ----------------------------------------------------
# It lies where it fell for a while. Whoever stands in it, apart from the
# hero, has to wait for it to pass.
func let_out(at):
	var n = MeshInstance3D.new()
	n.mesh = PlaneMesh.new()
	n.mesh.size = Vector2.ONE*LULL_WIDE*2
	n.material_override = ShaderMaterial.new()
	n.material_override.shader = preload("res://art/lull.gdshader")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	n.sorting_offset = -1
	add_child(n)
	# Drawn in towards the middle, so that none of it hangs over the edge.
	var c = saga.arena.center
	var p = Vector3(c.x,at.y,c.z)+Map.flat(at-c).limit_length(maxf(0,saga.arena.radius-LULL_WIDE*.8))
	n.position = p+Vector3.UP*(.045+.004*lulls.size())
	lulls.append({"node":n,"p":p,"age":0.0})
	if lulls.size()>3: drop_lull(0)
	if game.flair:
		game.flair.wave(p,"ffe2a6",LULL_WIDE*1.5,.5)
		for i in 12:
			var a = TAU*i/12
			game.flair.add(game.flair.BEAD,p+Vector3(sin(a)*2.2,.1,cos(a)*2.2),"ffe2a0",.07,1.4,Vector3(0,randf_range(.5,1.2),0),.3,1,-.2)
	game.sound.cue_at("open",p,.55,-7)
	if not "lull" in saga.bonds:
		saga.bonds.append("lull")
		saga.note("The minute in it is still here. Nobody else can hurry through it",6.0)

func drop_lull(i):
	lulls[i].node.queue_free()
	lulls.remove_at(i)

func tick_lulls(dt):
	for i in range(lulls.size()-1,-1,-1):
		var l = lulls[i]
		l.age += dt
		var over = l.age/LULL_LONG
		if over>=1 or saga.arena==null and over<.9:
			if over>=1:
				drop_lull(i)
				continue
			l.age = LULL_LONG*.9
		l.node.material_override.set_shader_parameter("spent",clampf(over/.93,0,1))
		l.node.material_override.set_shader_parameter("open",ease(clampf(l.age/.45,0,1),.3)*(1-smoothstep(.93,1.0,over)))

# How fast time runs at a place, for anyone but the hero.
func slack(at):
	for l in lulls:
		if Map.flat(at-l.p).length()<LULL_WIDE and l.age<LULL_LONG*.95: return LULL
	return 1.0

func washed(): return Color(stain) if stain!="" else Color.WHITE

# Knocked over by whoever runs into them without looking.
func mind_the_jars(dt):
	jar_clock -= dt
	if jars.is_empty() or jar_clock>0: return
	jar_clock = .06
	for item in jars: if item.has("lean"): item.lean = maxf(0,item.lean-.018)
	var heroes = [game.player.position]
	if saga.duo.on: heroes.append(saga.duo.hero(1).position)
	for item in jars.duplicate():
		if absf(item.p.y-game.player.position.y)>7: continue
		if game.dash>0 and Map.flat(item.p-heroes[0]).length()<JAR+.55 and absf(item.foot.y-heroes[0].y)<1.6: smash(item,Map.flat(game.speed).normalized())
		elif saga.arena:
			for foe in game.battle.enemies:
				if foe.hp<=0 or foe.lift>.6 or foe.dropping: continue
				if not foe.guardian and not foe.state in ["charge","leap","blow","swoop"]: continue
				var gap = Map.flat(item.p-foe.position)
				if gap.length()<foe.radius+JAR+(.25 if foe.guardian else .1):
					smash(item,gap.normalized())
					# Head first into the crockery.
					if not foe.guardian:
						foe.state = "rest"
						game.battle.brawl.dazzle(foe,1.0)
					break

func shroom(x,y,z,power):
	var p = O+Vector3(x,y,z)
	var node = kit.node(self,p)
	fix(node,"Pouffe",Vector3.ZERO,1.15)
	prop("shroom",p,{"node":node,"power":power,"squash":0.0})

func spinner(x,y,z,length,rate,arms=1):
	var p = O+Vector3(x,y,z)
	var node = own(func():
		put("Hub",Vector3.ZERO)
		for a in arms: put("Hand",Vector3.ZERO,Vector3(length,1.3,1.5),"",a*TAU/arms))
	node.position = p+Vector3.UP*.52
	prop("spinner",p,{"node":node,"length":length,"rate":rate,"arms":arms,"angle":0.0})

func jet(x,y,z,r,period,phase):
	var p = O+Vector3(x,y,z)
	put("Burner",p,Vector3(r,1,r))
	var node = kit.node(self,p)
	var blast = MeshInstance3D.new()
	blast.mesh = QuadMesh.new()
	blast.mesh.size = Vector2(r*3.0,3.1)
	blast.mesh.center_offset = Vector3(0,1.6,0)
	blast.material_override = ShaderMaterial.new()
	blast.material_override.shader = preload("res://art/blaze.gdshader")
	blast.material_override.set_shader_parameter("seed",fposmod(x*.37+z*.11,1.0))
	blast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(blast)
	prop("jet",p,{"node":node,"r":r,"period":period,"phase":phase})

func updraft(x,y,z,r,height,need=""):
	var p = O+Vector3(x,y,z)
	var node = kit.node(self,p)
	for j in 6:
		var ring = kit.part(node,"line",Vector3.UP*j,Vector3(r*2,2,r*2),"d2d8e6",1)
		ring.name = "Ring%d"%j
	kit.add("Windrose",p+Vector3.UP*.1,Vector3(r*.7,r*.7,1),"8d94ac",0,Vector3(PI/2,0,0))
	prop("updraft",p,{"need":need,"node":node,"r":r,"height":height})

# Pneumatic post. Parcels, letters and small spirits only.
func tube(id,x,y,z,tx,ty,tz,need=""):
	var p = O+Vector3(x,y,z)
	var to = O+Vector3(tx,ty,tz)
	var node = kit.node(self,p)
	var barrel = kit.node(node,Vector3.UP*.75)
	var gap = to-p
	node.rotation.y = atan2(gap.x,gap.z)
	barrel.rotation.x = .75
	fix(barrel,"Barrel",Vector3.UP*.15,1.05)
	for s in [-1,1]: fix(node,"Wheel",Vector3(s*.78,.56,-.1),1.05)
	prop("tube",p,{"id":id,"node":node,"to":to,"need":need})

# Carved, and in nobody's way. It opens when it is asked to.
func stone(id,x,y,z,yaw=0.0):
	var p = O+Vector3(x,y,z)
	block(p,1.0,2.0,.6,"")
	put("Stele",p,Vector3.ONE,"",yaw)
	prop("stone",p,{"id":id})

# Yourself, from further along. `far` ones are out of reach and do as you do.
func myself(id,x,y,z,yaw=0.0,stance="rest",weapon=-1,far=false):
	if saga.has("self:"+id) or saga.outing: return
	var one = preload("res://game/likeness.gd").new()
	add_child(one)
	one.setup(game,"dfe2f2",weapon)
	one.hold(stance,true)
	one.position = O+Vector3(x,y,z)
	one.rotation.y = yaw
	prop("self",one.position,{"id":id,"node":one,"far":far,"met":false})

# A piece of ground nobody can get to, with somebody on it.
func across(id,x,y,z):
	var was = optional
	optional = true
	var p = O+Vector3(x,y,z)
	kit.add(land+"IsleF",p,Vector3(2.6,3.0,2.6),"ffffff",40)
	myself(id,x,y,z,0.0,"rest",-1,true)
	optional = was

func finish(x,y,z):
	var p = O+Vector3(x,y,z)
	put("GateFoot",p)
	var node = kit.node(self,p+Vector3.UP*1.7)
	fix(node,"Gate")
	game.effects.halo(node,Vector3.ZERO,5,"ffcf6b")
	prop("finish",p,{"node":node})

# Where the stairs end: a rope that is not tied to a bell, and a door.
func rope(x,y,z):
	var p = O+Vector3(x,y,z)
	cord = own(func(): put("Rope",p))
	kit.add("line",p+Vector3.UP*.05,Vector3(2.4,3,2.4),look.glow,1)
	var node = kit.node(self,p+Vector3.UP*1.4)
	game.effects.halo(node,Vector3.ZERO,3.4,look.glow)
	prop("rope",p,{"node":node})

func way(x,y,z):
	var p = O+Vector3(x,y,z)
	put("Door",p,Vector3.ONE*1.1)
	put("DoorDye",p+Vector3(-.88,0,.02)*1.1+Basis(Vector3.UP,-1.2)*Vector3(.88,0,0)*1.1,Vector3.ONE*1.1,"3a2a34",-1.2)
	threshold = kit.part(self,"box",p+Vector3(0,1.6,-.07),Vector3.ONE,"f4e4c8",1)
	threshold.scale = Vector3(1.9,3.0,.03)
	block(p+Vector3(0,0,-.5),3.0,3.6,.6,"")
	prop("way",p+Vector3(0,0,1.0))

# Everybody you have been on the way here, with a hand each on the rope.
func gather(x,y,z):
	for el in 4:
		var one = preload("res://game/likeness.gd").new()
		add_child(one)
		one.setup(game,preload("res://game/secrets.gd").TINT[el],el)
		var a = [-2.3,-.8,.8,2.3][el]
		one.position = O+Vector3(x+sin(a)*1.9,y,z-cos(a)*1.9)
		one.rotation.y = -a
		one.want = .08
		prop("gathered",one.position,{"node":one})

# What all of it hung from. There is nothing in it now: look through.
func belfry(x,y,z):
	var p = O+Vector3(x,y,z)
	for s in [-1,1]:
		kit.beam("stone",p+Vector3(9.4*s,-3,-2.0),p+Vector3(6.4*s,19.5,0),1.5,look.rock)
		kit.beam("stone",p+Vector3(6.4*s,19.5,0),p+Vector3(0,21.2,0),1.3,look.rock)

func last_letter(x,y,z):
	var p = O+Vector3(x,y+1.0,z)
	var node = kit.node(self,p)
	fix(node,"Envelope")
	game.effects.halo(node,Vector3.ZERO,2.4,"f4ecd8")
	prop("last_letter",p,{"node":node})

# Whoever stayed behind in the corners you have passed.
func kin(who,x,y,z,yaw):
	var one = preload("res://game/likeness.gd").new()
	add_child(one)
	one.setup(game,saga.company.TINT[who],saga.company.ARMS[who])
	one.position = O+Vector3(x,y,z)
	one.rotation.y = yaw
	one.want = .4
	prop("kin",one.position,{"node":one,"who":who})

# Reaching this ground settles a movement objective.
func flagpost(flag,x,y,z,r):
	prop("flagpost",O+Vector3(x,y,z),{"id":flag,"r":r})

func door(index,x,y,z,angle):
	var p = O+Vector3(x,y,z)
	var open = index<=saga.done
	var tint = ["8a5546","64827e","76794e","64728e","454062","c9c2c8","6e3035"][index]
	var facing = Basis(Vector3.UP,-angle)
	put("Door",p,Vector3.ONE,"",-angle)
	var ajar = .75 if open else 0.0
	var leaf = p+facing*(Vector3(-.88,0,.02)+Basis(Vector3.UP,-ajar)*Vector3(.88,0,0))
	put("DoorDye",leaf,Vector3.ONE,tint if open else "57525e",-angle-ajar)
	put("DoorKnob",leaf,Vector3.ONE,"",-angle-ajar)
	if open: kit.add("box",p+facing*Vector3(0,1.5,-.07),Vector3(1.74,2.8,.03),Color(saga.HORIZON[index]).lightened(.22).to_html(false),1,Vector3(0,-angle,0))
	# Each clock face shows the hour behind the door.
	var node = kit.node(self,p+Vector3.UP*3.72)
	node.rotation.y = -angle
	var hour = [6.0,12.0,3.5,5.0,11.98,1.0,11.999][index]
	for hand in [[hour/12.0,.2,.06],[fposmod(hour,1.0),.31,.04]]:
		var a = hand[0]*TAU
		kit.part(node,"box",Vector3(sin(a)*hand[1]*.5,cos(a)*hand[1]*.5,.17),Vector3(hand[2],hand[1],.03),"2a2632",0,Vector3(0,0,-a))
	if open: game.effects.halo(node,Vector3.DOWN*2.2,3.6,saga.HORIZON[index])
	for k in 5: put("Tile",p+facing*Vector3(.12*sin(k*2.3),.02,1.75+k*1.02),Vector3(1.25-.05*k,1,.86),look.path if k%2 else look.trim,-angle+.09*sin(k*3.1))
	prop("door",p,{"index":index})

func shop(x,y,z):
	var p = O+Vector3(x,y,z)
	block(p,2.6,1.0,1.0,"")
	put("Counter",p,Vector3.ONE,"",PI)
	prop("shop",p+Vector3(-.2,0,-1.1),{})

# Things to do again, pinned up by everybody who is sure they cannot be done.
func notices(x,y,z,angle):
	var p = O+Vector3(x,y,z)
	var front = Vector3(sin(angle),0,cos(angle))
	block(p,1.1,3.0,3.4,"")
	put("Board",p,Vector3.ONE,"",angle)
	var node = kit.node(self,p+front*.6+Vector3.UP*2.0)
	game.effects.halo(node,Vector3.ZERO,2.6,"ffd98a")
	prop("board",p+front*1.0,{"node":node})
	if not "met_board" in saga.bonds: goal("board",x+front.x,y+3.4,z+front.z,"Something has been cut into the wall","")

func lounge():
	tower()

func tower():
	put("Tower",O)
	block(O,1.5,3.2,1.5,"")
	var node = kit.node(self,O+Vector3.UP*4.1)
	fix(node,"TowerHead")
	prop("sign",O+Vector3.UP*4.1,{"node":node})
	# Four corners, and the bell in the inside they make. It keeps account of them.
	var figure = preload("res://game/simplex.gd").new()
	add_child(figure)
	figure.position = O+Vector3.UP*4.6
	figure.found = saga.corners
	figure.fifth = float(saga.corners==15)
	figure.build(3.1,.028)
	prop("figure",figure.position,{"node":figure})

func lectern(x,y,z):
	var p = O+Vector3(x,y,z)
	block(p,1.0,1.1,.8,"")
	put("Lectern",p)

func shelves(x,y,z):
	# Tall cases down both sides, books leaning every which way.
	for s in [-1,1]:
		for j in 3:
			var p = O+Vector3(x+5.45*s,y,z+3.0-j*3.0)
			block(p,.8,3.2,2.4,"")
			put("Shelf",p,Vector3.ONE,"",PI if s>0 else 0.0)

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
		if plat.shape=="disc" or plat.size.x>4 or plat.travel!=Vector3.ZERO or plat.orbit!=0 or plat.has("trick"): continue
		if props.any(func(q): return q.kind=="coin" and q.p.distance_to(plat.p)<2.2 or q.kind=="trace" and q.tiles.any(func(t): return t.plat==plat)): continue
		var p = plat.p-O
		coins(p.x-.55,p.y,p.z,p.x+.55,p.y,p.z,2)

func seal():
	trail()
	movers = plats.filter(func(q): return q.node!=null)
	crystals = props.filter(func(q): return q.kind in ["crystal","star"])
	for plat in plats.duplicate():
		if plat.shape=="disc" and plat.size.x>=4.3 and not plat.get("deck",false): decorate(plat)
	optional = true
	if saga.level>=0:
		for plat in plats.duplicate():
			if plat.shape=="disc" and plat.size.x>=4.3 and not plat.get("deck",false): jars_on(plat,arenas.any(func(a): return a.center==plat.p))
		label_one()
	for a in arenas:
		if not a.endless: Stages.new().dress(self,saga.level,a)
	optional = false
	scenery()
	if saga.level>=0:
		knell = preload("res://game/knell.gd").new()
		add_child(knell)
		knell.setup(self)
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
			if Map.flat(item.p-q).length()<(2.6 if item.kind in ["self","kin","shroom","letter","relic","rope"] else 1.7) and absf(item.p.y-q.y)<6: free = false
		for other in plats:
			if other!=plat and other.shape!="disc" and over(other,q,.9) and absf(other.p.y-q.y)<5: free = false
		# Nothing stands in the doorway of a detour.
		for spur in spurs:
			if spur.home!=plat: continue
			var way = Map.flat(spur.plats[0].p-plat.p)
			var along = clampf(Map.flat(q-plat.p).dot(way.normalized()),0,way.length())
			if Map.flat(q-plat.p).distance_to(way.normalized()*along)<1.7: free = false
		if not free: continue
		if rim:
			# Arena fighters need the floor, so its scenery floats beside it.
			kit.add(land+"IsleF",q-Vector3.UP*.12,Vector3(1.35,1.5,1.35),"ffffff",40,Vector3(0,j*1.7,0))
		else: block(q,.7,2.2,.7,"")
		var pick = (j*5+int(absf(plat.p.z)))%6
		kit.add(land+"Decor%d"%pick,q,Vector3.ONE*rnd(.95,1.15),"ffffff",40,Vector3(0,atan2(-d.x,-d.z)+rnd(-.3,.3),0))

var knell
var cord
var threshold
var deepest = -60.0

# How much of the hour is behind the hero, by distance alone.
func progress(): return clampf((game.player.position.z-O.z)/deepest,0,1) if absf(game.player.position.x-O.x)<45 else knell.near

func scenery():
	var low = 0.0
	var levels = []
	for plat in plats:
		if absf(plat.p.x-O.x)>45: continue
		low = minf(low,plat.p.z-O.z)
		if plat.shape=="disc": levels.append(plat)
	deepest = minf(low,-20.0)
	for i in int(-low/7.5)+6:
		var s = 1 if i%2 else -1
		var z = 14-i*7.5
		var near = levels[0]
		for plat in levels:
			if absf(plat.p.z-O.z-z)<absf(near.p.z-O.z-z): near = plat
		var p = Vector3(O.x+s*rnd(24,42),near.p.y+rnd(-9,9),O.z+z)
		var r = rnd(2.5,5.5)
		kit.add(land+"IsleF",p,Vector3(r,r*1.25,r)*1.25,"ffffff",40,Vector3(0,i*.9,0))
		kit.add(land+"Far%d"%(i%4),p,Vector3.ONE*r*.42,"ffffff",40,Vector3(0,-s*(1.05+rnd(-.2,.2)),0))
		for k in 2: kit.add(land+"Decor%d"%((i+k*3)%6),p+Vector3(cos(i+k*2.4),0,sin(i+k*2.4))*r*.95,Vector3.ONE*rnd(1.0,1.4),"ffffff",40,Vector3(0,i+k,0))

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
			put("Tile",p+Vector3.UP*.01,Vector3(CELL-.04,1,CELL-.04),look.path if (i+j)%2 else look.stones[1])
			match c:
				"#":
					item.walls[Vector2i(i,j)] = true
					block(p,CELL-.1,.8,CELL-.1,"")
					put("WallDye",p,Vector3(CELL-.1,1,CELL-.1),Color(look.stones[0]).lightened(.25).to_html(false))
				"x":
					item.plates.append(Vector2i(i,j))
					put("Plate",p+Vector3.UP*.03,Vector3(1.05,1,1.05))
				"B":
					var plat = block(p,1.35,1.2,1.35,"")
					plat.node = own(func(): put("Trunk",Vector3.DOWN*1.2))
					plat.node.position = plat.p
					item.blocks.append({"plat":plat,"cell":Vector2i(i,j),"start":Vector2i(i,j)})
	var bell = origin+Vector3(-1.05,0,n-1)*CELL
	item.reset = bell
	put("BellPost",bell,Vector3.ONE*.8)
	put("BellDye",bell+Vector3.UP*1.12,Vector3.ONE*.72,"ffb37a")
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
		fix(node,"BellPost")
		var bell = kit.node(node,Vector3.UP*1.9)
		fix(bell,"BellDye",Vector3.DOWN*.52,1.0,Map.COLORS[el])
		var lit = kit.part(bell,"PropBellDye",Vector3.DOWN*.52,Vector3.ONE*1.06,Map.COLORS[el],1)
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
		saga.note("They ring in an order. Watch",3.0)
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
		saga.earn(item.id,"The bells have it back")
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
			var lamp = kit.part(self,"PropLit",plat.p+Vector3.UP*.02,Vector3.ONE,"ffffff",40)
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
			put("Stand",p)
			if c=="S":
				item.source = cell
				put("Projector",p)
			elif c=="R":
				item.cells[cell] = {"type":"R"}
				item.receiver = kit.part(self,"DuskOpal",p+Vector3.UP*1.25,Vector3.ONE*.95,"6a5a8a")
			else:
				var node = kit.node(self,p+Vector3.UP*1.2)
				fix(node,"Mirror",Vector3.UP*.12,.78)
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
	if game.dash<=0:
		var go = Map.flat(game.speed)
		var tipped = null
		for item in jars:
			var d = Map.flat(q-item.p)
			var near = JAR*item.size+.24
			if d.length_squared()>=near*near or feet>=item.foot.y+.7 or feet<=item.foot.y-1.0: continue
			var out = d.normalized() if d.length()>.01 else Vector3.BACK
			q += out*(near-d.length())
			if go.length()<1.5 or go.normalized().dot(out)>-.45: continue
			# Straight at it is round it. In a corner it goes over instead:
			# nobody is ever held up by crockery.
			var side = out.cross(Vector3.UP)
			q += side*(1.0 if go.dot(side)>=0 else -1.0)*go.length()*.6/60.0
			item.lean = item.get("lean",0.0)+1/60.0
			if item.lean>.42: tipped = item
		if tipped: smash(tipped,go.normalized())
	return q

func tick(dt):
	dt *= saga.flow()
	clock += dt
	tricks.tick(dt)
	for plat in movers: move_plat(plat,dt)
	for item in props:
		if item.on: tick_prop(item,dt)
	mind_the_jars(dt)
	if knell: knell.tick(dt)
	tick_lulls(dt)
	for shot in game.battle.shots:
		if shot.left>0:
			for item in jars:
				if (item.p-shot.node.position).length_squared()>.36: continue
				smash(item,shot.direction)
				break
		if shot.enemy or shot.left<=0: continue
		guide(shot,dt)
		if saga.arena and not shot.enemy: saga.spills.touch(shot.node.position,.1,shot.element,shot.direction)
		if struck(shot.node.position,.55,shot.element,shot.direction,crystals): shot.left = 0
	if storm: tick_storm(dt)

# Bolts bend towards a sleeping crystal of their own element.
func guide(shot,dt):
	if is_instance_valid(shot.target): return
	for item in crystals:
		if item.lit or item.get("el",shot.element)!=shot.element: continue
		var gap = item.p-shot.node.position
		if gap.length()<8 and Map.flat(gap).normalized().dot(Map.flat(shot.direction).normalized())>.72:
			shot.direction = shot.direction.lerp(gap.normalized(),1-exp(-dt*16)).normalized()
			return

func hour_key(): return "hub" if saga.level<0 else str(saga.level)

# A step is laid with one flag, or with several side by side.
func tiles_of(plat):
	var w = plat.size.x*2
	var d = plat.size.y*2
	var nx = maxi(1,roundi(w/3.6))
	var nz = maxi(1,roundi(d/3.6))
	var out = []
	for i in nx:
		for j in nz:
			var spot = Node3D.new()
			add_child(spot)
			spot.position = plat.p+Vector3((i+.5)/nx*w-w*.5,0,(j+.5)/nz*d-d*.5)
			spot.queue_free()
			out.append([spot,minf(w/nx,d/nz)/3.2])
	return out

# Given way underfoot: it goes in pieces, with whatever dust was holding it.
func come_apart(plat):
	if game.flair==null or not game.flair.wreck.fits("slab_"+hour_key()): return false
	for q in tiles_of(plat):
		game.flair.wreck.fall_apart("slab_"+hour_key(),{"root":q[0],"body":q[0]},1.0,Vector3.ZERO,plat.p-Vector3.UP*3.0,{"scale":q[1],"life":2.2,"force":.32,"glow":.22})
	game.flair.puff(plat.p,7,2.6,"d8ccd0",.55)
	game.sound.cue_at("crack",plat.p,.75,-7)
	return true

func move_plat(plat,dt):
	var before = plat.p
	if plat.has("trick"):
		if plat.trick=="pan": before = plat.node.position
		tricks.move(plat,dt)
		plat.shift = plat.p-before+plat.get("flow",Vector3.ZERO)*dt
		return
	if plat.get("ruin",0.0)>0:
		# Taken by whatever is chasing. It comes back if the chase starts again.
		plat.ruin += dt
		plat.on = false
		plat.shift = Vector3.ZERO
		plat.node.position = plat.p-Vector3.UP*7*plat.ruin*plat.ruin
		plat.node.rotation = Vector3(.7,.2,.9*(1 if int(plat.p.z)%2 else -1))*plat.ruin
		plat.node.visible = plat.ruin<1.8
		return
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
		if saga.bears(plat) and plat.wear==0: 
			plat.wear = .01
			game.sound.cue_at("cobble",plat.p,.8,-6)
		if plat.wear>0:
			plat.wear += dt
			var fall = maxf(0,plat.wear-.95)
			plat.on = plat.wear<.95
			if not plat.on and not plat.get("fell",false):
				plat.fell = true
				plat.whole = not come_apart(plat)
			if plat.wear>3.0 and plat.fell and not plat.get("back",false):
				plat.back = true
				for q in tiles_of(plat): game.flair.wreck.gather("slab_"+hour_key(),{"body":q[0]},.6,plat.node,{"scale":q[1]})
				game.sound.cue_at("rise",plat.p,.9,-14)
			plat.node.position = plat.p-Vector3.UP*fall*fall*11+Vector3(sin(clock*55),0,cos(clock*47))*(.035 if plat.on else 0.0)
			plat.node.visible = plat.on or plat.get("whole",true) and plat.wear<2.2
			if plat.wear>3.6:
				plat.wear = 0
				plat.fell = false
				plat.back = false
				if game.flair: game.flair.wreck.settle(plat.node)
				plat.on = true
				plat.node.position = plat.p
				plat.node.visible = true
				plat.node.reset_physics_interpolation()
	elif plat.get("drawn",false):
		# Blank paper: the way ahead is only drawn as you come to it.
		var near = saga.duo.nearest(plat.p)<13.5
		plat.ink = move_toward(plat.get("ink",0.0),1.0 if near else 0.0,dt*3.2)
		plat.node.visible = plat.ink>.01
		plat.node.position = plat.p-Vector3.UP*(1-smoothstep(0,1,plat.ink))*1.6
		plat.node.scale = Vector3.ONE*maxf(.01,smoothstep(0,1,plat.ink))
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
	if not near and item.kind in ["coin","letter"]: return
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
		"watch":
			item.node.rotation.y = clock*2.2
			item.node.position.y = item.p.y+.2+.13*sin(clock*2.2)
			if (item.p-(hero+Vector3.UP*.8)).length()<1.3: saga.outing.wound(item)
		"letter":
			item.node.rotation.y = clock*1.2
			item.node.position.y = item.p.y+.13*sin(clock*2.2)
			if (item.p-(hero+Vector3.UP*.8)).length()<1.15:
				item.on = false
				item.node.queue_free()
				saga.find_letter(item.index,item.p)
		"weapon":
			if saga.armed(item.el):
				item.on = false
				item.node.queue_free()
				return
			item.node.rotation.y = clock*1.1
			item.node.rotation.z = .16
			item.node.position.y = item.p.y+1.45+.12*sin(clock*2)
			if near and int(clock*9)!=int((clock-dt)*9): game.battle.mote(item.p+Vector3(randf_range(-.8,.8),.9,randf_range(-.8,.8)),Map.COLORS[item.el],Vector3.UP*1.8,.12,.8)
			if Map.flat(gap).length()<1.7 and absf(gap.y)<1.6 and game.mode=="play":
				item.on = false
				item.node.queue_free()
				saga.take_weapon(item)
		"gap":
			item.node.position.y = item.p.y+1.35+.07*sin(clock*1.1)
		"keep":
			item.node.rotation.y = clock*1.4
			item.node.position.y = item.p.y+1.7+.12*sin(clock*2.2)
			if Map.flat(gap).length()<1.6 and absf(gap.y)<1.6 and game.mode=="play":
				item.on = false
				item.node.queue_free()
				saga.find_keep(item)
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
			item.node.visible = item.need=="" or saga.has(item.need)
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
				item.flame.scale = Vector3.ONE*1.05*(.45+.55*clampf(item.time/item.limit,0,1))
				if item.time<=0:
					item.lit = false
					game.sound.cue_at("shift",item.p,.7,-8)
		"star": tricks.burn(item,dt)
		"slider":
			for b in item.blocks:
				if not b.has("goal"): continue
				b.plat.p = b.plat.p.move_toward(b.goal,dt*13)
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
			elif item.state=="listen" and saga.duo.nearest(item.p)>9: item.state = "idle"
		"trace":
			if saga.has(item.id): return
			var here = null
			var mine = "here" if saga.duo.side==0 else "here_two"
			for tile in item.tiles:
				if saga.stand==tile.plat and saga.grounded(): here = tile
			if here==null:
				if saga.grounded(): item[mine] = null
				return
			if here==item.get(mine): return
			item[mine] = here
			# With two, only your own steps can be taken twice, and only by player one.
			if here.lit and (saga.duo.side==1 or here.get("by",0)==1): return
			here.by = saga.duo.side
			if here.lit:
				for tile in item.tiles: tile.lit = false
				game.sound.cue("warn",.9,-12)
				game.shout("Each tile only once. Begin again.",1.8)
			here.lit = true
			var done = 0
			for tile in item.tiles:
				tile.lamp.visible = tile.lit
				done += int(tile.lit)
			game.sound.cue("seed",.8+.06*done,-9)
			if done==item.tiles.size(): saga.earn(item.id,"Every tile is lit")
		"figure": item.node.tick(dt)
		"last_letter":
			item.node.rotation.y = clock*.7
			item.node.position.y = item.p.y+.1*sin(clock*1.6)
		"bird": item.node.rotation = Vector3(.06*sin(clock*1.7),.35*sin(clock*.6),.08*sin(clock*2.3))
		"flagpost":
			if not saga.has(item.id) and saga.grounded() and Map.flat(gap).length()<item.r and absf(gap.y)<1: saga.earn(item.id)
		"turner": item.node.rotate(item.axis,dt*item.rate)
		"sign": item.node.rotation.y = clock*.18
		"finish":
			item.node.scale = Vector3.ONE*(1+.05*sin(clock*3))

# Something elemental or sharp touched the scenery at p.
func struck(p,radius,el,dir,among=props):
	var shot = is_same(among,crystals)
	var used = false
	for item in among:
		if not item.on: continue
		match item.kind:
			"urn":
				if Map.flat(item.p-p).length()<radius+JAR+.12 and absf(item.p.y-p.y)<(1.0 if shot else 1.9):
					smash(item,dir)
					used = used or not shot
			"crate":
				if not shot and Map.flat(item.p-p).length()<radius+.75 and absf(item.p.y-p.y)<1.9:
					item.on = false
					item.plat.on = false
					if game.flair: game.flair.wreck.fall_apart("crate",{"root":item.node,"body":item.node},1.0,Map.flat(dir)*3.0,item.p-Vector3.UP*.55,{"life":1.7,"shift":Vector3.DOWN*1.05,"wash":washed()})
					item.node.queue_free()
					item.plat.node = null
					game.burst(item.p,"e8a75a",16,3)
					game.sound.cue_at("timber",item.p,1.1,-2)
					saga.pay(3,item.p)
					saga.smashed(item.tag)
					used = true
			"star":
				# Any blow will do, and another one tops it up.
				if Map.flat(item.p-p).length()<radius+.6 and absf(item.p.y-p.y)<(1.1 if shot else 2.6):
					if item.time<item.limit-.4: tricks.kindle(item)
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
					if all: saga.earn(item.group,"The crystals answer")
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
	if hero.x-O.x>45: return
	if storm_time<=0 and hero.z-O.z<storm[0] and hero.z-O.z>storm[1] and saga.stand and not saga.stand.get("deck",false) and not saga.rushing():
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
			s.bolt = Bolt.strike(self,s.p,game.camera.position)
			if game.flair:
				game.flair.flash(s.p+Vector3.UP*1.4,"dfe6ff",3.4,.22)
				game.flair.wave(s.p,"f2f0ff",1.7,.34)
				game.flair.crack(s.p,"2a2646",.8)
			game.sound.cue_at("downbeat",s.p,1.4,-2)
			game.burst(s.p+Vector3.UP*.3,"fff6a0",20,4)
			saga.duo.all(func():
				var at = game.player.position
				if Map.flat(at-s.p).length()<1.45 and absf(at.y+game.spirit.position.y-s.p.y)<2.4: game.hurt_player())
		if s.bolt: s.bolt.material_override.set_shader_parameter("age",clampf((s.age-.95)/.26,0,1))
		if s.age>1.21:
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
			"stone": text = "Read"
			"last_letter": text = "Open it"
			"kin": text = "" if saga.company.now()==item.who else "Have this one answer the bell"
			"rope": text = "" if saga.outing else "Take the rope"
			"way": text = "" if saga.outing else "Walk on"
			"relic","grave","bird": text = "" if saga.outing else saga.secrets.label(item)
			"mount": text = item.text
			"tube": text = "Climb in" if item.need=="" or saga.has(item.need) else ""
			"slider":
				p = item.reset
				if not saga.has(item.id): text = "Reset the blocks"
			"finish": text = "Step through"
			"gap": text = "Step between the minutes" if item.way=="in" else "Step back into the hour"
			"shop": text = "See what is laid out"
			"board": text = "Read the tallies"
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
