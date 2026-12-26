extends MultiMeshInstance3D
## Fixed storage for the small moving lights. Erase by swapping in the last live
## slot, so only the active prefix is simulated, uploaded and drawn.
const CAPACITY := 272
var count := 0
var positions := PackedVector3Array()
var velocities := PackedVector3Array()
var sizes := PackedFloat32Array()
var lifetimes := PackedFloat32Array()
var ages := PackedFloat32Array()
var colors := PackedColorArray()
var stretch := PackedFloat32Array()

func setup(kit):
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = kit.meshes.pebble
	multimesh.instance_count = CAPACITY
	multimesh.visible_instance_count = 0
	material_override = ShaderMaterial.new()
	material_override.shader = preload("res://art/mote.gdshader")
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Consecutive occupants of the same slot may be on different islands.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	positions.resize(CAPACITY)
	velocities.resize(CAPACITY)
	sizes.resize(CAPACITY)
	lifetimes.resize(CAPACITY)
	ages.resize(CAPACITY)
	colors.resize(CAPACITY)
	stretch.resize(CAPACITY)

func reset():
	count = 0
	multimesh.visible_instance_count = 0

func emit(p:Vector3,tint,velocity:Vector3,size:float,duration:float,ratio:float):
	if count>=CAPACITY or duration<=0: return
	positions[count] = p
	velocities[count] = velocity
	sizes[count] = size
	lifetimes[count] = duration
	stretch[count] = ratio
	ages[count] = 0.0
	colors[count] = Color(tint)
	multimesh.set_instance_color(count,colors[count])
	count += 1

func tick(dt:float):
	var i := 0
	while i<count:
		ages[i] += dt
		if ages[i]>=lifetimes[i]:
			count -= 1
			if i<count:
				ages[i] = ages[count]
				lifetimes[i] = lifetimes[count]
				sizes[i] = sizes[count]
				positions[i] = positions[count]
				velocities[i] = velocities[count]
				colors[i] = colors[count]
				stretch[i] = stretch[count]
				multimesh.set_instance_color(i,colors[i])
			continue
		var t := ages[i]/lifetimes[i]
		velocities[i] += Vector3.DOWN*(5.0*dt)
		positions[i] += velocities[i]*dt
		var width := sizes[i]*(1.0-t*t)
		var axes := Basis.IDENTITY
		if stretch[i]>1 and velocities[i].length_squared()>.001:
			axes = Basis(Quaternion(Vector3.UP,velocities[i].normalized()))
		multimesh.set_instance_transform(i,Transform3D(axes.scaled_local(Vector3(1,stretch[i],1)*width),positions[i]))
		i += 1
	multimesh.visible_instance_count = count
