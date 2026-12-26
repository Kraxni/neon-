extends RefCounted
## Lines let into a floor. Everything is a stroke: a way through the plane with
## a width at every point. One mesh holds them all, so a whole pattern is one
## draw, and art/inlay.gdshader works out the edges.
const LIP = .06
const INK = preload("res://art/inlay.gdshader")
static var ink
var points = PackedVector3Array()
var across = PackedVector2Array()
var along = PackedVector2Array()
var paint = PackedColorArray()
var ids = PackedInt32Array()
# Nothing is drawn further out than this.
var limit = INF

static func surface():
	if ink==null:
		ink = ShaderMaterial.new()
		ink.shader = INK
		# Under every warning and every shadow that is painted later.
		ink.render_priority = -4
	return ink

# way: Vector2 on the floor, y towards the viewer. wide: half the width, one
# number, two (first to last) or one for each point.
func stroke(way,wide,tint,metal=false,closed=false):
	var pts = PackedVector2Array(way)
	var n = pts.size()
	if n<2: return
	var w = PackedFloat32Array()
	for i in n: w.append(wide[i] if wide is Array and wide.size()==n and n>2 else (lerpf(wide[0],wide[1],i/float(n-1)) if wide is Array else wide))
	var c = Color(tint,1.0 if metal else .5)
	var length = 0.0
	var at = PackedFloat32Array([0.0])
	for i in range(1,n):
		length += pts[i].distance_to(pts[i-1])
		at.append(length)
	if not closed:
		# Room at both ends for the edge itself.
		pts.insert(0,pts[0]-pts[0].direction_to(pts[1])*LIP)
		pts.append(pts[-1]+pts[-2].direction_to(pts[-1])*LIP)
		w.insert(0,w[0])
		w.append(w[-1])
		at.insert(0,-LIP)
		at.append(length+LIP)
	var row = points.size()
	for i in pts.size():
		var before = pts[i-1] if i>0 else (pts[-2] if closed else pts[0])
		var after = pts[i+1] if i<pts.size()-1 else (pts[1] if closed else pts[-1])
		var side = before.direction_to(after).orthogonal()
		for s in [-1,1]:
			var q = pts[i]+side*s*(w[i]+LIP)
			points.append(Vector3(q.x,0,q.y))
			across.append(Vector2(s*(w[i]+LIP),w[i]))
			along.append(Vector2(at[i],length) if not closed else Vector2(50,100))
			paint.append(c)
		if i>0 and maxf(pts[i].length(),pts[i-1].length())<=limit:
			var a = row+i*2
			ids.append_array(PackedInt32Array([a-2,a-1,a,a-1,a+1,a]))

static func spot(a,d): return Vector2(sin(a),cos(a))*d

func arc(d,from,to,wide,tint,metal=false,at=Vector2.ZERO):
	var whole = absf(to-from)>=TAU-.001
	var n = maxi(6,int(absf(to-from)*maxf(6,7+d*3.2)))
	var way = []
	for i in n+1: way.append(at+spot(lerpf(from,to,i/float(n)),d))
	stroke(way,wide,tint,metal,whole)

func ring(d,wide,tint,metal=false,at=Vector2.ZERO): arc(d,0.0,TAU,wide,tint,metal,at)

func ray(a,from,to,wide,tint,metal=false): stroke([spot(a,from),spot(a,to)],wide,tint,metal)

# A long narrow leaf: nothing at both ends, widest at `belly` of the way.
func blade(p,q,wide,tint,metal=false,belly=.3):
	var way = []
	var w = []
	for i in 13:
		var t = i/12.0
		way.append(p.lerp(q,t))
		w.append(maxf(.004,wide*(sin(t/belly*PI*.5) if t<belly else cos((t-belly)/(1.0-belly)*PI*.5)**1.25)))
	stroke(way,w,tint,metal)

func dot(p,r,tint,metal=false): stroke([p-Vector2(r,0),p+Vector2(r,0)],r,tint,metal)

# A bent line through a few points, eased round every one of them.
func curve(knots,wide,tint,metal=false,steps=7):
	var way = []
	var n = knots.size()
	for i in n-1:
		var a = knots[maxi(0,i-1)]
		var d = knots[mini(n-1,i+2)]
		for j in steps: way.append(knots[i].cubic_interpolate(knots[i+1],a,d,j/float(steps)))
	way.append(knots[-1])
	stroke(way,wide,tint,metal)

# The four signs: what is over, what returns, what is to come, what passes.
func sign_(kind,p,d,tint):
	var w = d*.055
	ring(d,w,tint,true,p)
	ring(d*1.14,w*.3,tint,true,p)
	match kind:
		0:
			for s in [-1,1]: curve([p+Vector2(0,d*.62),p+Vector2(s*d*.30,d*.05),p+Vector2(0,-d*.62)],[w,w*.4],tint,true)
		1:
			for s in [-1,1]:
				var way = []
				for i in 25: way.append(p+Vector2(-.6+.05*i,.2*s+.13*sin(i/24.0*TAU))*d)
				stroke(way,w*.8,tint,true)
		2:
			blade(p+Vector2(0,d*.66),p-Vector2(0,d*.7),w*1.5,tint,true)
			for s in [-1,1]: blade(p-Vector2(0,d*.05),p+Vector2(s*d*.44,-d*.42),w,tint,true)
		3:
			var way = []
			for i in 34: way.append(p+Vector2(-.62+i*.037,-.45*cos(i*.23)*(1.0-i/42.0))*d)
			stroke(way,[w*1.2,w*.3],tint,true)

func lay(parent,p):
	if points.is_empty(): return null
	var sheet = []
	sheet.resize(Mesh.ARRAY_MAX)
	var up = PackedVector3Array()
	up.resize(points.size())
	up.fill(Vector3.UP)
	sheet[Mesh.ARRAY_VERTEX] = points
	sheet[Mesh.ARRAY_NORMAL] = up
	sheet[Mesh.ARRAY_TEX_UV] = across
	sheet[Mesh.ARRAY_TEX_UV2] = along
	sheet[Mesh.ARRAY_COLOR] = paint
	sheet[Mesh.ARRAY_INDEX] = ids
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,sheet)
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = surface()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = 70
	parent.add_child(n)
	n.position = p
	return n
