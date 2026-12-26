extends SceneTree
## The story's late additions to a fight: umbrellas, ink, crowns, reworked
## weapons, a helping hand, and how the hero carries all of it.
const PATH = "user://test-fights.cfg"
const Arsenal = preload("res://game/arsenal.gd")
const Map = preload("res://game/chart.gd")
var checks = 0
var failed = 0
var g

func check(ok,what):
	checks += 1
	if not ok:
		failed += 1
		print("FAIL ",what)

func _initialize(): run.call_deferred()

func ticks(n):
	for i in n:
		g._physics_process(1/60.0)

func ring():
	# The ring only opens when a wave falls, so it is swept rather than beaten.
	g.saga.arena = g.saga.world.arenas[0]
	g.battle.clear()
	g.saga.spills.clear()
	g.saga.wave = 0
	g.saga.wave_delay = 0
	g.health = 5
	g.invincible = 0
	g.blade.reset()
	g.saga.place_hero(g.saga.arena.center)
	g.spirit.facing = Vector3.FORWARD
	g.spirit.face = PI

func foe(role,x,z,late=false):
	var f = g.saga.summon([x,z,role,2]+(["late"] if late else []))
	f.state = "rest"
	f.timer = 99
	return f

func strokes(n):
	# Press until n strokes have landed.
	for i in n*40:
		if g.blade.step<0: g.blade.press()
		ticks(1)
		if g.blade.step==n-1 and g.blade.landed: return true
	return false

# Whoever is beaten comes to pieces, and the pieces do not stay.
func pieces():
	var w = g.flair.wreck
	var Foe = load("res://game/foe.gd")
	for role in Foe.ROLES:
		ring()
		w.sweep()
		var f = foe(role,0,-3)
		ticks(40)
		if not is_instance_valid(f): continue
		f.hp = 0
		f.last_blow = Vector3.FORWARD
		ticks(1)
		var name_ = Foe.ROLES[role][0]
		check(w.pieces.size()>=5 and w.pieces.size()<=w.ROOM,"%s comes to pieces (%d)"%[name_,w.pieces.size()])
		var near = w.pieces.all(func(e): return e.body.global_position.distance_to(g.saga.arena.center)<12)
		check(near,"%s breaks where it stood"%name_)
		var hulls = w.pieces.all(func(e): return e.body.get_child(0).shape.points.size()>=4)
		check(hulls,"every piece of %s has a shape to land on"%name_)
	check(w.stages.size()>0 and w.stages[0].body.get_child_count()>0,"there is a floor for them to land on")
	g.saga.arena = g.saga.world.arenas[0]
	for i in 260: w.tick(1/60.0)
	check(w.pieces.is_empty() and w.stages.is_empty(),"nothing is left on the floor")
	for title in ["The Second Hand","The Gnomon","The Hush","The Procession","The Minute Hand","The Omission","The Hour Hand"]:
		var who = load("res://game/champion.gd").LOOKS[title][0]
		check(w.cut("boss_"+who).size()>=12,"%s comes in pieces too"%title)
	check(w.cut("foe_fuse").size()>=5,"so does a walking bomb")
	# However many fall at once, the floor stays readable, and a slow computer gets less.
	g.battle.clear()
	for low in [false,true]:
		g.low = low
		w.sweep()
		for i in 9:
			var joints = {}
			w.fall_apart("foe_knight",joints,1.0,Vector3.ZERO,g.saga.arena.center)
		check(w.pieces.size()<=(w.ROOM_LOW if low else w.ROOM),"the pile has a limit (%d)"%w.pieces.size())
	g.low = false
	# A held breath holds them too.
	w.sweep()
	w.fall_apart("foe_doll",{},1.0,Vector3.ZERO,g.saga.arena.center)
	w.tick(1/60.0)
	w._physics_process(1/60.0)
	check(w.pieces.all(func(e): return not e.body.freeze),"pieces fall while the game runs")
	w._physics_process(1/60.0)
	check(w.pieces.all(func(e): return e.body.freeze),"and hold still when it stops")
	w.tick(1/60.0)
	w._physics_process(1/60.0)
	check(w.pieces.all(func(e): return not e.body.freeze),"then go on falling")
	w.sweep()
	check(w.pieces.is_empty(),"a new place starts clean")

# An hourglass broken in a fight leaves its minute on the floor.
# Behind a jar at the rim, walking in: round one, through a row of them.
func crockery():
	for row in [[0.0],[-.45,.45],[-.8,0.0,.8]]:
		ring()
		var w = g.saga.world
		var a = g.saga.arena
		for j in w.jars.duplicate(): if Map.flat(j.foot-a.center).length()<a.radius+2: w.smash(j,Vector3.FORWARD)
		for x in row: w.urn(a.center+Vector3(x,0,a.radius-1.15),1,0.0,1.0)
		var had = w.jars.size()
		foe(0,0,-9)
		g.player.position = a.center+Vector3(0,0,a.radius-.56)
		g.camera.follow(.01,g.player.position,0,false,false,true)
		var took = 0
		walk(KEY_W,true)
		while took<150 and g.player.position.z>a.center.z+a.radius-2.4:
			g.camera.yaw = 0
			g.camera.heading = 0
			g.health = 5
			ticks(1)
			took += 1
		walk(KEY_W,false)
		check(took<110,"%d jars do not hold anybody up (%.2f s, %d broken)"%[row.size(),took/60.0,had-w.jars.size()])
		if row.size()==1: check(w.jars.size()==had,"one is walked round, not over")

func walk(key,on):
	var e = InputEventKey.new()
	e.physical_keycode = key
	e.pressed = on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func minutes():
	ring()
	var w = g.saga.world
	var a = g.saga.arena
	w.urn(a.center+Vector3(a.radius-1.2,0,0),2,0.0,1.0)
	var glass = [w.jars.back()]
	w.smash(glass[0],Vector3.FORWARD)
	check(w.lulls.size()==1,"its minute is let out")
	var l = w.lulls[0]
	check(Map.flat(l.p-a.center).length()<=a.radius,"inside the ring")
	check(w.slack(l.p)<.5 and w.slack(l.p+Vector3(9,0,0))==1.0,"time is slow there and nowhere else")
	var near = foe(0,0,-2)
	var far = foe(0,0,-2)
	near.position = l.p
	far.position = l.p+Vector3(8,0,0)
	check(g.battle.own_pace(near,.016,.016)<g.battle.own_pace(far,.016,.016)*.5,"whoever is in it is slower")
	for i in 60*6: w.tick_lulls(1/60.0)
	check(w.lulls.is_empty() and w.slack(l.p)==1.0,"and then it is over")
	for i in 5: w.let_out(a.center)
	check(w.lulls.size()<=3,"no more than three at once")
	g.saga.arena = null
	for i in 40: w.tick_lulls(1/60.0)
	check(w.lulls.is_empty(),"none is left when the fight is")
	# Run into the crockery and you see stars.
	ring()
	w.urn(g.saga.arena.center+Vector3(5,0,0),0,0.0,1.0)
	var jar = [w.jars.back()]
	var f = foe(0,0,-2)
	ticks(30)
	f.position = jar[0].foot+Vector3(.4,0,0)
	f.lift = 0.0
	f.state = "charge"
	w.jar_clock = 0
	w.mind_the_jars(.1)
	check(not jar[0].on and f.dazed>0,"a foe that charges into a jar is dazed")

# Without a sound card nobody hears that a sound is missing.
# A champion is put back together, looked at once, and only then begins.
func presented():
	var s = g.saga
	var a = s.world.arenas.filter(func(q): return q.get("boss","")!="")[0]
	for foe in g.battle.enemies.duplicate(): foe.queue_free()
	g.battle.enemies.clear()
	s.sheets.erase(a.boss)
	s.place_hero(a.center+Vector3(0,0,4.6))
	s.enter_arena(a)
	while s.boss==null and not s.understudies.is_empty(): s.admit(true)
	check(g.camera.sitter!=null,"a champion is looked at the first time")
	if s.boss==null: return
	var figure = s.boss.get_meta("figure")
	check(not figure.body.visible,"it starts in pieces")
	var began = false
	for i in 162:
		g.health = 5
		ticks(1)
		if g.camera.sitter and s.boss.state!="idle" and s.boss.state in ["tell","charge","cast"]: began = true
	check(not began,"it does not begin while it is being looked at")
	ticks(12)
	check(figure.body.visible and not g.flair.wreck.returning.any(func(r): return is_same(r.key,figure)),"it is whole when it begins, and its pieces are gone")
	check(g.camera.sitter==null and g.camera.portrait==0,"the lens goes back to the hero")
	var away = g.camera.position.distance_to(g.player.position)
	check(away<18,"and is where it belongs, %.1f away"%away)
	s.arena = null
	s.boss.queue_free()
	g.battle.enemies.clear()
	s.boss = null
	s.enter_arena(a)
	while s.boss==null and not s.understudies.is_empty(): s.admit(true)
	check(g.camera.sitter==null,"a second try goes straight to the fight")
	if s.boss:
		s.boss.phase = s.boss.guardian.phase_count-1
		s.boss_phase = s.boss.phase
		s.boss.hp = 1
		s.boss.dazed = 0
		s.boss.guardian.watching = false
		s.boss.take_hit(9999,s.boss.weak,Vector3.FORWARD)
		ticks(10)
		check(g.camera.sitter!=null and g.camera.sitter.fallen and g.camera.sitter.title==a.boss,"and one more look when it falls")
		check(s.report!=null and s.report.title=="The hour moves again","it is said what that did")
		var words = s.report.left
		for i in 40:
			ticks(1)
			s.dirge._physics_process(1/60.0)
		check(s.report.left>=words-.05 and s.dirge.cheer==0 and not s.dirge.dial.visible,"what there is to say waits for that, and so does the dial")
		ticks(170)
		check(g.camera.sitter==null and s.farewells.is_empty(),"then it is in pieces, and the lens is back")
		for i in 60: s.dirge._physics_process(1/60.0)
		check(s.dirge.dial.visible and s.dirge.paint.get_shader_parameter("way")==1.0,"the dial goes the right way round")
		for i in 150: s.dirge._physics_process(1/60.0)
		check(not s.dirge.dial.visible and s.dirge.cheer<0,"and goes out by itself")
	s.arena = null
	if s.boss: s.boss.queue_free()
	g.battle.enemies.clear()
	s.boss = null

func cues():
	var seek = RegEx.create_from_string("cue(?:_at)?\\(\"([a-z_/0-9]+)\"([^,)]*)")
	var also = RegEx.create_from_string("\"([a-z_/0-9]+)\"")
	var missing = []
	for file in Array(DirAccess.get_files_at("res://game")).map(func(q): return "res://game/"+q)+["res://grove.gd"]:
		if not file.ends_with(".gd"): continue
		for hit in seek.search_all(FileAccess.get_file_as_string(file)):
			if hit.get_string(2).begins_with("+") or hit.get_string(1).ends_with("_") or hit.get_string(1).ends_with("/"): continue
			var names = [hit.get_string(1)]
			if " else " in hit.get_string(2):
				for more in also.search_all(hit.get_string(2).get_slice(" else ",1)): names.append(more.get_string(1))
			for id in names:
				if not g.sound.clips.has(id) and not g.sound.TAKES.has(id): missing.append(file.get_file()+":"+id)
	check(missing.is_empty(),"every sound that is asked for exists "+str(missing))

func run():
	DirAccess.remove_absolute(PATH)
	g = load("res://grove.tscn").instantiate()
	g.save_path = PATH
	root.add_child(g)
	g.set_physics_process(false)
	g.options.level = 1
	g.saga.begin(false)
	g.saga.done = 6
	g.saga.enter(0)
	g.saga.arms = [0,1,2,3]
	g.chapter = 3
	var a = g.saga.world.arenas[0]
	g.saga.place_hero(a.center)
	for i in 6: ticks(1)
	check(g.saga.arena!=null,"the ring closes")
	umbrella()
	ink()
	crown()
	weapons()
	bench()
	mercy()
	acting()
	champions()
	residents()
	pieces()
	minutes()
	crockery()
	falling()
	cues()
	presented()
	floating()
	manners()
	price()
	throws()
	print("%d fight checks, %d failed"%[checks,failed])
	g.free()
	DirAccess.remove_absolute(PATH)
	quit(1 if failed else 0)

# Four enemies round somebody who stands still: they speak one after the other.
func manners():
	for mix in [[1,8,9,8],[13,9,1,14],[16,18,8,5]]:
		ring()
		g.saga.turns.reset()
		var all = []
		for i in 4: all.append(foe(mix[i],sin(i*TAU/4)*5,cos(i*TAU/4)*5))
		for f in all:
			f.timer = .1
			f.hp = 9999
			f.maximum = 9999
		var before = g.saga.turns.spoken
		var most = 0
		var spoke = {}
		for i in 60*24:
			g.health = 5
			g.invincible = 0
			g.saga.wave_delay = 9
			ticks(1)
			var now = all.filter(func(f): return is_instance_valid(f) and g.saga.turns.speaking(f))
			most = maxi(most,now.size())
			for f in now: spoke[f.role] = true
		check(most==1,"only one of %s attacks at a time (%d)"%[mix,most])
		check(g.saga.turns.spoken-before>=5,"%s still keep the pressure up (%d)"%[mix,g.saga.turns.spoken-before])
		check(spoke.size()>=2,"%s take turns (%d kinds)"%[mix,spoke.size()])

# What a mistake costs, and what it does not give back.
func price():
	for level in 3:
		g.options.level = level
		ring()
		var brute = foe(8,0,-3)
		g.health = 5
		g.invincible = 0
		g.hurt_player(brute.position,brute)
		var lost = 5-g.health
		check(lost==([1,2,2][level] if brute.heavy_blow() else 1),"difficulty %d: a blow from the brute takes %d"%[level,lost])
		# On its own from here: a second blow would end the fight.
		g.battle.clear()
		var left = g.health
		for i in 60*6:
			g.saga.wave_delay = 9
			ticks(1)
		check(g.health<=left,"difficulty %d: hearts do not come back by waiting"%level)
	g.options.level = 1

# Going down is said once, clearly, and leaves nothing behind.
func falling():
	for el in 4:
		ring()
		g.saga.arms = [0,1,2,3]
		g.element = el
		ticks(3)
		var foe = g.battle.enemies.filter(func(e): return e.hp>0)[0] if g.battle.enemies.any(func(e): return e.hp>0) else null
		if foe: foe.trace.show()
		g.health = 0
		g.mode = "lost"
		var d = g.saga.dirge
		for i in 60:
			ticks(1)
			d._physics_process(1/60.0)
		check(d.on and d.dial.visible and is_instance_valid(d.left) and d.left.visible,"%d: the dial opens and the weapon stands in the floor"%el)
		check(foe==null or not foe.trace.visible,"%d: nothing is about to land any more"%el)
		check(g.spirit.fallen==1 and g.spirit.body.position.y<g.spirit.SEAT.y-.2,"%d: down on one knee"%el)
		check(not g.blade.hand.visible and not g.blade.sheath.visible,"%d: and no second weapon"%el)
		g.activate("Retry checkpoint")
		ticks(2)
		d._physics_process(1/60.0)
		check(g.mode=="play" and not d.on and not d.dial.visible and d.left==null,"%d: all of it is gone at the lantern"%el)
		check(g.blade.back[el].visible or g.blade.hand.visible,"%d: with the weapon back"%el)
		check(absf(g.camera.fov-54)<8 and g.spirit.fallen==0,"%d: and the lens where it was"%el)

# Words off a blow never pile up, however much happens in the same place.
func floating():
	ring()
	var ahead = -g.camera.global_basis.z
	var p = g.camera.global_position+ahead*8
	g.battle.numbers.clear()
	for t in ["Bloom","Dazed","Folded","48!","Dazed","Parry","120!","Full stop","30","Dazed","Found you"]: g.battle.numbers.append({"pos":p,"text":t,"life":.8,"strong":true})
	for pass_ in 2:
		var taken = []
		for i in range(g.battle.numbers.size()-1,-1,-1): g.hud.berth(g.battle.numbers[i],taken)
		var clash = 0
		for i in taken.size():
			for j in i: if absf(taken[i].x-taken[j].x)<taken[i].wide+taken[j].wide and absf(taken[i].y-taken[j].y)<25: clash += 1
		var said = taken.map(func(r): return r.word).filter(func(w): return w!="")
		check(clash==0,"nothing is printed over anything else")
		check(said.size()<=3 and said.size()>0 and said[0]=="Found you","three words at most, the newest first")
		check(said.count("Dazed")<=1,"no word is said twice in one spot")
		check(taken.size()>said.size(),"the numbers still show")
	g.battle.numbers.append({"pos":p+g.camera.global_basis.x*2,"text":"Dazed","life":.8,"strong":true})
	g.battle.numbers = g.battle.numbers.filter(func(n): return n.has("lost"))
	var late = []
	for n in g.battle.numbers: g.hud.berth(n,late)
	check(late.is_empty(),"what was dropped does not come back")
	g.battle.numbers.clear()

# One idea each, and the trick that beats it.
func residents():
	for role in range(13,20):
		ring()
		var one = foe(role,0,-4)
		one.timer = .1
		var hurt = 0
		var seen = {}
		for i in 60*16:
			g.health = 5
			ticks(1)
			seen[one.state] = true
			if g.health<5: hurt += 1
			g.invincible = 0 if hurt==0 else 9
			if one.hp<=0: break
		check(hurt>0,"%s can hurt somebody who stands still"%one.ROLES[role][0])
		check(seen.has("tell") or seen.has("mound"),"%s warns first"%one.ROLES[role][0])
		check(one.position.is_finite() and one.model!=null,"%s stays whole"%one.ROLES[role][0])
	ring()
	var toast = foe(13,0,-5)
	toast.state = "reload"
	toast.timer = 9
	var hp = toast.hp
	toast.take_hit(20,0,Vector3.FORWARD)
	check(hp-toast.hp>=30,"a toaster is open while it reloads")
	ring()
	var pot = foe(14,0,-4)
	for i in 3: pot.take_hit(4,1,Vector3.FORWARD)
	check(pot.dazed>0 and pot.heat==0,"water puts the kettle out")
	ring()
	var worm = foe(15,0,-1.6)
	worm.state = "under"
	worm.timer = 2
	hp = worm.hp
	g.blade.contact(g.player.position,3,PI,20,false,"cut")
	check(worm.hp==hp and g.blade.target()!=worm,"nobody cuts a worm through the floor")
	g.blade.contact(g.player.position,3,PI,20,true,"quake")
	check(worm.hp<hp and worm.dazed>0 and worm.sunk==0,"a blow to the ground shakes it out")
	ring()
	var bird = foe(16,0,-6)
	bird.state = "inhale"
	bird.timer = 1.5
	var before = g.player.position
	ticks(60)
	check((g.player.position-before).dot(bird.position-before)>1.0,"the weathercock draws the hero in")
	bird.timer = 0
	bird.state = "gust"
	ticks(30)
	check(bird.state=="dizzy","and makes itself dizzy")
	ring()
	var dark = foe(17,0,-2)
	dark.state = "dark"
	dark.timer = 9
	hp = dark.hp
	dark.take_hit(20,0,Vector3.FORWARD)
	check(dark.hp==hp,"nobody hits what is not there")
	dark.show_tell(.7)
	dark.take_hit(10,0,Vector3.FORWARD)
	check(dark.dazed>0 and dark.hp<hp,"but it must light its candle to strike")
	ring()
	var paper = foe(18,0,-4)
	var crowd = g.battle.enemies.size()
	paper.take_hit(int(paper.maximum*.6),paper.affinity,Vector3.FORWARD)
	check(g.battle.enemies.size()==crowd+1 and paper.half and g.battle.enemies.back().half,"a paper doll comes in two")
	g.battle.enemies.back().take_hit(int(paper.maximum*.2),paper.affinity,Vector3.FORWARD)
	check(g.battle.enemies.size()==crowd+1,"and only in two")
	ring()
	var clock = foe(19,0,-4)
	var ally = foe(0,3,-6)
	ally.timer = 10
	ticks(60)
	check(ally.timer<8.6,"everybody hurries beside a metronome")
	clock.timer = 99
	clock.chime()
	g.health = 5
	g.invincible = 0
	g.spirit.position.y = 1.5
	for i in 90:
		g.spirit.position.y = 1.5
		clock.spread(1/60.0)
	check(g.health==5 and clock.hoops.is_empty(),"its ring passes under a jump")
	clock.chime()
	g.spirit.position.y = 0
	for i in 90: clock.spread(1/60.0)
	check(g.health==4,"and not under a pair of boots")
	ring()

func umbrella():
	ring()
	var ward = foe(0,2,-3)
	var bare = ward.hp
	ward.take_hit(20,0,Vector3.FORWARD)
	bare -= ward.hp
	var holder = foe(11,3,-4)
	check(holder.sheltering() and ward.covered(),"an open umbrella covers its neighbour")
	var before = ward.hp
	ward.take_hit(20,0,Vector3.FORWARD)
	check(before-ward.hp<bare*.5,"covered foes shrug most of it off")
	before = holder.hp
	holder.take_hit(20,0,Vector3.FORWARD)
	check(before-holder.hp>=20,"whoever holds the umbrella is not covered")
	holder.interrupt()
	check(holder.folded>0 and not ward.covered(),"a heavy blow folds it")
	holder.stagger = 0
	for i in 200: holder.folded = maxf(0,holder.folded-1/60.0)
	check(ward.covered(),"and it opens again")
	holder.position = ward.position+Vector3(6,0,0)
	check(not ward.covered(),"it only reaches so far")

func ink():
	ring()
	var s = g.saga.spills
	var p = g.player.position
	s.pour(p)
	ticks(20)
	check(s.wading() and s.drag()<1,"ink drags at the feet")
	var hearts = g.health
	ticks(70)
	check(g.health==hearts-1,"standing in it costs a heart")
	g.health = 5
	g.invincible = 0
	s.clear()
	s.pour(p+Vector3(3,0,0))
	ticks(90)
	check(g.health==5 and not s.wading(),"ink elsewhere is harmless")
	for el in 4:
		s.clear()
		s.pour(p+Vector3(0,0,-3))
		var near = foe(0,0,-3)
		near.position = p+Vector3(0,0,-3)
		var hp = near.hp
		ticks(1)
		s.touch(p+Vector3(0,0,-3),.5,el,Vector3.FORWARD)
		if el==0:
			check(s.pools.size()==1 and s.pools[0].fire>0,"fire lights ink")
			for i in 40: s.tick(1/60.0)
			check(near.hp<hp,"burning ink hurts whoever stands in it")
			g.player.position = p+Vector3(0,0,-3)
			check(not s.wading(),"the hero's own fire is friendly")
			g.player.position = p
		else: check(s.pools.is_empty(),"%s clears ink"%Map.ELEMENTS[el])
		if el==3: check(near.hp<hp,"wind throws ink at them")
		near.hp = 0
	ring()
	var pot = foe(12,0,-6)
	pot.timer = 0
	var seen = false
	for i in 200:
		ticks(1)
		g.invincible = 1
		if not s.pools.is_empty(): seen = true
	check(seen,"an inkwell improves the floor")
	s.clear()
	pot.bow_out()
	check(s.pools.size()==1,"and leaves a puddle when it goes")
	g.saga.respawn()
	check(s.pools.is_empty(),"a fresh start is a dry one")
	g.saga.place_hero(g.saga.world.arenas[0].center)
	ticks(4)

func crown():
	ring()
	var plain = foe(9,-3,-3)
	var late = foe(9,3,-3,true)
	check(late.elite and late.hp>plain.hp*1.7,"a crowned foe has the stamina for it")
	late.state = "tell"
	late.interrupt(true)
	check(late.state=="tell","it does not flinch at one answer")
	late.interrupt(true)
	late.interrupt(true)
	check(late.state!="tell","the third one tells")
	plain.state = "tell"
	plain.interrupt()
	check(plain.state=="tell","a sword does not stop a blow that is on its way")
	plain.interrupt(true)
	check(plain.state=="rest","a parry does")
	late.take_hit(int(late.maximum*.6),late.affinity,Vector3.ZERO)
	check(late.furious,"half way down it starts to hurry")
	var purse = g.saga.wallet
	g.saga.on_kill(late)
	check(g.saga.wallet>=purse+12,"and it pays better")

# What is thrown leaves the hand, when the hand lets go of it, and not before.
func throws():
	var b = g.battle
	var s = g.spirit
	var hurl = s.hurl
	for armed in [true,false]: for el in 4: for beat in [1,2,3]:
		ring()
		g.attune(el,false)
		g.blade.drawn = 2.6 if armed else 0.0
		ticks(2)
		b.cooldown = 0
		b.combo = beat-1
		b.chain_time = 1.0
		var label = "%s %d, %s"%[Map.ELEMENTS[el],beat,"armed" if armed else "bare hands"]
		g.attack_buffer = true
		ticks(1)
		check(b.shots.is_empty() and hurl.order!=null,"%s: the press only winds up"%label)
		var n = 0
		var back = INF
		while b.shots.is_empty() and n<20:
			ticks(1)
			n += 1
			var way = s.wrists[1 if hurl.side>0 else 0].global_position-s.arms[1 if hurl.side>0 else 0].global_position
			back = minf(back,way.dot(s.facing))
		check(n>=3 and n<=9,"%s: it takes a moment and no more (%d)"%[label,n])
		check(hurl.phase()>=.99 and hurl.phase()<1.3,"%s: it goes on the release (%.2f)"%[label,hurl.phase()])
		if b.shots.is_empty(): continue
		var shot = b.shots.filter(func(q): return q.primary)[0]
		var palm = hurl.spot(s,g.blade.armed())
		var gap = shot.node.position-palm
		check((gap-gap.project(shot.direction)).length()<.12 and gap.dot(shot.direction)<.62,"%s: from the hand itself (%.2f)"%[label,gap.length()])
		var j = 1 if hurl.side>0 else 0
		var reach = s.wrists[j].global_position-s.arms[j].global_position
		check(reach.dot(s.facing)>.34,"%s: with the arm out (%.2f)"%[label,reach.dot(s.facing)])
		check(reach.dot(s.facing)-back>.22,"%s: after going back for it (%.2f)"%[label,back])
		# It comes to rest without a jump.
		var last = hurl.held(s,j)
		var jump = 0.0
		while hurl.on:
			ticks(1)
			if hurl.phase()>1.5: jump = maxf(jump,hurl.held(s,j).distance_to(last))
			last = hurl.held(s,j)
		ticks(1)
		check(maxf(jump,hurl.held(s,j).distance_to(last))<.20,"%s: and settles (%.2f)"%[label,jump])
	# Whatever cuts it short, nothing is lost and nothing goes twice.
	for cut in ["dodge","strike"]:
		ring()
		g.attune(0,false)
		b.cooldown = 0
		g.attack_buffer = true
		ticks(1)
		if cut=="dodge": g.dodge()
		else: g.blade.press()
		ticks(2)
		check(b.shots.size()==1 and hurl.order==null,"a %s lets it go at once"%cut)
		ticks(4)
		check(b.shots.size()<=1,"and only once")
	ring()
	b.cooldown = 0
	g.attack_buffer = true
	ticks(1)
	ring()
	ticks(12)
	check(b.shots.is_empty(),"a fight that is over throws nothing")
	# Holding the key is as fast as it ever was.
	for el in 4:
		ring()
		g.attune(el,false)
		b.cooldown = 0
		var thrown = 0
		var seen = {}
		for i in 240:
			g.attack_buffer = true
			ticks(1)
			for q in b.shots: if q.primary and not seen.has(q.id): seen[q.id] = true
		thrown = seen.size()
		var round_ = b.SHOTS[el][3]*(.88+.84+1.32)
		check(absf(thrown-4.0/round_*3)<=2.0,"%s keeps its pace (%d in four seconds, %.1f before)"%[Map.ELEMENTS[el],thrown,4.0/round_*3])
	ring()
	g.battle.surge = 1.0
	b.nova()
	ticks(3)
	check(hurl.on and hurl.both,"the whole body gives the great one")
	ticks(50)
	check(not hurl.on,"and gets over it")

func weapons():
	var s = g.saga
	for arm in 4:
		for kind in 2:
			ring()
			g.attune(arm,false)
			s.forms = [-1,-1,-1,-1]
			s.forms[arm] = kind
			g.blade.arm()
			check(g.blade.tool==arm and g.blade.form()==kind,"%s is worn"%Arsenal.FORMS[arm][kind][0])
			var far = 4.9 if arm==1 and kind==1 else (4.5 if arm==1 else 1.9)
			var f = foe(8,0,-far)
			f.hp = 4000
			f.maximum = 4000
			var hp = f.hp
			match [arm,kind]:
				[0,0]:
					check(strokes(4),"four strokes")
					ticks(20)
					check(s.spills.pools.any(func(p): return p.fire>0),"Long Flame leaves fire")
				[0,1]:
					g.blade.begin()
					g.blade.crisp = true
					var shots = g.battle.shots.size()
					for i in 12: ticks(1)
					check(g.battle.shots.size()>shots,"Second Spark throws one")
				[1,0]:
					var weed = foe(0,0,-6)
					weed.hp = 900
					var gap = weed.position.distance_to(g.player.position)
					g.blade.signature(g.player.position)
					check(weed.position.distance_to(g.player.position)<gap-2,"Undertow pulls")
				[1,1]:
					g.blade.chase = 0
					f.position = g.player.position+Vector3(0,0,-far)
					g.spirit.facing = Vector3.FORWARD
					var hits = g.blade.contact(g.player.position,3.6+1.1,.36,20,false,"cut")
					var reached = hp-f.hp
					hp = f.hp
					f.position = g.player.position+Vector3(0,0,-2.0)
					g.blade.contact(g.player.position,3.6+1.1,.36,20,false,"cut")
					check(hits>0 and reached>hp-f.hp,"Riptide bites at the tip")
				[2,0]:
					g.blade.signature(g.player.position)
					ticks(30)
					check(f.hp<hp,"Aftershock lands again")
				[2,1]:
					var t = 0
					g.blade.begin()
					while g.blade.step>=0 and t<90:
						ticks(1)
						t += 1
					check(t<.54*60*.9,"Early Riser hurries")
				[3,0]:
					g.blade.begin()
					for i in 6: ticks(1)
					var after = f.hp
					g.blade.step = -1
					g.blade.buffered = 0
					ticks(14)
					check(after<hp and f.hp<after,"Echo lands twice")
				[3,1]:
					g.health = 2
					for i in 15:
						f.position = g.player.position+Vector3(0,0,-1.9)
						g.blade.contact(g.player.position,3.0,PI,1,false,"cut")
					check(g.health>2,"Extra Hour gives a heart back")
	s.forms = [-1,-1,-1,-1]
	g.attune(0,false)

func bench():
	var s = g.saga
	s.wallet = Arsenal.FORM_COST+10
	s.owned = []
	g.mode = "smith"
	check(g.menu_items().size()==9,"eight reworks and a way out")
	g.activate("Second Spark")
	check(s.forms[0]==1 and s.wallet==10 and "form01" in s.owned,"a rework is bought and worn")
	g.activate("Long Flame")
	check(s.forms[0]==1 and s.wallet==10,"nobody gives credit")
	g.activate("Second Spark")
	check(s.forms[0]==-1 and s.wallet==10,"it comes off for nothing")
	g.activate("Second Spark")
	check(s.read("forms",[])[0]==1,"and is written down")
	g.activate("Back to the slab")
	check(g.mode=="shop","back to the slab")
	g.activate(g.menu_items().back())
	s.forms = [-1,-1,-1,-1]

func mercy():
	ring()
	var id = g.saga.arena.id
	g.saga.stumbles = {id:2}
	check(g.saga.helping()==0,"two falls are only two falls")
	g.saga.stumbles[id] = 3
	check(g.saga.helping()==1 and g.saga.max_hearts()==6,"after three, a friend helps")
	g.options.level = 2
	check(g.saga.helping()==0,"nobody helps on Fierce")
	g.options.level = 1
	g.saga.stumbles[id] = 9
	check(g.saga.helping()==2,"help has a limit")
	g.saga.stumbles = {}

func acting():
	ring()
	var act = g.spirit.acting
	g.hurt_player(Vector3(0,0,-1))
	check(act.flinch>0 and act.blow.length()>.9,"a blow is felt from where it came")
	for i in 60: g.spirit.animate(1/60.0,Vector3.ZERO,0,0)
	check(act.flinch==0,"and shaken off")
	act.rejoice()
	var high = 0.0
	for i in 126:
		g.spirit.animate(1/60.0,Vector3.ZERO,0,0)
		high = maxf(high,g.spirit.body.position.y)
	check(high>.45 and act.joy<.02,"victory is jumped for (%.2f, %.2f)"%[high,act.joy])
	for i in 3:
		act.bored = 6.1
		g.spirit.animate(1/60.0,Vector3.ZERO,0,0)
		check(act.idle(),"left alone, the hero finds something to do")
		for j in 170: g.spirit.animate(1/60.0,Vector3.ZERO,0,0)
		for part in [g.spirit.body,g.spirit.head]: check(part.transform.is_finite(),"poses stay whole")
	act.bored = 6.1
	g.spirit.animate(1/60.0,Vector3.ZERO,0,0)
	g.spirit.animate(1/60.0,Vector3(0,0,-5),0,0)
	check(not act.idle(),"and stops when needed")
	for tool in Arsenal.MOVES.size():
		for i in Arsenal.MOVES[tool].size():
			g.blade.tool = tool
			g.blade.step = i
			g.blade.move = Arsenal.MOVES[tool][i]
			g.blade.stance = Arsenal.MOVES[tool][i][6]
			check(g.blade.figure.KEYS.has(g.blade.posture()),"stroke %d of %s has a pose"%[i+1,Arsenal.NAMES[tool]])
	g.blade.reset()

# Every great one can make every move without leaving its own feet behind.
func champions():
	ring()
	var titles = g.saga.BOSSES.keys()
	for title in titles:
		ring()
		g.saga.wave = 0
		var f = g.saga.summon([0,-5,3,2,1])
		g.saga.boss = f
		g.saga.cast.dress(f,title)
		var figure = f.get_meta("figure")
		var worst = 0.0
		var moved = 0.0
		for attack in 10:
			for frame in 60:
				f.state = "tell" if frame<30 else "rest"
				f.attack = attack
				f.windup = .5
				f.timer = .5-frame/60.0
				if frame==30: f.release = .29
				f.release = maxf(0,f.release-1/60.0)
				if figure.has_method("leave"): figure.tick(1/60.0)
				else: g.saga.act_boss(1/60.0)
				var o = figure.body.position
				worst = maxf(worst,Vector2(o.x,o.z).length())
				moved = maxf(moved,o.y)
				if not figure.body.transform.is_finite(): worst = 99
		check(worst<1.2 and moved>1.0,"%s moves, and stays put (%.2f, %.2f)"%[title,worst,moved])
		if figure.has_method("leave"):
			f.hp = 0
			g.saga.on_kill(f)
			check(g.saga.farewells.size()==1,"%s takes its leave"%title)
			for i in 120: g.saga.see_out(1/60.0)
			check(g.saga.farewells.is_empty(),"%s is gone"%title)
	g.saga.boss = null
