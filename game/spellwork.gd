extends MeshInstance3D
## Batch short-lived world-space ribbons in one surface. The spine follows the
## projectile's actual path, including homing, a returning gust and dashes.
const Map = preload("res://game/chart.gd")
const INSIDE = ["fff194","efffff","fbffc3","fffafa"]
const OUTSIDE = ["d8361a","2a9ccc","7fae38","a894de"]
const MAX_TRAILS = 26
const MAX_IMPACTS = 14
var trails = {}
var impacts = []
var game
var ink = ImmediateMesh.new()
var drawing = false
var points = 0
var eye = Vector3.ZERO
var t = 0.0
var dash_id = -1
var dashing = false

func setup(world):
	game = world
	mesh = ink
	var paint = ShaderMaterial.new()
	paint.shader = preload("res://art/silk.gdshader")
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func reset():
	trails.clear()
	impacts.clear()
	ink.clear_surfaces()
	dashing = false
	points = 0

func track(id,pos,el,width,duration,gold=false):
	if not trails.has(id):
		if trails.size()>=MAX_TRAILS: return
		trails[id] = {"pts":[],"el":el,"size":width,"span":duration,"gold":gold}
	var path = trails[id]
	if path.pts.size()>=16: path.pts.pop_back()
	path.pts.push_front([pos,t])

func hit(where,el,size=1.0,glow=false):
	if game.saga.active:
		game.flair.release(where,el,size,glow)
		return
	if impacts.size()>=MAX_IMPACTS: impacts.pop_front()
	impacts.append({"p":where,"el":el,"age":0.0,"life":[.41,.5,.63,.46][el],"r":size,"glow":glow})

func point(p,c,x):
	if not drawing:
		drawing = true
		ink.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	ink.surface_set_uv(Vector2(x,0))
	ink.surface_set_color(c)
	ink.surface_add_vertex(p)
	points += 1

func strip(a,b,c,d,start,end):
	point(a,start,0)
	point(b,start,1)
	point(c,end,0)
	point(c,end,0)
	point(b,start,1)
	point(d,end,1)

func swish(id):
	var path = trails[id]
	var samples = path.pts
	while not samples.is_empty() and t-samples.back()[1]>=path.span: samples.pop_back()
	if samples.is_empty():
		trails.erase(id)
		return
	if samples.size()<2: return
	var old = Vector3.ZERO
	var span = Vector3.ZERO
	var first = Color("fff9ad") if path.gold else Color(INSIDE[path.el])
	var last = Color("ffac26") if path.gold else Color(OUTSIDE[path.el])
	var prev = first
	for i in samples.size():
		var phase = clampf((t-samples[i][1])/path.span,0.0,1.0)
		var p = samples[i][0]
		var direction = samples[mini(i+1,samples.size()-1)][0]-samples[maxi(i-1,0)][0]
		if direction.length_squared()<.000001: continue
		var across = direction.cross(eye-p).normalized()
		if across.dot(span)<0: across *= -1
		var now = across*path.size*(1.0-phase*phase)*(.55 if game.saga.active else 1.0)
		if path.el==0: p += Vector3.UP*(phase*.29)
		if path.el==1: p += Vector3.UP*(sin(phase*7.4+t*4)*phase*.086)
		if path.el==3: p += across*(sin(phase*6.7+t*15)*phase*.15)
		var paint = first.lerp(last,smoothstep(.0,.71,phase))
		paint.a = .9*(1.0-smoothstep(.17,1.0,phase))
		if span.length_squared()>.000001:
			strip(old-span,old+span,p-now,p+now,prev,paint)
			if not game.low and id>=0 and path.size>.12:
				strip(old-span*.14,old+span*.14,p-now*.14,p+now*.14,Color(first,prev.a),Color(first,paint.a))
		old = p
		span = now
		prev = paint

func radial(pos,el,u,size,bright):
	var main = Color("ffcf59") if bright else Color(OUTSIDE[el])
	var light = Color("fffada") if bright else Color(INSIDE[el])
	var fade = 1.0-smoothstep(.32,1.0,u)
	var travel = 1.0-pow(1-u,3)
	var radius = size*travel
	var spans = [7,5,6,3][el]
	var segments = 5 if game.low else 10
	for j in spans:
		var angle = float(j)*TAU/spans
		var w = (.33+.48*sqrt(u))*radius
		var start = Vector3.ZERO
		var across = Vector3.ZERO
		var color = main
		for k in segments+1:
			var f = float(k)/segments
			var h = 0.0
			var r = 0.0
			var spin = angle
			var thickness = .0
			match el:
				0:
					# Separate swept tongues spring upward at slightly different rates.
					spin += u*2.67+f*.61
					r = radius*(.36+.86*sin(f*1.75))
					h = size*(u*.33+f*travel*(1.01+.26*cos(3*j))-u*u*.48)
					thickness = .154*radius*pow(1.0-f,.61)*fade
				1:
					# Breaking wavelets lean forward, then fall back into droplets.
					spin += f*1.04+u*.74
					r = radius*(1.22+.082*sin(f*PI))
					h = size*(.13+.91*sin(f*PI)*sin(u*PI))-.16*u
					thickness = w*(.19+.18*sin(f*PI))*fade
				2:
					# Unfurl pointed leaves from a tighter crown.
					spin -= .41*f
					r = radius*(.36+.98*f)
					h = size*(.075+travel*(sin(f*2.1)*(.76+.36*cos(j*3))+.77*f*(1.0-u)))
					thickness = radius*.33*sin(PI*f)*fade
				3:
					spin -= 2.45*f+u*4.6
					r = radius*(1.31-.34*f)
					h = size*(-.21+.92*f+.57*u)
					thickness = .135*radius*sin(PI*f)*fade
			var dir = Vector3(cos(spin),0,sin(spin))
			var next = pos+dir*r+Vector3.UP*h
			var side = (Vector3.UP if el in [1,3] else dir.cross(Vector3.UP))*thickness
			var tint = main.lerp(light,f)
			tint.a = fade*.9
			if k: strip(start-across,start+across,next-side,next+side,color,tint)
			start = next
			across = side
			color = tint

func turn(pos,el,phase,charge):
	var width = .06 if charge else .104
	var size = (.55+.48*(1.0-phase)) if charge else (.57+.42*sin(phase*PI))
	var loops = 2 if game.low else 3
	for j in loops:
		var a = TAU*j/loops+t*(6.3 if charge else 10.43)
		var prev = Vector3.ZERO
		var side = Vector3.ZERO
		var color = Color(Map.COLORS[el])
		for k in 10:
			var f = k/9.0
			var angle = a-1.76*f
			var tip = pos+Vector3(cos(angle),0,sin(angle))*size
			tip.y += (1 if charge else .17+phase*1.92)+.24*sin(angle+phase*5.1)-.31*f
			var fade = phase if charge else sin(phase*PI)
			var now = Vector3.UP*width*fade*(1.0-f)
			var dye = Color(INSIDE[el]).lerp(Color(OUTSIDE[el]),f)
			dye.a = (.83-.44*f)*fade
			if k: strip(prev-side,prev+side,tip-now,tip+now,color,dye)
			prev = tip
			side = now
			color = dye

func tick(dt):
	t += dt
	ink.clear_surfaces()
	drawing = false
	points = 0
	eye = game.camera.position
	if game.dash>0:
		if not dashing: dash_id -= 2
		var axis = game.lunge.cross(Vector3.UP).normalized()
		for j in 2:
			var p = game.player.position+axis*(j*2-1)*.37+Vector3.UP*(.67+j*.41+game.spirit.position.y)
			track(dash_id-j,p,game.element,.094,.133)
	dashing = game.dash>0
	for id in trails.keys(): swish(id)
	for i in range(impacts.size()-1,-1,-1):
		var fx = impacts[i]
		fx.age += dt
		if fx.age>=fx.life:
			impacts.remove_at(i)
			continue
		radial(fx.p,fx.el,fx.age/fx.life,fx.r,fx.glow)
	var pos = game.player.position+Vector3.UP*game.spirit.position.y
	if game.spirit.turning>0: turn(pos,game.element,1-game.spirit.turning/.45,false)
	elif game.spirit.charge>.1: turn(pos,game.element,game.spirit.charge,true)
	if drawing: ink.surface_end()
