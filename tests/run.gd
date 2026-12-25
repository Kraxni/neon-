extends SceneTree
## godot --headless --script res://tests/run.gd
## Uses a fresh, isolated profile. Never writes to a player's campaign save.
const Map = preload("res://game/chart.gd")
const Flight = preload("res://game/flight.gd")
const SOLUTIONS = [[],[1,1,3,1,0,1,0,0,0],[0,0,0,3,2,0,0,0,0],[2,0,0,1,1,2,0,3,3]]
var g
var checks = 0
var failed = 0
var path = "user://test-%s.cfg"%Time.get_ticks_usec()

func _initialize():
	call_deferred("run")

func check(cond,msg):
	checks+=1
	if not cond:
		printerr("FAILED: ",msg)
		failed+=1

func spawn():
	g = load("res://grove.tscn").instantiate()
	if not g or not g.has_method("respawn"):
		printerr("The main scene failed to load")
		if g: g.free()
		quit(1)
		return
	g.save_path=path
	root.add_child(g)
	g.set_physics_process(false)

func tick(n=1,fire=false):
	for i in n:
		if fire: g.attack_buffer=true
		g._physics_process(1.0/60.0)

func key(code):
	var input = InputEventKey.new()
	input.physical_keycode=code
	input.pressed=true
	g._unhandled_input(input)

func input_key(code,on):
	var input = InputEventKey.new()
	input.physical_keycode=code
	input.pressed=on
	Input.parse_input_event(input)
	Input.flush_buffered_events()

func walk(to,limit=400):
	# Exercise acceleration, camera-relative controls and collision every tick.
	g.camera.heading=0
	g.camera.yaw=0
	for j in limit:
		var diff = Map.flat(to-g.player.position)
		if diff.length()<.32: break
		input_key(KEY_W,diff.z<-.13)
		input_key(KEY_S,diff.z>.13)
		input_key(KEY_A,diff.x<-.13)
		input_key(KEY_D,diff.x>.13)
		tick()
	for k in [KEY_W,KEY_S,KEY_A,KEY_D]: input_key(k,false)
	tick(10)
	check(g.player.position.distance_to(to)<.65,"path to %s reached %s"%[to,g.player.position])

# Moves the title cursor with real keys until the named row is selected.
func pick(label):
	for i in g.menu_items().size():
		if g.menu_items()[g.slot]==label: break
		key(KEY_DOWN)
	check(g.menu_items()[g.slot]==label,"select "+label)
	key(KEY_ENTER)

func run():
	spawn()
	check(g.mode=="title" and not g.exists,"clean title")
	pick("Controls")
	check(g.mode=="help","help entry")
	key(KEY_ESCAPE)
	check(g.mode=="title","return from help")
	g.activate("Settings")
	for i in 3:
		g.activate(g.menu_items()[2])
		check(g.camera.preset==[1,2,0][i],"camera preset %d"%i)
	g.options.turn_page(2)
	g.activate(g.menu_items()[0])
	check(g.low and not g.island.sun.shadow_enabled,"light renderer")
	g.activate(g.menu_items()[0])
	key(KEY_ESCAPE)
	pick("Bonus: the first journey")
	key(KEY_ESCAPE)
	check(g.mode=="title","the bonus page closes")
	pick("Bonus: the first journey")
	pick("Begin journey")
	tick(2)
	check(not g.saga.foyer.on and g.saga.world==null and g.spirit.position.y==0,"the waiting room makes way for the isles")
	check(g.mode=="play" and g.chapter==0 and g.health==5,"enter campaign")
	key(KEY_ESCAPE)
	var elapsed=g.elapsed
	tick(60)
	check(g.elapsed==elapsed and g.mode=="pause","pause suspends gameplay")
	key(KEY_ESCAPE)
	key(KEY_V)
	check(g.mode=="atlas","open map")
	key(KEY_ENTER)
	check(g.mode=="atlas","battle prevents warping")
	key(KEY_V)
	key(KEY_3)
	check(g.element==0,"locked element")
	key(KEY_SPACE)
	tick(12)
	check(g.spirit.position.y>1,"jump")
	key(KEY_SHIFT)
	check(g.dash>0,"dash")
	tick(45)
	check(g.spirit.position.y==0,"land")
	g.camera.adjust(-PI/2,0)
	tick(40)
	input_key(KEY_W,true)
	check(g.move_input().dot(Vector3.LEFT)>.99,"camera-relative forward")
	input_key(KEY_W,false)
	key(KEY_C)
	tick(60)
	check(absf(g.camera.yaw)<.01 and g.camera.position.y-g.player.position.y<4.6,"reset view")
	g.health=5
	g.invincible=0
	g.hurt_player()
	g.hurt_player()
	check(g.health==4,"damage grace period")
	g.invincible=0
	g.health=1
	g.hurt_player()
	check(g.mode=="lost","defeat")
	key(KEY_ENTER)
	check(g.mode=="play" and g.health==5,"retry")
	for i in 5:
		check(g.chapter==i and g.stage==i,"chapter %d"%i)
		check(g.battle.enemies.size()>0,"wave populated")
		if i<4:
			var gate=Map.exit_point(i)
			var clip=Flight.ground(gate+Map.forward(i),i)
			check((clip-gate).dot(Map.forward(i))<0,"locked gate")
		# Move to the middle of the path; use only unlocked elements and regular casts.
		if i==3:
			key(KEY_SPACE)
			tick(18)
			key(KEY_SPACE)
			check(g.double_jump and g.jump>7,"wind double jump")
			tick(65)
		g.player.position=Map.CENTERS[i]+Vector3.BACK*2.4
		for j in 2400:
			if g.quiet or g.mode!="play": break
			g.battle.acquire()
			var foe=g.battle.aim
			if not foe and j%60==0:
				var enemy=g.battle.enemies[0]
				var to=enemy.position-g.player.position
				walk(g.player.position+to.normalized()*minf(2.2,to.length()))
			if foe and foe.weak<=i and foe.weak!=g.element: key(KEY_1+foe.weak)
			if j%82==0: key(KEY_SPACE)
			if g.battle.surge>=1: key(KEY_R)
			tick(1,true)
		print("Island ",i," health ",g.health," remaining ",g.battle.enemies.size())
		check(g.quiet and g.mode=="play","clear wave %d"%i)
		if not g.quiet: break
		tick(22)
		if i==4: break
		if i>0:
			var pts=Map.branch(i)
			g.player.position=pts[0]-Map.side(i)*1.54
			walk(pts[1])
			walk(Map.observatory(i)-Map.side(i)*1.5)
			key(KEY_F)
			tick()
			check(g.mode=="loom","enter observatory %s"%i)
			check(not g.loom.solved,"puzzle starts disconnected")
			for cell in 9:
				for k in SOLUTIONS[i][cell]:
					g.turn_star(cell)
			check(g.mode=="play" and (g.gifts&(1<<i))!=0,"earn gift %s"%i)
			if g.mode!="play": key(KEY_ESCAPE)
			walk(pts[0])
			walk(pts[0]-Map.side(i)*1.65)
		if i==0:
			walk(Map.CENTERS[0]+Vector3(7.3,0,4.8))
			check(g.seed_count()==0,"high seed requires jump")
			key(KEY_SPACE)
			tick(50)
			check(g.seed_count()==1,"pick up seed")
		for j in Map.SCORES[i].size():
			if g.target==null:
				check(false,"missing objective")
				break
			g.player.position=g.target.pos+Vector3.BACK*1.65
			if i>0:
				key(KEY_1+(g.needed()+1)%(i+1))
				key(KEY_F)
				tick()
				check(g.verse==j,"reject wrong note")
			key(KEY_1+g.needed())
			key(KEY_F)
			tick()
			check(g.verse==j+1,"play chime")
		if i>0:
			check(g.guarding and not g.quiet and g.opened==i,"sentry blocks gate")
			if i==1:
				g.start(true)
				check(g.guarding and g.battle.enemies.size()==1,"sentry persists")
			key(KEY_1+i)
			for j in 1050:
				if g.quiet or g.mode=="lost": break
				if j%97==0: key(KEY_SPACE)
				if g.battle.surge>=1: key(KEY_R)
				tick(1,true)
			tick(8)
			check(g.quiet and not g.guarding,"sentry defeated")
		check(g.opened==i+1,"bridge %d opens"%i)
		if i==0:
			g.queue_free()
			await process_frame
			await process_frame
			spawn()
			check(g.exists,"saved file reopens")
			pick("Bonus: the first journey")
			pick("Continue")
			check(g.quiet and g.opened==1 and g.seed_count()==1,"resume without replay")
		g.player.position=Map.exit_point(i)-Map.forward(i)*2
		walk(Map.exit_point(i))
		for f in [.25,.5,.75,1]:
			walk(Map.path(i)[0].lerp(Map.path(i)[1],f))
		walk(Map.landing(i+1))
		await process_frame
	if g.chapter==4 and g.quiet:
		walk(Map.CENTERS[4]+Vector3.FORWARD*8)
		for note in [0,3]:
			key(KEY_1+note)
			key(KEY_F)
			tick()
		check(g.played==0,"wrong melody resets")
		for note in g.melody:
			key(KEY_1+note)
			key(KEY_F)
			tick()
		check(g.mode=="won" and g.opened==5,"finish campaign")
		key(KEY_ENTER)
		check(g.mode=="play" and g.saved_end,"free exploration")
		g.start(true)
		check(g.opened==5 and g.battle.enemies.is_empty(),"completed save stays complete")
		check(g.gifts==14,"save preserves all gifts")
		key(KEY_V)
		for i in 4: key(KEY_DOWN)
		key(KEY_ENTER)
		check(g.stage==0 and g.chapter==4 and g.mode=="play","backtrack by map")
		for i in 20:
			if g.has_seed(i): continue
			var p = g.gems[i][1]
			g.player.position = Flight.resolve(p,5,g.island.blocks)
			if i%4<2: key(KEY_SPACE)
			tick(80)
			check(g.has_seed(i),"reachable sunseed "+str(i))
		check(g.seed_count()==20 and g.max_hearts()==9,"collect all hearts")
		g.start(false)
		check(g.chapter==0 and g.seed_count()==0 and not g.saved_end,"new journey")
		var foe = g.battle.enemies[0]
		for el in 4:
			for second in range(el+1,4):
				# Treat each of the six pairs as an independent encounter.
				foe.mark=-1
				foe.chord=0
				foe.chord_time=0
				g.battle.mark_hit(foe,el)
				check(g.battle.mark_hit(foe,second)>0 and foe.mark==-1,"element reaction")
		g.battle.surge=1
		g.hostile_shot(g.player.position,Vector3.RIGHT,false)
		key(KEY_R)
		check(g.battle.surge==0 and g.battle.shots[0].left==0,"nova consumes energy and blocks shots")
	g.sound.stop_all()
	await create_timer(.24).timeout
	g.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print(checks," checks, ",failed," failures")
	quit(0 if failed==0 else 1)
