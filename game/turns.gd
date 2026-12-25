extends RefCounted
## Whose move it is. In the story a ring full of foes fights like a
## conversation: one of them speaks, everybody else waits for the end of the
## sentence, and nobody interrupts. So there is always one thing to read, one
## answer to it, and a breath before the next.
const Map = preload("res://game/chart.gd")
# What counts as speaking.
const BUSY = ["tell","charge","leap","blow","serve","mound","inhale","gust"]
# How much of a wave may be on the floor at once. The rest wait their turn.
const WEIGHTS = {7:.5,8:1.7,14:1.3}
var saga
var game
# Seconds of quiet still owed after the last blow, for each hero.
var hush = [0.0,0.0]
var held = [false,false]
var lull = [0.0,0.0]
# Who is waiting to speak, since when, and when they last said so.
var queue = {}
var clock = 0.0
# Everybody who has started an attack, for whoever wants to count them.
var spoken = 0

func setup(owner):
	saga = owner
	game = saga.game

func reset():
	queue.clear()
	hush = [0.0,0.0]
	held = [false,false]
	lull = [0.0,0.0]
	clock = 0.0

func on(): return saga.active and saga.arena!=null

# A lit fuse, a foot in the air, a drawn sword: something the hero must answer.
func speaking(foe):
	if foe.hp<=0 or foe.dropping: return false
	if foe.get("plan")=="mend" and foe.state=="tell": return false
	if "fuse" in foe: return foe.fuse>=0 and foe.flying<=0
	return foe.state in BUSY or (foe.state=="swoop" and foe.get("plan")=="dive")

func toward(foe): return foe.get_meta("eye",0) if saga.duo.on else 0

func hero(i): return saga.duo.hero(i).position if saga.duo.on else game.player.position

# A shot counts until it has gone past.
func bearing_down(shot,at):
	var gap = Map.flat(at-shot.node.position)
	var way = Map.flat(shot.direction).normalized()
	var along = gap.dot(way)
	return along>-.6 and (gap-way*along).length()<2.6

# Anything loose on the floor that can still hurt this hero.
func loose(i):
	var at = hero(i)
	var spells = game.battle.refrain
	for shot in game.battle.shots:
		if shot.enemy and shot.left>0 and bearing_down(shot,at): return true
	if not spells.rain.is_empty() or not spells.volleys.is_empty(): return true
	for ring in spells.rings:
		if ring.age<0 or .22+ring.age*6.1<Map.flat(at-ring.node.position).length()+1.2: return true
	for wall in spells.walls:
		if wall.distance<Map.flat(at-wall.origin).dot(wall.direction)+1.4: return true
	if saga.cuts.any(func(c): return c.age<1.0): return true
	if not saga.spills.drops.is_empty(): return true
	for foe in game.battle.enemies:
		if foe.get("bakes") and not foe.bakes.is_empty(): return true
		if foe.get("hoops") and foe.hoops.any(func(h): return h.r<Map.flat(at-h.at).length()+1.0): return true
	return saga.ring_trick!=null and is_instance_valid(saga.ring_trick) and saga.ring_trick.busy()

func quiet_floor(): return not loose(0) and not (saga.duo.on and loose(1))

func pause(): return game.options.terms().pause

func tick(dt):
	clock += dt
	if not on(): return
	for i in 2 if saga.duo.on else 1:
		var now = loose(i)
		if not now:
			for foe in game.battle.enemies:
				if speaking(foe) and toward(foe)==i:
					now = true
					break
		if now:
			hush[i] = pause()
			lull[i] = 0.0
		else:
			hush[i] = maxf(0,hush[i]-dt)
			lull[i] += dt
			if lull[i]>pause()+.35: nudge(i)
		held[i] = now

# A fight has a beat. If nobody has said anything for a while, whoever is
# nearest to being ready stops waiting.
func nudge(i):
	var next = null
	for foe in game.battle.enemies:
		if foe.hp<=0 or foe.guardian or foe.state!="rest" or foe.dazed>0 or foe.stun>0 or foe.stagger>0 or foe.lift>0 or "fuse" in foe or toward(foe)!=i or not in_view(foe): continue
		if next==null or foe.timer<next.timer: next = foe
	if next and next.timer>.05: next.timer = .05

func in_view(foe):
	var p = foe.position+Vector3.UP
	return not game.camera.is_position_behind(p) and game.camera.is_position_in_frustum(p)

# Ask to attack. The one who has waited longest goes first, and nobody starts
# from behind the hero's back while somebody in front would like a word.
func may(foe):
	if not on(): return true
	# Nobody starts anything at somebody they cannot see.
	if saga.company.dark(): return false
	var id = foe.get_instance_id()
	var wait = queue.get(id)
	if wait==null or clock-wait[1]>.45: wait = [clock,clock,in_view(foe)]
	wait[1] = clock
	wait[2] = in_view(foe)
	queue[id] = wait
	var i = toward(foe)
	if held[i] or hush[i]>0: return false
	if not wait[2] and clock-wait[0]<1.4: return false
	for other in queue:
		if other==id: continue
		var q = queue[other]
		if clock-q[1]>.45: continue
		if q[2]==wait[2] and q[0]<wait[0]-.001 or q[2] and not wait[2]:
			var rival = instance_from_id(other)
			if is_instance_valid(rival) and rival.hp>0 and toward(rival)==i: return false
	take(foe)
	return true

func take(foe):
	queue.erase(foe.get_instance_id())
	held[toward(foe)] = true
	spoken += 1

# --- Who is on the floor --------------------------------------------------

static func weight(e):
	return WEIGHTS.get(e[2],1.0)+(.6 if e.size()>4 and e[4] is String else 0.0)

func room(): return game.options.terms().crowd+(.9 if saga.duo.on else 0.0)

func presence():
	var sum = 0.0
	for foe in game.battle.enemies:
		if foe.hp>0 and not foe.guardian: sum += foe.get_meta("heft",1.0)
	return sum
