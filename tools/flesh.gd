extends SceneTree
## Gives the sculpted figures soft bodies. Reads art/story/*.glb and writes
## art/story/soft/*.res: the same surfaces, weighted to a spine, elbows, a neck
## and the loose ends of hats, capes and wings. Run after sculpting:
##   godot --headless --path . -s tools/flesh.gd [names]
const Flesh = preload("res://game/flesh.gd")
const FACE = ["mouth","eye","brow","jaw","key","hand","blade","monocle","sand","foot","shell","hat","rapier"]
const DIR = "res://art/story/"

func _init():
	var asked = OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(DIR+"soft")
	for file in DirAccess.get_files_at(DIR):
		if not file.ends_with(".glb") or file.begins_with("land") or file in ["props.glb","arms.glb","rides.glb"]: continue
		if asked.is_empty() or file.get_basename() in asked: knit(file.get_basename())
	quit()

# Pieces that are not joined to one another: a sleeve, a button, a sword.
static func islands(verts,index):
	var ids = {}
	var parent = PackedInt32Array()
	var own = PackedInt32Array()
	own.resize(verts.size())
	for i in verts.size():
		var q = (verts[i]*2000).round()
		if not ids.has(q):
			ids[q] = parent.size()
			parent.append(parent.size())
		own[i] = ids[q]
	var find = func(x):
		while parent[x]!=x:
			parent[x] = parent[parent[x]]
			x = parent[x]
		return x
	for t in range(0,index.size(),3):
		var r = find.call(own[index[t]])
		for j in [1,2]: parent[find.call(own[index[t+j]])] = r
	var boxes = {}
	for i in verts.size():
		own[i] = find.call(own[i])
		if not boxes.has(own[i]): boxes[own[i]] = AABB(verts[i],Vector3.ZERO)
		boxes[own[i]] = boxes[own[i]].expand(verts[i])
	return [own,boxes]

static func furthest(verts,own,only,from=Vector3.ZERO):
	var best = from
	for i in verts.size():
		if (only==null or own[i]==only) and verts[i].distance_squared_to(from)>best.distance_squared_to(from): best = verts[i]
	return best

func knit(shape):
	var model = load(DIR+shape+".glb").instantiate()
	var out = Flesh.new()
	var nodes = {}
	for n in model.find_children("*","Node3D",true,false): nodes[String(n.name)] = n
	var trunk = AABB()
	var trunk_mesh = nodes.get("body_mesh",nodes.get("head_mesh"))
	trunk = trunk_mesh.mesh.get_aabb()
	trunk.position += trunk_mesh.get_parent().position if trunk_mesh.get_parent()!=nodes.body else Vector3.ZERO
	var low = trunk.position.y
	var high = trunk.end.y
	if nodes.has("arm_l"): high = maxf(low+.2,minf(high,nodes.arm_l.position.y+.18))
	out.spine = Vector2(lerpf(low,high,.36),lerpf(low,high,.64))
	for key in nodes:
		var n = nodes[key]
		if not n is MeshInstance3D or FACE.any(func(q): return key.begins_with(q)): continue
		var home = String(n.get_parent().name)
		var arrays = n.mesh.surface_get_arrays(0)
		var verts = arrays[Mesh.ARRAY_VERTEX]
		var found = islands(verts,arrays[Mesh.ARRAY_INDEX])
		var own = found[0]
		var boxes = found[1]
		var end = Vector3.DOWN*.3
		if home.begins_with("arm"):
			# The sleeve is the largest piece that starts at the shoulder.
			var sleeve = null
			for id in boxes:
				if boxes[id].grow(.03).has_point(Vector3.ZERO) and (sleeve==null or boxes[id].size.length()>boxes[sleeve].size.length()): sleeve = id
			end = furthest(verts,own,sleeve)
		elif home=="head": end = Vector3(0,maxf(.2,n.mesh.get_aabb().end.y),0)
		elif home=="hem": end = Vector3(0,n.mesh.get_aabb().position.y,0)
		elif home!="body": end = furthest(verts,own,null)
		out.tips[home] = end
		var names = ["hip","waist","chest"]
		if home!="body": names = ["chest",home,home+"_end"]
		elif nodes.has("arm_l"): names += ["arm_l","arm_r"]
		var bones = PackedInt32Array()
		var weights = PackedFloat32Array()
		var held = PackedByteArray()
		held.resize(verts.size()*8)
		var fixed = {}
		for id in boxes:
			var size = boxes[id].size.length()
			var middle = boxes[id].get_center()
			var hard = size<.34
			# Whatever a hand is holding goes where the hand goes.
			if home.begins_with("arm") and middle.length()>end.length()*.62: hard = true
			if hard: fixed[id] = share(home,middle,out.spine,end,nodes,trunk)
		for i in verts.size():
			var w = fixed.get(own[i])
			if w==null: w = share(home,verts[i],out.spine,end,nodes,trunk)
			for j in 4: bones.append(j if j<w.size() else 0)
			for j in 4: weights.append(w[j] if j<w.size() else 0.0)
			# Five joints reach the trunk, four at a time: the nearer arm wins.
			if w.size()>4:
				bones[bones.size()-1] = 4 if w[4]>w[3] else 3
				weights[weights.size()-1] = maxf(w[3],w[4])
			var total = 0.0
			for j in 4: total += weights[weights.size()-4+j]
			for j in 4: weights[weights.size()-4+j] /= total
			held.encode_half(i*8,verts[i].x)
			held.encode_half(i*8+2,verts[i].y)
			held.encode_half(i*8+4,verts[i].z)
			held.encode_half(i*8+6,2.0)
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
		arrays[Mesh.ARRAY_CUSTOM0] = held
		# With plainer versions for whoever stands further away.
		var draft = ImporterMesh.new()
		draft.add_surface(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},n.mesh.surface_get_material(0),key,Mesh.ARRAY_CUSTOM_RGBA_HALF<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		draft.generate_lods(25,60,[])
		var mesh = draft.get_mesh()
		out.parts[key] = mesh
		out.binds[key] = names
	var err = ResourceSaver.save(out,DIR+"soft/"+shape+".res",ResourceSaver.FLAG_COMPRESS)
	print(shape,"  parts ",out.parts.size(),"  spine ",out.spine,"  error ",err)
	model.free()

static func share(home,v,spine,end,nodes,trunk):
	if home=="body":
		var h = 1-smoothstep(spine.x-.5*(spine.y-spine.x),spine.x+.35*(spine.y-spine.x),v.y)
		var c = smoothstep(spine.y-.55*(spine.y-spine.x),spine.y+.35*(spine.y-spine.x),v.y)
		var out = [h,maxf(0,1-h-c),c]
		if nodes.has("arm_l"):
			var reach = trunk.size.x*.20
			for id in ["arm_l","arm_r"]: out.append(.42*(1-smoothstep(reach*.3,reach*1.3,v.distance_to(nodes[id].position))))
		return out
	var along = clampf(v.dot(end)/maxf(.0001,end.length_squared()),-1,2)
	if home.begins_with("arm"):
		var bend = smoothstep(.36,.64,along)
		var root_ = .55*(1-smoothstep(-.12,.2,along))
		return [root_,(1-root_)*(1-bend),(1-root_)*bend]
	if home=="head":
		var top = smoothstep(.55,1.05,along)
		var neck = .5*smoothstep(-.12,-.42,v.y) if v.y<0 else 0.0
		return [neck,(1-neck)*(1-top),(1-neck)*top]
	return [0.0,1-smoothstep(.18,.9,along),smoothstep(.18,.9,along)]
