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
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	game = load("res://grove.tscn").instantiate()
	if not game or not game.has_method("respawn"):
		printerr("The main scene failed to load")
		if game: game.free()
		quit(1)
		return
	game.save_path = "user://review-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.mute(true)
	tick(78)
	await capture("title")
	game.activate("Settings")
	game.slot = 5
	await capture("settings")
	game.activate("Back")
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
	region(0,true)
	game.player.position = Map.on_land(0,Vector3(5.67,0,1.53))
	game.camera.heading = 0
	game.camera.follow(.1,game.player.position,0,false,false,true)
	tick(12)
	await capture("stream",false)
	region(4,false)
	tick(60)
	await capture("keeper")
	await bosses()
	await enemies()
	await lock_review()
	await spells()
	await hollow_views()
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
	await gait_review()
	await mastery_review()
	await gate_review()
	await archive_review()
	await benchmark()
	await sound_check()
	game.sound.stop_all()
	if DisplayServer.get_name()!="headless": await create_timer(.24).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	await process_frame
	print(captures," rendered views, ",failures," failures")
	quit(0 if failures==0 else 1)

func archive_review():
	region(2,true)
	game.warp(1)
	var a=game.archive
	var t=a.T
	game.attune(1,false)
	game.player.position=t.POOL
	tick(68)
	game.camera.reset_physics_interpolation()
	game.player.reset_physics_interpolation()
	await capture("east_pool")
	game.ring()
	tick(56)
	await capture("archive")
	game.message_time=0.
	await capture("vault",false)
	var art=a.chamber
	if not a.inside or not art:
		failures+=1
		return
	game.mode="atlas"
	await capture("vault_map")
	game.mode="play"
	game.player.position=t.CENTER+t.GUIDE+Vector3(-2.04,0,.31)
	tick(28)
	game.ring()
	game.player.reset_physics_interpolation()
	var face=t.CENTER+art.canopy.position
	game.camera.position=face+Vector3(-1.69,.22,3.16)
	game.camera.look_at(face)
	game.camera.reset_physics_interpolation()
	await capture("nemi",false)
	game.player.position=t.CENTER+Vector3(-3.62,0,4.52)
	tick(40)
	game.ring()
	tick(32)
	game.message_time=.0
	game.player.reset_physics_interpolation()
	await capture("optic")
	game.player.position=t.CENTER+Vector3(-4.06,0,-2.69)
	tick(35)
	game.ring()
	tick(75)
	await capture("echo")
	game.camera.position=t.CENTER+Vector3(0,19,8)
	game.camera.look_at(t.CENTER)
	game.camera.reset_physics_interpolation()
	await capture("light_table",false)
	a.board.facets=[2,1,1,2,2,1]
	a.board.trace()
	tick(90)
	a.board.facets=[2,0,1,2,0,1]
	a.board.trace()
	game.player.position=t.CENTER+Vector3(1.21,0,-7.1)
	tick(108)
	game.camera.reset_physics_interpolation()
	game.player.reset_physics_interpolation()
	await capture("archive_altar")
	game.player.position=t.CENTER+Vector3(1.,1.32,-11.57)
	tick(26)
	game.ring()
	tick(32)
	await capture("pearl")
	a.board.restore(-1,0)
	game.warp(0)

func gate_review():
	var gates=game.island.crossings
	for i in 4:
		region(i,true)
		var pos=Map.exit_point(i)
		var axis=Map.forward(i)
		var right=axis.cross(Vector3.UP)
		game.player.position=Map.on_land(i,pos-axis*4.9)
		game.spirit.facing=axis
		game.spirit.face=atan2(axis.x,axis.z)
		game.camera.heading=atan2(-axis.x,-axis.z)
		tick(26)
		game.camera.position=pos-axis*10.47+right*1.8+Vector3.UP*2.37
		game.camera.look_at(pos+Vector3.UP*3.12)
		game.camera.reset_physics_interpolation()
		game.player.reset_physics_interpolation()
		await capture("arch%d"%i,false)
		gates.render(i,.54)
		gates.gates[i].frame.reset_physics_interpolation()
		await capture("unlock%d"%i,false)
		gates.snap(i+1)
		await capture("pass%d"%i,false)
		game.opened=i+1
		var path=Map.path(i)
		game.player.position=path[0].lerp(path[1],.43)
		game.camera.position=game.player.position-axis*5.73+right*.96+Vector3.UP*2.44
		game.camera.look_at(game.player.position+axis*2.+Vector3.UP*1.32)
		game.camera.reset_physics_interpolation()
		game.player.reset_physics_interpolation()
		await capture("span%d"%i,false)
	game.island.crossings.snap(0)

func mastery_review():
	region(3,true)
	var m=game.mastery
	var b=game.battle
	game.garden.reset(4)
	game.hollow.progress=5
	game.hollow.opal=true
	game.hollow.reset()
	for i in 4:
		m.choose(game,2*i+i%2)
		m.choose(game,9+2*i+i%2)
	game.mode = "mastery"
	m.select_page(game,1)
	game.slot = 11
	m.choose_time=0
	m.change_time=0
	await capture("water_tree")
	m.select_page(game,2)
	m.change_time=0
	await capture("nature_tree")
	game.mode="play"
	b.arts.ward = 4.5
	b.arts.fuse = .72
	b.arts.charge_ring.show()
	b.arts.charge_ring.position = game.player.position+Vector3(-2,.21,-4.87)
	b.arts.bud.position = game.player.position+Vector3(1.5,.18,-1.7)
	b.arts.bud.show()
	b.arts.garden = 7.4
	game.attune(1,false)
	game.camera.orbit = .41
	tick(13)
	game.camera.reset_physics_interpolation()
	await capture("arts",false)
	game.garden.reset(0)
	game.hollow.load_profile(false)
	game.mode = "mastery"
	m.select_page(game,3)
	m.change_time=0
	await capture("locked_tree")
	game.mode = "play"
	m.load_profile(game,false)
	b.arts.reset()

func gait_review():
	region(0,true)
	var actor = game.spirit
	game.player.position = Vector3(-.23,0,3.68)
	actor.reset_pose()
	actor.facing=Vector3.BACK
	actor.face=0.
	actor.rotation.y=0.
	actor.watch(Vector3(-1.24,0,1.41))
	actor.react()
	game.camera.position = game.player.position+Vector3(.132,1.22,2.73)
	game.camera.look_at(game.player.position+Vector3.UP*.98)
	for frame in 36: actor.animate(1./60,Vector3.ZERO,0.,0.)
	await capture("greeting",false)
	actor.greeting=0.
	actor.watch(Vector3.ZERO)
	actor.hurt=.34
	for frame in 6: actor.animate(1./60,Vector3.ZERO,0.,0.)
	await capture("wince",false)
	actor.hurt=0.
	actor.attune(1)
	game.camera.position = game.player.position+Vector3(3.58,.89,.76)
	game.camera.look_at(game.player.position+Vector3.UP)
	for frame in 70: actor.animate(1./60,Vector3.BACK*8.55,0.,0.)
	for phase in 8:
		for frame in 5: actor.animate(1./120,Vector3.BACK*8.55,0.,0.)
		await capture("stride%d"%phase,false)
	for frame in 5: actor.animate(1./60,Vector3.ZERO,0.,0.)
	await capture("brake",false)
	actor.reset_pose()
	actor.attune(3)
	game.camera.position = game.player.position+Vector3(.529,1.23,-3.28)
	game.camera.look_at(game.player.position+Vector3.UP)
	for frame in 66: actor.animate(1./60,Vector3.ZERO,0.,0.)
	await capture("compass",false)

func hollow_views():
	const W = preload("res://game/west.gd")
	region(3,true)
	game.warp(0)
	var h = game.hollow
	var views = [
		["ashvines",0,Vector3(-7.42,0,4.14),0,PI/2],
		["west_entry",1,W.LANDING,1,PI/2],
		["forge",1,W.WHEELS[0]+Vector3(.93,0,1.38),1,1.0],
		["brin",1,W.BRIN+Vector3(-1.52,0,-.12),1,-PI/2],
		["vault",1,W.GEODE+Vector3(-.91,0,-1.73),1,PI],
		["spring",2,W.WHEELS[1]+Vector3(1.71,0,.11),1,.62],
		["rootway",3,W.SEED+Vector3(-1.16,0,0),2,PI/2],
		["breathing_rock",3,W.VENT+Vector3.RIGHT*1.67,3,-.01],
		["aerie",4,W.RETURN,3,.34],
		["forge_map",5,W.LANDING,0,PI/2]]
	for view in views:
		h.progress = view[1]
		h.wheels = [0,0] if view[0]=="west_entry" else ([1,0] if view[1]==1 else [2,1])
		h.reset()
		game.player.position = view[2]
		game.attune(view[3],false)
		game.camera.heading = view[4]
		game.spirit.face = view[4]+PI
		game.spirit.facing = Vector3.FORWARD.rotated(Vector3.UP,view[4])
		game.camera.follow(.1,game.player.position,0,false,false,true)
		tick(45)
		game.message_time = 0
		if view[0]=="forge_map":
			game.mode = "atlas"
			game.slot = 6
		game.camera.reset_physics_interpolation()
		game.player.reset_physics_interpolation()
		await capture(view[0],view[0] in ["west_entry","forge","vault","breathing_rock","forge_map"])
		if view[0]=="brin":
			game.camera.position = W.BRIN+Vector3(-2.64,1.69,1.5)
			game.camera.look_at(W.BRIN+Vector3.UP*1.28)
			game.camera.reset_physics_interpolation()
			await capture("brin_close",false)
		if view[0]=="breathing_rock":
			h.interact()
			tick(53)
			await capture("updraft",false)
		if view[0]=="rootway":
			game.camera.position = W.CALDERA+Vector3(9,11,20)
			game.camera.look_at(W.CALDERA+Vector3.UP*2.55)
			game.camera.reset_physics_interpolation()
			await capture("caldera",false)
	h.load_profile(false)

func bosses():
	for island in range(1,4):
		region(island,true)
		game.guarding = true
		game.quiet = false
		game.verse = Map.SCORES[island].size()
		game.update_runes()
		game.battle.guard(island)
		for k in 44: game.island.tick(1.0/60,game.opened)
		var foe = game.battle.enemies[0]
		var base = Map.CENTERS[island]
		foe.position = base+Vector3.FORWARD*2
		foe.state = "rest"
		foe.timer = 12
		game.player.position = base+Vector3.BACK*5
		foe.rotation.y = 0
		foe.reset_physics_interpolation()
		for j in 114: foe.animate(1.0/60)
		game.camera.position = foe.position+Vector3(1.2,2.47,5.55)
		game.camera.look_at(foe.position+Vector3.UP*2.04)
		game.camera.reset_physics_interpolation()
		await capture("sentry%d"%island,false)
		foe.take_hit(ceili(foe.maximum*.26),foe.weak,Vector3.ZERO)
		for j in 63: foe.animate(1.0/60)
		foe.prepare(Vector3.BACK,7)
		for j in ceili(60*foe.windup): foe.step(1.0/60,[foe])
		var spells = game.battle.refrain
		for j in [0,46,73,74][island]:
			spells.tick(1.0/60)
			foe.animate(1.0/60)
			game.battle.animate(1.0/60)
		game.camera.position = game.player.position+Vector3(0,5.85,6.58)
		game.camera.look_at(base+Vector3(0,0,1.6))
		game.camera.reset_physics_interpolation()
		game.player.reset_physics_interpolation()
		game.message_time = 0
		await capture("second%d"%island)

func spells():
	for el in 4:
		region(3,true)
		game.attune(el,false)
		var base = Map.CENTERS[3]+Vector3.LEFT*2.78
		game.player.position = Map.on_land(3,base+Vector3(0,0,5))
		game.player.reset_physics_interpolation()
		game.spirit.facing = Vector3.FORWARD
		game.spirit.face = PI
		for j in 32: game.spirit.animate(1.0/60,Vector3.ZERO,0,0)
		var foe = game.battle.Keeper.new()
		game.battle.add_child(foe)
		foe.build(game,3,0,2,base+Vector3.FORWARD*1.4)
		foe.state = "rest"
		foe.timer = 8.0
		foe.hp = 600
		foe.maximum = 600
		game.battle.enemies.append(foe)
		game.battle.aim = foe
		game.battle.heavy_ready = true
		game.battle.shoot()
		game.camera.position = base+Vector3(-6.68,2.47,2.96)
		game.camera.look_at(base+Vector3(0,1.14,1.72))
		game.camera.reset_physics_interpolation()
		for j in [7,8,9,6][el]: game.battle.tick(1.0/60,false)
		for j in 6: game.spirit.animate(1.0/60,Vector3.ZERO,0,0)
		game.effects.tick(1.0/60)
		await capture("flight%d"%el,false)
		for j in 26:
			game.battle.tick(1.0/60,false)
			if foe.hp<600: break
		for j in 9: game.battle.tick(1.0/60,false)
		game.camera.position = foe.position+Vector3(-3.7,2.93,4.41)
		game.camera.look_at(foe.position+Vector3.UP)
		game.camera.reset_physics_interpolation()
		await capture("burst%d"%el,false)

func lock_review():
	region(1,true)
	var b = game.battle
	var center = Map.CENTERS[1]
	game.player.position = center+Vector3.BACK*4.7
	b.wave(1)
	for j in b.enemies.size():
		var foe = b.enemies[j]
		foe.position = center+Vector3((j-1)*3.48,0,0)
		foe.state = "rest"
		foe.timer = 30.
		foe.stun = 2.7
	b.locked = b.enemies[1]
	tick(42)
	game.player.reset_physics_interpolation()
	game.camera.reset_physics_interpolation()
	await capture("locked")
	b.focus_next()
	tick(13)
	await capture("switch")
	tick(32)
	await capture("flank")

func enemies():
	for kind in [0,4,5]:
		var index = [0,0,0,0,1,2][kind]
		region(index,true)
		var foe = game.battle.Keeper.new()
		game.battle.add_child(foe)
		var base = Map.CENTERS[index]
		foe.build(game,index,kind,[2,2,2,2,0,2][kind],base+Vector3(0,0,1))
		game.battle.enemies.append(foe)
		game.battle.aim = foe
		game.player.position = base+Vector3(.52,0,5 if kind!=5 else 6.8)
		var gap = game.player.position-foe.position
		foe.prepare(gap.normalized(),gap.length())
		for j in int(foe.windup*46): foe.step(1.0/60,[foe])
		game.camera.position = game.player.position+Vector3(-2.69,3.68,3.89)
		game.camera.look_at(base+Vector3(0,.75,3.15))
		game.camera.reset_physics_interpolation()
		foe.reset_physics_interpolation()
		game.player.reset_physics_interpolation()
		await capture("warning%d"%kind)
		game.camera.position = foe.position+Vector3(1.51,1.46,2.89)
		game.camera.look_at(foe.position+Vector3.UP*(1.64 if kind==5 else 1.02))
		game.camera.reset_physics_interpolation()
		await capture("enemy%d"%kind,false)

# One picture from each of the fourteen big moments, a few seconds in.
func moments():
	var saga = game.saga
	var pilot = load("res://tests/pilot.gd").new()
	pilot.g = game
	pilot.s = saga
	saga.done = 6
	for hour in 7:
		saga.enter(hour)
		for k in saga.Script_.SCENES: saga.flags["seen:"+k] = true
		saga.end_scene()
		for thing in saga.world.runs+saga.world.props.filter(func(q): return q.kind=="mount"):
			var chase = not thing is Dictionary
			var id = thing.id
			saga.place_hero(thing.plats[0].p if chase else thing.p)
			if not chase: thing.ride.board()
			for i in 330:
				pilot.call("flee" if chase else "steer")
				game._physics_process(1/60.0)
				if game.mode=="talk": saga.end_scene()
				game.health = maxi(game.health,3)
			if not chase and thing.ride.has_method("steer") and not thing.ride.on or chase and saga.pursuit!=thing:
				printerr("The moment ",id," is not under way")
				failures += 1
			# Let the drawn positions catch up with the played ones.
			for i in 2: await physics_frame
			await capture("moment_"+id)
			pilot.hold([])
			saga.respawn()
			tick(3)

# Two at once: the page that asks, a fight, somebody down, and a ride.
func pair():
	var saga = game.saga
	var duo = saga.duo
	saga.enter(3)
	saga.end_scene()
	game.fading = 0
	game.mode = "invite"
	await capture("two_invite")
	game.mode = "play"
	if not duo.join(-1):
		printerr("Nobody joined")
		failures += 1
		return
	duo.fresh = 0
	var ring = saga.world.arenas[0]
	saga.place_hero(ring.center+Vector3(-2.6,0,2))
	saga.enter_arena(ring)
	tick(90)
	duo.put(ring.center+Vector3(2.6,0,1.6),Vector3.FORWARD)
	tick(40)
	duo.within(func(): game.attune(1,false))
	for i in 3:
		game.blade.press()
		duo.within(func(): game.blade.press())
		tick(7)
	await capture("two_fight")
	duo.within(func():
		game.invincible = 0
		game.dash = 0
		game.health = 1
		game.hurt_player())
	game.invincible = 4
	saga.place_hero(duo.hero(1).position+Vector3(-1.2,0,.4))
	tick(45)
	await capture("two_help")
	if not duo.out[1]:
		printerr("Dally is not down")
		failures += 1
	duo.leave()
	saga.respawn()
	tick(3)

# The story brings its own score. Every hour must be audible and never clip.
func story_sound_check(monitor):
	game.saga.begin(false)
	game.saga.done = 6
	for level in range(-1,7):
		game.saga.enter(level)
		while game.mode=="talk":
			if game.saga.asking(): game.saga.choose(0)
			else: game.saga.skip_scene()
		for i in 150: game.sound.mix(1.0/60,game)
		monitor.clear_buffer()
		game.sound.story.say("wick",-13)
		await create_timer(.45).timeout
		var data = monitor.get_buffer(monitor.get_frames_available())
		var peak = 0.0
		var energy = 0.0
		for sample in data:
			energy += sample.length_squared()
			peak = maxf(peak,maxf(absf(sample.x),absf(sample.y)))
		var rms = sqrt(energy/maxf(1,2*data.size()))
		if peak>=1 or rms<.0001:
			printerr("Unexpected story audio level ",rms," peak ",peak," in hour ",level)
			failures += 1
		print("Story ",level," RMS ",snappedf(linear_to_db(rms),.1)," dBFS, peak ",snappedf(linear_to_db(peak),.1)," dBFS")

func sound_check():
	# Monitor the game's signal upstream of the muted output. This never reads
	# the microphone or any other application's audio.
	var bus = AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"Review")
	var monitor = AudioEffectCapture.new()
	monitor.buffer_length = .6
	AudioServer.add_bus_effect(bus,monitor)
	for speaker in game.sound.get_children()+game.sound.story.get_children():
		if "bus" in speaker: speaker.bus = "Review"
	for stage in [0,2,4]:
		region(stage,stage==0)
		for i in 75: game.sound.mix(1.0/60,game)
		monitor.clear_buffer()
		if stage==2: game.sound.cue_at("plate",game.player.position+Vector3.LEFT*3,1,-12)
		await create_timer(.36).timeout
		var frames = monitor.get_frames_available()
		if frames<=0:
			printerr("No samples captured from game audio")
			failures += 1
			continue
		var data = monitor.get_buffer(frames)
		var peak = 0.0
		var energy = 0.0
		for sample in data:
			energy += sample.length_squared()
			peak = maxf(peak,maxf(absf(sample.x),absf(sample.y)))
		var rms = sqrt(energy/(2*frames))
		if peak>=1 or rms<.0001:
			printerr("Unexpected game audio level ",rms," peak ",peak)
			failures += 1
		print("Mix ",stage," RMS ",snappedf(linear_to_db(rms),.1)," dBFS, peak ",snappedf(linear_to_db(peak),.1)," dBFS")
	# Exercise the actual callback-driven transition instead of advancing the
	# mix manually. Sample both sides of the midway point for silence or peaks.
	region(1,true)
	var overlap = false
	for step in 7:
		monitor.clear_buffer()
		await create_timer(.23).timeout
		var gains = game.sound.levels
		if gains[1]>.08 and gains[0]>.08: overlap = true
		var signal_pair = energy_of(monitor)
		if signal_pair.length()<.0002 or signal_pair.length()>.73:
			failures += 1
			printerr("Invalid level during music transition ",signal_pair)
	if not overlap or game.sound.levels[1]>.01 or game.sound.levels[2]<.99:
		printerr("Music did not crossfade ",game.sound.levels)
		failures += 1
	print("Crossfade overlap ",overlap," into Copper Baths")
	game.opened=2
	game.archive.board.visited=true
	game.warp(7)
	var archive_fade=false
	for step in 7:
		monitor.clear_buffer()
		await create_timer(.23).timeout
		var levels=game.sound.levels
		if levels[2]>.07 and levels[7]>.07: archive_fade=true
		var energy=energy_of(monitor)
		if energy.length()<.0002 or energy.length()>.73: failures+=1
	if not archive_fade or game.sound.levels[7]<.99 or game.sound.levels[2]>.01:
		failures+=1
		printerr("Archive score did not reach full level")
	print("Archive music crossfade ",archive_fade)
	game.warp(1)
	for i in 100: game.sound.mix(1./60.,game)
	if game.sound.levels[7]>0. or game.sound.levels[2]<.99: failures+=1
	# Turn down music and ambient sources for an isolated pan check.
	game.sound.set_process(false)
	for layer in game.sound.tracks: layer.stop()
	for entry in game.sound.ambient: entry[0].stop()
	for fx in game.sound.voices+game.sound.space: fx.stop()
	await create_timer(.12).timeout
	for side in [-1,1]:
		monitor.clear_buffer()
		var from = game.camera.position+game.camera.basis*Vector3(6*side,0,-4)
		game.sound.cue_at("plate",from,1.0,-9)
		await create_timer(.29).timeout
		var lr = energy_of(monitor)
		print("Spatial ",side," stereo RMS ",lr)
		if lr.length()<.001 or (lr.y-lr.x)*side<=.001:
			printerr("Positional audio pan mismatch")
			failures += 1
	game.sound.effects_level = 0
	await create_timer(.09).timeout
	monitor.clear_buffer()
	game.sound.cue("dash")
	await create_timer(.15).timeout
	var silent = energy_of(monitor)
	if silent.length()>.0002:
		printerr("Effects mute leaked audio ",silent)
		failures += 1
	game.sound.effects_level = 4
	await story_sound_check(monitor)
	await moments()
	await pair()
	for speaker in game.sound.get_children()+game.sound.story.get_children():
		if "bus" in speaker: speaker.bus = "Master"
	AudioServer.remove_bus(bus)

func energy_of(monitor):
	var n = monitor.get_frames_available()
	if n==0: return Vector2.ZERO
	var energy = Vector2.ZERO
	for v in monitor.get_buffer(n): energy += v*v
	return Vector2(sqrt(energy.x/n),sqrt(energy.y/n))

func benchmark():
	# A reproducible rendering workload, not a wall-clock estimate from the manual
	# simulation loops in the other tests. V-sync changes only on this test window.
	var sync = DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for scenario in range(5):
		game.low = scenario==2
		game.options.picture()
		region(0 if scenario==0 else 3,false)
		if scenario==3:
			game.battle.clear()
			game.quiet=true
			game.hollow.progress=3
			game.warp(6)
		if scenario==4:
			game.battle.clear()
			game.quiet=true
			game.archive.board.visited=true
			game.warp(7)
		game.invincible = 200
		var samples = []
		var last_frame = 0
		var peak_calls = 0
		var peak_triangles = 0
		for j in 112:
			if j%9==0 and scenario!=0:
				game.battle.burst(game.player.position+Vector3.UP,Map.COLORS[j%4],44,3.3)
				game.battle.pulse(game.player.position+Vector3.UP*.3,"ffbb55",4)
			game.camera.heading = .43*sin(j*.033)+(PI/2 if scenario==3 else 0.0)
			tick(1)
			await RenderingServer.frame_post_draw
			var now = Time.get_ticks_usec()
			if j>=22:
				samples.append((now-last_frame)/1000.0)
				peak_calls = maxi(peak_calls,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
				peak_triangles = maxi(peak_triangles,Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			last_frame = now
		samples.sort()
		print("Scene ",["Rise","Kitewatch FX","Kitewatch Light","Cinderhollow","Archive"][scenario],
			" median ms ",samples[45]," p95 ms ",samples[85]," peak draws ",peak_calls," primitives ",peak_triangles)
	game.hollow.load_profile(false)
	DisplayServer.window_set_vsync_mode(sync)
