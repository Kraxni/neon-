extends RefCounted
## One bell, and one friend at a time to answer it. A good fight fills it. Ring,
## and a door out of the Waiting Room opens in the middle of the floor: somebody
## steps out of it, does the one thing nobody else can do, and goes home.
const Map = preload("res://game/chart.gd")
const Script_ = preload("res://game/saga_script.gd")
const ORDER = ["nettle","tock","bombazine","vesper","almanac"]
# The hour after which each of them will come, and what the bell is good for.
const SINCE = {"nettle":1,"tock":2,"bombazine":4,"vesper":5,"almanac":7}
const ACTS = {"nettle":"Second","tock":"Minus four minutes","bombazine":"Special delivery","vesper":"Lights out","almanac":"Snip"}
const DOES = {
	"nettle":"She will stand in front, take two blows for you, and answer for them.",
	"tock":"He can hold the minute back by the sleeve. Everything slows down but you.",
	"bombazine":"He goes straight through everybody, twice, and leaves you a parcel.",
	"vesper":"He puts the light out. For a while nobody can find you.",
	"almanac":"She cuts out whatever they were about to do."}
const STAY = {"nettle":8.0,"tock":5.2,"bombazine":3.4,"vesper":6.0,"almanac":1.9}
const TINT = {"nettle":"a8ed80","tock":"ffa766","bombazine":"7fd4ff","vesper":"cf9dff","almanac":"ff7f94"}
const TALL = {"nettle":1.0,"tock":1.0,"bombazine":1.06,"vesper":1.08,"almanac":1.12}
# What fills the bell: a blow, a parry, a dodge at the last moment, a foe sent home.
const BLOW = .016
const PARRY = .20
const SLIP = .13
const FALLEN = .09
const OPEN = .38
const SLOW = .34
const BLOWS = 2
# Who comes without being asked, at each verse of the last fight.
const LAST_CALL = ["","tock","bombazine","nettle"]
var saga
var game
var chosen = ""
var charge = 0.0
var told = 0
var glow = 0.0
# How far the light has changed on the screen, and whose light it is.
var gloom = 0.0
var amber = false
# The one who is here now, and what they are in the middle of.
var who = ""
var part = ""
var age = 0.0
var since = 0.0
var node = null
var door = null
var blows = 0
var aim = Vector3.FORWARD
var goal = Vector3.ZERO
var touched = {}
var legs = 0
var flank = 1.0
var beat = 0.0
var hidden = null
var faint = 0.0
var waiting = []
var said = {}
var dusked = false

func setup(owner):
	saga = owner
	game = saga.game

# --- Who will come --------------------------------------------------------

func knows(name):
	if saga.done<SINCE[name]: return false
	# While the others are lost in the thirteenth hour, a bell will not fetch them.
	if saga.done==5 and name!="vesper": return saga.level==5 and saga.has("seen:%s6"%{"bombazine":"bomb"}.get(name,name))
	return true

func can(name): return knows(name) and not (saga.arena and saga.arena.actor==name)

func friends(): return ORDER.filter(func(q): return knows(q))

func now():
	if saga.outing: return ""
	if chosen!="" and can(chosen): return chosen
	for i in range(ORDER.size()-1,-1,-1): if can(ORDER[i]): return ORDER[i]
	return ""

func choose(name):
	chosen = name
	game.sound.cue("tinkle",1.2,-12)

func next():
	var list = friends()
	if list.is_empty(): return
	choose(list[(list.find(now())+1)%list.size()])
	saga.save()

# What the pause menu says, and what pressing it does.
func card(): return "With you: "+(saga.cast.NAMES[now()] if now()!="" else "nobody")

func ready(): return charge>=1 and part=="" and saga.arena!=null and game.mode=="play" and not game.battle.enemies.is_empty() and now()!=""

# --- The bell -------------------------------------------------------------

func fill(amount):
	if part!="" or saga.arena==null or now()=="": return
	var was = charge
	charge = minf(1,charge+amount)
	if charge<1 or was>=1: return
	glow = 1.0
	game.sound.cue("tinkle",.8,-8)
	game.sound.cue("chime",1.12,-14)
	if told<2:
		told += 1
		game.shout("The bell is warm    •    "+("Left on the D-pad" if game.pad else "Press {Z}"),2.6)

func ring():
	if not ready():
		if now()!="" and part=="": game.sound.cue("tinkle",.55,-18)
		return false
	charge = 0
	return come(now())

func come(name,last=false):
	if part!="" or saga.arena==null or saga.world==null: return false
	who = name
	blows = BLOWS
	touched = {}
	legs = 0
	beat = 0
	aim = heading()
	flank = -signf(aim.dot(across())+.01)
	goal = floored(beside({"nettle":2.3,"bombazine":3.2,"tock":2.7,"vesper":2.4,"almanac":2.7}[who],1.1))
	step("arrive")
	hang(goal,lens())
	node = saga.cast.make(who,saga.world)
	node.turn = false
	node.scale = Vector3.ONE*.01
	node.position = goal
	node.rotation.y = atan2(aim.x,aim.z)
	node.pose = "still"
	node.reset_physics_interpolation()
	faint = 0.0
	hidden = saga.figure(who)
	if hidden==node or not is_instance_valid(hidden): hidden = null
	if hidden: hidden.hide()
	game.sound.cue("tinkle",.62,-3)
	game.sound.cue("open",1.25,-6)
	game.camera.punch(-aim,.12)
	talk(3 if last else 0)
	return true

# What they are aimed at: the foe in hand, the nearest one, or straight ahead.
func mark():
	var best = game.battle.locked
	if is_instance_valid(best) and best.hp>0: return best
	best = null
	for foe in game.battle.enemies:
		if foe.hp<=0 or foe.away(): continue
		if best==null or foe.position.distance_squared_to(game.player.position)<best.position.distance_squared_to(game.player.position): best = foe
	return best

# Towards the lens, and across it. A friend keeps to the far side of the hero,
# where neither of them is in front of the other.
func lens(): return Map.flat(game.camera.global_position-game.player.position).normalized()
func across(): return Vector3.UP.cross(lens())
func beside(wide,deep): return game.player.position+across()*flank*wide-lens()*deep

func heading():
	var foe = mark()
	var way = Map.flat(foe.position-game.player.position) if foe else Vector3.ZERO
	return way.normalized() if way.length()>.2 else game.spirit.facing

func floored(p):
	var a = saga.arena
	if a==null: return p
	return a.center+Map.flat(p-a.center).limit_length(a.radius-1.4)

func step(name):
	part = name
	since = 0.0

# Lines are spent in order, so that nobody says the same thing twice running.
func talk(kind):
	var list = Script_.CALLS[who][kind]
	var key = who+str(kind)
	var i = said.get(key,-1)+1
	said[key] = i
	saga.bark_rest = 0
	saga.bark(who,list[i%list.size()],2.8)
	if is_instance_valid(node): node.talking = 1.6

# --- The door -------------------------------------------------------------

func hang(p,facing):
	if is_instance_valid(door): door.queue_free()
	door = Node3D.new()
	saga.world.add_child(door)
	door.position = p-facing*.35
	door.rotation.y = atan2(facing.x,facing.z)
	saga.world.fix(door,"Door",Vector3.ZERO,1.0)
	var hinge = Node3D.new()
	hinge.name = "Hinge"
	hinge.position = Vector3(-.88,0,.02)
	door.add_child(hinge)
	saga.world.fix(hinge,"DoorDye",Vector3(.88,0,0),1.0,TINT[who])
	saga.world.fix(hinge,"DoorKnob",Vector3(.88,0,0))
	var light = saga.kit.part(door,"box",Vector3(0,1.5,-.07),Vector3(1.74,2.8,.03),Color(TINT[who]).lightened(.35).to_html(false),1)
	light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	door.scale = Vector3(.8,.01,.8)
	door.reset_physics_interpolation()
	game.flair.puff(p,8,3.2)
	game.flair.wave(p,TINT[who],3.0,.4)

# Up out of the floor, open, shut, gone. `t` runs from nought to one.
func swing(t):
	if not is_instance_valid(door): return
	var up = clampf(t/.22,0,1)
	var tall = 1.0+.16*sin(up*PI) if up<1 else 1.0
	var gone = smoothstep(.82,1.0,t)
	door.scale = Vector3(.8,maxf(.01,.8*tall*smoothstep(0,1,up)*(1-gone)),.8)
	door.get_node("Hinge").rotation.y = -1.9*smoothstep(.16,.34,t)*(1-smoothstep(.62,.80,t))
	if t>=1:
		door.queue_free()
		door = null

# --- While they are here --------------------------------------------------

func here(name): return who==name and part=="act"
func dark(): return here("vesper")
func slowing(): return here("tock")

func reset():
	dismiss()
	waiting = []
	dusked = false

# A scene is starting, or they have gone home.
func dismiss():
	if is_instance_valid(node): node.queue_free()
	if is_instance_valid(door): door.queue_free()
	if is_instance_valid(hidden): hidden.show()
	node = null
	door = null
	hidden = null
	if who=="vesper" and part!="": saga.direction.wanted = 1.0
	who = ""
	part = ""

func away():
	step("leave")
	if who=="vesper": saga.direction.wanted = 1.0
	node.pose = {"nettle":"salute","bombazine":"cheer","tock":"bow","vesper":"bow","almanac":"clasp"}[who]
	node.mood = {"nettle":"proud","bombazine":"happy","tock":"soft","vesper":"soft","almanac":"happy"}[who]
	var cam = lens()
	aim = cam
	hang(node.position-cam*1.0,cam)
	game.sound.cue("open",1.05,-12)

func tick(dt):
	glow = maxf(0,glow-dt*1.4)
	if dark() or slowing(): amber = slowing()
	gloom = move_toward(gloom,float(dark() or slowing()),dt*2.2)
	if game.mode!="play":
		if is_instance_valid(node): node.tick(dt)
		return
	greet()
	if part=="":
		if not waiting.is_empty() and saga.arena and not game.battle.enemies.is_empty():
			waiting[0][1] -= dt
			if waiting[0][1]<=0: come(waiting.pop_front()[0],true)
		return
	if not is_instance_valid(node) or saga.arena==null and part!="leave":
		# The last foe went down while somebody was still busy.
		if not is_instance_valid(node): return dismiss()
		if here("bombazine"): deliver() # a parcel is a parcel
		else: away()
	since += dt
	age += dt
	match part:
		"arrive":
			swing(minf(.6,since/OPEN*.5))
			var k = smoothstep(.12,.34,since)
			node.scale = Vector3.ONE*maxf(.01,TALL[who]*k)
			node.mood = {"nettle":"angry","bombazine":"happy","tock":"scared","vesper":"soft","almanac":"happy"}[who]
			if since>=OPEN: begin()
		"act":
			if is_instance_valid(door): swing(.6+since*.9)
			call(who,dt)
			if part=="act" and since>=STAY[who]: finish()
		"leave":
			swing(minf(.6,since*.9))
			if since>.75:
				node.scale = Vector3.ONE*maxf(.01,TALL[who]*(1-smoothstep(.75,1.02,since)))
				node.position = node.position.lerp(Map.flat(door.position)+Vector3.UP*node.position.y,1-exp(-dt*9)) if is_instance_valid(door) else node.position
				node.stride = 1.0
			if since>1.0:
				node.hide()
				swing(.6+(since-1.0)*1.1)
				if door==null: return dismiss()
	if is_instance_valid(node):
		if aim.length()>.1: node.rotation.y = lerp_angle(node.rotation.y,atan2(aim.x,aim.z),1-exp(-dt*16))
		node.tick(dt)
		thin(dt)

# Anybody who does end up between you and the lens can be seen through.
func thin(dt):
	var gap = Map.flat(node.position-game.player.position)
	var want = .88 if gap.dot(lens())>.1 and absf(gap.dot(across()))<1.9 and gap.length()<7 else 0.0
	if faint==want: return
	faint = move_toward(faint,want,dt*5)
	for root in [node,door]:
		if is_instance_valid(root):
			for part_ in root.find_children("*","GeometryInstance3D",true,false): part_.set_instance_shader_parameter("veil",faint)

func walk(to,speed,dt):
	var gap = Map.flat(floored(to)-node.position)
	var pace = gap.limit_length(speed*dt)
	node.position += pace
	node.stride = clampf(pace.length()/maxf(.0001,dt)/6.0,0,1.4)
	return gap.length()

func begin():
	step("act")
	var p = node.position
	game.flair.wave(p,TINT[who],4.2,.4)
	match who:
		"tock":
			node.pose = "reach"
			game.sound.cue("shift",.7,-7)
			game.flair.add(game.flair.DIAL,p+Vector3.UP*.08,TINT.tock,3.4,1.1,Vector3.ZERO,2.6,0)
		"bombazine":
			node.pose = "point"
			game.sound.cue("rise",.8,-6)
		"vesper":
			node.pose = "cheer"
			saga.direction.wanted = .30
			game.sound.cue("shift",.55,-5)
			for foe in game.battle.enemies: lose(foe)
		"almanac":
			node.pose = "cut"
			node.mood = "sly"
			game.sound.cue("warn",1.5,-9)
		"nettle": node.pose = "point"

func finish():
	match who:
		"nettle": lunge()
		"tock":
			# Everything the minute was holding back lets go at once.
			game.flair.wave(node.position,TINT.tock,7.0,.45)
			game.sound.cue("answer",.9,-9)
			for foe in near(node.position,6.5): shake(foe,.7)
			talk(1)
			away()
		"vesper":
			talk(1)
			away()
		_: away()

# Between you and whoever is about to try something.
func nettle(dt):
	if touched.has("lunge"):
		var foe = instance_from_id(touched.lunge) if touched.lunge else null
		var to = foe.position-aim*.6 if is_instance_valid(foe) else node.position+aim*4
		var left = walk(to,24,dt)
		if since>.34 or left<.5+(foe.radius if is_instance_valid(foe) else 0.0): thrust(foe)
		return
	var threat = null
	for foe in game.battle.enemies:
		if saga.turns.speaking(foe) and (threat==null or foe.position.distance_squared_to(game.player.position)<threat.position.distance_squared_to(game.player.position)): threat = foe
	if threat==null: threat = mark()
	if threat: aim = Map.flat(threat.position-game.player.position).normalized()
	walk(game.player.position+aim*1.35+across()*flank*(1.15-.5*absf(aim.dot(across()))),15,dt)
	node.pose = "point"

# Called before a blow is allowed to land. True means that it did not.
func shields(from,source):
	if not here("nettle") or blows<=0 or touched.has("lunge"): return false
	blows -= 1
	var way = Map.flat(from).normalized() if Map.flat(from).length()>.05 else aim
	aim = way
	node.position = floored(game.player.position+way*1.2)
	node.rotation.y = atan2(way.x,way.z)
	node.reset_physics_interpolation()
	var p = node.position+Vector3.UP*1.2+way*.5
	game.invincible = maxf(game.invincible,.6)
	game.hit_pause = maxf(game.hit_pause,.085)
	game.sound.cue("parry",.9,-5)
	game.options.shake(.5,.3,.12)
	game.flair.add(game.flair.STAR,p,"f4ffd8",1.3,.24,Vector3.ZERO,1.3,0)
	game.flair.add(game.flair.BURST,p,TINT.nettle,1.6,.24,Vector3.ZERO,1.5,0)
	game.flair.add(game.flair.RING,p,TINT.nettle,.5,.34,Vector3.ZERO,4.4,0)
	game.flair.sparks(p,way,18,"e8ffb0",12,1.1)
	game.flair.flash(p,TINT.nettle,4,.2)
	game.battle.numbers.append({"pos":p+Vector3.UP*1.2,"text":"Parry","life":.8,"strong":true})
	if is_instance_valid(source) and source.hp>0:
		if source.has_method("parried"): source.parried()
		if source.is_husk(): source.interrupt(true)
		elif source.guardian: source.guardian.interrupt(source.weak,true)
		if Map.flat(source.position-game.player.position).length()>3.2:
			game.battle.bolt(p,Map.flat(source.position-node.position).normalized(),2,false,0.0,source)
			game.battle.shots.back().power = 1.8
	if blows==0: since = maxf(since,STAY.nettle-.55)
	else: talk(1)
	return true

func lunge():
	var foe = mark()
	if foe==null: return away()
	step("act")
	touched["lunge"] = foe.get_instance_id()
	aim = Map.flat(foe.position-node.position).normalized()
	node.pose = "cut"
	game.sound.cue("swing_wind",.8,-5)
	game.flair.echo(TINT.nettle,.5,.3)

func thrust(foe):
	var p = node.position+Vector3.UP*1.2+aim*.8
	game.flair.slit(p,aim,"f4ffd8",2.6,.2)
	game.flair.slit(p,aim.cross(Vector3.UP)+Vector3.UP*.7,TINT.nettle,1.8,.2)
	if is_instance_valid(foe):
		hurt(foe,.42,.07,2,aim)
		shake(foe,1.0)
	game.sound.cue("heavy",1.15,-6)
	game.hit_pause = maxf(game.hit_pause,.06)
	talk(2)
	away()

func tock(dt):
	var hero = game.player.position
	walk(beside(2.7,1.1),4.5,dt)
	aim = heading()
	node.mood = "scared" if fmod(since,1.6)<.8 else "proud"
	beat -= dt
	if beat>0: return
	beat = .52
	game.sound.cue("tinkle",.5+.06*int(since/.52),-19)
	game.flair.add(game.flair.DIAL,hero+Vector3.UP*.07,TINT.tock,2.5,.62,Vector3.ZERO,1.35,0,0,1,.55)
	for foe in game.battle.enemies: if foe.hp>0: game.flair.add(game.flair.CLOCK,foe.position+Vector3.UP*(2.1+foe.radius),TINT.tock,.42,.6,Vector3.UP*.4,1.1,1.0)

# Straight through, straight back, and something to sign for.
func bombazine(dt):
	if legs>=2:
		aim = Map.flat(game.player.position-node.position).normalized()
		node.pose = "offer"
		if walk(beside(1.7,.7),9,dt)<.6 or since>2.6: deliver()
		return
	if goal==Vector3.ZERO or beat==0:
		beat = 1.0
		aim = Map.flat((mark().position if mark() else game.player.position+aim)-node.position).normalized()
		goal = floored(node.position+aim*(13.0 if legs==0 else 11.0))
		# He is a large gentleman. He runs behind you, not between you and the lens.
		var near_side = Map.flat(goal-game.player.position).dot(lens())+1.2
		if near_side>0:
			goal = floored(goal-lens()*near_side)
			aim = Map.flat(goal-node.position).normalized()
	node.pose = "cheer"
	var left = walk(goal,19,dt)
	game.flair.puff(node.position,1,1.8)
	for foe in near(node.position,1.9):
		if touched.has(foe.get_instance_id()): continue
		touched[foe.get_instance_id()] = true
		hurt(foe,.34,.045,1,aim)
		shake(foe,.5)
		if is_instance_valid(foe) and foe.hp>0 and game.battle.brawl.throwable(foe):
			game.battle.brawl.launch(foe,5.2)
			foe.push(aim*1.6)
		game.sound.cue("slam",1.1,-7)
		game.hit_pause = maxf(game.hit_pause,.05)
		game.options.shake(.4,.4,.12)
	if left>.4: return
	legs += 1
	beat = 0
	touched = {}
	# He hands it over from whichever side he has ended up on.
	flank = 1.0 if Map.flat(node.position-game.player.position).dot(across())>=0 else -1.0
	if legs==1: talk(1)

func deliver():
	game.battle.surge = minf(1,game.battle.surge+.5)
	var hero = game.player.position
	var parcel = "+ Nova"
	if game.health<=1:
		game.heal()
		parcel = "+ 1 heart"
	game.battle.numbers.append({"pos":hero+Vector3.UP*2.9,"text":parcel,"life":1.2,"strong":true})
	game.burst(hero+Vector3.UP,"ffe2a4",22,3)
	game.flair.add(game.flair.RING,hero+Vector3.UP,TINT.bombazine,.5,.4,Vector3.ZERO,3.8,0)
	game.sound.cue("back",1.0,-8)
	talk(2)
	away()

# The first thing you do in the dark, nobody sees coming.
func vesper(dt):
	walk(beside(2.3,1.5),5,dt)
	aim = heading()
	node.pose = "cheer" if since<1.0 else "reach"
	beat -= dt
	if beat>0: return
	beat = 1.3
	for foe in game.battle.enemies: if foe.hp>0 and foe.dazed<=0: game.battle.numbers.append({"pos":foe.position+Vector3.UP*2.6,"text":"?","life":.8,"strong":false})
	game.flair.add(game.flair.STAIN,game.player.position+Vector3.UP*.04,"3a2a72",3.4,1.5,Vector3.ZERO,1.1,0,0,1,.5)

# Whoever had not begun yet forgets what it was going to do.
func lose(foe):
	if foe.hp>0 and foe.is_husk() and foe.state=="rest": foe.timer = maxf(foe.timer,.5)

# How much harder a blow lands while nobody can see it coming.
func weight(foe):
	if not dark() or foe.hp<=0: return 1.0
	var id = foe.get_instance_id()
	if touched.has(id): return 1.25
	touched[id] = true
	game.battle.numbers.append({"pos":foe.position+Vector3.UP*2.9,"text":"From the dark","life":.9,"strong":true})
	game.flair.add(game.flair.BURST,foe.position+Vector3.UP*1.2,TINT.vesper,1.6,.26,Vector3.ZERO,1.4,0)
	return 1.6 if foe.guardian else 2.2

# She does not fight anybody. She takes out the part where they were going to.
func almanac(_dt):
	aim = heading()
	if since<.55 or touched.has("cut"): return
	touched["cut"] = true
	var at = saga.arena.center
	var side = aim.cross(Vector3.UP)
	for k in [-1,1]: game.flair.slit(game.player.position+aim*4+Vector3.UP*1.3,side+Vector3.UP*.22*k,"fff4f6",9.0,.32)
	game.flair.wave(at,TINT.almanac,saga.arena.radius,.5)
	game.sound.cue("crack",.72,-1)
	game.sound.cue("facet",1.3,-6)
	game.hit_pause = maxf(game.hit_pause,.12)
	game.options.shake(.7,.7,.2)
	for shot in game.battle.shots: if shot.enemy: shot.left = 0
	game.battle.refrain.reset()
	saga.clear_floor()
	for foe in game.battle.enemies:
		if foe.hp<=0: continue
		hurt(foe,.18,.03,0,aim)
		if not is_instance_valid(foe) or foe.hp<=0: continue
		game.battle.numbers.append({"pos":foe.position+Vector3.UP*2.7,"text":"Snipped","life":1.0,"strong":true})
		if foe.guardian:
			if foe.guardian.scored and not foe.guardian.watching and foe.state!="winded": foe.guardian.tire()
			else: foe.guardian.interrupt(foe.weak,true)
		else:
			foe.interrupt(true)
			foe.stun = maxf(foe.stun,2.4)
	talk(1)

# --- Hands ----------------------------------------------------------------

func near(p,reach):
	return game.battle.enemies.filter(func(f): return f.hp>0 and not f.away() and Map.flat(f.position-p).length()<reach+f.radius)

# A share of what the foe can take, so that a friend is worth the same all week.
func hurt(foe,share,crown,el,dir):
	if foe.hp<=0: return
	if foe.has_method("break_guard"): foe.break_guard()
	foe.take_hit(maxi(4,roundi(foe.maximum*(crown if foe.guardian else share))),el,dir)

func shake(foe,much):
	if not is_instance_valid(foe) or foe.hp<=0: return
	if foe.is_husk(): foe.interrupt(true)
	elif foe.guardian: foe.guardian.interrupt(foe.weak,true)
	game.battle.brawl.dazzle(foe,much)

# --- The last fight, and being introduced ---------------------------------

# They said that they would all be there, and nobody had to ring.
func verse(i):
	if saga.level!=saga.LAST or saga.outing or i>=LAST_CALL.size() or LAST_CALL[i]=="": return
	waiting.append([LAST_CALL[i],1.2])

func last_light(boss):
	if saga.level!=saga.LAST or saga.outing or dusked or boss.hp>boss.maximum*.13: return
	dusked = true
	waiting.append(["vesper",.1])

# Said once, the first time you can walk about after somebody has joined.
func greet():
	if saga.outing or saga.arena: return
	var fresh = ORDER.filter(func(q): return knows(q) and not "bell:"+q in saga.bonds)
	if fresh.is_empty(): return
	for q in fresh: saga.bonds.append("bell:"+q)
	# Whoever is new comes first. The pause menu brings an old favourite back.
	chosen = fresh.back()
	charge = maxf(charge,.6)
	if game.mode=="play": game.shout(saga.cast.NAMES[fresh.back()]+" will come when you ring",4.4)
	saga.save()
