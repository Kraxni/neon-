extends SceneTree
## Takes the small portraits that stand beside the bell, one after another:
##   godot --path . -s tools/faces.gd
const ORDER = preload("res://game/company.gd").ORDER
const SIZE = 192
# Where to look and from how far, so that everybody fills the same circle.
const FRAME = {"nettle":[.02,2.5],"tock":[.02,2.6],"bombazine":[-.02,3.4],"vesper":[.10,2.9],"almanac":[.08,2.9]}

func _initialize(): call_deferred("run")

func run():
	var kit = load("res://game/kit.gd").new() if ResourceLoader.exists("res://game/kit.gd") else null
	var cast = load("res://game/saga_cast.gd").new()
	cast.kit = kit
	var view = SubViewport.new()
	view.size = Vector2i(SIZE,SIZE)*2
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var eye = Camera3D.new()
	eye.fov = 26
	view.add_child(eye)
	var air = WorldEnvironment.new()
	air.environment = Environment.new()
	air.environment.background_mode = Environment.BG_COLOR
	air.environment.background_color = Color(0,0,0,0)
	air.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.environment.ambient_light_color = Color("d8ccff")
	air.environment.ambient_light_energy = .75
	view.add_child(air)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30,-28,0)
	view.add_child(sun)
	var strip = Image.create(SIZE*ORDER.size(),SIZE,false,Image.FORMAT_RGBA8)
	for i in ORDER.size():
		var f = cast.make(ORDER[i],view)
		f.turn = false
		f.rotation.y = -.25
		f.mood = "proud" if ORDER[i]!="tock" else "happy"
		for k in 40: f.tick(1/60.0)
		var aim = f.to_global(f.head.position)+Vector3(0,FRAME[ORDER[i]][0],0)
		eye.look_at_from_position(aim+Vector3(0,.10,FRAME[ORDER[i]][1]),aim,Vector3.UP)
		for k in 4: await process_frame
		var shot = view.get_texture().get_image()
		shot.resize(SIZE,SIZE,Image.INTERPOLATE_LANCZOS)
		shot.convert(Image.FORMAT_RGBA8)
		strip.blit_rect(shot,Rect2i(0,0,SIZE,SIZE),Vector2i(SIZE*i,0))
		f.queue_free()
		await process_frame
	strip.save_webp("res://art/story/friends.webp",true,.92)
	quit()
