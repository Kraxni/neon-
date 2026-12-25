extends RefCounted
## Where everybody stands while a scene plays, what they carry, and what their
## faces do while somebody else is talking. People walk to their places and
## walk home again afterwards. The script steers it with a few cues:
##   go:who:where     walk to somebody, to the "hero", "home" or "out", or step
##                    forward to the "left" or "right" of the ring
##   face:who:whom    turn to somebody; the speaker is meant if one name is given
##   react:who:mood   how somebody takes the line, with a gesture if named
##   hold:who:thing   put something in a hand; an empty name puts it away
##   pass:who         hand it to somebody
const Map = preload("res://game/chart.gd")
const PACE = {"nettle":3.0,"bombazine":2.5,"tock":2.2,"vesper":2.8,"almanac":2.6,"morning":3.0}
# How the listeners take it, by the mood of whoever is speaking.
const REACT = {
	"":{"happy":"happy","sad":"sad","angry":"shock","shock":"shock","scared":"scared","soft":"soft","proud":"","sly":""},
	"nettle":{"happy":"","sad":"soft","angry":"","shock":"angry","scared":"angry","soft":"","proud":"sly","sly":"angry"},
	"almanac":{"happy":"soft","sad":"soft","angry":"sly","shock":"sly","scared":"soft","soft":"soft","proud":"sly","sly":"sly"},
	"vesper":{"happy":"soft","sad":"sad","angry":"sad","shock":"","scared":"sad","soft":"soft","proud":"","sly":""}}
# Gestures somebody can go on holding while they listen.
const KEEP = ["crossed","hold","hips","clasp","slump","still","think","heart"]
# Hands are not all the same size.
const THINGS = {"letter":["Envelope",.60],"form":["Form",.86],"cloth":["Cloth",1.05],"crayons":["Crayon",.86],"page":["Page",.80],"glove":["Glove",.85],"cog":["Cog",.80],"marker":["Marker",.90],"map":["Chart",.86],"button":["Button",.90],"stub":["Stub",.95],"candle":["Candle",.95],"cup":["Cup",1.0],"bell":["Ringer",1.0]}
var saga
var speaking = ""
var walks = {}
var homes = {}
var marks = {}
var minds = {}
var things = {}
var pending = []
var ahead = Vector3.FORWARD

func setup(owner): saga = owner

func clear():
	walks.clear()
	homes.clear()
	marks.clear()
	minds.clear()
	pending.clear()
	drop()

func drop():
	for key in things: things[key].node.queue_free()
	things.clear()

func item_of(f):
	for item in saga.world.props:
		if item.kind=="person" and item.node==f: return item
	return null

# Everybody with something to say, in the order they say it.
func voices(list,out=[]):
	for item in list:
		if item is Array:
			if not item[0] in out: out.append(item[0])
		elif item.has("say"): voices(item.say,out)
		else:
			for q in item.options: voices(q[2],out)
	return out

# Gather a scene round the hero: a half circle, nobody in front of anybody.
func open(list):
	marks.clear()
	minds.clear()
	pending.clear()
	if saga.world==null: return
	var hero = saga.game.player.position
	var here = []
	var away = []
	for who in voices(list,[]):
		if who in ["hero","wick"]: continue
		var f = saga.figure(who)
		if f==null: away.append(who)
		elif f.get_parent()==saga.world and absf(f.position.y-hero.y)<1.2 and Map.flat(f.position-hero).length()<16: here.append(f)
	if here.size()+away.size()==0 or saga.arena: return
	var way = Vector3.ZERO
	for f in here:
		var gap = Map.flat(f.position-hero)
		if gap.length()<5: way += gap.normalized()
	if way.length()<.3 or here.size()+away.size()>2: way = Map.flat(saga.game.spirit.facing)
	way = way.normalized() if way.length()>.1 else Vector3.FORWARD
	ahead = way
	# Whoever stands furthest left ends up furthest left, so no paths cross.
	here.sort_custom(func(a,b): return way.signed_angle_to(Map.flat(a.position-hero),Vector3.UP)>way.signed_angle_to(Map.flat(b.position-hero),Vector3.UP))
	var row = []
	for f in here: row.append(f)
	for i in away.size(): row.insert(0 if i%2 else row.size(),away[i])
	var n = row.size()
	var wide = minf(2.5,.95*(n-1))
	# Two people alone in a crowd step aside to somewhere with room for a talk.
	if n==1 and row[0] is Node3D and room(row[0].position,row[0])<2.0:
		var best = room(row[0].position,row[0])
		var to = null
		for turn in [0.0,.5,-.5,1.0,-1.0,1.6,-1.6,2.3,-2.3,PI]:
			var spot = stand_at(hero,way,turn,2.5)
			var free = minf(room(spot,row[0]),2.6)-absf(turn)*.12
			if free>best+.05:
				best = free
				to = spot
		if to!=null: walk(row[0],to)
		return
	for i in n:
		var turn = lerpf(wide*.5,-wide*.5,i/float(n-1)) if n>1 else .32
		var spot = stand_at(hero,way,turn,2.35+.13*n)
		if row[i] is String: marks[row[i]] = spot
		elif Map.flat(row[i].position-hero).length()>3.3 or n>1 and Map.flat(row[i].position-spot).length()>1.1: walk(row[i],spot)

# How far the nearest bystander is.
func room(spot,but):
	var near = 9.0
	for item in saga.world.props:
		if item.kind=="person" and item.on and item.node!=but: near = minf(near,Map.flat(item.node.position-spot).length())
	return near

func stand_at(hero,way,turn,r):
	for k in [1.0,.86,1.15,.72]:
		var spot = hero+way.rotated(Vector3.UP,turn)*r*k
		var plat = saga.world.footing(spot,hero.y+.3)
		if plat and absf(plat.p.y-hero.y)<.35 and Map.flat(saga.world.walls(spot,hero.y)-spot).length()<.05:
			spot.y = plat.p.y
			return spot
	var spot = hero+way.rotated(Vector3.UP,turn)*r
	if saga.stand: spot = saga.world.nearest(saga.stand,spot,.9)
	spot.y = hero.y
	return spot

func walk(f,spot,then=""):
	if not homes.has(f): homes[f] = [f.position,f.rotation.y]
	walks[f] = {"to":spot,"then":then,"for":0.0}

# Somebody who was not in the room comes in from the side.
func enter(who):
	var hero = saga.game.player.position
	var spot = marks.get(who)
	if spot==null: spot = saga.direction.mark(hero,Map.flat(saga.game.spirit.facing).normalized())
	var plat = saga.world.footing(spot,hero.y+.3)
	if plat==null and saga.stand: spot = saga.world.nearest(saga.stand,spot,.9)
	spot.y = hero.y
	var out = spot+Map.flat(spot-hero).normalized()*1.9
	var edge = saga.world.footing(out,hero.y+.3)
	var from = out if edge and absf(edge.p.y-hero.y)<.35 else spot
	saga.world.guest(who,from,atan2(hero.x-spot.x,hero.z-spot.z))
	saga.world.props.back().passing = true
	var f = saga.figure(who)
	if f and from!=spot:
		walk(f,spot)
		homes.erase(f)
	return f

# The line was cut short: whatever was still to come happens now.
func flush():
	var late = pending.duplicate()
	pending.clear()
	for q in late:
		if not q[1].begins_with("shot:") and not q[1].begins_with("on:"): saga.stage_cue(q[1])

# Everybody goes back to what they were doing. Whoever only stepped in to say
# something steps out again.
func close():
	pending.clear()
	drop()
	speaking = ""
	for f in minds.keys(): if is_instance_valid(f): f.mood = ""
	minds.clear()
	for f in homes.keys():
		if is_instance_valid(f): walks[f] = {"to":homes[f][0],"then":"home","for":-.3}
	for item in saga.world.props:
		if not item.get("passing",false): continue
		var f = item.node
		var out = f.position+Map.flat(f.position-saga.game.player.position).normalized()*1.7
		var edge = saga.world.footing(out,f.position.y+.3)
		homes.erase(f)
		walks[f] = {"to":out if edge and absf(edge.p.y-f.position.y)<.35 else f.position,"then":"vanish","for":-.3}

func listeners():
	var out = []
	var hero = saga.game.player.position
	for item in saga.world.props:
		if item.kind=="person" and item.on and item.node.position.distance_to(hero)<9: out.append(item.node)
	if saga.wick and saga.wick.visible and not saga.asleep: out.append(saga.wick)
	return out

# A line has begun: everybody else has a face as well.
func hear(who,mood):
	speaking = who
	var talker = saga.figure(who)
	if talker:
		minds.erase(talker)
		talker.heading = Vector3.ZERO
	var i = 0
	for f in listeners():
		if f==talker: continue
		var kind = f.who
		var felt = REACT.get(kind,REACT[""]).get(mood,"")
		# Nobody is cheered up by what cheers Miss Almanac.
		if who=="almanac" and saga.done<7 and mood in ["happy","soft","sly","proud"]: felt = {"nettle":"angry","wick":"scared","tock":"scared"}.get(kind,"")
		if kind=="wick" and saga.apart()==2: felt = "sad"
		if not f.pose in KEEP: f.pose = ""
		minds[f] = {"wait":.3+.22*i,"mood":felt,"pose":"","stay":2.6}
		f.heading = Vector3.ZERO
		if talker and f!=saga.wick: f.heading = Map.flat(talker.global_position-f.global_position).normalized()*.55+Map.flat(saga.game.player.position-f.global_position).normalized()*.75
		i += 1

func cue(text):
	var a = text.split(":")
	match a[0]:
		"go": go(a[1],a[2])
		"face":
			var f = saga.figure(a[1])
			# Turned to each other, but opened out a little, as on a stage.
			if f: f.heading = (Map.flat(place(a[2])-f.global_position).normalized()*.8+Map.flat(place("hero")-f.global_position).normalized()*.55).normalized()
		"react":
			var f = saga.figure(a[1])
			if f: minds[f] = {"wait":.12,"mood":a[2],"pose":a[3] if a.size()>3 else "","stay":9.0}
		"hold": give(a[1],a[2] if a.size()>2 else "")
		"pass":
			for key in things.keys(): hand_over(key,a[1])

# A cue can come late: "1.2~snip" waits for the middle of the line.
func later(text):
	var a = text.split("~")
	pending.append([float(a[0]),a[1]])

# Where somebody is, or is on their way to.
func bound(f):
	return walks[f].to if walks.has(f) and f.get_parent()==saga.world else f.global_position

func place(who):
	if who=="hero": return saga.game.player.position
	var f = saga.figure(who)
	return f.global_position if f else saga.game.player.position

func go(who,where):
	var f = saga.figure(who)
	if f==null or f==saga.wick or f.get_parent()!=saga.world: return
	var hero = saga.game.player.position
	match where:
		"home": if homes.has(f): walks[f] = {"to":homes[f][0],"then":"home","for":0.0}
		"left","right": walk(f,stand_at(hero,ahead,.44 if where=="left" else -.44,2.1))
		"out": walk(f,stand_at(hero,Map.flat(f.position-hero).normalized(),0,6.0))
		_:
			# Beside them, on the nearer side, and never behind them.
			var other = saga.figure(where)
			var to = bound(other) if other else hero
			var gap = Map.flat(f.position-to)
			if other:
				var out = Map.flat(to-hero).normalized()
				var side = out.cross(Vector3.UP)
				if side.dot(gap)<0: side = -side
				gap = side-out*.18
			var spot = to+gap.normalized()*(1.6 if where=="hero" else 1.75)
			spot.y = f.position.y
			walk(f,spot)

func hand(who):
	if who=="hero":
		var s = saga.game.spirit
		return s.elbows[1].global_transform*Vector3(0,-.20,.10)
	var f = saga.figure(who)
	if f==null: return saga.game.player.position+Vector3.UP
	var side = "l" if who=="almanac" or who=="nettle" else "r"
	var fore = f.joints.get("fore_"+side)
	if fore==null or f.sinew.rig==null: return f.limbs[1].global_position
	for e in f.sinew.ends:
		if e.fore==fore: return fore.global_transform*(e.tip*1.08)
	return fore.global_position

func give(who,thing):
	if thing=="":
		for key in things.keys():
			if things[key].who==who:
				things[key].node.queue_free()
				things.erase(key)
		return
	if not THINGS.has(thing) or things.has(thing): return
	var node = Node3D.new()
	saga.world.add_child(node)
	# Below zero: the lens may come as close as it likes and this stays solid.
	saga.world.fix(node,THINGS[thing][0],Vector3.ZERO,THINGS[thing][1]).set_instance_shader_parameter("veil",-1.0)
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.scale = Vector3.ONE*.01
	things[thing] = {"node":node,"who":who,"from":Vector3.ZERO,"way":1.0,"age":0.0}
	carry(0)

func hand_over(key,who):
	var o = things[key]
	o.from = o.node.global_position
	o.who = who
	o.way = 0.0
	saga.game.sound.cue("shift",1.7,-14)

func carry(dt):
	var cam = saga.game.camera.global_position
	for key in things:
		var o = things[key]
		o.age += dt
		o.way = minf(1,o.way+dt*1.9)
		var goal = hand(o.who)+Vector3.UP*.17+Map.flat(cam-hand(o.who)).normalized()*.12
		var k = smoothstep(0,1,o.way)
		o.node.global_position = (o.from.lerp(goal,k)+Vector3.UP*.5*sin(PI*k)) if o.way<1 else goal
		var gap = Map.flat(cam-o.node.global_position)
		o.node.global_rotation = Vector3(-.12,atan2(gap.x,gap.z)+.25*sin(o.age*1.3)+TAU*k*float(o.way<1),.07*sin(o.age*1.9))
		o.node.scale = Vector3.ONE*maxf(.01,smoothstep(0,.28,o.age))

func tick(dt):
	if saga.world==null: return
	if not pending.is_empty():
		for i in range(pending.size()-1,-1,-1):
			pending[i][0] -= dt
			if pending[i][0]<=0:
				var late = pending[i][1]
				pending.remove_at(i)
				saga.stage_cue(late)
	carry(dt)
	for f in minds.keys():
		if not is_instance_valid(f):
			minds.erase(f)
			continue
		var m = minds[f]
		m.wait -= dt
		if m.wait<=0 and not m.has("done"):
			m.done = true
			f.mood = m.mood
			if m.pose!="": f.pose = m.pose
			if m.mood=="shock": f.jolt(Map.flat(f.global_position-place(speaking)).normalized(),.55)
			elif m.mood in ["happy","soft"]: f.nodding = .9
		if m.wait<-m.stay:
			f.mood = ""
			minds.erase(f)
	for f in walks.keys(): step(f,dt)

func step(f,dt):
	if not is_instance_valid(f):
		walks.erase(f)
		homes.erase(f)
		return
	var w = walks[f]
	w.for += dt
	if w.for<0: return
	var gap = Map.flat(w.to-f.position)
	var pace = PACE.get(f.who,2.6)*minf(1,.35+w.for*3)*clampf(gap.length()*1.8,.3,1)
	if gap.length()<.07 or w.for>6:
		if w.for>6: f.position = w.to
		f.stride = 0.0
		f.heading = Vector3.ZERO
		if w.then=="home":
			f.heading = Vector3(sin(homes[f][1]),0,cos(homes[f][1])) if homes.has(f) else Vector3.ZERO
			homes.erase(f)
		walks.erase(f)
		if w.then=="vanish":
			saga.game.burst(f.position+Vector3.UP,"ffe2a4",16,3)
			saga.world.props.erase(item_of(f))
			f.queue_free()
			return
	else:
		var way = gap.normalized()
		# Round other people, not through them.
		for item in saga.world.props:
			if item.kind!="person" or item.node==f or not item.on: continue
			var off = Map.flat(f.position-item.node.position)
			if off.length()<1.15 and off.length()>.01 and off.dot(way)<0: way = (way+off.normalized().rotated(Vector3.UP,.7)*(1.15-off.length())*1.6).normalized()
		var at = f.position+way*minf(pace*dt,gap.length())
		var clear_ = saga.world.walls(at,f.position.y+.05)
		if Map.flat(clear_-at).length()>.01: clear_ += way.cross(Vector3.UP)*pace*dt*.8
		f.position = Vector3(clear_.x,f.position.y,clear_.z)
		f.stride = clampf(pace/PACE.get(f.who,2.6),.2,1)
		f.heading = way
	var item = item_of(f)
	if item: item.p = f.position
