extends Node
## Stopping to take a picture. The game stands still, the lens comes loose, and
## whatever it sees can be kept: seven kinds of paper, and a border if wanted.
const Map = preload("res://game/chart.gd")
const PAPERS = ["Plain","Warm milk","Night post","Old album","Ink","Printed","Dream"]
const REACH = 16.0
const POSES = ["As it was","Look here","Cheer"]
var saga
var game
var on = false
var lens
var layer
var glass
var yaw = 0.0
var pitch = 0.0
var spot = Vector3.ZERO
var anchor = Vector3.ZERO
var glide = Vector3.ZERO
var paper = 0
var border = false
var pose = 0
var bare = false
var facing = Vector3.ZERO
var flash = 0.0
var note = ""
var note_time = 0.0
var hint = 0.0
# Where the pictures go. Tests put their own folder here.
var folder = ""
var last = ""

func setup(controller):
	saga = controller
	game = saga.game

func open():
	on = true
	game.mode = "photo"
	game.slot = 0
	if lens==null:
		lens = Camera3D.new()
		lens.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		saga.add_child(lens)
		layer = CanvasLayer.new()
		layer.layer = -1
		add_child(layer)
		glass = ColorRect.new()
		glass.set_anchors_preset(Control.PRESET_FULL_RECT)
		glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glass.material = ShaderMaterial.new()
		glass.material.shader = preload("res://art/darkroom.gdshader")
		layer.add_child(glass)
	var cam = game.camera
	lens.global_transform = cam.global_transform
	lens.fov = cam.fov
	lens.near = cam.near
	lens.far = cam.far
	lens.attributes = cam.attributes
	lens.environment = cam.environment
	spot = cam.global_position
	var e = cam.global_basis.get_euler()
	pitch = e.x
	yaw = e.y
	anchor = game.player.position+Vector3.UP
	facing = game.spirit.facing
	paper = 0
	border = false
	pose = 0
	hint = 7.0
	bare = false
	note_time = 0
	lens.make_current()
	# Nothing is cut open for a lens that can go round it.
	RenderingServer.global_shader_parameter_set("view_arm",0.0)
	develop()

func shut():
	on = false
	layer.hide()
	game.spirit.facing = facing
	game.spirit.rotation.y = atan2(facing.x,facing.z)
	game.camera.make_current()
	RenderingServer.global_shader_parameter_set("view_arm",game.camera.distance)
	game.mode = "pause"
	game.slot = 0

func develop():
	layer.visible = paper>0 or border
	glass.material.set_shader_parameter("paper",paper)
	glass.material.set_shader_parameter("border",border)

func turn_paper(step):
	paper = posmod(paper+step,PAPERS.size())
	hint = maxf(hint,2.5)
	develop()
	game.sound.cue("shift",1.2,-14)

func turn_pose():
	pose = (pose+1)%POSES.size()
	hint = maxf(hint,2.5)
	if pose==0: game.spirit.facing = facing
	if pose==2: game.spirit.acting.rejoice()
	game.sound.cue("shift",1.1,-14)

func look(rel):
	yaw -= rel.x*.0028*game.sensitivity*lens.fov/54.0
	pitch = clampf(pitch-rel.y*.0024*game.sensitivity*lens.fov/54.0*(-1 if game.invert_y else 1),-1.45,1.45)

func zoom(step): lens.fov = clampf(lens.fov+step,16,82)

func stick(axis_):
	var v = Input.get_joy_axis(game.port,axis_)
	return v if absf(v)>.18 else 0.0

func tick(dt):
	hint = maxf(0,hint-dt)
	note_time = maxf(0,note_time-dt)
	flash = maxf(0,flash-dt*2.6)
	yaw -= stick(JOY_AXIS_RIGHT_X)*dt*1.7*lens.fov/54.0
	pitch = clampf(pitch-stick(JOY_AXIS_RIGHT_Y)*dt*1.3*lens.fov/54.0*(-1 if game.invert_y else 1),-1.45,1.45)
	zoom((stick(JOY_AXIS_TRIGGER_LEFT)-stick(JOY_AXIS_TRIGGER_RIGHT))*dt*30)
	var Keys = game.Keys
	var want = Vector3(int(Keys.down(KEY_D))-int(Keys.down(KEY_A))+stick(JOY_AXIS_LEFT_X),0,int(Keys.down(KEY_S))-int(Keys.down(KEY_W))+stick(JOY_AXIS_LEFT_Y))
	want.y = int(Keys.down(KEY_E) or Input.is_joy_button_pressed(game.port,JOY_BUTTON_DPAD_UP))-int(Keys.down(KEY_Q) or Input.is_joy_button_pressed(game.port,JOY_BUTTON_DPAD_DOWN))
	var turned = Basis.from_euler(Vector3(pitch,yaw,0))
	glide = glide.lerp((turned*Vector3(want.x,0,want.z)+Vector3.UP*want.y).limit_length(1)*(8.0 if Keys.down(KEY_SHIFT) else 3.6),1-exp(-dt*9))
	spot += glide*dt
	spot = anchor+(spot-anchor).limit_length(REACH)
	spot.y = maxf(spot.y,anchor.y-1.0+.18) if (spot-anchor).length()<9 else spot.y
	lens.global_transform = Transform3D(turned,spot)
	if pose==1: game.spirit.facing = Map.flat(spot-game.player.position).normalized()
	if pose>0: game.spirit.animate(dt,Vector3.ZERO,0,0)

# Everything off the glass, one frame, and into the folder.
func shoot():
	if bare: return
	bare = true
	game.hud.queue_redraw()
	if DisplayServer.get_name()!="headless":
		for i in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
	last = keep(game.get_viewport().get_texture().get_image() if DisplayServer.get_name()!="headless" else Image.create_empty(16,9,false,Image.FORMAT_RGB8))
	bare = false
	flash = 1.0
	note = "The picture could not be saved" if last=="" else ("Saved in the game’s own folder" if last.begins_with("user:") else "Saved in your Pictures folder, under Elementa")
	note_time = 3.5
	game.sound.cue("open",1.8,-8)

func home():
	if folder!="": return folder
	var pictures = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	return pictures.path_join("Elementa") if pictures!="" and not OS.has_feature("web") else "user://photos"

func keep(image):
	for place in [home(),"user://photos"]:
		if DirAccess.make_dir_recursive_absolute(place)!=OK and not DirAccess.dir_exists_absolute(place): continue
		var n = 1
		while FileAccess.file_exists(place.path_join("elementa_%03d.png"%n)): n += 1
		var path = place.path_join("elementa_%03d.png"%n)
		if image.save_png(path)==OK: return path
	return ""

# True when the event was for the camera.
func input(e):
	if e is InputEventMouseMotion:
		look(e.relative)
		return
	if e is InputEventJoypadMotion or not e.is_pressed() or e is InputEventKey and e.echo: return
	var key = e.physical_keycode if e is InputEventKey else -1
	var button = e.button_index if e is InputEventJoypadButton else -1
	var mouse = e.button_index if e is InputEventMouseButton else -1
	if e is InputEventJoypadButton: game.pad = true
	elif not e is InputEventMouseMotion: game.pad = false
	if key==KEY_ESCAPE or button in [JOY_BUTTON_B,JOY_BUTTON_START]: return shut()
	if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or button==JOY_BUTTON_A or mouse==MOUSE_BUTTON_LEFT:
		shoot()
		return
	if key in [KEY_RIGHT,KEY_F] or button==JOY_BUTTON_RIGHT_SHOULDER: turn_paper(1)
	elif key==KEY_LEFT or button==JOY_BUTTON_LEFT_SHOULDER: turn_paper(-1)
	elif key==KEY_B or button==JOY_BUTTON_X:
		border = not border
		develop()
	elif key==KEY_G or button==JOY_BUTTON_Y: turn_pose()
	elif key==KEY_H or button==JOY_BUTTON_BACK: hint = 0.0 if hint>0 else 999.0
	elif mouse==MOUSE_BUTTON_WHEEL_UP: zoom(-3)
	elif mouse==MOUSE_BUTTON_WHEEL_DOWN: zoom(3)

func draw(h):
	if bare: return
	if flash>0: h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color(1,1,.94,flash*flash*.9))
	if note_time>0:
		h.band(Vector2(640,60),h.measure(note,20)+80,44,h.GLASS,16)
		h.words(note,Vector2(640,67),20,h.GOLD)
	var fade = clampf(hint,0,1)
	if fade<=0: return
	for c in [[60,60,1,1],[1220,60,-1,1],[60,560,1,-1],[1220,560,-1,-1]]:
		h.line(Vector2(c[0],c[1]),Vector2(c[0]+34*c[2],c[1]),Color(h.PAPER,.8*fade),2.4)
		h.line(Vector2(c[0],c[1]),Vector2(c[0],c[1]+34*c[3]),Color(h.PAPER,.8*fade),2.4)
	h.band(Vector2(640,640),1130,92,Color(h.GLASS,.9*fade),24)
	var rows = [["Left stick","Move"],["Right stick","Look"],["LT  RT","Zoom"],["LB  RB","Paper"],["X","Border"],["Y","Pose"],["A","Take it"],["B","Back"]] if game.pad else [["{W}{A}{S}{D}","Move"],["Q  E","Up and down"],["Wheel","Zoom"],["←  →","Paper"],["B","Border"],["G","Pose"],["Click","Take it"],["Esc","Back"]]
	for i in rows.size():
		var x = 640+(i-(rows.size()-1)*.5)*136
		h.words(rows[i][0],Vector2(x,630),17,Color(h.GOLD,fade),true,null,0,124)
		h.words(rows[i][1],Vector2(x,652),16,Color(h.PEARL,fade),true,null,0,124)
	h.words(h.say(PAPERS[paper])+"      "+h.say(POSES[pose]),Vector2(640,676),15,Color(h.DIM,fade))
