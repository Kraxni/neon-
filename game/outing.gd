extends RefCounted
## Going back into an hour that has already been put right: against the clock,
## for a wager, through all seven champions, for an encore from one of them, or
## through a whole night of rounds. While an outing is on, the story on disk
## stays in the Waiting Room and no seconds are earned, so leaving at any moment
## costs nothing. The terms are in wagers.gd and small_hours.gd.
const Map = preload("res://game/chart.gd")
const Book = preload("res://game/wagers.gd")
const Spirit = preload("res://game/spirit.gd")
const Night = preload("res://game/small_hours.gd")
const TENTH = .1
const BONUS = 8.0
const LOST = 5.0
const REST = 2
const NAMES = ["","Bronze","Silver","Gold"]
var saga
var game
var kind = ""
var hour = 0
var card = {}
var time = 0.0
# The clock without its bonuses. The other runner lives by this one.
var raw = 0.0
var hurts = 0
var over = false
var won = false
var pause = 0.0
var next = Callable()
var grief = 0.0
var target = null
# What the last blow was made of, for the wagers that care.
var blow = ""
var deaf = 0.0
# How long a parry or a perfect dodge still speaks for you.
var answer = 0.0
var burnt = 0.0
var turned = 0.0
var beaten = 0
# Splits: this run's, and the gap to the best at the last lantern.
var splits = {}
var gap = null
var gap_time = 0.0
var trail = PackedVector3Array()
var rival = PackedVector3Array()
var ghost = null
var ghost_paint
# The long night: its twelve rounds, the favours kept so far, the three on
# offer, and how many blows until one lands twice.
var night = []
var gifts = {}
var hand = []
var blows = 0
var dice = RandomNumberGenerator.new()
# What the closing page has to say.
var medal = 0
var record = false
var before = null
var prize = 0
var fresh = []

static func open(controller,what,at,wager={}):
	var o = new()
	o.saga = controller
	o.game = controller.game
	o.kind = what
	o.hour = at
	o.card = wager
	o.start()
	return o

func start():
	saga.outing = self
	if kind=="night":
		dice.randomize()
		if card.has("seed"): dice.seed = card.seed
		night = Night.plan(saga.done,saga.arms,dice)
		hour = night[0].hour
		before = saga.night if saga.night.get("count",0)>0 else null
	if kind=="encore": before = saga.encores.get(str(hour))
	saga.enter(hour)
	game.health = saga.max_hearts()
	match card.get("kind",""):
		"ride","deck": target.board()
	if card.has("only"): game.attune(card.only,false)
	if kind=="trial":
		var saved = shelf().get(key())
		if saved is PackedVector3Array:
			rival = saved
			ghost = apparition()
		before = saga.trials.get(str(hour))
	if kind=="rush": before = saga.rush if saga.rush.get("time",0.0)>0 else null
	game.shout(Night.HOURS[0] if kind=="night" else title(),3.0)

func again():
	open(saga,kind,0 if kind in ["rush","night"] else hour,card)

func title():
	return {"trial":"Against the clock","rush":Book.ROUND.name,"night":Night.NIGHT.name}.get(kind,Book.ENCORES[hour].name if kind=="encore" else card.get("name",""))

func terms():
	if kind=="trial": return "Reach the champion’s ring. Every second you pick up takes a tenth off, and every golden clock takes eight"
	if kind=="night": return Night.NIGHT.rule
	if kind=="encore": return "A longer piece, a little faster, and nobody to help. Lose no heart at all for gold"
	return Book.ROUND.rule if kind=="rush" else card.rule

# Alone in a champion's ring from the first step.
func duelling(): return kind in ["rush","encore"] or kind=="night" and round_now().champion

func round_now(): return night[mini(beaten,Night.ROUNDS-1)]

# --- How the hour is laid out for it ----------------------------------------

func champion(): return {0:"duel1",1:"overwinder",2:"hushkeeper",3:"rushhour",4:"evening",5:"unfiled",6:"almanac"}[hour]

func aim():
	if duelling(): return champion()
	return round_now().at if kind=="night" else card.get("at","")

# Flags that count as set, so nobody has to do the same puzzle twice.
func given(flag):
	if flag in ["torn","back","tried"]: return false
	if flag.begins_with("seen:") or flag.begins_with("arm") or flag in ["held","done"]: return true
	if kind=="trial": return flag==champion() or flag in Book.PUZZLES[hour]
	return flag!=aim() and not flag.ends_with("_ashore")

# Called while the hour is being built, before its pieces are sealed.
func dress(world):
	for item in world.props:
		if item.kind in ["gap","finish"] or item.kind=="mount" and kind!="trial" and item.get("id","")!=aim():
			item.on = false
			if item.node: item.node.hide()
	world.goals = world.goals.filter(func(q): return q.flag!="done")
	for a in world.arenas:
		if a.id!=aim(): continue
		target = a
		if card.has("waves"): a.waves = card.waves
		if kind=="night" and not duelling(): a.waves = round_now().waves
	for r in world.voyages+world.runs:
		if r.id==aim(): target = r
	for item in world.props:
		if item.kind=="mount" and item.id==aim(): target = item.ride
	if kind=="trial":
		var ring = world.arenas.filter(func(a): return a.id==champion())[0]
		goal(world,ring.center-world.O,"The champion’s ring is the finish")
	elif card.get("kind")=="gap":
		var far = world.secret.filter(func(r): return r.has("plat")).back().plat
		goal(world,far.p-world.O+Vector3(0,0,-1.0),"Reach the far end")
	elif card.get("kind")=="ring" or kind in ["rush","encore","night"]:
		world.goal("goal",target.center.x-world.O.x,target.center.y+1,target.center.z,"","")

func goal(world,p,text):
	world.finish(p.x,p.y,p.z)
	world.goal("goal",p.x,p.y+2,p.z,text,"")

# In place of a letter: a detour that is worth its while, if you are quick.
func pocket_watch(world,p):
	if kind!="trial": return
	var kit = game.kit
	var node = kit.node(world,p)
	kit.part(node,"disc",Vector3.ZERO,Vector3(1.05,.2,1.05),"ffc24e",0,Vector3(PI/2,0,0))
	for s in [-1,1]:
		kit.part(node,"disc",Vector3(0,0,.075*s),Vector3(.84,.1,.84),"fff6dc",1,Vector3(PI/2,0,0))
		kit.part(node,"box",Vector3(0,.15,.14*s),Vector3(.075,.32,.03),"3b2348",0)
		kit.part(node,"box",Vector3(.1*s,0,.14*s),Vector3(.24,.075,.03),"3b2348",0)
	kit.part(node,"hoop",Vector3(0,.68,0),Vector3(.4,.4,.4),"ffc24e",0,Vector3(PI/2,0,0))
	game.effects.halo(node,Vector3.ZERO,2.8,"ffd98a")
	world.prop("watch",p,{"node":node})

func wound(item):
	item.on = false
	item.node.queue_free()
	time = maxf(0,time-BONUS)
	game.shout("Eight seconds back",1.6)
	game.sound.flourish("gift",hour)
	game.burst(item.p,"ffd98a",34,4)

func spawn():
	var w = saga.world
	match "ring" if kind in ["rush","encore","night"] else card.get("kind",""):
		"ring": return target.center+Vector3(0,0,target.radius-2.3)
		"gap":
			for item in w.props:
				if item.kind=="gap" and item.way=="in": return item.to
		"ride","deck":
			for item in w.props:
				if item.kind=="mount" and item.id==aim(): return w.nearest(w.footing(item.p,item.p.y+.4),item.p,.6)
		"chase": return target.posts[0].p
	return null

# --- The terms ----------------------------------------------------------------

func heft(): return card.get("heft",1.0)
func haste():
	if kind=="encore": return Book.HURRY
	if kind=="night": return (1.0+.03*(beaten/3))*pow(.92,gift("air"))
	return card.get("haste",1.0)
# How long somebody stands up to it: longer in an encore, longer as a night wears on.
func stamina(foe):
	if kind=="encore": return Book.ENCORES[hour].hp/float(foe.maximum) if foe.guardian else 1.0
	if kind!="night": return 1.0
	if foe.guardian: return Night.STAMINA[int(beaten>6)]/float(foe.maximum)
	return 1.0+.09*beaten
func hearts(full):
	if kind=="night": return clampi(full+gift("heart")-gift("bargain"),1,10)
	return card.get("hearts",full)

func gift(id): return gifts.get(id,0)

# How many of a ring's waves are left standing: a runner only meets the last.
func first_wave(a): return a.waves.size()-1 if kind=="trial" else 0

func locked(el): return card.has("only") and el!=card.only or card.has("turn") and not turning

func struck(source):
	blow = source
	if source=="steel" and gift("echo"): blows += 1

# What the favours of the night make of a blow.
func swell(damage,foe):
	var steel = blow in ["steel","plunge"]
	var k = 1.0+.35*gift("bargain")
	k += .15*gift("edge") if steel else .30*gift("voice")
	if gift("match") and game.health<=2: k += .5
	if gift("stone") and blow=="plunge": k *= 2.0
	var said = ""
	if gift("first") and not foe.has_meta("met"):
		foe.set_meta("met",true)
		k *= 3.0
		said = "First light"
	elif blow=="steel" and gift("echo") and blows%5==0:
		k *= 2.0
		said = "Said twice"
	if said!="": game.battle.numbers.append({"pos":foe.position+Vector3.UP*2.7,"text":said,"life":.7,"strong":true})
	return maxi(1,roundi(damage*k))

# A clean answer to a blow, passed on to everybody standing too close.
func retort():
	var n = gift("manners")
	if n==0: return
	var p = game.player.position
	blow = "riposte"
	game.flair.wave(p,"c8ffd8",5.2,.4)
	for foe in game.battle.enemies.duplicate():
		if not is_instance_valid(foe) or foe.hp<=0 or foe.away(): continue
		var gap = Map.flat(foe.position-p)
		if gap.length()>5.0+foe.radius: continue
		if foe.has_method("jolt"): foe.jolt(gap.normalized(),1.0)
		foe.take_hit(26*n,game.element,gap.normalized())

# The spare candle: out, and then not quite.
func relight():
	if gift("candle")==0: return false
	gifts.candle -= 1
	game.health = mini(2,saga.max_hearts())
	game.invincible = 2.4
	game.battle.numbers.append({"pos":game.player.position+Vector3.UP*3,"text":"Not yet","life":1.3,"strong":true})
	for i in 3: game.flair.wave(game.player.position,["ffe2a0","ffb86a","fff4d8"][i],4.0+2.6*i,.4+.12*i)
	game.burst(game.player.position+Vector3.UP,"ffd98a",30,4)
	game.sound.cue("back",.8,-4)
	for foe in game.battle.enemies:
		if foe.hp>0 and foe.is_husk():
			foe.push(Map.flat(foe.position-game.player.position).normalized()*2.0)
			foe.interrupt()
	return true

# A blow that is not part of the wager does nothing, and says so.
func weigh(damage,foe):
	if kind=="night": return swell(damage,foe)
	if not card.has("by"): return damage
	var fair = false
	match card.by:
		"plunge","blast": fair = blow==card.by
		"cast": fair = not blow in ["steel","plunge"]
		"riposte": fair = answer>0 or blow=="riposte"
	if fair: return roundi(damage*1.6) if card.by=="riposte" else damage
	if deaf<=0:
		deaf = .8
		game.battle.numbers.append({"pos":foe.position+Vector3.UP*2.3,"text":"Doesn’t count","life":.7,"strong":false})
	return 0

func on_kill(_foe):
	if card.has("candle") and not over: game.heal()

var turning = false
func roulette():
	var choices = saga.arms.filter(func(el): return el!=game.element)
	if choices.is_empty(): return
	turning = true
	game.attune(choices.pick_random())
	game.blade.arm()
	turning = false

# Knocks, stumbles and gathered seconds of whatever is being ridden or fled.
func knocks(): return target.hits if card.has("knocks") and target else 0
func gathered(): return target.got if card.has("gather") else 0
func wanted(): return ceili(target.total*card.gather) if card.has("gather") else 0
func fallen(): return saga.level_falls

func broken():
	if card.has("hurts") and hurts>card.hurts: return true
	if card.has("knocks") and knocks()>card.knocks: return true
	if card.has("falls") and fallen()>card.falls: return true
	return card.has("limit") and time>=card.limit

# --- Every tick -----------------------------------------------------------------

# True when the scene has changed under the caller's feet.
func tick(dt):
	deaf = maxf(0,deaf-dt)
	gap_time = maxf(0,gap_time-dt)
	if over:
		game.invincible = maxf(game.invincible,.5)
		pause -= dt
		if pause>0: return false
		next.call()
		return true
	raw += dt
	time += dt
	answer = 1.5 if game.battle.counter>0 else maxf(0,answer-dt)
	if kind=="trial": shadow(dt)
	if card.has("candle"):
		burnt += dt
		if burnt>=card.candle:
			burnt = 0
			game.health -= 1
			game.spirit.hurt = .2
			game.sound.cue("fire",.7,-3)
			game.burst(game.player.position+Vector3.UP*1.4,"ff9a4a",14,2)
			if game.health<=0: return settle(false,.7)
	if card.has("turn"):
		turned += dt
		if turned>=card.turn:
			turned = 0
			roulette()
	if broken(): return settle(false,.7)
	if card.get("kind") in ["ride","chase"] and saga.flags.has(card.at):
		return settle(gathered()>=wanted(),1.4)
	return false

func settle(good,wait):
	if over: return false
	over = true
	won = good
	pause = wait
	next = show
	if good:
		game.sound.flourish("triumph",hour)
		game.spirit.acting.rejoice()
	else: game.sound.cue("fall",1.0,-4)
	return false

func arrive():
	if not over: settle(true,.7)

func cleared(a):
	if kind=="trial" or over: return
	if kind in ["wager","encore"]:
		settle(true,1.4 if kind=="wager" else 2.6)
		return
	if kind=="night": return dawn(a)
	beaten += 1
	if beaten>=saga.LETTERS/4:
		settle(true,2.6)
		return
	# The next champion's hour, with whatever hearts are left.
	over = true
	pause = 2.6
	next = move_on

# One round of the night is over. A heart back at each quarter of the clock.
func dawn(a):
	if beaten%3==2: game.heal()
	if gift("bell") and beaten%2==1: game.heal()
	if beaten+1>=Night.ROUNDS:
		beaten += 1
		settle(true,2.6)
		return
	over = true
	pause = 2.4 if a.boss else 1.3
	next = offer

func offer():
	hand = Night.deal(gifts,dice)
	if hand.is_empty(): return keep_favour(-1)
	game.battle.cancel_charge()
	game.mode = "favour"
	game.slot = 1
	game.sound.cue("open",1.1,-9)

func keep_favour(i):
	game.mode = "play"
	if i>=0 and i<hand.size():
		var id = hand[i]
		gifts[id] = gift(id)+1
		if id=="heart": game.health += 1
		game.shout(Night.favour(id).name,1.6)
		game.sound.flourish("gift",hour)
		game.burst(game.player.position+Vector3.UP*1.2,Night.TINTS[id],26,3)
	game.health = mini(game.health,saga.max_hearts())
	hand = []
	over = false
	beaten += 1
	var round_ = night[beaten]
	if round_.hour!=hour or round_.champion:
		var left = game.health
		hour = round_.hour
		saga.enter(hour)
		game.health = mini(saga.max_hearts(),left)
	else:
		# The same floor again, with somebody else on it.
		target.waves = round_.waves
		saga.flags.erase(target.id)
		saga.place_hero(target.center+Vector3(0,0,target.radius-2.3))
	game.shout(Night.HOURS[beaten],2.2)

func move_on():
	var left = game.health
	over = false
	hour += 1
	saga.enter(hour)
	game.health = mini(saga.max_hearts(),left+REST)
	saga.bark_rest = 0
	saga.bark("wick",Book.NEXT[hour-1],3.4)

# Down. A runner gets up again and the clock does not wait; a wager is lost.
func mourn(dt):
	grief += dt
	if grief<1.1: return
	grief = 0
	if kind=="trial":
		time += LOST
		raw += LOST
		for i in int(LOST/TENTH): trail.append(trail[-1] if trail.size() else Vector3.ZERO)
		game.mode = "play"
		saga.respawn()
		game.shout("Five seconds lost. Go!",1.8)
		return
	won = false
	show()

# --- The clock --------------------------------------------------------------------

func pocket(amount,p):
	game.sound.cue("seed",randf_range(1.35,1.55),-14)
	game.battle.pulse(p,"8ef6ff",1.3)
	if kind=="trial" and not over: time = maxf(0,time-amount*TENTH)

func split(id):
	if kind!="trial": return
	splits[id] = time
	if before and before.get("splits",{}).has(id):
		gap = time-before.splits[id]
		gap_time = 4.0

static func rating(at,seconds):
	return Book.TIMES[at].filter(func(t): return seconds<=t).size()

# --- The other runner -----------------------------------------------------------------

func key(): return "%d/%d"%[saga.volume,hour]

func path(): return game.save_path.get_basename()+"_runs.dat"

func shelf():
	if not FileAccess.file_exists(path()): return {}
	var file = FileAccess.open(path(),FileAccess.READ)
	var all = file.get_var() if file and file.get_length()>4 else {}
	return all if all is Dictionary else {}

func keep():
	var all = shelf()
	all[key()] = trail
	var file = FileAccess.open(path(),FileAccess.WRITE)
	if file: file.store_var(all)

func apparition():
	var g = Spirit.new()
	saga.world.add_child(g)
	g.build(game.kit)
	ghost_paint = ShaderMaterial.new()
	ghost_paint.shader = preload("res://art/ghost.gdshader")
	ghost_paint.set_shader_parameter("tint",Color("2f8dff"))
	for part in g.find_children("*","GeometryInstance3D",true,false):
		if part!=g.skin: part.layers = 0
	for i in g.skin.mesh.get_surface_count(): g.skin.set_surface_override_material(i,ghost_paint)
	g.skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return g

func shadow(dt):
	var here = game.player.position+Vector3.UP*game.spirit.position.y-saga.world.O
	while trail.size()<raw/TENTH: trail.append(here)
	if ghost==null: return
	var u = raw/TENTH
	var i = int(u)
	ghost.visible = i+1<rival.size()
	if not ghost.visible: return
	var p = rival[i].lerp(rival[i+1],u-i)
	# A long jump between two marks is a fall or a tube, not a stride.
	if rival[i].distance_to(rival[i+1])>6: p = rival[i+1]
	var step = (p+saga.world.O-ghost.position)/dt
	ghost.position = p+saga.world.O
	var way = Map.flat(step)
	if way.length()>1: ghost.facing = way.normalized()
	ghost.rotation.y = lerp_angle(ghost.rotation.y,atan2(ghost.facing.x,ghost.facing.z),1-exp(-dt*14))
	var floor_ = saga.world.footing(ghost.position,ghost.position.y+.1)
	var air = ghost.position.y-floor_.p.y if floor_ else 1.2
	ghost.animate(dt,way.limit_length(8.5),clampf(air,0,2.4) if air>.12 else 0.0,0.0)
	# Out of the way when the two of you are in the same place.
	ghost_paint.set_shader_parameter("strength",2.0*smoothstep(.7,2.6,here.distance_to(p)))

# --- Afterwards -----------------------------------------------------------------------

func show():
	over = true
	var had = wardrobe(saga)
	prize = 0
	match kind:
		"trial":
			medal = rating(hour,time)
			var old = rating(hour,before.time) if before else 0
			record = before==null or time<before.time
			if record:
				saga.trials[str(hour)] = {"time":time,"splits":splits}
				keep()
			for i in range(old,medal): prize += [15,20,30][i]
		"wager":
			record = won and not card.id in saga.dares
			if record:
				saga.dares.append(card.id)
				prize = 25
		"rush":
			record = won and (before==null or time<before.time)
			if won and before==null: prize = 100
			saga.rush.count = maxi(beaten,saga.rush.get("count",0))
			if record: saga.rush.time = time
		"encore":
			medal = grade(hurts) if won else 0
			var old = grade(before.hurts) if before else 0
			record = won and (before==null or hurts<before.hurts or hurts==before.hurts and time<before.time)
			if record: saga.encores[str(hour)] = {"hurts":hurts,"time":time}
			for i in range(old,medal): prize += [15,20,30][i]
		"night":
			var deepest = before.count if before else 0
			record = beaten>deepest or won and (not before.has("time") or time<before.time)
			prize = 6*maxi(0,beaten-deepest)
			if won and not saga.night.has("time"): prize += 60
			saga.night.count = maxi(beaten,deepest)
			if won and record: saga.night.time = time
	saga.wallet += prize
	fresh = wardrobe(saga).filter(func(i): return not i in had)
	game.battle.clear()
	saga.bark_time = 0
	game.sound.speech.hush()
	game.mode = "result"
	game.slot = 0
	saga.save()
	saga.page.shown = ""

# An encore is marked by the hearts it cost.
static func grade(lost): return 3 if lost==0 else (2 if lost<=2 else 1)

func speaker(): return {"trial":"wick","rush":Book.ROUND.who,"night":Night.NIGHT.who}.get(kind,Book.ENCORES[hour].who if kind=="encore" else card.get("who","wick"))

func verdict():
	if kind=="night": return Night.NIGHT.win if won else Night.NIGHT.lose
	if kind=="encore": return Book.ENCORES[hour].win if won else Book.ENCORES[hour].lose
	if kind=="rush": return Book.ROUND.win if won else Book.ROUND.lose
	if kind=="wager": return card.win if won else card.lose
	if before and not record: return "The other you won that one! The see-through one! I was cheering for BOTH of you!"
	return ["We got there! That’s the main thing! The clock says it ISN’T, but it would.",
		"BRONZE! That’s nearly gold if you squint! I’m squinting!","SILVER! I could see my FACE in it! It’s a GREAT face!",
		"GOLD! We went so fast my glow only just caught up!"][medal]

# --- Marks and coats ------------------------------------------------------------------

# How many of an hour's four marks are in: a medal, and the three wagers.
static func marks(controller,at):
	var n = Book.of(at).filter(func(q): return q.id in controller.dares).size()
	return n+int(controller.trials.has(str(at)) and rating(at,controller.trials[str(at)].time)>0)

static func wardrobe(controller):
	var list = [0]
	for h in 7:
		if marks(controller,h)>=3: list.append(h+1)
	if controller.rush.get("time",0.0)>0: list.append(8)
	if range(7).all(func(h): return marks(controller,h)==4) and 8 in list: list.append(9)
	if range(7).all(func(h): return controller.encores.has(str(h)) and controller.encores[str(h)].hurts==0): list.append(10)
	if controller.night.has("time"): list.append(11)
	return list

static func condition(i):
	if i==0: return "Yours from the start"
	if i<8: return "Three of the four marks in hour %d"%i
	return ["Beat all seven champions in one go","Every mark in every hour, and all seven champions","Gold for all seven encores","Get through the Small Hours until morning"][i-8]

static func wear(controller):
	var tint = Book.COATS[controller.coat if controller.coat in wardrobe(controller) else 0].tint
	controller.game.spirit.robe(tint)
