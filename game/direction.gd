extends RefCounted
## Stages the conversations. Picks a shot for every line, cuts between people
## the way a film would, turns heads towards whoever is speaking and brings the
## lights down when the room goes quiet. A line can ask for its own shot with
## the cue "shot:name"; "on:who" looks at somebody other than the speaker, and
## "shot:both:who" holds the speaker and one other person in the same picture.
const Map = preload("res://game/chart.gd")
# What the hands do when the script does not say.
const HANDS = {"proud":"hips","sad":"slump","scared":"hide","soft":"clasp","shock":"","angry":"point"}
var saga
var shot = ""
var asked = ""
var clock = 0.0
var last = ""
var fresh = true
var side = 1.0
var lamp = 1.0
var wanted = 1.0
var run = 0
var glow
var clock_id = 0
var swing_for = -1
var sided = -1
var swing = 0.0
var jolt = 0.0
var subject = ""
var partner = ""

func setup(owner): saga = owner

func begin():
	fresh = true
	last = ""
	wanted = 1.0
	run = 0

func finish():
	wanted = 1.0
	asked = ""
	subject = ""
	partner = ""
	saga.game.spirit.visible = true
	if glow: glow.hide()

func cue(name):
	partner = name.get_slice(":",1) if name.begins_with("both:") else ""
	asked = name.get_slice(":",0)

# Look at somebody else while the line is spoken.
func look_at(who):
	subject = who
	if who=="hero": asked = "hero"
	elif asked=="": asked = "close"

# A cut in the middle of a line.
func recut():
	if subject!="": last = subject
	if asked!="":
		shot = suits(asked,last)
		asked = ""
	clock = 0.0
	clock_id += 1

# Nobody hides the hero from their own shot.
func suits(name,who): return "hero" if who=="hero" and name in ["close","low","over","both","eyes"] else name

# Decide how the next line is seen.
func frame(item,who):
	var mood = item[2] if item is Array and item.size()>2 else ""
	var next = "two"
	if subject!="": who = subject
	if asked!="":
		next = suits(asked,who)
		asked = ""
	elif item is Dictionary: next = "hero"
	elif fresh: next = "wide"
	elif who=="hero": next = "hero"
	elif who==last: next = "close" if mood in ["sad","shock","soft","scared"] else shot
	else: next = "close" if mood in ["sad","shock","soft"] else ("low" if mood in ["proud","angry"] and who!="wick" else ["over","two"][run%2])
	run += 1
	var cut = next!=shot or who!=last
	# Stay with a speaker for a moment rather than cutting on every breath.
	if who==last and next in ["over","two"] and shot in ["over","two","wide"]: cut = false
	last = who
	fresh = false
	if cut:
		shot = next
		clock = 0.0
		clock_id += 1
	return cut

func hands(item):
	if item.size()>3 and item[3]!="": return item[3]
	return HANDS.get(item[2] if item.size()>2 else "","")

func eyes_of(f,hero):
	if f==null: return hero+Vector3.UP*1.35
	return f.head.global_position if f.head else f.global_position+Vector3.UP

func people(but=null):
	var out = []
	for item in saga.world.props:
		if item.kind=="person" and item.on and item.node!=but: out.append(item.node)
	var champion = saga.boss
	if is_instance_valid(champion) and champion!=null and champion.has_meta("figure") and champion.get_meta("figure")!=but: out.append(champion.get_meta("figure"))
	return out

# A free place for somebody who has just walked in.
func mark(hero,way):
	var best = hero+way.rotated(Vector3.UP,.5)*2.6
	var room = -1.0
	for turn in [.5,-.55,1.15,-1.2,1.8,-1.85]:
		var spot = hero+way.rotated(Vector3.UP,turn)*2.7
		var near = 9.0
		for f in people(): near = minf(near,Map.flat(f.global_position-spot).length())
		if near>2.3: return spot
		if near>room:
			room = near
			best = spot
	return best

# In these shots the lens stands where the hero does, so the hero steps out.
func alone_in(f): return f!=null and f!=saga.wick and shot in ["close","low","both","eyes"]

# How much of the view from here to there somebody else is standing in.
func crowded(from,to,f):
	var worst = 0.0
	var line = Map.flat(to-from)
	var others = people(f)
	var spots = []
	for o in others:
		# Where they are, and where they are going.
		spots.append(o.global_position)
		var bound = saga.blocking.bound(o)
		if bound.distance_to(o.global_position)>.3: spots += [bound,(bound+o.global_position)*.5]
	for spot in spots:
		var gap = Map.flat(spot-from)
		var along = clampf(gap.dot(line)/maxf(.01,line.length_squared()),0,.94)
		worst = maxf(worst,1.25-(gap-line*along).length())
		# Nobody's shoulder fills the lens.
		worst = maxf(worst,1.7*(1.25-gap.length()))
	# The hero and the spark may stand at the edge of a shot, never across a face.
	var small = []
	if f and not alone_in(f): small.append([saga.game.player.position,1.0 if shot in ["close","low","high","eyes"] else .75])
	if f!=saga.wick and is_instance_valid(saga.wick) and saga.wick.visible: small.append([saga.wick.global_position,.7])
	for o in small:
		var gap = Map.flat(o[0]-from)
		var along = clampf(gap.dot(line)/maxf(.01,line.length_squared()),0,.94)
		worst = maxf(worst,o[1]-(gap-line*along).length())
	return worst

# Which way somebody's face is turned: mostly towards you, unless they are
# talking to another person.
func front(f,gap):
	var look = Map.flat(gap).normalized()
	if f and "heading" in f and f.heading.length()>.1 and f.stride<.1: look = (look*.45+f.heading.normalized()*.85).normalized()
	return look

# The lens stands just far enough back to hold somebody from the chest to the
# top of the hat, in the part of the screen the words leave free.
func hold(f,face,big,chest):
	var tall = f.crown*f.global_basis.y.length() if f else .62
	var t = tan(deg_to_rad(saga.game.camera.fov*.5))
	var top = face.y+tall+.07*big
	var far = maxf((top-(face.y-chest*big))/(1.17*t),1.75*big)
	return [far,top-.80*far*t]

# Counters, crates and boards: how much of the view they hide.
func masked(from,to):
	var hidden = 0.0
	for k in [0.0,.2,.4,.6,.78]:
		var q = from.lerp(to,k)
		for plat in saga.world.plats:
			if plat.solid and plat.on and q.y<plat.p.y+.1 and q.y>plat.p.y-plat.thick and saga.world.over(plat,q,.25): hidden += .5 if k>0 else 1.0
	return hidden

# Swing a shot round its subject until nobody is standing in the way. A face
# is worth more than an empty foreground, so it swings no further than it must.
func open_view(goal,centre,f,face):
	# Somebody may still be walking to their place, and walk into the lens.
	var bumped = swing_for==clock_id and clock>jolt and crowded(centre+(goal[0]-centre).rotated(Vector3.UP,swing),face,f)>.85
	if swing_for!=clock_id or bumped:
		jolt = clock+.6 if bumped else .25
		swing_for = clock_id
		swing = 0.0
		var least = 99.0
		for turn in [0.0,.3,-.3,.6,-.6,.9,-.9,1.25,-1.25]:
			var from = centre+(goal[0]-centre).rotated(Vector3.UP,turn)
			var block = maxf(0,crowded(from,face,f))+masked(from,face)+absf(turn)*.30
			if block<least-.02:
				least = block
				swing = turn
	goal[0] = centre+(goal[0]-centre).rotated(Vector3.UP,swing)
	goal[1] = centre+(goal[1]-centre).rotated(Vector3.UP,swing)

# A shot of the whole room is taken from the side with fewer backs in it.
func roomier(f,hero,way):
	var weight = 0.0
	for o in people(f):
		var gap = Map.flat(saga.blocking.bound(o)-hero)
		if gap.length()<6: weight += gap.normalized().dot(way.cross(Vector3.UP))
	return side if absf(weight)<.5 else -signf(weight)

# Where the camera stands and what it looks at, for this shot.
func plan(f,flying):
	var game = saga.game
	var hero = game.player.position
	var chin = hero+Vector3.UP*1.3
	var axis = Map.flat((saga.blocking.bound(f) if f else hero+game.spirit.facing*2)-hero).limit_length(6)
	if flying or axis.length()<.6: axis = game.spirit.facing*1.5
	var way = axis.normalized()
	if shot in ["wide","two"] and sided!=clock_id:
		sided = clock_id
		side = roomier(f,hero,way)
	var flank = way.cross(Vector3.UP)*side
	var push = 1.0-.10*smoothstep(0,5,clock)
	var face = eyes_of(f,hero)
	var big = 1.0 if f==null else clampf((face.y-f.global_position.y)/1.5,.45,1.9)
	if flying: big = .54
	var middle = hero+axis*.5+Vector3.UP*1.1
	match shot:
		"wide":
			return [middle+(flank*(3.1+axis.length()*.6)-way*(3.0+axis.length()*.3)+Vector3.UP*2.1)*(1.14-.14*smoothstep(0,3.5,clock)),middle-Vector3.UP*.5]
		"over":
			# Over the hero's shoulder, at the one who is talking.
			if flying: return [face+(way*2.6+flank*1.5+Vector3.UP*.25)*push,(face+chin)*.5-Vector3.UP*.35]
			var from = chin-way*2.1*push+flank*1.35+Vector3.UP*.75
			var tall = f.crown*f.global_basis.y.length() if f else .6
			var far = Map.flat(face-from).length()*tan(deg_to_rad(saga.game.camera.fov*.5))
			return [from,Vector3(face.x,maxf(face.y-.42*big,face.y+tall+.1-.80*far),face.z)]
		"both":
			# Two people and the space between them.
			var other = eyes_of(saga.figure(partner),hero)
			var mid = (face+other)*.5
			var g = saga.figure(partner)
			var gap = Map.flat(other-face)
			var away = gap.cross(Vector3.UP).normalized()
			if away.dot(Map.flat(mid-chin))>0: away = -away
			var t = tan(deg_to_rad(saga.game.camera.fov*.5))
			var top = maxf(face.y+(f.crown if f else .6),other.y+(g.crown if g else .6))+.08
			var far = maxf((top-minf(face.y,other.y)+.75)/(1.17*t),(gap.length()+1.5)/(2.9*t))*push
			return [mid+away*far-gap.normalized()*.3+Vector3.UP*.10,Vector3(mid.x,top-.80*far*t,mid.z)]
		"close":
			var look = front(f,chin-face) if not flying else way
			var fit = hold(f,face,big,.62)
			return [face+(look*.94+flank*.33)*fit[0]*push+Vector3.UP*.12*big,Vector3(face.x,fit[1],face.z)]
		"low":
			var look = front(f,chin-face) if not flying else way
			var fit = hold(f,face,big,.80)
			return [face+(look*.93+flank*.36)*fit[0]*push-Vector3.UP*.75*big,Vector3(face.x,fit[1]+.05*big,face.z)]
		"eyes":
			# So near that there is nothing left to look at but them.
			var look = front(f,chin-face) if not flying else way
			var gaze = face
			if f and f.eyes.size()>1: gaze = (f.eyes[0].global_position+f.eyes[1].global_position)*.5
			var wide = f.eyes[0].global_position.distance_to(f.eyes[1].global_position) if f and f.eyes.size()>1 else .4
			var far = maxf(1.16*big,wide*2.6)
			return [gaze+(look*far+flank*.19*far)*push,gaze-Vector3.UP*.13*far]
		"hero":
			if game.spirit.acting.part=="raise": return [chin+(way*3.5-flank*.7-Vector3.UP*.30)*push,chin+Vector3.UP*.16]
			return [chin+(way*2.35-flank*.95+Vector3.UP*.22)*push,chin-Vector3.UP*.52]
		"high":
			var look = Map.flat(chin-face).normalized() if not flying else way
			return [face+look*3.2+flank*1.9+Vector3.UP*(3.9-.6*smoothstep(0,4,clock)),face-Vector3.UP*1.1*big+look*.3]
		"alone":
			# Pull slowly away until there is a great deal of nothing around them.
			var far = smoothstep(0,7,clock)
			return [chin+way*(3.6+4.2*far)-flank*1.4+Vector3.UP*(.8+3.0*far),chin-Vector3.UP*(.5+.6*far)]
		"sky":
			return [chin-way*3.2+flank*.9-Vector3.UP*.35,chin+way*3+Vector3.UP*(1.2+1.4*smoothstep(0,4,clock))]
	return [middle+(flank*(2.5+axis.length()*.42)-way*(2.6+axis.length()*.26)+Vector3.UP*.95)*push,middle-Vector3.UP*.55]

func tick(dt,f,who):
	clock += dt
	if subject!="":
		f = saga.figure(subject)
		who = subject
	var cam = saga.game.camera
	var flying = f!=null and f==saga.wick
	var goal = plan(f,flying)
	if shot in ["close","low","over","high","eyes"]: open_view(goal,eyes_of(f,saga.game.player.position),f,eyes_of(f,saga.game.player.position))
	elif shot!="sky":
		# A picture of the hero has to keep clear of everybody, whoever spoke last.
		var other = null if shot in ["hero","alone"] else f
		open_view(goal,saga.game.player.position+Vector3.UP*1.3,other,eyes_of(other,saga.game.player.position))
	# A camera keeps out of the floor.
	var under = saga.world.footing(goal[0],goal[0].y+2) if saga.world else null
	if under: goal[0].y = maxf(goal[0].y,under.p.y+.35)
	var hard = clock<=dt*1.5 and cam.position.distance_to(goal[0])>.8 and not saga.game.camera.still_view
	var k = 1.0 if hard else 1-exp(-dt*4.2)
	cam.position = cam.position.lerp(goal[0],k)
	if cam.position.distance_to(goal[1])<.1: return
	var look = cam.global_transform.looking_at(goal[1],Vector3.UP).basis
	cam.quaternion = look.get_rotation_quaternion() if hard else cam.quaternion.slerp(look.get_rotation_quaternion(),k)
	if hard: cam.reset_physics_interpolation()
	# A small lamp beside the lens, so nobody confesses with their face in the dark.
	if glow==null:
		glow = OmniLight3D.new()
		glow.omni_range = 6.5
		glow.omni_attenuation = 1.3
		glow.shadow_enabled = false
		saga.add_child(glow)
	var face = eyes_of(f,saga.game.player.position)
	glow.global_position = face+(cam.position-face).limit_length(2.6)+Vector3.UP*.7
	glow.light_color = Color("ffe2c0") if f else Color("fff2dc")
	glow.light_energy = lerpf(glow.light_energy,1.25 if shot in ["close","low","over","hero","high","eyes","both"] else .5,k)
	glow.visible = true
	# Scenery opens up in front of whoever is being filmed, not behind them.
	var chin = saga.game.player.position+Vector3.UP*1.3
	var near = cam.position.distance_to(chin if f==null or shot in ["hero","alone","sky"] else face)
	if shot in ["wide","two"]: near = minf(near,cam.position.distance_to(chin))
	RenderingServer.global_shader_parameter_set("view_arm",near+.55)
	# Nobody yawns in the middle of a conversation.
	saga.game.spirit.acting.attend()
	saga.game.spirit.visible = not alone_in(f)
	attend(saga.figure(saga.blocking.speaking) if saga.blocking.speaking!="" else f,who)

# Everybody else in the room looks at whoever has the floor.
func attend(f,who):
	var at = f.global_position if f else saga.game.player.position
	for item in saga.world.props:
		if item.kind!="person" or not item.on or item.node==f: continue
		var gap = Map.flat(at-item.node.global_position)
		if gap.length()>12 or gap.length()<.3: continue
		item.node.glance.y = clampf(wrapf(atan2(gap.x,gap.z)-item.node.global_rotation.y,-PI,PI),-.7,.7)

func lights(dt):
	if is_equal_approx(lamp,wanted): return
	lamp = move_toward(lamp,wanted,dt*.9)
	saga.house_lights(lamp)
