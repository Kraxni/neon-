extends SceneTree
## godot --headless --script res://tests/story.gd
## Plays The Fifth Corner from the title menu to the end of the day. Movement,
## jumps, blade and interaction all go through real key events; a small planner
## reads the live platform records. Uses an isolated, temporary profile.
const Map = preload("res://game/chart.gd")
const Text = preload("res://game/saga_script.gd")
var g
var s
var w
var checks = 0
var failed = 0
var held = []
var path = "user://story-%s.cfg"%Time.get_ticks_usec()
var trace_log = false

func _initialize(): call_deferred("run")

func check(cond,msg):
	checks += 1
	if not cond:
		printerr("FAILED: ",msg)
		failed += 1

func event(code,on):
	var e = InputEventKey.new()
	e.physical_keycode = code
	e.pressed = on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func signal_key(code,on):
	var e = InputEventKey.new()
	e.physical_keycode = code
	e.pressed = on
	g._unhandled_input(e)

func press(code):
	signal_key(code,true)
	signal_key(code,false)

func hold(keys):
	for k in held+keys:
		if (k in held)!=(k in keys): event(k,k in keys)
	held = keys

func tick(n=1):
	for i in n:
		g.camera.heading = 0
		g.camera.yaw = 0
		g._physics_process(1.0/60.0)
	# Nothing in this story opens by itself.
	if g.mode=="read" and not reader:
		check(false,"a page opened that nobody asked for")
		s.shut_page()

# Set while a page is being read on purpose.
var reader = false
func leaf(open):
	reader = true
	open.call()
	tick(2)
	check(g.mode=="read","a page opens when it is asked for")
	for i in 40:
		if g.mode!="read": break
		press(KEY_ENTER)
		if g.mode=="read": tick(2)
	check(g.mode!="read","and shuts again")
	reader = false

func toward(p,slack=.16):
	var gap = Map.flat(p-g.player.position)
	var keys = []
	if gap.x<-slack: keys.append(KEY_A)
	if gap.x>slack: keys.append(KEY_D)
	if gap.z<-slack: keys.append(KEY_W)
	if gap.z>slack: keys.append(KEY_S)
	hold(keys)

func ahead(plat,seconds):
	var u = ((w.clock+seconds)/plat.period+plat.phase)*TAU
	if plat.orbit!=0: return plat.base+Vector3(cos(u),0,sin(u))*plat.orbit
	return plat.base+plat.travel*sin(u) if plat.travel!=Vector3.ZERO else plat.p

func spot(plat,seconds=0.0):
	var shift = ahead(plat,seconds)-plat.p
	return w.nearest(plat,g.player.position-shift,minf(1.0,plat.size.x*.5))+shift

func will_hold(plat):
	if plat.crumble and plat.wear>0: return false
	if plat.beat>0: return fposmod(w.clock/plat.beat+plat.phase,1.0)<.36
	match plat.get("trick",""):
		"page": return plat.face!=w.tricks.leaf%2
		"star": return w.tricks.stars[plat.star].time>1.4
		"hue": return true
	return plat.on

func fly(plat):
	# Coloured paper: leave in the old coat, and change on the way over.
	var from = s.stand.get("school",-1) if s.stand else -1
	var into = plat.get("school",-1)
	var coat = into if into>=0 else 3
	if g.chapter>=3 and from<0: g.attune(coat,false)
	# One committed leap. Wind adds its second jump near the apex.
	var twice = g.chapter>=3 and into in [-1,3]
	signal_key(KEY_SPACE,true)
	for i in 260:
		if i==3 and from>=0: g.attune(coat,false)
		toward(spot(plat,.05),.12)
		if twice and i>8 and g.jump<.8 and not g.double_jump and not s.rooted:
			if Map.flat(spot(plat)-g.player.position).length()>.35 or spot(plat).y>g.player.position.y+g.spirit.position.y: 
				signal_key(KEY_SPACE,true)
		tick()
		if s.rooted or g.mode!="play": break
	signal_key(KEY_SPACE,false)
	hold([])

func helper_near(plat):
	# A mushroom or an updraft lifts to ground no jump can reach.
	var best = null
	var near = 30.0
	for item in w.props:
		if not item.kind in ["shroom","updraft"]: continue
		if item.get("need","")!="" and not s.has(item.need): continue
		var d = Map.flat(item.p-g.player.position).length()+Map.flat(w.nearest(plat,item.p)-item.p).length()*.4
		if d<near:
			near = d
			best = item
	return best

func approach(plat):
	var reach = 6.2 if g.chapter>=3 else 3.9
	var climb = 2.6 if g.chapter>=3 else 1.55
	var goal = spot(plat,.45)
	var hero = g.player.position
	var gap = Map.flat(goal-hero)
	var rise = goal.y-hero.y
	var trick = plat.get("trick","")
	if s.stand and s.stand.get("trick","")=="balloon" and s.stand.lift<1: return tick()
	if trick=="star" and s.stand and s.stand.safe and w.tricks.stars[plat.star].time<w.tricks.stars[plat.star].limit-2.5:
		return kindle(w.tricks.stars[plat.star])
	if trick=="page" and plat.face==w.tricks.leaf%2 and s.stand and s.stand.get("trick","")!="page":
		# The wrong side is up: hop where we are.
		hold([])
		if s.rooted: press(KEY_SPACE)
		return tick(4)
	if rise>climb:
		var lift = helper_near(plat)
		if lift==null: return tick()
		var dist = Map.flat(lift.p-hero).length()
		if lift.kind=="shroom" and dist<1.75 or lift.kind=="updraft" and dist<3.1:
			signal_key(KEY_SPACE,true)
			for i in 420:
				var above = g.player.position.y+g.spirit.position.y
				if above>plat.p.y+.35 or (lift.kind=="shroom" and i>45 and g.jump<9 and above>plat.p.y-1.2): toward(spot(plat),.12)
				else: toward(lift.p,.12)
				tick()
				if s.rooted and i>4: break
			signal_key(KEY_SPACE,false)
			hold([])
			return
		toward(lift.p,.1)
		return tick()
	var dir = gap.normalized()
	var probe = hero+dir*.62
	var floor_ = w.footing(probe,hero.y)
	# Keys only steer in eight directions, so check the corner being cut as well.
	var corner = w.footing(hero+Vector3(signf(gap.x)*.34*float(absf(gap.x)>.12),0,signf(gap.z)*.34*float(absf(gap.z)>.12)),hero.y)
	if floor_ and corner and floor_.p.y>=hero.y-w.STEP:
		toward(goal,.12)
		tick()
		return
	hold([])
	if plat.travel!=Vector3.ZERO and plat.period<2:
		# Too quick to read: hold the minute while it is close.
		if s.held<=0:
			if s.held_rest<=0 and Map.flat(w.nearest(plat,hero)-hero).length()<2.6: press(KEY_V)
			else: tick()
			return
		if s.held<1.2: return tick()
	if will_hold(plat) and gap.length()<reach: fly(plat)
	else: tick()

func kindle(item):
	var from = w.nearest(s.stand,item.p,1.0)
	for i in 200:
		if Map.flat(item.p-g.player.position).length()<1.7: break
		toward(item.p if Map.flat(item.p-from).length()<.4 else from,.1)
		tick()
	hold([])
	stand_at(g.player.position,Map.flat(item.p-g.player.position).normalized())
	press(KEY_H)
	for i in 30:
		if item.time>item.limit-.5: break
		tick()
	g.blade.reset()

func next_plat():
	var here = -1
	var list = []
	for r in w.route:
		if r.has("plat"): list.append(r.plat)
	here = list.find(s.stand)
	return list[here+1] if here>=0 and here+1<list.size() else null

func reach_plat(target,label):
	for i in 1800:
		if s.stand==target and s.rooted:
			hold([])
			return true
		if g.mode!="play" and g.mode!="talk": return false
		if not s.rooted:
			tick()
			continue
		var list = []
		for r in w.route:
			if r.has("plat") and (r.plat.orbit==0 or r.plat==target) and not is_tile(r.plat): list.append(r.plat)
		var here = list.find(s.stand)
		var goal = list.find(target)
		var next = target
		if here>=0 and here<goal: next = list[here+1]
		if is_tile(s.stand) and absf(g.player.position.x-target.p.x)>1.2:
			walk(Vector3(target.p.x,g.player.position.y,s.stand.p.z),.4)
		# Rotating platforms are taken whenever one comes within range.
		if Map.flat(spot(next,.45)-g.player.position).length()>4.4:
			for p in w.plats:
				if p.orbit==0 or p==s.stand: continue
				if Map.flat(p.p-next.p).length()<Map.flat(s.stand.p-next.p).length()+2 and Map.flat(spot(p,.5)-g.player.position).length()<3.6 and w.nearest(next,p.p,.2).distance_to(p.p)<w.nearest(next,s.stand.p,.2).distance_to(s.stand.p)-1:
					next = p
					break
		approach(next)
		g.health = maxi(g.health,3)
	if trace_log and s.stand: print("  stuck: stand ",s.stand.p-w.O," wear ",target.wear," on ",target.on," jump ",g.jump," rooted ",s.rooted," slips ",s.level_falls," mode ",g.mode," arena ",s.arena!=null," held ",s.held_rest)
	check(false,"%s: reach platform at %s from %s"%[label,target.p-w.O,g.player.position-w.O])
	return false

func is_tile(plat):
	for item in w.props:
		if item.kind=="trace" and item.tiles.any(func(t): return t.plat==plat): return true
	return false

func walk(p,near=.5,limit=700):
	for i in limit:
		if Map.flat(p-g.player.position).length()<near: break
		toward(p,.1)
		tick()
	hold([])
	tick(6)

func stand_at(p,facing):
	# Puzzle checks place the hero beside a piece, then strike with the key.
	g.player.position = p
	g.spirit.position.y = 0
	g.speed = Vector3.ZERO
	s.rooted = true
	s.stand = w.footing(p,p.y+.3)
	g.spirit.facing = facing
	g.spirit.face = atan2(facing.x,facing.z)
	g.battle.cooldown = 0

func swing():
	g.blade.reset()
	press(KEY_H)
	tick(34)

func solve_slider(item):
	# Breadth first over block arrangements, using the game's own slide rule.
	var start = item.blocks.map(func(b): return b.cell)
	var queue = [[start,[]]]
	var seen = {start:true}
	var answer = null
	while not queue.is_empty() and answer==null:
		var state = queue.pop_front()
		if item.plates.all(func(p): return p in state[0]):
			answer = state[1]
			break
		for i in state[0].size():
			var others = state[0].duplicate()
			others.remove_at(i)
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if item.walls.has(state[0][i]-d) or state[0][i]-d in others: continue
				var after = state[0].duplicate()
				after[i] = w.slide_to(state[0][i],d,item.walls,others,item.size)
				if seen.has(after): continue
				seen[after] = true
				queue.append([after,state[1]+[[i,d]]])
	check(answer!=null and answer.size()>=2,"slider %s has an answer"%item.id)
	if answer==null: return
	# A wrong shove and the reset bell first.
	swing_block(item,0,answer[0][1])
	s.use(item)
	tick(40)
	check(item.blocks[0].cell==item.blocks[0].start,"reset bell restores the blocks")
	for step in answer: swing_block(item,step[0],step[1])
	check(s.has(item.id),"slider %s solved in %d strokes"%[item.id,answer.size()])

# Round the pieces and out at the back, along the free edge of the deck.
func skirt():
	var deck = s.stand
	var edge = deck.p+Vector3(-deck.size.x+.7,0,0)
	stand_at(edge+Vector3(0,0,deck.size.y-.7),Vector3.FORWARD)
	walk(edge-Vector3(0,0,deck.size.y-.25),.3)
	walk(deck.p-Vector3(0,0,deck.size.y-.25),.3)
	check(Map.flat(g.player.position-deck.p+Vector3(0,0,deck.size.y-.25)).length()<.6,"the way past the puzzle is free (%s on the deck at %s)"%[g.player.position-deck.p,deck.p-w.O])

func swing_block(item,i,d):
	var b = item.blocks[i]
	var dir = Vector3(d.x,0,d.y)
	stand_at(w.cell_point(item,b.cell)-dir*1.15,dir)
	swing()
	tick(30)

func solve_beam(item):
	var cells = item.cells.keys().filter(func(c): return item.cells[c].type=="M")
	var found = -1
	for bits in 1<<cells.size():
		var trial = {}
		for c in item.cells: trial[c] = item.cells[c].duplicate()
		for i in cells.size():
			if bits&(1<<i): trial[cells[i]].slash = not trial[cells[i]].slash
		if w.beam_path(trial,item.source,item.size)[1]:
			found = bits
			break
	check(found>0,"mirrors %s start unsolved and can be solved"%item.id)
	for i in cells.size():
		if not found&(1<<i) or s.has(item.id): continue
		stand_at(item.cells[cells[i]].p+Vector3(0,0,1.2),Vector3.FORWARD)
		tick(2)
		press(KEY_F)
		tick(2)
	check(s.has(item.id),"mirrors %s solved"%item.id)

func solve_echo(item):
	stand_at(item.bells[1].p+Vector3(0,0,1.4),Vector3.FORWARD)
	swing()
	var wrong = false
	for i in 4000:
		if s.has(item.id): break
		if item.state!="listen":
			tick()
			continue
		var bell = item.song[item.heard]
		if not wrong:
			wrong = true
			bell = (bell+1)%4
		stand_at(item.bells[bell].p+Vector3(0,0,1.4),Vector3.FORWARD)
		swing()
	check(s.has(item.id),"bells %s answered"%item.id)

func solve_trace(item):
	var tiles = item.tiles.map(func(t): return t.plat)
	# Enter from the near row, on a tile the bridge actually touches.
	var order = null
	var front = tiles.back().p.z
	for i in tiles.size():
		if order==null and tiles[i].p.z>front-.1 and absf(tiles[i].p.x-s.stand.p.x)<1.5:
			walk(Vector3(tiles[i].p.x,g.player.position.y,g.player.position.z),.3)
			order = weave(tiles,[i])
	check(order!=null,"trace %s can be walked from its entrance"%item.id)
	if order==null: return
	for i in order: walk(tiles[i].p,.45)
	check(s.has(item.id),"trace %s completed on foot"%item.id)
	# And off at the back, whichever tile was the last.
	var back = tiles.map(func(t): return t.p.z).min()
	var paths = [[order.back()]]
	var seen = {order.back():true}
	while not paths.is_empty():
		var way = paths.pop_front()
		var here = tiles[way.back()]
		if here.p.z<back+.1 and absf(here.p.x-item.p.x)<1.5:
			for i in way: walk(tiles[i].p,.45)
			break
		for i in tiles.size():
			if seen.has(i) or tiles[i].p.distance_to(here.p)>2.4: continue
			seen[i] = true
			paths.append(way+[i])

func weave(tiles,done):
	if done.size()==tiles.size(): return done
	var here = tiles[done.back()]
	for i in tiles.size():
		if i in done or tiles[i].p.distance_to(here.p)>2.4: continue
		var out = weave(tiles,done+[i])
		if out: return out
	return null

func light(item):
	if item.lit: return
	g.attune(item.el,false)
	var hero = g.player.position
	var from = item.p-Map.flat(item.p-hero).normalized()*1.6
	from.y = s.stand.p.y
	if w.footing(from,from.y)==null: from = w.nearest(s.stand,from,1.0)
	stand_at(from,Map.flat(item.p-from).normalized())
	if item.p.y>from.y+3:
		stand_at(from+Vector3(0,0,2),Map.flat(item.p-from-Vector3(0,0,2)).normalized())
		press(KEY_J)
		tick(70)
	else: swing()
	check(item.lit or s.has(item.group),"crystal %s lit with %s"%[item.group,Map.ELEMENTS[item.el]])

func fight(a):
	walk(a.center,1.0)
	check(s.arena==a or s.has(a.id),"arena %s starts"%a.id)
	var seen = 0
	var phases = {}
	for i in 5000:
		if s.has(a.id) or g.mode in ["tally"]: break
		tick(3)
		g.health = 5
		for foe in g.battle.enemies.duplicate():
			if not is_instance_valid(foe) or foe.hp<=0: continue
			seen = maxi(seen,g.battle.enemies.size())
			if foe.guardian:
				phases[foe.phase] = true
				if i%8==0: foe.take_hit(240,foe.weak,Vector3.FORWARD)
			elif foe.has_method("explode"): foe.explode()
			elif i%6==0: foe.take_hit(60,foe.weak,Vector3.FORWARD)
	check(s.has(a.id) or g.mode=="tally","arena %s cleared"%a.id)
	if a.boss: check(phases.size()>=2,"%s changes its pattern"%a.boss)

# The course behind the crack, walked from end to end and back out.
func between(index):
	w = s.world
	var crack = w.props.filter(func(q): return q.kind=="gap" and q.way=="in")
	check(crack.size()==1 and w.secret.size()>6,"hour %d has a crack in it"%index)
	if crack.is_empty(): return
	g.player.position = crack[0].p+Vector3(0,0,.6)
	s.stand = w.footing(g.player.position,g.player.position.y+.3)
	check(s.stand!=null,"the crack stands on firm ground")
	tick(2)
	press(KEY_F)
	tick(4)
	check(w.over(w.secret[0].plat,g.player.position),"the crack leads between the minutes")
	var main = w.route
	var slips = s.level_falls
	w.route = w.secret
	for r in w.secret.duplicate():
		if r.has("plat"):
			if r.plat.orbit!=0: continue
			if not reach_plat(r.plat,"between %d"%index): break
		elif r.has("arena"): fight(r.arena)
		tick(2)
	w.route = main
	check(s.level_falls-slips<=6,"the course %d is fair (%d falls)"%[index,s.level_falls-slips])
	var mine = w.props.filter(func(q): return q.kind=="keep")
	check(mine.size()==1,"something is lost in hour %d"%index)
	if mine.is_empty(): return
	walk(mine[0].p,.6)
	tick(4)
	check(s.kept(index),"lost thing %d is picked up"%index)
	for i in 600:
		if g.mode=="play": break
		tick()
	var ways = w.props.filter(func(q): return q.kind=="gap" and q.way=="out")
	stand_at(ways[1].p+Vector3(0,0,.8),Vector3.FORWARD)
	tick(2)
	press(KEY_F)
	tick(4)
	check(s.stand!=null and g.player.position.x-w.O.x<45,"and back into the hour")
	s.level_falls = slips
	stand_at(w.spawn,Vector3.FORWARD)
	tick(10)

# Every detour, on foot, to whatever lies at the end of it.
func detours(index):
	var main = w.route
	var slips = s.level_falls
	# The fights are played later: here the rings stay open.
	var before = s.flags.duplicate()
	for a in w.arenas: s.flags[a.id] = true
	for way in w.spurs:
		if w.arenas.any(func(a): return a.endless): continue
		var home = way.home
		var spur = way.plats
		for item in w.props:
			if item.kind=="crate" and item.tag=="crate" and w.over(home,item.p): w.struck(item.p,.5,0,Vector3.FORWARD)
		# Start well inside: a pouffe near the edge would bounce the bot for ever.
		var near = w.nearest(home,spur[0].p,1.2)
		stand_at(near.move_toward(Vector3(home.p.x,near.y,home.p.z),2.4),Vector3.FORWARD)
		tick(4)
		w.route = [{"plat":home}]+spur.map(func(q): return {"plat":q})
		for i in spur.size():
			var spring = w.props.any(func(q): return q.kind=="shroom" and w.over(spur[i],q.p))
			if spring and i+1<spur.size():
				rebound(spur[i],spur[i+1])
				continue
			if not reach_plat(spur[i],"detour %d"%index): break
		var last = spur.back()
		for item in w.props:
			if item.kind=="letter" and w.over(last,item.p):
				walk(item.p,.5)
				tick(4)
				check(not item.on,"letter %d can be picked up"%item.index)
			if item.kind=="corner" and w.over(last,item.p):
				walk(item.p,1.4)
				tick(150)
				check((s.corners>>item.el)&1==1,"corner %d is given up on foot"%item.el)
	w.route = main
	s.flags = before
	check(s.level_falls-slips<=6,"the detours of hour %d are fair (%d falls)"%[index,s.level_falls-slips])
	check(range(4).all(func(i): return (s.letters>>s.post(index,i))&1),"all four letters of hour %d found on foot"%index)
	s.level_falls = slips
	stand_at(w.spawn,Vector3.FORWARD)
	tick(10)

# What is done here for some other hour: a wrong element first, then the right one.
func seeds(index):
	for item in w.props.duplicate():
		if item.kind!="relic": continue
		stand_at(item.p+Vector3(0,0,1.7),Vector3.FORWARD)
		g.chapter = 3
		g.attune((item.el+1)%4,false)
		press(KEY_F)
		tick(2)
		check(not item.el in s.left,"the wrong element does nothing in hour %d"%index)
		g.attune(item.el,false)
		press(KEY_F)
		tick(2)
		check(item.el in s.left and item.el in s.read("left",[]),"the right one is remembered")
		g.chapter = s.power()
		g.attune(g.chapter,false)
	stand_at(w.spawn,Vector3.FORWARD)
	tick(10)

# Every stone, by walking up to it and asking.
func stones(index):
	var list = w.props.filter(func(q): return q.kind=="stone")
	check(list.size()>=3,"%d stones in hour %d"%[list.size(),index])
	for item in list:
		var at = w.footing(item.p,item.p.y+.4)
		if at==null: at = w.route[0].plat
		var spot_ = w.nearest(at,item.p+(at.p-item.p)*Vector3(1,0,1)*(1.5/maxf(1.5,Map.flat(at.p-item.p).length())),.5)
		stand_at(spot_,Map.flat(item.p-spot_).normalized())
		tick(1)
		var found = w.usable()
		check(not found.is_empty() and found[0]==item,"stone %s can be read"%item.id)
		if not found.is_empty(): leaf(func(): press(KEY_F))
	stand_at(w.spawn,Vector3.FORWARD)
	tick(10)

# A ledge that is all pouffe: land on it, and leave again from the top of the bounce.
func rebound(ledge,next):
	for i in 600:
		if s.rooted and s.stand==next: break
		var thrown = g.jump>9 or g.player.position.y+g.spirit.position.y>next.p.y+.35
		if s.rooted and s.stand!=ledge:
			var edge = w.nearest(s.stand,ledge.p,.35)
			if Map.flat(edge-g.player.position).length()>.3: toward(edge,.12)
			else: signal_key(KEY_SPACE,true)
		else: toward(spot(next if thrown and g.jump<9 else ledge),.12)
		tick()
	signal_key(KEY_SPACE,false)
	hold([])

# The big moments go through the same keys, with the lens left to itself.
var pilot = null
func drive(steer):
	if pilot==null:
		pilot = load("res://tests/pilot.gd").new()
		pilot.g = g
		pilot.s = s
	pilot.call(steer)
	g._physics_process(1/60.0)
	g.health = maxi(g.health,3)

func ridden(ride):
	check(s.flight!=null and ride.on,"%s sets off"%ride.id)
	check(ride.toll<50,"%s can be ridden without a scratch"%ride.id)
	# Going back to a lantern halfway leaves nothing behind.
	for i in 60: drive("steer")
	s.respawn()
	check(s.flight==null and not ride.on and g.player.basis.is_equal_approx(Basis.IDENTITY) and g.camera.heading==0,"%s lets go when you return to a lantern"%ride.id)
	pilot.hold([])
	s.place_hero(ride.item.p)
	ride.board()
	# Losing it costs a heart and a bend, never the ride.
	for i in 90: drive("steer")
	var hearts = 5
	g.health = hearts
	var hits = ride.hits
	ride.tumble()
	check(g.health==hearts-1 and ride.on and s.flight!=null and ride.s==ride.post,"%s picks you up again"%ride.id)
	for i in 4800:
		if not ride.on: break
		drive("steer")
	pilot.hold([])
	check(s.has(ride.id) and s.flight==null,"%s arrives"%ride.id)
	check(ride.hits-hits<=6,"%s is fair (%d knocks)"%[ride.id,ride.hits-hits])
	check(g.player.basis.is_equal_approx(Basis.IDENTITY),"%s sets you down upright"%ride.id)
	for i in 120:
		if s.grounded(): break
		tick()
	check(s.stand!=null and s.stand.shape=="disc","%s ends on an island"%ride.id)
	tick(20)

func pursued(chase):
	for i in 200:
		if chase.state=="run": break
		drive("flee")
	check(chase.state=="run" and s.pursuit==chase,"%s wakes up"%chase.id)
	g.health = 5
	pilot.hold([])
	# Standing still gets you caught, and everything that fell comes back.
	for i in 1500:
		if chase.tries>0: break
		g._physics_process(1/60.0)
	check(chase.tries==1 and g.health==4,"%s catches whoever stands still"%chase.id)
	check(chase.plats.all(func(p): return p.on and p.ruin==0),"%s puts its floor back"%chase.id)
	var falls = s.level_falls
	for i in 4800:
		if chase.state=="over": break
		drive("flee")
	pilot.hold([])
	check(s.has(chase.id) and s.pursuit==null and s.flight==null,"%s can be outrun"%chase.id)
	check(chase.tries<=3,"%s is fair (%d tries)"%[chase.id,chase.tries])
	s.level_falls = falls
	tick(30)
	check(s.latched==null,"%s gives the keys back"%chase.id)

func play_chapter(index):
	w = s.world
	check(s.level==index and g.mode=="play","hour %d begins"%index)
	tick(60)
	stones(index)
	seeds(index)
	between(index)
	detours(index)
	for r in w.route.duplicate():
		if g.mode=="tally": break
		if r.has("plat"):
			if r.plat.orbit!=0: continue
			if is_tile(r.plat): continue
			if r.plat.has("loose"):
				var run_ = w.runs.filter(func(q): return r.plat in q.plats)[0]
				if s.has(run_.id): continue
				if not reach_plat(r.plat,Text.CHAPTERS[index].name): return
				pursued(run_)
				continue
			if trace_log: print("  to ",r.plat.p-w.O," slips ",s.level_falls)
			if not reach_plat(r.plat,Text.CHAPTERS[index].name): return
		elif r.has("arena"):
			fight(r.arena)
			for v in w.voyages:
				if v.arena!=r.arena: continue
				for i in 200:
					if s.has(v.id+"_ashore"): break
					tick()
				check(s.has(v.id+"_ashore") and s.stand!=null and not s.stand.get("deck",false),"%s puts you down on solid ground"%v.id)
		else:
			var item = r.prop
			match item.kind:
				"mount":
					walk(item.p+Vector3(0,0,.4),.4)
					press(KEY_F)
					tick(2)
					if item.ride.has_method("steer"): ridden(item.ride)
					else: check(s.stand!=null and s.stand.get("deck",false),"%s takes the hero aboard"%item.id)
				"lantern":
					walk(item.p+Vector3(0,0,1.5),.5)
					check(s.checkpoint==item.id,"lantern %s lights"%item.id)
				"crystal": light(item)
				"star":
					kindle(item)
					check(item.lit,"star %s burns"%item.id)
				"slider":
					solve_slider(item)
					skirt()
				"beam":
					solve_beam(item)
					skirt()
				"echo": solve_echo(item)
				"trace": 
					solve_trace(item)
				"crate":
					stand_at(item.p-Vector3.UP*.55+Vector3(0,0,1.3),Vector3.FORWARD)
					swing()
					check(not item.on,"blade breaks a crate")
				"tube":
					walk(item.p+Vector3(0,0,1.2),.5)
					press(KEY_F)
					tick(4)
					check(s.flight!=null,"tube takes the hero")
					for i in 300:
						if s.rooted and s.flight==null: break
						tick()
				"finish": walk(item.p,1.0)
				"rope":
					stand_at(item.p+Vector3(0,0,1.8),Vector3.FORWARD)
					tick(2)
					leaf(func(): press(KEY_F))
		tick(2)
	hold([])
	for i in 400:
		if g.mode=="tally": break
		tick()
	check(g.mode=="tally","hour %d reaches its result page"%index)

# Each champion's ring trick: the marked floor hurts, the clean floor never does.
func stagecraft():
	g.battle.clear()
	var ring = {"center":s.world.spawn,"radius":9.0}
	var boss = g.battle.enlist(load("res://game/keeper.gd").new(),4,0,2,Map.CENTERS[4])
	boss.set_physics_process(false)
	boss.position = ring.center+Vector3(0,0,-40)
	boss.phase = 1
	var hurt = func(title,cast_trick,where,ticks,airborne=false):
		var act = load("res://game/stagecraft.gd").new()
		s.add_child(act)
		act.setup(s,boss,title,ring)
		cast_trick.call(act)
		g.health = 5
		g.invincible = 0
		g.perfect_window = 0
		g.dash = 0
		var before = g.spirit.position.y
		for i in ticks:
			g.player.position = ring.center+where.call(act)
			g.dodge_origin = g.player.position
			if airborne: g.spirit.position.y = 1.2
			act.tick(1/60.0)
		g.spirit.position.y = before
		act.queue_free()
		return 5-g.health
	var book = func(a): a.close_book(0.0,1)
	check(hurt.call("The Hushkeeper",book,func(a): return a.acts[0].axis*4 if a.acts else Vector3.ZERO,140)==1,"the closing page catches whoever stays on it")
	check(hurt.call("The Hushkeeper",book,func(a): return a.acts[0].axis*-4 if a.acts else Vector3.ZERO,140)==0,"the bright page is safe")
	var road = func(a): a.lane(0,0,0)
	check(hurt.call("Old Rush Hour",road,func(_a): return Vector3.ZERO,130)==1,"traffic runs down whoever stands in the lane")
	check(hurt.call("Old Rush Hour",road,func(a): return Vector3(3,0,0) if a.acts.any(func(q): return q.has("offset")) else Vector3.ZERO,130)==0,"the pavement is safe")
	var spot = func(a,i): return Vector3((i%3-1)*a.radius*1.9/3,0,(i/3-1)*a.radius*1.9/3).limit_length(a.radius-.6)
	var days = func(a): a.cross_out()
	check(hurt.call("The Unfiled",days,func(a): return spot.call(a,a.acts[0].bad[0]) if a.acts else Vector3(9,0,9),125)==1,"a crossed out day is really crossed out")
	check(hurt.call("The Unfiled",days,func(a): return spot.call(a,range(9).filter(func(i): return not i in a.acts[0].bad)[0]) if a.acts else Vector3(9,0,9),125)==0,"a clean day is safe")
	var still = func(a): a.wind_up()
	check(hurt.call("The Overwinder",still,func(_a): return Vector3(0,0,5),320)>=1,"the clock hands sweep the floor")
	check(hurt.call("The Overwinder",still,func(_a): return Vector3(0,0,5),320,true)==0,"the clock hands can be jumped")
	g.health = 5
	g.battle.clear()
	stand_at(s.world.spawn,Vector3.FORWARD)

# Every hour has a tune, a fight joins it, and champions bring their own.
func music():
	var score = g.sound.story
	var settle = func():
		for i in 240: score.mix(1/60.0,g,1.0)
	var held = g.battle.enemies
	var level = s.level
	var mode = g.mode
	g.mode = "title"
	settle.call()
	check(score.playing.tune=="title" and score.levels.tune==1.0,"the title screen has its theme")
	g.mode = "play"
	for hour in score.HOURS:
		s.level = hour
		g.battle.enemies = []
		settle.call()
		check(score.playing.tune==score.HOURS[hour] and score.levels.tune==1.0 and score.levels.fight==0.0,"%s has its tune"%score.HOURS[hour])
		g.battle.enemies = [null]
		settle.call()
		check(score.playing.fight==score.HOURS[hour]+"_fight" and score.levels.fight==1.0 and score.levels.tune==1.0,"%s has its fight"%score.HOURS[hour])
		var tune = load("res://audio/story/%s.ogg"%score.HOURS[hour]).get_length()
		var fight = load("res://audio/story/%s_fight.ogg"%score.HOURS[hour]).get_length()
		check(absf(tune-2*fight)<.03,"%s keeps both in one bar (%.2f, %.2f)"%[score.HOURS[hour],tune,fight])
	g.battle.enemies = held
	s.level = level
	g.mode = mode
	score.rest()

func mechanics():
	# Blade, parry, plunge, fall and ledge rules on the opening hour.
	w = s.world
	var home = w.spawn
	stand_at(home,Vector3.FORWARD)
	tick(4)
	var foe = g.battle.enlist(load("res://game/keeper.gd").new(),4,0,2,Map.CENTERS[4])
	foe.set_physics_process(false)
	foe.position = home+Vector3(0,0,-1.5)
	foe.stun = 60
	foe.hp = 5000
	foe.maximum = 5000
	var before = foe.hp
	var steps = {}
	for i in 110:
		if i%6==0: press(KEY_H)
		foe.position = g.player.position+Vector3(0,0,-1.5)
		tick()
		steps[g.blade.step] = true
	check([0,1,2,3].all(func(k): return steps.has(k)),"four strokes chain")
	check(before-foe.hp>=80,"the chain deals damage (%d)"%(before-foe.hp))
	check(g.blade.streak>=4,"hit counter")
	g.blade.reset()
	tick(50)
	foe.position = g.player.position+Vector3(0,0,-1.2)
	foe.lift = 0
	foe.flung = Vector3.ZERO
	before = foe.hp
	signal_key(KEY_SPACE,true)
	tick(14)
	check(g.spirit.position.y>.75,"airborne for a plunge")
	press(KEY_H)
	check(g.blade.plunging,"blade plunges in the air")
	tick(16)
	check(not g.blade.plunging and foe.hp<before,"plunge lands and strikes")
	check(g.blade.springs==1 and g.jump>0 and not s.rooted,"a head under the blade throws the hero back up")
	press(KEY_H)
	check(not g.blade.plunging and g.blade.dive_soon,"a press on the way up waits for the top")
	for i in 200:
		foe.position = g.player.position+Vector3(0,0,-.6)
		tick()
		if g.blade.springs>=2: break
	check(g.blade.springs==2,"two bounces in a row")
	foe.position = g.player.position+Vector3(0,0,-8)
	for i in 120:
		tick()
		if s.rooted: break
	check(s.rooted and g.blade.springs==0,"the ground ends the count")
	stand_at(home,Vector3.FORWARD)
	tick(4)
	g.blade.reset()
	arsenal(foe)
	# Chasing that head took us a long way from home.
	stand_at(home,Vector3.FORWARD)
	tick(4)
	g.blade.reset()
	g.element = 0
	g.spirit.position.y = 0
	g.jump = 0
	foe.position = g.player.position+Vector3(0,0,-1.5)
	g.invincible = 0
	var hearts = g.health
	press(KEY_H)
	check(g.test_hit(g.player.position,1.0,INF,0.0,foe) and g.health==hearts and g.battle.counter>0,"parry turns a blow into a counter")
	g.blade.reset()
	g.hit_pause = 0
	g.invincible = 0
	g.test_hit(g.player.position,1.0)
	check(g.health==hearts-1,"an open guard is hurt")
	check(s.owed>0,"the lost heart waits to be won back")
	g.hit_pause = 0
	s.repay(4)
	check(g.health==hearts-1,"four blows are not enough")
	s.repay(1)
	check(g.health==hearts and s.owed==0,"the fifth blow brings the heart back")
	g.invincible = 0
	g.test_hit(g.player.position,1.0)
	g.hit_pause = 0
	foe.stun = 60
	tick(300)
	check(g.health==hearts-1 and s.owed==0,"left alone too long, the heart is gone")
	g.battle.clear()
	g.quiet = true
	tick(20)
	g.health = 5
	s.safe_point = home
	s.safe_plat = s.stand
	g.player.position = home+Vector3(30,0,0)
	tick(110)
	check(s.rooted and g.player.position.distance_to(home)<8 and s.level_falls==1 and g.health==4,"falling returns to safe ground for one heart")
	g.health = 1
	g.player.position = home+Vector3(30,0,0)
	tick(110)
	check(g.health==1,"a fall never takes the last heart")
	# A fuse batted into a husk hurts the husk, not the hero.
	Map.arenas.append({"center":home,"radius":9.0,"rank":0,"mesh":null})
	var index = Map.STORY_BASE+Map.arenas.size()-1
	stand_at(home,Vector3.FORWARD)
	var bomb = g.battle.enlist(load("res://game/fuse.gd").new(),index,0,0,home+Vector3(0,0,-1.4))
	var husk = g.battle.enlist(load("res://game/keeper.gd").new(),index,0,2,home+Vector3(0,0,-5.5))
	husk.stun = 60
	var full = husk.hp
	g.health = 5
	press(KEY_H)
	tick(45)
	check(husk.hp<full and g.health==5,"a batted fuse explodes among the husks")
	g.battle.clear()
	g.quiet = true
	Map.arenas.pop_back()

# Every weapon chains to its own last word, has an art, and can be relayed into.
func arsenal(foe):
	var chapter = g.chapter
	var arms = s.arms
	g.chapter = 3
	s.arms = [0]
	g.attune(1,false)
	g.blade.arm()
	check(g.blade.tool==1 and g.blade.tools[1].visible and not g.blade.tools[0].visible,"every school has a weapon of its own, found or not")
	g.attune(2)
	check(2 in s.arms,"and it is yours the first time the school is called")
	s.arms = [0,1,2,3]
	for el in 4:
		g.blade.reset()
		g.attune(el,false)
		tick(2)
		check(g.blade.tool==el and g.blade.tools[el].visible,"weapon %d follows its school"%el)
		var before = foe.hp
		var seen = {}
		for i in 160:
			if i%4==0: press(KEY_H)
			foe.position = g.player.position+Vector3(0,0,-1.5)
			foe.lift = 0
			foe.rise = 0
			foe.flung = Vector3.ZERO
			foe.dazed = 0
			foe.daze = 0
			tick()
			if g.blade.step>=0: seen[g.blade.step] = true
		check(seen.size()==g.blade.moves().size(),"weapon %d reaches its last stroke"%el)
		check(before-foe.hp>120,"weapon %d deals damage (%d)"%[el,before-foe.hp])
		g.blade.reset()
		foe.position = g.player.position+Vector3(0,0,-2.2)
		foe.flung = Vector3.ZERO
		foe.lift = 0
		foe.rise = 0
		before = foe.hp
		press(KEY_G)
		check(g.blade.act==el and g.blade.rests[el]>0,"weapon %d has an art"%el)
		for i in 130:
			# Off the arena there is no floor to pull it across, so hold it in place.
			if el==3: foe.position = g.player.position+Vector3(0,0,-2.2)
			tick()
		check(g.blade.act<0 and foe.hp<before,"art %d ends and hurts (%d)"%[el,before-foe.hp])
		foe.lift = 0
		foe.rise = 0
		foe.flung = Vector3.ZERO
		foe.hp = 5000
	g.blade.reset()
	g.attune(0,false)
	foe.position = g.player.position+Vector3(0,0,-1.5)
	press(KEY_H)
	tick(8)
	press(KEY_2)
	press(KEY_H)
	for i in 20:
		if g.blade.tool==1 and g.blade.step==4: break
		tick()
	check(g.blade.tool==1 and g.blade.step==4,"changing weapons mid phrase opens with the last stroke")
	g.blade.reset()
	foe.dazed = 3
	foe.position = g.player.position+Vector3(0,0,-1.8)
	var hp = foe.hp
	press(KEY_H)
	tick(30)
	check(hp-foe.hp>200 and foe.dazed==0,"a dazed foe can be finished")
	foe.flung = Vector3.ZERO
	foe.lift = 0
	foe.hp = 5000
	s.arms = arms
	g.chapter = chapter
	g.attune(0,false)

func resume():
	# Leave from the middle of an hour, come back, then lose a fight.
	s.done = 1
	s.enter(1)
	w = s.world
	for f in ["coolant","bombs2"]: s.flags[f] = true
	for item in w.props:
		if item.kind=="lantern" and item.id=="press": s.light(item)
	s.wallet = 33
	press(KEY_ESCAPE)
	check(g.mode=="pause","pause inside an hour")
	g.activate("Save and return to title")
	check(g.mode=="title" and not s.active and s.foyer.on,"leave mid-hour")
	tick(3)
	s.wallet = 0
	press(KEY_ENTER)
	check(s.active and g.mode=="play","the saved story is offered first")
	check(s.level==1 and s.checkpoint=="press" and s.has("bombs2") and s.wallet==33,"mid-hour progress reloads")
	check(g.player.position.distance_to(s.spawn_point())<.1 and s.stand!=null,"resume beside the lantern")
	tick(20)
	g.health = 1
	g.invincible = 0
	g.test_hit(g.player.position,1.0)
	check(g.mode=="lost","defeat in the story")
	press(KEY_ENTER)
	tick(4)
	check(g.mode=="play" and g.health==5 and s.checkpoint=="press" and s.level==1,"defeat returns to the lantern")

func run():
	seed(77)
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	s = g.saga
	trace_log = "--trace" in OS.get_cmdline_user_args()
	check(g.menu_items()[0]=="New story" and s.foyer.on,"story leads the title menu")
	press(KEY_ENTER)
	check(s.active and s.level==0,"story starts from the menu")
	tick(3)
	# Each hour can run in its own process: -- --hour=3. Without it, all seven.
	var only = -1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hour="): only = int(a.trim_prefix("--hour="))
	if only<=0:
		music()
		mechanics()
		stagecraft()
		resume()
	s.begin(false)
	# The whole hour again with a second hero at the side: -- --hour=3 --two
	if "--two" in OS.get_cmdline_user_args(): s.duo.join(-1)
	if only>0:
		s.done = only
		# Whatever was left behind in the hours before.
		s.left = [0,1,2,3].filter(func(el): return el<only)
		s.enter(only)
	elif only==0:
		s.left = [3]
		s.enter(0)
	for i in (range(7) if only<0 else [only]):
		play_chapter(i)
		if g.mode!="tally": break
		print("%s: %.0f s of play, %d falls, %d seconds"%[Text.CHAPTERS[i].name,s.level_time,s.level_falls,s.earned])
		check(s.done==i+1 and s.read("done",0)==i+1,"hour %d saved"%i)
		check(s.level_falls<=8,"hour %d is fair (%d falls)"%[i,s.level_falls])
		while g.slot>0: press(KEY_UP)
		press(KEY_ENTER)
		tick(3)
		check(s.level==s.HUB and g.mode=="play","back on the landing")
		if i==0: hub()
		if i==6 or only>=0: continue
		for item in s.world.props:
			if item.kind=="door" and item.index==i+1:
				g.player.position = item.p
				tick(1)
				press(KEY_F)
				tick(1)
				break
		check(s.level==i+1,"the next door opens")
	if only>=0 and only<6: return finish()
	check(s.done==7,"the story ends")
	check(s.endings.size()==1,"in one of its three ways")
	conclusions()
	queue()
	var seen = s.wallet
	s.frame_fight(false)
	g.camera.duel = 1.0
	s.close()
	check(g.camera.duel==0 and not g.camera.helpful,"the title gets its own camera back")
	check(g.mode=="title" and not s.active and Map.arenas.is_empty(),"return to the title")
	check(not g.exists,"the classic journey is untouched")
	g.start(false)
	tick(30)
	check(g.stage==0 and g.battle.enemies.size()==2 and g.max_hearts()==5,"classic journey still starts")
	g.saga.begin(true)
	check(s.wallet==seen and s.done==7 and s.level==s.HUB,"story progress reloads")
	finish()

# Every way for the day to end, and what each of them needs.
func conclusions():
	for q in [["rope",7,"back"],["rope",15,"gold"],["way",15,"keep"]]:
		s.endings = []
		s.corners = q[1]
		s.enter(6)
		w = s.world
		for a in w.arenas: s.flags[a.id] = true
		var item = w.props.filter(func(p): return p.kind==q[0])[0]
		stand_at(item.p+Vector3(0,0,1.6),Vector3.FORWARD)
		tick(2)
		check(g.mode=="play","the end waits to be chosen")
		leaf(func(): press(KEY_F))
		check(s.endings==[q[2]] and s.chosen==q[2] and g.mode=="tally","%s with %d corners is the ending %s"%q)
		while g.slot>0: press(KEY_UP)
		press(KEY_ENTER)
		tick(3)
		check(s.level==s.HUB and s.done==7 and not s.finale,"and the landing is still there")

func finish():
	print("%d checks, %d failed"%[checks,failed])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(failed>0))

func hub():
	w = s.world
	var list = w.props.filter(func(q): return q.kind=="stone")
	check(list.size()==3,"three stones on the landing")
	for item in list: leaf(func(): s.use(item))
	for item in w.props.filter(func(q): return q.kind=="kin"): check(s.company.knows(item.who),"nobody stands here before their hour")
	s.wallet = 60
	for item in w.props:
		if item.kind=="shop": s.use(item)
	check(g.mode=="shop","shop opens")
	press(KEY_ENTER)
	check(s.owns("edge") and s.wallet==0,"buy the first upgrade")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(not s.owns("heart1"),"no credit")
	press(KEY_ESCAPE)
	check(g.mode=="play","shop closes")

func queue():
	w = s.world
	var a = w.arenas[0]
	stand_at(a.center,Vector3.FORWARD)
	tick(3)
	check(s.arena==a,"the ring at the end of the landing opens")
	for i in 600:
		if s.queue_best>=3: break
		tick(3)
		for foe in g.battle.enemies.duplicate():
			if is_instance_valid(foe) and foe.hp>0:
				if foe.has_method("explode"): foe.explode()
				else: foe.take_hit(400,foe.weak,Vector3.ZERO)
	check(s.queue_best>=3,"the queue keeps score")
	s.respawn()
