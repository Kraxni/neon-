extends RefCounted
## One small bell, and one of yourself at a time to answer it. In every corner
## that has been passed, somebody stayed behind who is still the way you were
## there. A good fight warms the bell. Ring, and that one steps out of the hour
## it is standing in, does the one thing its element knows, and is gone again.
const Map = preload("res://game/chart.gd")
const Likeness = preload("res://game/likeness.gd")
const Figure = preload("res://game/figure.gd")
const ORDER = ["ember","tide","root","gale","fifth"]
# The hour after which each of them will come, and what the bell is good for.
const SINCE = {"ember":1,"tide":2,"root":3,"gale":4,"fifth":7}
const NAMES = {"ember":"Ember","tide":"Tide","root":"Root","gale":"Gale","fifth":"The Fifth"}
const ACTS = {"ember":"It has already burnt","tide":"It comes round again","root":"Not yet","gale":"Only passing","fifth":"All at once"}
const DOES = {
	"ember":"What is over cannot be hurt. Stands in front, takes two blows, and answers for them.",
	"tide":"What returns is in no hurry. Everything slows down but you.",
	"root":"What has not come yet cannot be seen. For a while nobody can find you.",
	"gale":"What passes, passes through. Twice, through everybody.",
	"fifth":"Stands in every hour together, and cuts out whatever they were about to do."}
const STAY = {"ember":8.0,"tide":5.2,"gale":3.4,"root":6.0,"fifth":1.9}
const TINT = {"ember":"ff8a4a","tide":"62c0dc","root":"9ccf6a","gale":"b8a4f0","fifth":"f4e8cc"}
# What each of them carries. The last has nothing in its hands.
const ARMS = {"ember":0,"tide":1,"root":2,"gale":3,"fifth":-1}
# What fills the bell: a blow, a parry, a dodge at the last moment, a foe sent home.
const BLOW = .016
const PARRY = .20
const SLIP = .13
const FALLEN = .09
const OPEN = .38
const SLOW = .34
const BLOWS = 2
# Who comes without being asked, at each verse of the last fight.
const LAST_CALL = ["","tide","gale","ember"]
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
var blows = 0
var aim = Vector3.FORWARD
var goal = Vector3.ZERO
var touched = {}
var legs = 0
var flank = 1.0
var beat = 0.0
var pace = Vector3.ZERO
var waiting = []
var dusked = false

func setup(owner):
	saga = owner
	game = saga.game

# --- Who will come --------------------------------------------------------

# An older day may still ask for somebody who was never here.
func knows(name): return name in SINCE and saga.done>=SINCE[name]

func friends(): return ORDER.filter(func(q): return knows(q))

func now():
	if saga.outing: return ""
	if chosen!="" and knows(chosen): return chosen
	for i in range(ORDER.size()-1,-1,-1): if knows(ORDER[i]): return ORDER[i]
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
func card(): return "The bell calls: "+(NAMES[now()] if now()!="" else "nobody")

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
	goal = floored(beside({"ember":2.3,"gale":3.2,"tide":2.7,"root":2.4,"fifth":2.7}[who],1.1))
	step("arrive")
	node = Likeness.new()
	saga.world.add_child(node)
	node.setup(game,TINT[who],ARMS[who])
	node.pace = 3.4
	node.position = goal
	node.rotation.y = atan2(aim.x,aim.z)
	node.reset_physics_interpolation()
	tear_open(goal)
	game.sound.cue("tinkle",.62,-3)
	game.sound.cue("open",1.25,-6)
	game.camera.punch(-aim,.12)
	return true

# Each of them comes out of the thing it was: a fire, a wave, a thicket, a
# draught. The last one was nothing, and comes out of a line in the air.
func tear_open(p):
	var fx = game.flair
	fx.add(fx.DIAL,p+Vector3.UP*.06,TINT[who],1.25,.9,Vector3.ZERO,1.12,0)
	fx.flash(p+Vector3.UP,TINT[who],2.2,.3)
	match who:
		"ember":
			fx.sheets.blaze(p,1.0,1.5,.6)
			fx.sheets.jet(p,.55,2.9,.55)
		"tide": fx.sheets.surge(p,1.5,1.7,.7)
		"gale": fx.sheets.funnel(p,1.1,2.8,.8)
		"root":
			for k in 6:
				var way = Vector3.RIGHT.rotated(Vector3.UP,TAU*k/6+.3)
				fx.sheets.root(p+way*.95,.8+.16*(k%3),.03*k,way*.4)
		_: fx.add(fx.CUT,p+Vector3.UP*1.4,"fff0d2",.62,.5,Vector3.UP*1.4,1.1,1.0,0,4.6)
	game.burst(p+Vector3.UP,TINT[who],10,2.2)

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

# --- While they are here --------------------------------------------------

func here(name): return who==name and part=="act"
func dark(): return here("root")
func slowing(): return here("tide")

func reset():
	dismiss()
	waiting = []
	dusked = false

# They have gone back.
func dismiss():
	if is_instance_valid(node): node.queue_free()
	node = null
	if who=="root" and part!="": saga.lamp_goal = 1.0
	who = ""
	part = ""

func away():
	step("leave")
	if who=="root": saga.lamp_goal = 1.0
	node.want = 1.0
	node.pace = 1.5
	node.bowing = 1.0
	node.hold("rest")
	aim = lens()
	game.sound.cue("open",1.05,-12)

func tick(dt):
	glow = maxf(0,glow-dt*1.4)
	if dark() or slowing(): amber = slowing()
	gloom = move_toward(gloom,float(dark() or slowing()),dt*2.2)
	if game.mode!="play": return
	greet()
	if part=="":
		if not waiting.is_empty() and saga.arena and not game.battle.enemies.is_empty():
			waiting[0][1] -= dt
			if waiting[0][1]<=0: come(waiting.pop_front()[0],true)
		return
	if not is_instance_valid(node) or saga.arena==null and part!="leave":
		# The last foe went down while somebody was still busy.
		if not is_instance_valid(node): return dismiss()
		if here("gale"): deliver()
		else: away()
	since += dt
	age += dt
	pace = Vector3.ZERO
	match part:
		"arrive": if since>=OPEN: begin()
		"act":
			call(who,dt)
			if part=="act" and since>=STAY[who]: finish()
		"leave": if node.gone>=.99: return dismiss()
	if is_instance_valid(node):
		if aim.length()>.1: node.rotation.y = lerp_angle(node.rotation.y,atan2(aim.x,aim.z),1-exp(-dt*16))
		thin(dt)
		node.tick(dt,pace)

# Whoever ends up between you and the lens is mostly holes.
func thin(dt):
	if part=="leave": return
	var gap = Map.flat(node.position-game.player.position)
	node.want = .62 if gap.dot(lens())>.1 and absf(gap.dot(across()))<1.9 and gap.length()<7 else 0.0

func walk(to,speed,dt):
	var gap = Map.flat(floored(to)-node.position)
	var moved = gap.limit_length(speed*dt)
	node.position += moved
	pace = moved/maxf(.0001,dt)
	return gap.length()

func begin():
	step("act")
	var p = node.position
	game.flair.wave(p,TINT[who],4.2,.4)
	match who:
		"ember": node.hold("guard")
		"tide":
			node.hold("aloft")
			game.sound.cue("shift",.7,-7)
			game.flair.add(game.flair.DIAL,p+Vector3.UP*.08,TINT.tide,3.4,1.1,Vector3.ZERO,2.6,0)
		"gale":
			node.hold("lance")
			game.sound.cue("rise",.8,-6)
		"root":
			node.hold("carry")
			saga.lamp_goal = .30
			game.sound.cue("shift",.55,-5)
			for foe in game.battle.enemies: lose(foe)
		"fifth":
			game.sound.cue("warn",1.5,-9)

func finish():
	match who:
		"ember": lunge()
		"tide":
			# Everything that was being held back lets go at once.
			game.flair.wave(node.position,TINT.tide,7.0,.45)
			game.sound.cue("answer",.9,-9)
			for foe in near(node.position,6.5): shake(foe,.7)
			away()
		_: away()

# Between you and whoever is about to try something.
func ember(dt):
	if touched.has("lunge"):
		var foe = instance_from_id(touched.lunge) if touched.lunge else null
		var to = foe.position-aim*.6 if is_instance_valid(foe) else node.position+aim*4
		var left = walk(to,24,dt)
		node.stroke(4,minf(1.0,.5+since*1.5))
		if since>.34 or left<.5+(foe.radius if is_instance_valid(foe) else 0.0): thrust(foe)
		return
	var threat = null
	for foe in game.battle.enemies:
		if saga.turns.speaking(foe) and (threat==null or foe.position.distance_squared_to(game.player.position)<threat.position.distance_squared_to(game.player.position)): threat = foe
	if threat==null: threat = mark()
	if threat: aim = Map.flat(threat.position-game.player.position).normalized()
	walk(game.player.position+aim*1.35+across()*flank*(1.15-.5*absf(aim.dot(across()))),15,dt)

# Called before a blow is allowed to land. True means that it did not.
func shields(from,source):
	if not here("ember") or blows<=0 or touched.has("lunge"): return false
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
	game.flair.add(game.flair.STAR,p,"fff0d8",1.3,.24,Vector3.ZERO,1.3,0)
	game.flair.add(game.flair.BURST,p,TINT.ember,1.6,.24,Vector3.ZERO,1.5,0)
	game.flair.add(game.flair.RING,p,TINT.ember,.5,.34,Vector3.ZERO,4.4,0)
	game.flair.sparks(p,way,18,"ffd0a0",12,1.1)
	game.flair.flash(p,TINT.ember,4,.2)
	game.battle.numbers.append({"pos":p+Vector3.UP*1.2,"text":"Parry","life":.8,"strong":true})
	if is_instance_valid(source) and source.hp>0:
		if source.has_method("parried"): source.parried()
		if source.is_husk(): source.interrupt(true)
		elif source.guardian: source.guardian.interrupt(source.weak,true)
		if Map.flat(source.position-game.player.position).length()>3.2:
			game.battle.bolt(p,Map.flat(source.position-node.position).normalized(),2,false,0.0,source)
			game.battle.shots.back().power = 1.8
	if blows==0: since = maxf(since,STAY.ember-.55)
	return true

func lunge():
	var foe = mark()
	if foe==null: return away()
	step("act")
	touched["lunge"] = foe.get_instance_id()
	aim = Map.flat(foe.position-node.position).normalized()
	node.stroke(4,.5)
	game.sound.cue("swing_wind",.8,-5)
	game.flair.echo(TINT.ember,.5,.3)

func thrust(foe):
	var p = node.position+Vector3.UP*1.2+aim*.8
	game.flair.slit(p,aim,"fff0d8",2.6,.2)
	game.flair.slit(p,aim.cross(Vector3.UP)+Vector3.UP*.7,TINT.ember,1.8,.2)
	if is_instance_valid(foe):
		hurt(foe,.42,.07,2,aim)
		shake(foe,1.0)
	game.sound.cue("heavy",1.15,-6)
	game.hit_pause = maxf(game.hit_pause,.06)
	node.stroke(4,1.3)
	away()

func tide(dt):
	var hero = game.player.position
	walk(beside(2.7,1.1),4.5,dt)
	aim = heading()
	beat -= dt
	if beat>0: return
	beat = .52
	game.sound.cue("tinkle",.5+.06*int(since/.52),-19)
	game.flair.add(game.flair.DIAL,hero+Vector3.UP*.07,TINT.tide,2.5,.62,Vector3.ZERO,1.35,0,0,1,.55)
	for foe in game.battle.enemies: if foe.hp>0: game.flair.add(game.flair.CLOCK,foe.position+Vector3.UP*(2.1+foe.radius),TINT.tide,.42,.6,Vector3.UP*.4,1.1,1.0)

# Straight through, straight back, and the way of going stays with you.
func gale(dt):
	if legs>=2:
		aim = Map.flat(game.player.position-node.position).normalized()
		node.hold("carry")
		if walk(beside(1.7,.7),9,dt)<.6 or since>2.6: deliver()
		return
	if goal==Vector3.ZERO or beat==0:
		beat = 1.0
		aim = Map.flat((mark().position if mark() else game.player.position+aim)-node.position).normalized()
		goal = floored(node.position+aim*(13.0 if legs==0 else 11.0))
		# Behind you, not between you and the lens.
		var near_side = Map.flat(goal-game.player.position).dot(lens())+1.2
		if near_side>0:
			goal = floored(goal-lens()*near_side)
			aim = Map.flat(goal-node.position).normalized()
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
	flank = 1.0 if Map.flat(node.position-game.player.position).dot(across())>=0 else -1.0

func deliver():
	game.battle.surge = minf(1,game.battle.surge+.5)
	var hero = game.player.position
	var gift_ = "+ Nova"
	if game.health<=1:
		game.heal()
		gift_ = "+ 1 flame"
	game.battle.numbers.append({"pos":hero+Vector3.UP*2.9,"text":gift_,"life":1.2,"strong":true})
	game.burst(hero+Vector3.UP,"ffe2a4",22,3)
	game.flair.add(game.flair.RING,hero+Vector3.UP,TINT.gale,.5,.4,Vector3.ZERO,3.8,0)
	game.sound.cue("back",1.0,-8)
	away()

# The first thing you do in the dark, nobody sees coming.
func root(dt):
	walk(beside(2.3,1.5),5,dt)
	aim = heading()
	beat -= dt
	if beat>0: return
	beat = 1.3
	for foe in game.battle.enemies: if foe.hp>0 and foe.dazed<=0: game.battle.numbers.append({"pos":foe.position+Vector3.UP*2.6,"text":"?","life":.8,"strong":false})
	game.flair.add(game.flair.STAIN,game.player.position+Vector3.UP*.04,"1d2c1a",3.4,1.5,Vector3.ZERO,1.1,0,0,1,.5)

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
	game.flair.add(game.flair.BURST,foe.position+Vector3.UP*1.2,TINT.root,1.6,.26,Vector3.ZERO,1.4,0)
	return 1.6 if foe.guardian else 2.2

# It does not fight anybody. It takes out the part where they were going to.
func fifth(_dt):
	aim = heading()
	if since<.55 or touched.has("cut"): return
	touched["cut"] = true
	var at = saga.arena.center
	var side = aim.cross(Vector3.UP)
	for k in [-1,1]: game.flair.add(game.flair.CUT,game.player.position+aim*4+Vector3.UP*1.3,"fff0d2",1.5,.4,(side+Vector3.UP*.22*k).normalized()*1.4,1.1,1.0,0,7.0)
	game.flair.wave(at,TINT.fifth,saga.arena.radius,.5)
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
		game.battle.numbers.append({"pos":foe.position+Vector3.UP*2.7,"text":"Not any more","life":1.0,"strong":true})
		if foe.guardian:
			if foe.guardian.scored and not foe.guardian.watching and foe.state!="winded": foe.guardian.tire()
			else: foe.guardian.interrupt(foe.weak,true)
		else:
			foe.interrupt(true)
			foe.stun = maxf(foe.stun,2.4)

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

# At the very top they come without being rung for.
func verse(i):
	if saga.level!=saga.LAST or saga.outing or i>=LAST_CALL.size() or LAST_CALL[i]=="": return
	waiting.append([LAST_CALL[i],1.2])

func last_light(boss):
	if saga.level!=saga.LAST or saga.outing or dusked or boss.hp>boss.maximum*.13: return
	dusked = true
	waiting.append(["root",.1])

# Said once, the first time you can walk about after passing a corner.
func greet():
	if saga.outing or saga.arena: return
	var fresh = ORDER.filter(func(q): return knows(q) and not "bell:"+q in saga.bonds)
	if fresh.is_empty(): return
	for q in fresh: saga.bonds.append("bell:"+q)
	# Whoever is new comes first. The pause menu brings an old favourite back.
	chosen = fresh.back()
	charge = maxf(charge,.6)
	if game.mode=="play": game.shout(NAMES[fresh.back()]+"    •    You left somebody behind there. Ring, and they will come",5.0)
	saga.save()
