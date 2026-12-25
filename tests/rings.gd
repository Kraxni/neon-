extends SceneTree
## What a fight promises, kept: a red mark on the floor is where the blow lands
## and nowhere else, effects show in every ring there is, and the hero's feet
## and the champion's head are both on the screen.
const PATH = "user://test-rings.cfg"
const Map = preload("res://game/chart.gd")
const NAMES = {0:"blot",1:"quill",4:"beetle",5:"crane",7:"inkling",8:"brute",9:"knight",10:"nurse",11:"brolly",13:"toaster",14:"kettle",15:"worm",16:"weathercock",17:"snuffer",18:"doll"}
var checks = 0
var failed = 0
var g

func check(ok,what):
	checks += 1
	if not ok:
		failed += 1
		print("FAIL ",what)

func _initialize(): run.call_deferred()

func run():
	seed(7)
	DirAccess.remove_absolute(PATH)
	g = load("res://grove.tscn").instantiate()
	g.save_path = PATH
	root.add_child(g)
	g.set_physics_process(false)
	g.options.level = 1
	g.impact_pause = false
	g.saga.begin(false)
	g.saga.done = 6
	g.saga.arms = [0,1,2,3]
	g.saga.enter(0)
	g.saga.end_scene()
	g.saga.arena = g.saga.world.arenas[0]
	for role in NAMES: honest(role)
	for role in [0,8,9]: solid(role)
	for hour in 7: ring(hour)
	print("%d ring checks, %d failed"%[checks,failed])
	g.free()
	DirAccess.remove_absolute(PATH)
	quit(1 if failed else 0)

func marks(f):
	var all = [f.trace]
	if "bakes" in f: all.append_array(f.bakes.map(func(b): return b.mark))
	return all.filter(func(n): return n and n.visible and n.mesh and n.mesh.get_surface_count()>0)

# How far a spot is from the nearest mark on the floor. Nought is inside one.
func off(f,p):
	var best = 99.0
	var q = Vector2(p.x,p.z)
	for n in marks(f):
		var at = n.global_transform
		if n.arc==Vector2.ZERO and not n.top_level and n.girth>n.THREAD:
			var l = at.affine_inverse()*p
			best = minf(best,maxf(0,Vector2(l.x,l.z-clampf(l.z,0,n.distance-n.girth)).length()-n.girth))
			continue
		var shape = n.mesh.surface_get_arrays(0)
		var v = shape[Mesh.ARRAY_VERTEX]
		var ids = shape[Mesh.ARRAY_INDEX]
		for i in range(0,ids.size(),3):
			var c = []
			for k in 3:
				var w = at*v[ids[i+k]]
				c.append(Vector2(w.x,w.z))
			if Geometry2D.point_is_inside_triangle(q,c[0],c[1],c[2]): return 0.0
			for k in 3: best = minf(best,Geometry2D.get_closest_point_to_segment(q,c[k],c[(k+1)%3]).distance_to(q))
	return best

# Stand just outside the mark, then well inside it, and see who gets hit.
func honest(role):
	var c = g.saga.arena.center
	var tally = {true:[0,0],false:[0,0]}
	for trial in 6:
		var within = trial%2==1
		g.battle.clear()
		g.saga.spills.clear()
		g.saga.turns.reset()
		g.saga.wave = 0
		g.saga.place_hero(c+Vector3.BACK*2)
		var f = g.saga.summon([0,-3.0+.6*trial,role,2])
		f.hp = 9999
		f.maximum = 9999
		f.timer = .1
		var spot = null
		var hit = false
		var last = f
		for i in 420:
			g.saga.wave_delay = 9
			if g.mode=="talk": g.saga.end_scene()
			g.health = 5
			g.invincible = 0
			g._physics_process(1/60.0)
			if g.health<5: hit = true
			# A combination is a new mark each time, and so a new place to stand.
			if not marks(f).is_empty() and f.trace.mesh!=last and (f.state!="tell" or f.timer<=.13) and not ("bakes" in f and f.bakes.size()>0 and f.state!="reload"):
				last = f.trace.mesh
				for k in 500:
					var p = c+Vector3(randf_range(-5,5),0,randf_range(-5,5))
					var gap = Map.flat(p-f.position).length()
					var far = off(f,p)
					if within and far==0 and gap>f.radius+.5 or not within and far>.12 and far<1.2 and gap>f.radius+.9:
						spot = p
						break
			if spot==null: continue
			g.player.position = spot
			g.dodge_origin = spot
			g.speed = Vector3.ZERO
			if f.state in ["rest","stuck","reload","dizzy"] and not g.battle.shots.any(func(s): return s.enemy) and not ("bakes" in f and not f.bakes.is_empty()): break
		if spot==null: continue
		tally[within][0] += 1
		tally[within][1] += int(hit)
	check(tally[false][0]>=2 and tally[false][1]==0,"%s never hits outside its mark (%d of %d)"%[NAMES[role],tally[false][1],tally[false][0]])
	check(tally[true][0]>=2 and tally[true][1]>=tally[true][0]-1,"%s hits inside its mark (%d of %d)"%[NAMES[role],tally[true][1],tally[true][0]])

# Nobody walks through anybody, and nobody gets stuck on anybody either.
func solid(role):
	var c = g.saga.arena.center
	g.battle.clear()
	g.saga.spills.clear()
	g.saga.wave = 0
	g.saga.place_hero(c+Vector3(.12,0,3))
	var f = g.saga.summon([0,0,role,2])
	f.lift = 0
	f.dropping = false
	f.position = c
	var near = 99.0
	for i in 150:
		g.saga.wave_delay = 9
		g.health = 5
		g.invincible = 1
		f.state = "rest"
		f.timer = 99
		f.position = Vector3(c.x,f.position.y,c.z)
		g.speed = Vector3.FORWARD*6
		g.player.position += Vector3.FORWARD*.1
		g._physics_process(1/60.0)
		near = minf(near,Map.flat(g.player.position-f.position).length())
	check(near>f.radius*.6,"nobody walks through the %s (%.2f of %.2f)"%[NAMES[role],near,f.radius])

func ring(hour):
	g.battle.clear()
	g.saga.enter(hour)
	g.saga.end_scene()
	var last = null
	for a in g.saga.world.arenas:
		check(g.flair.bits.custom_aabb.has_point(a.center),"hour %d: effects reach the ring at %s"%[hour,a.center])
		if a.boss!="": last = a
	if last==null: return
	var s = g.saga
	s.place_hero(last.center+Vector3(0,0,last.radius*.45))
	g.camera.follow(.01,g.player.position,0,false,false,true)
	s.enter_arena(last)
	var worst_head = 1.0
	var worst_feet = 0.0
	var seen = 0
	for i in 500:
		g.health = 5
		g.invincible = 1
		# All the way round, near and far.
		if s.boss and seen>40:
			var round_ = Vector3.BACK.rotated(Vector3.UP,seen*.012)*lerpf(3.0,last.radius-1.2,.5+.5*sin(seen*.019))
			g.player.position = Vector3(last.center.x,g.player.position.y,last.center.z)+round_
		g._physics_process(1/60.0)
		while g.mode=="talk":
			if s.asking(): s.choose(0)
			else: s.skip_scene()
		if s.boss==null or s.boss.dropping or s.boss.hp<=0: continue
		seen += 1
		if seen<120: continue
		var tall = root.get_visible_rect().size.y
		var cam = g.camera
		var head = s.boss.position+Vector3.UP*cam.tall
		if cam.is_position_behind(head): worst_head = -1
		else: worst_head = minf(worst_head,cam.unproject_position(head).y/tall)
		worst_feet = maxf(worst_feet,cam.unproject_position(g.player.position).y/tall)
	check(seen>200,"hour %d: the champion turns up"%hour)
	check(worst_head>.04,"hour %d: the champion's head is on the screen (%.2f)"%[hour,worst_head])
	check(worst_feet<.96,"hour %d: the hero's feet are on the screen (%.2f)"%[hour,worst_feet])
