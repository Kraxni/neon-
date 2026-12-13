extends Node3D

const ELEMENTS = ["Fire", "Water", "Nature", "Wind"]
const COLORS = ["ff824f", "58caff", "baf45f", "dab1ff"]
const HOME_ANGLE = PI / 4
var camera := Camera3D.new()
var focus := Vector3.ZERO
var yaw := HOME_ANGLE
var target_yaw := HOME_ANGLE
var zoom := 14.0
var player := Node3D.new()
var spirit := Node3D.new()
var mantle: MeshInstance3D
var crystals := []
var lit := [false,false,false,false]
var element := 0
var speed := Vector3.ZERO
var jump := 0.0
var dash := 0.0
var cooldown := 0.0
var elapsed := 0.0
var hud := Label.new()
var hint := Label.new()

func shape(parent, pos, size, tint, top = -1.0, glow = false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if top < 0:
		var ball := SphereMesh.new()
		ball.radial_segments = 9
		ball.rings = 4
		node.mesh = ball
		size.y *= 0.5
	else:
		var column := CylinderMesh.new()
		column.radial_segments = 9
		column.top_radius = top
		column.bottom_radius = 0.5
		column.height = 1
		node.mesh = column
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	if glow:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override = mat
	parent.add_child(node)
	node.position = pos
	node.scale = size
	return node

func disc(pos, width, height, color):
	return shape(self,pos,Vector3(width,height,width),color,0.5)

func _ready():
	RenderingServer.set_default_clear_color(Color("12223d"))
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-54,-32,0)
	sun.shadow_enabled = true
	sun.light_energy = 1.5
	var sky := Environment.new()
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("bfdbff")
	sky.ambient_light_energy = 0.55
	add_child(camera)
	camera.environment = sky
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = zoom
	update_camera(1)
	disc(Vector3.DOWN*1.1,23,1.8,"263955")
	disc(Vector3.DOWN*0.15,23.2,0.3,"33766b")
	disc(Vector3.ZERO,6,0.04,"bdab74")
	disc(Vector3.UP*0.025,5.7,0.04,"516877")
	disc(Vector3.UP*0.05,4.8,0.04,"364e62")
	seed(42)
	for i in 40:
		var dir = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/40)
		var p = dir*randf_range(9.5,10.4)
		var h = randf_range(0.7,2.2)
		shape(self,p,Vector3(1.7,h,1.7),"254f57")
		if i%3 == 0:
			for j in 3:
				shape(self,p+Vector3.UP*(h+j*0.55),Vector3.ONE*(2.3-j*0.42),["194653","206259","2e8770"][j],0)
		for j in 5:
			var q = dir*randf_range(7.9,9.4)+Vector3.UP*0.12
			shape(self,q,Vector3(0.17,randf_range(0.3,0.8),0.17),"85b76d",0)
	for i in 4:
		var dir = Vector3.RIGHT.rotated(Vector3.UP,i*PI/2)
		var p = dir*5
		for j in 4:
			disc(dir*(3.15+j*0.37),0.31,0.08,"b9ab87")
		disc(p,2.3,0.14,"293749")
		disc(p,1.95,0.18,COLORS[i])
		disc(p,1.73,0.21,"435364")
		var crystal = Node3D.new()
		add_child(crystal)
		crystal.position = p+Vector3.UP
		for sign_y in [-1,1]:
			var tip = shape(crystal,Vector3.UP*sign_y*0.32,Vector3(0.72,0.64,0.72),COLORS[i],0)
			if sign_y < 0:
				tip.rotation.x = PI
		crystals.append(crystal)
		var label = Label3D.new()
		add_child(label)
		label.position = p+Vector3.UP*2
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.text = ELEMENTS[i]
		label.font_size = 32
		label.pixel_size = 0.009
		label.modulate = Color(COLORS[i])
	add_child(player)
	player.add_child(spirit)
	shape(player,Vector3.UP*0.09,Vector3(0.85,0.02,0.68),"1b283d")
	mantle = shape(spirit,Vector3.UP*0.48,Vector3(0.92,0.72,0.92),COLORS[0],0.19)
	shape(spirit,Vector3.UP,Vector3(0.94,0.87,0.84),"fff1ce")
	shape(spirit,Vector3(0,1.04,0.27),Vector3(0.78,0.71,0.5),"172138")
	for side in [-1,1]:
		shape(spirit,Vector3(side*0.14,1.13,0.49),Vector3(0.085,0.21,0.07),"fff6ca",-1,true)
		shape(spirit,Vector3(side*0.3,1.41,0),Vector3(0.21,0.57,0.24),"fff1ce",0).rotation.z = -side*0.45
	spirit.rotation.y = yaw
	for label in [hud,hint]:
		add_child(label)
		label.add_theme_font_size_override("font_size",19)
		label.add_theme_color_override("font_outline_color",Color("122035"))
		label.add_theme_constant_override("outline_size",7)
		label.position = Vector2(24,22)
	hint.position.y = 663
	hint.text = "WASD  Move     Space  Jump     Shift  Dash     Q / E  Rotate     Wheel  Zoom     C  Reset view"

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = maxf(10,zoom-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = minf(18,zoom+1)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_Q: target_yaw -= PI/4
			KEY_E: target_yaw += PI/4
			KEY_C:
				target_yaw = HOME_ANGLE
				zoom = 14
			KEY_SPACE:
				if spirit.position.y <= 0: jump = 7
			KEY_SHIFT:
				if cooldown <= 0:
					dash = 0.15
					cooldown = 0.6
					speed = spirit.basis.z*15
			KEY_R: get_tree().reload_current_scene()
		if event.physical_keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
			element = event.physical_keycode-KEY_1
			mantle.material_override.albedo_color = Color(COLORS[element])

func update_camera(dt):
	var weight = 1-exp(-10*dt)
	yaw = lerp_angle(yaw,target_yaw,weight)
	camera.size = lerpf(camera.size,zoom,weight)
	focus = focus.lerp(player.position,weight)
	camera.position = focus+Vector3(0,20,16).rotated(Vector3.UP,yaw)
	camera.look_at(focus)

func axis(a,b):
	return int(Input.is_physical_key_pressed(a))-int(Input.is_physical_key_pressed(b))

func _physics_process(dt):
	elapsed += dt
	dash -= dt
	cooldown -= dt
	var move = Vector3(axis(KEY_D,KEY_A),0,axis(KEY_S,KEY_W)).normalized().rotated(Vector3.UP,yaw)
	if dash <= 0:
		speed = speed.move_toward(move*5,dt*42)
		if move.length_squared() > 0:
			spirit.rotation.y = atan2(move.x,move.z)
	player.position = (player.position+speed*dt).limit_length(7.7)
	jump -= 21*dt
	spirit.position.y = maxf(0,spirit.position.y+jump*dt)
	if spirit.position.y == 0: jump = 0
	mantle.position.y = 0.48+0.04*sin(elapsed*5)
	update_camera(dt)
	for i in 4:
		var gem = crystals[i]
		gem.position.y = 1+0.12*sin(elapsed*3+i)
		gem.rotate_y(dt)
		if i == element and not lit[i] and player.position.distance_to(gem.position*Vector3(1,0,1)) < 1.2:
			lit[i] = true
			gem.visible = false
			for j in 12:
				var p = gem.position*Vector3(1,0,1)+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/12)
				shape(self,p+Vector3.UP*0.2,Vector3.ONE*0.17,COLORS[i],-1,true)
	hud.text = "ELEMENTA    /    Match the shrines    %d / 4\n1 Fire     2 Water     3 Nature     4 Wind     •     Active: %s" % [lit.count(true),ELEMENTS[element]]
	if lit.count(true)==4:
		hud.text = "Grove restored!     R  Restart"
