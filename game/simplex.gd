extends Node3D
## Four corners, and the fifth. Four points as far as possible from each other
## make the simplest thing with an inside. The fifth, equally far from all of
## them, only fits in one direction more than there is room for. Until it has
## been found the figure turns like anything else; afterwards it turns through
## itself, which is what a thing looks like when it also turns in time.
const TINT = ["ff8a4a","62c0dc","9ccf6a","b8a4f0","fff2d4"]
const UNLIT = Color("9a9db4")
const S5 = 2.2360679775
const CORNERS = [[1,1,1,-1/S5],[1,-1,-1,-1/S5],[-1,1,-1,-1/S5],[-1,-1,1,-1/S5],[0,0,0,4/S5]]
var found = 0
var size = 1.0
var clock = 0.0
var dots = []
var edges = []
# How much of the fifth there is.
var fifth = 0.0
var flare = 0.0

func paint(c):
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = c
	return mat

func build(radius,thick=.030):
	size = radius/1.79
	for i in 5:
		var n = MeshInstance3D.new()
		n.mesh = SphereMesh.new()
		n.mesh.radius = thick*3.2
		n.mesh.height = thick*6.4
		n.mesh.radial_segments = 16
		n.mesh.rings = 8
		n.material_override = paint(UNLIT)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		dots.append(n)
	for i in 5:
		for j in range(i+1,5):
			var n = MeshInstance3D.new()
			n.mesh = CylinderMesh.new()
			n.mesh.top_radius = thick
			n.mesh.bottom_radius = thick
			n.mesh.height = 1.0
			n.mesh.radial_segments = 6
			n.mesh.rings = 0
			n.material_override = paint(UNLIT)
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(n)
			edges.append([n,i,j])
	tick(0.0)

static func bits(n):
	var k = 0
	for i in 4: k += (n>>i)&1
	return k

func at(i):
	var c = CORNERS[i]
	var p = Vector3(c[0],c[1],c[2])
	var w = c[3]
	# Round in the room, and, once there is a fifth, round through when.
	var a = clock*.31*fifth
	var x = p.x*cos(a)-w*sin(a)
	w = p.x*sin(a)+w*cos(a)
	p.x = x
	var b = clock*.23*fifth
	var y = p.y*cos(b)-w*sin(b)
	w = p.y*sin(b)+w*cos(b)
	p.y = y
	p = p.rotated(Vector3.UP,clock*.22).rotated(Vector3.RIGHT,.5)
	return p*size*lerpf(1.0,3.4/(3.4-w),fifth)

func tick(dt):
	clock += dt
	flare = maxf(0,flare-dt*.5)
	fifth = move_toward(fifth,float(found==15),dt*.35)
	var spots = range(5).map(at)
	for i in 5:
		var lit = found==15 if i==4 else (found>>i)&1==1
		dots[i].position = spots[i]
		dots[i].visible = i<4 or fifth>.01
		dots[i].scale = Vector3.ONE*(1.0 if i<4 else fifth)*(1.0+flare+(.14*sin(clock*2.2+i*1.9) if lit else -.35))
		dots[i].material_override.albedo_color = Color(TINT[i]).lightened(.2*flare) if lit else UNLIT
	for e in edges:
		var a = spots[e[1]]
		var b = spots[e[2]]
		var both = (found>>e[1])&1==1 and ((found>>e[2])&1==1 if e[2]<4 else found==15)
		var span = b-a
		e[0].visible = e[2]<4 or fifth>.01
		var thin = (1.0 if both else .42)*(1.0 if e[2]<4 else fifth)
		if span.length()<.001: continue
		var y = span.normalized()
		var side = y.cross(Vector3.RIGHT if absf(y.x)<.9 else Vector3.UP).normalized()
		e[0].transform = Transform3D(Basis(side*thin,span,side.cross(y)*thin),(a+b)*.5)
		e[0].material_override.albedo_color = Color(TINT[e[1]]).lerp(Color(TINT[e[2]]),.5).lightened(.25) if both else UNLIT
