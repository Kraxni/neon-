extends Node3D
## The Missing Tuesday. Runs beside the classic journey with its own save
## section. The world owns geometry; this owns rules, scenes and progress.
const Tongue = preload("res://game/tongue.gd")
const Map = preload("res://game/chart.gd")
const Script_ = preload("res://game/saga_script.gd")
const World = preload("res://game/saga_world.gd")
const Levels = preload("res://game/saga_levels.gd")
const Keeper = preload("res://game/keeper.gd")
const Foe = preload("res://game/foe.gd")
const Resident = preload("res://game/resident.gd")
const Fuse = preload("res://game/fuse.gd")
const Guardian = preload("res://game/guardian.gd")
const FUSEWICK = 6
const HUB = -1
const LAST = 6
const LETTERS = 28
# Every hour's champion: stamina, one phrase of attacks per phase, and company
# that arrives between phases as [x, z, kind, element]. A phrase is always
# played in this order, and always ends out of breath. The last move of all of
# them is the champion's own, so it is also the sign that the opening is near.
const BOSSES = {
	"Dame Nettle":{"hp":2300,"pages":[[Guardian.FAN,Guardian.RUSH],[Guardian.PULSE,Guardian.FAN,Guardian.RUSH]],"company":[[-5,3,7,2],[5,3,7,2]]},
	"The Overwinder":{"hp":5200,"pages":[[Guardian.RAIN,Guardian.RUSH],[Guardian.HANDS,Guardian.RAIN,Guardian.RUSH],[Guardian.CROSS,Guardian.HANDS,Guardian.PULSE,Guardian.RUSH]],"company":[[-5,3,6,0],[5,3,6,0],[0,6,7,0]]},
	"The Hushkeeper":{"hp":6200,"pages":[[Guardian.FAN,Guardian.BOOK],[Guardian.STAFF,Guardian.FAN,Guardian.BOOK],[Guardian.WHEEL,Guardian.DOUBLE,Guardian.FAN,Guardian.BOOK]],"company":[[-6,0,1,3],[6,0,10,3]]},
	"Old Rush Hour":{"hp":5000,"pages":[[Guardian.PULSE,Guardian.TRAFFIC],[Guardian.TRAFFIC,Guardian.DOUBLE,Guardian.RUSH],[Guardian.STAFF,Guardian.TRAFFIC,Guardian.PULSE,Guardian.RUSH]],"company":[[-6,2,5,2],[6,2,6,2],[0,6,7,2]]},
	"The Evening":{"hp":3600,"pages":[],"company":[]},
	"The Unfiled":{"hp":5300,"pages":[[Guardian.PULSE,Guardian.SQUARES],[Guardian.FAN,Guardian.SQUARES,Guardian.RUSH],[Guardian.DOUBLE,Guardian.WHEEL,Guardian.SQUARES,Guardian.RUSH]],"company":[[-6,1,7,1],[6,1,7,0],[0,6,5,2]]},
	"Miss Almanac":{"hp":6600,"pages":[[Guardian.FAN,Guardian.CUT],[Guardian.RAIN,Guardian.PULSE,Guardian.CUT],[Guardian.STAFF,Guardian.VOLLEY,Guardian.CUT],[Guardian.WHEEL,Guardian.CUT,Guardian.DOUBLE,Guardian.CUT]],"company":[[-6,1,9,2],[6,1,5,3]]}}
const FALL_DEPTH = 8.5
var game
var kit
var cast = preload("res://game/saga_cast.gd").new()
var page = preload("res://game/saga_hud.gd").new()
var board = preload("res://game/notice_board.gd").new()
# The second player, while there is one.
var duo = preload("res://game/duo.gd").new()
var darkroom = preload("res://game/darkroom.gd").new()
var world = null
var active = false
var level = HUB
var wick

# Saved
var done = 0
var wallet = 0
var letters = 0
# A wind on the hero, for one tick at a time.
var draught = Vector3.ZERO
var falls = 0
var owned = []
# The rework each weapon wears, or -1.
var forms = [-1,-1,-1,-1]
var arms = [0]
var flags = {}
var checkpoint = ""
var best = {}
var queue_best = 0
# What people remember about you, and how Tuesday has ended so far.
var bonds = []
# Lost things: carried ones first, then the ones given back.
var keeps = []
var returned = []
var endings = []
# Best runs by hour, wagers won, the champions' round, and the coat on the hook.
var trials = {}
var dares = []
var rush = {}
var encores = {}
var night = {}
# Everybody who has been beaten, and how many times. See album.gd.
var tamed = {}
var coat = 0

# Chapter in progress
var earned = 0
var level_time = 0.0
var level_falls = 0
var arena = null
var wave = 0
var wave_delay = 0.0
# Whose move it is, and who is still waiting in the wings.
var turns = preload("res://game/turns.gd").new()
var foyer = preload("res://game/foyer.gd").new()
var company = preload("res://game/company.gd").new()
var understudies = []
var entrance = 0.0
var sheets = {}
var boss = null
var boss_phase = 0
var ring_trick = null
const Gaps = preload("res://game/gaps.gd")
const Outing = preload("res://game/outing.gd")
const Wagers = preload("res://game/wagers.gd")
# A run, a wager or the champions' round, while one is on.
var outing = null
var direction = preload("res://game/direction.gd").new()
var blocking = preload("res://game/blocking.gd").new()
var spills = preload("res://game/spill.gd").new()
# Times the hero has gone down in each ring. Friends notice.
var stumbles = {}
var farewells = []
var gravity_of = preload("res://game/gravitas.gd").new()
var base_glow = 1.0
var last_letter = -1
var letter_time = 0.0

# Footing
var stand = null
var rooted = true
var coyote = 0.0
var over_ground = true
var safe_plat = null
var safe_point = Vector3.ZERO
var flight = null
# The chase that is on, and the direction the keys mean while the lens is
# turned sideways for it. The old meaning returns once they are let go.
var pursuit = null
var latched = null
var unlatch = false

# Scenes
var lines = []
var line = 0
var playing = ""
var shown = 0.0
var after = Callable()
var bark_text = ""
var bark_who = "wick"
var bark_time = 0.0
# Letters a second.
var reveal = 48.0
var bark_rest = 0.0
var cutting = Callable()
var picture = ""
var notice = ""
var notice_time = 0.0
# Which of the three stories is open.
var volume = 0
var chosen = ""
var banter = []
var chills = 0
# Things said over the shoulder, waiting for their turn.
var asides = []
var bark_mood = ""
# Seconds before anybody may cheer again.
var chatter = 0.0
var asleep = false
var mid_line = false
var banter_wait = 0.0
var mood_music = ""

# Hold the minute: the world stops, you do not.
const HOLD = 2.8
const HOLD_REST = 9.0
var held = 0.0
var held_rest = 0.0
var cuts = []

func setup(world_game):
	game = world_game
	kit = game.kit
	cast.kit = kit
	cast.game = game
	page.setup(self)
	board.setup(self)
	add_child(duo)
	duo.setup(self)
	add_child(darkroom)
	darkroom.setup(self)
	direction.setup(self)
	blocking.setup(self)
	game.add_child(spills)
	spills.setup(game)
	turns.setup(self)
	company.setup(self)
	volume = clampi(game.config.get_value("prefs","story_book",0),0,2)
	foyer.setup(self)

# --- Save and session -----------------------------------------------------

func exists():
	return read("started",false)

# Three stories can be under way at once. The first keeps its old name on disk.
func section(n): return "story" if n==0 else "story%d"%(n+1)

# Whether any of the three has been opened.
func shelved(): return range(3).any(func(n): return game.config.get_value(section(n),"started",false))

func shelf():
	var list = []
	for n in 3:
		var hours = game.config.get_value(section(n),"done",0)
		list.append("Story %d"%(n+1)+("       %d of 7 hours lit"%hours if game.config.get_value(section(n),"started",false) else "       Empty page"))
	return list

func save():
	var c = game.config
	# Nothing that happens on an outing belongs to the story.
	var here = [HUB,[],"",0,0.0,0] if outing else [level,flags.keys(),checkpoint,earned,level_time,level_falls]
	for pair in [["started",true],["done",done],["wallet",wallet],["letters",letters],["falls",falls],["owned",owned],["arms",arms],["forms",forms],
		["level",here[0]],["flags",here[1]],["checkpoint",here[2]],["trials",trials],["dares",dares],["rush",rush],["encores",encores],["night",night],["tamed",tamed],["coat",coat],["best",best],["queue",queue_best],["bonds",bonds],["keeps",keeps],["returned",returned],["endings",endings],["company",[company.chosen,company.charge]],["earned",here[3]],["time",here[4]],["slips",here[5]]]:
		c.set_value(section(volume),pair[0],pair[1])
	game.save_failed = c.save(game.save_path)!=OK
	if not game.save_failed: game.last_save = 1.4

func read(key,fallback):
	return game.config.get_value(section(volume),key,fallback)

func begin(resume):
	var here = 0
	done = clampi(read("done",0),0,LAST+1) if resume else 0
	wallet = maxi(0,read("wallet",0)) if resume else 0
	letters = read("letters",0) if resume else 0
	falls = read("falls",0) if resume else 0
	owned = Array(read("owned",[])) if resume else []
	arms = Array(read("arms",[0])) if resume else [0]
	forms = Array(read("forms",[-1,-1,-1,-1])) if resume else [-1,-1,-1,-1]
	# Saves from before the weapons: an hour that is behind you left you its own.
	for i in range(1,4):
		if done>i and not i in arms: arms.append(i)
	best = read("best",{}) if resume else {}
	queue_best = read("queue",0) if resume else 0
	bonds = Array(read("bonds",[])) if resume else []
	keeps = Array(read("keeps",[])) if resume else []
	returned = Array(read("returned",[])) if resume else []
	endings = Array(read("endings",[])) if resume else []
	trials = read("trials",{}).duplicate(true) if resume else {}
	dares = Array(read("dares",[])) if resume else []
	rush = read("rush",{}).duplicate() if resume else {}
	encores = read("encores",{}).duplicate(true) if resume else {}
	night = read("night",{}).duplicate() if resume else {}
	tamed = read("tamed",{}).duplicate() if resume else {}
	coat = read("coat",0) if resume else 0
	var friend = Array(read("company",["",0.0])) if resume else ["",0.0]
	company.chosen = str(friend[0])
	company.charge = clampf(float(friend[1]),0,1)
	outing = null
	foyer.shut()
	if resume: here = clampi(read("level",HUB),HUB,mini(LAST,done))
	active = true
	enter(here,resume)

# Put every classic-journey system into a neutral state before a chapter.
func neutral():
	game.battle.clear()
	game.effects.reset()
	game.seeds = 0
	game.gifts = 0
	game.garden.reset(0)
	game.hollow.load_profile(false)
	game.loom.id = -1
	game.mastery.load_profile(game,false)
	game.guarding = false
	game.quiet = true
	game.opened = 0
	game.verse = 0
	game.target = null
	game.stage = 4
	game.sound.play_song(false)
	game.effects.last_band = -1.0

func enter(index,resume=false):
	bark_time = 0
	game.sound.speech.hush()
	picture = ""
	mood_music = ""
	held = 0
	held_rest = 0
	banter = []
	banter_wait = 0
	asides = []
	chills = 0
	asleep = false
	drop_cuts()
	blocking.clear()
	company.reset()
	level = index
	if index==LAST and not "hold" in bonds: bonds.append("hold")
	flags = {}
	checkpoint = ""
	earned = 0
	level_time = 0
	page.glance.was.clear()
	level_falls = 0
	if resume:
		for f in read("flags",[]): flags[f] = true
		checkpoint = read("checkpoint","")
		earned = read("earned",0)
		level_time = read("time",0.0)
		level_falls = read("slips",0)
	neutral()
	Outing.wear(self)
	dismount()
	if world: world.free()
	world = World.new()
	add_child(world)
	world.setup(self)
	Levels.new().build(world,index)
	if outing: outing.dress(world)
	world.seal()
	if wick==null:
		wick = cast.make("wick",self)
		wick.turn = false
		wick.scale = Vector3.ONE*.56
	wick.visible = wick_here()
	game.spirit.spark.hide()
	game.camera.obstacles = []
	game.chapter = power()
	game.mode = "play"
	game.slot = 0
	respawn()
	game.attune(power(),false)
	save()
	if outing: return
	var info = place()
	game.shout(info.name+"    •    "+info.sub,3.6)
	if index==HUB: welcome()

# Whatever people have been waiting to say since the last hour.
func welcome():
	var id = "hub%d"%done
	if done>LAST or id in bonds or not Script_.SCENES.has(id): return
	bonds.append(id)
	play(id)
	save()

# Between the fifth hour and the end there is nobody on your shoulder.
func wick_here():
	if level==HUB: return not done in [5,6]
	return not has("torn") if level<5 else has("back")

# How far she keeps from you: 2 is well ahead with her back turned, 1 is as far
# as your hands. Told, she takes a day to come round; found out, a little less.
func apart():
	if outing or done!=4 or not level in [HUB,4]: return 0
	# The row itself: she is still beside you until she says that she is not.
	if game.mode=="talk" and playing=="mid5":
		if "told" in bonds: return 2 if line<3 else 0
		return 0 if line<lines.size()-2 else 2
	if "told" in bonds: return 0 if has("seen:mid5") else 2
	if level==HUB or not has("seen:mid5") or has("seen:ending"): return 0
	return 1 if has("seen:say_dark4") else 2

func place():
	return Script_.CHAPTERS[level] if level>=0 else {"name":"The Waiting Room","sub":"Please take a ticket"}

func power():
	if outing: return arms.max()
	return Script_.CHAPTERS[level].power if level>=0 else mini(3,done)

func close():
	# Hand the scene back to the title screen.
	duo.leave()
	active = false
	outing = null
	game.spirit.robe()
	Map.arenas.clear()
	game.battle.clear()
	dismount()
	if world: world.free()
	world = null
	arena = null
	boss = null
	flight = null
	bark_time = 0
	game.sound.speech.hush()
	if wick: wick.hide()
	game.spirit.spark.show()
	game.camera.obstacles = game.island.blocks
	game.camera.helpful = false
	game.camera.duel = 0.0
	game.camera.company = Vector3.ZERO
	game.camera.spread = 0.0
	game.camera.tall = 0.0
	game.chapter = 0
	game.stage = 0
	game.quiet = false
	game.effects.last_band = -1.0
	game.sound.play_song(false)
	game.respawn()
	game.battle.clear()
	game.message_time = 0
	game.load_options()
	game.mode = "title"
	game.slot = 0
	game.fading = 0
	foyer.open()

func spawn_point():
	if outing and outing.spawn()!=null: return outing.spawn()
	if checkpoint!="":
		for item in world.props:
			if item.kind=="lantern" and item.id==checkpoint:
				return world.nearest(world.footing(item.p,item.p.y+.2),item.p+Vector3(0,0,1.7),.9)
	return world.spawn

func respawn():
	if arena and game.health<=0 and outing==null: stumbles[arena.id] = stumbles.get(arena.id,0)+1
	spills.clear()
	understudies.clear()
	turns.reset()
	company.reset()
	arena = null
	boss = null
	dismount()
	lines = []
	picture = ""
	held = 0
	drop_cuts()
	for a in world.arenas: a.ring.hide()
	world.dismiss_guests()
	for a in world.arenas: host(a)
	place_hero(spawn_point())
	game.health = max_hearts()
	owed = 0.0
	report = null
	game.battle.surge = 0
	game.battle.clear()
	duo.arrive()
	game.quiet = true
	game.sound.play_song(false)
	game.invincible = 1.25
	game.fading = .48
	game.camera.reset_view()
	game.camera.orbit = maxf(game.camera.orbit,.34)
	game.camera.reach = maxf(game.camera.reach,6.9)
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()
	if wick:
		wick.position = wick_goal()
		wick.reset_physics_interpolation()

# Drop any ride or chase without finishing it.
func dismount():
	if flight and flight.has("rush"): flight.rush.leave()
	if pursuit: pursuit.leave()
	if world:
		for v in world.voyages: v.leave()
	flight = null
	pursuit = null
	latched = null
	unlatch = false
	game.player.basis = Basis.IDENTITY

# Either hero counts as weight on a board.
func bears(plat): return is_same(stand,plat) or duo.bears(plat)

func bearing(): return latched if latched!=null else game.camera.yaw

func rushing(): return pursuit!=null or flight!=null and flight.has("rush")

func place_hero(p):
	game.reset_hero(p)
	stand = world.footing(p,p.y+.1)
	safe_plat = stand
	safe_point = p
	rooted = true
	coyote = .1

func max_hearts():
	var full = 5+helping()+game.options.terms().hearts+int(owns("heart1"))+int(owns("heart2"))+int(thanked(6))
	return outing.hearts(full) if outing else full

func armed(el): return el in arms

func take_weapon(item):
	if not item.el in arms: arms.append(item.el)
	flags["arm%d"%item.el] = true
	game.attune(item.el,false)
	game.blade.arm()
	game.blade.drawn = 2.6
	game.sound.flourish("gift",level)
	game.burst(item.p+Vector3.UP*1.4,Map.COLORS[item.el],34,4)
	for i in 3: game.battle.pulse(item.p+Vector3.UP*(.4+.5*i),Map.COLORS[item.el],6.0)
	game.shout(game.blade.Arsenal.NAMES[item.el]+"    •    "+game.blade.Arsenal.NOTES[item.el],4.2)
	save()
	play("arm%d"%item.el)

func owns(id): return active and id in owned

# How often a favour of the long night has been kept. Nothing anywhere else.
func gift(id): return outing.gift(id) if outing else 0

func has(flag): return flags.has(flag) or outing!=null and outing.given(flag)

func earn(flag,text=""):
	if flags.has(flag): return
	flags[flag] = true
	pay(10,game.player.position+Vector3.UP*2)
	game.sound.cue("open",1.1,-8)
	game.camera.shake = maxf(game.camera.shake,.08)
	game.burst(game.player.position+Vector3.UP*1.6,Map.GOLD,24,3.2)
	if text!="": game.shout(text,2.4)
	save()

func pay(amount,p):
	if outing: return outing.pocket(amount,p)
	wallet += amount
	earned += amount
	game.sound.cue("seed",randf_range(1.35,1.55),-14)
	game.battle.pulse(p,"8ef6ff",1.3)

# The first three of an hour keep the numbers they have always had.
func post(hour,i): return hour*3+i if i<3 else 21+hour

func find_letter(index,p):
	if not (letters>>index)&1: pay(10,p)
	letters |= 1<<index
	last_letter = index
	letter_time = 7.5
	game.sound.cue("chime",.9,-5)
	game.burst(p,"ffd28a",22,3)
	save()

# --- Between the minutes --------------------------------------------------

func between(): return level!=HUB and game.player.position.x-world.O.x>45

func kept(index): return index in keeps or index in returned

# A thing somebody lost and got back keeps doing you good.
func thanked(index): return active and index in returned

func owed_to(who):
	if level!=HUB: return -1
	for i in keeps:
		if Gaps.KEEPS[i].who==who: return i
	return -1

func notice_gap():
	if outing or "met_gap" in bonds or arena or game.mode!="play" or not wick_here(): return
	bonds.append("met_gap")
	bark_rest = 0
	bark("wick","Psst! There’s a crack in the minute. I came out of one JUST like that. Something’s glinting in there!",6.0)

func step_between(item):
	game.battle.clear()
	game.blade.reset()
	spills.clear()
	game.fading = .36
	place_hero(item.to)
	game.sound.cue("open",1.75 if item.way=="in" else 1.3,-6)
	game.burst(item.to+Vector3.UP,"c9a4ff",26,4)
	if item.way=="in": game.shout("Between the minutes    •    "+place().name,2.6)

func find_keep(item):
	keeps.append(item.index)
	var thing = Gaps.KEEPS[item.index]
	pay(20,item.p)
	game.burst(item.p+Vector3.UP,"ffd98a",40,4)
	game.sound.flourish("gift",maxi(0,level))
	game.spirit.acting.rejoice()
	save()
	if thing.who=="wick": give_back(item.index)
	else: play("found%d"%item.index)

func give_back(index):
	keeps.erase(index)
	returned.append(index)
	pay(25,game.player.position+Vector3.UP)
	play("keep%d"%index,func(): 
		game.health = max_hearts()
		game.sound.flourish("gift",3)
		game.shout(Gaps.KEEPS[index].name+"    •    "+Gaps.KEEPS[index].perk,5.0))
	save()

func smashed(tag):
	if tag=="crate" or has(tag): return
	for item in world.props:
		if item.kind=="crate" and item.on and item.tag==tag: return
	earn(tag,"Three very sorry crates" if tag=="crates" else "")

func light(item):
	checkpoint = item.id
	duo.each(func(): for i in 2: game.heal())
	game.sound.cue_at("fire",item.p,1.2,-4)
	game.burst(item.p+Vector3.UP*1.6,"ffc24e",26,3)
	game.shout("Lantern lit",1.4)
	if outing: outing.split(item.id)
	else: banter_wait = 2.2
	save()

func buy(index):
	var w = Script_.WARES[index]
	if w.id in owned: return
	if wallet<w.cost:
		game.sound.cue("warn",1.4,-12)
		bark("tock" if done!=5 else "vesper","You are %d seconds short. I counted twice, and got two answers."%(w.cost-wallet))
		return
	wallet -= w.cost
	owned.append(w.id)
	game.health = max_hearts()
	game.sound.cue("win",1.4,-10)
	bark("tock" if done!=5 else "vesper","Sold! There is a ninety-nine percent chance you will adore it." if done!=5 else "I believe that is the correct amount. Tock left a note. It is mostly percentages.")
	save()

# --- Combat hooks ---------------------------------------------------------

# Pay once for a rework. After that it can be worn or taken off for nothing.
func rework(i):
	var arm_ = i/2
	var kind = i%2
	var id = "form%d%d"%[arm_,kind]
	if not arm_ in arms:
		game.sound.cue("warn",1.4,-12)
		return
	if not id in owned:
		var cost = preload("res://game/arsenal.gd").FORM_COST
		if wallet<cost:
			game.sound.cue("warn",1.4,-12)
			bark("tock" if done!=5 else "vesper","You are %d seconds short. I counted twice, and got two answers."%(cost-wallet))
			return
		wallet -= cost
		owned.append(id)
		forms[arm_] = kind
		game.sound.cue("plate",1.25,-9)
	else:
		forms[arm_] = -1 if forms[arm_]==kind else kind
		game.sound.cue("shift",1.2,-10)
	game.blade.arm()
	save()

func arena_index():
	return Map.STORY_BASE+maxi(0,world.arenas.find(arena)) if active else game.chapter

# Tell the lens who is in the fight. Close foes weigh most; stragglers barely count.
const TALL = {"The Evening":4.6,"Miss Almanac":5.0,"Dame Nettle":2.9,"The Overwinder":3.8,"The Hushkeeper":4.3,"Old Rush Hour":3.7,"The Unfiled":4.7}
func frame_fight(facing_one):
	var cam = game.camera
	var sum = Vector3.ZERO
	var weight = 0.0
	var wide = 0.0
	for foe in game.battle.enemies:
		if foe.hp<=0: continue
		var gap = Map.flat(foe.position-game.player.position)
		var far = gap.length()
		if far>13: continue
		var w = (4.0 if foe.guardian else 1.0)/(1.0+.22*far)
		sum += gap*w
		weight += w
		wide = maxf(wide,minf(far,8.0))
	cam.duel = 1.0 if weight>0 else 0.0
	cam.company = sum/weight if weight>0 else Vector3.ZERO
	cam.spread = clampf(wide-2.5,0,5)*(.55 if facing_one else 1.0)
	cam.tall = TALL.get(boss.guardian.name_tag if boss.guardian else "",3.2) if facing_one else 0.0
	if facing_one: cam.rival = Map.flat(boss.position-game.player.position)

# --- Borrowed time --------------------------------------------------------
# A lost heart hangs in the air for a moment. Land enough blows and it comes back.
const OWED = 4.6
const OWED_BLOWS = 5.0
var owed = 0.0
var repaid = 0.0
# Hearts already won back in this verse. Each one makes the next a little dearer.
var comebacks = 0
var bruises = 0
var fight_time = 0.0
var report = null

func bruise(lost=1):
	if not active: return
	bruises += 1
	if outing: outing.hurts += lost
	owed = OWED*game.options.terms().owed if game.health>0 else 0.0
	repaid = 0.0
	# The blow that lands also clears a little air to stand up in.
	for foe in game.battle.enemies:
		var gap = Map.flat(foe.position-game.player.position)
		if foe.hp>0 and foe.is_husk() and gap.length()<3.2: foe.push(gap.normalized()*.9)

# On Gentle any blow helps. Otherwise only a clean answer to an attack does.
func by_blows(): return game.options.terms().blows or arena==null

func price():
	var dear = comebacks*game.options.terms().dear
	return OWED_BLOWS+minf(6,dear) if by_blows() else 1.0+minf(3,dear)

func repay(blows):
	if by_blows(): settle_up(blows)

# A parry, or a dodge at the very last moment.
func answer():
	if outing: outing.retort()
	company.fill(company.SLIP)
	if not by_blows(): settle_up(1.0)

func settle_up(part):
	if owed<=0 or not active: return
	repaid += part
	if repaid<price(): return
	owed = 0.0
	if arena: comebacks += 1
	game.heal()
	game.battle.numbers.append({"pos":game.player.position+Vector3.UP*2.8,"text":"Took it back","life":.95,"strong":true})
	game.sound.cue("back",1.0,-9)
	game.flair.add(game.flair.RING,game.player.position+Vector3.UP,"8ef6ff",.5,.4,Vector3.ZERO,3.6,0)

# Hearts from clever tricks. In a ring they come now and then, not all the time.
var tonic_rest = 0.0
# Is the champion in the ring playing from a score everybody can read?
func scored():
	return is_instance_valid(boss) and boss.guardian!=null and boss.guardian.scored

func tonic():
	if active and arena:
		if tonic_rest>0 or game.health>=game.max_hearts(): return false
		tonic_rest = game.options.terms().tonic
	game.heal()
	return true

func tick_owed(dt):
	owed = maxf(0,owed-dt)
	tonic_rest = maxf(0,tonic_rest-dt)
	if arena and wave_delay<=0: fight_time += dt
	if report:
		report.left -= dt
		if report.left<=0: report = null

func floor_mesh(index):
	var a = Map.arenas[index-Map.STORY_BASE]
	if a.mesh==null:
		a.mesh = CylinderMesh.new()
		a.mesh.top_radius = a.radius-.1
		a.mesh.bottom_radius = a.radius-.1
		a.mesh.height = .01
		a.mesh.radial_segments = 48
	return a.mesh

func reach_bonus(): return .55 if owns("edge") else 0.0

func struck(center,radius,el,facing):
	if active and arena: spills.touch(center,radius*.8,el,facing)
	return active and world.struck(center+Vector3.UP*.6,radius,el,facing)

func on_parry():
	company.fill(company.PARRY-company.SLIP)
	if owns("thanks"): tonic()
	if active and apart()<2 and randf()<.25: bark("wick",Script_.PARRIES.pick_random())

func on_kill(foe):
	if not active: return
	pay(30 if foe.guardian else 2+int(thanked(3))+game.battle.brawl.rank()+(10 if foe.get("elite") else 0),foe.position+Vector3.UP)
	if outing: outing.on_kill(foe)
	company.fill(company.FALLEN)
	var who = foe.guardian.name_tag if foe.guardian else str(foe.get("role") if "role" in foe else FUSEWICK)
	tamed[who] = tamed.get(who,0)+1
	if foe.guardian:
		for other in game.battle.enemies: other.hp = 0
		var figure = foe.get_meta("figure") if foe.has_meta("figure") else null
		if figure and figure.has_method("leave"):
			figure.leaving = 0.0
			figure.reparent(self)
			foe.remove_meta("figure")
			farewells.append(figure)
	if apart()<2 and randf()<.16: bark("wick",Script_.CHEERS.pick_random())

# Three times beaten in the same ring, the next try starts a little kinder. Never on Fierce.
func helping():
	if arena==null or outing or game.options.terms().hp>1.0: return 0
	return clampi(stumbles.get(arena.id,0)-2,0,2)

func enter_arena(a):
	arena = a
	if duo.on and Map.flat(duo.hero(1).position-a.center).length()>a.radius-1.0: duo.fetch()
	if helping()>0:
		game.health += helping()
		bark_rest = 0
		bark("wick","Again? Right. Take some of mine. I was only using it to be warm.")
	bruises = 0
	comebacks = 0
	tonic_rest = 0.0
	turns.reset()
	understudies.clear()
	fight_time = 0.0
	game.battle.brawl.best = 0
	wave = outing.first_wave(a) if outing else 0
	game.quiet = false
	a.ring.show()
	game.sound.cue("warn",.7,-6)
	if a.intro!="" and not has("seen:"+a.intro):
		play(a.intro,spawn_wave)
	else: spawn_wave()

func queue_wave():
	var kinds = [7,0,1,FUSEWICK,13,4,9,12,14,5,18,11,15,8,16,10,17,19]
	var list = []
	for i in mini(8,3+floori(wave*.6)):
		var a = i*TAU/7+wave
		list.append([5*sin(a),5*cos(a),kinds[(i*3+wave)%mini(18,2+floori(wave*.8))],(i+wave)%4])
		if wave>=5 and i==0 and list[0][2]!=FUSEWICK: list[0].append("late")
	return list

# One foe from level data: [x, z, kind, element, guardian theme].
func summon(e):
	var role = e[2]
	var bomb = role==FUSEWICK
	var foe = Fuse.new() if bomb else (Resident.new() if role>=Foe.POPPER else Foe.new() if Foe.ROLES.has(role) else Keeper.new())
	if e.size()>4:
		if e[4] is String: foe.elite = true
		else: foe.theme = e[4]
	if outing and outing.card.get("late",false) and "elite" in foe: foe.elite = true
	# A word of advice the first time each new sort turns up.
	var tag = "met_late" if foe.get("elite") else "met%d"%role
	if not tag in bonds and Script_.MEETINGS.has(tag) and wick_here() and level!=HUB:
		bonds.append(tag)
		bark_rest = 0
		bark("wick",Script_.MEETINGS[tag],5.6)
	return game.battle.enlist(foe,arena_index(),0 if bomb else e[2],e[3],arena.center+Vector3(e[0],0,e[1]))

func spawn_wave():
	if arena==null: return
	understudies = (queue_wave() if arena.endless else arena.waves[wave]).duplicate()
	turns.reset()
	entrance = 0.0
	# Old news does not follow you into a fight.
	game.message_time = minf(game.message_time,.25)
	admit(true)

# Only as many as anybody can keep an eye on. The rest come in when there is room.
func admit(opening=false):
	while not understudies.is_empty():
		var e = understudies[0]
		var there = turns.presence()
		if there>0 and there+turns.weight(e)>turns.room(): return
		understudies.pop_front()
		come_on(e,opening)
		if not opening:
			entrance = .7
			return

func come_on(e,opening=true):
	if not opening:
		# Latecomers use the far side, where they can be seen arriving.
		var here = Map.flat(game.player.position-arena.center)
		var at = Vector3(e[0],0,e[1])
		if at.distance_to(here)<4.6:
			var out = -here.normalized() if here.length()>1.0 else Map.flat(game.camera.global_basis.z).normalized()*-1.0
			at = out.rotated(Vector3.UP,.5*signf(e[0]+.01))*minf(5.6,arena.radius-2.4)
			e = e.duplicate()
			e[0] = at.x
			e[1] = at.z
	var foe = summon(e)
	foe.set_meta("heft",turns.weight(e))
	game.burst(foe.position+Vector3.UP,Map.COLORS[e[3]],14,2.6)
	if not opening: game.sound.cue_at("shift",foe.position,.8,-9)
	if foe.guardian: crown_champion(foe)

func crown_champion(foe):
	boss = foe
	boss_phase = 0
	cast.dress(foe,arena.boss)
	var card = BOSSES[arena.boss]
	foe.maximum = card.hp
	game.battle.toughen(foe)
	var encore = outing!=null and outing.kind=="encore"
	var pages = Wagers.ENCORES[level].pages if encore else card.pages
	if pages.size()>0: foe.guardian.arrange(pages)
	# What was learnt on the last try is still known on this one.
	var sheet = arena.boss+("*" if encore else "")
	if not sheets.has(sheet): sheets[sheet] = {}
	foe.guardian.keep_score(sheets[sheet])
	world.dismiss_guests()
	game.sound.play_song(true)
	ring_trick = preload("res://game/stagecraft.gd").new()
	add_child(ring_trick)
	ring_trick.setup(self,foe,arena.boss,arena)

func wave_done():
	if arena==null: return
	if not understudies.is_empty():
		entrance = minf(entrance,.3)
		return
	wave += 1
	if arena.endless:
		pay(3+wave,game.player.position+Vector3.UP)
		if wave>queue_best:
			queue_best = wave
			save()
	if arena.endless or wave<arena.waves.size():
		wave_delay = 1.1
		return
	var a = arena
	stumbles.erase(a.id)
	spills.clear()
	arena = null
	boss = null
	a.ring.hide()
	judge()
	host(a)
	if a.finale and outing==null:
		if not world.props.any(func(q): return q.kind=="person" and q.who=="bombazine" and q.get("guest",false)): world.guest("bombazine",a.center+Vector3(-3.4,0,-1),PI/2)
	game.quiet = true
	# Between champions the outing has its own sums.
	if duo.on: for i in 2: duo.rise(i,1)
	if outing==null: duo.each(func(): game.heal())
	duo.each(func(): game.health = mini(game.health,max_hearts()))
	game.sound.play_song(false)
	game.sound.flourish("triumph" if a.boss else "clear",level)
	game.spirit.acting.rejoice()
	earn(a.id,"The hour breathes again" if a.boss else "Clear")
	if outing: outing.cleared(a)
	elif a.outro!="": play(a.outro,complete if a.finale else Callable())

# How well it went, said once and paid for.
func judge():
	var rank = game.battle.brawl.best
	var prize = rank*2+(8 if bruises==0 else 0)
	report = {"rank":rank,"clean":bruises==0,"time":fight_time,"prize":prize,"left":3.6}
	if prize>0: pay(prize,game.player.position+Vector3.UP*2)

# A champion with a face waits in the ring, and stays once the fight is over.
func host(a):
	if a.actor!="" and (outing==null or outing.kind=="rush"): world.guest(a.actor,a.center+Vector3(0,0,-4),0,true)

# A champion changing its mind moves the whole ring.
func upheaval(foe):
	var fx = game.flair
	var p = foe.position
	fx.quake(p,foe.affinity,1.9)
	fx.wave(p,"fff2d8",11.0,.8)
	fx.add(fx.STAR,p+Vector3.UP*2.4,"fffbe8",3.2,.34,Vector3.ZERO,1.3,0)
	fx.sparks(p+Vector3.UP*2,Vector3.UP,22,"ffe6b0",13,1.3,.08)
	fx.rush(.9)
	game.camera.punch(Vector3.DOWN,1.2)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.2)
	game.hit_pause = maxf(game.hit_pause,.14)
	game.sound.cue_at("plate",p,.4,-2)
	game.options.shake(.8,1.0,.45)

func boss_shift():
	boss_phase = boss.phase
	comebacks = 0
	for i in game.options.terms().breath: duo.each(func(): game.heal())
	upheaval(boss)
	var title = boss.guardian.name_tag
	var seconds = BOSSES[title].company if outing==null or outing.kind!="encore" else []
	for e in seconds: summon(e).set_meta("heft",turns.weight(e))
	if not seconds.is_empty(): boss.guardian.step_aside()
	company.verse(boss_phase)
	if title=="Miss Almanac":
		var id = ["","phase7a","phase7b",""][boss_phase]
		if id!="" and not has("seen:"+id): play(id)
		return
	if title!="The Evening":
		var words = Script_.TAUNTS[title]
		bark_rest = 0
		bark(words[boss_phase-1][0],words[boss_phase-1][1])
		return
	if boss_phase==1 and not has("seen:phase5"): play("phase5")
	if boss_phase==3:
		world.guest("bombazine",arena.center+Vector3(-arena.radius+2.4,0,1),PI/2)
		if not has("seen:rescue5"): play("rescue5")

# --- Scenes ---------------------------------------------------------------

func play(id,then=Callable()):
	if outing or not Script_.SCENES.has(id):
		if then.is_valid(): then.call()
		return
	flags["seen:"+id] = true
	if id in Script_.PASSING:
		# Worth hearing, not worth stopping for: you keep the controls.
		asides += recall(Script_.SCENES[id])
		if then.is_valid(): then.call()
		return
	playing = id
	if id=="fall7": then = func(): play("count7",func(): play("final7",decide))
	if id=="hold6": then = learn_hold
	speak(recall(Script_.SCENES[id]),then)

func remembered(tag): return tag in bonds or has(tag)

# Keep the lines that fit what has happened so far.
func recall(list):
	var out = []
	for item in list:
		if item is Dictionary and item.has("say"):
			if remembered(item.if) if item.has("if") else not remembered(item.unless): out += recall(item.say)
		else: out.append(item)
	return out

func speak(list,then=Callable()):
	lines = list
	line = 0
	shown = 0
	after = then
	bark_time = 0
	company.dismiss()
	game.battle.cancel_charge()
	game.blade.reset()
	game.speed = Vector3.ZERO
	game.mode = "talk"
	duo.due = true
	direction.begin()
	blocking.open(list)
	begin_line()

func asking(): return game.mode=="talk" and line<lines.size() and lines[line] is Dictionary

func options():
	return lines[line].options.filter(func(q): return q[1]!="end:gold" or not has("tried"))

func words(): return filled(Tongue.of(plain_text()))

func plain(): return filled(plain_text())

func plain_text():
	var item = lines[line]
	return item.ask if item is Dictionary else item[1]

func filled(text):
	return text.replace("{total}",str(minute())).replace("{letters}",str(2*page.bits(letters))) if "{" in text else text

func begin_line():
	shown = 0
	reveal = 48.0
	direction.subject = ""
	blocking.pending.clear()
	if asking():
		game.sound.speech.hush()
		game.slot = 0
		hero_acts("")
		direction.frame(lines[line],"hero")
		game.sound.cue("chime",1.5,-19)
		return
	var item = lines[line]
	var said = game.sound.speech.say(item[0],plain())
	# The words keep just ahead of the voice, so that no joke is read early.
	if said>0: reveal = clampf(words().length()/(said*.72),17.0,48.0)
	blocking.hear(item[0],item[2] if item.size()>2 else "")
	hero_acts(item[3] if item[0]=="hero" and item.size()>3 else "",item[2] if item[0]=="hero" and item.size()>2 else "")
	if item.size()>4:
		for cue in item[4].split(";"): stage_cue(cue)
	direction.frame(item,item[0])
	if item[0]=="wick" and wick and not wick.visible and level==HUB: wick.show()
	var f = figure(item[0])
	if f==null and item[0]!="hero" and item[0]!="wick":
		# Whoever speaks should be in the room.
		f = blocking.enter(item[0])
	if f:
		f.talking = said if said>0 else minf(3.4,item[1].length()*.028)
		f.mood = item[2] if item.size()>2 else ""
		f.pose = direction.hands(item)
	page.portrait(item[0])
	if page.faces.has(item[0]):
		page.faces[item[0]].mood = item[2] if item.size()>2 else ""

# Things that happen while somebody is speaking.
# The hero only draws the blade in a scene to hold it up.
func hero_acts(part,mood=""):
	game.spirit.acting.play(part,mood)
	game.blade.drawn = 1.0 if part=="raise" else 0.0
	game.blade.hand.rotation.x = 2.95 if part=="raise" else 1.75
	game.blade.show_blade()

func stage_cue(cue):
	if cue.begins_with("picture:"):
		picture = cue.trim_prefix("picture:")
		return
	if cue.begins_with("shot:"):
		direction.cue(cue.trim_prefix("shot:"))
		if mid_line: direction.recut()
		return
	if cue.begins_with("on:"):
		direction.look_at(cue.trim_prefix("on:"))
		if mid_line: direction.recut()
		return
	if cue.begins_with("pose:"):
		hero_acts(cue.trim_prefix("pose:"))
		return
	if "~" in cue:
		blocking.later(cue)
		return
	if ":" in cue:
		blocking.cue(cue)
		return
	match cue:
		"sad": mood_music = "sad"
		"snip":
			game.sound.cue("shift",2.2,-6)
			game.sound.cue("parry",1.9,-14)
			game.fading = .3
		"asleep": asleep = true
		"awake": wake()
		"dim": direction.wanted = .38
		"dusk": direction.wanted = .68
		"lit": direction.wanted = 1.0
		"shake":
			game.camera.shake = .2
			game.sound.cue("plate",.5,-4)
		"tear":
			flags["torn"] = true
			if wick:
				game.burst(wick.position,"ffcf5c",40,4)
				wick.hide()
			game.fading = .48
			game.camera.shake = .3
			game.sound.cue("fall",.6,-3)
			mood_music = "sad"
			game.effects.last_band = -1.0
		"back":
			flags["back"] = true
			mood_music = ""
			if wick:
				wick.position = arena.center+Vector3(0,6,-4) if arena else wick_goal()
				wick.show()
				game.burst(wick.position,"ffcf5c",40,4)
			game.sound.flourish("gift",level)

func wake():
	if not asleep: return
	asleep = false
	if wick:
		wick.position = wick_goal()
		game.burst(wick.position,"ffcf5c",18,3)

func advance():
	if lines.is_empty(): return
	if asking():
		choose(game.slot)
		return
	if shown<words().length():
		shown = words().length()
		return
	blocking.flush()
	line += 1
	if line>=lines.size(): end_scene()
	else:
		game.sound.cue("shift",1.5,-20)
		begin_line()

func choose(index):
	var list = options()
	var pick = list[clampi(index,0,list.size()-1)]
	game.sound.cue("open",1.3,-12)
	record(pick[1])
	lines = lines.slice(0,line+1)+recall(pick[2])+lines.slice(line+1)
	line += 1
	if line>=lines.size(): end_scene()
	else: begin_line()

func record(tag):
	if tag=="": return
	if tag.begins_with("end:"):
		chosen = tag.trim_prefix("end:")
		return
	if tag.begins_with("with:"):
		company.choose(tag.trim_prefix("with:"))
		save()
		return
	if tag=="signed" and not "signed" in bonds: pay(60,game.player.position+Vector3.UP)
	if tag=="self":
		if "signed" in bonds: wallet = maxi(0,wallet-60)
		bonds.erase("signed")
	if tag in bonds: return
	bonds.append(tag)
	if Script_.KEEPERS.has(tag):
		notice = Tongue.of("You have kept something for yourself") if tag=="self" else Tongue.of(Script_.KEEPERS[tag][0]+" is keeping something for you")
		notice_time = 4.2
	save()

# How long a minute everybody could make between them.
func minute():
	var n = 2*page.bits(letters)
	for key in Script_.KEEPERS: n += 10*int(key in bonds)
	return n

func decide():
	match chosen:
		"gold":
			if minute()<60:
				flags["tried"] = true
				play("short7",func(): play("final7",decide))
				return
			finish_story("gold")
		"keep": finish_story("keep")
		_: finish_story("back")

func finish_story(kind):
	if not kind in endings: endings.append(kind)
	chosen = kind
	play("end"+kind,complete)

func learn_hold():
	if not "hold" in bonds: bonds.append("hold")
	flags["hold"] = true
	held_rest = 0
	game.sound.cue("win",1.3,-8)
	game.shout("Hold the minute    •    everything stops but you",4.2)
	save()

# Escape leaves the chatter, but a question still waits for its answer.
func skip_scene():
	if asking(): return
	for i in range(line+1,lines.size()):
		for q in [lines[i]]:
			if q is Array and q.size()>4:
				for cue in q[4].split(";"):
					if cue in ["tear","back"]: stage_cue(cue)
		if lines[i] is Dictionary:
			line = i
			picture = ""
			begin_line()
			return
	end_scene()

func end_scene():
	lines = []
	blocking.close()
	hero_acts("")
	game.sound.speech.hush()
	direction.finish()
	picture = ""
	mood_music = ""
	for item in world.props:
		if item.kind=="person" and is_instance_valid(item.node):
			item.node.mood = ""
			item.node.pose = ""
			item.node.heading = Vector3.ZERO
	asleep = false
	if wick:
		wick.mood = ""
		wick.pose = ""
	game.mode = "play"
	duo.resume()
	game.attack_buffer = false
	game.use_buffer = false
	game.invincible = maxf(game.invincible,.7)
	var then = after
	after = Callable()
	if then.is_valid(): then.call()

func bark(who,text,duration=4.2,mood=""):
	if bark_rest>0 or not active or game.mode!="play": return
	# A cheer never talks over anybody, and never follows close behind.
	if (bark_time>0 or chatter>0 or not asides.is_empty()) and (text in Script_.CHEERS or text in Script_.PARRIES): return
	if who=="wick" and not wick_here(): return
	if bark_time>0 and game.sound.speech.speaking():
		# Nobody is cut off in the middle of a sentence.
		if asides.size()<3: asides.push_front([who,text,mood])
		return
	bark_who = who
	bark_mood = mood
	bark_text = Tongue.of(text)
	var said = game.sound.speech.say(who,text,1.0)
	bark_time = maxf(duration,said+.6) if said>0 else duration
	chatter = bark_time+9.0
	bark_rest = 2.0
	page.portrait(who)
	var f = figure(who)
	if f: f.talking = maxf(1.8,said)
	if said>0: return
	for i in 2: get_tree().create_timer(.12*i).timeout.connect(func(): game.sound.story.say(who,-13+game.sound.gain_db(game.sound.effects_level)))

func figure(who):
	if who=="wick": return wick
	if is_instance_valid(boss) and boss.has_meta("figure") and arena and arena.actor==who: return boss.get_meta("figure")
	if world:
		var near = null
		var gap = 400.0
		for item in world.props:
			if item.kind!="person" or item.who!=who or not item.on: continue
			var d = item.p.distance_squared_to(game.player.position)
			if d<gap:
				gap = d
				near = item.node
		return near
	return null

func talk_tick(dt):
	see_out(dt)
	duo.listen(dt)
	var text = words()
	var who = "hero" if asking() else lines[line][0]
	var was = int(shown)
	notice_time = maxf(0,notice_time-dt)
	shown = minf(text.length(),shown+dt*reveal)
	if not game.sound.speech.speaking() and int(shown)/3!=was/3 and shown<text.length() and text[int(shown)]!=" ":
		game.sound.story.say(who,-15+game.sound.gain_db(game.sound.effects_level))
	world.tick(dt)
	mid_line = true
	blocking.tick(dt)
	mid_line = false
	tick_wick(dt)
	page.tick(dt)
	var hero = game.player.position
	var f = figure(who)
	if f and f!=wick:
		var gap = Map.flat(f.global_position-hero)
		if gap.length()>.3: game.spirit.facing = gap.normalized()
	game.spirit.animate(dt,Vector3.ZERO,0,0)
	game.battle.animate(dt)
	if is_instance_valid(boss): boss.animate(dt)
	direction.tick(dt,f,who)
	direction.lights(dt)

# --- Moving ---------------------------------------------------------------

func grounded(): return rooted

func surface(): return "soil" if stand and stand.shape=="disc" else "timber"

func airborne():
	rooted = false
	coyote = 0
	stand = null

func height():
	if rooted: return 0.0
	return maxf(.47,game.spirit.position.y)

func move(displacement):
	var p = game.player.position
	if rooted and stand: p += stand.shift
	var feet = p.y+game.spirit.position.y
	p = world.walls(p+Map.flat(displacement),feet)
	if arena: 
		var v = Map.flat(p-arena.center).limit_length(arena.radius-.55)
		p = Vector3(arena.center.x+v.x,p.y,arena.center.z+v.z)
		p = elbow(p)
	return p

# Bodies are solid. A dodge slips between the small ones, nobody runs through
# a champion, and a jump clears whatever is lower than the jump.
func elbow(p):
	for foe in game.battle.enemies:
		if foe.hp<=0 or foe.lift>.5 or foe.dropping or foe.guardian==null and (foe.away() or game.dash>0): continue
		if game.spirit.position.y>(3.0 if foe.guardian else 1.25): continue
		var gap = Map.flat(p-foe.position)
		var need = foe.radius+(.30 if foe.guardian else .26)
		var near = gap.length()
		if near>=need: continue
		var out = gap/near if near>.02 else -Map.flat(game.spirit.facing).normalized()
		var press = need-near
		p += out*press*(.7 if foe.guardian or foe.heavyweight() else .45)
		# Walking straight into somebody big slides round them, not into them.
		var going = Map.flat(game.speed)
		if foe.guardian and going.length()>2.0 and going.normalized().dot(out)<-.6:
			var round_ = out.cross(Vector3.UP)
			p += round_*(1.0 if going.dot(round_)>=0 else -1.0)*going.length()*.75/60.0
		if not foe.guardian: foe.push(-out*press*.4)
	var v = Map.flat(p-arena.center).limit_length(arena.radius-.55)
	return Vector3(arena.center.x+v.x,p.y,arena.center.z+v.z)

func fall(dt):
	var pos = game.player.position
	var feet = pos.y+game.spirit.position.y
	var was_rooted = rooted
	if rooted:
		var plat = world.footing(pos,feet)
		if plat and plat.p.y>=feet-world.STEP:
			stand = plat
			feet = plat.p.y
			game.jump = 0
			game.double_jump = false
			coyote = .115
			game.air_spent = false
		else:
			rooted = false
			stand = null
			game.jump = 0
	if not rooted:
		coyote = maxf(0,coyote-dt)
		# A dodge in the air holds its height until it is spent.
		var heft = dt*(outing.heft() if outing else 1.0)
		if game.dash>0: game.jump = heft*11.75
		var before = feet
		feet += (game.jump-11.75*heft)*dt
		game.jump = maxf(-24.0,game.jump-heft*23.5)
		if game.jump<=0:
			var plat = world.footing(pos,before-world.STEP*.45)
			if plat and plat.p.y>=feet:
				feet = plat.p.y
				stand = plat
				rooted = true
				game.jump = 0
				game.double_jump = false
				if not was_rooted:
					game.burst(pos+Vector3.UP*.19,"ffe7b9",6,.84)
					game.sound.step(surface(),true,game.speed.length())
	var below = stand if rooted else world.footing(pos,feet-world.STEP)
	over_ground = below!=null
	var ground = below.p.y if below else minf(pos.y,feet)
	game.player.position.y = ground
	game.spirit.position.y = maxf(0,feet-ground)
	if rooted: game.blade.land()
	if rooted and stand.safe and world.over(stand,pos,-.5):
		safe_plat = stand
		safe_point = pos
	if feet<safe_point.y-FALL_DEPTH: slip()

func slip():
	# The second player never costs anybody a heart by falling.
	if duo.side==1: return duo.fetch()
	if pursuit and pursuit.state=="run": return pursuit.slipped()
	falls += 1
	level_falls += 1
	if game.health>1 and not (thanked(2) and level_falls==1): game.health -= 1
	game.sound.cue("fall",1.3,-8)
	place_hero(world.nearest(safe_plat,safe_point,1.0) if safe_plat else spawn_point())
	game.invincible = 1.6
	game.fading = .4
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()
	if power()==3 and game.element!=3 and not owns("sky"): bark("wick","WIND! The purple one! It jumps twice! I keep SAYING!")
	elif wick_here():
		var said = Script_.COLD_FALLS if apart()==2 else Script_.FALLS
		bark("wick",said[falls%said.size()]%falls)
	else: bark("vesper",Script_.QUIET_FALLS[falls%Script_.QUIET_FALLS.size()]%falls)

func launch(from,to):
	flight = {"from":from,"to":to,"age":0.0,"time":clampf(from.distance_to(to)/17.0,.9,2.1)}
	airborne()
	game.dash = 0
	game.blade.reset()
	game.sound.cue("open",1.6,-8)
	game.camera.shake = maxf(game.camera.shake,.12)
	game.burst(from+Vector3.UP*1.4,"ffe2a4",26,4)

# Posted through the pneumatic tube. Returns true while in transit.
func ride(dt):
	if flight==null: return false
	if flight.has("rush"):
		flight.rush.tick(dt*(outing.haste() if outing else 1.0))
		return true
	flight.age += dt
	var u = minf(1,flight.age/flight.time)
	var p = flight.from.lerp(flight.to,u)+Vector3.UP*4*u*(1-u)*(3.5+.13*flight.from.distance_to(flight.to))
	var v = p-game.player.position
	game.player.position = p
	game.spirit.position.y = 0
	game.spirit.facing = Map.flat(flight.to-flight.from).normalized()
	game.spirit.animate(dt,Vector3.ZERO,1.2,.5)
	game.invincible = .5
	over_ground = false
	game.battle.mote(p+Vector3.UP,"ffe2a4",-v*2,.16,.4)
	game.camera.follow(dt,p,0,true,false)
	if u>=1:
		flight = null
		game.jump = -2.0
		airborne()
	return true

# --- Per tick -------------------------------------------------------------

# In conversation Wick stays where the lens can see that face, near whoever talks.
func wick_goal():
	var s = game.spirit
	if asleep: return cradle()
	if game.mode=="talk":
		var view = game.camera.global_basis
		var side = Map.flat(view.x).normalized()
		var alone = line<lines.size() and lines[line] is Array and lines[line][0]=="wick" and direction.subject==""
		var f = figure(direction.last) if not alone and direction.last!="wick" else null
		if f and direction.shot in ["close","low","eyes","both","over","two","wide"]:
			# Out of the light: behind you, on the side the lens is not.
			var way = Map.flat(f.global_position-game.player.position).normalized()
			var off = way.cross(Vector3.UP)
			if off.dot(Map.flat(game.camera.global_position-game.player.position))>0: off = -off
			return game.player.position+Vector3.UP*(s.position.y+.95)+off*1.25-way*.15
		if alone and direction.shot in ["two","over","wide"]:
			# In the gap between you and whoever is in front of you.
			var out = Map.flat(view.x).normalized()
			for q in direction.people():
				var gap = Map.flat(q.global_position-game.player.position)
				if gap.length()<4.2 and gap.dot(out)>0 and gap.normalized().dot(out)>.35: out = -out
			return game.player.position+Vector3.UP*(s.position.y+1.0)+out*1.35-Map.flat(view.z).normalized()*.35
		return game.player.position+Vector3.UP*(s.position.y+(1.0 if alone else .95))+side*(1.45 if alone else -1.25)-Map.flat(view.z).normalized()*(.1 if alone else .5)
	var right = Map.flat(s.facing).cross(Vector3.UP).normalized()
	match apart():
		2: return game.player.position+Vector3.UP*(s.position.y+1.0)+right*1.3+s.facing*3.0
		1: return game.player.position+Vector3.UP*(s.position.y+.55)+right*.5+s.facing*.55
	# Beside you as the lens sees it and a little ahead: never in front of the lens.
	var view = game.camera.global_basis
	return game.player.position+Vector3.UP*(s.position.y+.86)+Map.flat(view.x).normalized()*1.12-Map.flat(view.z).normalized()*.42

# On the counter, in a thimble.
func cradle():
	for item in world.props:
		if item.kind=="shop": return item.p+Vector3(.9,1.35,.2)
	return game.player.position+Vector3(1.4,.9,-1.0)

func arena_boss(): return boss if arena and is_instance_valid(boss) and boss.hp>0 else null

func tick_wick(dt):
	if wick==null: return
	# Caught between the lens and you for a moment, she shrinks out of the way.
	if game.mode!="talk": wick.scale = Vector3.ONE*.56*maxf(.02,smoothstep(1.7,3.6,wick.position.distance_to(game.camera.global_position)))
	else: wick.scale = Vector3.ONE*.56
	wick.position = wick.position.lerp(wick_goal(),1-exp(-dt*(16.0 if rushing() else 6.5)))
	var look = Map.flat(game.player.position-wick.position).normalized()*.55+Map.flat(game.camera.global_basis.z) if game.mode=="talk" else game.spirit.facing
	var telling = game.mode!="talk" and bark_time>0 and bark_who=="wick"
	if telling and apart()<2: look = Map.flat(game.camera.global_position-wick.position).normalized()+look*.35
	if wick.pose=="away": look = -Map.flat(game.camera.global_basis.z)
	if look.length()>.1: wick.rotation.y = lerp_angle(wick.rotation.y,atan2(look.x,look.z),1-exp(-dt*7))
	# In play the flame says how you are doing before the hearts do.
	if telling and bark_mood!="": wick.mood = bark_mood
	elif game.mode!="talk": wick.mood = "sad" if apart()==2 else ("scared" if game.health<=1 else ("angry" if is_instance_valid(arena_boss()) else ("proud" if arena else "")))
	wick.cold = move_toward(wick.cold,[0.0,.4,1.0][apart()],dt*.8)
	wick.asleep = asleep
	wick.tick(dt)

func tick(dt):
	draught = Vector3.ZERO
	level_time += dt
	page.glance.attend(dt)
	if outing and outing.tick(dt): return
	direction.lights(dt)
	see_out(dt)
	blocking.tick(dt)
	company.tick(dt)
	var facing_one = is_instance_valid(boss) and boss.hp>0
	frame_fight(facing_one)
	tick_owed(dt)
	bark_time = maxf(0,bark_time-dt)
	bark_rest = maxf(0,bark_rest-dt)
	chatter = maxf(0,chatter-dt)
	letter_time = maxf(0,letter_time-dt)
	notice_time = maxf(0,notice_time-dt)
	if held>0:
		held = maxf(0,held-dt)
		if held==0: game.sound.cue("shift",.7,-8)
	else: held_rest = maxf(0,held_rest-dt)
	if bark_time>0: page.tick(dt)
	tick_wick(dt)
	tick_cuts(dt*flow())
	spills.tick(dt*flow())
	if banter_wait>0 and arena==null and bark_time<=0:
		banter_wait -= dt
		if banter_wait<=0: small_talk()
	if not asides.is_empty() and bark_time<=0 and bark_rest<=0:
		var next = asides.pop_front()
		bark(next[0],next[1],clampf(1.4+.055*next[1].length(),2.4,6.0),next[2] if next.size()>2 else "")
	if is_instance_valid(boss) and boss.has_meta("figure"): act_boss(dt)
	if unlatch and game.move_input().is_zero_approx():
		latched = null
		unlatch = false
	for v in world.voyages: v.tick(dt)
	if flight: return
	for r in world.runs: r.tick(dt)
	if flight or game.mode!="play": return
	if arena:
		if wave_delay>0:
			wave_delay -= dt
			if wave_delay<=0: spawn_wave()
		elif not understudies.is_empty():
			entrance -= dt
			if entrance<=0: admit()
		if is_instance_valid(boss) and boss.phase!=boss_phase: boss_shift()
		if is_instance_valid(boss) and boss.hp>0: company.last_light(boss)
		return
	if not rooted: return
	var hero = game.player.position
	for a in world.arenas:
		if not has(a.id) and stand and Map.flat(hero-a.center).length()<a.radius-1.7 and absf(hero.y-a.center.y)<1:
			enter_arena(a)
			return
	for item in world.props:
		if not item.on: continue
		if item.kind=="scene" and not has("seen:"+item.id) and item.p.distance_to(hero)<item.r and (item.need=="" or has(item.need)):
			item.on = false
			var aside = item.id.trim_prefix("say_")
			if Script_.ASIDES.has(aside):
				flags["seen:"+item.id] = true
				asides += Script_.ASIDES[aside]
				continue
			play(item.id)
			return
		if item.kind=="finish" and item.p.distance_to(hero)<1.5:
			use(item)
			return

# The next thing worth saying, by somebody who is there to say it.
func small_talk():
	var talk = Script_.BANTER.get(level,[])
	for i in talk.size():
		var who = talk[i][0]
		if i in banter or (level==5 and who!="vesper" and not has("seen:%s6"%{"bombazine":"bomb"}.get(who,who))): continue
		if who=="wick" and apart()==2:
			if chills>=Script_.COLD.size(): continue
			bark("wick",Script_.COLD[chills][1],5.2)
			chills += 1
			return
		banter.append(i)
		bark(who,talk[i][1],5.2)
		return

func flow(): return .05 if held>0 else (company.SLOW if company.slowing() else 1.0)

func hold_minute():
	if not "hold" in bonds or held>0 or held_rest>0 or game.mode!="play" or flight: return
	held = HOLD+(1.0 if thanked(4) else 0.0)
	held_rest = HOLD_REST
	flags["held"] = true
	game.sound.cue("open",.6,-5)
	game.camera.shake = maxf(game.camera.shake,.06)
	for i in 3: game.battle.pulse(game.player.position+Vector3.UP*(.2+.5*i),"fff2c0",16.0-3*i)

func see_out(dt):
	for i in range(farewells.size()-1,-1,-1):
		if not is_instance_valid(farewells[i]) or not farewells[i].leave(dt): farewells.remove_at(i)

# A champion with a face acts out what it is about to do.
func act_boss(dt):
	var f = boss.get_meta("figure")
	var spent = boss.guardian.open_now()
	var idle = boss.guardian.watching
	f.mood = "sad" if boss.dazed>0 or spent else ("proud" if idle else ("shock" if boss.stagger>0 or boss.stun>0 else ("angry" if boss.state!="sleep" else "proud")))
	if "stoop" in f: f.stoop = .34
	f.pose = "slump" if boss.dazed>0 or spent else ("cheer" if boss.state=="tell" else ("point" if boss.release>0 or boss.state=="charge" else ""))
	f.talking = 0
	f.tick(dt*2.0)
	if not "reach" in f: return
	# The ones with a face of their own gleam before a blow like anybody else.
	var brink = smoothstep(.72,1.0,1-boss.timer/maxf(.01,boss.windup)) if boss.state=="tell" else 0.0
	f.shine(maxf(clampf(boss.flash/.14,0,1),.26*brink*(.75+.25*sin(f.clock*17))))
	game.flair.watch(boss,2.05*f.scale.y,.7,2.0)
	var act = gravity_of
	act.tick(boss,dt)
	f.body.position = Vector3(0,f.body.position.y,0)+act.shift*act.weight
	if act.weight<=0:
		f.body.rotation.y = 0
		return
	f.body.rotation = f.body.rotation.lerp(act.lean,act.weight)
	f.body.scale *= Vector3(1+act.squash*act.weight,1-act.squash*act.weight,1+act.squash*act.weight)
	for i in 2:
		f.reach[i] = f.reach[i].lerp(act.arms[i],1-exp(-dt*20)*1.0)
		f.limbs[i].rotation = f.limbs[i].rotation.lerp(f.reach[i],act.weight)

# Scissors: a dotted line right across the ring, then the snip.
func cut(at,angle,delay):
	var n = kit.node(self,Vector3(at.x,at.y+.16,at.z))
	n.rotation.y = angle
	var span = (arena.radius if arena else 9.0)*2
	var way = Vector3(sin(angle),0,cos(angle))
	var mat = null
	if arena:
		var off = Map.flat(at-arena.center)
		mat = game.battle.refrain.overlay(n,arena.center,5,arena_index())
		mat.set_shader_parameter("axis",Vector2(way.x,way.z))
		mat.set_shader_parameter("gap",off.dot(Vector3(-way.z,0,way.x)))
		mat.set_shader_parameter("opening",.80)
	for i in int(span/1.1): kit.part(n,"box",Vector3(0,.03,-span*.5+(i+.5)*1.1),Vector3(.13,.03,.55),"fff2dc",1)
	n.hide()
	cuts.append({"node":n,"age":-delay,"at":at,"dir":way,"span":span,"mat":mat})

# A new verse starts on a clean floor.
func clear_floor():
	for c in cuts: c.node.queue_free()
	cuts.clear()
	for d in spills.drops:
		d.node.queue_free()
		d.mark.queue_free()
	spills.drops.clear()
	if ring_trick: ring_trick.sweep_away()

func drop_cuts():
	if ring_trick: ring_trick.queue_free()
	ring_trick = null
	for c in cuts: c.node.queue_free()
	cuts.clear()

func tick_cuts(dt):
	if ring_trick: ring_trick.tick(dt)
	for i in range(cuts.size()-1,-1,-1):
		var c = cuts[i]
		var was = c.age
		c.age += dt
		if c.age<0: continue
		c.node.show()
		if c.mat and c.age<.95: c.mat.set_shader_parameter("travel",clampf(c.age/.95,0,1))
		if was<0: game.sound.cue_at("warn",c.at,1.7,-9)
		if was<.95 and c.age>=.95:
			for part in c.node.get_children(): part.queue_free()
			c.mat = null
			# The two edges meet: a white seam, a red one either side, scraps flying.
			kit.part(c.node,"box",Vector3.UP*.03,Vector3(.16,.05,c.span),"fff8ea",1)
			for s in [-1,1]: kit.part(c.node,"box",Vector3(.42*s,0,0),Vector3(.09,.03,c.span),"ff4d68",1)
			var side = c.dir.cross(Vector3.UP)
			for k in 15:
				var spot = c.at+c.dir*(k-7)*c.span*.066+Vector3.UP*.15
				game.flair.add(game.flair.LINE,spot,"fff4e0",.05,.3,Vector3.UP*randf_range(5,9)+side*randf_range(-3,3),.4,2.0,6.0,7)
				if k%3==0: game.flair.add(game.flair.STAR,spot+Vector3.UP*.4,"fff0dc",.5,.2,Vector3.ZERO,1.7,0)
			game.sound.cue_at("plate",c.at,1.9,-2)
			game.camera.shake = maxf(game.camera.shake,.1)
			for k in 9: game.burst(c.at+c.dir*(k-4)*c.span*.11+Vector3.UP*.4,"fff3dc",5,3)
			duo.all(func():
				var over = Map.flat(game.player.position-c.at)
				if (over-c.dir*over.dot(c.dir)).length()<.85 and game.spirit.position.y<1.5: game.contact(game.player.position,.6,INF,0.0,boss if is_instance_valid(boss) else null))
		if c.age>.95: c.node.scale = Vector3(maxf(.02,1.7*(1-pow((c.age-.95)/.25,2))),1,1)
		if c.age>1.2:
			c.node.queue_free()
			cuts.remove_at(i)

func use(item):
	match item.kind:
		"person":
			if level==HUB: chat(item)
			elif item.scene!="": play(item.scene)
		"gap": step_between(item)
		"mount": item.ride.board()
		"tube":
			game.player.position = item.p
			launch(item.p,item.to)
		"slider":
			for b in item.blocks: world.place_block(item,b,b.start)
			game.sound.cue_at("chime",item.reset,.8,-6)
		"beam": world.turn_mirror(item)
		"echo": world.answer(item,0)
		"door":
			if item.index<=done: enter(item.index)
			else:
				game.sound.cue("warn",1.3,-12)
				bark("tock","That hour has not been restored yet. There is a waiting list.")
		"shop":
			game.mode = "shop"
			game.slot = 0
			game.battle.cancel_charge()
		"board": open_board()
		"finish":
			if outing: outing.arrive()
			else: play("end%d"%(level+1),complete)

func interact():
	if flight or arena: return
	var found = world.usable()
	if found: use(found[0])

func chat(item):
	if item.who=="wick": return
	if owed_to(item.who)>=0:
		give_back(owed_to(item.who))
		return
	if not Script_.CHAT.has(item.who): return
	var pages = Script_.CHAT[item.who]
	var list = pages[mini(done,pages.size()-1)]
	var n = item.get("spoken",0)
	item.spoken = n+1
	var said = [[item.who,list[n%list.size()]]]
	if level==HUB and company.knows(item.who) and company.now()!=item.who:
		said.append({"ask":company.DOES[item.who],"options":[["Come with me, next time.","with:"+item.who,[[item.who]+Script_.JOINS[item.who]]],["Another day.","",[]]]})
	speak(said)

func complete():
	var i = level
	var key = str(i)
	var old = best.get(key,{})
	var stars = medals()
	for j in 3:
		if stars[j] and not old.get("star%d"%j,false): pay(15,game.player.position+Vector3.UP)
	best[key] = {}
	for j in 3: best[key]["star%d"%j] = stars[j] or old.get("star%d"%j,false)
	done = maxi(done,i+1)
	flags = {}
	checkpoint = ""
	game.sound.flourish("triumph",level)
	game.mode = "tally"
	game.slot = 0
	# From here a restart belongs in the Waiting Room.
	var here = level
	level = HUB
	save()
	level = here

func medals():
	return [true,level_falls<=3,level_time<=Script_.CHAPTERS[level].par]

func to_hub():
	var closing = level==LAST
	var kind = chosen
	enter(HUB)
	if closing and Script_.SCENES.has("epilogue_"+kind):
		play("epilogue_"+kind)
		save()

# --- The notice board -----------------------------------------------------

func board_spot():
	for item in world.props:
		if item.kind=="board": return item.p
	return world.spawn

func open_board():
	if not "met_board" in bonds:
		bonds.append("met_board")
		play("board5" if done==5 else "board",open_board)
		save()
		return
	game.mode = "board"
	game.slot = board.came_from
	game.battle.cancel_charge()

# Home from an outing, back in front of the board.
func come_back():
	outing = null
	enter(HUB)
	var p = board_spot()
	place_hero(world.nearest(stand,p+(world.O-p).normalized()*1.7,.8))
	game.spirit.facing = Map.flat(p-game.player.position).normalized()
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()

# Trying coats on: the spirit turns round for the lens.
func fitting(dt):
	var list = Outing.wardrobe(self)
	var tint = Wagers.COATS[game.slot if game.slot<Wagers.COATS.size() else coat].tint
	if game.slot>=Wagers.COATS.size() or game.slot in list: game.spirit.robe(tint)
	else: game.spirit.robe(["3a3d58","484b68","2a2c44"])
	game.camera.reach = lerpf(game.camera.reach,4.3,1-exp(-dt*6))
	game.camera.orbit = lerpf(game.camera.orbit,.16,1-exp(-dt*6))
	var view = game.camera.global_basis
	game.spirit.facing = Map.flat(view.z).normalized().rotated(Vector3.UP,.8*sin(Time.get_ticks_msec()*.0009))
	game.spirit.animate(dt,Vector3.ZERO,0,0)
	game.camera.follow(dt,game.player.position+Map.flat(view.x).normalized()*1.15,0,false,false)

const HORIZON = {-1:"ffb98a",0:"ffc4b0",1:"c4ecfb",2:"ffcb86",3:"7d9be6",4:"7a50cc",5:"ffcfe4",6:"ff9466"}
const ZENITH = {-1:"4a3aa6",0:"4f86ee",1:"1674e2",2:"2a8fae",3:"27308c",4:"150f4c",5:"5c70ea",6:"5a1f7c"}
const AMBIENT = {-1:"f2c4d0",0:"dccdf4",1:"b4d8f8",2:"c4d6e4",3:"a4b8f4",4:"a892f6",5:"b4b4f0",6:"e0a4d0"}

# Colour, strength, height and turn of the light, cloud cover, size of the disc.
const LAMPS = {-1:["ffd9a0",1.05,-38,-32,.55,.09],0:["ffe2b8",1.08,-34,-34,.62,.10],1:["fff0d0",1.12,-62,-20,.40,.075],2:["ffe0b4",1.08,-30,-42,.50,.12],3:["b9c8ff",.80,-48,-30,.92,.05],4:["cfc4ff",1.06,-44,-36,.38,.085],5:["ffedda",.70,-52,-24,.66,.07],6:["ffcdb4",1.06,-26,-38,.74,.13]}

# Bring the hour's own lamp down for a quiet moment, and back up again.
func house_lights(k):
	var tone = 5 if level==4 and has("torn") else level
	game.island.sun.light_energy = LAMPS[tone][1]*k
	game.island.environment.ambient_light_energy = base_glow*lerpf(.45,1.0,k)

func paint_sky(fx):
	if fx.last_band==100+level: return
	fx.last_band = 100+level
	# A day that has been torn out leaves white paper behind.
	var tone = 5 if level==4 and has("torn") else level
	fx.palette.set_shader_parameter("horizon",Color(HORIZON[tone]))
	fx.palette.set_shader_parameter("zenith",Color(ZENITH[tone]))
	fx.palette.set_shader_parameter("dusk",{3:.35,4:.4,6:.35}.get(tone,0.0))
	game.island.environment.ambient_light_color = Color(AMBIENT[tone])
	var lamp = LAMPS[tone]
	var sun = game.island.sun
	sun.light_color = Color(lamp[0])
	base_glow = game.island.environment.ambient_light_energy
	sun.light_energy = lamp[1]*direction.lamp
	sun.rotation_degrees = Vector3(lamp[2],lamp[3],0)
	for pair in [["story",1.0],["cover",lamp[4]],["lamp",Color(lamp[0])],["lamp_dir",Vector3(.30,.15,-1)],["lamp_size",lamp[5]],["night",{4:1.0,3:.25,6:.3}.get(tone,0.0)]]: fx.palette.set_shader_parameter(pair[0],pair[1])
	game.island.grade(tone)
	var ground = Color(HORIZON[tone]).lerp(Color(world.look.rock),.62)
	world.kit.material("ffffff",world.kit.TREAD).set_shader_parameter("calm",Color(world.look.stones[1]).lerp(Color(world.look.path),.35))
	RenderingServer.global_shader_parameter_set("story_haze",Color(HORIZON[tone]))
	RenderingServer.global_shader_parameter_set("story_sky",Color(AMBIENT[tone]).lerp(Color(ZENITH[tone]).lightened(.35),.35))
	RenderingServer.global_shader_parameter_set("story_ground",ground)

# --- Menus and input ------------------------------------------------------

func menu_items(mode):
	match mode:
		"story": return (["Continue story","Start the story over"] if exists() else ["New story"])+["Other stories","Back to title"]
		"stories": return shelf()+["Back"]
		"story_confirm": return ["Keep my story","Erase and start over"]
		"shop":
			var list = []
			for w in Script_.WARES: list.append(w.name)
			return list+["The workbench","Leave the counter"]
		"smith":
			var list = []
			for pair in preload("res://game/arsenal.gd").FORMS:
				for f in pair: list.append(f[0])
			return list+["Back to the counter"]
		"invite": return ["On this keyboard","Back"]
		"tally": return ["On to the Waiting Room","Play this hour again"]
	return board.items(mode)

func activate(choice):
	if active and board.activate(choice): return true
	if active and choice.begins_with("With you: "):
		company.next()
		return true
	match choice:
		"The story books":
			game.mode = "story"
			game.slot = 0
		"Continue story": begin(true)
		"New story": begin(false)
		"Other stories":
			game.mode = "stories"
			game.slot = volume
		"Start the story over": game.mode = "story_confirm"
		"Keep my story": game.mode = "story"
		"Erase and start over":
			begin(false)
		"Back to title": game.mode = "title"
		"Return to lantern":
			game.mode = "play"
			respawn()
		"Leave for the Waiting Room": enter(HUB)
		"Take a picture": darkroom.open()
		"Save and return to title":
			save()
			close()
		"Play with a friend":
			game.previous = "pause"
			game.mode = "invite"
			game.slot = 0
		"On this keyboard":
			game.mode = "play"
			duo.join(-1)
		"Player two leaves":
			duo.leave()
			game.mode = "play"
		"Leave the counter": game.mode = "play"
		"The workbench":
			game.mode = "smith"
			game.slot = 0
		"Back to the counter":
			game.mode = "shop"
			game.slot = Script_.WARES.size()
		"On to the Waiting Room": to_hub()
		"Play this hour again": enter(level)
		_:
			if game.mode=="stories":
				var n = shelf().find(choice)
				if n>=0:
					volume = n
					game.config.set_value("prefs","story_book",n)
					game.save_failed = game.config.save(game.save_path)!=OK
					foyer.open()
				game.mode = "story"
				game.slot = 0
				return true
			if game.mode=="smith":
				var n = menu_items("smith").find(choice)
				if n>=0:
					game.slot = n
					rework(n)
					return true
			if game.mode=="shop":
				for i in Script_.WARES.size():
					if Script_.WARES[i].name==choice:
						game.slot = i
						buy(i)
						return true
			return false
	return true
