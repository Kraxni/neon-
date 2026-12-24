extends SceneTree
## godot --headless --script res://tests/tricks.gd
## The rules of every trick floor, and the promises each hour makes with them.
var g
var s
var w
var checks = 0
var failed = 0
var path = "user://tricks-%s.cfg"%Time.get_ticks_usec()

func _initialize(): call_deferred("run")

func check(ok,msg):
	checks += 1
	if not ok:
		printerr("FAILED: ",msg)
		failed += 1

func tick(n=1):
	for i in n:
		g._physics_process(1/60.0)
		if g.mode=="talk": s.end_scene()
		g.health = 5
		g.invincible = 1

func enter(hour):
	s.enter(hour)
	s.end_scene()
	for k in s.Script_.SCENES: s.flags["seen:"+k] = true
	w = s.world
	w.storm = null

func first(trick,n=0): return w.plats.filter(func(q): return q.get("trick","")==trick)[n]

func stand(plat):
	s.place_hero(plat.p)
	s.stand = plat

func run():
	seed(4)
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	s = g.saga
	s.begin(false)
	s.done = 6
	enter(0)
	var pair = w.tricks.pairs[0]
	var level = pair.a.p.y
	stand(pair.a)
	tick(40)
	check(pair.a.p.y<level-.3 and pair.b.p.y>level+.3,"standing on one pan lifts the other")
	check(g.player.position.y<level-.3 and s.stand==pair.a,"the pan takes the hero down with it")
	tick(120)
	check(pair.b.p.y-pair.a.p.y>1.6,"waiting too long puts the far pan out of reach")
	s.place_hero(w.spawn)
	tick(120)
	check(absf(pair.a.p.y-level)<.02 and absf(pair.b.p.y-level)<.02,"left alone, the scales come level")
	enter(1)
	for n in 2:
		var belt = first("belt",n)
		stand(belt)
		var z = g.player.position.z
		tick(30)
		check(signf(g.player.position.z-z)==signf(belt.flow.z) and absf(g.player.position.z-z)>1.2,"belt %d carries whoever stands on it"%n)
	enter(2)
	var up = first("page",0)
	var down = first("page",1)
	tick(20)
	check(up.on!=down.on,"one side lies flat while the other hangs")
	var was = up.on
	s.place_hero(w.spawn)
	tick(3)
	g.leap()
	tick(2)
	check(up.on!=was and down.on==was,"a jump turns the leaf")
	tick(80)
	check(up.on!=was,"landing does not turn it back")
	enter(3)
	var deck = first("balloon")
	stand(deck)
	tick(170)
	check(deck.p.distance_to(deck.base+deck.climb)<.05 and g.player.position.y>deck.base.y+deck.climb.y-.1,"a balloon takes the hero all the way up")
	s.place_hero(w.spawn)
	tick(260)
	check(deck.p.distance_to(deck.base)<.05,"and comes back for the next one")
	enter(4)
	var step = first("star")
	var lamp = w.tricks.stars[step.star]
	tick(2)
	check(not step.on,"no starlight, no stairs")
	check(w.struck(lamp.p,.5,0,Vector3.FORWARD),"any blow lights the lamp")
	tick(2)
	check(step.on,"the stairs are there while it burns")
	tick(int(lamp.limit*60)+5)
	check(not step.on and not lamp.lit,"and gone when it does not")
	enter(5)
	for school in 4:
		g.attune(school,false)
		tick(2)
		check(w.plats.filter(func(q): return q.get("trick","")=="hue").all(func(q): return q.on==(q.school==school)),"school %d carries its own colour only"%school)
	var paper = w.plats.filter(func(q): return q.get("school",-1)==0)[0]
	g.attune(0,false)
	tick(2)
	stand(paper)
	tick(10)
	check(s.rooted,"the right coat holds")
	g.attune(1,false)
	tick(12)
	check(not s.rooted,"the wrong one does not")
	# What every hour owes the player.
	var mine = [13,14,15,16,17,18,19]
	var letters = {}
	for hour in 7:
		enter(hour)
		var kinds = {}
		for p in w.plats: if p.has("trick"): kinds[p.trick] = true
		check(kinds.has(["pan","belt","page","balloon","star","hue","pan"][hour]),"hour %d has its trick"%hour)
		if hour==6: check(kinds.size()==6,"the last hour uses all six")
		var roles = {}
		for a in w.arenas: for wave in a.waves: for e in wave: roles[e[2]] = true
		check(roles.has(mine[hour]),"hour %d has its resident"%hour)
		check(w.arenas.filter(func(a): return a.boss=="").size()>=3,"hour %d has fights enough"%hour)
		var post = w.props.filter(func(q): return q.kind=="letter").map(func(q): return q.index)
		post.sort()
		check(post==[s.post(hour,0),s.post(hour,1),s.post(hour,2),s.post(hour,3)],"hour %d hides four letters %s"%[hour,post])
		for i in post: letters[i] = true
		var lamps = w.props.filter(func(q): return q.kind=="lantern").map(func(q): return q.id)
		var once = {}
		for id in lamps: once[id] = true
		check(once.size()==lamps.size() and lamps.size()>=9,"hour %d has %d lanterns, no two alike"%[hour,lamps.size()])
	check(letters.size()==s.LETTERS and s.Script_.LETTERS.size()==s.LETTERS,"twenty-eight letters, each written once")
	print("%d trick checks, %d failed"%[checks,failed])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(failed>0))
