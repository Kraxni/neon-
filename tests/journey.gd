extends SceneTree
# Scripted playthrough from spawn to finish with physical input only.
const Map = preload("res://game/chart.gd")
var g
var keys = []
var frames=0
var logtxt=""
var failures=0
func _initialize(): call_deferred("run")

func press(k):
	var event=InputEventKey.new()
	event.pressed=true
	event.physical_keycode=k
	g._unhandled_input(event)

func controls(next):
	for k in keys+next:
		if (k in keys) == (k in next): continue
		var event=InputEventKey.new()
		event.pressed=k in next
		event.physical_keycode=k
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	keys=next

func move(to,fire=false):
	var diff=to-g.player.position
	var k=[]
	if diff.z<-.16:k.append(KEY_W)
	if diff.z>.16:k.append(KEY_S)
	if diff.x<-.16:k.append(KEY_A)
	if diff.x>.16:k.append(KEY_D)
	if fire:k.append(KEY_J)
	controls(k)
	g._physics_process(1.0/60)
	frames+=1

func path(to,margin=.46):
	for j in 400:
		if g.player.position.distance_to(to)<=margin: return
		move(to)
	printerr("Stuck near ",g.player.position," trying to walk to ",to)
	failures+=1

func run():
	g=load("res://grove.tscn").instantiate()
	if not g or not g.has_method("respawn"):
		printerr("The main scene failed to load")
		if g: g.free()
		quit(1)
		return
	g.save_path="user://walkthrough-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	for row in ["Bonus: the first journey","Begin journey"]:
		while g.menu_items()[g.slot]!=row: press(KEY_DOWN)
		press(KEY_ENTER)
	for i in 5:
		for j in 3600:
			if g.mode=="lost": break
			if g.quiet and i==g.chapter: break
			if g.battle.enemies.is_empty():
				move(Map.landing(i))
				continue
			var enemy=g.battle.enemies[0]
			if is_instance_valid(g.battle.aim): enemy=g.battle.aim
			if enemy.weak<=i and g.element!=enemy.weak: press(KEY_1+enemy.weak)
			var dest=g.player.position
			if g.player.position.distance_to(enemy.position)>7:
				dest=enemy.position
			elif j%97==0: press(KEY_SPACE)
			if g.battle.surge>=1: press(KEY_R)
			move(dest,true)
			if j%120==0: await process_frame
		print("Stage ",i,"  HP ",g.health,"   at ",g.player.position,"  frames ",frames)
		if not g.quiet:
			printerr("Battle failed ",i)
			failures+=1
			break
		controls([])
		if i==4: break
		for j in Map.SCORES[i].size():
			if not g.target: break
			path(g.target.pos,2.26)
			press(KEY_1+g.needed())
			press(KEY_F)
			for frame in 10: move(g.player.position)
		if i>0:
			for j in 1700:
				if g.quiet or g.mode=="lost": break
				if not g.battle.enemies.size():break
				var enemy=g.battle.enemies[0]
				if g.element!=enemy.weak: press(KEY_1+enemy.weak)
				var dest=g.player.position
				if g.player.position.distance_to(enemy.position)>6.5: dest=enemy.position
				if j%97==0: press(KEY_SPACE)
				if g.battle.surge>=1: press(KEY_R)
				move(dest,true)
			if not g.quiet:
				printerr("Guard failed ",i," hp ",g.health)
				failures+=1
				break
		var exit=Map.exit_point(i)
		path(exit)
		var pts=Map.path(i)
		for j in 7: path(pts[0].lerp(pts[1],j/6.0))
		path(Map.landing(i+1))
		await process_frame
	if g.chapter==4 and g.quiet:
		path(Map.CENTERS[4]+Vector3.FORWARD*8,2)
		for note in g.melody:
			press(KEY_1+note)
			press(KEY_F)
			move(g.player.position)
		print(g.mode)
	if g.mode!="won": failures+=1
	print(frames," ticks, ",failures," failures")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	quit(0 if failures==0 else 1)
