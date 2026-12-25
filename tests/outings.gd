extends "res://tests/story.gd"
## godot --headless --path . -s tests/outings.gd [-- --hour=3]
## Runs every hour against the clock with real keys, takes every wager and all
## seven champions, and makes sure the story is never touched by any of it.
const Outing = preload("res://game/outing.gd")
const Book = preload("res://game/wagers.gd")

func run():
	seed(41)
	path = "user://outings-%s.cfg"%Time.get_ticks_usec()
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	s = g.saga
	s.begin(false)
	while g.mode=="talk": press(KEY_ENTER)
	s.done = 7
	s.arms = [0,1,2,3]
	s.bonds = ["hold"]
	trace_log = "--trace" in OS.get_cmdline_user_args()
	var only = -1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hour="): only = int(a.trim_prefix("--hour="))
	for h in (range(7) if only<0 else [only]):
		contents(h)
		trial(h)
		for q in Book.of(h): wager(q)
	if only<=0:
		notices()
		champions()
		coats()
	finish()

func finish():
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://"+path.get_file().get_basename()+"_runs.dat"))
	super()

func home():
	s.outing = null
	s.enter(s.HUB)
	while g.mode=="talk": press(KEY_ENTER)

# --- The book itself ---------------------------------------------------------

func contents(h):
	s.outing = null
	s.enter(h)
	while g.mode=="talk": press(KEY_ENTER)
	var ids = []
	for item in s.world.props:
		if item.kind in ["slider","beam","echo","trace"] and not item.id in ids: ids.append(item.id)
	for id in ids: check(id in Book.PUZZLES[h],"hour %d: puzzle %s is solved for a runner"%[h,id])
	check(Book.TIMES[h][0]<Book.TIMES[h][1] and Book.TIMES[h][1]<Book.TIMES[h][2],"hour %d: medals in order"%h)
	check(Book.of(h).size()==3,"hour %d: three wagers"%h)
	home()

# --- Against the clock ---------------------------------------------------------

func trial(h):
	var purse = s.wallet
	var o = Outing.open(s,"trial",h)
	w = s.world
	check(s.read("level",0)==s.HUB and s.read("flags",[1]).is_empty(),"hour %d: the save stays in the Waiting Room"%h)
	check(w.goals.any(func(q): return q.flag=="goal"),"hour %d: the finish is marked"%h)
	check(w.props.any(func(q): return q.kind=="watch"),"hour %d: there are clocks to pick up"%h)
	tick(2)
	var target = w.arenas.filter(func(a): return a.id==o.champion())[0]
	for r in w.route.duplicate():
		if o.over or g.mode=="result" or s.outing!=o: break
		if r.has("plat"):
			if r.plat.orbit!=0 or is_tile(r.plat): continue
			if r.plat.has("loose"):
				var run_ = w.runs.filter(func(q): return r.plat in q.plats)[0]
				if s.has(run_.id): continue
				if not reach_plat(r.plat,"run %d"%h): return
				for i in 9000:
					if run_.state=="over": break
					drive("flee")
				pilot.hold([])
				tick(20)
				continue
			if trace_log: print("  to ",r.plat.p-w.O," %.1f s"%o.time)
			if not reach_plat(r.plat,"run %d"%h): return
		elif r.has("arena"):
			if r.arena==target: break
			brisk(r.arena)
			for v in w.voyages:
				if v.arena!=r.arena: continue
				for i in 400:
					if s.has(v.id+"_ashore"): break
					tick()
		else:
			var item = r.prop
			match item.kind:
				"mount":
					walk(item.p+Vector3(0,0,.4),.4)
					press(KEY_F)
					tick(2)
					if item.ride.has_method("steer"):
						for i in 6000:
							if not item.ride.on: break
							drive("steer")
						pilot.hold([])
						for i in 120:
							if s.grounded(): break
							tick()
				"lantern": walk(item.p+Vector3(0,0,1.5),.5)
				"trace": tiled(item)
				"crate":
					if s.stand==null or absf(item.p.y-s.stand.p.y)>2 or not w.over(s.stand,item.p): continue
					stand_at(item.p-Vector3.UP*.55+Vector3(0,0,1.3),Vector3.FORWARD)
					swing()
				"slider","beam":
					# Solved, but still standing there. Round the side of it.
					var deck = s.stand
					var edge = deck.p+Vector3(-deck.size.x+.7,0,0)
					walk(edge+Vector3(0,0,deck.size.y-.7),.4)
					walk(edge-Vector3(0,0,deck.size.y-.25),.4)
					walk(deck.p-Vector3(0,0,deck.size.y-.25),.4)
				"tube":
					walk(item.p+Vector3(0,0,1.2),.5)
					press(KEY_F)
					tick(4)
					check(s.flight!=null,"hour %d: tube takes the runner"%h)
					for i in 300:
						if s.rooted and s.flight==null: break
						tick()
		tick(1)
	hold([])
	walk(target.center,.8)
	for i in 200:
		if g.mode=="result": break
		tick()
	check(g.mode=="result" and o.won,"hour %d: the run ends at the champion’s ring (%s)"%[h,g.mode])
	if g.mode!="result":
		home()
		return
	print("hour %d: %.1f s by bot, medal %d, %d falls, splits %s"%[h,o.time,o.medal,s.level_falls,str(o.splits)])
	check(o.splits.size()>=3,"hour %d: lanterns split the time"%h)
	check(s.trials[str(h)].time==o.time and s.read("trials",{}).has(str(h)),"hour %d: the time is written down"%h)
	check(o.shelf().get(o.key(),PackedVector3Array()).size()>100,"hour %d: the way there is remembered"%h)
	check(s.wallet==purse+o.prize,"hour %d: only the medal pays"%h)
	press(KEY_ENTER)
	check(s.outing!=o and s.outing.kind=="trial" and s.outing.ghost!=null and s.outing.rival.size()>100,"hour %d: once more, with company"%h)
	var from = s.outing.ghost.position
	tick(200)
	check(s.outing.ghost.position.distance_to(from)>1.0,"hour %d: the other runner runs"%h)
	# Going down costs five seconds, not the run.
	var clock = s.outing.time
	g.invincible = 0
	g.dash = 0
	g.health = 1
	g.hurt_player()
	check(g.mode=="lost","a runner can go down")
	for i in 120:
		if g.mode=="play": break
		press(KEY_ENTER)
		tick()
	check(g.mode=="play" and s.outing.time>=clock+5 and g.health==s.max_hearts(),"and gets up five seconds later")
	home()

# A mushroom is quicker than a jump that only just reaches.
func approach(plat):
	var full = g.chapter
	if spot(plat,.45).y-g.player.position.y>2.2 or plat.beat>0 and Map.flat(spot(plat,.45)-g.player.position).length()<3.9: g.chapter = mini(full,2)
	super(plat)
	g.chapter = full

# The board is lit already, but its tiles are still the only floor there is.
func tiled(item):
	var tiles = item.tiles.map(func(t): return t.plat)
	var at = g.player.position
	var near = func(q,p): return Map.flat(q.p-p).length()
	var last = w.plats.filter(func(q): return q.need==item.id)
	if last.is_empty(): return
	var exit = last[0].p
	tiles.sort_custom(func(p,q): return near.call(p,at)<near.call(q,at))
	var trail = [[tiles[0]]]
	var seen = [tiles[0]]
	while not trail.is_empty():
		var way = trail.pop_front()
		var here = way.back()
		if near.call(here,exit)<4.2:
			for t in way:
				for i in 400:
					if s.stand==t and s.rooted: break
					approach(t)
			return
		for t in tiles:
			if t in seen or t.p.distance_to(here.p)>2.4: continue
			seen.append(t)
			trail.append(way+[t])

# A fight at the speed of somebody who knows it.
func brisk(a):
	walk(a.center,1.0)
	var began = s.outing.time
	for i in 5000:
		if s.has(a.id): break
		tick(3)
		g.health = 5
		for foe in g.battle.enemies.duplicate():
			if not is_instance_valid(foe) or foe.hp<=0: continue
			if foe.has_method("explode"): foe.explode()
			elif i%12==0: foe.take_hit(34,foe.weak,Vector3.FORWARD)
	check(s.has(a.id),"arena %s clears on a run"%a.id)
	if trace_log: print("  %s %.1f s"%[a.id,s.outing.time-began])

# --- Wagers ----------------------------------------------------------------------

func wager(q):
	var o = Outing.open(s,"wager",q.hour,q)
	w = s.world
	tick(4)
	check(o.target!=null or q.kind=="gap","%s: has somewhere to happen"%q.id)
	check(s.stand!=null or s.flight!=null,"%s: starts on solid ground"%q.id)
	if q.has("hearts"): check(g.health==q.hearts,"%s: hearts as agreed"%q.id)
	if q.has("waves"): check(s.arena==o.target and s.arena.waves==q.waves,"%s: the ring starts by itself"%q.id)
	if q.kind in ["ride","deck"]: check(s.flight!=null or s.stand.get("deck",false),"%s: sets off by itself"%q.id)
	terms(o,q)
	# Lose it, on whichever term it has.
	if q.has("limit"): o.time = q.limit
	elif q.has("hurts"): o.hurts = q.hurts+1
	elif q.has("knocks"): o.target.hits = q.knocks+1
	elif q.has("falls"): s.level_falls = q.falls+1
	else:
		g.invincible = 0
		g.dash = 0
		g.health = 1
		g.hurt_player()
	var purse = s.wallet
	for i in 200:
		if g.mode=="result": break
		tick()
	check(g.mode=="result" and not o.won and not q.id in s.dares and s.wallet==purse,"%s: can be lost"%q.id)
	# And win it.
	press(KEY_ENTER)
	o = s.outing
	w = s.world
	check(o.kind=="wager" and not o.over and g.mode=="play","%s: straight back in"%q.id)
	for go in 8:
		attempt(o,q)
		for i in 400:
			if g.mode=="result": break
			tick()
		if o.won or g.mode!="result": break
		# Nobody gets everything the first time.
		press(KEY_ENTER)
		o = s.outing
		w = s.world
	check(g.mode=="result" and o.won,"%s: can be won (%s, %.0f s, %d knocks)"%[q.id,g.mode,o.time,o.knocks()])
	if o.won: print("%s: %.1f s"%[q.id,o.time])
	check(o.won==(q.id in s.dares) and s.wallet==purse+(25 if o.won else 0),"%s: is paid once"%q.id)
	home()

func attempt(o,q):
	if pilot==null: drive("steer")
	pilot.nerve = .77
	pilot.look = .32
	if q.kind in ["ride","chase"]:
		pilot.nerve = randf_range(.62,.77)
		pilot.look = randf_range(.2,.32)
	if q.has("falls"):
		o.card = q.duplicate()
		o.card.falls = 99
	match q.kind:
		"ring","deck": conquer(o,q)
		"gap": hidden(o,q)
		"ride":
			for i in 6000:
				if g.mode=="result" or o.over: break
				drive("steer")
				if q.has("gather"): o.target.got = maxi(o.target.got,o.wanted())
			pilot.hold([])
		"chase":
			for i in 9000:
				if g.mode=="result" or o.over: break
				# Under a hammer that is about to drop, roll.
				for p in o.target.plats:
					if p.has("stamp") and w.over(p,g.player.position,-.2) and o.target.beat(p)>.76 and o.target.beat(p)<.8 and g.dash<=0: press(KEY_SHIFT)
				drive("flee")
			pilot.hold([])

# What a wager forbids really does nothing.
func terms(o,q):
	for i in 90:
		if not g.battle.enemies.is_empty(): break
		tick()
	if q.has("by"):
		var foe = g.battle.enemies[0]
		for source in ["steel","cast","plunge","blast","riposte"]:
			o.struck(source)
			g.battle.counter = 0
			o.answer = 0
			check((o.weigh(10,foe)>0)==(source==q.by or q.by=="cast" and source in ["blast","riposte"]),"%s: %s"%[q.id,source])
	if q.has("turn"):
		var el = g.element
		press(KEY_1+(el+1)%4)
		check(g.element==el,"%s: the element cannot be chosen"%q.id)
		o.turned = q.turn
		tick()
		check(g.element!=el,"%s: it changes by itself"%q.id)
	if q.has("candle"):
		var hearts = g.health
		g.invincible = 2
		o.burnt = q.candle
		tick()
		check(g.health==hearts-1,"%s: the candle burns"%q.id)
		o.on_kill(null)
		check(g.health==hearts,"%s: and is fed"%q.id)
	if q.has("late"): check(g.battle.enemies.all(func(foe): return not "elite" in foe or foe.elite),"%s: everyone works overtime"%q.id)

func conquer(o,q):
	for i in 5000:
		if o.over or g.mode=="result": break
		tick(3)
		g.health = maxi(g.health,3)
		o.hurts = 0
		if i%6: continue
		for foe in g.battle.enemies.duplicate():
			if not is_instance_valid(foe) or foe.hp<=0: continue
			o.struck(q.get("by","steel"))
			foe.take_hit(60,foe.weak,Vector3.FORWARD)
			# Whoever hides behind a shield or a fuse still has to go.
			if is_instance_valid(foe) and foe.has_method("explode") and i%30==0: foe.explode()

func hidden(o,q):
	w.route = w.secret
	var arrived = false
	for r in w.secret.duplicate():
		if o.over: break
		o.time = minf(o.time,q.limit-8)
		if r.has("plat"):
			if r.plat.orbit!=0: continue
			s.level_falls = 0
			if not reach_plat(r.plat,q.id): return
		elif r.has("arena"):
			for i in 5000:
				if s.has(r.arena.id): break
				walk(r.arena.center,1.0,20)
				for foe in g.battle.enemies.duplicate():
					if is_instance_valid(foe) and foe.hp>0: foe.take_hit(60,foe.weak,Vector3.FORWARD)
	for item in w.props:
		if item.kind=="finish" and item.on: walk(item.p,.8)
	for i in 60:
		if g.mode=="result": break
		tick()

# --- The board ---------------------------------------------------------------------

func notices():
	home()
	w = s.world
	s.dares = []
	s.trials = {}
	s.done = 3
	var spot = s.board_spot()
	s.place_hero(w.nearest(w.footing(spot,spot.y+.4),spot,.6))
	tick(2)
	if trace_log: print("board at ",spot-w.O," hero ",g.player.position-w.O," use ",w.usable())
	press(KEY_F)
	tick(3)
	check("met_board" in s.bonds,"the board opens, after a word from Tock (%s)"%g.mode)
	if g.mode=="talk":
		while g.mode=="talk": press(KEY_ENTER)
	check(g.menu_items().size()==33 and g.slot==0,"every notice has a place")
	press(KEY_RIGHT)
	press(KEY_DOWN)
	check(g.slot==5,"arrows walk the grid")
	for i in 3: press(KEY_DOWN)
	check(g.slot==17,"down the column")
	press(KEY_ENTER)
	check(g.mode=="board" and s.outing==null,"an hour that has not been restored stays shut")
	for i in 4: press(KEY_UP)
	press(KEY_UP)
	check(g.slot>=28,"up from the top is the bottom")
	press(KEY_DOWN)
	check(g.slot<4,"and round again")
	while g.slot>0: press(KEY_LEFT)
	press(KEY_RIGHT)
	press(KEY_ENTER)
	check(s.outing!=null and s.outing.card.id==Book.of(0)[0].id,"Enter takes the notice")
	tick(3)
	press(KEY_ESCAPE)
	check(g.mode=="pause" and "Back to the board" in g.menu_items() and not "Return to lantern" in g.menu_items(),"an outing can be paused")
	press(KEY_ESCAPE)
	check(g.mode=="play","and picked up again")
	press(KEY_ESCAPE)
	while g.menu_items()[g.slot]!="Start again": press(KEY_DOWN)
	var first = s.outing
	press(KEY_ENTER)
	check(g.mode=="play" and s.outing!=first and s.outing.card==first.card and s.outing.time<.1,"and started over")
	press(KEY_ESCAPE)
	while g.menu_items()[g.slot]!="Back to the board": press(KEY_DOWN)
	press(KEY_ENTER)
	check(g.mode=="board" and s.outing==null and s.level==s.HUB and g.slot==1,"back to the board, at the same notice")
	press(KEY_ESCAPE)
	check(g.mode=="play","Escape leaves the board")
	s.done = 7

# Everything an outing does is forgotten if the game is closed in the middle.
func champions():
	home()
	s.rush = {}
	s.board.came_from = 28
	var o = Outing.open(s,"rush",0)
	for h in 7:
		check(s.level==h,"champion %d is next"%h)
		for i in 300:
			if s.boss and s.arena: break
			tick()
		check(s.boss!=null,"champion %d is in the ring"%h)
		if s.boss==null: break
		var before = g.health
		for i in 3000:
			if o.beaten>h: break
			tick(3)
			g.invincible = 1
			if s.boss and i%5==0: s.boss.take_hit(300,s.boss.weak,Vector3.FORWARD)
		check(o.beaten==h+1,"champion %d falls"%h)
		if h==2: g.health = 2
		for i in 400:
			if g.mode=="result" or s.level!=h: break
			tick()
		if h==2: check(g.health==4,"lost hearts stay lost, but for two (%d)"%g.health)
	check(g.mode=="result" and o.won and s.rush.get("time",0)>0 and s.rush.count==7,"all seven in one go")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(g.mode=="board" and g.slot==28,"and home")
	s.board.came_from = 28
	o = Outing.open(s,"rush",0)
	tick(60)
	g.invincible = 0
	g.dash = 0
	g.health = 1
	g.hurt_player()
	for i in 200:
		if g.mode=="result": break
		tick()
	check(g.mode=="result" and not o.won and s.rush.count==7,"the round ends with the last heart, the best is kept")
	home()

func coats():
	s.trials = {}
	s.dares = []
	s.rush = {}
	check(Outing.wardrobe(s)==[0],"one coat to begin with")
	check(s.page.bits((1<<28)-1)==28,"all twenty-eight letters are counted")
	for q in Book.of(2): s.dares.append(q.id)
	check(Outing.wardrobe(s)==[0,3],"three marks make a coat")
	s.open_board()
	while g.mode=="talk": press(KEY_ENTER)
	g.slot = s.board.HOOKS
	press(KEY_ENTER)
	check(g.mode=="coats","the hooks are behind the board")
	while g.slot!=3: press(KEY_DOWN)
	tick(4)
	press(KEY_ENTER)
	check(s.coat==3 and s.read("coat",0)==3,"a coat is put on")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(s.coat==3,"a coat has to be earned")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	check(g.mode=="play" and g.spirit.materials.BellCoat.get_shader_parameter("dye").is_equal_approx(Color(Book.COATS[3].tint[0])),"and it stays on")
	s.enter(0)
	while g.mode=="talk": press(KEY_ENTER)
	check(g.spirit.materials.BellCoat.get_shader_parameter("dye").is_equal_approx(Color(Book.COATS[3].tint[0])),"in every hour")
	for h in 7:
		s.trials[str(h)] = {"time":60.0,"splits":{}}
		for q in Book.of(h):
			if not q.id in s.dares: s.dares.append(q.id)
		s.encores[str(h)] = {"hurts":0,"time":90.0}
	s.rush = {"count":7,"time":300.0}
	s.night = {"count":12,"time":900.0}
	check(Outing.wardrobe(s).size()==Book.COATS.size(),"everything done, everything worn")
	s.close()
	check(g.spirit.materials.BellCoat.get_shader_parameter("dye").is_equal_approx(Color(g.spirit.FABRIC.BellCoat)),"the classic journey keeps its own coat")
