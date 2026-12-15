extends RefCounted
## Local terrain, a shallow watercourse and clustered understory.
const Map = preload("res://game/chart.gd")
const TURF = ["79b45d","5ea99a","83ad67","7db798","615b80"]
const PATHS = [
	["f0c597","deb17e","eac192","ce916e"],
	["b9875b","daab79","e9c79a","af6d53"],
	["e6d6b0","e3bac3","c9aca3","f6deb8"],
	["efe5ce","d6d8c4","ccc2a4","b2bdb9"],
	["705c79","624765","847195","9e7371"]]
const GRASSES = [
	["529257","99bc4e","37916a","6bb653"],
	["239887","7cd1a2","47ab91","369488"],
	["a4c85c","347962","68a764","7cc565"],
	["cabb59","68b58d","68ab85","ddd17a"],
	["70678f","533666","926198","527683"]]
const BLOSSOMS = [
	["fff2c0","ffad5e","f26e64"],["ffe4bf","fba37f","fff5e9"],
	["ffd9ef","ffc3dc","f087be"],["fff5cf","c5c7ff","fffde4"],["f69092","d18bf3","8ce1d5"]]
var kit
var surfaces = []
var rng = RandomNumberGenerator.new()

func build(land,i):
	kit = land.kit
	rng.seed = 40244+117*i
	var c = Map.CENTERS[i]
	var r = Map.RADII[i]
	var floor_mesh = MeshInstance3D.new()
	land.add_child(floor_mesh)
	floor_mesh.position = c
	floor_mesh.mesh = hill_mesh(i,r)
	surfaces.append(floor_mesh.mesh)
	floor_mesh.material_override = kit.material(TURF[i],2)
	floor_mesh.visibility_range_end = 89
	if i==0: stream(land)
	road(i,c,r)
	understory(i,c,r)
	kit.flush(land)

func hill_mesh(i,radius):
	var vertices = PackedVector3Array([Vector3.ZERO])
	var normals = PackedVector3Array([Vector3.UP])
	var indices = PackedInt32Array()
	var steps = 43 if i!=4 else 3
	var slices = 128 if i!=4 else 64
	for j in range(1,steps+1):
		var inner = vertices.size()-slices
		var ring = vertices.size()
		for k in slices:
			var a = TAU*k/slices
			var r = radius*j/steps
			if j==steps: r+=.216*sin(a*9)+.177*cos(a*17)
			var x = r*cos(a)
			var z = r*sin(a)
			var y = Map.relief(i,x,z)
			vertices.append(Vector3(x,y,z))
			var slope = Vector3(y-Map.relief(i,x+.08,z),.08,y-Map.relief(i,x,z+.08))
			normals.append(slope.normalized())
			var n = (k+1)%slices
			if j==1: indices.append_array(PackedInt32Array([0,ring+k,ring+n]))
			else: indices.append_array(PackedInt32Array([inner+k,ring+k,ring+n,inner+k,ring+n,inner+n]))
	return surface(vertices,normals,indices)

func surface(vertices,normals,indices):
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var result = ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result

func stream(land):
	var vertices = PackedVector3Array()
	var normals = PackedVector3Array()
	var indices = PackedInt32Array()
	for j in 81:
		var z = -9.77+j*.245
		var x = Map.stream_x(z)
		var pos = Vector3(x,-.026,z)
		for sign_x in [-1,1]:
			var p = pos+Vector3.RIGHT*sign_x*(1.13+.07*cos(z))
			vertices.append(p)
			normals.append(Vector3.UP)
			if j%3==0:
				var rock = Map.on_land(0,Vector3(p.x,0,z))
				kit.add("HewnStone",rock,Vector3(.34,.21,.40)*rng.randf_range(.57,1.44),"699489",2,Vector3(0,z,0))
			if j%8==3:
				kit.add("Reeds",Map.on_land(0,Vector3(p.x,0,z)),Vector3.ONE*.72,"7cbb75",8)
		if j>0:
			var k = j*2
			indices.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))
	var water = MeshInstance3D.new()
	land.add_child(water)
	water.mesh = surface(vertices,normals,indices)
	water.material_override = kit.material("36b6c4",7)
	water.visibility_range_end = 67
	water.cast_shadow = 0
	# A spillway from a bronze bell pours into the north end of the creek.
	var spring = Vector3(Map.stream_x(-9),0,-9)
	var mouth = spring+Vector3.UP*2.63
	land.blocks.append([spring-Vector3.BACK*.58,1.04,3.16])
	for side in [-1,1]:
		var pier = spring+Vector3(side*1.05,1.14,-.4)
		kit.add("Colonnade",pier,Vector3(.68,2.94,.68),"406677",6)
		kit.add("ChaliceBell",pier+Vector3.UP*1.57,Vector3(.78,.64,.78),"d89446",6,Vector3(PI,0,0))
		kit.add("bud",pier+Vector3.UP*1.96,Vector3.ONE*.32,"ffcd6a",1)
	kit.add("HewnStone",mouth-Vector3(0,1.24,.67),Vector3(2.46,3.44,1.4),"40586d",6)
	kit.add("box",mouth,Vector3(2.58,.28,1.12),"b97d49",6)
	for j in 9:
		var x = (j-4)*.14
		kit.add("box",spring+Vector3(x,1.38,.56+.06*cos(j*3)),Vector3(.164,2.78,.214),["69e3ee","46b7d8","a1ffff"][j%3],4)
		kit.add("bud",spring+Vector3(x,.054,.63+.12*cos(j)),Vector3(.42,.27,.48),"dffff9",1)
	kit.add("hoop",spring+Vector3(0,.01,.83),Vector3(1.44,.23,.82),"bdf4ed",1)
	for j in 5:
		var x = Map.stream_x(1.3)+(j-2)*.48
		kit.add("PathStone",Vector3(x,-.063,1.3+sin(j*2)*.25),Vector3(.58,.13,.63),"6e9c99",2,Vector3(0,j,0))

func road(i,c,r):
	var trail = Map.forward(i) if i<4 else Vector3.FORWARD
	for j in range(-int(r),int(r)):
		if i==4 and abs(j)<9: continue
		var dir = trail if j>=0 else (Map.forward(i-1) if i else Vector3.FORWARD)
		var mid = c+dir*j+Vector3.RIGHT*sin(j*.48)*.39
		if mid.distance_to(c)>r-.7: continue
		var paving = 3 if i in [0,3] else 2
		for k in paving:
			var p = mid+Vector3((k-(paving-1)*.5)*1.12,0,rng.randf_range(-.12,.12))
			var width = rng.randf_range(1.22,1.47)
			var tilt = Vector3(rng.randf_range(-.022,.022),rng.randf_range(-.31,.31),.0)
			kit.add("PathStone",Map.on_land(i,p),Vector3(width,rng.randf_range(.087,.127),1.28),PATHS[i][rng.randi()%4],2,tilt)
			if k==0 and j%4==0:
				kit.add("box",p+Vector3.UP*.072,Vector3(.17,.015,.17),"e6a95e",0,Vector3(0,PI/4,0))

func understory(i,c,r):
	var patch_count = [175,124,184,203,62][i]
	for j in patch_count:
		var patch = c+Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)*sqrt(rng.randf())*(r-.75)
		var large = (patch-c).length()>r*.65
		var color = GRASSES[i][rng.randi()%4]
		var blossom = BLOSSOMS[i][rng.randi()%3]
		for k in range(10 if large else 7):
			var a = rng.randf()*TAU
			var p = patch+Vector3.RIGHT.rotated(Vector3.UP,a)*sqrt(rng.randf())*1.29
			var q = p-c
			if absf(q.z)>r-3 and absf(q.x)<4.2: continue
			if i==0 and absf(q.x)>9.0 and absf(q.z-Map.DOCK.z)<1.6: continue
			if i in [1,2,3] and q.x*Map.side(i).x>r-2.6 and absf(q.z-2.6)<1.65: continue
			if q.length()>r-.22 or absf(q.x)<1.63: continue
			if i==4 and q.length()<10.65: continue
			if i==1 and Vector2(absf(q.x)-6.25,q.z+1).length()<3.38: continue
			if i==0 and absf(q.x-Map.stream_x(q.z))<.99: continue
			p = Map.on_land(i,p)
			var s = rng.randf_range(.25,.51)*(1.0 if large else .72)
			if i==3: s *= 1.3
			if k==0 and large and j%2==0:
				kit.add("TeaBush",p,Vector3(1,.88,1)*rng.randf_range(.81,1.43),color,8,Vector3(0,a,0))
			elif k<=2 and j%3==0:
				var h = s*.74
				kit.add("GrassFan",p,Vector3(.6,h,.6),color,8,Vector3(0,a,0))
				kit.add("StarBloom",p+Vector3.UP*h*.65,Vector3.ONE*(.17+s*.43),blossom,9,Vector3(.16,a,-.11))
				kit.add("pebble",p+Vector3.UP*(h*.65+.032),Vector3(.091,.075,.091),"ffcd68",1)
			else:
				kit.add("GrassFan",p,Vector3(1.3,1,1.3)*s,color,8,Vector3(0,a,0))
