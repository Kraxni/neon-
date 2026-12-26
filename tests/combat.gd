extends SceneTree
## Focused regression checks. Optional rendered snapshot with -- --capture.
var g
var failures = 0
var checks = 0

func _initialize():
	call_deferred("run")

func check(condition,label):
	checks += 1
	if not condition:
		failures += 1
		printerr("FAILED: ",label)

func tick(count):
	for i in count: g._physics_process(1.0/60)

func press_key(code,down):
	var e = InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func run():
	g = load("res://grove.tscn").instantiate()
	if not g or not g.has_method("respawn"):
		printerr("The main scene failed to load")
		if g: g.free()
		quit(1)
		return
	g.save_path = "user://combat-%d.cfg"%Time.get_ticks_usec()
	var old = ConfigFile.new()
	old.set_value("profile","started",true)
	old.set_value("profile","chapter",3)
	old.set_value("profile","open",3)
	old.set_value("profile","seeds",21)
	old.set_value("profile","verse",2)
	old.set_value("profile","gifts",6)
	old.set_value("prefs","camera",1)
	check(old.save(g.save_path)==OK,"write legacy profile")
	root.add_child(g)
	g.set_physics_process(false)
	g.start(true)
	check(g.chapter==3 and g.verse==2 and g.seeds==21 and g.gifts==6 and g.camera.preset==1,"legacy progress and settings")
	check(g.hollow.progress==0 and not g.hollow.opal and g.hollow.wheels==[0,0],"legacy save defaults the optional west route")
	var b = g.battle
	check(g.spirit.rig.get_bone_count()==36 and g.spirit.skin.skin!=null,"weighted spirit rig")
	g.attune(1)
	tick(3)
	check(g.spirit.turning>0 and g.spirit.adornments[3][0].visible and g.spirit.adornments[1][0].visible,"overlapping mantle change")
	tick(26)
	check(is_equal_approx(g.spirit.adornments[3][0].scale.x,.01) or not g.spirit.adornments[3][0].visible,"old mantle exits")
	g.respawn()
	for element in 4:
		b.clear()
		g.attune(element,false)
		for beat in range(1,4):
			b.shoot()
			var s = b.shots.back()
			check(b.combo==beat and s.element==element and s.finisher==(beat==3),"element %d beat %d"%[element,beat])
			check(s.power>=1.5 if beat==3 else s.power<1.5,"finisher power")
			var count = b.shots.size()
			b.shoot()
			check(b.shots.size()==count,"cooldown")
			while b.cooldown>0: tick(1)
		tick(32)
		check(b.combo==0,"chain timeout")
	b.clear()
	g.attune(0,false)
	b.shoot()
	tick(14)
	g.attune(1,false)
	g.attack_buffer = true
	tick(9)
	check(b.combo==2 and b.shots.back().element==1,"buffer across element switch")
	g.start(false)
	g.invincible = 0
	g.dodge()
	tick(4)
	g.hostile_shot(g.dodge_origin,Vector3.RIGHT,false)
	tick(1)
	check(b.counter>0 and g.health==5 and g.perfect_window==0,"sidestep projectile")
	g.attack_buffer = true
	for i in 24: if b.shots.is_empty() or b.shots.back().enemy: tick(1)
	check(b.counter==0 and b.combo==3 and not b.shots.is_empty() and b.shots.back().power>2,"queued counter")
	g.respawn()
	g.dodge()
	tick(10)
	g.test_hit(g.player.position,1)
	check(g.health==5 and b.counter==0,"late dodge immunity without counter")
	g.respawn()
	g.dodge()
	g.test_hit(g.player.position,1)
	tick(66)
	check(b.counter==0,"counter expires")
	g.respawn()
	var foe = b.enemies[0]
	var other = b.enemies[1]
	foe.position = g.player.position+Vector3.FORWARD*4
	other.position = g.player.position+Vector3.BACK*4
	b.acquire()
	check(b.aim==foe,"prefer camera direction")
	other.position = foe.position+Vector3(.3,0,.25)
	b.acquire()
	check(b.aim==foe,"avoid target jitter")
	for enemy in b.enemies:
		enemy.state = "rest"
		enemy.timer = 0
	tick(1)
	check(foe.state=="tell" and other.state!="tell","stagger windups")
	tick(35)
	check(foe.trace.visible and foe.windup>foe.timer,"charge warning")
	if "--capture" in OS.get_cmdline_user_args():
		g.attack_buffer = true
		tick(2)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/combat.png")
	g.respawn()
	for hazard in ["rain","ring","charge"]:
		g.respawn()
		g.invincible = 0
		g.dodge()
		match hazard:
			"rain":
				b.refrain.rain_at(g.player.position,0)
				b.refrain.rain.back().age = .99
			"ring":
				b.refrain.ring(g.player.position+Vector3.RIGHT*.4)
			"charge":
				var attacker = b.enemies[0]
				attacker.position = g.player.position+Vector3.RIGHT*.8
				attacker.state = "charge"
				attacker.charge_dir = Vector3.LEFT
				attacker.timer = .3
		tick(1)
		check(g.health==5 and b.counter>0,hazard+" perfect dodge")
	g.respawn()
	var dummy = b.enemies[0]
	dummy.hp = 500
	dummy.position = g.player.position+Vector3.FORWARD*3
	b.acquire()
	b.combo = 2
	b.chain_time = .2
	b.shoot()
	tick(10)
	check(dummy.hp==450,"Fire finisher deals 25 doubled against Nature")
	g.respawn()
	g.speed = Vector3.RIGHT*6
	tick(1)
	check(g.speed.x>0 and g.speed.x<6,"progressive brake")
	tick(6)
	check(g.speed.is_zero_approx(),"full stop")
	g.camera.still_view = true
	g.dodge()
	tick(5)
	check(g.camera.shake==0 and g.camera.fov==54,"reduced effects")
	g.respawn()
	press_key(KEY_SPACE,true)
	tick(2)
	press_key(KEY_SPACE,false)
	tick(12)
	check(g.spirit.position.y<1.1 and g.spirit.position.y>.45,"short hop")
	g.respawn()
	g.leap()
	tick(19)
	check(g.spirit.position.y>1.35,"full jump")
	tick(20)
	g.leap()
	tick(6)
	check(g.jump>6,"queued jump on landing")
	g.respawn()
	press_key(KEY_W,true)
	press_key(KEY_K,true)
	tick(15)
	check(g.speed.length()>8.4,"sprint")
	press_key(KEY_K,false)
	press_key(KEY_CTRL,true)
	tick(12)
	check(absf(g.speed.length()-2.55)<.05,"precision walk")
	press_key(KEY_CTRL,false)
	press_key(KEY_W,false)
	g.camera.obstacles = [[Vector3.BACK*6,.8]]
	var limit = g.camera.safe_range(Vector3.UP,Vector3.BACK,8.0)
	check(limit>4.6 and limit<5,"boom retracts before trunk")
	check(g.camera.safe_range(Vector3.UP,Vector3.RIGHT,8.0)==8.0,"clear boom")
	g.respawn()
	press_key(KEY_L,true)
	tick(45)
	check(b.charging and b.shots.is_empty() and g.spirit.focus_orb.visible,"held heavy anticipates")
	if "--capture" in OS.get_cmdline_user_args():
		g.camera.position = g.player.position+Vector3(-1.32,1.45,-3.55)
		g.camera.look_at(g.player.position+Vector3.UP)
		g.hud.hide()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/spirit.png")
		g.hud.show()
	press_key(KEY_L,false)
	tick(8)
	check(b.shots.back().power>2.5 and b.heavy_rest>2,"release charged cast")
	b.begin_charge()
	check(not b.charging,"heavy cooldown")
	g.respawn()
	b.begin_charge()
	tick(10)
	b.release_charge()
	tick(1)
	check(b.combo==1 and b.heavy_rest==0,"early release becomes light")
	b.begin_charge()
	tick(8)
	g.dodge()
	check(not b.charging and g.spirit.charge==0,"dash cancels windup")
	g.respawn()
	foe = b.enemies[0]
	other = b.enemies[1]
	foe.position = g.player.position+Vector3.RIGHT*5
	other.position = g.player.position+Vector3.LEFT*10
	press_key(KEY_T,true)
	press_key(KEY_T,false)
	other.position = g.player.position+Vector3.FORWARD*2
	tick(42)
	check(b.locked==foe and b.aim==foe,"lock survives closer threat")
	check(g.camera.yaw<-1.2 and g.spirit.facing.x>.9,"track right flank")
	other.interrupt()
	check(other.stagger>0 and not other.tell.visible and other.state=="rest","break windup")
	foe.hp = 0
	tick(1)
	check(b.locked==null and b.aim==other,"release fallen target")
	g.respawn()
	b.clear()
	g.chapter = 3
	for el in 4:
		g.attune(el)
		# They open for the change itself, and fold away again.
		tick(14)
		check(g.spirit.adornments[el][0].visible or el==0,"a change shows")
		tick(18)
		check(not g.spirit.adornments[(el+1)%4][0].visible,"one form at a time")
		if "--capture" in OS.get_cmdline_user_args():
			g.camera.position = g.player.position+Vector3(1.0,1.61,3.86)
			g.camera.look_at(g.player.position+Vector3.UP)
			g.hud.hide()
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://build/form%d.png"%el)
			g.hud.show()
	g.health = 1
	g.invincible = 0
	g.hurt_player()
	tick(42)
	check(g.spirit.fallen==1 and g.spirit.visible,"defeat pose")
	g.activate("Retry checkpoint")
	tick(1)
	check(g.spirit.fallen==0 and g.spirit.visible,"recovery pose")
	g.start(false)
	var map = g.Map
	var garden = g.garden
	check(garden.tier==0 and not garden.bridge.visible,"new garden dormant")
	g.opened = 1
	g.quiet = true
	g.respawn()
	g.player.position = map.DOCK
	g.camera.preset = 0
	g.camera.reset_view()
	g.camera.heading = -PI/2
	g.camera.yaw = -PI/2
	press_key(KEY_W,true)
	tick(118)
	press_key(KEY_W,false)
	tick(10)
	check(garden.inside and g.player.position.y==map.HAVEN.y,"cross garden bridge")
	if "--capture" in OS.get_cmdline_user_args():
		g.message_time = 0
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/garden.png")
	g.player.position = map.HAVEN+garden.POS[1]
	tick(1)
	g.ring()
	check(garden.tier==0,"wrong element cannot solve")
	for tier in 4:
		g.chapter = tier
		g.opened = tier+1
		if tier==2:
			g.player.position = map.HAVEN+garden.POS[0]
			tick(1)
			g.attune(0,false)
			g.ring()
			check(garden.step==0 and garden.tier==2,"wrong station restarts song")
		for el in garden.SONGS[tier]:
			g.player.position = map.HAVEN+garden.POS[el]
			tick(1)
			g.attune(el,false)
			g.ring()
		check(garden.tier==tier+1 and garden.blooms[tier].visible,"restore flower")
	g.start(true)
	check(garden.tier==4 and g.chapter==3,"flowers persist")
	press_key(KEY_V,true)
	press_key(KEY_V,false)
	press_key(KEY_RIGHT,true)
	press_key(KEY_RIGHT,false)
	check(g.mode=="atlas" and g.slot==5,"garden destination after restoration")
	press_key(KEY_ENTER,true)
	press_key(KEY_ENTER,false)
	tick(1)
	check(g.mode=="play" and garden.inside and g.stage==0 and g.chapter==3,"garden travel keeps campaign chapter")
	g.warp(3)
	tick(1)
	press_key(KEY_P,true)
	press_key(KEY_P,false)
	check(g.mode=="mastery" and g.mastery.level(g)>1,"open mastery")
	g.mastery.choose(g,1)
	g.mastery.choose(g,8)
	check(g.mastery.equipped(g,0)==1 and g.mastery.dye==1,"equip branch and dye")
	if "--capture" in OS.get_cmdline_user_args():
		g.hud.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/mastery.png")
	g.start(true)
	check(g.mastery.dye==1 and g.mastery.equipped(g,0)==1,"load mastery")
	g.quiet = false
	g.mastery.choose(g,0)
	g.mastery.choose(g,8)
	check(g.mastery.dye==1 and g.mastery.equipped(g,0)==1,"combat prevents branch and dye changes")
	g.quiet = true
	g.mastery.choose(g,3)
	g.attune(1,false)
	b.combo = 2
	b.shoot()
	check(b.shots.size()==5,"undertow")
	b.clear()
	g.mastery.choose(g,2)
	g.hostile_shot(g.player.position,Vector3.RIGHT,false)
	b.combo = 2
	b.shoot()
	check(b.shots.front().left==0,"breakwater")
	b.clear()
	b.wave(3)
	# Place both enemies in the current arena so knockback stays on the same island.
	foe = b.enemies[0]
	other = b.enemies[1]
	foe.position = g.player.position+Vector3.FORWARD*2
	other.position = foe.position+Vector3.RIGHT*4
	g.attune(0,false)
	b.combo = 2
	b.shoot()
	b.strike(foe,b.shots.back())
	check(other.hp<other.maximum,"sunburst")
	g.mastery.choose(g,0)
	b.cooldown = 0
	b.combo = 2
	b.shoot()
	b.strike(other,b.shots.back())
	check(other.burn_ticks==3,"afterglow")
	b.clear()
	b.wave(3)
	foe = b.enemies[0]
	other = b.enemies[1]
	other.position = foe.position+Vector3.RIGHT*1.5
	g.attune(2,false)
	g.health = 2
	b.life_sap = 2
	b.shoot()
	b.strike(foe,b.shots.back())
	check(g.health==3,"orchard")
	g.mastery.choose(g,5)
	b.combo = 2
	b.cooldown = 0
	b.shoot()
	b.strike(foe,b.shots.back())
	check(other.stun>.7,"bramble ring")
	b.clear()
	g.mastery.choose(g,7)
	g.attune(3,false)
	b.combo = 2
	b.shoot()
	tick(31)
	check(b.shots.front().returning,"crosswind")
	b.clear()
	g.mastery.choose(g,6)
	g.leap()
	tick(4)
	g.dodge()
	check(g.recovery<.4,"slipstream")
	g.start(false)
	check(g.mastery.equipped(g,0)==-1 and g.mastery.dye==0,"reset mastery")
	check(garden.tier==0 and not garden.blooms[0].visible,"flowers reset")
	preload("res://tests/hollow.gd").new().run(self)
	guardian_checks()
	resonance_checks()
	audio_checks()
	threat_checks()
	motion_checks()
	preload("res://tests/animation.gd").new().run(self)
	preload("res://tests/targeting.gd").new().run(self)
	preload("res://tests/forge_arts.gd").new().run(self)
	gate_checks()
	preload("res://tests/archive.gd").new().run(self)
	var creek = Vector3(g.Map.stream_x(0),0,0)
	var shore = Vector3(-6,0,0)
	var channel = g.Flight.ground(creek,0)
	check(channel.y<-.10 and g.Map.wet_feet(0,channel),"shallow creek floor")
	check(g.Flight.ground(shore,0).y>.1 and not g.Map.wet_feet(0,shore),"dry hills")
	for i in 4:
		var pts = g.Map.path(i)
		check(absf(g.Flight.ground(pts[0],i+1).y-pts[0].y)<.02,"landing matches bridge")
	b.clear()
	g.low = false
	for i in b.motes.CAPACITY+12:
		b.mote(Vector3(0,0,i),"ffffff",Vector3.UP,.1,.01 if i%2==0 else .8)
	check(b.motes.count==b.motes.CAPACITY,"mote capacity bound")
	b.animate(.1)
	check(b.motes.count==b.motes.CAPACITY/2 and b.motes.multimesh.visible_instance_count==b.motes.count,"mote compaction")
	b.animate(.8)
	check(b.motes.count==0 and b.motes.multimesh.visible_instance_count==0,"motes expire")
	g.sound.stop_all()
	if DisplayServer.get_name()!="headless": await create_timer(.24).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	await process_frame
	print(checks," combat checks, ",failures," failures")
	quit(1 if failures else 0)

func gate_checks():
	var arches = g.island.crossings
	for i in 4:
		var p = g.Map.exit_point(i)
		var gate = arches.gates[i]
		arches.snap(i)
		check(gate.clock==0 and gate.leaves.size()==2,"two closed leaves at gate %d"%i)
		var start = gate.seal.position
		var opened = i+1
		arches.tick(arches.OPEN_TIME[i]*.43,opened)
		check(arches.passable(opened,p)==i and gate.seal.position.y>start.y,"moving seal holds the lane")
		check(arches.passable(opened,g.Map.HAVEN)==opened,"remote side paths remain available")
		arches.render(i,arches.CLEAR[i]-.001)
		check(arches.passable(opened,p)==i,"crossing remains locked until its threshold")
		arches.render(i,arches.CLEAR[i])
		if i==1:
			for door in gate.leaves:
				check(door.position.y<-5.16,"last finial clears the water bridge")
		check(arches.passable(opened,p)==opened,"crossing opens at its own threshold")
		arches.tick(arches.OPEN_TIME[i]*.11,opened)
		check(arches.passable(opened,p)==opened,"clearance at the end of travel")
		arches.snap(opened)
		check(gate.clock==1 and gate.seal.position.y>3.8,"restored crossing snaps open")
		for door in gate.leaves:
			check(door.transform.is_finite() and door.scale.x>0,"valid opening transformation")
	arches.snap(0)

func guardian_checks():
	var b = g.battle
	var hazards = b.refrain
	g.start(false)
	for index in range(1,5):
		b.clear()
		g.chapter = index
		g.stage = index
		g.opened = index
		g.verse = 0 if index==4 else g.Map.SCORES[index].size()
		g.guarding = index!=4
		g.update_runes()
		for j in 45: g.island.tick(1.0/60,index)
		for rune in g.island.runes:
			if rune.stage==index:
				check(rune.root.scale.y<.22 and rune.block[2]<.73,"sentry lowers shrine and camera bounds")
		if index<4: b.guard(index)
		else: b.wave(index)
		var foe = b.enemies[0]
		var director = foe.guardian
		var base = g.Map.CENTERS[index]
		foe.position = base
		g.player.position = base+Vector3.BACK*7
		check(director.phase_count==(4 if index==4 else 2),"regional phase count")
		for phase in director.phase_count:
			if phase:
				g.hostile_shot(foe.position,Vector3.BACK,false)
				var goal = floori(foe.maximum*(1.0-float(phase)/director.phase_count))
				foe.take_hit(ceili((foe.hp-goal)*.5),foe.weak,Vector3.ZERO)
				check(foe.phase==phase and foe.attack_index==0,"advance once and reset pattern")
				check(b.shots.back().left==0 and not foe.tell.visible,"phase change retires incoming attacks")
				if index==4: check(foe.affinity==director.WARD[phase],"keeper affinity follows the verse")
			var sequence = director.PAGES[index][phase]
			for attack in sequence:
				hazards.reset()
				foe.prepare(Vector3.BACK,7)
				check(foe.attack==attack and foe.tell.visible and foe.windup>.55,"telegraph "+str(attack))
				var amount = b.shots.size()
				foe.strike()
				var valid = false
				match attack:
					0: valid = foe.state=="charge"
					1,2: valid = b.shots.size()-amount==foe.trace.count
					3: valid = hazards.rain.size()==3
					4: valid = hazards.volleys.size()>=2
					5: valid = hazards.rings.size()==1
					6: valid = hazards.walls.size()==1
					7: valid = hazards.rings.size()==2 and hazards.rings[1].age<-.9
					8: valid = hazards.rain.size()==5
				check(valid and not foe.tell.visible and not foe.trace.visible,"release "+str(attack))
		hazards.reset()
		foe.prepare(Vector3.BACK,7)
		director.interrupt((foe.weak+1)%4,false)
		check(foe.state=="tell","wrong element cannot break a boss tell")
		director.interrupt(foe.weak,false)
		check(foe.state=="rest" and foe.stagger>0 and director.opening>0,"charged weakness interrupt")
		foe.prepare(Vector3.BACK,7)
		director.interrupt(foe.weak,true)
		check(foe.state=="tell","boss interrupt has recovery")
		if index==2:
			for test in 3:
				g.health = 5
				g.invincible = 0
				g.dash = 0
				g.perfect_window = 0.0
				g.player.position = base+Vector3.BACK*7
				var wall = hazards.score_wall(foe,Vector3.BACK,-1.0)
				if test==0: g.player.position += wall.cross_axis*wall.gap
				for j in 126:
					if test==2 and j==106:
						g.dodge_origin = g.player.position
						g.perfect_window = .11
						g.player.position += wall.cross_axis*wall.gap
					hazards.tick(1.0/60)
				if test==0: check(g.health==5 and not wall.spent,"golden staff gap is safe")
				if test==1: check(g.health==4 and wall.spent,"solid part of staff hits exactly once")
				if test==2: check(g.health==5 and b.challenger==foe and wall.spent,"vacated lane earns a counter")
				hazards.reset()
		g.perfect_window = 0
		g.health = 5
		g.invincible = 0
		g.player.position = base+Vector3.BACK*2
		g.spirit.position.y = .68
		hazards.ring(base,0,foe)
		for j in 30: hazards.tick(1.0/60)
		g.spirit.position.y = 0
		check(g.health==5,"jump clears travelling ring")
		b.clear()
		check(hazards.walls.is_empty() and hazards.rain.is_empty() and hazards.rings.is_empty() and hazards.volleys.is_empty(),"checkpoint clears all hazards")
	g.start(false)

func resonance_checks():
	var b = g.battle
	b.clear()
	b.wave(0)
	var foe = b.enemies[0]
	for first in 4:
		for second in 4:
			if second==first: continue
			for third in 4:
				if third in [first,second]: continue
				foe.mark = -1
				foe.chord = 0
				b.surge = 0
				b.heavy_rest = 2
				var single = b.mark_hit(foe,first)
				var pair = b.mark_hit(foe,second)
				var chord = b.mark_hit(foe,third)
				check(single==0 and pair>0 and chord==24 and foe.chord==0 and b.surge==.25 and is_equal_approx(b.heavy_rest,.8),"three-note sequence %d%d%d"%[first,second,third])
	b.mark_hit(foe,0)
	b.mark_hit(foe,1)
	b.mark_hit(foe,0)
	check(foe.chord==3,"repeated note is not a third school")
	foe.state = "rest"
	foe.timer = 10
	for j in 150: foe.step(1.0/60,[foe])
	check(foe.chord==0 and b.mark_hit(foe,3)!=24,"chord window expires")
	b.clear()
	b.wave(0)
	foe = b.enemies[0]
	foe.position = g.player.position+Vector3.FORWARD*2.5
	foe.hp = 500
	g.chapter = 3
	b.aim = foe
	g.attune(2,false)
	b.heavy_ready = true
	b.shoot()
	for i in 9: b.tick(1.0/60,false)
	check(foe.stun>.94 and b.ribbons.points>0,"charged roots persist and bloom")
	b.surge = 1
	g.health = 2
	b.nova()
	check(g.health==3 and b.surge==0,"Nature Nova restores a heart")
	g.attune(3,false)
	g.double_jump = true
	g.recovery = .82
	b.surge = 1
	b.nova()
	check(not g.double_jump and g.recovery==0,"Wind Nova restores mobility")
	for i in b.ribbons.MAX_IMPACTS+4: b.ribbons.hit(Vector3.ZERO,i%4)
	check(b.ribbons.impacts.size()==b.ribbons.MAX_IMPACTS,"bounded impact queue")
	b.clear()
	check(b.ribbons.impacts.is_empty() and b.ribbons.trails.is_empty() and b.ribbons.ink.get_surface_count()==0,"effects reset on travel")
	b.wave(0)
	foe = b.enemies[0]
	foe.hp = 500
	foe.take_hit(5,1,Vector3.ZERO)
	foe.take_hit(6,1,Vector3.ZERO)
	check(b.numbers.size()==1 and b.numbers[0].amount==11,"simultaneous water streams share one number")
	b.clear()

func audio_checks():
	g.start(false)
	var bank = g.sound
	for i in range(2,8):
		var sample = bank.tracks[i].stream
		var seconds = 10.88 if i==6 else 21.76
		check(absf(sample.get_length()-seconds)<.005 and absf(sample.loop_end/float(sample.mix_rate)-seconds)<.005,"arrangement aligned %d"%i)
	check(bank.surface(0,Vector3.ZERO)=="cobble","paved footstep")
	check(bank.surface(0,Vector3(-3,0,5))=="soil","earth footstep")
	check(bank.surface(0,Vector3(g.Map.stream_x(2),0,2))=="wading","creek footstep")
	check(bank.surface(1,g.Map.path(1)[0].lerp(g.Map.path(1)[1],.5))=="timber","bridge footstep")
	check(bank.surface(2,g.Map.observatory(2))=="tinkle","glass footstep")
	for i in 100: bank.mix(.016,g)
	check(bank.levels[6]>.7 and bank.levels[1]==0,"combat pulse")
	g.stage = 1
	bank.mix(.1,g)
	check(bank.levels[2]>0 and bank.levels[2]<.2 and bank.levels[0]>.7,"soft region entrance")
	bank.play_song(true)
	bank.mix(.15,g)
	check(bank.levels[0]>0 and bank.levels[1]>0,"score crossfade overlap")
	g.stage = 4
	for i in 100: bank.mix(.016,g)
	check(bank.levels[0]==0 and bank.levels[6]==0 and bank.levels[1]==1,"boss music takes over")
	bank.play_song(false)
	g.stage = 0
	g.change_setting(5,-1)
	g.change_setting(6,-2)
	g.change_setting(7)
	g.change_setting(8)
	g.load_options()
	check(bank.music_level==3 and bank.effects_level==2 and g.invert_y and not g.impact_pause,"mix and accessibility preferences persist")
	g.change_setting(5,1)
	g.change_setting(6,2)
	g.change_setting(7)
	g.change_setting(8)

func threat_checks():
	var b = g.battle
	b.clear()
	b.wave(1)
	var shell = b.enemies.back()
	var start = g.Map.CENTERS[1]
	g.player.position = start+Vector3.BACK*4
	shell.position = start
	shell.rotation.y = 0
	check(shell.kind==shell.SHELL and shell.guarded(),"shell patrols behind guard")
	var hp = shell.hp
	shell.take_hit(15,0,Vector3.FORWARD)
	check(shell.hp==hp-5,"armor covers the front")
	shell.take_hit(15,0,Vector3.BACK)
	check(shell.hp==hp-20,"rear remains vulnerable")
	shell.take_hit(12,1,Vector3.FORWARD)
	check(shell.hp==hp-44 and not shell.guarded(),"water breaks fire armor")
	shell.broken = 0
	shell.slow = 0
	shell.position = start
	shell.prepare(Vector3.BACK,4.0)
	check(shell.trace.visible and is_equal_approx(shell.trace.distance,6.2),"shell projects its charge")
	var end = shell.trace.goal
	g.player.position = start+Vector3.RIGHT*5
	for j in 59: shell.step(1.0/60,[shell])
	check(shell.state=="charge" and not shell.trace.visible,"sweep closes on launch")
	for j in 38: shell.step(1.0/60,[shell])
	check(shell.position.distance_to(end)<.02 and shell.broken>0,"charge commits to warned destination")
	b.clear()
	b.wave(2)
	var kite = b.enemies.back()
	start = g.Map.CENTERS[2]
	g.player.position = start+Vector3.BACK*5
	kite.position = start
	kite.evade_time = 0
	kite.state = "rest"
	b.aim = kite
	kite.step(1.0/60,[kite])
	check(kite.kind==kite.KITE and kite.state=="swoop","kite evasion")
	for j in 20: kite.step(1.0/60,[kite])
	check(absf(kite.position.x-start.x)>1.6 and kite.evade_time>2,"one lateral step before cooldown")
	g.speed = Vector3.ZERO
	kite.prepare(Vector3.BACK,4.0)
	check(kite.trace.count==3 and kite.trace.visible,"three lanes shown before volley")
	kite.strike()
	check(b.shots.size()==3 and b.shots[1].owner==kite and b.shots[1].loft>.26,"flying volley originates at the caster")
	for j in 3:
		var expected = kite.charge_dir.rotated(Vector3.UP,kite.aim_angles[j])
		check(expected.distance_to(b.shots[j].direction)<.001,"projectile follows its warning")
	var closer = b.enemies[0]
	closer.position = g.player.position+Vector3.FORWARD
	g.perfect_window = .1
	g.test_hit(g.player.position,.6,.8,0,kite)
	b.acquire()
	check(b.aim==kite,"counter recognizes the attacker")
	b.locked = closer
	b.acquire()
	check(b.aim==closer,"manual lock overrides counter")
	b.locked = null
	b.acquire()
	b.shoot()
	check(b.shots.back().riposte and b.shots.back().target==kite,"counter commits to the caster")
	b.clear()
	check(b.challenger==null,"counter dismissed with wave")
	b.wave(0)
	var sleeper = b.enemies[0]
	g.player.position = Vector3.BACK*11
	for j in 34: sleeper.step(1.0/60,[sleeper])
	check(sleeper.state=="sleep" and sleeper.home.distance_to(sleeper.position)>.24,"patrol before detection")
	sleeper.take_hit(3,0,Vector3.ZERO)
	sleeper.step(.1,[sleeper])
	check(sleeper.state=="rest","ranged hit alerts patrol")

func motion_checks():
	# Sample at three simulation rates. Position and apex should be stable
	# independently from the window's rendering rate.
	g.start(false)
	g.battle.clear()
	g.camera.obstacles = []
	for rate in [30,60,120]:
		var dt = 1.0/rate
		g.player.position = Vector3.ZERO
		g.spirit.position = Vector3.ZERO
		g.speed = Vector3.ZERO
		g.recovery = 0
		g.spirit.facing = Vector3.FORWARD
		g.dodge()
		for i in ceili(rate*g.DASH_DURATION):
			g.travel(dt)
		check(absf(g.player.position.z+3.1977)<.005,"integrated dodge at %d Hz"%rate)
		g.leap()
		var top = 0.0
		for i in rate:
			g.travel(dt)
			top = maxf(top,g.spirit.position.y)
		check(absf(top-1.5013)<.01 and g.spirit.position.y==0,"jump arc at %d Hz"%rate)
		g.dodge()
		for i in floori(rate*.71): g.travel(dt)
		g.dodge()
		for i in ceili(rate*.105): g.travel(dt)
		check(g.dash>0 and g.dash_buffer==0,"buffered dodge at %d Hz"%rate)
		g.dash = 0
		g.jump = 0
	g.camera.reset_view()
	g.camera.follow(.01,Vector3.ZERO,0,false,false,true)
	var behind_seed = g.camera.position.lerp(Vector3.UP,.49)
	check(g.camera.collectible_scale(behind_seed,Vector3.ZERO)<.05,"close sunseed clears camera sightline")
	check(is_equal_approx(g.camera.collectible_scale(Vector3.FORWARD*3,Vector3.ZERO),1),"far sunseed remains full size")
	var before = g.camera.distance
	g.camera.obstacles = [[Vector3.BACK*5.5,.8,6.0]]
	var max_change = 0.0
	for i in 30:
		g.camera.follow(1.0/60,Vector3.ZERO,0,false,false)
		max_change = maxf(max_change,absf(g.camera.distance-before))
		before = g.camera.distance
	check(max_change<=.235 and before<4.8,"damped collision retraction")
	g.camera.obstacles = [[Vector3.BACK*5.5,.8,1.0]]
	for i in 90: g.camera.follow(1.0/60,Vector3.ZERO,0,false,false)
	check(absf(g.camera.distance-g.camera.reach)<.08,"clear low obstacle on release")
	g.camera.obstacles = g.island.blocks
