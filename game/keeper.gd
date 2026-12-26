extends Node3D
## The first two husks teach charge and ranged attacks. Shell and kite
## variations ask the player to break a guard or commit after a wingbeat.
const Guardian = preload("res://game/guardian.gd")
const WarningPath = preload("res://game/warning.gd")
const Sheer = preload("res://game/sheer.gd")
const SHELL = 4
const KITE = 5
const FLIGHT = .32
const HEALTH = [61,54,1450,345,74,52]
const GROWTH = [24,19,0,55,18,16]
const REACH = [4.25,8.5,11.0,11.5,5.1,9.15]
const SPEED = [2.51,1.83,2.1,2.38,1.94,2.24]
const SIZES = [1.0,1.0,2.45,1.56,1.09,.94]
# How far a champion runs when it runs.
const CHARGE = 8.6
const HEIGHT = [.83,1.43,2.12,2.13,1.01,1.89]
const Map = preload("res://game/chart.gd")
const INK = "361f4d"
const GOLD = "ffb955"
const CRIMSON = "ff3f58"
var kit
var game
var body
var crown
var eyes := []
var fins := []
var halo
var pulse
var stage = 0
# Which sentry costume and score a guardian wears.
var theme = -1
var affinity = 0
var kind = 0
var hp = 0
var maximum = 0
var phase = 0
var state = "sleep"
var timer = 0.0
var elapsed = 0.0
var stun = 0.0
var slow = 0.0
var flash = 0.0
var charge_dir = Vector3.ZERO
var attack_index = 0
var attack = 0
var tell
var windup = 0.0
var strafe = 1.0
var weak = 0
var radius = .61
var mark = -1
var mark_timer = 0.0
var chord_time = 0.0
var chord = 0
var trace
var ward
var burn_ticks = 0
var burn_clock = 0.0
var stagger = 0.0
var resolve_time = 0.0
var stun_guard = 0.0
var home = Vector3.ZERO
var broken = 0.0
var guard_blend = 0.0
var shutters = []
var swept = Vector3.ZERO
var evade_time = 0.0
var patrol = 0.0
var block_feedback = 0.0
var ready_blend = 0.0
var attack_length = 0.0
var aim_angles = []
var release = 0.0
var feet = []
var motion = 0.0
var previous = Vector3.ZERO
var shadow
var guardian = null
var veil = 0.0
var screens = []
# Written by brawl.gd while a foe is off its feet or seeing stars.
var lift = 0.0
var rise = 0.0
var flung = Vector3.ZERO
var daze = 0.0
var dazed = 0.0
var spiked = false
var dropping = false
var cue = {"state":"","gleamed":false,"dust":0.0}

func is_husk():
	return kind!=2 and kind!=3

# Somewhere a plain blow cannot reach, and how a heavy one brings it back.
func away(): return guardian!=null and guardian.out_of_reach()

# Two hearts instead of one.
func heavy_blow():
	if not game.saga.active: return false
	if guardian: return attack in guardian.HEAVY
	return state=="charge"

func unearth(): pass

func guarded():
	return kind==SHELL and broken<=0 and stagger<=0 and stun<=0 and state in ["rest","tell","sleep"]

func break_guard():
	if not guarded(): return
	broken = 3.15
	game.battle.pulse(position+Vector3.UP*.8,GOLD,3.25)
	game.battle.numbers.append({"pos":position+Vector3.UP*2.35,"text":"Guard broken","life":.81,"strong":true})
	game.sound.cue_at("plate",position,.94,-10)


func build(world,index,type,element,p):
	game = world
	kit = world.kit
	stage = index
	if theme<0: theme = mini(index,4)
	kind = type
	position = Map.on_land(index,p)
	elapsed = absf(p.x)
	strafe = -1.0 if p.x<0 else 1.0
	home = position
	previous = position
	evade_time = 1.4+fposmod(p.z,1.0)
	maximum = HEALTH[kind]+Map.rank(stage)*GROWTH[kind]
	hp = maximum
	body = kit.node(self)
	shadow = game.effects.shadow_pad(self)
	var color = Map.COLORS[element]
	trace = WarningPath.new()
	add_child(trace)
	radius = [.61,.61,1.72,1.15,.79,.62][kind]
	body.scale=Vector3.ONE*SIZES[kind]
	kit.part(body,"HuskMask",Vector3.ZERO,Vector3(1.12,1.17,1.1),INK)
	kit.part(body,"orb",Vector3(0,-.033,.252),Vector3(1.19,.8,.95),"21102e")
	halo = kit.part(body,"hoop",Vector3(0,.08,-.39),Vector3.ONE*1.79,color,1,Vector3(PI/2,0,0))
	pulse = kit.part(body,"box",Vector3(0,.26,.658),Vector3(.198,.198,.1),color,1,Vector3(0,0,PI/4))
	for side in [-1,1]:
		eyes.append(kit.part(body,"orb",Vector3(side*.232,.02,.693),Vector3(.227,.113,.088),CRIMSON,1,Vector3(0,0,.45*side)))
		var cheek = kit.node(body)
		cheek.scale.x = side
		kit.part(cheek,"HuskEar",Vector3(.46,.365,.036),Vector3.ONE*(1.24 if kind==KITE else .91),GOLD if kind in [2,SHELL] else "954375")
		kit.part(cheek,"HuskBrow",Vector3(.24,.078,.628),Vector3.ONE,GOLD if kind in [2,3,SHELL] else "9b4686")
		var fin = kit.node(body,Vector3(side*.529,0,-.122))
		fins.append(fin)
		fin.scale.x=side
		if kind==KITE:
			for j in 6:
				var angle = 1.09+j*.27
				kit.part(fin,"HuskPlume",Vector3(.1,-j*.058,-j*.13),Vector3(1.37,1.33-j*.095,1.47),["f68959","be4278","983978","673587","452f82","eec47c"][j],0,Vector3(.22,0,-angle))
			kit.part(fin,"HuskEar",Vector3(.24,.02,.078),Vector3(.89,1.49,1.02),GOLD,0,Vector3(.24,0,-1.38))
		elif kind!=SHELL:
			for i in (2 if kind==0 else 4):
				var s = 1.0 if kind==0 else 1.63
				kit.part(fin,"HuskPlume",Vector3(.167,-.162*i,-.068*i),Vector3(1.13,.738*s,1.6),["924592","653976","422256","c05b87"][i],0,Vector3(0,0,-(.86+.55*i)))
		if kind in [0,SHELL]:
			var limb = kit.node(body,Vector3(side*.42,-.39,.02))
			limb.scale.x = side
			kit.part(limb,"HuskClaw",Vector3.ZERO,Vector3(.91,.84,1.23),"9a436a" if kind==0 else "b48458")
			feet.append(limb)
	if kind==SHELL:
		kit.part(body,"HuskShell",Vector3.ZERO,Vector3.ONE,"215e71")
		kit.part(body,"HuskRim",Vector3.DOWN*.16,Vector3.ONE,GOLD)
		for side in [-1,1]:
			var shutter = kit.node(body,Vector3(.57*side,-.21,.51))
			shutter.scale.x = side
			kit.part(shutter,"HuskPlate",Vector3.ZERO,Vector3(1.1,1.16,1.05),"ffdc80")
			kit.part(shutter,"HuskPlate",Vector3(.01,0,.047),Vector3(.94,.995,1.15),"2c7f85")
			kit.part(shutter,"box",Vector3(-.064,-.126,.31),Vector3(.186,.186,.074),color,1,Vector3(0,0,.78))
			shutters.append(shutter)
	if kind==KITE:
		kit.part(body,"HuskBeak",Vector3(0,-.12,.68),Vector3.ONE*.95,GOLD)
		for side in [-1,1]:
			kit.part(body,"HuskPlume",Vector3(side*.21,-.34,-.11),Vector3(1,.92,1),"c75c85",0,Vector3(-.42,0,PI-.39*side))
	if kind==0:
		for side in [-1,1]:
			for j in 3:
				var angle=side*(1.21+j*.4)
				kit.part(body,"drop",Vector3(.53*sin(angle),.54*cos(angle),-.23),Vector3(.17,.57,.21),"843469",0,Vector3(0,0,-angle))
	if kind==1:
		for side in [-1,1]:
			kit.part(body,"drop",Vector3(.23*side,-.56,.03),Vector3(.23,.82,.24),"df6091",0,Vector3(0,0,PI+side*.23))
		kit.part(body,"disc",Vector3.UP*.47,Vector3(1.58,.12,1.58),"e69166")
		kit.part(body,"HuskCowl",Vector3.UP*.51,Vector3(.97,.78,.93),"763e89")
	if kind==3:
		for side in [-1,1]:
			kit.part(body,"stone",Vector3(side*.37,.22,.53),Vector3(.43,.68,.27),GOLD,0,Vector3(0,0,-side*.76))
			kit.part(body,"drop",Vector3(.62*side,.62,-.21),Vector3(.35,1.4,.39),color,1,Vector3(0,0,-side*.6))
			kit.part(body,"bell",Vector3(.74*side,-.4,.19),Vector3(.38,.53,.38),GOLD)
		kit.part(body,"KeeperDrum",Vector3.DOWN*.66,Vector3(1.01,.88,1.01),"573070")
		kit.part(body,"disc",Vector3.DOWN*1.07,Vector3(1.31,.09,1.31),GOLD)
		kit.part(body,"bud",Vector3.DOWN*1.18,Vector3.ONE*.27,color,1)
	if kind==2:
		# A suspended brass mask, fluted breastplate and an orbit of tuned pipes.
		ward = kit.node(body)
		for side in [-1,1]:
			kit.part(body,"hoop",Vector3(side*.239,.026,.659),Vector3(.472,.27,.472),GOLD,0,Vector3(PI/2,0,.5))
			kit.part(body,"drop",Vector3(side*.407,.219,.626),Vector3(.14,.704,.14),"ffe699",0,Vector3(0,0,-side*.91))
			for j in 3:
				kit.part(body,"drop",Vector3(side*(.26+j*.117),-.371+j*.067,.407),Vector3(.156,.52,.14),"95509a",0,Vector3(0,0,PI+side*.3))
		kit.part(body,"needle",Vector3(0,-.19,.764),Vector3(.208,.39,.235),GOLD,0,Vector3(PI,0,0))
		for j in 12:
			var off = Vector3.RIGHT.rotated(Vector3.BACK,j*TAU/12)
			kit.part(ward,"bell",off*1.03+Vector3.FORWARD*.32,Vector3(.159,.35,.167),"e87e48",0,Vector3(0,0,j*TAU/12-PI*.5))
		crown = kit.node(body,Vector3.UP*.59)
		kit.part(crown,"KeeperCrown",Vector3.DOWN*.076,Vector3(1,.57,1),"e47a3c")
		for j in 9:
			var v = Vector3.RIGHT.rotated(Vector3.UP,j*TAU/9)
			kit.part(crown,"needle",v*.43+Vector3.UP*.16,Vector3(.23,.68,.25),GOLD)
		kit.part(crown,"hoop",Vector3.DOWN*.07,Vector3.ONE*.99,GOLD)
	if not is_husk():
		guardian = Guardian.new()
		guardian.bind(self)
	kit.pack(body,eyes+[halo,pulse])
	for wing in fins: kit.pack(wing)
	if crown:
		kit.pack(ward)
		kit.pack(crown)
	set_element(element)
	tell = kit.node(self)
	tell.visible = false
	kit.part(tell,"line",Vector3.UP*.135,Vector3(2,1,2),CRIMSON,1)
	kit.part(tell,"line",Vector3.UP*.14,Vector3(1.85,1,1),"ffb873",1)
	kit.part(tell,"box",Vector3(0,.13,.5),Vector3(.034,.015,.96),"ff8980",1)
	animate(0)

# Thin out while blocking the view of the hero. Attack warnings stay solid.
# A sculpted figure leaves the plain one it grew from in the cupboard.
func worn(n):
	if not body.is_ancestor_of(n): return true
	while n!=body:
		if not n.visible: return false
		n = n.get_parent()
	return true

func screen(dt):
	var lens = game.camera.position
	var line = game.player.position+Vector3.UP-lens
	var along = (position-lens).dot(line*Vector3(1,0,1))/maxf(.01,(line*Vector3(1,0,1)).length_squared())
	var point = lens+line*along
	var top = position.y+(3.9 if guardian else 2.3)
	var blocks = along>.05 and along<.93 and point.y<top and Map.flat(point-position).length()<radius+.35
	var goal = 1.0 if blocks else 0.0
	if veil==goal: return
	if veil==0:
		screens = find_children("*","GeometryInstance3D",true,false).filter(func(n): return not tell.is_ancestor_of(n) and not trace.is_ancestor_of(n) and n!=trace and worn(n))
	veil = move_toward(veil,goal,dt*5.5)
	for n in screens:
		if is_instance_valid(n): Sheer.veil(n,veil)

# Batted by the blade, or caught in a Fusewick blast. Fusewicks override both.
func swat(_dir): return false

func blasted(power,dir):
	break_guard()
	take_hit(power,0,dir)

# A blow rocks whoever is wearing the costume.
func jolt(dir,amount):
	var figure = get_meta("figure") if has_meta("figure") else null
	if is_instance_valid(figure) and figure.has_method("jolt"): figure.jolt(dir,amount)

func set_element(element):
	affinity = element
	# Fire beats Nature, Water beats Fire, Nature beats Wind, Wind beats Water.
	weak = [1,3,0,2][element]
	for mesh in [halo,pulse]:
		mesh.material_override = kit.material(Map.COLORS[element],1)

# Once a blow is on its way a sword does not stop it. A parry does, and so do
# an art and a full chord. That is what makes mashing a bad idea.
func braced():
	return hp>0 and game.saga.turns.on() and is_husk() and state in game.saga.turns.BUSY and game.battle.counter<=0 and game.blade.act<0

func shrug(at):
	game.flair.sparks(at,Vector3.UP,4,"ff8a6a",6,.7)
	game.sound.cue_at("block",position,1.5,-15)

func interrupt(answered=false):
	if hp<=0 or not is_husk() or resolve_time>0 and not answered: return
	if not answered and braced(): return
	resolve_time = 2.2
	stagger = .46
	state = "rest"
	timer = .65
	trace.hide()
	tell.hide()
	game.battle.pulse(position+Vector3.UP*.65,GOLD,2.1)

func take_hit(damage,el,dir):
	if hp<=0: return
	if game.saga.active: damage = roundi(damage*game.saga.company.weight(self))
	if guardian and guardian.scored:
		if guardian.watching:
			if block_feedback<=0:
				block_feedback = .8
				game.battle.numbers.append({"pos":position+Vector3.UP*3.4,"text":"Not yet","life":.7,"strong":false})
			return
		# On its guard it hardly feels a thing. Out of breath it feels everything.
		damage = maxi(1,roundi(damage*(1.7 if guardian.open_now() or dazed>0 else .6)))
	if game.saga.outing:
		damage = game.saga.outing.weigh(damage,self)
		if damage<=0: return
	var strong = el==weak
	if guarded():
		if strong:
			break_guard()
		elif dir.dot(Vector3.BACK.rotated(Vector3.UP,rotation.y))<-.13:
			damage = maxf(1,roundi(damage*.33))
			if block_feedback<=0:
				game.battle.numbers.append({"pos":position+Vector3.UP*2,"text":"Guard","life":.62,"strong":false})
				block_feedback = .51
	damage *= 2 if strong else 1
	if kind==2 and not strong: damage = maxi(1,int(damage*.32))
	hp -= damage
	flash = .14
	if is_husk():
		if el==1: slow = 1.65
		if el==2 and stun_guard<=0 and not braced():
			stun = maxf(stun,.61)
			stun_guard = 1.41
		push(dir*(1.38 if el==3 else .14)*(.2 if braced() else 1.0))
	game.hit_effect(position+Vector3.UP*body.position.y,damage,el,strong,get_instance_id())
	if hp<=0:
		state = "gone"
		tell.hide()
		trace.hide()
		if is_husk(): game.sound.cue_at("pop",position,randf_range(.94,1.1),-8)
		return
	if guardian: guardian.shift_if_due()

func push(v):
	var q = position+v
	for rune in game.island.runes:
		if rune.stage!=stage: continue
		var gap=Map.flat(q-rune.pos)
		if gap.length()<radius+.53:
			q=rune.pos+gap.normalized()*(radius+.53)
	position = Map.on_land(stage,Map.center(stage)+Map.flat(q-Map.center(stage)).limit_length(Map.radius(stage)-radius-1.26))

func animate(dt):
	elapsed += dt
	flash = maxf(flash-dt,0)
	var traveling = Map.flat(position-previous).length()
	previous = position
	motion += minf(traveling,.42)*5.31
	var pace = clampf(traveling/maxf(.001,dt*2.1),0,1)
	ready_blend = lerpf(ready_blend,1.0 if state=="tell" else 0.0,1-exp(-dt*14))
	release = maxf(release-dt,0)
	var snap = sin(PI*(1-release/.29))
	var squash = ready_blend*(.8+.2*sin(24*elapsed))
	var recoil = smoothstep(0,.46,stagger)
	var float_height = .09 if kind in [0,SHELL] else .132
	var flap = sin(elapsed*(12.7 if kind==KITE else 5.6))
	var flight = sin(PI*clampf(timer/FLIGHT,0,1)) if state=="swoop" else 0.0
	body.position.y = HEIGHT[kind]+sin(elapsed*3.6)*float_height-.17*squash+.16*snap+.36*flight
	if not feet.is_empty(): body.position.y += .119*absf(sin(motion))*pace
	body.position.y += lift
	body.rotation.x = -.62*recoil-.21*squash+.28*snap+.15*pace
	if lift>0 or dazed>0:
		recoil = 1.0 if lift>0 else .55
		body.rotation.x = -.5*recoil if lift>0 else .22
	body.rotation.z = sin(elapsed*2)*.06+.25*recoil*sin(elapsed*27)+.42*flight*strafe
	var stretch = .13*squash-.11*snap-.081*flash/.14
	body.scale = Vector3(1.0+stretch,1.0-stretch,1.0+stretch)*SIZES[kind]
	var q = position-Map.center(stage)
	var h = Map.relief(stage,q.x,q.z)
	var slope = Vector3(h-Map.relief(stage,q.x+.16,q.z),.16,h-Map.relief(stage,q.x,q.z+.16))
	shadow.quaternion = Quaternion(Vector3.UP,slope.normalized().rotated(Vector3.UP,-rotation.y))
	shadow.position.y = .195 if Map.wet_feet(stage,position) else .092
	shadow.scale = Vector3(1,.1,.82)*(radius*2.04-float_height*sin(elapsed*3.6)-.2*flight)
	if crown:
		crown.rotation.y = elapsed*.76
		ward.rotation.z = elapsed*(.5+.22*phase)
		ward.scale = Vector3.ONE*(1.0+.33*ready_blend)
	guard_blend = lerpf(guard_blend,1.0 if guarded() else 0.0,1-exp(-dt*17))
	for i in 2:
		var side = i*2-1
		fins[i].rotation.z = side*((.51 if kind==KITE else .24)*flap+.79*squash-.34*snap)
		eyes[i].scale.y = .113+.102*ready_blend-.072*recoil
		if not feet.is_empty():
			feet[i].rotation.x = side*sin(motion)*.59*pace-.29*snap
		if not shutters.is_empty():
			shutters[i].position = Vector3(side*(.84-.497*guard_blend),-.29-.073*guard_blend,.41+.331*guard_blend)
			shutters[i].rotation.z = side*(.23-1.10*guard_blend)
			shutters[i].rotation.y = side*(1.22-.97*guard_blend)
	halo.rotation.z += dt
	halo.scale = Vector3.ONE*(1.79+flash*3.1)
	pulse.visible = flash==0 and not has_meta("figure")
	if guardian: guardian.pose(dt)

func step(dt,others):
	animate(dt)
	screen(dt)
	broken = maxf(broken-dt,0)
	block_feedback = maxf(block_feedback-dt,0)
	evade_time = maxf(evade_time-dt,0)
	if burn_ticks>0 and hp>0:
		burn_clock -= dt
		if burn_clock<=0:
			burn_clock = .44
			burn_ticks -= 1
			take_hit(4,0,Vector3.ZERO)
			game.burst(position+Vector3.UP,"ff9550",5,1.5)
	slow = maxf(0,slow-dt)
	stun = maxf(0,stun-dt)
	stun_guard -= dt
	mark_timer -= dt
	chord_time = maxf(0,chord_time-dt)
	if chord_time==0: chord = 0
	if mark_timer<=0: mark=-1
	resolve_time = maxf(0,resolve_time-dt)
	stagger = maxf(0,stagger-dt)
	if game.saga.active and game.battle.brawl.carry(self,dt,others): return
	if stun>0 or stagger>0 or hp<=0: return
	dt *= .48 if slow>0 else 1.0
	timer -= dt
	var delta_pos = Map.flat(game.player.position-position)
	var distance = delta_pos.length()
	var dir = delta_pos.normalized()
	if state=="sleep":
		if distance>10.0 and is_husk() and hp==maximum:
			# Patrol a small loop beside the post. Never follow players out onto a bridge.
			patrol += dt*.84
			var a = patrol+home.x
			var loop = home+Vector3(1.14*sin(a),0,.87*cos(2*a))
			var move = Map.flat(loop-position).limit_length(dt*1.34)
			if move.length_squared()>.000001:
				rotation.y = lerp_angle(rotation.y,atan2(move.x,move.z),1-exp(-dt*5))
				push(move)
			return
		state = "rest"
		timer = 1.19 if guardian else .4+fmod(elapsed,.7)
	if think(dt,distance,dir,others): return
	if state=="tell":
		# Reproject the warning if Wind displaced its caster during the tell.
		if trace.visible and Map.flat(trace.start-position).length_squared()>.04:
			trace.lane(stage,trace.distance,girth() if attack==0 else .143,[0.0] if attack==0 else aim_angles,attack==0)
		var progress = clampf(1-timer/windup,0,1)
		if trace.visible: trace.sweep(progress)
		tell.rotation.y = progress*PI
		tell.scale = Vector3.ONE*(1+radius*.82)*(1-.48*progress)
		if timer<=0: strike()
		return
	if state=="charge":
		var story = game.saga.active
		var velocity = 15.0 if kind==2 else (10.0 if kind==SHELL else 11.0)
		if story and guardian: velocity = CHARGE/.52
		push(charge_dir*minf(dt,maxf(0,timer+dt))*velocity)
		if story and not guardian:
			# A beetle is low enough to jump over.
			if game.test_low(.80,position,girth(),INF,0.0,self): timer = 0
		elif game.test_hit(position,girth(),INF,0.0,self):
			timer = 0
		if timer<=0:
			state = "rest"
			timer = 1.21 if kind==SHELL else (.35 if guardian and guardian.scored else 1.05)
			if kind==SHELL: broken = maxf(broken,1.12)
		return
	if distance>.1: rotation.y = atan2(dir.x,dir.z)
	if state=="swoop":
		var t0 = clampf(1-(timer+dt)/FLIGHT,0,1)
		var t1 = clampf(1-timer/FLIGHT,0,1)
		push(swept*(smoothstep(0,1,t1)-smoothstep(0,1,t0)))
		if timer<=0:
			state = "rest"
			timer = .31
		return
	var reach = REACH[kind]
	var speed = SPEED[kind]
	var tangent = dir.cross(Vector3.UP)*strafe
	if kind==KITE and evade_time<=0 and distance<7.65 and (game.battle.charging or game.battle.aim==self):
		state = "swoop"
		timer = FLIGHT
		swept = tangent*1.93-dir*(.83 if distance<4 else 0.0)
		evade_time = 3.85
		game.battle.burst(position+Vector3.UP*1.7,"ffa67b",5,1.6)
		return
	if kind in [1,KITE] and distance>=4 and distance<reach-.86:
		push(tangent*dt*speed*.76)
	elif kind in [0,SHELL] and distance>reach and distance<7:
		push((dir+tangent*.32).normalized()*dt*speed)
	elif distance>reach-.86:
		push(dir*dt*speed)
	elif kind in [1,KITE] and distance<4:
		push(-dir*dt*speed)
	elif not is_husk() and distance<3:
		push(-dir*dt*speed*.76)
	for other in others:
		if other==self: continue
		var separation = Map.flat(position-other.position)
		if separation.length()<radius+other.radius+.3:
			push(separation.normalized()*dt*2.5)
	if distance<reach and timer<=0:
		if game.saga.turns.on():
			if game.saga.turns.may(self): prepare(dir,distance)
			else: timer = .1
			return
		for ally in others:
			if ally==self or ally.hp<=0: continue
			if ally.state=="tell" and (ally.windup-ally.timer<.33 or absf(ally.timer-next_windup()*game.options.terms().tell)<.28):
				timer = .16
				return
		prepare(dir,distance)

# How far either side of itself a charge connects. The mark uses the same number.
func girth(): return radius+(.46 if not game.saga.active else (.36 if guardian else .30))

# Story creatures replace everything below the shared reactions.
func think(dt,distance,dir,_others): return guardian!=null and guardian.conduct(dt,distance,dir)

func heavyweight(): return false

func parried(): pass

func next_windup():
	if guardian: return guardian.windup()
	if kind==SHELL: return .97
	if kind==KITE: return .86
	return .73

func prepare(dir,distance):
	state = "tell"
	strafe *= -1
	if kind in [1,KITE]:
		var predicted = Map.flat(game.player.position-position)+game.speed.limit_length(6)*.32
		if predicted.length()>.1: dir = predicted.normalized()
	attack = [0,1,0,2,0,1][kind]
	if guardian: attack = guardian.choose()
	charge_dir = dir if distance>.01 else Vector3.BACK
	rotation.y = atan2(charge_dir.x,charge_dir.z)
	aim_angles = []
	attack_length = 0
	if attack==0:
		attack_length = 8.4 if kind==2 else (6.2 if kind==SHELL else 5.5)
		if guardian and guardian.scored: attack_length = CHARGE
		trace.lane(stage,attack_length+(girth() if game.saga.active else 0.0),girth(),[0.0],true)
	elif guardian and attack==guardian.FAN:
		aim_angles = [-.56,-.28,0.0,.28,.56]
		trace.lane(stage,11,.141,aim_angles,false)
	elif guardian and attack==guardian.WHEEL:
		for j in 12: aim_angles.append(j*TAU/12)
		trace.lane(stage,11,.145,aim_angles,false)
	elif attack==1:
		var count = 1 if kind==1 else (3 if kind==KITE else 5+phase*2)
		for j in count:
			aim_angles.append((j-(count-1)*.5)*(.27 if kind==KITE else .165))
		trace.lane(stage,11.3 if kind==2 else 9.8,.143,aim_angles,false)
	timer = next_windup()*game.options.terms().tell
	windup = timer
	attack_index += 1
	# The floor mark is the whole truth in the story; no second ring beside it.
	tell.visible = not game.saga.active or not trace.visible
	tell.scale = Vector3.ONE*(1+radius*.82)
	if is_husk(): game.sound.cue_at("tell",position,[1.0,1.16,1,1,.76,1.3][kind],-8)
	if guardian: game.sound.cue_at("warn",position,.85+phase*.08,-9)

func strike():
	release = .29
	tell.hide()
	trace.hide()
	if guardian and guardian.strike(): return
	if attack==0:
		state = "charge"
		timer = .56 if kind==2 else (.62 if kind==SHELL else .5)
		if guardian and guardian.scored: timer = .52
		return
	for angle in aim_angles:
		game.hostile_shot(position,charge_dir.rotated(Vector3.UP,angle),kind==2)
		var shot = game.battle.shots.back()
		shot.loft = maxf(body.position.y-.83,0.0)
		shot.node.position.y += shot.loft
		shot.owner = self
	state = "rest"
	timer = (.30 if guardian.scored else 1.05-phase*.08) if guardian else 1.93
