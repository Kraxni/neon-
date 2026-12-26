extends Node3D
## Effects that have a body: walls of fire, waves, a wind that turns, cuts that
## leave the blade, and the roots the scythe calls up. All of them come from a
## small set of nodes that is used again and again.
const Map = preload("res://game/chart.gd")
enum {BLAZE,SURGE,FUNNEL,JET,SICKLE,CREST,TAIL}
const ROOM = 26
const ROOTS = 44
const ROOTED = 1.05
var game
var free = []
var live = []
var thorns = []
var shapes = {}
var coat

func setup(world):
	game = world
	shapes = {"wall":wall_mesh(48,5),"crest":crest_mesh(),"sickle":sickle_mesh(),"jet":wall_mesh(14,5),"dart":wall_mesh(22,18)}
	coat = ShaderMaterial.new()
	coat.shader = preload("res://art/sheet.gdshader")
	for i in ROOM:
		var n = MeshInstance3D.new()
		n.material_override = coat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		n.extra_cull_margin = 2
		n.visible = false
		add_child(n)
		free.append(n)

func grid(wide,high,place):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in high+1:
		for x in wide+1:
			var u = float(x)/wide
			var v = float(y)/high
			st.set_uv(Vector2(u,v))
			st.add_vertex(place.call(u,v))
	for y in high:
		for x in wide:
			var a = y*(wide+1)+x
			for k in [a,a+1,a+wide+1,a+1,a+wide+2,a+wide+1]: st.add_index(k)
	return st.commit()

func wall_mesh(wide,high): return grid(wide,high,func(u,v): return Vector3(sin(u*TAU),v,cos(u*TAU)))

# A wave seen from the front: it climbs, leans and curls over, lower at the ends.
func crest_mesh():
	return grid(20,9,func(u,v):
		var x = u*2-1
		var tall = 1.0-.45*x*x
		var a = v*2.35
		return Vector3(x*1.15,tall*(sin(minf(a,PI*.5))*.86-maxf(0,a-PI*.5)*.22),(-.55*(1-v)*(1-v)+.62*maxf(0,v-.45)*1.6)*tall-.42*x*x))

func sickle_mesh():
	return grid(30,3,func(u,v):
		var a = lerpf(-1.25,1.25,u)
		return Vector3(sin(a),0,cos(a))*lerpf(.42,1.0,v))

func reset():
	for e in live: retire(e)
	live.clear()
	for t in thorns: t.node.queue_free()
	thorns.clear()

func retire(e):
	e.node.visible = false
	free.append(e.node)

# opts: grow (last size over first), push (velocity), wait, el, turn (radians a second)
func show_sheet(kind,at,basis_,life,tint,opts={}):
	if free.is_empty() or game.low and live.size()>12: return
	var n = free.pop_back()
	n.mesh = shapes[["wall","wall","wall","jet","sickle","crest"][kind]]
	n.visible = false
	var c = Color(tint)
	if kind==SICKLE: c.a = opts.get("el",0)/8.0
	n.set_instance_shader_parameter("tint",c)
	live.append({"node":n,"kind":kind,"at":at,"basis":basis_,"age":-opts.get("wait",0.0),"life":life,"grow":opts.get("grow",Vector3.ONE),"push":opts.get("push",Vector3.ZERO),"turn":opts.get("turn",0.0),"seed":randf()})

func facing(dir): return Basis(Vector3.UP,atan2(dir.x,dir.z))

func blaze(at,radius,high,life=.5,opts={}): show_sheet(BLAZE,at,Basis.from_scale(Vector3(radius,high,radius)),life,"ff7a2e",opts)
func surge(at,radius,high,life=.55,opts={}): show_sheet(SURGE,at,Basis.from_scale(Vector3(radius,high,radius)),life,game.flair.HOT[1],opts)
func funnel(at,radius,high,life=.8,opts={}): show_sheet(FUNNEL,at,Basis.from_scale(Vector3(radius,high,radius)),life,game.flair.HOT[3],opts)
func jet(at,radius,high,life=.45,opts={}): show_sheet(JET,at,Basis(Vector3.UP,randf()*TAU).scaled_local(Vector3(radius,high,radius)),life,"ff7a2e",opts)
func crest(at,dir,wide,high,life=.5,opts={}): show_sheet(CREST,at,facing(dir).scaled_local(Vector3(wide,high,high)),life,game.flair.HOT[1],opts)

# A cut in the air by itself. Roll turns it about the way it faces.
func sickle(at,dir,size,roll,el,life=.26,opts={}):
	opts["el"] = el
	show_sheet(SICKLE,at,facing(dir)*Basis(Vector3.BACK,roll)*Basis.from_scale(Vector3.ONE*size),life,game.flair.PALE[el] if el==3 else game.flair.HOT[el],opts)

# The body of a shot: it stays on for as long as the shot flies.
func worn(parent,kind,shape,basis_,tint,el,age=0.0):
	var n = MeshInstance3D.new()
	n.mesh = shapes[shape]
	n.material_override = coat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.basis = basis_
	var c = Color(tint)
	c.a = el/8.0
	n.set_instance_shader_parameter("tint",c)
	n.set_instance_shader_parameter("what",Vector4(kind,age,randf(),1.0))
	parent.add_child(n)
	return n

# Lying along the flight, head first. "ahead" is where the head is.
func dart(parent,el,wide,long,tint,ahead):
	var n = worn(parent,TAIL,"dart",Basis(Vector3.RIGHT,-PI/2).scaled_local(Vector3(wide,long,wide)),tint,el)
	n.position.z = ahead
	return n

func thorn(parent,basis_,p,size):
	var n = MeshInstance3D.new()
	n.mesh = game.kit.meshes["RootC"]
	n.material_override = preload("res://game/saga_cast.gd").skin()
	n.transform = Transform3D(basis_*Basis(Vector3.RIGHT,PI/2)*Basis.from_scale(size),p)
	parent.add_child(n)

func shot(parent,el,s):
	match el:
		4: worn(parent,TAIL,"dart",Basis(Vector3.RIGHT,-PI/2).scaled_local(Vector3(s*.25,s*4.4,s*.25)),"c81e34",4)
		0:
			dart(parent,0,s*.70,s*4.9,"ff7a2e",s*.80)
			dart(parent,0,s*.36,s*2.3,"ff7a2e",s*.62)
		1:
			dart(parent,1,s*.66,s*5.4,game.flair.HOT[1],s*.85)
			dart(parent,1,s*.36,s*3.0,game.flair.HOT[1],s*.70)
		2:
			dart(parent,2,s*.30,s*4.2,game.flair.HOT[2],s*.15)
			# One long thorn with two more wound round it.
			thorn(parent,Basis.IDENTITY,Vector3.FORWARD*s*.75,Vector3(.95,1.55,.95)*s*1.5)
			for k in 2: thorn(parent,Basis(Vector3.BACK,PI*k+.6)*Basis(Vector3.UP,.16),Vector3(0,.12*(1-2*k),-1.0)*s,Vector3(.70,1.0,.70)*s*1.5)
		3: for k in 2: worn(parent,SICKLE,"sickle",Basis(Vector3.BACK,PI*k)*Basis(Vector3.RIGHT,.12)*Basis.from_scale(Vector3.ONE*s*2.5),game.flair.PALE[3],3,.12)

# What the last throw of three has over the other two.
func crown(parent,el,s):
	match el:
		0: for k in 3:
			var turn = Vector3.UP.rotated(Vector3.BACK,TAU*k/3)
			dart(parent,0,s*.24,s*2.9,"ff7a2e",-s*.1).position += turn*s*.62
		1: for k in 3:
			var turn = Vector3.UP.rotated(Vector3.BACK,TAU*k/3)
			dart(parent,1,s*.22,s*3.9,game.flair.HOT[1],s*.2).position += turn*s*.66
		2: for k in 4: thorn(parent,Basis(Vector3.BACK,TAU*k/4)*Basis(Vector3.RIGHT,.34),(Vector3.UP*.30).rotated(Vector3.BACK,TAU*k/4)*s+Vector3.FORWARD*s*.9,Vector3(.60,.85,.60)*s*1.5)
		3: for k in 2: worn(parent,SICKLE,"sickle",Basis(Vector3.BACK,PI*k+PI*.5)*Basis(Vector3.RIGHT,.12)*Basis.from_scale(Vector3.ONE*s*2.3),game.flair.HOT[3],3,.12)

# --- Roots --------------------------------------------------------------------

# Where the floor is under a point near the hero, or null when there is none.
func floor_under(p):
	var saga = game.saga
	if not saga.active: return Map.on_land(game.island_index,Vector3(p.x,0,p.z)) if game.get("island_index")!=null else p
	if saga.arena: return Vector3(p.x,saga.arena.center.y,p.z) if Map.flat(p-saga.arena.center).length()<saga.arena.radius else null
	var plat = saga.world.footing(p,game.player.position.y+.3)
	return Vector3(p.x,plat.p.y,p.z) if plat and plat.p.y>game.player.position.y-1.4 else null

func root(p,size,wait=0.0,lean=Vector3.ZERO,stay=ROOTED):
	var at = floor_under(p)
	if at==null or not game.kit.meshes.has("RootA"): return false
	if thorns.size()>=(20 if game.low else ROOTS): thorns.pop_front().node.queue_free()
	var n = MeshInstance3D.new()
	n.mesh = game.kit.meshes[["RootA","RootB","RootC"][randi()%3]]
	n.material_override = preload("res://game/saga_cast.gd").skin()
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	n.visible = false
	add_child(n)
	var up = (Vector3.UP+lean).normalized()
	thorns.append({"node":n,"at":at,"basis":Basis(Quaternion(Vector3.UP,up))*Basis(Vector3.UP,randf()*TAU),"size":size,"age":-wait,"stay":stay,"out":false})
	return true

func tick(dt):
	for i in range(live.size()-1,-1,-1):
		var e = live[i]
		e.age += dt
		if e.age<0: continue
		var t = e.age/e.life
		if t>=1:
			retire(e)
			live.remove_at(i)
			continue
		e.at += e.push*dt
		var k = Vector3.ONE.lerp(e.grow,1.0-(1.0-t)*(1.0-t))
		e.node.transform = Transform3D(Basis(Vector3.UP,e.turn*e.age)*e.basis.scaled_local(k),e.at)
		e.node.set_instance_shader_parameter("what",Vector4(e.kind,t,e.seed,1.0))
		e.node.visible = true
	for i in range(thorns.size()-1,-1,-1):
		var r = thorns[i]
		r.age += dt
		if r.age<0: continue
		if not r.out:
			r.out = true
			r.node.visible = true
			game.flair.puff(r.at,2,1.5,"8a7a5c",.26*r.size)
			game.flair.sparks(r.at+Vector3.UP*.15,Vector3.UP,3,"3c2f24",6.5*r.size**.5,.8,.05)
		var up = 1.0
		if r.age<.13: up = ease(r.age/.13,.35)*1.14
		elif r.age<.24: up = lerpf(1.14,1.0,(r.age-.13)/.11)
		var over = clampf((r.age-r.stay)/.42,0,1)
		if over>=1:
			r.node.queue_free()
			thorns.remove_at(i)
			continue
		# It dries, thins and goes back where it came from.
		var wide = (1.0-over*over)*lerpf(.55,1.0,minf(1,r.age/.16))
		r.node.transform = Transform3D(r.basis.scaled_local(Vector3(wide,up*(1.0-over*.55),wide)*r.size),r.at-Vector3.UP*over*.5*r.size)
