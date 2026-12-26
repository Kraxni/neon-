extends Node3D
## What is left of somebody whose time has run out: the dial first, then a robe
## with nobody in it, then whatever the hands were holding. tools/blender/broken.py
## cuts every figure into pieces with the light still showing in the breaks; the
## engine's own physics lets them fall.
const Map = preload("res://game/chart.gd")
const Cast = preload("res://game/saga_cast.gd")
const DIR = "res://art/story/broken/%s.glb"
# No more than this many pieces lie about at once: the oldest go first.
const ROOM = 84
const ROOM_LOW = 26
# Nothing that lies on the floor may be taken for something to look out for.
const LIE = 2.1
const LINGER = 4.2
const SINK = .7
# How bright the breaks are when they are new.
const HOT = 4.6
const FLOOR = 1<<19
# Directions a piece is felt from to find a simple shape for it.
const FEELERS = 26
static var shelf = {}
var game
var pieces = []
var stages = []
var ticked = false
var clinks = 0.0
var kicked = 0.0
var returning = []
var rng = RandomNumberGenerator.new()

func setup(world):
	game = world
	rng.seed = 7

# Every piece of a figure: which joint it hung from, where, its surface and a plain hull.
static func cut(shape):
	if shelf.has(shape): return shelf[shape]
	shelf[shape] = null
	if not ResourceLoader.exists(DIR%shape): return null
	var root = load(DIR%shape).instantiate()
	var out = []
	for n in root.find_children("*","MeshInstance3D",true,false):
		var made = n.mesh.surface_get_arrays(0)
		var verts = made[Mesh.ARRAY_VERTEX]
		# A flame or an eye has light of its own, and needs none from the break.
		var lit = 0
		if made[Mesh.ARRAY_COLOR]:
			for c in made[Mesh.ARRAY_COLOR]: lit += int(c.a<.55)
		var box = n.mesh.get_aabb()
		var name_ = String(n.name)
		out.append({"joint":name_.substr(0,name_.rfind("__")),"at":n.position,"mesh":n.mesh,"hull":hull(verts),"size":box.size.length(),"own":lit>verts.size()*.45,"solids":{}})
	root.free()
	# Whatever is lightest is let go first when the room is full.
	out.sort_custom(func(a,b): return a.size>b.size)
	shelf[shape] = out
	return out

static func hull(verts):
	var points = PackedVector3Array()
	for i in FEELERS:
		var y = 1-2*(i+.5)/FEELERS
		var r = sqrt(1-y*y)
		var way = Vector3(cos(i*2.39996)*r,y,sin(i*2.39996)*r)
		var best = verts[0]
		var far = -INF
		for v in verts:
			var d = v.dot(way)
			if d>far:
				far = d
				best = v
		if not points.has(best): points.append(best)
	return points

static func fits(shape): return cut(shape)!=null

# The same piece falls many times over, and is only ever worked out once.
static func solid(part,scale_):
	if not part.solids.has(scale_):
		var shape_ = ConvexPolygonShape3D.new()
		var points = PackedVector3Array()
		for p in part.hull: points.append(p*scale_)
		shape_.points = points
		part.solids[scale_] = shape_
	return part.solids[scale_]

static var stuffs = {}
static func matter(bounce):
	if not stuffs.has(bounce):
		stuffs[bounce] = PhysicsMaterial.new()
		stuffs[bounce].bounce = bounce
		stuffs[bounce].friction = .85
	return stuffs[bounce]

# The figure lets go of itself. `joints` still hold the pose it had.
func fall_apart(shape,joints,size,push,where,opts={}):
	var parts = cut(shape)
	if parts==null: return false
	var room = ROOM_LOW if game.low else ROOM
	var most = mini(parts.size(),room if not game.low else room/2)
	while pieces.size()+most>room and pieces.size()>0: drop(0)
	var ground = stage(where)
	ground.users += most
	var heart = joints.body.global_position if joints.has("body") else where+Vector3.UP*size
	var life = opts.get("life",LIE)
	var eye = get_viewport().get_camera_3d() if is_inside_tree() else null
	var lens = Map.flat(eye.global_position-heart).normalized() if eye else Vector3.ZERO
	for i in most:
		var part = parts[i]
		var from = joints.get(part.joint)
		if from==null: from = joints.get("body")
		if from==null: continue
		var body = RigidBody3D.new()
		body.collision_layer = 0
		body.collision_mask = FLOOR
		body.gravity_scale = 1.7
		body.linear_damp = .15
		body.angular_damp = .9
		body.mass = clampf(part.size*part.size*2.0,.2,12.0)
		body.physics_material_override = matter(.34 if part.size<.6*1.2 else .16)
		var basis_ = from.global_basis
		var scale_ = basis_.get_scale().x*opts.get("scale",1.0)
		var bulk = CollisionShape3D.new()
		bulk.shape = solid(part,snappedf(scale_,.05))
		body.add_child(bulk)
		var skin = MeshInstance3D.new()
		skin.mesh = part.mesh
		skin.scale = Vector3.ONE*scale_
		skin.material_override = Cast.skin()
		skin.lod_bias = 2.0
		skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if part.size*scale_>.45 and not game.low else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if opts.has("wash"): skin.set_instance_shader_parameter("wash",opts.wash)
		var hot = 0.0 if opts.has("dark") else opts.get("glow",1.0)
		if part.own: hot = minf(hot,.24)
		skin.set_instance_shader_parameter("flash",.85*hot)
		skin.set_instance_shader_parameter("ember",HOT*hot)
		body.add_child(skin)
		add_child(body)
		if opts.has("around"):
			var a = TAU*(i+rng.randf())/most
			body.global_transform = Transform3D(Basis.from_euler(Vector3(rng.randf_range(-3,3),a,0)),opts.around+Vector3(cos(a)*opts.spread,.12,sin(a)*opts.spread)*Vector3(rng.randf_range(.5,1),1,rng.randf_range(.5,1)))
			heart = opts.around
		else: body.global_transform = Transform3D(basis_.orthonormalized(),from.global_transform*(part.at*opts.get("scale",1.0)+opts.get("shift",Vector3.ZERO)))
		body.reset_physics_interpolation()
		# Out from the heart, along with the blow, and never straight at the lens.
		var out = body.global_position-heart
		out.y *= .5
		out = out.normalized() if out.length()>.05 else Vector3(rng.randf_range(-1,1),.4,rng.randf_range(-1,1)).normalized()
		var light = clampf(1.25-part.size*scale_*.30,.45,1.25)
		var kick = opts.get("force",1.0)
		var speed = (out*rng.randf_range(1.6,3.4)+push*rng.randf_range(.55,1.0)+Vector3.UP*(rng.randf_range(1.8,4.4)+opts.get("up",0.0)))*light*kick
		var near = speed.dot(lens)
		if near>0: speed -= lens*near*.85
		body.linear_velocity = speed
		body.angular_velocity = Vector3(rng.randf_range(-1,1),rng.randf_range(-1,1),rng.randf_range(-1,1))*7.0*light+Vector3.UP.cross(push)*.6*light
		pieces.append({"body":body,"skin":skin,"scale":scale_,"age":0.0,"life":life+rng.randf_range(-.25,.35),"last":body.linear_velocity.y,"size":part.size*scale_,"stage":ground,"knocks":0 if hot else 1,"hot":hot})
	return true

# The other way round. What fell comes back up and finds where it was: here a
# broken step is only a step that has not been put back yet.
func gather(shape,joints,over,key,opts={}):
	var parts = cut(shape)
	if parts==null or game.low: return false
	var scale_ = opts.get("scale",1.0)
	var heart = joints.body.global_position
	for part in parts:
		var joint = joints.get(part.joint)
		if joint==null: joint = joints.body
		var skin = MeshInstance3D.new()
		skin.mesh = part.mesh
		skin.material_override = Cast.skin()
		skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if opts.has("ring") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		skin.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		if opts.has("wash"): skin.set_instance_shader_parameter("wash",opts.wash)
		add_child(skin)
		var r = {"skin":skin,"joint":joint,"at":part.at*scale_,"scale":scale_,"key":key,"heart":heart,"swirl":0.0,"glow":.22,
			"age":-rng.randf_range(0,over*.35),"over":over*.65,"turn":Quaternion(Basis.from_euler(Vector3(rng.randf_range(-3,3),rng.randf_range(-3,3),rng.randf_range(-3,3))))}
		aim_home(r)
		if opts.has("ring"):
			# Lying about on the floor, as if it had been beaten here before.
			var a = rng.randf()*TAU
			var out = opts.ring*rng.randf_range(.7,1.35)
			r.from = Vector3(heart.x+sin(a)*out,opts.floor+.12+part.size*.10,heart.z+cos(a)*out)
			r.swirl = rng.randf_range(1.2,2.3)
			r.glow = .32
		else: r.from = r.home.origin+Vector3(rng.randf_range(-1.6,1.6),rng.randf_range(-5.5,-2.5),rng.randf_range(-1.6,1.6))
		returning.append(r)
		carry(r)
	return true

# Home is wherever that part of the body is by now.
func aim_home(r):
	if is_instance_valid(r.joint) and r.joint.is_inside_tree(): r.home = Transform3D(r.joint.global_basis*Basis.from_scale(Vector3.ONE*r.scale),r.joint.global_transform*r.at)

func carry(r):
	aim_home(r)
	var t = clampf(r.age/r.over,0,1)
	# Slow to leave, quick at the end, the way a fall looks backwards.
	var e = t*t*(1.6-.6*t)
	var from = r.heart+(r.from-r.heart).rotated(Vector3.UP,r.swirl*e)
	var size = r.home.basis.get_scale()
	var turn = r.turn.slerp(r.home.basis.orthonormalized().get_rotation_quaternion(),e)
	r.skin.global_transform = Transform3D(Basis(turn)*Basis.from_scale(size),from.lerp(r.home.origin,e))
	r.skin.set_instance_shader_parameter("ember",HOT*r.glow*t*(1-t)*4)

# Whole again: the real thing takes the place of its pieces.
func settle(key):
	for i in range(returning.size()-1,-1,-1):
		if not is_same(returning[i].key,key): continue
		returning[i].skin.queue_free()
		returning.remove_at(i)

# A few stones out of the floor, for a blow that deserves them.
func kick(p,size=1.0):
	if game.low or kicked>0 or not game.saga.active: return
	kicked = .15
	var spot = {"root":self,"body":self}
	fall_apart("rubble",spot,1.0,Vector3.ZERO,p,{"life":.75,"force":1.0+.25*size,"scale":clampf(.55+.26*size,.6,1.1),"around":p,"spread":.5+.5*size,"wash":game.saga.world.washed()*1.7,"up":1.1,"dark":true})

# The floor under a fight, as the engine's physics sees it: only the decks close by.
func stage(where):
	for s in stages:
		if s.at.distance_to(where)<5.0:
			s.age = 0.0
			return s
	var body = StaticBody3D.new()
	body.collision_layer = FLOOR
	body.collision_mask = 0
	add_child(body)
	body.global_position = where
	var out = {"body":body,"at":where,"users":0,"age":0.0}
	var decks = []
	if game.saga.active and game.saga.world:
		for plat in game.saga.world.plats:
			if not plat.on or absf(plat.p.y-where.y)>9.0: continue
			if Map.flat(plat.p-where).length()>12.0+maxf(plat.size.x,plat.size.y): continue
			decks.append(plat)
	for plat in decks:
		var node = CollisionShape3D.new()
		if plat.shape=="disc":
			node.shape = CylinderShape3D.new()
			node.shape.radius = plat.size.x
			node.shape.height = 2.0
		else:
			node.shape = BoxShape3D.new()
			node.shape.size = Vector3(plat.size.x*2,2.0,plat.size.y*2)
		body.add_child(node)
		node.global_position = plat.p-Vector3.UP*1.0
	if decks.is_empty():
		var node = CollisionShape3D.new()
		node.shape = BoxShape3D.new()
		node.shape.size = Vector3(40,2,40)
		body.add_child(node)
		node.global_position = where-Vector3.UP*1.0
	stages.append(out)
	return out

func drop(i):
	var e = pieces[i]
	e.stage.users -= 1
	e.body.queue_free()
	pieces.remove_at(i)

func sweep():
	while pieces.size()>0: drop(0)
	for s in stages: s.body.queue_free()
	stages.clear()
	for r in returning: r.skin.queue_free()
	returning.clear()

func tick(dt):
	ticked = true
	clinks = maxf(0,clinks-dt)
	kicked = maxf(0,kicked-dt)
	for i in range(returning.size()-1,-1,-1):
		var r = returning[i]
		r.age += dt
		if is_instance_valid(r.key) and r.age<9: carry(r)
		else:
			r.skin.queue_free()
			returning.remove_at(i)
	for i in range(pieces.size()-1,-1,-1):
		var e = pieces[i]
		e.age += dt
		var body = e.body
		# Light goes out of the breaks first.
		if e.age<1.4 and e.hot>0:
			e.skin.set_instance_shader_parameter("flash",.85*e.hot*maxf(0,1-e.age/.10))
			e.skin.set_instance_shader_parameter("ember",HOT*e.hot*(1-smoothstep(.15,1.35,e.age)))
		var v = body.linear_velocity.y
		if e.last<-2.6 and v>-.6 and e.knocks<2:
			e.knocks += 1
			land(e,-e.last)
		e.last = v
		var going = (e.age-e.life)/SINK
		if going>=1 or body.global_position.y<e.stage.at.y-14:
			drop(i)
			continue
		# Ash, not litter: it is gone before it is in anybody's way.
		if going>0:
			body.freeze = true
			e.skin.scale = Vector3.ONE*e.scale*maxf(.001,1-smoothstep(0,1,going))
			if game.flair and rng.randf()<dt*7.0: game.flair.add(game.flair.PUFF,body.global_position,"cfc6d6",.16*e.size,.5,Vector3.UP*.5,1.6,1)
	for i in range(stages.size()-1,-1,-1):
		var s = stages[i]
		s.age += dt
		if s.users>0 or s.age<1.0: continue
		s.body.queue_free()
		stages.remove_at(i)

func land(e,speed):
	var p = e.body.global_position
	if game.flair and e.size>.4: game.flair.puff(p-Vector3.UP*.1,2,1.0,"d9d0dc",.16+.1*e.size)
	if clinks>0: return
	clinks = .07
	game.sound.cue_at("block",p,rng.randf_range(1.5,2.1)-minf(.7,e.size*.4),-26+minf(8,speed))

# The world holds its breath now and then: when a blow lands, behind a menu, in
# a picture. Whatever is in the air holds still with it.
func _physics_process(_dt):
	if pieces.is_empty():
		ticked = false
		return
	for e in pieces:
		if e.age<=e.life and e.body.freeze==ticked: hold(e,not ticked)
	ticked = false

func hold(e,still):
	if still:
		e.v = e.body.linear_velocity
		e.w = e.body.angular_velocity
		e.body.freeze = true
	else:
		e.body.freeze = false
		e.body.linear_velocity = e.get("v",Vector3.ZERO)
		e.body.angular_velocity = e.get("w",Vector3.ZERO)
