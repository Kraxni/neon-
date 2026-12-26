extends Node3D
const Map = preload("res://game/chart.gd")
const Keeper = preload("res://game/keeper.gd")
const WAVES = [
	[[2,-1,0,2],[-3,-5,0,2]],
	[[-3,1,0,0],[5,-4,1,2],[0,-6,4,0]],
	[[4,-1,0,3],[-4,-4,1,0],[-5,4,0,3],[6,-6,5,2]],
	[[-5,3,1,1],[5,4,0,2],[3,-3,4,0],[-4,-6,5,1],[0,-7,0,1]],
	[[0,-2,2,2]]]
const SHOTS = [
	# speed, lifetime, power, cooldown
	[17.0,.68,16,.32],[14.0,.72,7,.48],[12.0,.89,23,.76],[21.0,.65,12,.24]
]
var game
var kit
var enemies = []
var shots = []
var effects = []
var ribbons = preload("res://game/spellwork.gd").new()
var motes = preload("res://game/motes.gd").new()
var numbers = []
var locked = null
var flick_armed = true
var reticle = .0
var aim = null
var last_element = 0
const WINDUP = .72
const HEAVY_REST = 2.4
var charging = false
var charge_time = 0.0
var heavy_ready = false
var heavy_rest = 0.0
var combo = 0
var chain_time = 0.0
var counter = 0.0
var challenger = null
var cooldown = 0.0
var surge = 0.0
var pearl_delay = 0.
var pearl_target
var serial = 0
var life_sap = 0
var arts = preload("res://game/forge_arts.gd").new()
var brawl = preload("res://game/brawl.gd").new()
var refrain = preload("res://game/refrain.gd").new()

func setup(world):
	game = world
	kit = world.kit
	add_child(ribbons)
	ribbons.setup(world)
	add_child(motes)
	motes.setup(kit)
	add_child(refrain)
	refrain.setup(world)
	add_child(arts)
	arts.setup(world)
	brawl.setup(world)

func begin_charge():
	if heavy_rest>0 or heavy_ready or game.dash>0: return
	charging = true

func release_charge():
	if not charging: return
	charging = false
	if charge_time>=WINDUP:
		heavy_ready = true
	else:
		game.attack_buffer = true
		charge_time = 0.0

func cancel_charge():
	charging = false
	charge_time = 0.0
	heavy_ready = false
	game.spirit.charge = 0.0

func reset_chain():
	pearl_delay=0.
	pearl_target=null
	game.spirit.hurl.reset()
	cancel_charge()
	heavy_rest = 0.0
	combo = 0
	chain_time = 0.0
	counter = 0.0
	challenger = null

func opportunity(source):
	game.saga.answer()
	brawl.slow_motion(.95)
	brawl.flourish("dodge",.7)
	arts.dodge()
	counter = .95
	cooldown = 0.0
	challenger = source if is_instance_valid(source) else null

func clear():
	brawl.reset()
	locked = null
	flick_armed = true
	reticle = 0.
	reset_chain()
	refrain.reset()
	arts.reset()
	game.saga.duo.disarm()
	for foe in enemies: foe.queue_free()
	for shot in shots: shot.node.queue_free()
	for fx in effects: fx.node.queue_free()
	enemies.clear()
	shots.clear()
	effects.clear()
	motes.reset()
	game.flair.reset()
	ribbons.reset()
	numbers.clear()
	cooldown = 0
	life_sap = 0
	aim = null

func wave(i):
	for entry in WAVES[i]:
		enlist(Keeper.new(),i,entry[2],entry[3],Map.CENTERS[i]+Vector3(entry[0],0,entry[1]))

func guard(i):
	var p=Map.CENTERS[i]+Vector3.FORWARD*5.9
	if i==2: p.x-=2.6
	var foe=enlist(Keeper.new(),i,3,[2,0,3,1][i],p)
	burst(p,Map.COLORS[foe.affinity],26,3.5)
	game.sound.cue("warn",.78)
	game.shout(["","The diver    •    Dodge falling shards","The weaver    •    Evade its volleys","The drummer    •    Jump the pulse"][i],3.4)

func enlist(foe,index,kind,element,p):
	add_child(foe)
	foe.build(game,index,kind,element,p)
	toughen(foe)
	enemies.append(foe)
	return foe

func toughen(foe):
	foe.maximum = maxi(1,roundi(foe.maximum*game.options.terms().hp*(game.saga.duo.TOUGHER if game.saga.duo.on else 1.0)*(game.saga.outing.stamina(foe) if game.saga.outing else 1.0)))
	foe.hp = foe.maximum

func toggle_lock():
	if locked:
		locked = null
		return
	acquire()
	locked = aim
	if locked:
		reticle = .28
		game.sound.cue("shift",1.4,-17)

func focus_next(direction=1):
	# Positive goes right. Measure from the selected foe so rapid taps
	# need not wait for the camera to finish rotating.
	lock_vector()
	if not locked:
		toggle_lock()
		return
	var hero = game.player.position
	var current = locked.position-hero
	var bearing = atan2(current.x,-current.z)
	var best = INF
	var choice = null
	for foe in enemies:
		if foe==locked or foe.hp<=0 or foe.away(): continue
		var delta = Map.flat(foe.position-hero)
		if delta.length()>9.2+foe.radius: continue
		var angle = fposmod(direction*(atan2(delta.x,-delta.z)-bearing),TAU)
		var cost = angle+delta.length()*.006
		if cost<best:
			best = cost
			choice = foe
	if choice!=null:
		locked = choice
		aim = choice
		reticle = .28
		game.sound.cue("shift",1.52,-19)

func camera_axis(value):
	if absf(value)<.24: flick_armed = true
	if not locked: return value
	if absf(value)>.68 and flick_armed:
		flick_armed = false
		focus_next(1 if value>0 else -1)
	return .0

func lock_vector():
	if not is_instance_valid(locked) or locked.hp<=0 or locked.away():
		locked = null
		return Vector3.ZERO
	var gap = Map.flat(locked.position-game.player.position)
	if gap.length()>9.65+locked.radius:
		locked = null
		return Vector3.ZERO
	return gap

func acquire():
	lock_vector()
	if locked:
		aim = locked
		return
	if counter>0 and is_instance_valid(challenger) and challenger.hp>0:
		if Map.flat(challenger.position-game.player.position).length()<14:
			aim = challenger
			return
	var best = INF
	var previous = aim
	var forward = Vector3.FORWARD.rotated(Vector3.UP,game.camera.yaw)
	aim = null
	for foe in enemies:
		var gap = Map.flat(foe.position-game.player.position)
		var dist = gap.length()
		if foe.hp<=0 or foe.away() or dist>9.2+foe.radius: continue
		var alignment = gap.normalized().dot(forward)
		var score = dist-2.5*alignment
		if previous==foe: score -= 1.15
		if foe.state=="charge" or dist<2: score -= 1.6
		if not game.camera.is_position_in_frustum(foe.position+Vector3.UP): score += 2.2
		if score<best:
			best = score
			aim = foe

func bolt(p,dir,element,enemy=false,speed=0.0,target=null):
	serial += 1
	var n = kit.node(self,p)
	var tint = "ff3457" if enemy else Map.COLORS[element]
	var s = .48 if enemy else [.37,.28,.5,.32][element]
	var hand = enemy and game.saga.active
	# In the story the hero throws the thing itself, not a ball of it.
	var plain = not enemy and game.saga.active
	var core
	if plain: game.flair.sheets.shot(n,element,s)
	else: core = kit.part(n,"orb",Vector3.ZERO,Vector3(s,s,s*1.28),tint,1 if enemy else 13+element)
	if not hand and not plain: kit.part(n,"orb",Vector3(0,0,s*.38),Vector3.ONE*s*.76,"fffbbd",1)
	if enemy:
		# In the story they are stolen seconds: a thin hand, thrown point first.
		if hand:
			core.scale *= Vector3(.22,.22,.80)
			core.material_override = kit.material("ffab7c",1)
			kit.part(n,"PropNeedle",Vector3.BACK*s*.5,Vector3(1.25,1.0,1.6),"ffffff",40,Vector3(-PI/2,0,0))
			game.flair.sheets.shot(n,4,s)
		else: kit.part(n,"drop",Vector3.FORWARD*s*.89,Vector3(s*.92,s*2,s*.92),tint,1,Vector3(-PI/2,0,0))
	elif not plain:
		kit.part(n,"drop",Vector3.FORWARD*s*.72,Vector3(s*.75,s*1.32,s*.75),tint,13+element,Vector3(-PI/2,0,0))
	if enemy:
		if not hand: kit.part(n,"hoop",Vector3.ZERO,Vector3.ONE*.65,"941e5c",0,Vector3(.9,0,.4))
	elif plain: pass
	elif element==3:
		kit.part(n,"line",Vector3.ZERO,Vector3(1.8,.6,.76),tint,1)
	elif element==2:
		for side in [-1,1]:
			kit.part(n,"bud",Vector3(side*.32,0,0),Vector3(.44,.15,.21),"67c46f",0,Vector3(0,side*.5,0))
	if not enemy and not plain:
		if element==0:
			for j in 3:
				var a = TAU*j/3
				var flame = kit.node(n)
				flame.rotation.z = a
				kit.part(flame,"HuskPlume",Vector3(0,s*.32,s*.22),Vector3(.54,.83,.56),"ffcf4e" if j==1 else "ff6337",1,Vector3(-1.57,0,.16))
		elif element==1:
			kit.part(n,"hoop",Vector3.FORWARD*.15,Vector3(.42,.32,.42),"b6ffff",1,Vector3(1.57,0,0))
		elif element==2:
			kit.part(n,"StarBloom",Vector3.BACK*.23,Vector3.ONE*.56,"ffde8b",9,Vector3(1.57,0,0))
		elif element==3:
			kit.part(n,"line",Vector3.ZERO,Vector3(1.46,.29,.51),"fbf8ff",1,Vector3(0,.52,.37))
	n.rotation.y = atan2(dir.x,dir.z)
	n.reset_physics_interpolation()
	var life = 2.6 if enemy else SHOTS[element][1]
	shots.append({"node":n,"grown":0.0 if plain else 1.0,"full":Vector3.ONE,"direction":dir,"speed":speed if enemy else SHOTS[element][0],
		"left":life,"enemy":enemy,"element":element,"target":target,"trail":0.0,"id":serial,"hits":[],"power":1.0,"loft":0.0,"owner":null,"riposte":false,"charged":false,"primary":true,"art":-1,"triggered":false,"finisher":false,"skill":-1,"returning":false})

# A throw has two halves. The press settles what is thrown and the body winds
# up for it; it leaves when the hand gets there. Asked for outright, both at once.
func shoot():
	if cooldown>0: return
	take_aim()
	let_fly()

func take_aim():
	if cooldown>0: return
	if game.spirit.hurl.order!=null: let_fly()
	var el = game.element
	var dir = game.spirit.facing
	if aim:
		dir = Map.flat(aim.position-game.player.position).normalized()
		if dir==Vector3.ZERO: dir = game.spirit.facing
		game.spirit.facing = dir
	last_element = el
	game.queued_cast = 0.0
	var riposte = counter>0
	var charged = heavy_ready and not riposte
	if charged:
		heavy_rest = HEAVY_REST
	cancel_charge()
	counter = 0.0
	challenger = null
	combo = 3 if riposte or charged else combo%3+1
	game.spirit.cast_pose(combo)
	var power = [1.0,1.1,1.55][combo-1]
	if charged: power = 2.65
	if riposte: power = 2.25
	cooldown = SHOTS[el][3]*[.88,.84,1.32][combo-1]
	chain_time = cooldown+.43
	if combo==3: game.sound.cue("shift",.83,-15)
	# The weapon stays out for as long as the other hand is busy.
	if game.blade.drawn>0: game.blade.drawn = maxf(game.blade.drawn,1.1)
	# An answer comes back faster than it was sent.
	game.spirit.hurl.begin(game.spirit,el,combo,game.blade.armed(),{"el":el,"beat":combo,"dir":dir,"target":aim,"power":power,"riposte":riposte,"charged":charged,
		"skill":game.mastery.equipped(game,el),"art":game.mastery.forge(game,el)},.7 if riposte or charged else 1.0)

func let_fly():
	var hurl = game.spirit.hurl
	var o = hurl.order
	hurl.order = null
	var el = o.el
	var heavy = o.beat==3
	var target = o.target if is_instance_valid(o.target) and o.target.hp>0 else aim
	var start = game.player.position+Vector3.UP*(1.06+game.spirit.position.y*.63)
	var palm = hurl.spot(game.spirit,game.blade.armed())
	var dir = Map.flat(target.position-start).normalized() if target else o.dir
	if dir==Vector3.ZERO: dir = o.dir
	game.sound.cue(Map.ELEMENTS[el].to_lower(),[1.0,1.14,.83][o.beat-1],-12)
	if heavy: pulse(game.player.position+Vector3.UP*(game.spirit.position.y+.1) if game.saga.active else start,Map.GOLD if o.riposte else Map.COLORS[el],2.2)
	var count = 1
	if el==1:
		count = 5 if heavy and o.skill==1 else 3
		if heavy and o.skill==0:
			pulse(start,Map.COLORS[1],7.0)
			for incoming in shots:
				if incoming.enemy and incoming.node.position.distance_to(start)<3.5: incoming.left = 0
	# From the hand itself, unless that is somehow on the far side of the target.
	var from = palm if Map.flat(palm-start).length()<1.5 else start+dir*.33
	for i in count:
		var angle = (i-floori(count*.5))*(.10 if heavy else .23) if el==1 else 0.0
		var ray = dir.rotated(Vector3.UP,angle)
		bolt(from,ray,el,false,0.0,target if angle==0 else null)
		var shot = shots.back()
		shot.skill = o.skill
		shot.art = o.art
		shot.charged = o.charged
		shot.primary = angle==0
		shot.power = o.power
		shot.finisher = heavy
		if heavy:
			if o.charged:
				if shot.primary: game.effects.halo(shot.node,Vector3.ZERO,1.72,Map.COLORS[el])
				shot.node.scale *= 1.25
				shot.speed *= 1.17
			if o.riposte:
				shot.left += .31
				shot.riposte = true
				shot.speed *= 1.19
				kit.part(shot.node,"line",Vector3.ZERO,Vector3.ONE*.94,Map.GOLD,1,Vector3(PI/2,0,0))
			shot.speed *= 1.25
			shot.node.scale *= 1.42
			if game.saga.active: game.flair.sheets.crown(shot.node,el,[.37,.28,.5,.32][el])
			else: kit.part(shot.node,"line",Vector3.ZERO,Vector3.ONE*.62,Map.GOLD,1,Vector3(PI/2,0,0))
	if not game.saga.active:
		burst(from+dir*.25,Map.COLORS[el],4,.58)
		return
	game.flair.let_go(from,el,dir,heavy)
	if heavy:
		game.flair.puff(game.player.position+Vector3.UP*game.spirit.position.y,3,2.0)
		game.camera.shake = maxf(game.camera.shake,.10 if o.charged else .05)

func strike(foe,s):
	if game.saga.outing: game.saga.outing.struck("riposte" if s.riposte else "cast")
	var el = s.element
	s.hits.append(foe)
	arts.impact(foe,s)
	brawl.dazzle(foe,.2 if s.finisher else .06) if brawl.live() else null
	brawl.flourish("cast%d"%el,.4 if s.finisher else .16)
	surge = minf(1, surge+(.09 if el==1 else .16))
	if s.riposte:
		if game.archive.board.pearl and s.primary and not s.get("echoed",false):
			s.echoed=true
			pearl_target=foe
			pearl_delay=.26
		game.hit_pause = .052
		surge = minf(1.0,surge+.08)
		if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.082)
	if s.finisher:
		if s.power>=2.0:
			foe.break_guard()
			if foe.guardian: foe.guardian.interrupt(el,s.riposte)
			else: foe.interrupt()
		var impact = foe.position+Vector3.UP*foe.body.position.y
		if s.primary:
			var center = impact-Vector3.UP*.33
			if el in [1,2]: center = foe.position+Vector3.UP*.19
			ribbons.hit(center,el,1.68 if s.charged else 1.19,s.riposte)
			burst(impact,Map.GOLD,8,3.1)
			if el==1:
				for j in 16:
					var flow = Vector3.RIGHT.rotated(Vector3.UP,j*TAU/16)
					mote(center+flow*.33,"d9ffff",flow*(3.86+.73*cos(j))+Vector3.UP*(2.3+1.7*sin(j*7)),.11,.43,1.86)
			if s.charged:
				match el:
					0:
						# A charged explosion carries its heat past the first target.
						for other in enemies:
							if other!=foe and other.position.distance_to(foe.position)<4.1:
								other.burn_ticks = maxi(other.burn_ticks,2)
								other.burn_clock = .44
					1:
						# The central crest turns away shots at the point of impact.
						for incoming in shots:
							if incoming.enemy and incoming.node.position.distance_to(impact)<3.1:
								incoming.left = 0
								burst(incoming.node.position,Map.COLORS[1],4,1.8)
					2:
						if foe.is_husk(): foe.stun = maxf(foe.stun,1.15)
					3:
						game.recovery = maxf(0,game.recovery-.37)
		if el==0 and s.skill==0:
			foe.burn_ticks = 3
			foe.burn_clock = .44
		if el==2:
			foe.stun_guard = 0.0
			if s.skill==1:
				pulse(foe.position+Vector3.UP*.2,Map.COLORS[2],6.0)
				for other in enemies:
					if other.is_husk() and other.position.distance_to(foe.position)<3:
						other.stun = maxf(other.stun,.82)
		if el==3 and foe.is_husk(): foe.push(s.direction*.68)
	if s.finisher and el!=1:
		for i in 7:
			var tangent = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/7)
			mote(foe.position+Vector3.UP,Map.COLORS[el],tangent*4.6+Vector3.UP*2.5,.075,.23,4.2)
	foe.take_hit(roundi(SHOTS[el][2]*s.power)+mark_hit(foe,el,s.art)+(3 if game.gifts&2 else 0),el,Map.flat(s.direction).normalized())
	if el==2:
		life_sap += 1
		if life_sap%(3 if s.skill==0 else 4)==0: game.saga.tonic()
	if el==0:
		pulse(s.node.position,Map.COLORS[el],2.8)
		var radius = 3.7 if s.finisher else 2.45
		if s.skill==1: radius += 1.4
		for other in enemies:
			if other!=foe and other.position.distance_to(foe.position)<radius:
				other.take_hit(14 if s.finisher else 7,el,s.direction)
	if el!=3: s.left = 0.0

func advance(dt,s):
	if s.left<=0 or game.mode!="play": return
	s.left -= dt
	var n = s.node
	if s.grown<1:
		# It opens as it leaves, so it never stands through whoever threw it.
		if s.grown==0: s.full = n.scale
		s.grown = minf(1,s.grown+dt/.11)
		n.scale = s.full*lerpf(.25,1.0,ease(s.grown,.5))
	var prior = n.position
	if s.element==3 and s.finisher and s.skill==1 and s.left<.23:
		if not s.returning:
			s.returning = true
			s.hits.clear()
			s.power *= .55
			s.left = .83
			pulse(n.position,Map.COLORS[3],1.64)
	if s.returning:
		var home = game.player.position+Vector3.UP-n.position
		if home.length()<.55:
			s.left = 0
			return
		s.direction = home.normalized()
	elif is_instance_valid(s.target) and s.target.hp>0:
		var v = s.target.position+Vector3.UP*s.target.body.position.y-n.position
		s.direction = s.direction.lerp(v.normalized(),minf(1.0,dt*13)).normalized()
	n.position += s.direction*s.speed*dt
	if s.loft>0:
		var drop = minf(s.loft,dt*3.15)
		n.position.y -= drop
		s.loft -= drop
	n.rotation.y = atan2(s.direction.x,s.direction.z)
	if not s.enemy:
		n.rotation.x = -asin(clampf(s.direction.y,-1,1))
		n.rotation.z += dt*[11.3,3.8,6.2,8.6][s.element]
		var width = [.175,.084,.148,.121][s.element]*(1.63 if s.finisher else 1.0)
		if s.primary or not game.low:
			ribbons.track(s.id,n.position,s.element,width,.16 if s.finisher else .102,s.riposte)
	s.trail -= dt
	if s.trail<0 and game.saga.active and not s.enemy:
		s.trail = .030 if s.finisher else .045
		game.flair.shed(n.position-s.direction*.3,s.element,s.direction)
	elif s.trail<0:
		s.trail = .035
		var tint = "ff5355" if s.enemy else Map.COLORS[s.element]
		mote(n.position,tint,-s.direction*1.2+Vector3.UP*.35,.13,.21,1.85)
		if s.finisher:
			var swirl = Vector3.UP.rotated(s.direction,s.left*25)
			mote(n.position+swirl*.26,Map.GOLD,swirl*1.8-s.direction,.081,.28,2.2)
	if s.enemy:
		# Test the travelled segment against the moving hurt volume. A late
		# step must not skip over a well-timed evade or a nearby projectile.
		if game.saga.duo.all(meets.bind(s,prior)): s.left = 0
	else:
		var hits = []
		var segment = Map.flat(n.position-prior)
		for foe in enemies:
			if foe.hp<=0 or foe in s.hits or foe.away(): continue
			if s.riposte and is_instance_valid(s.target) and s.target.hp>0 and s.target!=foe: continue
			var gap = Map.flat(foe.position-prior)
			var radius = foe.radius+(.68 if s.element==3 else .23)
			var length_sq = maxf(.000001,segment.length_squared())
			var projection = gap.dot(segment)/length_sq
			if (gap-segment*clampf(projection,0,1)).length_squared()<radius*radius:
				var perpendicular = (gap-segment*projection).length_squared()
				var extent = sqrt(maxf(0.,radius*radius-perpendicular)/length_sq)
				hits.append([maxf(.0,projection-extent),foe])
		if hits.size()>1: hits.sort_custom(func(a,b): return a[0]<b[0])
		for hit in hits:
			var foe = hit[1]
			if foe.hp>0:
				if s.element!=3: n.position = prior.lerp(n.position,hit[0])
				strike(foe,s)
				if s.left<=0: break

# Half of the band a shot sweeps, the same that warning.gd paints for it.
const WIDE = preload("res://game/warning.gd").THREAD
func meets(s,prior):
	var n = s.node
	var hero = game.player.position+Vector3.UP*(.86+game.spirit.position.y)
	var old_hero = game.dodge_origin+Vector3.UP*(.86+game.dodge_air)
	var wide = WIDE if game.saga.active else .61
	var touching = crosses(prior,n.position,hero,wide,.86)
	return (touching and arts.block()) or game.test_zone(touching,game.perfect_window>0 and crosses(prior,n.position,old_hero,wide,.86),s.owner)

static func crosses(from,to,center,radius,height):
	# Intersect the swept vertical interval and the horizontal footprint.
	var d = to-from
	var a = .0
	var b = 1.
	if absf(d.y)<.00001:
		if absf(from.y-center.y)>=height: return false
	else:
		var mid = (center.y-from.y)/d.y
		var reach = height/absf(d.y)
		a = maxf(.0,mid-reach)
		b = minf(1.,mid+reach)
		if a>b: return false
	var axis = Map.flat(d)
	var gap = Map.flat(center-from)
	var u = clampf(gap.dot(axis)/maxf(.000001,axis.length_squared()),a,b)
	return (gap-axis*u).length_squared()<radius*radius

func echo(dt):
	if pearl_delay<=0: return
	pearl_delay=maxf(0.,pearl_delay-dt)
	if pearl_delay>0: return
	var target=pearl_target
	pearl_target=null
	if not is_instance_valid(target) or target.hp<=0 or not enemies.has(target): return
	var origin=game.player.position+Vector3.UP*(1.76+game.spirit.position.y)
	var dir=(target.position+Vector3.UP*target.body.position.y-origin).normalized()
	bolt(origin,dir,1,false,0.,target)
	var echo_shot=shots.back()
	echo_shot.power=.76
	echo_shot.speed*=1.18
	echo_shot.node.scale=Vector3.ONE*1.32
	kit.part(echo_shot.node,"ReefDart",Vector3.ZERO,Vector3.ONE*.72,"8df2ff",30,Vector3(0,-PI/2,0))
	game.sound.cue("tinkle",1.33,-14)

# What one pair of hands goes through each tick, before and after the foes move.
func wind(dt):
	reticle = maxf(.0,reticle-dt)
	heavy_rest = maxf(0,heavy_rest-dt)
	if charging:
		var was_full = charge_time>=WINDUP
		charge_time = minf(WINDUP,charge_time+dt)
		if not was_full and charge_time>=WINDUP:
			game.sound.cue("chime",1.37,-13)
			pulse(game.player.position+Vector3.UP,Map.GOLD,1.85)
	game.spirit.charge = smoothstep(0,WINDUP,charge_time)
	counter = maxf(0,counter-dt)
	if counter==0: challenger = null
	chain_time = maxf(0,chain_time-dt)
	if chain_time<=0: combo = 0
	cooldown -= dt
	game.spirit.hurl.tick(dt)

func loose(shooting):
	acquire()
	if (heavy_ready or (shooting and not charging)) and game.mode=="play" and game.dash<=0: take_aim()
	var hurl = game.spirit.hurl
	if hurl.order==null: return
	# Whatever cuts the throw short, what was gathered still goes.
	if game.saga.active: hurl.show(game.spirit,game.flair,game.blade.armed())
	if hurl.due() or game.dash>0 or game.blade.busy() or game.reel>0: let_fly()

func tick(dt,shooting):
	echo(dt)
	wind(dt)
	arts.tick(dt)
	brawl.tick(dt)
	game.saga.turns.tick(dt)
	# A perfect read slows everyone except the hero.
	var pace = dt*(brawl.SLOW if brawl.warp>0 else 1.0)*game.saga.flow()
	refrain.tick(pace)
	if game.saga.outing:
		pace *= game.saga.outing.haste()
		game.saga.outing.struck("")
	if game.saga.duo.on: game.saga.duo.drive(enemies,pace,dt)
	else:
		for foe in enemies: foe.step(own_pace(foe,pace,dt),enemies)
	loose(shooting)
	for i in range(shots.size()-1,-1,-1):
		var s = shots[i]
		advance(pace*game.saga.slack(s.node.position) if s.enemy else dt,s)
		if s.left<=0:
			s.node.queue_free()
			shots.remove_at(i)
	for i in range(enemies.size()-1,-1,-1):
		var foe = enemies[i]
		if foe.hp>0: continue
		if foe.has_method("bow_out"): foe.bow_out()
		elif foe.guardian and game.saga.active: finale(foe)
		else: burst(foe.position+Vector3.UP,"ffd26f",21,2.7)
		pulse(foe.position+Vector3.UP*.2,"fff5b0",3.6)
		foe.queue_free()
		if aim==foe: aim=null
		if locked==foe: locked=null
		if challenger==foe: challenger=null
		game.saga.duo.forget(foe)
		enemies.remove_at(i)
		if game.gifts&8: game.heal()
		game.saga.on_kill(foe)
		game.sound.cue("chime",1.46,-13)
		if enemies.is_empty():
			refrain.reset()
			for s in shots: s.left=0
			game.cleared()
	animate(dt)

# Champions are too large to stop altogether.
func own_pace(foe,pace,dt):
	var here = game.saga.slack(foe.position)
	return maxf(pace,dt*.35)*(lerpf(here,1,.45) if here<1 else 1.0) if foe.guardian else pace*here

func animate(dt):
	motes.tick(dt)
	game.flair.tick(dt)
	ribbons.tick(dt)
	for i in range(effects.size()-1,-1,-1):
		var fx = effects[i]
		fx.age += dt
		var t = fx.age/fx.life
		if t>=1:
			fx.node.queue_free()
			effects.remove_at(i)
			continue
		fx.node.scale = Vector3(1,.33,1)*(.1+fx.size*(1-pow(1-t,3)))
	for i in range(numbers.size()-1,-1,-1):
		numbers[i].life -= dt
		numbers[i].pos.y += dt*1.63
		if numbers[i].life<=0: numbers.remove_at(i)

func pulse(p,tint,size):
	game.flair.wave(p-Vector3.UP*.06,tint,size*.5,.36)

func mote(p,tint,velocity,size,duration,ratio=1.0):
	if game.saga.active: size *= .58
	if game.low and motes.count>=144: return
	motes.emit(p,tint,velocity,size,duration,ratio)

func burst(p,tint,count,force):
	for i in count:
		var vel = Vector3(randf_range(-1,1),randf_range(.3,1.43),randf_range(-1,1))*force
		mote(p,tint,vel,randf_range(.043,.124),randf_range(.26,.62),1.62 if force>2.3 else 1.0)

# A second school within the mark window consumes both for a reaction.
func mark_hit(foe,el,art=-1):
	var first = foe.mark
	# One more distinct school after a reaction completes a three-note chord.
	if foe.chord>0 and foe.chord_time>0 and (foe.chord & (1<<el))==0:
		foe.chord = 0
		foe.chord_time = 0
		foe.mark = -1
		surge = minf(1.0,surge+.25)
		heavy_rest = maxf(0,heavy_rest-1.2)
		foe.interrupt(true)
		var point = foe.position+Vector3.UP*foe.body.position.y
		ribbons.hit(point,el,1.61,true)
		numbers.append({"pos":point+Vector3.UP*1.4,"text":"Full chord","life":.95,"strong":true})
		game.sound.cue("answer",1.12,-11)
		if game.hollow.progress>=5:
			pulse(point,Map.GOLD,8.6)
			for shot in shots:
				if shot.enemy and shot.node.position.distance_squared_to(point)<25:
					shot.left=0
		return 24
	if first<0 or el==first:
		if first<0: foe.set_meta("noted",game.saga.duo.side)
		foe.mark = el
		foe.mark_timer = 2.65
		return 0
	foe.mark = -1
	var pair = game.saga.duo.answered(foe)
	if pair: game.saga.duo.reward(foe)
	var key = (1<<el)|(1<<first)
	if el==2 and art==1: arts.pollen(foe)
	foe.chord = key
	foe.chord_time = 2.45
	var title = {3:"Steam",5:"Wildfire",9:"Firestorm",6:"Bloom",10:"Squall",12:"Briar gale"}[key]
	var p = foe.position+Vector3.UP
	numbers.append({"pos":p+Vector3.UP*1.7,"text":title,"life":.82,"strong":true})
	ribbons.hit(p-Vector3.UP*.48,first,1.39)
	pulse(p,Map.COLORS[first],4.1)
	burst(p,Map.COLORS[el],13,3.6)
	game.sound.cue("shift",1.5,-10)
	match key:
		3: # Steam blankets nearby enemies.
			for other in enemies:
				if other.position.distance_to(foe.position)<5: other.slow=2.4
		6: game.saga.tonic()
		10: # Squalls sweep incoming shots away.
			for s in shots:
				if s.enemy and s.node.position.distance_to(foe.position)<6: s.left=0
		12:
			if foe.is_husk(): foe.stun=1.36
		5,9:
			for other in enemies:
				if other==foe or other.position.distance_to(foe.position)>=4.75: continue
				var dir = Map.flat(other.position-foe.position).normalized()
				if key==5:
					other.burn_ticks = maxi(other.burn_ticks,2)
					other.burn_clock = .44
				elif other.is_husk(): other.push(-dir*1.24)
				other.take_hit(24,0,dir)
	return roundi((31 if key in [5,9] else 19)*(game.saga.duo.TOGETHER if pair else 1.0))

func nova():
	if surge<1.0 or game.dash>0: return
	surge=0.0
	var el=game.element
	var center=game.player.position
	game.spirit.cast_pose(3)
	game.spirit.hurl.burst(game.spirit,el)
	game.camera.shake=.18
	game.options.shake(.7,1.0,.35)
	game.invincible=maxf(game.invincible,.58)
	game.sound.cue("open",1.41,-8)
	ribbons.hit(center+Vector3.UP*.24,el,4.6)
	if el==1: game.invincible = maxf(game.invincible,1.18)
	if el==2 and not enemies.is_empty(): game.heal()
	if el==3:
		game.recovery = 0
		game.double_jump = false
	for j in 32:
		var dir=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/32)
		mote(center+dir+Vector3.UP*.4,Map.COLORS[el],dir*14+Vector3.UP*3,.29,.55)
	for j in 3:
		pulse(center+Vector3.UP*(.19+.4*j),Map.COLORS[el],15-j)
	for s in shots:
		if s.enemy: s.left=0
	for foe in enemies:
		var v=foe.position-center
		if v.length()<7.5+foe.radius:
			if el==0:
				foe.burn_ticks = maxi(foe.burn_ticks,3)
				foe.burn_clock = .44
			foe.take_hit(roundi(46*(1+.02*(game.mastery.level(game)-1)))+mark_hit(foe,el),el,v.normalized())
			if foe.kind!=2: foe.push(v.normalized()*2)
	# Nova can finish a chord, but never feeds its own meter.
	surge = 0.0
	game.saga.duo.chorus()

# The last blow against a champion gets the whole stage to itself.
func finale(foe):
	var fx = game.flair
	var p = foe.position
	fx.quake(p,foe.affinity,2.3)
	for i in 3: fx.wave(p,["fff2d8",fx.PALE[foe.affinity],"ffcf6a"][i],8.0+3.5*i,.6+.22*i)
	fx.add(fx.STAR,p+Vector3.UP*2.2,"fffdf0",4.2,.4,Vector3.ZERO,1.3,0)
	fx.add(fx.RING,p+Vector3.UP*2.2,"ffe39a",1.0,.6,Vector3.ZERO,5.0,0)
	fx.sparks(p+Vector3.UP*2,Vector3.UP,34,"ffe6b0",15,1.6,.09)
	fx.puff(p,16,7.0,"f6ead8",.9)
	fx.rush(1.0)
	brawl.warp = maxf(brawl.warp,1.1)
	game.hit_pause = maxf(game.hit_pause,.2)
	game.camera.punch(Vector3.DOWN,1.4)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.24)
