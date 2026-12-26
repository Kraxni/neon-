extends Node3D
## The Bellblade. Four grounded strokes, a dash thrust, a plunge from the air
## and a parry all share one hit test, so every target and prop reacts alike.
const Map = preload("res://game/chart.gd")
const Arsenal = preload("res://game/arsenal.gd")
# duration, contact time, reach, half arc in radians, power, forward step
const STROKES = [
	[.29,.09,2.35,1.25,15,1.7],
	[.27,.08,2.35,1.25,16,1.7],
	[.36,.12,2.55,PI,17,.9],
	[.50,.20,3.05,1.75,34,3.1]]
const THRUST = [.30,.05,2.9,.75,26,7.5]
const STOP = [.56,.17,3.6,1.9,30,14.0]
const PARRY = .17
const PLUNGE_SPEED = 17.0
var game
var step = -1
var move = STROKES[0]
var age = 0.0
var landed = false
var chain = 0.0
var buffered = 0.0
var plunging = false
var parry_time = 0.0
var parry_rest = 0.0
var drawn = 0.0
var streak = 0
var streak_time = 0.0
var hand
var sheath
var figure = preload("res://game/figure.gd").new()
# Which weapon is out, and its companion for the other hand.
var tool = 0
var tools = []
var twin
var back = []
# Each weapon's art rests on its own, so changing weapons keeps the fight moving.
var rests = [0.0,0.0,0.0,0.0]
var act = -1
var act_age = 0.0
var act_beat = 0
var act_dir = Vector3.FORWARD
var act_list = []
var hold_time = -1.0
var relay = 0.0
var chase = 0.0
var blow = "cut"
var stance = 0
# Struck exactly as the blade glints: on the dot.
var dot = 0.0
var beats = 0
var crisp = false
var idle_press = 9.0
var glinted = false
var stuck = 0.0
var guard = 0.0
var swept_at = 0.0
var last_spot = Vector3.ZERO
var reached = 0
# Heads bounced on since the hero last touched the ground.
var springs = 0
var dive_soon = false
var prey = null
const GLINT = [.13,.27]
# Blows that a reworked weapon still owes: [seconds, what].
var debts = []
var tally = 0

func setup(world):
	game = world
	hand = sword(game.spirit.wrists[1],Vector3(.004,-.055,.012))
	hand.rotation = Vector3(1.75,0,0)
	sheath = sword(game.spirit.body,Vector3(.13,.40,-.275))
	sheath.rotation = Vector3(0,0,2.45)
	if not game.kit.meshes.has("WpnFire"):
		var library = load("res://art/story/arms.glb").instantiate()
		for piece in library.find_children("*","MeshInstance3D",true,false): game.kit.meshes[String(piece.name).get_slice("_",0)] = piece.mesh
		library.free()
	for i in 4:
		tools.append(forged(i,hand))
		var slung = forged(i,sheath)
		slung.scale *= .68
		if i==1: slung.position.y = .15
		back.append(slung)
	twin = game.kit.node(game.spirit.wrists[0],Vector3(-.004,-.055,.012))
	twin.rotation = Vector3(1.75,0,0)
	forged(3,twin)
	game.spirit.grips = [twin,hand]
	reset()

func sword(parent,p):
	var n = game.kit.node(parent,p)
	game.kit.part(n,"needle",Vector3.UP*.72,Vector3(.2,1.12,.075),"fff3cf",1)
	game.kit.part(n,"needle",Vector3.UP*.66,Vector3(.29,.98,.05),"ffb84e")
	game.kit.part(n,"bell",Vector3.UP*.17,Vector3(.36,.17,.24),"e8944a",0,Vector3(PI,0,0))
	game.kit.part(n,"disc",Vector3.UP*.02,Vector3(.075,.24,.075),"512a4b")
	game.kit.part(n,"bud",Vector3.DOWN*.13,Vector3.ONE*.13,"fff0a8",1)
	return n

func forged(i,parent):
	var n = game.kit.part(parent,Arsenal.MESHES[i],Vector3.UP*(.1 if i==1 else 0.0),Vector3.ONE*[1.3,1.12,1.3,1.6][i],"ffffff",game.kit.CLAY)
	# Unlike scenery, a weapon in front of the hero is never cut away.
	n.material_override = preload("res://game/saga_cast.gd").skin()
	return n

# The classic journey keeps its one bell shaped sword.
func arm():
	var story = game.saga.active
	tool = game.element if story and game.saga.armed(game.element) else 0
	for i in 4:
		tools[i].visible = story and i==tool
		back[i].visible = story and i==tool
	for n in [hand,sheath]:
		for i in 5: n.get_child(i).visible = not story
	twin.visible = story and tool==3 and drawn>0
	if story:
		var tone = [Color(1,1,1),Color(1.0,.80,.52),Color(.72,.92,1.0)][form()+1]
		for n in [tools[tool],back[tool],twin.get_child(0)]: n.set_instance_shader_parameter("wash",tone)

func moves():
	return Arsenal.MOVES[tool] if game.saga.active else STROKES

# Which rework the weapon in hand is wearing: 0, 1, or -1 for none.
func form(): return game.saga.forms[tool] if game.saga.active else -1

func later(seconds,what): debts.append([seconds,what])

func settle(dt):
	for i in range(debts.size()-1,-1,-1):
		debts[i][0] -= dt
		if debts[i][0]>0: continue
		var what = debts[i][1]
		debts.remove_at(i)
		what.call()

# The last word of a phrase, said the weapon's own way.
func signature(at):
	match [tool,form()]:
		[0,0]:
			if game.saga.arena==null: return
			for i in 3:
				var to = Map.on_land(game.saga.arena_index(),at+game.spirit.facing*(1.4+1.7*i))
				later(.07*i,func(): game.saga.spills.ember(to,1.25,2.2))
		[1,0]:
			game.flair.wave(at,"7fe4ff",6.0,.4)
			game.sound.cue("water",.6,-7)
			for foe in game.battle.enemies:
				var gap = Map.flat(at-foe.position)
				if foe.hp<=0 or gap.length()>7.5 or not game.battle.brawl.throwable(foe): continue
				foe.push(gap.normalized()*maxf(0,gap.length()-1.9))
				foe.stun = maxf(foe.stun,.5)
		[2,0]:
			later(.38,func():
				contact(at,5.0,PI,24,true,"quake")
				game.flair.quake(at,2,1.5)
				game.camera.punch(Vector3.DOWN,.4)
				game.sound.cue("plate",.45,-7))

func rest_ratio(i): return clampf(rests[i]/Arsenal.REST[i],0,1)

func reset():
	act = -1
	debts.clear()
	hold_time = -1
	relay = 0
	chase = 0
	rests = [0.0,0.0,0.0,0.0]
	step = -1
	age = 0
	chain = 0
	buffered = 0
	plunging = false
	parry_time = 0
	parry_rest = 0
	idle_press = 9.0
	streak = 0
	streak_time = 0
	drawn = 0
	stuck = 0
	guard = 0
	dot = 0
	beats = 0
	crisp = false
	figure.weight = 0
	swept_at = 0
	arm()
	show_blade()

func show_blade():
	hand.visible = drawn>0
	sheath.visible = drawn<=0

func busy():
	return step>=0 or plunging or act>=0

# Weight on the feet while the blade is moving.
func pace():
	if plunging: return .25
	if act>=0: return .9 if act==0 else 0.0
	return (.6 if game.saga.active else .42) if step>=0 else 1.0

# A new weapon taken up in the middle of a phrase starts on its last word.
func swapped():
	if not game.saga.active or act>=0: return
	arm()
	if step>=0 or chain>0 or buffered>0 or streak_time>1.7:
		relay = .7
		if step>=0 and landed: step = -1
		if buffered>0: begin()

func hold():
	hold_time = 0.0

func let_go():
	hold_time = -1.0

# The weapon's own art: held stroke, or G.
func art():
	if not game.saga.active or act>=0 or plunging or game.dash>0: return false
	if rests[tool]>0:
		game.sound.cue("warn",1.7,-20)
		return false
	arm()
	rests[tool] = Arsenal.REST[tool]*(.8 if game.saga.thanked(1) else 1.0)*(1-.3*game.saga.gift("art"))
	step = -1
	buffered = 0
	hold_time = -1
	act = tool
	act_age = 0
	act_beat = 0
	drawn = 2.6
	act_list.clear()
	game.battle.cancel_charge()
	var foe = target()
	if foe: game.spirit.facing = Map.flat(foe.position-game.player.position).normalized()
	act_dir = game.spirit.facing
	game.battle.brawl.flourish("art%d"%tool,1.0)
	game.battle.numbers.append({"pos":game.player.position+Vector3.UP*2.7,"text":Arsenal.ARTS[tool],"life":.85,"strong":true})
	game.sound.cue("shift",[1.0,1.2,.7,1.5][tool],-7)
	if tool in [1,3]: game.invincible = maxf(game.invincible,.7)
	if tool==2: game.jump = 7.4
	if tool==2: game.saga.airborne()
	return true

# The blade glints a moment after each blow. A single press right then counts.
func on_time():
	if step<0 or not landed or not game.saga.active: return false
	var t = age-move[1]
	return t>=GLINT[0]-.045 and t<=GLINT[1] and idle_press>.15

func press():
	if plunging or act>=0: return
	if game.reel>0: return
	var fresh = on_time()
	if fresh: crisp = true
	# A parry is one press on purpose, not whichever of twenty happened to fit.
	var meant = not game.saga.active or idle_press>.38
	idle_press = 0.0
	drawn = 2.6
	game.battle.cancel_charge()
	if game.spirit.position.y>.75 and game.battle.brawl.aloft():
		# A juggled foe keeps the hero in the air as well.
		if step>=0: buffered = .24
		else:
			crisp = false
			begin()
		return
	if springs>0 and not game.saga.grounded() and game.jump>.5:
		# A press on the way up is kept for the top of the bounce.
		dive_soon = true
		return
	if game.spirit.position.y>.75:
		dive()
		return
	if parry_rest<=0 and meant:
		parry_time = PARRY*game.options.terms().parry*(1.3 if game.saga.thanked(0) else 1.0)*(1+.25*game.saga.gift("blink"))
		parry_rest = .62
	if step>=0:
		if not fresh: crisp = crisp and buffered>0
		buffered = .24
		return
	crisp = false
	begin()

func dive():
	dive_soon = false
	plunging = true
	step = -1
	prey = null
	game.jump = -PLUNGE_SPEED
	game.sound.cue("wind",.8,-12)
	if not game.saga.active: return
	# In three dimensions a head is a small thing to land on, so lean towards one.
	var near = 3.3
	for foe in game.battle.enemies:
		var gap = Map.flat(foe.position-game.player.position).length()-foe.radius
		if foe.hp>0 and gap<near and not foe.away():
			near = gap
			prey = foe

func begin():
	buffered = 0
	age = 0
	landed = false
	air = game.spirit.position.y>.4
	if air and (not game.saga.active or game.battle.brawl.aloft()): game.jump = maxf(game.jump,3.1)
	var ripe = null if air else game.battle.brawl.ripe()
	game.battle.brawl.victim = ripe
	if ripe:
		step = 3
		move = STOP
	elif game.dash>0 or (game.saga.active and game.recovery>game.recovery_length-.29):
		game.dash = 0
		step = 1
		move = THRUST
	else:
		var list = moves()
		step = list.size()-1 if relay>0 else (step_after()+1)%list.size()
		move = list[step]
		if relay>0 and game.saga.active:
			game.battle.brawl.flourish("relay",.8)
			game.battle.numbers.append({"pos":game.player.position+Vector3.UP*2.6,"text":"Relay","life":.7,"strong":true})
			game.invincible = maxf(game.invincible,.2)
		relay = 0
	stance = move[6] if move.size()>6 else (7 if move==THRUST else 8 if move==STOP else step)
	figure.remember()
	last_spot = Vector3.ZERO
	glinted = false
	if crisp:
		beats += 1
		game.battle.brawl.flourish("dot",.45)
		game.battle.numbers.append({"pos":game.player.position+Vector3.UP*2.5,"text":"On the dot","life":.6,"strong":true})
		game.sound.cue("chime",minf(2.0,1.2+.12*beats),-15)
	else: beats = 0
	blow = move[7] if move.size()>7 else ("thrust" if move==THRUST else ["cut","cut","spin","heavy"][step])
	var foe = target()
	prey = foe
	chase = 0
	if foe:
		var gap = Map.flat(foe.position-game.player.position)
		game.spirit.facing = gap.normalized()
		# Cross the floor to whoever is next instead of swinging at the air.
		if game.saga.active and game.saga.arena: chase = clampf((gap.length()-foe.radius-move[2]*.55)/(move[1]+.05),0,26)
		if chase>12: game.burst(game.player.position+Vector3.UP*.5,Map.COLORS[game.element],6,1.6)
	game.sound.cue("swing_"+game.sound.TOOLS[tool],[1.0,1.08,.94,.82,1.14,1.0,.9,1.16,.8][stance],-8)

var last = -1
var air = false
func step_after():
	return last if chain>0 else -1

func target():
	if is_instance_valid(game.battle.brawl.victim) and game.battle.brawl.victim.hp>0: return game.battle.brawl.victim
	if game.battle.locked: return game.battle.locked if is_instance_valid(game.battle.locked) else null
	var best = null
	var score = 7.4 if game.saga.active and game.saga.arena else 4.6
	# Whoever the player is pushing towards comes first.
	var want = game.move_input() if game.saga.active else Vector3.ZERO
	var pull = 3.0 if want.length()>.3 else .8
	var way = want.normalized() if want.length()>.3 else game.spirit.facing
	for foe in game.battle.enemies:
		if foe.hp<=0 or foe.away(): continue
		var gap = Map.flat(foe.position-game.player.position)
		var value = gap.length()-foe.radius-pull*gap.normalized().dot(way)
		if value<score:
			score = value
			best = foe
	return best

# Extra forward travel, without walking through whoever is being struck.
func glide():
	if act>=0: return act_glide()
	if plunging and game.saga.active and is_instance_valid(prey) and prey.hp>0:
		var lean = Map.flat(prey.position-game.player.position)
		return lean.limit_length(1.0)*15.0 if lean.length()>.15 else Vector3.ZERO
	if step<0 or age>move[1]+.09: return Vector3.ZERO
	var foe = prey if is_instance_valid(prey) and prey.hp>0 else target()
	if foe and Map.flat(foe.position-game.player.position).length()<foe.radius+.95: return Vector3.ZERO
	return game.spirit.facing*maxf(move[5],chase)

func act_glide():
	match act:
		0: return game.spirit.facing*3.4 if act_age<.8 else Vector3.ZERO
		1: return act_dir*24 if act_age>.12 and act_age<.40 else Vector3.ZERO
		2: return act_dir*4.5 if act_age<.5 else Vector3.ZERO
	return Vector3.ZERO

func parry(source):
	if parry_time<=0: return false
	parry_time = 0
	game.battle.opportunity(source)
	game.invincible = maxf(game.invincible,.45)
	game.hit_pause = .075
	game.options.shake(.6,.3,.14)
	game.sound.cue("parry",1.0,-6)
	var p = game.player.position+Vector3.UP+game.spirit.facing*.6
	guard = .26
	game.flair.add(game.flair.STAR,p,"fff3c0",1.25,.24,Vector3.ZERO,1.3,0)
	game.flair.add(game.flair.BURST,p,"ffd35a",1.5,.24,Vector3.ZERO,1.45,0)
	game.flair.add(game.flair.DIAL,game.player.position+Vector3.UP*.08,Map.GOLD,2.1,.5,Vector3.ZERO,1.2,0)
	game.flair.add(game.flair.RING,p,Map.GOLD,.5,.34,Vector3.ZERO,4.2,0)
	game.flair.sparks(p,game.spirit.facing,18,"ffe08a",12,1.1)
	game.flair.flash(p,Map.GOLD,4,.2)
	game.flair.rush(.6)
	game.camera.punch(-game.spirit.facing,.25)
	game.battle.numbers.append({"pos":p+Vector3.UP,"text":"Parry","life":.8,"strong":true})
	if is_instance_valid(source) and source.hp>0:
		if game.saga.active: source.parried()
		if source.is_husk(): source.interrupt(true)
		elif source.guardian: source.guardian.interrupt(source.weak,true)
		if Map.flat(source.position-game.player.position).length()>3.2:
			# A turned shot flies home.
			var dir = Map.flat(source.position-game.player.position).normalized()
			game.battle.bolt(p,dir,game.element,false,0.0,source)
			game.battle.shots.back().power = 1.8
	game.saga.on_parry()
	return true

func contact(center,reach,half,power,finisher,kind="cut"):
	var facing = game.spirit.facing
	var el = game.element
	var hits = 0
	if game.saga.outing: game.saga.outing.struck("plunge" if kind=="plunge" else "steel")
	var edge = game.saga.reach_bonus()
	reach += edge
	for foe in game.battle.enemies.duplicate():
		if not is_instance_valid(foe) or foe.hp<=0: continue
		var gap = Map.flat(foe.position-center)
		if gap.length()>reach+foe.radius: continue
		if foe.away():
			if kind in ["quake","heavy","heavy_side","plunge"]: foe.unearth()
			else: continue
		var bite = 1.45 if tool==1 and form()==1 and kind in ["cut","thrust"] and gap.length()>2.7+foe.radius else 1.0
		if half<PI and gap.length()>foe.radius+.35 and absf(facing.signed_angle_to(gap.normalized(),Vector3.UP))>half: continue
		if finisher:
			foe.break_guard()
			if foe.guardian: foe.guardian.interrupt(el,false)
			else: foe.interrupt()
		var dir = gap.normalized() if gap.length()>.01 else facing
		if foe.swat(dir):
			hits += 1
			continue
		var dealt = "air" if foe.lift>.2 and kind in ["cut","spin"] else kind
		var spot = foe.position-dir*foe.radius*.55+Vector3.UP*((1.0 if foe.is_husk() else 1.5)+foe.lift)
		game.flair.hit(spot,el,facing.lerp(dir,.5),finisher,crisp and step>=0)
		if foe.has_method("jolt"): foe.jolt(dir,1.5 if finisher else .8)
		foe.take_hit(roundi(power*bite*(1.35 if game.battle.counter>0 else 1.0)*((1.5 if game.saga.thanked(5) else 1.3) if crisp and step>=0 else 1.0))+game.battle.mark_hit(foe,el),el,dir)
		if foe.is_husk() and is_instance_valid(foe) and foe.hp>0 and not foe.braced(): foe.push(dir*(.95 if finisher else .22))
		game.battle.brawl.struck(foe,dealt,dir)
		hits += 1
	reached = hits
	if hits>0 and tool==3 and form()==1:
		tally += hits
		if tally>=15:
			tally = 0
			if game.saga.tonic(): game.battle.numbers.append({"pos":center+Vector3.UP*2.8,"text":"An extra hour","life":.9,"strong":true})
	if hits>0: game.saga.company.fill(game.saga.company.BLOW*minf(hits,3)*(1.6 if finisher else 1.0))
	if hits>0: game.saga.repay(hits if kind!="cut" or act<0 else .3)
	if game.saga.struck(center+facing*reach*.5,reach*.62 if half<PI else reach,el,facing): hits += 1
	if hits>0:
		streak += hits
		streak_time = 2.6
		game.battle.surge = minf(1,game.battle.surge+.07*minf(hits,3))
		game.hit_pause = maxf(game.hit_pause,(.085 if finisher else .036)+(.02 if crisp and step>=0 else 0.0))
		game.camera.punch(facing,.30 if finisher else .10)
		if finisher: game.flair.rush(.75)
		if game.battle.counter>0:
			game.battle.counter = 0
			game.battle.challenger = null
	return hits

# Come down on somebody's head, or on a shot, and go straight back up.
func spring():
	if not game.saga.active or game.jump>0: return false
	var p = game.player.position
	var h = game.spirit.position.y
	if h<.35: return false
	var under = null
	for foe in game.battle.enemies:
		if foe.hp<=0 or foe.away() or Map.flat(foe.position-p).length()>foe.radius+1.05: continue
		var top = (3.3 if foe.guardian else 1.5*foe.get("size") if foe.get("size") else 1.5)+foe.lift
		if h<top+.45 and h>top-1.3: under = foe
	if under==null:
		for shot in game.battle.shots:
			if shot.enemy and shot.node.position.distance_to(p+Vector3.UP*h)<1.25:
				shot.left = 0
				under = shot
				break
	if under==null: return false
	springs += 1
	plunging = false
	game.jump = 8.9
	game.double_jump = false
	game.air_spent = false
	game.invincible = maxf(game.invincible,.24)
	chain = 0
	var at = p+Vector3.UP*h
	if not under is Dictionary:
		var gap = Map.flat(under.position-p)
		var dir = gap.normalized() if gap.length()>.05 else game.spirit.facing
		if game.saga.outing: game.saga.outing.struck("plunge")
		under.break_guard()
		if under.has_method("jolt"): under.jolt(dir,1.2)
		if not under.swat(dir):
			game.flair.hit(at,game.element,Vector3.DOWN,true,false)
			under.take_hit(roundi(14+2*mini(springs,6))+game.battle.mark_hit(under,game.element),game.element,dir)
			game.battle.brawl.struck(under,"plunge",dir)
			game.saga.repay(1)
			game.battle.surge = minf(1,game.battle.surge+.09)
	game.battle.brawl.flourish("spring",.55)
	if springs>1: game.battle.numbers.append({"pos":at+Vector3.UP*1.6,"text":"Bounce x%d"%springs,"life":.7,"strong":true})
	game.hit_pause = maxf(game.hit_pause,.06)
	game.flair.add(game.flair.RING,at,game.flair.PALE[game.element],.5,.3,Vector3.DOWN*2,3.2,0)
	game.flair.sparks(at,Vector3.UP,12,"fff0cf",9,1.2)
	game.camera.punch(Vector3.DOWN,.28)
	game.sound.cue("rise",1.0+.07*mini(springs,6),-12)
	game.sound.cue("hit_"+game.sound.TOOLS[tool],.9,-9)
	game.spirit.launch(true)
	return true

func land():
	springs = 0
	dive_soon = false
	if not plunging: return
	plunging = false
	chain = 0
	var p = game.player.position
	contact(p,3.1,PI,30,true,"plunge")
	stuck = .24
	game.flair.quake(p+game.spirit.facing*.7,game.element,.8)
	game.sound.cue("slam",1.12,-8)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.11)

# The hero keeps moving while an art plays out.
func perform(dt):
	act_age += dt
	drawn = 2.6
	var p = game.player.position
	var el = game.element
	var brawl = game.battle.brawl
	match act:
		0:
			if act_age>.1+act_beat*.12 and act_beat<6:
				act_beat += 1
				var hits = contact(p,2.9,PI,11,false,"spin")
				for foe in game.battle.enemies:
					if hits and Map.flat(foe.position-p).length()<3.4:
						foe.burn_ticks = maxi(foe.burn_ticks,2)
						foe.burn_clock = .44
				game.sound.cue("swing_fire",1.0+.06*act_beat,-9)
				game.flair.wave(p,"ff8a45",3.2,.34)
				for i in 7:
					var a = TAU*i/7+act_beat
					game.flair.add(game.flair.FLAME,p+Vector3(cos(a)*1.9,.5+.1*act_beat,sin(a)*1.9),"ff6a26",.55,.42,Vector3(-sin(a),.6,cos(a))*3.2,.6,2,-2)
				game.flair.echo("ff8a45",.5,.2)
			if act_age>.86:
				contact(p,3.4,PI,26,true,"heavy")
				game.flair.quake(p,0,1.0)
				game.camera.punch(Vector3.DOWN,.35)
				act = -1
		1:
			if act_age>.12 and act_age<.44:
				for foe in game.battle.enemies.duplicate():
					if foe.hp<=0 or foe in act_list or Map.flat(foe.position-p).length()>foe.radius+1.5: continue
					act_list.append(foe)
					var dir = act_dir.rotated(Vector3.UP,.5 if act_list.size()%2 else -.5)
					foe.break_guard()
					if foe.swat(dir): continue
					foe.take_hit(34+game.battle.mark_hit(foe,el),el,dir)
					brawl.struck(foe,"heavy",dir)
					game.hit_pause = maxf(game.hit_pause,.03)
				for shot in game.battle.shots:
					if shot.enemy and shot.node.position.distance_to(p+Vector3.UP)<2.4: shot.left = 0
				var flank = act_dir.cross(Vector3.UP)
				for w in [-1,1]:
					game.flair.add(game.flair.PUFF,p+flank*w*.7+Vector3.UP*.35,"a9ecff",.55,.42,flank*w*3.6-act_dir*2+Vector3.UP*2.2,1.6,3,6)
					game.flair.add(game.flair.BEAD,p+flank*w*.5+Vector3.UP*randf_range(.2,1.6),"63d6ff",.13,.5,flank*w*randf_range(2,5)+Vector3.UP*randf_range(2,5),.6,1,14)
				game.flair.add(game.flair.LINE,p+act_dir*1.5+Vector3(randf_range(-.8,.8),randf_range(.2,1.6),randf_range(-.8,.8)),"ffffff",.05,.2,act_dir*20,1,0,0,26)
				if int(act_age*22)!=int((act_age-dt)*22):
					game.flair.wave(p+act_dir*.8,"7fe4ff",1.7,.34)
					game.flair.echo("6fdcff",.7,.26)
			if act_beat==0 and act_age>.12:
				act_beat = 1
				game.saga.struck(p+act_dir*2,3.0,el,act_dir)
				game.sound.cue("water",.8,-6)
			if act_age>.5: act = -1
		2:
			if act_age>.12 and act_beat==0 and (game.saga.grounded() or act_age>1.1):
				act_beat = 1
				contact(p,4.7,PI,42,true,"quake")
				figure.remember()
				game.flair.quake(p+game.spirit.facing*1.2,2,1.75)
				game.flair.rush(1.0)
				game.camera.punch(Vector3.DOWN,.7)
				game.hit_pause = maxf(game.hit_pause,.09)
				game.sound.cue("slam",.86,-5)
				if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.2)
				var crowd = 0
				for foe in game.battle.enemies:
					if Map.flat(foe.position-p).length()<5.2:
						crowd += 1
						if foe.is_husk(): foe.stun = maxf(foe.stun,1.6)
				if crowd>=3: game.saga.tonic()
				act_age = 2.0
			if act_beat==1 and act_age>2.24: act = -1
		3:
			if act_age<.34:
				for foe in game.battle.enemies:
					var gap = Map.flat(p-foe.position)
					if foe.hp>0 and foe.is_husk() and gap.length()<8 and gap.length()>1.7: foe.push(gap.normalized()*dt*15)
				var a = act_age*34
				for i in 3: game.flair.add(game.flair.CURL,p+Vector3(cos(a+i*2.1),.3+.4*i,sin(a+i*2.1))*(4-act_age*8),"cdb6ff",.6,.3,Vector3.UP*2,.5)
			elif act_age>.34+act_beat*.075 and act_beat<9:
				act_beat += 1
				var last_one = act_beat==9
				contact(p,3.5,PI,24 if last_one else 8,last_one,"heavy" if last_one else "cut")
				game.flair.echo("b99bff",.8,.3)
				for i in 3: game.flair.add(game.flair.CURL,p+Vector3(randf_range(-1.8,1.8),randf_range(.3,1.7),randf_range(-1.8,1.8)),"d9c8ff",.8,.34,Vector3.ZERO,1.6,0)
				if last_one: game.flair.quake(p,3,1.1)
				game.sound.cue("swing_wind",1.0+.05*act_beat,-9)
				act_dir = act_dir.rotated(Vector3.UP,2.4)
				game.spirit.facing = act_dir
			if act_age>1.1: act = -1
	if act<0:
		chain = 0
		game.invincible = maxf(game.invincible,.2)

func tick(dt):
	relay = maxf(0,relay-dt)
	idle_press += dt
	for i in 4: rests[i] = maxf(0,rests[i]-dt)
	if hold_time>=0:
		hold_time += dt
		if hold_time>.3:
			hold_time = -1
			art()
	arm()
	if act>=0: perform(dt)
	settle(dt)
	parry_time = maxf(0,parry_time-dt)
	parry_rest = maxf(0,parry_rest-dt)
	chain = maxf(0,chain-dt)
	buffered = maxf(0,buffered-dt)
	streak_time = maxf(0,streak_time-dt)
	if streak_time<=0: streak = 0
	if step<0 and not plunging: drawn = maxf(0,drawn-dt)
	show_blade()
	if dive_soon and game.jump<=.5: dive()
	if plunging and spring(): return
	if plunging:
		drawn = 2.6
		var above = game.player.position+Vector3.UP*(game.spirit.position.y+1.6)
		game.flair.add(game.flair.LINE,above+Vector3(randf_range(-.5,.5),0,randf_range(-.5,.5)),game.flair.PALE[game.element],.05,.2,Vector3.UP*3,1,0,0,20)
		if int(game.elapsed*30)%2==0: game.flair.echo(tint(),.55,.2)
	if step<0: return
	age += dt*(1.28 if tool==2 and form()==1 else 1.0)
	if landed and not glinted and game.saga.active and age-move[1]>=GLINT[0]-.02:
		glinted = true
		if step<moves().size()-1 or stance>=7: game.flair.add(game.flair.STAR,point(),"fffbe6",.34,.16,Vector3.ZERO,.5,0)
	if not landed and age>=move[1]:
		landed = true
		if stance in [4,7]: pierce()
		if stance in [3,8]:
			var into = game.player.position+game.spirit.facing*1.7
			if game.spirit.position.y<.4 and blow!="quake": game.flair.quake(into,game.element,.62 if stance==3 else 1.1)
		if stance==6: game.flair.add(game.flair.WAVE,game.player.position+Vector3.UP*.07,"fff2dc",.4,.36,Vector3.ZERO,4,0)
		var hits = contact(game.player.position,move[2]+(1.1 if tool==1 and form()==1 else 0.0),move[3],move[4],blow in ["thrust","heavy","quake"],blow)
		if blow=="quake": quake()
		if hits>0:
			game.sound.cue("hit_"+game.sound.TOOLS[tool],[1.0,1.07,.95,.86,1.1,1.0,.92,1.1,.84][stance],-9)
			if step==moves().size()-1: game.sound.cue("heavy",1.0,-9)
		if game.saga.active:
			act_dir = game.spirit.facing
			var spot = game.player.position
			if step==moves().size()-1 or move==STOP: signature(spot)
			if crisp and tool==0 and form()==1:
				game.battle.bolt(spot+Vector3.UP,act_dir,0)
				game.battle.shots.back().power = 1.1
			if hits>0 and tool==3 and form()==0:
				var again = [move[2],move[3],move[4]*.45]
				later(.17,func():
					contact(game.player.position,again[0],again[1],again[2],false,"cut")
					game.flair.echo("b99bff",.55,.22))
		if step==moves().size()-1 and game.saga.owns("wave"):
			var from = game.player.position+Vector3.UP
			game.battle.bolt(from,game.spirit.facing,game.element)
			game.battle.shots.back().power = 1.4
	if buffered>0 and age>move[1]+(.13 if crisp_wait() else .10):
		last = step
		chain = .5
		step = -1
		begin()
	elif age>=move[0]:
		crisp = false
		last = step
		chain = .42
		step = -1

# A press on the glint waits for it, so the next blow starts clean.
func crisp_wait(): return crisp and idle_press<.1

func pierce():
	var dir = game.spirit.facing
	var p = game.player.position+Vector3.UP*(.95+game.spirit.position.y)
	for i in 7:
		var off = Vector3(randf_range(-.35,.35),randf_range(-.3,.35),0).rotated(Vector3.UP,game.spirit.face)
		game.flair.add(game.flair.LINE,p+dir*randf_range(.8,2.2)+off,game.flair.PALE[game.element],.045,.17,dir*16,1,0,0,24)
	game.flair.add(game.flair.LINE,p+dir*1.7,Map.GOLD if crisp else tint(),.16,.15,dir*14,1,0,0,12)
	game.flair.lance(p-dir*.1,dir,move[2],game.element)

# Leave the ground in the middle of a stroke and whoever was hit comes along.
func hoist():
	if not game.saga.active or step<0 or not landed or reached<=0: return false
	var up = 0
	for foe in game.battle.enemies:
		if foe.hp<=0 or not game.battle.brawl.throwable(foe) or foe.lift>.2: continue
		if Map.flat(foe.position-game.player.position).length()>3.4+foe.radius: continue
		game.battle.brawl.launch(foe,8.6)
		up += 1
	if up==0: return false
	reached = 0
	step = -1
	buffered = 0
	chain = .5
	game.battle.brawl.flourish("hoist",.7)
	game.flair.wave(game.player.position,"fff2dc",2.6,.4)
	game.flair.puff(game.player.position,7,3.2)
	return true

func quake():
	var p = game.player.position+game.spirit.facing*1.4
	game.flair.quake(p,2,1.0)
	game.flair.rush(.8)
	game.camera.punch(Vector3.DOWN,.4)
	game.sound.cue("slam",1.0,-7)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.13)

# --- The body ---------------------------------------------------------------

# 0 at the start of a stroke, 1 as it lands, 2 when it is over.
func phase():
	return age/move[1] if age<move[1] else 1.0+(age-move[1])/maxf(.01,move[0]-move[1])

func posture():
	if game.saga.active and stance<7 and figure.OWN.has(tool) and move!=THRUST: return figure.OWN[tool].get(step,KEYED[stance])
	return KEYED[stance]

func leading():
	# Two swords take turns. One sword always leads.
	return -1.0 if tool==3 and stance in [0,1] and step%2==1 else 1.0

func both(): return tool==3 and game.saga.active and (act>=0 or stance in [2,5,8] or plunging)

func edge_kind(): return tool if game.saga.active else 4

func tint(): return game.flair.HOT[game.element]

# Layered over the locomotion pose after the spirit has animated.
func pose(dt=1.0/60):
	var s = game.spirit
	var goal = figure.CARRY[tool if game.saga.active else 0]
	var strength = 0.0
	var side = 1.0
	stuck = maxf(0,stuck-dt)
	guard = maxf(0,guard-dt)
	if step>=0:
		goal = figure.at(posture(),phase())
		strength = 1.0
		side = leading()
	elif act>=0:
		goal = act_pose()
		strength = 1.0
	elif plunging:
		goal = figure.PLUNGE
		strength = 1.0
	elif stuck>0:
		goal = figure.STUCK
		strength = 1.0
	elif guard>0:
		goal = figure.GUARD
		strength = 1.0
	elif drawn>0:
		goal = goal.duplicate()
		var stride = s.steps.travel*3.0
		goal[0] += .03*stride
		goal[1] += .02*sin(s.elapsed*3.1)+.05*s.stride_weight
		goal[4] += 5*sin(s.elapsed*3.1+.6)-6*s.stride_weight
		goal[6] += 7*s.stride_weight
		strength = smoothstep(0,.4,drawn)*(1.0-s.dodge_weight)
	if step>=0 or act>=0:
		figure.now = goal
	else:
		if figure.now[figure.SPIN]!=0: figure.remember()
		if figure.now[figure.SPIN]!=0: figure.now[figure.SPIN] = 0.0
		figure.now = figure.mix(figure.now,goal,1-exp(-dt*(30 if plunging or stuck>0 or guard>0 else 11)))
	figure.weight = move_toward(figure.weight,strength,dt*(17 if strength>figure.weight else 5))
	var kind = tool if game.saga.active else 0
	figure.apply(s,figure.now,figure.weight,kind,side,(figure.now if both() else figure.CARRY[3]) if kind==3 and game.saga.active else null)
	if step>=0 or act>=0 or plunging: cut(side)
	else: last_spot = Vector3.ZERO
	if figure.weight<=.01 or not (busy() or stuck>0): s.somersault()
	s.sync_rig()

const KEYED = [0,1,2,3,4,5,6,7,8]

func act_pose():
	var p
	match act:
		0:
			p = figure.WHIRL.duplicate()
			p[4] = 4+16*sin(act_age*13)
			p[7] = 10+12*sin(act_age*13)
			p[10] = -rad_to_deg(act_age*26)
		1:
			p = figure.at(7,minf(1.0,act_age/.12)) if act_age<.12 else figure.LANCE.duplicate()
		2:
			p = figure.mix(figure.now,figure.ALOFT,.35) if act_beat==0 else figure.at(3,minf(1.5,1.0+(act_age-2.0)*3))
		3:
			p = figure.WHIRL.duplicate()
			p[4] = 14*sin(act_age*21)
			p[10] = -rad_to_deg(act_age*34)
	return p

# Follow the real edge through the last step and leave its trace in the air.
func cut(side):
	var here = game.player.position+Vector3.UP*game.spirit.position.y
	var turn = Basis(Vector3.UP,game.spirit.face)
	var kind = edge_kind()
	if last_spot==Vector3.ZERO:
		last_spot = here
		swept_at = phase() if step>=0 else act_age
		for j in 2: game.flair.sever(j)
	var hands = [side] if not both() else [1.0,-1.0]
	var strong = 1.0 if crisp or act>=0 or stance in [3,6,8] else .88
	var paint = Map.GOLD if crisp else tint()
	if step>=0:
		var now_ = phase()
		if now_<swept_at: swept_at = 0.0
		if now_>.60 and swept_at<1.5:
			var a = maxf(.60,swept_at)
			var n = clampi(ceili((now_-a)/.035),1,14)
			for i in range(1,n+1):
				var u = lerpf(a,now_,float(i)/n)
				var p = figure.at(stance,u)
				var spot = last_spot.lerp(here,float(i)/n)
				for h in hands:
					var e = figure.edge(p,kind,h)
					game.flair.slice(0 if h<0 else 1,spot+turn*e[0],spot+turn*e[1],paint,game.element,strong)
		swept_at = now_
	elif act in [0,3] and act_age>.05:
		var n = 7
		for i in range(1,n+1):
			var p = figure.now.duplicate()
			p[10] = lerpf(-rad_to_deg(swept_at*(26 if act==0 else 34)),p[10],float(i)/n)
			for h in hands:
				var e = figure.edge(p,kind,h)
				var spot = last_spot.lerp(here,float(i)/n)
				game.flair.slice(0 if h<0 else 1,spot+turn*e[0],spot+turn*e[1],paint,game.element,.95)
		swept_at = act_age
	elif act==2 and act_beat==1 and act_age<2.1:
		for i in range(1,9):
			var p = figure.at(3,lerpf(.66,1.1,i/8.0))
			var e = figure.edge(p,kind)
			game.flair.slice(1,here+turn*e[0],here+turn*e[1],paint,game.element,1.0)
	last_spot = here

# Where the point of the weapon is right now.
func point():
	var e = figure.edge(figure.now,edge_kind(),leading())
	return game.player.position+Vector3.UP*game.spirit.position.y+Basis(Vector3.UP,game.spirit.face)*e[1]
