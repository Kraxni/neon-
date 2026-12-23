extends Node3D
## The Missing Tuesday. Runs beside the classic journey with its own save
## section. The world owns geometry; this owns rules, scenes and progress.
const Map = preload("res://game/chart.gd")
const Script_ = preload("res://game/saga_script.gd")
const World = preload("res://game/saga_world.gd")
const Levels = preload("res://game/saga_levels.gd")
const Keeper = preload("res://game/keeper.gd")
const Fuse = preload("res://game/fuse.gd")
const HUB = -1
# Every hour's champion: stamina, one phrase of attacks per phase, and company
# that arrives with the later phases as [x, z, kind, element].
const RUSH = 0
const VOLLEY = 1
const WHEEL = 2
const RAIN = 3
const FAN = 4
const PULSE = 5
const STAFF = 6
const DOUBLE = 7
const CROSS = 8
const BOSSES = {
	"Dame Nettle":{"hp":1500,"pages":[[RUSH,FAN],[RUSH,PULSE,RUSH]],"company":[]},
	"The Overwinder":{"hp":2900,"pages":[[RAIN,RUSH],[CROSS,FAN,RAIN],[PULSE,RUSH,CROSS]],"company":[[-5,3,6,0],[5,3,6,0]]},
	"The Hushkeeper":{"hp":3300,"pages":[[FAN,VOLLEY],[STAFF,FAN],[WHEEL,DOUBLE,FAN]],"company":[[-6,0,1,3],[6,0,1,3]]},
	"Old Rush Hour":{"hp":2900,"pages":[[PULSE,VOLLEY],[DOUBLE,RUSH],[STAFF,PULSE,CROSS]],"company":[[-6,2,5,2],[6,2,6,2]]},
	"The Evening":{"hp":2300,"pages":[],"company":[]}}
const FALL_DEPTH = 8.5
var game
var kit
var cast = preload("res://game/saga_cast.gd").new()
var page = preload("res://game/saga_hud.gd").new()
var world = null
var active = false
var level = HUB
var wick

# Saved
var done = 0
var wallet = 0
var letters = 0
var falls = 0
var owned = []
var flags = {}
var checkpoint = ""
var best = {}
var queue_best = 0
var finished = false

# Chapter in progress
var earned = 0
var level_time = 0.0
var level_falls = 0
var arena = null
var wave = 0
var wave_delay = 0.0
var boss = null
var boss_phase = 0
var leaving = false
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

# Scenes
var lines = []
var line = 0
var shown = 0.0
var after = Callable()
var bark_text = ""
var bark_who = "wick"
var bark_time = 0.0
var bark_rest = 0.0

func setup(world_game):
	game = world_game
	kit = game.kit
	cast.kit = kit
	cast.game = game
	page.setup(self)

# --- Save and session -----------------------------------------------------

func exists():
	return game.config.get_value("story","started",false)

func save():
	var c = game.config
	for pair in [["started",true],["done",done],["wallet",wallet],["letters",letters],["falls",falls],["owned",owned],
		["level",level],["flags",flags.keys()],["checkpoint",checkpoint],["best",best],["queue",queue_best],["finished",finished],["earned",earned],["time",level_time],["slips",level_falls]]:
		c.set_value("story",pair[0],pair[1])
	game.save_failed = c.save(game.save_path)!=OK
	if not game.save_failed: game.last_save = 1.4

func read(key,fallback):
	return game.config.get_value("story",key,fallback)

func begin(resume):
	var here = 0
	done = clampi(read("done",0),0,5) if resume else 0
	wallet = maxi(0,read("wallet",0)) if resume else 0
	letters = read("letters",0) if resume else 0
	falls = read("falls",0) if resume else 0
	owned = Array(read("owned",[])) if resume else []
	best = read("best",{}) if resume else {}
	queue_best = read("queue",0) if resume else 0
	finished = read("finished",false) if resume else false
	if resume: here = clampi(read("level",HUB),HUB,mini(4,done))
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
	game.hollow.reset()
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
	leaving = false
	bark_time = 0
	level = index
	flags = {}
	checkpoint = ""
	earned = 0
	level_time = 0
	level_falls = 0
	if resume:
		for f in read("flags",[]): flags[f] = true
		checkpoint = read("checkpoint","")
		earned = read("earned",0)
		level_time = read("time",0.0)
		level_falls = read("slips",0)
	neutral()
	if world: world.free()
	world = World.new()
	add_child(world)
	world.setup(self)
	Levels.new().build(world,index)
	world.seal()
	if wick==null:
		wick = cast.make("wick",self)
		wick.turn = false
		wick.scale = Vector3.ONE*.56
	wick.show()
	game.spirit.spark.hide()
	game.camera.obstacles = []
	game.chapter = power()
	game.mode = "play"
	game.slot = 0
	respawn()
	game.attune(power(),false)
	save()
	var info = place()
	game.shout(info.name+"    •    "+info.sub,3.6)

func place():
	return Script_.CHAPTERS[level] if level>=0 else {"name":"The Waiting Room","sub":"Please take a ticket"}

func power():
	return Script_.CHAPTERS[level].power if level>=0 else mini(3,done)

func close():
	# Hand the scene back to the title screen.
	active = false
	Map.arenas.clear()
	game.battle.clear()
	if world: world.free()
	world = null
	arena = null
	boss = null
	flight = null
	bark_time = 0
	portraits_on(false)
	if wick: wick.hide()
	game.spirit.spark.show()
	game.camera.obstacles = game.island.blocks
	game.chapter = 0
	game.stage = 0
	game.quiet = false
	game.effects.last_band = -1.0
	game.sound.play_song(false)
	game.respawn()
	game.battle.clear()
	game.message_time = 0
	game.load_options()
	game.spirit.facing = Vector3(.38,0,.92)
	game.spirit.face = .38
	game.mode = "title"
	game.slot = 0
	game.fading = 0
	game.title_camera()
	game.camera.reset_physics_interpolation()

func spawn_point():
	if checkpoint!="":
		for item in world.props:
			if item.kind=="lantern" and item.id==checkpoint:
				return world.nearest(world.footing(item.p,item.p.y+.2),item.p+Vector3(0,0,1.7),.9)
	return world.spawn

func respawn():
	arena = null
	boss = null
	flight = null
	lines = []
	for a in world.arenas: a.ring.hide()
	world.dismiss_guests()
	for a in world.arenas: host(a)
	place_hero(spawn_point())
	game.health = max_hearts()
	game.battle.surge = 0
	game.battle.clear()
	game.quiet = true
	game.sound.play_song(false)
	game.invincible = 1.25
	game.fading = .48
	game.camera.reset_view()
	game.camera.orbit = maxf(game.camera.orbit,.34)
	game.camera.reach = maxf(game.camera.reach,8.4)
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()
	if wick:
		wick.position = wick_goal()
		wick.reset_physics_interpolation()

func place_hero(p):
	game.player.position = p
	game.spirit.position.y = 0
	game.spirit.facing = Vector3.FORWARD
	game.spirit.face = PI
	game.spirit.hurt = 0
	game.spirit.reset_pose()
	game.speed = Vector3.ZERO
	game.jump = 0
	game.jump_buffer = 0
	game.dash = 0
	game.dash_buffer = 0
	game.recovery = 0
	game.perfect_window = 0
	game.queued_cast = 0
	game.double_jump = false
	game.short_hop = false
	game.attack_buffer = false
	game.use_buffer = false
	game.hit_pause = 0
	game.blade.reset()
	stand = world.footing(p,p.y+.1)
	safe_plat = stand
	safe_point = p
	rooted = true
	coyote = .1
	game.player.reset_physics_interpolation()
	game.spirit.reset_physics_interpolation()

func max_hearts():
	return 5+int(owns("heart1"))+int(owns("heart2"))

func owns(id): return active and id in owned

func has(flag): return flags.has(flag)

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
	wallet += amount
	earned += amount
	game.sound.cue("seed",randf_range(1.35,1.55),-14)
	game.battle.pulse(p,"8ef6ff",1.3)

func find_letter(index,p):
	if not (letters>>index)&1: pay(10,p)
	letters |= 1<<index
	last_letter = index
	letter_time = 7.5
	game.sound.cue("chime",.9,-5)
	game.burst(p,"ffd28a",22,3)
	save()

func letter_count():
	var n = 0
	for i in 15: n += int((letters>>i)&1)
	return n

func smashed(tag):
	if tag=="crate" or has(tag): return
	for item in world.props:
		if item.kind=="crate" and item.on and item.tag==tag: return
	earn(tag,"Three very sorry crates" if tag=="crates" else "")

func light(item):
	checkpoint = item.id
	game.heal()
	game.heal()
	game.sound.cue_at("fire",item.p,1.2,-4)
	game.burst(item.p+Vector3.UP*1.6,"ffc24e",26,3)
	game.shout("Lantern lit",1.4)
	save()

func buy(index):
	var w = Script_.WARES[index]
	if w.id in owned: return
	if wallet<w.cost:
		game.sound.cue("warn",1.4,-12)
		bark("tock","You are %d seconds short. I counted twice, and got two answers."%(w.cost-wallet))
		return
	wallet -= w.cost
	owned.append(w.id)
	game.health = max_hearts()
	game.sound.cue("win",1.4,-10)
	bark("tock","Sold! There is a ninety-nine percent chance you will adore it.")
	save()

# --- Combat hooks ---------------------------------------------------------

func arena_index():
	return Map.STORY_BASE+maxi(0,world.arenas.find(arena)) if active else game.chapter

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
	return active and world.struck(center+Vector3.UP*.6,radius,el,facing)

func on_parry():
	if owns("thanks"): game.heal()
	if active and randf()<.4: bark("wick",Script_.PARRIES.pick_random())

func on_kill(foe):
	if not active: return
	pay(30 if foe.guardian else 2,foe.position+Vector3.UP)
	if foe.guardian:
		for other in game.battle.enemies: other.hp = 0
	if randf()<.16: bark("wick",Script_.CHEERS.pick_random())

func enter_arena(a):
	arena = a
	wave = 0
	game.quiet = false
	a.ring.show()
	game.sound.cue("warn",.7,-6)
	if a.intro!="" and not has("seen:"+a.intro):
		play(a.intro,spawn_wave)
	else: spawn_wave()

func queue_wave():
	var kinds = [0,1,4,5,6]
	var list = []
	for i in mini(7,2+floori(wave*.7)):
		var a = i*TAU/7+wave
		list.append([5*sin(a),5*cos(a),kinds[(i*3+wave)%mini(5,2+floori(wave*.5))],(i+wave)%4])
	return list

func spawn_wave():
	if arena==null: return
	var list = arena.waves[wave] if arena.id!="queue" else queue_wave()
	var index = arena_index()
	for e in list:
		var foe = Fuse.new() if e[2]==6 else Keeper.new()
		if e.size()>4: foe.theme = e[4]
		game.battle.enlist(foe,index,0 if e[2]==6 else e[2],e[3],arena.center+Vector3(e[0],0,e[1]))
		game.burst(foe.position+Vector3.UP,Map.COLORS[e[3]],14,2.6)
		if foe.guardian:
			boss = foe
			boss_phase = 0
			cast.dress(foe,arena.boss)
			var card = BOSSES[arena.boss]
			foe.maximum = card.hp
			foe.hp = card.hp
			if card.pages.size()>0: foe.guardian.arrange(card.pages)
			world.dismiss_guests()
			game.sound.play_song(true)
	if boss==null and arena.waves.size()>1 or arena.id=="queue":
		game.shout("Wave %d"%(wave+1) if arena.id=="queue" else "Wave %d of %d"%[wave+1,arena.waves.size()],1.4)

func wave_done():
	if arena==null: return
	wave += 1
	if arena.id=="queue":
		pay(3+wave,game.player.position+Vector3.UP)
		if wave>queue_best:
			queue_best = wave
			save()
	if arena.id=="queue" or wave<arena.waves.size():
		wave_delay = 1.1
		return
	var a = arena
	arena = null
	boss = null
	a.ring.hide()
	host(a)
	if a.id=="evening":
		if not world.props.any(func(q): return q.kind=="person" and q.who=="bombazine" and q.get("guest",false)): world.guest("bombazine",a.center+Vector3(-3.4,0,-1),PI/2)
	game.quiet = true
	game.heal()
	game.sound.play_song(false)
	game.sound.cue("win",1.15,-9)
	earn(a.id,"The hour breathes again" if a.boss else "Clear")
	if a.outro!="": play(a.outro,complete if a.id=="evening" else Callable())

# A champion with a face waits in the ring, and stays once the fight is over.
func host(a):
	if a.actor!="": world.guest(a.actor,a.center+Vector3(0,0,-4),0,true)

func boss_shift():
	boss_phase = boss.phase
	game.heal()
	var title = boss.guardian.name_tag
	for e in BOSSES[title].company:
		var foe = Fuse.new() if e[2]==6 else Keeper.new()
		game.battle.enlist(foe,arena_index(),0 if e[2]==6 else e[2],e[3],arena.center+Vector3(e[0],0,e[1]))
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
	if not Script_.SCENES.has(id):
		if then.is_valid(): then.call()
		return
	flags["seen:"+id] = true
	speak(Script_.SCENES[id],then)

func speak(list,then=Callable()):
	lines = list
	line = 0
	shown = 0
	after = then
	bark_time = 0
	game.battle.cancel_charge()
	game.blade.reset()
	game.speed = Vector3.ZERO
	game.mode = "talk"
	portraits_on(true)
	begin_line()

func begin_line():
	shown = 0
	var f = figure(lines[line][0])
	if f: f.talking = minf(3.4,lines[line][1].length()*.028)
	page.portrait(lines[line][0])

func advance():
	if lines.is_empty(): return
	if shown<lines[line][1].length():
		shown = lines[line][1].length()
		return
	line += 1
	if line>=lines.size(): end_scene()
	else:
		game.sound.cue("shift",1.5,-20)
		begin_line()

func end_scene():
	lines = []
	game.mode = "play"
	game.attack_buffer = false
	game.use_buffer = false
	game.invincible = maxf(game.invincible,.7)
	portraits_on(false)
	var then = after
	after = Callable()
	if then.is_valid(): then.call()

func portraits_on(value):
	page.show_viewport(value)

func bark(who,text,duration=4.2):
	if bark_rest>0 or not active or game.mode!="play": return
	bark_who = who
	bark_text = text
	bark_time = duration
	bark_rest = 2.0
	portraits_on(true)
	page.portrait(who)
	var f = figure(who)
	if f: f.talking = 1.8
	game.sound.cue("answer",cast.VOICE[who],-17)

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
	var text = lines[line][1]
	var was = int(shown)
	shown = minf(text.length(),shown+dt*48)
	if int(shown)/3!=was/3 and shown<text.length() and text[int(shown)]!=" ":
		game.sound.cue("tinkle",cast.VOICE[lines[line][0]]*randf_range(.92,1.1),-21)
	game.fading = maxf(0,game.fading-dt)
	world.tick(dt)
	tick_wick(dt)
	page.tick(dt)
	var hero = game.player.position
	var f = figure(lines[line][0])
	if f and f!=wick:
		var gap = Map.flat(f.global_position-hero)
		if gap.length()>.3: game.spirit.facing = gap.normalized()
	game.spirit.animate(dt,Vector3.ZERO,0,0)
	game.battle.animate(dt)
	if is_instance_valid(boss): boss.animate(dt)
	# A calm two-shot with the speaker and the hero in frame.
	var cam = game.camera
	var subject = f.global_position if f else hero+game.spirit.facing*2
	var axis = Map.flat(subject-hero).limit_length(9)
	if f==wick or axis.length()<.6: axis = game.spirit.facing*1.4
	var centre = hero+axis*.55+Vector3.UP*1.25
	var side = axis.normalized().cross(Vector3.UP)
	var goal = centre+side*(3.1+axis.length()*.55)-axis.normalized()*(2.0+axis.length()*.2)+Vector3.UP*1.35
	var k = 1-exp(-dt*4.2)
	cam.position = cam.position.lerp(goal,k)
	var look = cam.global_transform.looking_at(centre-Vector3.UP*.55,Vector3.UP).basis
	cam.quaternion = cam.quaternion.slerp(look.get_rotation_quaternion(),k)

# --- Moving ---------------------------------------------------------------

func grounded(): return rooted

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
	return p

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
		else:
			rooted = false
			stand = null
			game.jump = 0
	if not rooted:
		coyote = maxf(0,coyote-dt)
		var before = feet
		feet += (game.jump-11.75*dt)*dt
		game.jump = maxf(-24.0,game.jump-dt*23.5)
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
					game.sound.step(4,pos,true,game.speed.length())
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
	falls += 1
	level_falls += 1
	if game.health>1: game.health -= 1
	game.sound.cue("fall",1.3,-8)
	var hearts = game.health
	place_hero(world.nearest(safe_plat,safe_point,1.0) if safe_plat else spawn_point())
	game.health = hearts
	game.invincible = 1.6
	game.fading = .4
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()
	if power()==3 and game.element!=3 and not owns("sky"): bark("wick","WIND! The purple one! It jumps twice! I keep SAYING!")
	else: bark("wick",Script_.FALLS[falls%Script_.FALLS.size()]%falls)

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

func wick_goal():
	var s = game.spirit
	var right = Map.flat(s.facing).cross(Vector3.UP).normalized()
	return game.player.position+Vector3.UP*(s.position.y+.72)+right*(-1.0 if game.mode=="talk" else .95)-s.facing*(-.35 if game.mode=="talk" else .45)

func tick_wick(dt):
	if wick==null: return
	wick.position = wick.position.lerp(wick_goal(),1-exp(-dt*6.5))
	var look = Map.flat(game.player.position-wick.position) if game.mode=="talk" else game.spirit.facing
	if look.length()>.1: wick.rotation.y = lerp_angle(wick.rotation.y,atan2(look.x,look.z),1-exp(-dt*7))
	wick.tick(dt)

func tick(dt):
	level_time += dt
	bark_time = maxf(0,bark_time-dt)
	bark_rest = maxf(0,bark_rest-dt)
	letter_time = maxf(0,letter_time-dt)
	if bark_time<=0: portraits_on(false)
	else: page.tick(dt)
	tick_wick(dt)
	if flight: return
	if arena:
		if wave_delay>0:
			wave_delay -= dt
			if wave_delay<=0: spawn_wave()
		if is_instance_valid(boss) and boss.phase!=boss_phase: boss_shift()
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
			play(item.id)
			return
		if item.kind=="finish" and item.p.distance_to(hero)<1.5:
			use(item)
			return

func use(item):
	match item.kind:
		"person":
			if level==HUB: chat(item)
			elif item.scene!="": play(item.scene)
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
		"finish":
			if leaving: return
			leaving = true
			play("end%d"%(level+1),complete)

func interact():
	if flight or arena: return
	var found = world.usable()
	if found: use(found[0])

func chat(item):
	if item.who=="wick": return
	var pages = Script_.CHAT[item.who]
	var list = pages[mini(done,pages.size()-1)]
	var n = item.get("spoken",0)
	item.spoken = n+1
	speak([[item.who,list[n%list.size()]]])

func complete():
	var i = level
	var key = str(i)
	var old = best.get(key,{})
	var stars = medals()
	for j in 3:
		if stars[j] and not old.get("star%d"%j,false): pay(15,game.player.position+Vector3.UP)
	best[key] = {"time":minf(level_time,old.get("time",INF)),"falls":mini(level_falls,old.get("falls",9999)),"seconds":maxi(earned,old.get("seconds",0)),
		"star0":true,"star1":stars[1] or old.get("star1",false),"star2":stars[2] or old.get("star2",false)}
	done = maxi(done,i+1)
	if i==4: finished = true
	flags = {}
	checkpoint = ""
	game.sound.cue("win")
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
	var closing = level==4 and finished and not read("epilogue",false)
	enter(HUB)
	if closing:
		game.config.set_value("story","epilogue",true)
		play("epilogue")
		save()

func track():
	# Regional score for the hour: see audio.gd.
	return [5,2,3,4,6][level] if level>=0 else 3

const HORIZON = {-1:"ffcf9c",0:"ffc3b4",1:"fff0c2",2:"ffc98f",3:"8f9bc4",4:"5a3f86"}
const ZENITH = {-1:"5b4a9c",0:"7d86d8",1:"2f8fe0",2:"b0713f",3:"39406f",4:"150f33"}
const AMBIENT = {-1:"ffe0c9",0:"ffd9e2",1:"fff4dc",2:"ffe3bd",3:"b9c4ea",4:"b2a2ee"}

func paint_sky(fx):
	if fx.last_band==100+level: return
	fx.last_band = 100+level
	fx.palette.set_shader_parameter("horizon",Color(HORIZON[level]))
	fx.palette.set_shader_parameter("zenith",Color(ZENITH[level]))
	fx.palette.set_shader_parameter("dusk",{3:.35,4:1.0}.get(level,0.0))
	game.island.environment.ambient_light_color = Color(AMBIENT[level])

# --- Menus and input ------------------------------------------------------

func menu_items(mode):
	match mode:
		"story": return ["Continue story","Start the story over","Back to title"]
		"story_confirm": return ["Keep my story","Erase and start over"]
		"shop":
			var list = []
			for w in Script_.WARES: list.append(w.name)
			return list+["Leave the counter"]
		"tally": return ["On to the Waiting Room","Play this hour again"]
	return []

func activate(choice):
	match choice:
		"The Missing Tuesday":
			if exists(): game.mode = "story"
			else: begin(false)
		"Continue story": begin(true)
		"Start the story over": game.mode = "story_confirm"
		"Keep my story": game.mode = "story"
		"Erase and start over":
			game.config.set_value("story","epilogue",false)
			begin(false)
		"Back to title": game.mode = "title"
		"Return to lantern":
			game.mode = "play"
			respawn()
		"Leave for the Waiting Room": enter(HUB)
		"Save and return to title":
			save()
			close()
		"Leave the counter": game.mode = "play"
		"On to the Waiting Room": to_hub()
		"Play this hour again": enter(level)
		_:
			if game.mode=="shop":
				for i in Script_.WARES.size():
					if Script_.WARES[i].name==choice:
						game.slot = i
						buy(i)
						return true
			return false
	return true
