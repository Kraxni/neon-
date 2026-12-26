extends RefCounted
## One stroke of lightning: a long crooked line, thinner as it comes down, and a
## few that lose their way.
const INK = preload("res://art/bolt.gdshader")

static func strike(world,p,lens):
	var away = (p-lens)*Vector3(1,0,1)
	away = away.normalized() if away.length()>.1 else Vector3.FORWARD
	var node = MeshInstance3D.new()
	var tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# It comes from behind the place it hits, seen from here.
	var trunk = crook(away*5.5+Vector3(world.rnd(-2.5,2.5),16,world.rnd(-1.0,1.0)),Vector3.ZERO,1.5,5,world)
	lay(tool,trunk,.62,.34)
	for k in 4:
		var i = int(world.rnd(5,24))
		var out = (Vector3(world.rnd(-1,1),world.rnd(-1.1,-.35),world.rnd(-1,1))).normalized()*world.rnd(2.2,4.6)
		lay(tool,crook(trunk[i],trunk[i]+out,.55,3,world),.30,.05)
	node.mesh = tool.commit()
	node.material_override = ShaderMaterial.new()
	node.material_override.shader = INK
	node.extra_cull_margin = 1.0
	node.cast_shadow = 0
	world.add_child(node)
	node.position = p
	return node

# Halve it again and again, each middle a little out of line.
static func crook(a,b,sway,times,world):
	var line = [a,b]
	for t in times:
		var next = [line[0]]
		for i in line.size()-1:
			next.append((line[i]+line[i+1])*.5+Vector3(world.rnd(-1,1),world.rnd(-.35,.35),world.rnd(-1,1))*sway)
			next.append(line[i+1])
		line = next
		sway *= .52
	return line

static func lay(tool,line,from,to):
	var last = line.size()-1
	for i in last:
		var a = i/float(last)
		var b = (i+1)/float(last)
		var ways = [(line[mini(i+1,last)]-line[maxi(i-1,0)]).normalized(),(line[mini(i+2,last)]-line[i]).normalized()]
		for c in [[0,-1],[0,1],[1,1],[0,-1],[1,1],[1,-1]]:
			tool.set_normal(ways[c[0]])
			tool.set_uv(Vector2(c[1],lerpf(a,b,c[0])))
			tool.set_uv2(Vector2(lerpf(from,to,lerpf(a,b,c[0])),0))
			tool.add_vertex(line[i+c[0]])
