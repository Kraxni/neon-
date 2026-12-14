extends SceneTree
## Deterministic render review. Never open or update the player's profile.
const Map = preload("res://game/chart.gd")
var game
var failures = 0
var captures = 0

func _initialize():
	call_deferred("run")

func tick(frames):
	for i in frames: game._physics_process(1.0/60.0)

func capture(label, interface=true):
	game.hud.visible = interface
	game.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	var shot = root.get_texture().get_image()
	if shot==null or shot.is_empty() or shot.save_png("res://build/"+label+".png")!=OK:
		printerr("Missing viewport image ",label)
		failures+=1
	else: captures+=1
	game.hud.show()

func region(index,quiet):
	game.chapter = index
	game.opened = index
	game.quiet = quiet
	game.guarding = false
	game.verse = 0
	game.mode = "play"
	game.respawn()
	tick(33)
	game.message_time = 0

func run():
	seed(4210)
	game = load("res://grove.tscn").instantiate()
	game.save_path = "user://review-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.mute(true)
	tick(78)
	await capture("title")
	game.activate("Controls")
	await capture("controls")
	game.activate("Back")
	game.start(false)
	tick(70)
	await capture("arrival")
	for i in 5:
		region(i,true)
		await capture("island%d"%i,false)
		if i==0:
			game.opened = 1
			game.garden.reset(4)
			game.warp(5)
			tick(60)
			game.message_time = 0
			await capture("sanctuary")
			game.mode = "atlas"
			game.slot = 5
			await capture("map")
	region(4,false)
	tick(60)
	await capture("keeper")
	region(0,true)
	game.player.position = Vector3(2,0,4)
	game.spirit.facing = Vector3.BACK
	game.spirit.face = 0
	tick(8)
	game.camera.position = game.player.position+Vector3(.84,1.33,3.42)
	game.camera.look_at(game.player.position+Vector3.UP)
	await capture("hero",false)
	game.spirit.facing = Vector3.FORWARD
	game.spirit.face = PI
	for i in 12:
		game.spirit.animate(1.0/60,Vector3.FORWARD*8.55,0,0)
	game.camera.position = game.player.position+Vector3(2.9,1.19,1.64)
	game.camera.look_at(game.player.position+Vector3.UP)
	await capture("run",false)
	game.spirit.facing = Vector3.BACK
	game.spirit.face = 0
	game.chapter = 3
	var names = ["coil","lift","fall","land","dodge","cast","transform","recovery","ritual","defeat"]
	var frames = [1,11,17,13,5,7,11,16,16,30]
	for i in names.size():
		match i:
			0: game.leap()
			4: game.dodge()
			5: game.spirit.cast_pose(3)
			6: game.attune(2)
			8: game.spirit.chime_time = .68
			9: game.mode = "lost"
		tick(frames[i])
		game.camera.position = game.player.position+Vector3(-1.5,1.4,3.68)
		game.camera.look_at(game.player.position+Vector3.UP*(1+game.spirit.position.y))
		await capture(names[i],false)
	game.sound.stop_all()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	await process_frame
	print(captures," rendered views, ",failures," failures")
	quit(0 if failures==0 else 1)
