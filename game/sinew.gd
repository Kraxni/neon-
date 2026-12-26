extends RefCounted
## The soft body under a sculpted figure. The poses are still written on the
## loose joints (body, head, arms, capes); this spreads them over a spine,
## elbows and trailing ends, and lets every loose end arrive a moment late.
## tools/flesh.gd weighs the surfaces.
const DIR = "res://art/story/soft/%s.res"
# How much of a body bends. Clocks, trains and glass keep most of their shape.
const GIVE = {"boss_gnomon":.10,"boss_procession":.12,"boss_hush":.6,"boss_omission":.7,"boss_second":.55,"boss_minute":.6,"boss_hour":.6,"foe_glass":.5,"foe_spiller":.35,"foe_beetle":.2,"foe_fuse":.3,"foe_knight":.55,"foe_popper":.12,"foe_stoker":.2,"foe_metronome":.10,"foe_cock":.5}
# Spring, damping, and the furthest a loose end may stray, in radians.
const LOOSE = {"spine":[150.0,15.0,.34],"arm":[210.0,17.0,.55],"head":[170.0,11.0,.20],"cape":[46.0,6.5,.85],"wing":[190.0,15.0,.45],"tip":[90.0,9.0,.6],"hem":[60.0,7.0,.42],"tail":[70.0,7.0,.8],"crest":[90.0,7.0,.5],"ribbon":[40.0,5.0,1.1],"flame":[120.0,8.0,.6],"canopy":[200.0,18.0,.12]}
const FLOPPY = {"foe_inkling":.42,"foe_blot":.26,"boss_hush":.2}
static var shelf = {}
static var skins = {}
var shape = ""
var frame
var rig: Skeleton3D
var body
var trunk
var spine = Vector2.ZERO
var home = Vector3.ZERO
var give = 1.0
var bones = {}
var ends = []
# Extra bend at the elbows, for poses that need one: radians, and how far in.
var fold = [.18,.18]
var tuck = [0.0,0.0]
var folded = [.18,.18]
var tucked = [0.0,0.0]
var sway = Vector3.ZERO
var ghost = null
var speed = Vector3.ZERO

# One loose end: a joint, what it hangs from and where its tip is.
class End:
	var id = ""
	var node
	var fore
	var root = Vector3.ZERO
	var tip = Vector3.ZERO
	var spring = []
	var at = null
	var drift = Vector3.ZERO
	var bone = -1
	var bone_end = -1
	var side = -1

static func fits(shape_):
	if not shelf.has(shape_): shelf[shape_] = load(DIR%shape_) if ResourceLoader.exists(DIR%shape_) else null
	return shelf[shape_]!=null

# Takes over the bending parts of a model whose joints are already listed.
func wear(shape_,joints):
	if not fits(shape_): return false
	shape = shape_
	var flesh = shelf[shape]
	give = GIVE.get(shape,1.0)
	spine = flesh.spine
	body = joints.body
	home = body.position
	frame = body.get_parent()
	rig = Skeleton3D.new()
	rig.name = "Sinew"
	frame.add_child(rig)
	# Everything above the waist rides on the chest.
	trunk = Node3D.new()
	trunk.name = "trunk"
	body.add_child(trunk)
	for child in body.get_children():
		var id = String(child.name)
		if child!=trunk and not child is MeshInstance3D and not id in ["hem","tail","foot_l","foot_r","sand"]: child.reparent(trunk,false)
	for id in ["hip","waist","chest"]: bone(id,home)
	for id in flesh.tips:
		if id=="body": continue
		var node = joints[id]
		var e = End.new()
		e.id = id
		e.node = node
		var tip = flesh.tips[id]
		var kind = id.get_slice("_",0)
		e.tip = tip
		e.root = tip*(.5 if kind=="arm" else (.55 if id=="head" else .2))
		e.spring = LOOSE.get(kind,LOOSE.tail).duplicate()
		if id=="head": e.spring[2] = FLOPPY.get(shape,.16)*give
		if kind=="arm":
			e.side = 0 if id.ends_with("_l") else 1
			e.fore = Node3D.new()
			e.fore.name = "fore"+id.trim_prefix("arm")
			for child in node.get_children():
				if not child is MeshInstance3D: child.reparent(e.fore,false)
			node.add_child(e.fore)
			joints["fore"+id.trim_prefix("arm")] = e.fore
		var place = place_of(node)
		e.bone = bone(id,place)
		e.bone_end = bone(id+"_end",place)
		ends.append(e)
	for key in flesh.parts:
		var n = joints[key]
		var place = place_of(n)
		n.mesh = flesh.parts[key]
		n.skin = bind(shape,key,flesh.binds[key],place)
		n.reparent(rig,false)
		n.transform = Transform3D.IDENTITY
		n.skeleton = NodePath("..")
		n.extra_cull_margin = .6
	# Bones move once a tick, so whatever is pinned to them must as well.
	body.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	rig.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	settle()
	return true

func place_of(node):
	var p = Vector3.ZERO
	while node!=frame:
		p += node.position
		node = node.get_parent()
	return p

func bone(id,place):
	var i = rig.add_bone(id)
	rig.set_bone_rest(i,Transform3D(Basis.IDENTITY,place))
	bones[id] = i
	return i

func bind(shape_,key,names,place):
	var name_key = shape_+":"+key
	if not skins.has(name_key):
		var s = Skin.new()
		for id in names: s.add_named_bind(id,Transform3D(Basis.IDENTITY,place-rig.get_bone_rest(bones[id]).origin))
		skins[name_key] = s
	return skins[name_key]

func settle():
	ghost = null
	for e in ends: e.at = null
	tick(0.0)

static func turned(at,basis): return Transform3D(basis,at-basis*at)

# Bends a loose end towards where it was a moment ago.
func trail(e,rigid,dt):
	var root_ = rigid*e.root
	var goal = rigid*e.tip
	if e.at==null or goal.distance_to(e.at)>2.5 or dt<=0:
		if e.at==null or dt>0:
			e.at = goal
			e.drift = Vector3.ZERO
			return Basis.IDENTITY
	else:
		var step = minf(dt,.03)
		e.drift += ((goal-e.at)*e.spring[0]-e.drift*e.spring[1])*step
		e.at += e.drift*step
	var a = rigid.basis.inverse()*(goal-root_)
	var b = rigid.basis.inverse()*(e.at-root_)
	if a.length()<.01 or b.length()<.01: return Basis.IDENTITY
	a = a.normalized()
	b = b.normalized()
	var axis = a.cross(b)
	if axis.length()<.0001: return Basis.IDENTITY
	var angle = minf(a.angle_to(b),e.spring[2]*1.6)
	# Soft stop: the further it strays, the harder it is held.
	return Basis(axis.normalized(),e.spring[2]*tanh(angle/e.spring[2]))

func tick(dt):
	if not is_instance_valid(rig): return
	var world = frame.global_transform
	var rot = body.rotation
	var size = body.scale
	# The hips keep their feet; the chest takes the whole of the pose.
	var held = Vector3(clampf(rot.x*.62,-.5,.5),clampf(rot.y*.55,-.6,.6),clampf(rot.z*.62,-.4,.4))*give
	var head = body.transform*Vector3(0,spine.y*1.6+.5,0)
	var goal = world*head
	if ghost==null or goal.distance_to(ghost)>2.5:
		ghost = goal
		speed = Vector3.ZERO
	elif dt>0:
		var step = minf(dt,.03)
		var s = LOOSE.spine
		speed += ((goal-ghost)*s[0]-speed*s[1])*step
		ghost += speed*step
	var tall = maxf(.4,(goal-world*(body.transform*Vector3(0,spine.x,0))).length())
	var slip = (world.basis*body.transform.basis).orthonormalized().transposed()*(ghost-goal)/tall
	var most = LOOSE.spine[2]*give
	sway = Vector3(most*tanh(slip.z*give/most),0,-most*tanh(slip.x*give/most))
	var hip = Transform3D(Basis.from_euler(rot-held).scaled_local(size),body.position)
	var waist = hip*turned(Vector3(0,spine.x,0),Basis.from_euler(held*.5+sway*.45))
	var chest = waist*turned(Vector3(0,spine.y,0),Basis.from_euler(held*.5+sway*.55))
	rig.set_bone_pose(bones.hip,hip)
	rig.set_bone_pose(bones.waist,waist)
	rig.set_bone_pose(bones.chest,chest)
	trunk.transform = body.transform.affine_inverse()*chest
	for e in ends:
		var place = e.node.transform
		var up = e.node.get_parent()
		while up!=frame:
			place = (chest if up==trunk else up.transform)*place
			if up==trunk: break
			up = up.get_parent()
		var bend = trail(e,world*place,dt)
		if e.side>=0:
			var i = e.side
			var k = 1-exp(-dt*9)
			folded[i] = lerpf(folded[i],fold[i],k)
			tucked[i] = lerpf(tucked[i],tuck[i],k)
			bend = Basis.from_euler(Vector3(-folded[i],0,(1-2*i)*tucked[i]))*bend
			var low = turned(e.root,bend)
			e.fore.transform = low
			rig.set_bone_pose(e.bone,place)
			rig.set_bone_pose(e.bone_end,place*low)
		else:
			rig.set_bone_pose(e.bone,place)
			rig.set_bone_pose(e.bone_end,place*turned(e.root,bend))
