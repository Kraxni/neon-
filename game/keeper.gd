extends Node3D
## Small masked husks charge or throw seeds. The keeper changes the rules each verse.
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
var trace
var ward
var burn_ticks = 0
var burn_clock = 0.0
var stagger = 0.0
var resolve_time = 0.0
var stun_guard = 0.0

func build(world,index,type,element,p):
	game = world
	kit = world.kit
	stage = index
	kind = type
	position = Map.on_land(index,p)
	elapsed = absf(p.x)
	strafe = -1.0 if p.x<0 else 1.0
	maximum = [61+stage*24,54+stage*19,1450,345+stage*55][kind]
	hp = maximum
	body = kit.node(self)
	kit.part(self,"disc",Vector3.UP*.087,Vector3(1.25,.023,.99),"373555")
	var color = Map.COLORS[element]
	trace = kit.part(self,"box",Vector3.ZERO,Vector3.ONE,CRIMSON,1)
	trace.hide()
	if kind==3:
		radius=1.15
		body.scale=Vector3.ONE*1.56
	if kind==2:
		radius = 1.72
		body.scale = Vector3.ONE*2.45
	kit.part(body,"orb",Vector3.ZERO,Vector3(1.39,1.21,1.19),INK)
	kit.part(body,"orb",Vector3(0,-.033,.252),Vector3(1.19,.8,.95),"21102e")
	halo = kit.part(body,"hoop",Vector3(0,.08,-.39),Vector3.ONE*1.79,color,1,Vector3(PI/2,0,0))
	pulse = kit.part(body,"box",Vector3(0,.26,.658),Vector3(.198,.198,.1),color,1,Vector3(0,0,PI/4))
	for side in [-1,1]:
		eyes.append(kit.part(body,"orb",Vector3(side*.232,.02,.693),Vector3(.227,.113,.088),CRIMSON,1,Vector3(0,0,.45*side)))
		kit.part(body,"drop",Vector3(side*.477,.507,.057),Vector3(.32,.87,.33),GOLD if kind==2 else "7c3975",0,Vector3(0,0,-side*.55))
		var fin = kit.node(body,Vector3(side*.529,0,-.122))
		fins.append(fin)
		for i in (2 if kind==0 else 4):
			var s = 1.0 if kind==0 else 1.76
			kit.part(fin,"drop",Vector3(side*.29*s,-.22*i,-.09*i),Vector3(.27,.72*s,.3),["924592","653976","422256","c05b87"][i],0,Vector3(0,0,-side*(.92+.35*i)))
	if kind==0:
		for side in [-1,1]:
			for j in 3:
				var angle=side*(1.21+j*.4)
				kit.part(body,"drop",Vector3(.53*sin(angle),.54*cos(angle),-.23),Vector3(.17,.57,.21),"843469",0,Vector3(0,0,-angle))
	if kind==1:
		for side in [-1,1]:
			kit.part(body,"drop",Vector3(.23*side,-.56,.03),Vector3(.23,.82,.24),"df6091",0,Vector3(0,0,PI+side*.23))
		kit.part(body,"disc",Vector3.UP*.47,Vector3(1.58,.12,1.58),"e69166")
		kit.part(body,"bell",Vector3.UP*.67,Vector3(1.31,.45,1.31),"763e89")
	if kind==3:
		for side in [-1,1]:
			kit.part(body,"stone",Vector3(side*.37,.22,.53),Vector3(.43,.68,.27),GOLD,0,Vector3(0,0,-side*.76))
			kit.part(body,"drop",Vector3(.62*side,.62,-.21),Vector3(.35,1.4,.39),color,1,Vector3(0,0,-side*.6))
			kit.part(body,"bell",Vector3(.74*side,-.4,.19),Vector3(.38,.53,.38),GOLD)
		kit.part(body,"bell",Vector3.DOWN*.66,Vector3(1.19,.87,1.19),"573070")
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
		for j in 9:
			var v = Vector3.RIGHT.rotated(Vector3.UP,j*TAU/9)
			kit.part(crown,"needle",v*.43,Vector3(.23,.77,.25),GOLD)
		kit.part(crown,"hoop",Vector3.DOWN*.07,Vector3.ONE*.99,GOLD)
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

func set_element(element):
	affinity = element
	# Fire beats Nature, Water beats Fire, Nature beats Wind, Wind beats Water.
	weak = [1,3,0,2][element]
	for mesh in [halo,pulse]:
		mesh.material_override = kit.material(Map.COLORS[element],1)

func interrupt():
	if hp<=0 or kind>=2 or resolve_time>0: return
	resolve_time = 2.2
	stagger = .46
	state = "rest"
	timer = .65
	trace.hide()
	tell.hide()
	game.battle.pulse(position+Vector3.UP*.65,GOLD,2.1)

func take_hit(damage,el,dir):
	if hp<=0: return
	var strong = el==weak
	damage *= 2 if strong else 1
	if kind==2 and not strong: damage = maxi(1,int(damage*.32))
	hp -= damage
	flash = .14
	if kind<2:
		if el==1: slow = 1.65
		if el==2 and stun_guard<=0:
			stun = .61
			stun_guard = 1.41
		push(dir*(1.38 if el==3 else .14))
	game.hit_effect(position+Vector3.UP*body.position.y,damage,el,strong)
	if hp<=0:
		state = "gone"
		tell.hide()
		trace.hide()
		return
	if kind==2 and hp<=maximum*(.76-.25*phase) and phase<3:
		phase += 1
		set_element([2,0,3,1][phase])
		game.battle.refrain.ring(position)
		game.shout("The keeper shifts    •    Use "+Map.ELEMENTS[weak],2.4)
		game.sound.cue("chime",.78)
		game.burst(position,Map.COLORS[affinity],28,3.0)
		state = "rest"
		timer = 1.15
		tell.hide()
		trace.hide()

func push(v):
	var q = position+v
	for rune in game.island.runes:
		if rune.stage!=stage: continue
		var gap=q-rune.pos
		if gap.length()<radius+.53:
			q=rune.pos+gap.normalized()*(radius+.53)
	position = Map.on_land(stage,Map.CENTERS[stage]+Map.flat(q-Map.CENTERS[stage]).limit_length(Map.RADII[stage]-radius-1.26))

func animate(dt):
	elapsed += dt
	flash = maxf(flash-dt,0)
	body.position.y = [.83,1.43,2.12,2.13][kind]+sin(elapsed*3.6)*.132
	var recoil = smoothstep(0,.46,stagger)
	body.rotation.x = -.62*recoil
	body.rotation.z = sin(elapsed*2)*.06+.25*recoil*sin(elapsed*27)
	var stretch = .16 if state=="tell" else -.12 if flash>0 else 0.0
	body.scale = Vector3(1.0+stretch,1.0-stretch,1.0+stretch)*([1.0,1.0,2.45,1.56][kind])
	if crown:
		crown.rotation.y = elapsed*.76
		ward.rotation.z = elapsed*(.5+.22*phase)
		ward.scale = Vector3.ONE*(1.33 if state=="tell" else 1.0)
	for i in 2:
		fins[i].rotation.z = (i*2-1)*(.24*sin(elapsed*6)+(.92 if state=="tell" else 0.0))
		eyes[i].scale.y = .21 if state=="tell" else .113
	halo.rotation.z += dt
	halo.scale = Vector3.ONE*(2.29 if flash>0 else 1.79)
	pulse.visible = flash==0

func step(dt,others):
	animate(dt)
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
	if mark_timer<=0: mark=-1
	resolve_time = maxf(0,resolve_time-dt)
	stagger = maxf(0,stagger-dt)
	if stun>0 or stagger>0 or hp<=0: return
	dt *= .48 if slow>0 else 1.0
	timer -= dt
	var delta_pos = Map.flat(game.player.position-position)
	var distance = delta_pos.length()
	var dir = delta_pos.normalized()
	if state=="sleep":
		if distance>10.0 and kind<2 and hp==maximum: return
		state = "rest"
		timer = .4+fmod(elapsed,.7)
	if state=="tell":
		if timer<=0: strike()
		return
	if state=="charge":
		push(charge_dir*dt*(15 if kind==2 else 11))
		if game.test_hit(position,radius+.46):
			timer = 0
		if timer<=0:
			state = "rest"
			timer = 1.05
		return
	if distance>.1: rotation.y = atan2(dir.x,dir.z)
	var reach = [4.25,8.5,11,11.5][kind]
	var speed = [2.51,1.83,2.1,2.38][kind]
	var tangent = dir.cross(Vector3.UP)*strafe
	if kind==1 and distance>=4 and distance<reach-.86:
		push(tangent*dt*speed*.76)
	elif kind==0 and distance>reach and distance<7:
		push((dir+tangent*.32).normalized()*dt*speed)
	elif distance>reach-.86:
		push(dir*dt*speed)
	elif kind==1 and distance<4:
		push(-dir*dt*speed)
	elif kind>=2 and distance<3:
		push(-dir*dt*speed*.76)
	for other in others:
		if other==self: continue
		var separation = position-other.position
		if separation.length()<radius+other.radius+.3:
			push(separation.normalized()*dt*2.5)
	if distance<reach and timer<=0:
		# Leave a gap between starts, while allowing overlapping threats.
		for ally in others:
			if ally!=self and ally.state=="tell" and ally.windup-ally.timer<.28:
				timer = .12
				return
		state = "tell"
		strafe *= -1
		if kind==1:
			var predicted = delta_pos+game.speed.limit_length(6)*.32
			if predicted.length()>.1: dir = predicted.normalized()
		attack = ([1,0,2,1,2][attack_index%5] if kind==2 else mini(2,kind))
		charge_dir = dir if distance>.01 else Vector3.BACK
		rotation.y = atan2(charge_dir.x,charge_dir.z)
		if attack==0 or kind==1:
			var length = 8.5 if kind==2 else (9.0 if kind==1 else 5.5)
			trace.scale = Vector3(.116,.023,length)
			trace.position = Vector3(0,.151,length*.5)
			trace.show()
		timer = (.91-phase*.06) if kind==2 else .73
		windup = timer
		attack_index += 1
		tell.show()
		tell.scale = [Vector3(radius+.2,1,5.5 if kind==0 else 8.5),Vector3(1.29,1,1.29),Vector3(3.5,1,3.5)][attack]
		if attack==0:
			tell.position.z = trace.position.z
			tell.scale = Vector3(radius+.46,1,trace.scale.z*.5)
		else:
			tell.position.z = 0
		if kind<2: game.sound.cue("warn",1.26 if kind==1 else 1.08,-19)
		if kind==2: game.sound.cue("warn",1.0+phase*.08)

func strike():
	tell.hide()
	trace.hide()
	if kind==3:
		var spells=game.battle.refrain
		match stage:
			1:
				var player_pos=game.player.position
				var right=charge_dir.cross(Vector3.UP)
				for i in [-1,0,1]: spells.rain_at(player_pos+right*i*2.68,absf(i)*.28)
			2: spells.fan(position,charge_dir)
			3: spells.ring(position)
		state="rest"
		timer=1.46
		game.sound.cue("warn",1.22,-14)
		return
	if attack==0:
		state = "charge"
		timer = .56 if kind==2 else .5
		return
	var count = 1 if kind==1 else (5+phase*2 if attack==1 else 14+phase*2)
	for j in count:
		var angle = (j-(count-1)*.5)*.165 if attack==1 else j*TAU/count
		game.hostile_shot(position,charge_dir.rotated(Vector3.UP,angle),kind==2)
	state = "rest"
	timer = .88-phase*.106 if kind==2 else 1.93
