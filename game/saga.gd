extends Node3D
## The Fifth Corner. Runs beside the classic journey with its own save section.
## The world owns geometry; this owns rules, what has been read, and progress.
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
	"The Second Hand":{"hp":2300,"pages":[[Guardian.FAN,Guardian.RUSH],[Guardian.PULSE,Guardian.FAN,Guardian.RUSH]],"company":[[-5,3,7,2],[5,3,7,2]]},
	"The Gnomon":{"hp":5200,"pages":[[Guardian.RAIN,Guardian.RUSH],[Guardian.HANDS,Guardian.RAIN,Guardian.RUSH],[Guardian.CROSS,Guardian.HANDS,Guardian.PULSE,Guardian.RUSH]],"company":[[-5,3,6,0],[5,3,6,0],[0,6,7,0]]},
	"The Hush":{"hp":6200,"pages":[[Guardian.FAN,Guardian.BOOK],[Guardian.STAFF,Guardian.FAN,Guardian.BOOK],[Guardian.WHEEL,Guardian.DOUBLE,Guardian.FAN,Guardian.BOOK]],"company":[[-6,0,1,3],[6,0,10,3]]},
	"The Procession":{"hp":5000,"pages":[[Guardian.PULSE,Guardian.TRAFFIC],[Guardian.TRAFFIC,Guardian.DOUBLE,Guardian.RUSH],[Guardian.STAFF,Guardian.TRAFFIC,Guardian.PULSE,Guardian.RUSH]],"company":[[-6,2,5,2],[6,2,6,2],[0,6,7,2]]},
	"The Minute Hand":{"hp":3600,"pages":[],"company":[]},
	"The Omission":{"hp":5300,"pages":[[Guardian.PULSE,Guardian.SQUARES],[Guardian.FAN,Guardian.SQUARES,Guardian.RUSH],[Guardian.DOUBLE,Guardian.WHEEL,Guardian.SQUARES,Guardian.RUSH]],"company":[[-6,1,7,1],[6,1,7,0],[0,6,5,2]]},
	"The Hour Hand":{"hp":6600,"pages":[[Guardian.FAN,Guardian.CUT],[Guardian.RAIN,Guardian.PULSE,Guardian.CUT],[Guardian.STAFF,Guardian.VOLLEY,Guardian.CUT],[Guardian.WHEEL,Guardian.CUT,Guardian.DOUBLE,Guardian.CUT]],"company":[[-6,1,9,2],[6,1,5,3]]}}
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
# What has been met, learnt and read, and how the day has ended so far.
var bonds = []
# The four corners found, one bit each, and what was left somewhere in one hour
# to be found in another: see secrets.gd.
var corners = 0
var left = []
# What came out from between the minutes. Each does its finder good.
var returned = []
var endings = []
# The very last page is open.
var finale = false
var curfew = null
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
const Secrets = preload("res://game/secrets.gd")
var secrets = Secrets.new()
var spills = preload("res://game/spill.gd").new()
var dirge = preload("res://game/dirge.gd").new()
# Times the hero has gone down in each ring.
var stumbles = {}
var farewells = []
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

# The page that is open, and what happens once it is shut.
var reading = null
var after = Callable()
# One quiet line in the margin.
var margin = ""
var margin_time = 0.0
# How bright the hour's own lamp is, and how bright it is going to be.
var lamp = 1.0
var lamp_goal = 1.0
# Which of the three stories is open.
var volume = 0
var chosen = ""

# Hold the minute: the world stops, you do not.
const HOLD = 2.8
const HOLD_REST = 9.0
var held = 0.0
var held_rest = 0.0
var cuts = []

func setup(world_game):
	game = world_game
	kit = game.kit
	page.setup(self)
	board.setup(self)
	add_child(duo)
	add_child(dirge)
	dirge.setup(self)
	duo.setup(self)
	add_child(darkroom)
	darkroom.setup(self)
	secrets.setup(self)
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
		list.append("Day %d"%(n+1)+("       %d of 7 hours walked"%hours if game.config.get_value(section(n),"started",false) else "       Nobody yet"))
	return list

func save():
	var c = game.config
	# Nothing that happens on an outing belongs to the story.
	var here = [HUB,[],"",0,0.0,0] if outing else [level,flags.keys(),checkpoint,earned,level_time,level_falls]
	# What such a day held is put aside, not thrown away.
	if outdated(): c.set_value(section(volume),"before",{"letters":c.get_value(section(volume),"letters",0),"endings":c.get_value(section(volume),"endings",[])})
	for pair in [["started",true],["done",done],["wallet",wallet],["letters",letters],["falls",falls],["owned",owned],["arms",arms],["forms",forms],
		["level",here[0]],["flags",here[1]],["checkpoint",here[2]],["trials",trials],["dares",dares],["rush",rush],["encores",encores],["night",night],["tamed",tamed],["coat",coat],["best",best],["queue",queue_best],["bonds",bonds],["corners",corners],["left",left],["keeps",[]],["returned",returned],["endings",endings],["company",[company.chosen,company.charge]],["earned",here[3]],["time",here[4]],["slips",here[5]]]:
		c.set_value(section(volume),pair[0],pair[1])
	game.save_failed = c.save(game.save_path)!=OK
	if not game.save_failed: game.last_save = 1.4

# A day begun before anybody had heard of a fifth corner. Its hours, weapons and
# seconds still count, but the letters in its pocket are not these letters.
func outdated():
	var at = section(volume)
	return game.config.has_section_key(at,"letters") and not game.config.has_section_key(at,"corners")

func read(key,fallback):
	if key in ["letters","endings"] and outdated(): return fallback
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
	corners = read("corners",0) if resume else 0
	left = Array(read("left",[])) if resume else []
	# Things that used to wait for their owners are simply yours now.
	returned = Array(read("returned",[]))+Array(read("keeps",[])) if resume else []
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
	reading = null
	finale = false
	lights_up()
	margin_time = 0
	letter_time = 0
	held = 0
	held_rest = 0
	lamp = 1.0
	lamp_goal = 1.0
	drop_cuts()
	company.reset()
	level = index
	# Past midnight there is one minute left, and it answers to you.
	if index>=5 and not "hold" in bonds: bonds.append("hold")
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
	game.spirit.spark.hide()
	game.camera.obstacles = []
	game.chapter = power()
	game.mode = "play"
	game.slot = 0
	respawn()
	game.attune(power(),false)
	save()
	game.rehearsal.hour()
	if outing: return
	var info = place()
	if level>=0 and not resume and not "open%d"%level in bonds:
		bonds.append("open%d"%level)
		game.camera.open_on(world.knell.heart(),info.name,info.sub)
	if game.camera.opening==null: game.shout(info.name+"    •    "+info.sub,3.6)
	else:
		game.message_time = 0
		game.sound.cue("chime",.5,-12)

func place():
	return Script_.CHAPTERS[level] if level>=0 else Script_.HALL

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
	reading = null
	margin_time = 0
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
	if game.health<=0 and outing==null: game.sound.cue("back",.85,-6)
	spills.clear()
	understudies.clear()
	turns.reset()
	company.reset()
	arena = null
	boss = null
	dismount()
	reading = null
	held = 0
	drop_cuts()
	for a in world.arenas: a.ring.hide()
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

# The weapon of a school comes along the first time the school is called, even
# when nobody stopped at the stand it was waiting on.
func claim(el):
	if not el in arms: arms.append(el)
	flags["arm%d"%el] = true

func take_weapon(item):
	claim(item.el)
	game.attune(item.el,false)
	game.blade.arm()
	game.blade.drawn = 2.6
	game.sound.flourish("gift",level)
	game.burst(item.p+Vector3.UP*1.4,Map.COLORS[item.el],34,4)
	for i in 3: game.battle.pulse(item.p+Vector3.UP*(.4+.5*i),Map.COLORS[item.el],6.0)
	game.shout(game.blade.Arsenal.NAMES[item.el]+"    •    "+game.blade.Arsenal.NOTES[item.el],4.2)
	save()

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
	game.battle.pulse(p,"ffe6b4",1.1)

# The first three of an hour keep the numbers they have always had.
func post(hour,i): return hour*3+i if i<3 else 21+hour

func find_letter(index,p):
	if not (letters>>index)&1: pay(10,p)
	letters |= 1<<index
	last_letter = index
	letter_time = 9.0
	game.sound.cue("chime",.9,-5)
	game.burst(p,"ffd28a",22,3)
	save()

# --- Between the minutes --------------------------------------------------

func between(): return level!=HUB and game.player.position.x-world.O.x>45

func kept(index): return index in returned

func thanked(index): return active and index in returned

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
	returned.append(item.index)
	var thing = Gaps.KEEPS[item.index]
	pay(45,item.p)
	game.burst(item.p+Vector3.UP,"ffd98a",40,4)
	game.sound.flourish("gift",maxi(0,level))
	game.spirit.acting.rejoice()
	game.health = max_hearts()
	game.shout(thing.name+"    •    "+thing.perk,5.0)
	save()

func smashed(tag):
	if tag=="crate" or has(tag): return
	for item in world.props:
		if item.kind=="crate" and item.on and item.tag==tag: return
	earn(tag,"" if tag=="crates" else "")

# A few seconds go free. Now and then there is something in with them, and one
# jar in every hour has a label.
# Time runs slower where somebody has spilt some.
func slack(at): return world.slack(at) if active and world else 1.0

func jar_broken(item):
	if item.count%3==0: pay(1,item.p)
	if not item.get("label",false) or outing or "jar%d"%level in bonds: return
	bonds.append("jar%d"%level)
	note(Script_.JARS[level],8.0)
	game.sound.cue("story/gift",.8,-12)
	save()

func light(item):
	checkpoint = item.id
	duo.each(func(): for i in 2: game.heal())
	game.sound.cue_at("fire",item.p,1.2,-4)
	game.burst(item.p+Vector3.UP*1.6,"ffc24e",26,3)
	game.shout("Lantern lit",1.4)
	if outing: outing.split(item.id)
	save()

func buy(index):
	var w = Script_.WARES[index]
	if w.id in owned: return
	if wallet<w.cost:
		game.sound.cue("warn",1.4,-12)
		note("%d seconds short"%(w.cost-wallet))
		return
	wallet -= w.cost
	owned.append(w.id)
	game.health = max_hearts()
	game.sound.cue("win",1.4,-10)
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
			note("%d seconds short"%(cost-wallet))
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
const TALL = {"The Second Hand":3.4,"The Gnomon":4.0,"The Hush":4.2,"The Procession":4.4,"The Minute Hand":4.5,"The Omission":4.7,"The Hour Hand":4.9}
# The same with hats, horns and halos on, for the one time they are looked at.
const GRAND = {"The Second Hand":3.4,"The Gnomon":4.5,"The Hush":4.7,"The Procession":4.9,"The Minute Hand":5.7,"The Omission":5.2,"The Hour Hand":6.0}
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
	game.flair.add(game.flair.RING,game.player.position+Vector3.UP,"d8dff0",.5,.4,Vector3.ZERO,3.6,0)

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
		if game.camera.sitter==null: report.left -= dt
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
			if outing==null: game.camera.present(foe.position,GRAND.get(who,3.4)*.92,3.1,who,true)

# Three times beaten in the same ring, the next try starts a little kinder. Never on Fierce.
func helping():
	if arena==null or outing or game.options.terms().hp>1.0: return 0
	return clampi(stumbles.get(arena.id,0)-2,0,2)

func enter_arena(a):
	arena = a
	if duo.on and Map.flat(duo.hero(1).position-a.center).length()>a.radius-1.0: duo.fetch()
	if helping()>0:
		game.health += helping()
		note("Somebody has left you some of their fire",4.0)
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
	spawn_wave()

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
	if not tag in bonds and Script_.MEETINGS.has(tag) and level!=HUB:
		bonds.append(tag)
		note(Script_.MEETINGS[tag],6.0)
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
	if not sheets.has(sheet):
		sheets[sheet] = {}
		# Looked in the face once. After that you know each other.
		game.camera.present(foe.position,GRAND.get(arena.boss,3.4),2.75,arena.boss)
	foe.guardian.keep_score(sheets[sheet])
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
	report.title = "The hour moves again" if a.boss else "Clear"
	margin_time = 0
	dirge.ring(a.boss!="")
	game.quiet = true
	# Between champions the outing has its own sums.
	if duo.on: for i in 2: duo.rise(i,1)
	if outing==null: duo.each(func(): game.heal())
	duo.each(func(): game.health = mini(game.health,max_hearts()))
	game.sound.play_song(false)
	game.sound.flourish("triumph" if a.boss else "clear",level)
	game.spirit.acting.rejoice()
	earn(a.id,"")
	if outing: outing.cleared(a)

# How well it went, said once and paid for.
func judge():
	var rank = game.battle.brawl.best
	var prize = rank*2+(8 if bruises==0 else 0)
	report = {"rank":rank,"clean":bruises==0,"time":fight_time,"prize":prize,"left":3.6}
	if prize>0: pay(prize,game.player.position+Vector3.UP*2)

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

# --- Reading --------------------------------------------------------------

# One line in the margin. It never stops anybody.
func note(text,duration=3.6):
	margin = text
	margin_time = duration

# A page fills the screen until a key is pressed. `look` is "stone", or the hand
# that wrote it.
func open_page(title,rows,look,then=Callable()):
	reading = {"title":title,"rows":rows,"look":look,"age":0.0}
	after = then
	company.dismiss()
	game.battle.cancel_charge()
	game.blade.reset()
	game.speed = Vector3.ZERO
	game.mode = "read"
	duo.due = true
	game.sound.cue("open" if look!="stone" else "plate",.8,-13)

# How long a page takes to have all its lines on it.
func written(): return .5+.62*reading.rows.size()

func turn_page():
	if curfew and not curfew.over: return curfew.skip()
	if reading==null: return
	if reading.age<written():
		reading.age = written()
		return
	shut_page()

func shut_page():
	reading = null
	game.mode = "play"
	duo.resume()
	game.attack_buffer = false
	game.use_buffer = false
	game.invincible = maxf(game.invincible,.7)
	game.sound.cue("shift",1.4,-16)
	var then = after
	after = Callable()
	if then.is_valid(): then.call()

func letter(index): return Script_.LAST_LETTER if index>=LETTERS else Script_.LETTERS[index]

func read_letter(index,then=Callable()):
	letter_time = 0
	var q = letter(index)
	open_page(q[0],[q[1]],q[2],then)

func read_stone(id):
	if not "stone:"+id in bonds:
		bonds.append("stone:"+id)
		save()
	open_page("",Script_.STONES[id],"stone")

func read_tick(dt):
	if curfew:
		curfew.tick(dt)
		if reading: reading.age += dt
		world.tick(dt)
		return
	reading.age += dt
	see_out(dt)
	duo.listen(dt)
	world.tick(dt)
	secrets.tick(dt)
	game.spirit.animate(dt,Vector3.ZERO,0,0)
	game.battle.animate(dt)
	tick_lamp(dt)

# How the day ends is a matter of where you walk.
func finish_story(kind):
	if not kind in endings: endings.append(kind)
	chosen = kind
	save()
	finale = true
	company.dismiss()
	game.battle.cancel_charge()
	game.blade.reset()
	game.speed = Vector3.ZERO
	game.mode = "read"
	curfew = preload("res://game/curfew.gd").new()
	add_child(curfew)
	curfew.setup(self,kind,func():
		var last = Script_.ENDINGS[kind]
		open_page(last[0],last[1],"stone",complete))

func lights_up():
	if curfew==null: return
	curfew.restore()
	curfew.queue_free()
	curfew = null

func tick_lamp(dt):
	if is_equal_approx(lamp,lamp_goal): return
	lamp = move_toward(lamp,lamp_goal,dt*.9)
	house_lights(lamp)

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
	if power()==3 and game.element!=3 and not owns("sky"): note("Wind jumps twice")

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

func arena_boss(): return boss if arena and is_instance_valid(boss) and boss.hp>0 else null

func tick(dt):
	draught = Vector3.ZERO
	level_time += dt
	if game.camera.opening:
		if Input.is_anything_pressed() or not game.move_input().is_zero_approx(): game.camera.hurry()
	page.glance.attend(dt)
	if outing and outing.tick(dt): return
	tick_lamp(dt)
	see_out(dt)
	company.tick(dt)
	secrets.tick(dt)
	var facing_one = is_instance_valid(boss) and boss.hp>0
	frame_fight(facing_one)
	tick_owed(dt)
	# Words wait until there is a page to read them on.
	if game.camera.sitter:
		if game.message_time>0: game.message_time += dt
	else: margin_time = maxf(0,margin_time-dt)
	letter_time = maxf(0,letter_time-dt)
	if held>0:
		held = maxf(0,held-dt)
		if held==0: game.sound.cue("shift",.7,-8)
	else: held_rest = maxf(0,held_rest-dt)
	tick_cuts(dt*flow())
	spills.tick(dt*flow())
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
		if item.kind=="finish" and item.p.distance_to(hero)<1.5:
			use(item)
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

# A champion acts out what it is about to do.
func act_boss(dt):
	var f = boss.get_meta("figure")
	var spent = boss.guardian.open_now()
	var idle = boss.guardian.watching
	f.mood = "sad" if boss.dazed>0 or spent else ("proud" if idle else ("shock" if boss.stagger>0 or boss.stun>0 else ("angry" if boss.state!="sleep" else "proud")))
	f.pose = "slump" if boss.dazed>0 or spent else ("cheer" if boss.state=="tell" else ("point" if boss.release>0 or boss.state=="charge" else ""))
	f.talking = 0
	f.tick(dt*2.0)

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
				note("Nothing moves behind this one yet")
		"shop":
			game.mode = "shop"
			game.slot = 0
			game.battle.cancel_charge()
		"board": open_board()
		"finish":
			if outing: outing.arrive()
			else: complete()
		"stone": read_stone(item.id)
		"kin": company.choose(item.who)
		"last_letter": read_letter(LETTERS,keep_last)
		"rope": finish_story("gold" if corners==15 else "back")
		"way": finish_story("keep")
		_: secrets.use(item)

func keep_last():
	if not "last_letter" in bonds: bonds.append("last_letter")
	save()

func interact():
	if flight or arena: return
	var found = world.usable()
	if found: use(found[0])
	elif letter_time>0: read_letter(last_letter)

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
	# From here a restart belongs on the landing.
	var here = level
	level = HUB
	save()
	level = here

func medals():
	return [true,level_falls<=3,level_time<=Script_.CHAPTERS[level].par]

func to_hub(): enter(HUB)

# --- The notice board -----------------------------------------------------

func board_spot():
	for item in world.props:
		if item.kind=="board": return item.p
	return world.spawn

func open_board():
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

const HORIZON = {-1:"9a8c98",0:"c28a6e",1:"94bfb6",2:"cbb47c",3:"8593b0",4:"504e74",5:"ebe7ec",6:"b8674a"}
const ZENITH = {-1:"22253f",0:"41374a",1:"1c4858",2:"3a4c44",3:"232b47",4:"0c0b26",5:"a9adc2",6:"2a1524"}
const AMBIENT = {-1:"b9b6cc",0:"cdbcc2",1:"b8cece",2:"c6c8b8",3:"b0b9cc",4:"9d99bc",5:"d8d8e6",6:"d0aca8"}

# Colour, strength, height and turn of the light, cloud cover, size of the disc.
const LAMPS = {-1:["ffdcb4",1.02,-34,-34,.62,.075],0:["ffc89a",1.10,-24,-38,.70,.13],1:["e4fff4",1.02,-58,-22,.52,.10],2:["ffe6b0",1.12,-24,-44,.50,.12],3:["c4d0f0",.84,-46,-30,.92,.045],4:["d2cff0",1.04,-42,-36,.44,.12],5:["ffffff",.72,-56,-24,.60,.09],6:["ffb486",1.10,-20,-40,.80,.16]}

# Bring the hour's own lamp down for a quiet moment, and back up again.
func house_lights(k):
	var tone = level
	game.island.sun.light_energy = LAMPS[tone][1]*k
	game.island.environment.ambient_light_energy = base_glow*lerpf(.45,1.0,k)

func paint_sky(fx):
	if fx.last_band==100+level: return
	fx.last_band = 100+level
	var tone = level
	fx.palette.set_shader_parameter("horizon",Color(HORIZON[tone]))
	fx.palette.set_shader_parameter("zenith",Color(ZENITH[tone]))
	fx.palette.set_shader_parameter("dusk",{3:.35,4:.4,6:.35}.get(tone,0.0))
	game.island.environment.ambient_light_color = Color(AMBIENT[tone])
	var lit = LAMPS[tone]
	var sun = game.island.sun
	sun.light_color = Color(lit[0])
	base_glow = game.island.environment.ambient_light_energy
	sun.light_energy = lit[1]*lamp
	sun.rotation_degrees = Vector3(lit[2],lit[3],0)
	for pair in [["story",1.0],["cover",lit[4]],["lamp",Color(lit[0])],["lamp_dir",Vector3(.30,.15,-1)],["lamp_size",lit[5]],["night",{4:1.0,3:.25,6:.3}.get(tone,0.0)]]: fx.palette.set_shader_parameter(pair[0],pair[1])
	game.island.grade(tone)
	var ground = Color(HORIZON[tone]).lerp(Color(world.look.rock),.62)
	world.kit.material("ffffff",world.kit.TREAD).set_shader_parameter("calm",Color(world.look.stones[1]).lerp(Color(world.look.path),.35))
	RenderingServer.global_shader_parameter_set("story_haze",Color(HORIZON[tone]))
	RenderingServer.global_shader_parameter_set("story_sky",Color(AMBIENT[tone]).lerp(Color(ZENITH[tone]).lightened(.35),.35))
	RenderingServer.global_shader_parameter_set("story_ground",ground)

# --- Menus and input ------------------------------------------------------

func menu_items(mode):
	match mode:
		"story": return (["Continue story","Start the story over"] if exists() else ["New story"])+["Another day","Back to title"]
		"stories": return shelf()+["Back"]
		"story_confirm": return ["Keep my story","Erase and start over"]
		"shop":
			var list = []
			for w in Script_.WARES: list.append(w.name)
			return list+["The whetstone","Step away"]
		"smith":
			var list = []
			for pair in preload("res://game/arsenal.gd").FORMS:
				for f in pair: list.append(f[0])
			return list+["Back to the slab"]
		"invite": return ["On this keyboard","Back"]
		"tally": return ["On to the landing","Walk this hour again"]
		"letters": return page.letter_items()
	return board.items(mode)

func activate(choice):
	if choice.begins_with("found"): return true
	if active and board.activate(choice): return true
	if active and choice.begins_with("The bell calls: "):
		company.next()
		return true
	match choice:
		"The days":
			game.mode = "story"
			game.slot = 0
		"Continue story": begin(true)
		"New story": begin(false)
		"Another day":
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
		"Back to the landing": enter(HUB)
		"What you have found": page.open_letters()
		"Put them away":
			game.mode = "pause"
			game.slot = 1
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
		"Step away": game.mode = "play"
		"The whetstone":
			game.mode = "smith"
			game.slot = 0
		"Back to the slab":
			game.mode = "shop"
			game.slot = Script_.WARES.size()
		"On to the landing": to_hub()
		"Walk this hour again": enter(level)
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
