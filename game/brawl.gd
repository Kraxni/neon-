extends RefCounted
## What makes the story's fights a playground: foes can be popped into the
## air, juggled, dazed, finished, and thrown at each other or off the island.
const Map = preload("res://game/chart.gd")
const GRAVITY = 15.0
const POP = 8.2
const THROW = 15.5
const DAZE = 3.4
const SLOW = .26
const RANKS = ["","On time","Early","Very early","Ahead of time","Timeless"]
var game
var warp = 0.0
var style = 0.0
var rest = 0.0
var recent = []
var best = 0
var pop = 0.0
# The dazed foe the next stroke will finish.
var victim = null

func setup(world): game = world

func reset():
	warp = 0
	style = 0
	rest = 0
	recent.clear()
	best = 0
	victim = null

func live(): return game.saga.active

func throwable(foe): return foe.is_husk() and not foe.has_method("explode") and not foe.heavyweight()

func rank(): return clampi(int(style),0,5)

# Doing the same thing twice is punctual. Doing three things is stylish.
func flourish(move,points):
	if not live(): return
	var before = rank()
	style = minf(5.99,style+points*(1.0 if not move in recent else .3))
	recent.append(move)
	if recent.size()>3: recent.pop_front()
	rest = 2.4
	if rank()>before:
		pop = .3
		best = maxi(best,rank())
		game.sound.cue("tinkle",1.0+.12*rank(),-14)

func hurt():
	style *= .35
	victim = null

func slow_motion(seconds):
	if live(): warp = maxf(warp,seconds)

func tick(dt):
	warp = maxf(0,warp-dt)
	pop = maxf(0,pop-dt)
	rest = maxf(0,rest-dt)
	if rest<=0: style = maxf(0,style-dt*.55)

func dazzle(foe,amount):
	if foe.hp<=0 or foe.dazed>0 or foe.has_method("explode"): return
	# A champion does not lose its head over a sword. A parry is another matter.
	foe.daze += amount*((.09 if foe.guardian.scored else .3) if foe.guardian else 1.0)
	# Too busy to see stars until the blow is done.
	if foe.is_husk() and foe.braced(): foe.daze = minf(foe.daze,.97)
	if foe.daze<1: return
	foe.daze = 0
	foe.dazed = DAZE
	foe.tell.hide()
	foe.trace.hide()
	foe.state = "rest"
	foe.timer = .5
	if foe.guardian:
		# Seeing stars, it loses its place and has to start the phrase again.
		foe.guardian.bar = 0
		foe.guardian.winded = 0.0
	say(foe,"Dazed",1.1)
	game.sound.cue("answer",.82,-9)
	game.battle.pulse(foe.position+Vector3.UP*1.4,Map.GOLD,3.4)

func say(foe,text,life=.9):
	game.battle.numbers.append({"pos":foe.position+Vector3.UP*(2.3+foe.lift),"text":text,"life":life,"strong":true})

# Closest dazed foe in front of a grounded stroke.
func ripe():
	if not live(): return null
	for foe in game.battle.enemies:
		if foe.hp>0 and foe.dazed>0 and Map.flat(foe.position-game.player.position).length()<4.4+foe.radius: return foe
	return null

func aloft(reach=3.6):
	if not live(): return null
	for foe in game.battle.enemies:
		if foe.hp>0 and foe.lift>.35 and Map.flat(foe.position-game.player.position).length()<reach: return foe
	return null

# One landed stroke. The move decides what the blow does to a body.
func struck(foe,move,dir):
	if not live() or not is_instance_valid(foe) or foe.hp<=0: return
	if foe==victim:
		full_stop(foe,dir)
		return
	dazzle(foe,{"cut":.13,"spin":.17,"heavy":.26,"heavy_side":.36,"quake":.62,"thrust":.2,"air":.12,"plunge":.3}.get(move,.12))
	flourish(move,{"heavy":.5,"heavy_side":.35,"quake":.6,"thrust":.45,"air":.5,"plunge":.6}.get(move,.22))
	if not throwable(foe): return
	if foe.braced():
		foe.shrug(foe.position+Vector3.UP*1.1)
		return
	match move:
		"quake": launch(foe,6.4)
		"heavy_side":
			if foe.lift>.2: throw(foe,dir)
			else: foe.push(dir*1.1)
		"heavy":
			if foe.lift>.2: throw(foe,dir)
			else: launch(foe,POP)
		"thrust":
			if foe.lift>.2: throw(foe,dir)
		"plunge":
			if foe.lift>.2:
				foe.rise = -22
				foe.spiked = true
		_:
			if foe.lift>.2: foe.rise = maxf(foe.rise,3.7)

func launch(foe,power):
	foe.rise = power
	foe.lift = maxf(foe.lift,.05)
	foe.state = "rest"
	foe.timer = .7
	foe.tell.hide()
	foe.trace.hide()
	game.battle.pulse(foe.position+Vector3.UP*.2,"fff3cf",3.0)
	game.sound.cue_at("rise",foe.position,1.15,-11)

func throw(foe,dir,force=THROW):
	foe.flung = Map.flat(dir).normalized()*force
	foe.rise = maxf(foe.rise,2.6)
	foe.lift = maxf(foe.lift,.25)
	foe.tell.hide()
	foe.trace.hide()
	foe.state = "rest"
	foe.timer = .8
	game.sound.cue_at("wind",foe.position,1.1,-7)

# The cinematic one: time holds its breath and the sentence ends.
func full_stop(foe,dir):
	victim = null
	foe.dazed = 0
	warp = .62
	flourish("stop",1.0)
	say(foe,"Full stop.",1.25)
	game.battle.surge = minf(1,game.battle.surge+.2)
	game.hit_pause = maxf(game.hit_pause,.12)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.17)
	var p = foe.position+Vector3.UP*(1.0+foe.lift)
	game.battle.ribbons.hit(p,game.element,2.4,true)
	var fx = game.flair
	var way = Map.flat(dir).normalized().cross(Vector3.UP) if Map.flat(dir).length()>.05 else Vector3.RIGHT
	fx.add(fx.DIAL,foe.position+Vector3.UP*.07,Map.GOLD,2.7,.9,Vector3.ZERO,1.1,0)
	for k in [-1,1]: fx.add(fx.CUT,p,"ffd98a",.60,.34,(way*k+Vector3.UP*.62).normalized()*1.4,1.15,1.0,0,4.4)
	game.battle.pulse(p,Map.GOLD,5.0)
	fx.sparks(p,dir+Vector3.UP*.4,14,"ffe6b0",14,.8,.05)
	game.sound.cue("heavy",.86,-5)
	game.sound.cue("chime",.8,-9)
	if throwable(foe): throw(foe,dir,19)
	foe.take_hit(105 if foe.guardian else 30+foe.maximum/4,foe.weak,dir)

# Owns a foe's step while it is off its feet. True means the foe does nothing else.
func carry(foe,dt,others):
	foe.daze = maxf(0,foe.daze-dt*.045)
	if foe.dazed>0:
		foe.dazed = maxf(0,foe.dazed-dt)
		var a = foe.elapsed*6
		for i in 2: game.battle.mote(foe.position+Vector3(cos(a+PI*i)*.7,1.9*foe.SIZES[foe.kind]**.6+foe.lift,sin(a+PI*i)*.7),"ffe27a",Vector3.UP*.2,.13,.16)
	if foe.dropping:
		foe.rise -= GRAVITY*1.6*dt
		foe.lift += foe.rise*dt
		foe.position += foe.flung*dt
		foe.body.rotation.x += dt*9
		if foe.lift<-9: foe.hp = 0
		return true
	if foe.flung!=Vector3.ZERO:
		foe.position += foe.flung*dt
		foe.flung = foe.flung.move_toward(Vector3.ZERO,dt*9)
		game.battle.mote(foe.position+Vector3.UP*(1+foe.lift),"fff3cf",-foe.flung*.1,.16,.28)
		for other in others:
			if other==foe or other.hp<=0 or other.lift>1.6 or other.dropping: continue
			var gap = Map.flat(other.position-foe.position)
			if gap.length()>foe.radius+other.radius+.35: continue
			var dir = gap.normalized() if gap.length()>.01 else foe.flung.normalized()
			flourish("bowl",.8)
			say(other,"Collision",.8)
			game.battle.pulse(other.position+Vector3.UP,"ffd27a",4.2)
			game.sound.cue_at("block",other.position,.72,-6)
			game.hit_pause = maxf(game.hit_pause,.05)
			dazzle(other,.45)
			if other.has_method("explode"): other.swat(dir)
			else:
				other.take_hit(24,foe.mark if foe.mark>=0 else game.element,dir)
				if throwable(other) and other.hp>0: throw(other,dir,8)
			foe.flung *= .35
			foe.take_hit(16,game.element,-dir)
			break
		var out = Map.flat(foe.position-Map.center(foe.stage))
		if out.length()>Map.radius(foe.stage)+.25:
			ring_out(foe)
			return true
		if foe.flung.length()<1.5: foe.flung = Vector3.ZERO
	if foe.lift>0 or foe.rise>0:
		foe.rise -= GRAVITY*dt
		foe.lift += foe.rise*dt
		if foe.lift<=0:
			foe.lift = 0
			foe.rise = 0
			if foe.flung.length()<6: foe.flung = Vector3.ZERO
			game.battle.pulse(foe.position+Vector3.UP*.15,"ffe7b9",2.6)
			if foe.spiked: slam(foe,others)
			foe.spiked = false
			foe.push(Vector3.ZERO)
		return true
	return foe.flung!=Vector3.ZERO or foe.dazed>0

func slam(foe,others):
	flourish("slam",.7)
	game.sound.cue_at("slam",foe.position,1.05,-6)
	game.battle.pulse(foe.position+Vector3.UP*.2,Map.GOLD,6.4)
	game.burst(foe.position+Vector3.UP*.3,"ffe7b9",18,3.6)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.1)
	dazzle(foe,.4)
	foe.take_hit(20,game.element,Vector3.ZERO)
	for other in others:
		if other==foe or other.hp<=0 or other.has_method("explode"): continue
		var gap = Map.flat(other.position-foe.position)
		if gap.length()<3.2:
			other.take_hit(14,game.element,gap.normalized())
			if throwable(other) and other.hp>0: launch(other,5.2)

func ring_out(foe):
	foe.dropping = true
	foe.dazed = 0
	foe.rise = 1.5
	foe.state = "gone"
	foe.shadow.hide()
	flourish("out",1.2)
	say(foe,"Time out!",1.2)
	game.sound.cue_at("fall",foe.position,1.5,-9)
	game.saga.pay(3,foe.position+Vector3.UP)
