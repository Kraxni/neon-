extends SceneTree
## Takes the storybook plates: the set comes from tools/blender/pages.py, the
## people on it are the ones in the game.
##   godot --path . -s tools/pages.gd -- folder name [name]
const Cast = preload("res://game/saga_cast.gd")
const SIZE = Vector2i(1600,900)
var kit

func _initialize(): call_deferred("run")

func at(q): return Vector3(q[0],q[1],q[2])

func run():
	kit = load("res://game/atelier.gd").new()
	var asked = OS.get_cmdline_user_args()
	for name in asked.slice(1): await plate(asked[0],name)
	quit()

func plate(folder,name):
	var plan = JSON.parse_string(FileAccess.get_file_as_string("%s/%s.json"%[folder,name]))
	var view = SubViewport.new()
	view.size = SIZE*2
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var high = Color(plan.sky[0])
	var low = Color(plan.sky[1])
	RenderingServer.global_shader_parameter_set("story_sky",high.lerp(Color("c8ccff"),.45))
	RenderingServer.global_shader_parameter_set("story_ground",low.lerp(Color("6a4a62"),.5))
	RenderingServer.global_shader_parameter_set("story_haze",low)
	RenderingServer.global_shader_parameter_set("view_arm",0.0)
	var air = WorldEnvironment.new()
	var env = Environment.new()
	air.environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var paint = ProceduralSkyMaterial.new()
	paint.sky_top_color = high
	paint.sky_horizon_color = low
	paint.ground_horizon_color = low
	paint.ground_bottom_color = low.darkened(.25)
	paint.sky_curve = .35
	paint.sun_angle_max = 0
	env.sky.sky_material = paint
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = high.lerp(low,.5)
	env.ambient_light_energy = .5
	env.glow_enabled = true
	env.glow_intensity = .55
	env.glow_bloom = .06
	env.glow_hdr_threshold = .95
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.10
	env.adjustment_contrast = 1.05
	view.add_child(air)
	var sun = DirectionalLight3D.new()
	view.add_child(sun)
	sun.look_at_from_position(at(plan.sun[2]),Vector3.ZERO)
	sun.light_color = Color(plan.sun[0])
	sun.light_energy = plan.sun[1]
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30
	for q in plan.lights:
		var lamp = OmniLight3D.new()
		lamp.position = at(q.p)
		lamp.light_color = Color(q.color)
		lamp.light_energy = q.energy
		lamp.omni_range = q.reach
		view.add_child(lamp)
	var state = GLTFState.new()
	var doc = GLTFDocument.new()
	doc.append_from_file("%s/%s.glb"%[folder,name],state)
	var built = doc.generate_scene(state)
	view.add_child(built)
	for n in built.find_children("*","MeshInstance3D",true,false): n.material_override = Cast.skin()
	var cast = Cast.new()
	cast.kit = kit
	for q in plan.cast:
		var hold = Node3D.new()
		view.add_child(hold)
		hold.transform = Transform3D(Basis.from_euler(Vector3(0,q.yaw,q.roll)).scaled(Vector3.ONE*q.k),at(q.p))
		if q.who=="hero": hero(hold,q)
		else:
			var f = cast.make(q.who,hold)
			f.turn = false
			for i in 90:
				if q.mood!="": f.feel(q.mood)
				f.pose = q.pose
				f.tick(1/60.0)
			# A face can say one thing while the flame says another.
			if q.lips!="": f.say(q.lips)
			for i in 60:
				if q.has("flame"):
					f.mood = q.flame
					f.blaze(1/60.0)
				elif q.lips!="": f.express(1/60.0)
			f.position = Vector3.ZERO
			f.rotation.y = 0
	var eye = Camera3D.new()
	view.add_child(eye)
	eye.keep_aspect = Camera3D.KEEP_WIDTH
	eye.fov = rad_to_deg(2*atan(18.0/plan.lens))
	eye.look_at_from_position(at(plan.eye),at(plan.at),Vector3.UP)
	eye.make_current()
	for k in 6: await process_frame
	await RenderingServer.frame_post_draw
	var shot = view.get_texture().get_image()
	shot.resize(SIZE.x,SIZE.y,Image.INTERPOLATE_LANCZOS)
	shot.convert(Image.FORMAT_RGB8)
	shot.save_webp("res://art/story/page_%s.webp"%name,true,.90)
	view.queue_free()

func hero(hold,q):
	var s = load("res://game/spirit.gd").new()
	hold.add_child(s)
	s.build(kit)
	s.facing = Vector3(0,0,1)
	s.face = 0.0
	s.acting.play(q.pose,q.mood)
	for i in 70:
		s.acting.attend()
		s.animate(1/60.0,Vector3.ZERO,0,0)
	s.spark.hide()
	s.head.rotation += at(q.head)
	s.sync_rig()
