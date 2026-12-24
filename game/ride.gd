extends Node3D
## One long way down, along or up. The spirit is carried along a curve and only
## steers: `s` metres travelled, `a` sideways, `b` off the track (or up and down
## where there is no track). Hazards are written as a chart, one row per beat,
## so a level reads like a sheet of music and the safe line can be worked out.
##   #  too tall to hop     _  low, hop it     -  low, right across
##   =  no floor at all     x  no floor here   ~  slides over these cells
##   ^  kicker              >  boost
const Map = preload("res://game/chart.gd")
const O = Vector3(420,0,0)
const CHUNK = 24.0
const POST = 95.0
const STYLES = {
	"milk":{"form":"trough","pace":17.5,"half":2.75,"seat":"RideSaucer","tall":"RideSugar","low":"RideSpoon","across":"RideSpoon","sound":"rush","pitch":1.15,"mote":"ffffff","text":"Climb into the saucer","boom":8.4},
	"cogs":{"form":"lanes","pace":18.5,"half":2.4,"seat":"RideCart","tall":"RideStopper","low":"RideBuffer","across":"RideBuffer","sound":"grind","pitch":1.0,"mote":"ffc45e","text":"Climb into the cart","boom":9.2},
	"dream":{"form":"air","pace":15.0,"seat":"","sound":"rush","pitch":.7,"mote":"ffe2b0","text":"Fall into the book","boom":8.6},
	"gust":{"form":"air","pace":17.0,"seat":"RideBrolly","sound":"rush","pitch":.95,"mote":"dfe8ff","text":"Open the umbrella","boom":8.8},
	"stars":{"form":"lanes","pace":19.5,"half":2.4,"seat":"","tall":"RideTaper","low":"RideStarbar","across":"RideStarbar","sound":"grind","pitch":1.5,"mote":"ffe39a","text":"Slide down the banister","boom":8.8},
	"ink":{"form":"trough","pace":18.5,"half":3.0,"seat":"RidePencil","tall":"RideBlot","low":"RideClip","across":"RideClip","sound":"rush","pitch":1.35,"mote":"4a3f86","text":"Ride the pencil","boom":8.6},
	"rewind":{"form":"air","pace":15.5,"seat":"","sound":"rush","pitch":.55,"mote":"ffd27a","text":"Fall upwards","boom":8.6}}
var w
var saga
var game
var kit
var id = ""
var name_ = ""
var style = {}
var kind = ""
var line = Curve3D.new()
var length = 0.0
var item = null
var things = []
var chunks = []
var says = []
# The safe line: Vector2(metres, sideways) on a track, or a wave in the air.
var way = []
var turns = []
var toll = 0.0
var posts = [0.0]
var holes = []
var rows = 0
var beat = 9.0
# While riding.
var on = false
var s = 0.0
var a = 0.0
var b = 0.0
var va = 0.0
var vb = 0.0
var lane = 1
var pressed = 0
var speed = 0.0
var push = 0.0
var grace = 0.0
var post = 0.0
var age = 0.0
var lean = 0.0
var falling = 0.0
var next_thing = 0
var next_say = 0
var got = 0
var total = 0
var combo = 0
var hits = 0
var tries = 0
var seat = null
var old_view = Vector2.ZERO
var player = null
var rng = RandomNumberGenerator.new()

# --- Building -------------------------------------------------------------

func setup(world,style_name,tag,points,chart,opts={}):
	w = world
	saga = w.saga
	game = w.game
	kit = w.kit
	id = tag
	kind = style_name
	style = STYLES[style_name].duplicate()
	style.merge(opts,true)
	rng.seed = hash(tag)
	w.add_child(self)
	line.bake_interval = .4
	for i in points.size():
		var before = points[maxi(0,i-1)]
		var after = points[mini(points.size()-1,i+1)]
		var arm = (after-before)/6.0
		line.add_point(O+points[i],-arm,arm)
	length = line.get_baked_length()
	says = opts.get("says",[])
	for i in ceili(length/CHUNK):
		var n = Node3D.new()
		add_child(n)
		n.set_meta("from",i*CHUNK)
		chunks.append(n)
	if style.form=="air": air(opts)
	else:
		track_chart(chart)
		for n in chunks: lay(n)
	for n in chunks: dress(n)
	things.sort_custom(func(p,q): return p.s<q.s)
	for t in things: total += int(t.kind=="coin")
	seat = Node3D.new()
	add_child(seat)
	if style.seat!="": piece(seat,style.seat)
	rest()
	if style.seat=="":
		# Nothing to climb into, so a way in: a hoop on the edge.
		var gate = Node3D.new()
		add_child(gate)
		gate.position = O+points[0]+Vector3(0,.02,-.2)
		piece(gate,"RideHoop",Vector3(0,1.75,-.3),1.75)
		piece(gate,"RideChevron",Vector3(0,.05,.9),Vector3(1.1,1,1.1))
	item = w.prop("mount",O+points[0],{"ride":self,"id":tag,"text":style.text})
	show_near(0.0)

func piece(parent,mesh,p=Vector3.ZERO,size=Vector3.ONE,rot=Vector3.ZERO):
	var n = kit.part(parent,mesh,p,size if size is Vector3 else Vector3.ONE*size,"ffffff",40,rot)
	n.visibility_range_end = 140
	return n

func chunk_at(q): return chunks[clampi(int(q/CHUNK),0,chunks.size()-1)]

# Where the curve is, which way it runs, and what counts as sideways and up.
func frame(q):
	q = clampf(q,0,length)
	var p = line.sample_baked(q,true)
	var t = (line.sample_baked(minf(length,q+.7),true)-line.sample_baked(maxf(0,q-.7),true)).normalized()
	var side = Vector3.RIGHT
	if style.form!="air": side = t.cross(Vector3.UP).normalized()
	var up = side.cross(t).normalized()
	return Transform3D(Basis(side,up,-t),p)

func dip(q): return .055*q*q if kind=="milk" else 0.0

# Offsets fade in at the start and out at the end, so nobody misses the island.
func ease_(q): return smoothstep(0,14,q)*(1.0-smoothstep(length-20,length-3,q))

func spot(q,x,y=0.0):
	var f = frame(q)
	var e = ease_(q)
	return f.origin+f.basis.x*x*e+f.basis.y*(y*(e if style.form=="air" else 1.0)+dip(x*e))

func put(thing):
	thing.merge({"a":0.0,"b":0.0,"on":true,"node":null,"wide":.7,"tall":2.2},false)
	things.append(thing)
	return thing

func coin(q,x,y=.8):
	var n = Node3D.new()
	chunk_at(q).add_child(n)
	n.position = spot(q,x,y)
	for k in [-1,1]: kit.part(n,"needle",Vector3.UP*.13*k,Vector3(.4,.27,.4),"8ef6ff",1,Vector3(PI if k<0 else 0.0,0,0))
	put({"kind":"coin","s":q,"a":x,"b":y,"node":n})

func place(q,x,mesh,size=1.0,y=0.0):
	var n = Node3D.new()
	chunk_at(q).add_child(n)
	n.transform = Transform3D(frame(q).basis,spot(q,x,y))
	if style.form!="air": n.rotation.y += [-.12,.1,.0,.16,-.08][int(q)%5]*float(mesh!=style.across)
	piece(n,mesh,Vector3.ZERO,size if size is Vector3 else Vector3.ONE*size)
	return n

func column(i,wide): return style.half*(2.0*i/(wide-1)-1.0)

func track_chart(chart):
	rows = chart.size()
	var lead = 26.0
	beat = (length-lead-30.0)/rows
	var wide = 3 if style.form=="lanes" else 5
	var free = []
	for i in rows:
		var row = chart[i]
		var q = lead+i*beat
		var open = []
		if row=="-" or row=="=" or row=="^" or row=="":
			for c in wide: open.append(0.0)
			if row=="-":
				var n = place(q,0,style.across,Vector3(style.get("stretch",1.45),1.2,1.2))
				if style.form=="lanes" or kind=="ink":
					n.get_child(0).queue_free()
					for c in 3: piece(n,style.across,Vector3((c-1)*style.half,0,0),1.25)
				put({"kind":"bar","s":q,"a":0.0,"wide":9.0,"tall":.75,"node":n})
			if row=="=": holes.append([q-1.2,q+4.6,-9.0,9.0])
			if row=="^":
				var n = place(q,0,"RideChevron",Vector3(2.4,1,1.5),.06)
				put({"kind":"kick","s":q,"wide":9.0,"node":n})
				for k in 7: coin(q+4+k*2.6,0,1.0+3.6*sin(PI*(k+1)/8.0))
			free.append(open)
			continue
		var mover = []
		for c in wide:
			var x = column(c,wide)
			var cell = row[c]
			var cost = 0.0
			match cell:
				"#":
					put({"kind":"rock","s":q,"a":x,"wide":.78,"node":place(q,x,style.tall,style.get("size",1.0))})
					cost = 99.0
				"_":
					put({"kind":"bar","s":q,"a":x,"wide":.95,"tall":.75,"node":place(q,x,style.low,1.15 if style.low!="RideSpoon" else .42)})
					cost = 2.5
				"x":
					holes.append([q-beat*.5,q+beat*.5,x-(1.1 if wide==3 else style.half*.25),x+(1.1 if wide==3 else style.half*.25)])
					cost = 99.0
				">":
					put({"kind":"boost","s":q,"a":x,"wide":1.0,"node":place(q,x,"RideChevron",Vector3(.95,1,1.0),.06)})
					cost = -.6
				"~":
					mover.append(x)
					cost = 99.0
			open.append(cost)
		if not mover.is_empty():
			var mid = (mover[0]+mover[-1])*.5
			put({"kind":"rock","s":q,"a":mid,"home":mid,"sway":(mover[-1]-mover[0])*.5,"rate":1.7,"phase":i*1.3,"wide":.78,"node":place(q,mid,style.tall,style.get("size",1.0))})
		free.append(open)
	# The cheapest way through, found backwards; the seconds are laid along it.
	# Two rails can only be swapped where they run side by side for a while.
	var move = func(i,c,d):
		var cost = absf(d-c)*(.5+.1*absf(d-c))
		if c!=d and wide==3 and free[i][d]>50 and free[i+1][c]>50: cost += 60
		return cost
	var best = []
	best.resize(rows)
	for i in range(rows-1,-1,-1):
		best[i] = []
		for c in wide:
			var after = 0.0
			if i<rows-1:
				after = 1e6
				for d in wide:
					if absi(d-c)<=(1 if wide==3 else 2): after = minf(after,best[i+1][d]+move.call(i,c,d))
			best[i].append(free[i][c]+after)
	var here = wide/2
	turns.clear()
	for i in rows:
		var pick = here
		var cheap = 1e7
		for d in wide:
			if absi(d-here)>(1 if wide==3 else 2): continue
			var cost = best[i][d]+(move.call(i-1,here,d) if i>0 else absf(d-here)*.5)
			if cost<cheap:
				cheap = cost
				pick = d
		# Cross early, late or halfway, wherever both rails are there.
		if i>0:
			var turn = .5
			if wide==3 and pick!=here:
				if free[i-1][pick]>50: turn = .78
				elif free[i][here]>50: turn = .22
			turns.append(turn)
		else: toll = cheap
		here = pick
		way.append(Vector3(lead+i*beat,column(here,wide),free[i][here]))
	posts = [0.0]
	for i in rows:
		if chart[i]=="" and way[i].x>posts[-1]+POST*.75 and way[i].x<length-40: posts.append(way[i].x)
	for i in rows:
		if (i/3)%3==2 or chart[i] in ["^","="] or i>0 and chart[i-1]=="^": continue
		for k in 2:
			var q = way[i].x+(k*.5-.25)*beat
			coin(q,safe(q),1.9 if way[i].z>1 or chart[i]=="-" else .8)

# The line a careful spirit would take.
func safe(q):
	if style.form=="air": return Vector2(3.5*sin(q*.047+rng.seed%7),2.4*sin(q*.069+rng.seed%5))
	for i in way.size()-1:
		if q<way[i+1].x: return lerpf(way[i].y,way[i+1].y,smoothstep(turns[i]-.18,turns[i]+.18,(q-way[i].x)/beat))
	return way[-1].y

# No track: hoops along the safe line, and things that would rather not move.
func air(opts):
	var pool = opts.pool
	var q = 34.0
	var i = 0
	while q<length-34:
		var g = safe(q)
		if i%2==0:
			var n = place(q,g.x,"RideHoop",1.7,g.y)
			put({"kind":"hoop","s":q,"a":g.x,"b":g.y,"wide":1.85,"node":n})
			for k in 3: coin(q+3.2*(k+1),safe(q+3.2*(k+1)).x,safe(q+3.2*(k+1)).y)
		else:
			var hard = q/length
			var what = pool[(i/2)%pool.size()]
			if what=="hand":
				# A long hand sweeping round the clock: be anywhere else.
				var n = place(q,0,"RideCog",1.0)
				n.position = frame(q).origin
				n.get_child(0).rotation.x = PI/2
				for k in 2: piece(n,"PropHand",Vector3.ZERO,Vector3(5.6,2.0,2.6),Vector3(PI/2,0,PI*k)).rotation = Vector3(0,0,PI*k)
				put({"kind":"hand","s":q,"reach":5.4,"rate":.9*(1 if i%4==1 else -1),"node":n})
			elif what=="bolt":
				var x = clampf(g.x+(2.7 if g.x<0 else -2.7),-4,4)
				var n = place(q,x,"RideThunder",1.35,4.6)
				var bolt = Node3D.new()
				n.add_child(bolt)
				for k in 7: kit.part(bolt,"needle",Vector3(.32*(k%2*2-1),-1.6-1.15*k,0),Vector3(.42,1.7,.42),"fff39a",1,Vector3(0,0,.5*(1-k%2*2)))
				put({"kind":"bolt","s":q,"a":x,"wide":1.0,"node":n,"flash":bolt})
			else:
				for k in 1+int(hard>.25)+int(hard>.6):
					var p = Vector2.ZERO
					for t in 30:
						p = Vector2(rng.randf_range(-4.6,4.6),rng.randf_range(-3.4,3.4))
						if p.distance_to(g)>2.9: break
					var n = place(q+k*2.4,p.x,what,style.get("size",1.0),p.y)
					var turn = Vector3(rng.randf_range(-1,1),rng.randf_range(-1,1),rng.randf_range(-1,1))*(.9 if kind!="gust" else 0.0)
					put({"kind":"rock","s":q+k*2.4,"a":p.x,"b":p.y,"wide":1.25,"node":n,"turn":turn})
		q += 8.5
		i += 1

# --- The track itself: a painted ribbon swept along the curve --------------

const PROFILES = {
	# a, y, colour, material, glow for each corner of the cross-section.
	"milk":[[-3.0,.52,"cdbfd6",0,0],[-2.2,.27,"d9cddd",0,0],[-1.1,.08,"c9bcd8",0,0],[0,.0,"dcd2e0",0,0],[1.1,.08,"c9bcd8",0,0],[2.2,.27,"d9cddd",0,0],[3.0,.52,"cdbfd6",0,0],null,
		[3.0,.45,"8fa6dc",4,0],[3.35,1.05,"b9c8ee",4,0],null,[3.35,1.05,"f2b85c",1,0],[3.5,1.2,"ffe08a",1,0],[3.72,1.08,"d08a3c",1,0],null,[3.7,1.08,"3f6fc4",4,0],[3.55,.6,"4a7ad0",4,0],null,[3.55,.6,"f7f4ff",4,0],[2.6,-.5,"c4cdea",4,0],[0,-1.0,"8f97c4",4,0],[-2.6,-.5,"c4cdea",4,0],[-3.55,.6,"f7f4ff",4,0],null,
		[-3.55,.6,"4a7ad0",4,0],[-3.7,1.08,"3f6fc4",4,0],null,[-3.72,1.08,"d08a3c",1,0],[-3.5,1.2,"ffe08a",1,0],[-3.35,1.05,"f2b85c",1,0],null,[-3.35,1.05,"b9c8ee",4,0],[-3.0,.45,"8fa6dc",4,0]],
	"ink":[[-3.3,.02,"2b2360",4,0],[-1.6,-.01,"3a2f7c",4,.08],[0,-.02,"54469e",4,.16],[1.6,-.01,"3a2f7c",4,.08],[3.3,.02,"2b2360",4,0],null,
		[3.3,.02,"fff3c8",0,.9],[3.55,.05,"ffe9b8",0,.9],null,[3.55,.05,"1b1640",4,0],[3.3,-.35,"15112f",4,0],[0,-.5,"0e0b22",4,0],[-3.3,-.35,"15112f",4,0],[-3.55,.05,"1b1640",4,0],null,[-3.55,.05,"ffe9b8",0,.9],[-3.3,.02,"fff3c8",0,.9]]}
const RAIL = {
	"cogs":[[-.2,-.34,"6b3a24",1,0],[-.2,-.04,"b5722c",1,0],[-.13,.0,"ffe08a",1,0],[.13,.0,"ffe08a",1,0],[.2,-.04,"b5722c",1,0],[.2,-.34,"6b3a24",1,0],[-.2,-.34,"4a2a24",1,0]],
	"stars":[[-.24,-.42,"3a2a6e",4,0],[-.3,-.1,"6a4fb0",4,0],[-.17,0.0,"ffe7a6",1,.55],[.17,0.0,"ffe7a6",1,.55],[.3,-.1,"6a4fb0",4,0],[.24,-.42,"3a2a6e",4,0],[-.24,-.42,"241a4e",4,0]]}

func hole(q,x):
	for h in holes:
		if q>h[0] and q<h[1] and x>h[2] and x<h[3]: return true
	return false

func lay(n):
	var from = n.get_meta("from")
	var to = minf(length,from+CHUNK)
	var pos = PackedVector3Array()
	var nor = PackedVector3Array()
	var col = PackedColorArray()
	var uv = PackedVector2Array()
	var strips = []
	if style.form=="lanes":
		for c in 3: strips.append([RAIL[kind],column(c,3)])
	else:
		var part = []
		for corner in PROFILES[kind]:
			if corner==null:
				strips.append([part,0.0])
				part = []
			else: part.append(corner)
		strips.append([part,0.0])
	var steps = ceili((to-from)/1.2)
	var frames = []
	for i in steps+1: frames.append(frame(lerpf(from,to,float(i)/steps)))
	for strip in strips:
		var list = strip[0]
		for i in steps:
			var q0 = lerpf(from,to,float(i)/steps)
			var q1 = lerpf(from,to,float(i+1)/steps)
			var middle = (q0+q1)*.5
			for k in list.size()-1:
				var m = list[k]
				var o = list[k+1]
				if hole(middle,strip[1]+(m[0]+o[0])*.5): continue
				var flat = Vector2(o[1]-m[1],-(o[0]-m[0])).normalized()*-1
				var quad = [[frames[i],m,q0],[frames[i],o,q0],[frames[i+1],o,q1],[frames[i+1],m,q1]]
				for v in [0,1,2,0,2,3]:
					var f = quad[v][0]
					var c = quad[v][1]
					# Milk is never still: long folds run down the middle of it.
					var fold = .045*sin(quad[v][2]*.9+c[0]*2.0)+.03*sin(quad[v][2]*2.3-c[0]) if kind in ["milk","ink"] and strip[0]==strips[0][0] else 0.0
					pos.append(f.origin+f.basis.x*(strip[1]+c[0])+f.basis.y*(c[1]+fold))
					nor.append((f.basis.x*flat.x+f.basis.y*flat.y).normalized())
					var tint = Color(c[2])
					if fold!=0:
						# Long folds and slow bands, so that speed has something to pass.
						tint = tint.darkened(clampf(.10-fold*2.4,0,.28)+.10*(.5+.5*sin(quad[v][2]*TAU/9.0+absf(c[0])*.9)))
					tint.a = 1.0-c[4]
					col.append(tint)
					uv.append(Vector2((c[3]+.5)/8,.5))
	if pos.is_empty(): return
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_NORMAL] = nor
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var body = MeshInstance3D.new()
	body.mesh = mesh
	body.material_override = kit.material("ffffff",40)
	n.add_child(body)

# Whatever stands beside this stretch, batched for the chunk alone.
func dress(n):
	var from = n.get_meta("from")
	var mid = from+CHUNK*.5
	var pending = kit.batches
	kit.batches = {}
	var f = frame(mid)
	var land = w.land
	var i = int(from/CHUNK)
	match kind:
		"milk":
			for k in [-1,1]:
				var p = f.origin+f.basis.x*k*rng.randf_range(9.5,13)-Vector3.UP*rng.randf_range(2,6)
				if (i+k)%2==0: kit.add(land+"IsleS",p,Vector3(3.2,3.6,3.2),"ffffff",40,Vector3(0,i,0))
				kit.add(land+"Decor%d"%posmod(i*2+k,4),p,Vector3.ONE*2.0,"ffffff",40,Vector3(0,i*1.3,0))
			# The gutter is held up by spoons, naturally.
			for k in [-1,1]: kit.add("RideSpoon",frame(from+4).origin+frame(from+4).basis.x*k*2.2-Vector3.UP*3.6,Vector3(1.4,1.4,1.4),"ffffff",40,Vector3(0,0,PI*.5+.3*k))
		"cogs":
			for k in 14:
				var q = from+k*CHUNK/14.0
				var g = frame(q)
				kit.add("box",g.origin-g.basis.y*.42,Vector3(6.0,.16,.42),"8a4f34",0,g.basis)
			for k in [-1,1]:
				var p = f.origin+f.basis.x*k*rng.randf_range(8,12)+Vector3.UP*rng.randf_range(-5,1.5)
				var big = rng.randf_range(2.6,4.6)
				turning_cog(n,p,big,k*(1 if i%2 else -1)*1.6/big)
				kit.add(land+"Decor%d"%posmod(i*3+k,4),f.origin+f.basis.x*k*15-Vector3.UP*4,Vector3.ONE*2.2,"ffffff",40,Vector3(0,i,0))
		"stars":
			for k in 6:
				var g = frame(from+k*4.0)
				kit.beam("box",g.origin-g.basis.x*2.6-g.basis.y*.5,g.origin+g.basis.x*2.6-g.basis.y*.5,.12,"b8874f",0)
				if k%3==0:
					for c in 3: kit.add("needle",g.origin+g.basis.x*column(c,3)-g.basis.y*1.6,Vector3(.3,2.0,.3),"ffd98a",1,Vector3(PI,0,0))
			for k in [-1,1]:
				kit.add(land+"Decor%d"%posmod(i+k,4),f.origin+f.basis.x*k*rng.randf_range(8,11)-Vector3.UP*2,Vector3.ONE*1.8,"ffffff",40,Vector3(0,i,0))
				for m in 5: kit.add("crystal" if kit.meshes.has("crystal") else "bud",f.origin+f.basis.x*k*rng.randf_range(7,20)+Vector3(0,rng.randf_range(-7,10),rng.randf_range(-12,12)),Vector3.ONE*rng.randf_range(.12,.3),"fff2c0",1)
		"ink":
			for k in [-1,1]:
				kit.add(land+"Decor%d"%posmod(i*2+k,4),f.origin+f.basis.x*k*rng.randf_range(8,11)-Vector3.UP*2,Vector3.ONE*2.0,"ffffff",40,Vector3(0,i*1.7,0))
				if i%2==0: kit.add("RideQuill",f.origin+f.basis.x*k*13+Vector3.UP*2,Vector3.ONE*2.6,"ffffff",40,Vector3(.2,i,.3*k))
		"dream":
			# A well of shelves, somebody's whole life of reading.
			if from>18 and mid<length-34:
				for ring in 3:
					var y = f.origin.y+(ring-1)*8.0
					for k in 12:
						var t = TAU*(k+.5*(ring%2))/12
						if (k*7+ring*5+i*3)%6==0: continue
						kit.add("PropShelf",Vector3(f.origin.x+sin(t)*11.5,y-3.8,f.origin.z+cos(t)*11.5),Vector3(2.3,2.35,2.3),"ffffff",40,Vector3(0,t+PI/2,0))
				for k in 4:
					var t = rng.randf()*TAU
					kit.add(["RideTome","PropLectern","RideTome","PropPouffe"][k],Vector3(f.origin.x+sin(t)*8.2,f.origin.y+rng.randf_range(-11,11),f.origin.z+cos(t)*8.2),Vector3.ONE*rng.randf_range(.7,1.2),"ffffff",40,Vector3(rng.randf_range(-.7,.7),t,rng.randf_range(-.7,.7)))
		"gust":
			for k in 4:
				var x = (1 if k%2 else -1)*rng.randf_range(8,17)
				var p = f.origin+Vector3(x,rng.randf_range(-7,8),rng.randf_range(-11,11))
				kit.add(["RideThunder",land+"Decor2","RideLamppost","PropEnvelope"][k],p,Vector3.ONE*[1.8,1.8,1.3,2.2][k],"ffffff",40,Vector3(0,rng.randf_range(-.5,.5),.1*k))
		"rewind":
			if from>12 and mid<length-28:
				for k in 5:
					var t = TAU*k/5+i*.6
					var p = Vector3(f.origin.x+sin(t)*12.5,f.origin.y+rng.randf_range(-9,9),f.origin.z+cos(t)*12.5)
					var big = rng.randf_range(2.8,5.0)
					turning_cog(n,p,big,(1 if k%2 else -1)*1.5/big,Vector3(PI/2,t,0))
				for k in 3:
					var t = TAU*k/3+i*1.1+.5
					kit.add("PropShelf" if k==0 else "RideWeight",Vector3(f.origin.x+sin(t)*9.5,f.origin.y+(k-1)*7,f.origin.z+cos(t)*9.5),Vector3.ONE*(1.4 if k else 1.0),"ffffff",40,Vector3(0,t+(PI/2 if k==0 else PI),0))
				for k in 4:
					var t = TAU*k/4+.4
					kit.beam("box",f.origin+Vector3(sin(t)*10,-12,cos(t)*10),f.origin+Vector3(sin(t)*10,12,cos(t)*10),.22,"d8a24e",0)
	kit.flush(n)
	kit.batches = pending

func turning_cog(n,p,size,rate,rot=Vector3(PI/2,0,0)):
	var c = piece(n,"RideCog",p,Vector3(size,size*1.4,size),rot)
	c.set_meta("rate",rate)

# --- Riding ---------------------------------------------------------------

func rest():
	# The vehicle waits at the edge for whoever is next.
	var f = frame(0)
	seat.visible = true
	seat.transform = Transform3D(Basis(Vector3.UP,atan2(f.basis.z.x,f.basis.z.z)),f.origin+(Vector3.UP*.02 if style.form!="air" else Vector3.UP*.4))

func board():
	on = true
	saga.flight = {"rush":self}
	saga.airborne()
	game.dash = 0
	game.jump = 0
	game.jump_buffer = 0
	game.speed = Vector3.ZERO
	game.blade.reset()
	game.battle.cancel_charge()
	old_view = Vector2(game.camera.orbit,game.camera.reach)
	hits = 0
	got = 0
	combo = 0
	post = 0.0
	for t in things: t.on = true if t.kind!="coin" else is_instance_valid(t.node)
	game.sound.cue("open",1.3,-6)
	game.camera.shake = maxf(game.camera.shake,.1)
	game.shout(name_,2.6)
	next_say = 0
	age = 0.0
	begin(0.0)
	player = AudioStreamPlayer.new()
	add_child(player)
	if not game.sound.silent_driver:
		player.stream = load("res://audio/story/%s.wav"%style.sound)
		player.volume_db = -60
		player.play()

func begin(from):
	s = from
	a = 0.0
	b = 0.0
	va = 0.0
	vb = 0.0
	lane = 1
	falling = 0.0
	grace = 1.4
	speed = pace()*(.35 if from==0 else .6)
	if from>0:
		var x = safe(from)
		if x is Vector2:
			a = x.x
			b = x.y
		else:
			a = x
			lane = clampi(roundi(x/style.half)+1,0,2)
	next_thing = 0
	while next_thing<things.size() and things[next_thing].s<from-2: next_thing += 1
	for t in things:
		if t.kind in ["rock","bar","hoop","hand"] and t.node:
			t.on = true
			t.node.scale = Vector3.ONE
			t.node.show()

# Whoever keeps falling off is given a slower river.
func pace(): return style.pace*[.86,1.0,1.1][game.options.level]*maxf(.74,1.0-.05*maxi(0,tries-1))

func steer():
	return game.move_input().rotated(Vector3.UP,-saga.bearing())

func hop():
	if style.form=="air" or falling>0: return
	if b<=.02 or (vb<1 and b<.5): 
		vb = 8.6
		b = maxf(b,.03)
		game.spirit.launch(false)
		game.sound.cue("jump",1.0,-10)
		return true

func tick(dt):
	age += dt
	grace = maxf(0,grace-dt)
	push = move_toward(push,0,dt*.55)
	var want = steer()
	var flat = style.form!="air"
	var goal = pace()*(1.0+.45*push)
	if flat: goal *= 1.0+.12*maxf(0,-want.z)-.28*maxf(0,want.z)
	# Up to speed gently from the edge, and brought to rest over the island.
	speed = move_toward(speed,goal,dt*(9.0 if speed<goal else 16.0))
	var was = s
	s = minf(length,s+speed*dt)
	match style.form:
		"lanes":
			var side = signi(roundi(want.x*1.2))
			if side!=pressed and side!=0:
				var there = clampi(lane+side,0,2)
				if there!=lane:
					lane = there
					game.sound.cue("dash",1.5,-14)
					if b<=.02: vb = 3.2
			pressed = side
			var target = column(lane,3)
			va = lerpf(va,(target-a)*11.0,1-exp(-dt*22))
			a += va*dt
		"trough":
			va = move_toward(va,want.x*9.5,dt*(62.0 if b<=.02 else 34.0))
			a += va*dt
			var edge = style.half
			if absf(a)>edge:
				a = signf(a)*edge
				va = minf(0,va*signf(a))*signf(a)
		"air":
			va = move_toward(va,want.x*8.6,dt*48)
			vb = move_toward(vb,-want.z*7.6,dt*48)
			a += va*dt
			b += vb*dt
			if absf(a)>5.0:
				a = signf(a)*5.0
				va = 0
			if absf(b)>3.9:
				b = signf(b)*3.9
				vb = 0
	if flat and falling==0:
		if b>0 or vb>0:
			vb -= dt*23.5
			b += vb*dt
			if b<=0:
				b = 0
				vb = 0
				if not hole(s,a):
					game.sound.step("timber",true,8)
					game.camera.shake = maxf(game.camera.shake,.05)
		if b<=0 and hole(s,a) and ease_(s)>.5:
			falling = .001
			vb = 0
	if falling>0:
		falling += dt
		vb -= dt*23.5
		b += vb*dt
		if falling>.62: return tumble()
	while next_say<says.size() and s>length*says[next_say][0]:
		saga.bark_rest = 0
		saga.bark(says[next_say][1],says[next_say][2],3.6)
		next_say += 1
	for q in posts:
		if q<=s and q>post and falling==0: post = q
	touch(dt)
	if not on or game.mode!="play": return
	pose(dt)
	watch(dt)
	show_near(s)
	hum(dt)
	if s>=length-.4: arrive()

func touch(dt):
	while next_thing<things.size() and things[next_thing].s<s-8: next_thing += 1
	for i in range(next_thing,things.size()):
		var t = things[i]
		if t.s>s+95: break
		if t.node and is_instance_valid(t.node) and t.on: animate(t,dt)
		if t.s>s+2.4: continue
		# Out of the way of the lens once it is behind.
		if t.s<s-.9 and t.node and is_instance_valid(t.node) and t.kind in ["rock","hoop","hand","bar"]:
			t.node.scale = Vector3.ONE*maxf(.01,1.0-(s-t.s-.9)/2.4)
			if s-t.s>3.2: t.node.hide()
		if not t.on: continue
		var ds = absf(t.s-s)
		match t.kind:
			"coin":
				if ds<1.7 and absf(t.a*ease_(t.s)-a)<1.35 and absf(t.b-b-.5*float(style.form!="air"))<1.6:
					t.on = false
					t.node.queue_free()
					got += 1
					saga.pay(1,game.player.position+Vector3.UP)
			"hoop":
				if ds<.6:
					t.on = false
					if Vector2(t.a-a,t.b-b).length()<t.wide:
						combo += 1
						push = minf(1.0,push+.5)
						game.sound.cue("chime",.9+.07*mini(combo,9),-7)
						game.burst(game.player.position,"ffe08a",14,4)
						saga.pay(1,game.player.position+Vector3.UP)
						for k in 10: game.flair.add(game.flair.STAR,game.player.position+frame(s).basis*Vector3(cos(TAU*k/10)*1.7,sin(TAU*k/10)*1.7,0),"ffe9a8",.35,.35,Vector3.ZERO,.4,0)
					else: combo = 0
			"boost":
				if ds<1.2 and absf(t.a-a)<t.wide and b<.6:
					t.on = false
					push = 1.0
					game.sound.cue("dash",.8,-6)
			"kick":
				if ds<1.3 and b<.4:
					t.on = false
					vb = 11.6
					b = .05
					push = .7
					game.spirit.launch(true)
					game.sound.cue("jump",.7,-6)
					game.burst(game.player.position,style.mote,18,4)
			"rock":
				var off = absf(t.a-a) if style.form!="air" else Vector2(t.a-a,t.b-b).length()
				if ds<.85 and off<t.wide+(.28 if style.form=="air" else -.04) and (style.form=="air" or b<t.tall): bump(t)
			"bar":
				if ds<.7 and absf(t.a-a)<t.wide and b<t.tall*.72: bump(t)
			"hand":
				if ds<.7:
					var at = Vector2(a,b)*ease_(s)
					var d = Vector2.from_angle(t.get("spin",0.0))
					if at.length()<t.reach and absf(at.cross(d))<.62: bump(t)
			"bolt":
				if ds<.9 and absf(t.a-a)<t.wide+.2 and t.flash.visible: bump(t)

func animate(t,dt):
	match t.kind:
		"coin": t.node.rotation.y = age*2.6+t.s
		"rock":
			if t.has("sway"):
				t.a = t.home+t.sway*sin(age*t.rate+t.phase)
				t.node.position = spot(t.s,t.a)
			if t.has("turn"): t.node.get_child(0).rotation += t.turn*dt
		"hoop": t.node.rotate_object_local(Vector3.BACK,dt*.8)
		"hand":
			var f = frame(t.s)
			t.spin = t.get("spin",t.s)+dt*t.rate
			t.node.basis = f.basis
			t.node.rotate_object_local(Vector3.BACK,t.spin)
			t.angle = t.spin
		"bolt":
			# Two blinks to say so, then a second and a half of meaning it.
			var u = fposmod(age*.5+t.s*.13,1.0)
			t.flash.visible = u<.62 and (u>.16 or int(age*22)%2==0)
			t.flash.scale = Vector3(1.0 if u>.16 else .35,1,1)

func bump(t):
	if grace>0 or game.invincible>0: return
	hits += 1
	combo = 0
	push = 0
	speed *= .45
	grace = 1.1
	# A river never takes the last heart; that is left to things with faces.
	if game.health>1: game.hurt_player()
	saga.owed = 0.0
	game.hit_pause = .06
	game.sound.cue("plate",1.2,-5)
	if t.kind in ["rock","bar"]:
		t.on = false
		if is_instance_valid(t.node): t.node.hide()
		game.burst(game.player.position+Vector3.UP*.6,"fff0dc",30,5)
		game.flair.puff(game.player.position,8,3.0,"fff2e2",.5)

# Off the edge. The river carries you back to the last bend, one heart lighter.
func tumble():
	hits += 1
	tries += 1
	combo = 0
	push = 0
	saga.falls += 1
	saga.level_falls += 1
	if game.health>1: game.health -= 1
	game.sound.cue("fall",1.3,-8)
	game.fading = .45
	game.invincible = 1.4
	begin(post)
	pose(1.0)
	watch(1.0,true)
	for n in [game.player,game.camera,seat]: n.reset_physics_interpolation()

func pose(dt):
	var f = frame(s)
	var e = ease_(s)
	var air_ = style.form=="air"
	var p = f.origin+f.basis.x*a*e+f.basis.y*(dip(a*e)+b*(e if air_ else 1.0))
	lean = lerpf(lean,clampf(va*.055,-.5,.5),1-exp(-dt*9))
	var spirit = game.spirit
	spirit.position.y = 0
	game.invincible = maxf(0,game.invincible-dt)
	var ahead = -f.basis.z
	var flat = Map.flat(ahead)
	spirit.facing = flat.normalized() if flat.length()>.25 else Vector3.FORWARD
	var tilt = Basis.IDENTITY
	if kind=="dream": tilt = Basis(Vector3.RIGHT,-1.32*e)*Basis(Vector3.UP,0)
	elif kind=="rewind": tilt = Basis(Vector3.RIGHT,1.25*e)
	elif kind=="gust": tilt = Basis(f.basis.x,.42*e+.05*vb)
	else: tilt = Basis(Quaternion(Vector3.UP,f.basis.y))
	tilt = Basis(ahead.normalized(),lean*(1.0 if air_ else .8))*tilt
	var high = {"milk":.28,"cogs":.52,"stars":.02,"ink":.58}.get(kind,0.0)
	if style.seat=="RideBrolly":
		# Hung by one hand from a gust that is going the right way.
		seat.transform = Transform3D(tilt,p+tilt*Vector3(.28,1.35,0))
	elif style.seat!="":
		seat.transform = Transform3D(Basis(ahead.normalized(),lean*.6)*f.basis,p)
		if kind=="milk": seat.rotate_object_local(Vector3.UP,age*(1.6+3*push))
	game.player.position = p+f.basis.y*high-(Vector3.UP*.9 if air_ and kind!="gust" else Vector3.ZERO)*0
	game.player.basis = tilt
	var gait = Vector3.ZERO
	var lift = 0.0 if not air_ and b<=.02 else 1.1
	spirit.animate(dt,gait,lift,.30 if lift==0 and kind!="stars" else 0.0)
	saga.over_ground = false
	if air_: arms(e)
	# Spray, sparks or stars, depending what is being ridden.
	if int(age*30)!=int((age-dt)*30) and b<=.05:
		if air_: game.flair.add(game.flair.LINE,p+f.basis*Vector3(randf_range(-6,6),randf_range(-4,4),-10),style.mote,.035,.35,f.basis.z*26,.4,.4,0,16)
		else:
			for k in [-1,1]: game.battle.mote(p+f.basis*Vector3(k*.75,.15,.6),style.mote,f.basis*Vector3(k*randf_range(1,3)-va*.2,randf_range(1.5,4),2),.11 if kind!="cogs" else .06,.42)

# Falling properly means arms out.
func arms(e):
	var spirit = game.spirit
	for k in 2:
		if spirit.arms.size()>k: spirit.arms[k].rotation.z += (1-2*k)*-.9*e*(1.0+.12*sin(age*9+k))

func watch(dt,snap=false):
	var cam = game.camera
	var f = frame(minf(length,s+7))
	var ahead = -f.basis.z
	var e = ease_(s)
	var view = game.camera.yaw
	match kind:
		"dream":
			cam.heading = 0.0
			cam.orbit = lerpf(.35,1.42,e)
		"rewind":
			cam.heading = 0.0
			cam.orbit = lerpf(.35,-1.3,e)
		_:
			cam.heading = atan2(-ahead.x,-ahead.z)
			cam.orbit = clampf(.20+asin(clampf(-ahead.y,-1,1))*.92,.05,1.1)+(.05 if style.form!="air" else 0.0)
	view = cam.heading
	cam.reach = style.boom
	cam.alone = 0
	cam.follow(dt,game.player.position,0.0,push>.3,false,snap)
	# The way behind is higher than the spirit here; never cut a window in it.
	RenderingServer.global_shader_parameter_set("story_floor",game.player.position.y+60.0)
	if not cam.still_view:
		cam.fov += 9.0*clampf(speed/style.pace-.35,0,1)+5*push
		cam.rotate_object_local(Vector3.BACK,-lean*.22)
	return view

func show_near(q):
	for n in chunks:
		var from = n.get_meta("from")
		n.visible = from>q-CHUNK*2 and from<q+(115 if on else 70)
		if n.visible and on:
			if kind=="ink":
				# The line is drawn a moment before you need it.
				var u = smoothstep(82,56,from-q)
				n.position.y = -9*(1-u)
			for c in n.get_children():
				if c.has_meta("rate"): c.rotate_object_local(Vector3.UP,c.get_meta("rate")*get_physics_process_delta_time())

func hum(dt):
	if player==null or player.stream==null: return
	var gain = game.sound.gain_db(game.sound.effects_level)
	player.volume_db = lerpf(player.volume_db,-13+gain-(9 if b>.05 and style.sound=="grind" else 0),1-exp(-dt*9))
	player.pitch_scale = maxf(.2,style.pitch*(.7+.35*speed/style.pace))

func arrive():
	var first = not saga.has(id)
	var clean = hits==0
	var p = game.player.position
	leave()
	game.player.position = p
	saga.safe_plat = w.footing(p,p.y+1)
	saga.safe_point = w.nearest(saga.safe_plat,p,1.0) if saga.safe_plat else p
	game.jump = 1.5
	game.speed = Map.flat(-frame(length-.5).basis.z)*6.0
	saga.airborne()
	tries = 0
	saga.earn(id,"")
	if first:
		var prize = 4+(12 if clean else 0)
		saga.pay(prize,p+Vector3.UP*2)
		saga.report = {"rank":0,"clean":clean,"time":0.0,"prize":prize,"left":3.6,"got":got,"total":total}
		game.sound.flourish("clear",saga.level)
	game.spirit.acting.rejoice()

# Let go of everything, whether at the end or because the story moved on.
func leave():
	on = false
	if saga.flight and saga.flight.get("rush")==self: saga.flight = null
	game.player.basis = Basis.IDENTITY
	game.camera.orbit = old_view.x
	game.camera.reach = old_view.y
	game.camera.heading = 0.0
	if player: player.queue_free()
	player = null
	for n in chunks: n.position.y = 0
	rest()
	show_near(0.0)
	if style.seat!="": seat.show()
