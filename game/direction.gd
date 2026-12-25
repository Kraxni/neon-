extends RefCounted
## Stages the conversations. Picks a shot for every line, cuts between people
## the way a film would, turns heads towards whoever is speaking and brings the
## lights down when the room goes quiet. A line can ask for its own shot with
## the cue "shot:name".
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
var swing = 0.0

func setup(owner): saga = owner

func begin():
	fresh = true
	last = ""
	wanted = 1.0
	run = 0

func finish():
	wanted = 1.0
	asked = ""
	if glow: glow.hide()

func cue(name): asked = name

# Decide how the next line is seen.
func frame(item,who):
	var mood = item[2] if item is Array and item.size()>2 else ""
	var next = "two"
	if asked!="":
		next = asked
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

# How much of the view from here to there somebody else is standing in.
func crowded(from,to,f):
	var worst = 0.0
	var line = Map.flat(to-from)
	var others = people(f)
	for o in others:
		var gap = Map.flat(o.global_position-from)
		var along = clampf(gap.dot(line)/maxf(.01,line.length_squared()),0,.94)
		worst = maxf(worst,1.25-(gap-line*along).length())
	# The hero and the spark may stand at the edge of a shot, never across a face.
	var small = []
	if f: small.append([saga.game.player.position,1.0 if shot in ["close","low","high"] else .75])
	if f!=saga.wick and is_instance_valid(saga.wick) and saga.wick.visible: small.append([saga.wick.global_position,.7])
	for o in small:
		var gap = Map.flat(o[0]-from)
		var along = clampf(gap.dot(line)/maxf(.01,line.length_squared()),0,.94)
		worst = maxf(worst,o[1]-(gap-line*along).length())
	return worst

# Swing a shot round its subject until nobody is standing in the way.
func open_view(goal,centre,f,face):
	if swing_for!=clock_id:
		swing_for = clock_id
		swing = 0.0
		var least = 9.0
		for turn in [0.0,.5,-.5,.95,-.95,1.4,-1.4]:
			var block = crowded(centre+(goal[0]-centre).rotated(Vector3.UP,turn),face,f)
			if block<least-.05:
				least = block
				swing = turn
			if least<=0: break
	goal[0] = centre+(goal[0]-centre).rotated(Vector3.UP,swing)
	goal[1] = centre+(goal[1]-centre).rotated(Vector3.UP,swing)

# Where the camera stands and what it looks at, for this shot.
func plan(f,flying):
	var game = saga.game
	var hero = game.player.position
	var chin = hero+Vector3.UP*1.3
	var axis = Map.flat((f.global_position if f else hero+game.spirit.facing*2)-hero).limit_length(9)
	if flying or axis.length()<.6: axis = game.spirit.facing*1.5
	var way = axis.normalized()
	var flank = way.cross(Vector3.UP)*side
	var push = 1.0-.10*smoothstep(0,5,clock)
	var face = eyes_of(f,hero)
	var big = 1.0 if f==null else clampf((face.y-f.global_position.y)/1.5,.45,1.9)
	if flying: big = .54
	var middle = hero+axis*.5+Vector3.UP*1.1
	match shot:
		"wide":
			return [middle+(flank*(3.7+axis.length()*.7)-way*(2.6+axis.length()*.25)+Vector3.UP*2.5)*(1.14-.14*smoothstep(0,3.5,clock)),middle-Vector3.UP*.5]
		"over":
			# Over the hero's shoulder, at the one who is talking.
			if flying: return [face+(way*2.6+flank*1.5+Vector3.UP*.25)*push,(face+chin)*.5-Vector3.UP*.35]
			return [chin-way*2.1*push+flank*1.35+Vector3.UP*.75,face-Vector3.UP*.42*big]
		"close":
			var look = Map.flat(chin-face).normalized() if not flying else way
			return [face+(look*2.15+flank*.75+Vector3.UP*.12)*big*push,face-Vector3.UP*.52*big]
		"low":
			var look = Map.flat(chin-face).normalized() if not flying else way
			return [face+(look*2.7+flank*1.0-Vector3.UP*.75)*big*push,face-Vector3.UP*.40*big]
		"hero":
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
	return [middle+(flank*(3.1+axis.length()*.55)-way*(2.0+axis.length()*.2)+Vector3.UP*.95)*push,middle-Vector3.UP*.55]

func tick(dt,f,who):
	clock += dt
	var cam = saga.game.camera
	var flying = f!=null and f==saga.wick
	var goal = plan(f,flying)
	if shot in ["close","low","over","high"]: open_view(goal,eyes_of(f,saga.game.player.position),f,eyes_of(f,saga.game.player.position))
	elif shot!="sky": open_view(goal,saga.game.player.position+Vector3.UP*1.3,f,eyes_of(f,saga.game.player.position))
	# A camera keeps out of the floor.
	var under = saga.world.footing(goal[0],goal[0].y+2) if saga.world else null
	if under: goal[0].y = maxf(goal[0].y,under.p.y+.35)
	var hard = clock<=dt*1.5 and cam.position.distance_to(goal[0])>1.6 and not saga.game.camera.still_view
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
	glow.light_energy = lerpf(glow.light_energy,1.25 if shot in ["close","low","over","hero","high"] else .5,k)
	glow.visible = true
	# Scenery opens up in front of whoever is being filmed, not behind them.
	var chin = saga.game.player.position+Vector3.UP*1.3
	var near = cam.position.distance_to(chin if f==null or shot in ["hero","alone","sky"] else face)
	if shot in ["wide","two"]: near = minf(near,cam.position.distance_to(chin))
	RenderingServer.global_shader_parameter_set("view_arm",near+.55)
	# Nobody yawns in the middle of a conversation.
	saga.game.spirit.acting.attend()
	attend(f,who)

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
