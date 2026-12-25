extends "res://game/foe.gd"
## The seven that live in one hour each and nowhere else. Every one has a
## single idea, a moment when it is open, and one trick that beats it early:
## a toaster that has to reload, a kettle Water puts out, a worm a heavy blow
## shakes out of the floor, a weathercock that makes itself dizzy, a snuffer
## that must light its candle to strike, a paper doll that comes in two, and a
## metronome everybody else keeps time to.
const Warning = preload("res://game/warning.gd")
const TOAST_SPAN = 1.3
const JET = 6.4
const SWEEP = 1.7
const ARC = .75
const HUM = 9.0
static var bread
var bakes = []
var salvo = 0
var pause = 0.0
var heat = 1.0
var steam = 0.0
var sunk = 0.0
var pages = 0.0
var whirl = 0.0
var dim = 0.0
var gloom = 0.0
var half = false
var twin = null
var beat = 0
var hoops = []
var lit = Vector3.ZERO
var flicker = null
var reel = []

func build(world,index,type,element,p):
	super.build(world,index,type,element,p)
	if role==POPPER and bread==null:
		var whole = fetch("popper")
		bread = whole.find_child("slice_a_mesh",true,false).mesh
		whole.free()
	if role==DOLL: reel = [joints.body.scale]

# In the floor, or in the dark. Only a blow that shakes the ground finds it.
func away(): return hp>0 and lift<=0 and ((role==WORM and state in ["under","mound"]) or (role==SNUFFER and state=="dark"))

func unearth():
	if not away(): return
	sunk = 0
	dim = 0
	lift = .05
	rise = 5.0
	state = "rest"
	timer = .8
	tell.hide()
	game.battle.numbers.append({"pos":position+Vector3.UP*2.3,"text":"Found you","life":1.0,"strong":true})
	game.flair.crack(position,"ffe08a",1.8)
	game.flair.puff(position,10,4.0,"f2e2d4",.5)
	game.sound.cue_at("slam",position,1.3,-7)
	daze = .99
	game.battle.brawl.dazzle(self,.1)

func open_now(): return state in ["stuck","reload","dizzy"] or (role==SNUFFER and state=="tell")

func take_hit(damage,el,dir):
	if away() and dir!=Vector3.ZERO: return
	if hp>0 and state in ["reload","dizzy"] or role==SNUFFER and state=="tell": damage = roundi(damage*1.5)
	super.take_hit(damage,el,dir)
	if hp<=0: return
	if role==STOKER and el==1 and heat>0 and state in ["tell","blow","rest"]:
		heat -= .34
		game.flair.puff(position+Vector3.UP*1.3,3,1.6,"e8f6ff",.4)
		if heat<=0:
			heat = 0
			pause = 6.0
			state = "rest"
			timer = 1.0
			tell.hide()
			trace.hide()
			game.battle.numbers.append({"pos":position+Vector3.UP*2.6,"text":"Put out","life":1.1,"strong":true})
			game.sound.cue_at("wading",position,1.4,-3)
			game.flair.puff(position+Vector3.UP,12,4.0,"f4fbff",.7)
			daze = .99
			game.battle.brawl.dazzle(self,.1)
	if role==SNUFFER and state=="tell":
		tell.hide()
		state = "rest"
		timer = 1.2
		daze = .99
		game.battle.brawl.dazzle(self,.1)
	if role==DOLL and not half and hp<maximum*.5: tear()

# Down the fold, into two thinner and much crosser ones.
func tear():
	half = true
	hp = maxi(1,hp)
	game.flair.puff(position+Vector3.UP,10,4.4,"fffdf8",.36)
	game.sound.cue_at("crack",position,1.6,-5)
	game.battle.numbers.append({"pos":position+Vector3.UP*2.6,"text":"In two","life":1.0,"strong":true})
	var other = load("res://game/resident.gd").new()
	other.half = true
	var across = Vector3.RIGHT.rotated(Vector3.UP,rotation.y)
	game.battle.add_child(other)
	other.build(game,stage,DOLL,affinity,position+across*1.3)
	other.maximum = maximum
	other.hp = hp
	other.strafe = -strafe
	other.state = "rest"
	other.timer = 1.1
	other.twin = weakref(self)
	twin = weakref(other)
	game.battle.enemies.append(other)
	push(-across*1.3)
	state = "rest"
	timer = .7
	tell.hide()
	trace.hide()

func interrupt(answered=false):
	if away(): return
	if role==METRONOME: pause = 1.6
	super.interrupt(answered)

func bow_out():
	for b in bakes: scrap(b)
	bakes.clear()
	for h in hoops: h.node.queue_free()
	hoops.clear()
	super.bow_out()

func scrap(b):
	b.node.queue_free()
	b.mark.queue_free()

func step(dt,others):
	if not bakes.is_empty(): fly_toast(dt)
	if not hoops.is_empty(): spread(dt)
	super.step(dt,others)
	if role==METRONOME and hp>0 and dazed<=0 and lift<=0 and stagger<=0: conduct(dt,others)

# Loose feet, and a different sort of trouble for each.
func decide(dt,distance,dir,others):
	if state=="sleep":
		state = "rest"
		timer = .5+fmod(elapsed,.8)
	clang = maxf(0,clang-dt)
	pause = maxf(0,pause-dt)
	match role:
		POPPER: popper(dt,distance,dir,others)
		STOKER: stoker(dt,distance,dir,others)
		WORM: worm(dt,distance,dir,others)
		COCK: cock(dt,distance,dir,others)
		SNUFFER: snuffer(dt,distance,dir,others)
		DOLL: doll(dt,distance,dir,others)
		METRONOME: metronome(dt,distance,dir,others)
	return true

func drift(dir,distance,near,far,pace,dt,others):
	var side = dir.cross(Vector3.UP)*strafe
	if distance<near: push((-dir+side*.6).normalized()*dt*pace)
	elif distance>far: push((dir+side*.35).normalized()*dt*pace)
	else: push(side*dt*pace*.6)
	apart(others,dt)

func ground_ahead(lead=.3): return Map.on_land(stage,game.player.position+game.speed.limit_length(6)*lead)

# Three slices, then a very public wait for the next three.
func popper(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			drift(dir,distance,3.8,7.6,2.7,dt,others)
			if timer<=0 and distance<10.5 and not crowded(others):
				charge_dir = dir
				show_tell(.66,1.3)
		"tell":
			face_to(dir)
			shrink_tell()
			if timer<=0:
				tell.hide()
				state = "serve"
				salvo = 4 if furious or elite else 3
				timer = 0
		"serve":
			face_to(dir)
			if timer<=0:
				timer = .26
				salvo -= 1
				release = .2
				var to = ground_ahead(.42) if salvo%2==0 else Map.on_land(stage,game.player.position+dir.cross(Vector3.UP)*(2.2 if salvo==1 else -2.2))
				bake(to)
				recoil_speed += Vector3.DOWN*2
				game.sound.cue_at("jump",position,1.5,-8)
				if salvo<=0:
					state = "reload"
					timer = 2.3
					strafe *= -1
					game.sound.cue_at("plate",position,.7,-11)
		"reload":
			if int(elapsed*9)%2==0: game.flair.puff(position+Vector3.UP*1.4*size,1,.7,"5a4a5c",.2)
			if timer<=0:
				state = "rest"
				timer = .7
				game.sound.cue_at("tinkle",position,1.0,-10)

func bake(to):
	var n = MeshInstance3D.new()
	n.mesh = bread
	n.material_override = Cast.skin()
	n.top_level = true
	add_child(n)
	var from = position+Vector3.UP*1.35*size
	n.global_position = from
	n.scale = Vector3.ONE*1.25
	n.reset_physics_interpolation()
	var mark = Warning.new()
	add_child(mark)
	mark.disc(stage,to,1.1)
	bakes.append({"node":n,"mark":mark,"from":from,"to":to,"age":0.0,"spin":randf_range(5,9)})

func fly_toast(dt):
	for i in range(bakes.size()-1,-1,-1):
		var b = bakes[i]
		b.age += dt
		var t = minf(1,b.age/TOAST_SPAN)
		var p = b.from.lerp(b.to+Vector3.UP*.2,t)+Vector3.UP*4.2*4*t*(1-t)
		var turn_ = Basis.from_euler(Vector3(b.age*b.spin,b.age*2,0))
		b.node.global_transform = Transform3D(turn_.scaled(Vector3.ONE*1.25),p-turn_*Vector3.UP*.4)
		b.mark.sweep(t)
		if t<1: continue
		game.flair.wave(b.to,"ffb36a",2.4,.3)
		game.flair.puff(b.to,6,2.8,"d99a5a",.3)
		game.sound.cue_at("plate",b.to,1.5,-10)
		game.test_low(.8,b.to,1.1,1.6,0.0,self)
		scrap(b)
		bakes.remove_at(i)

# A jet that turns. Go round with it, or over it. Water spoils everything.
func stoker(dt,distance,dir,others):
	if pause<=0 and heat<1: heat = minf(1,heat+dt*.12)
	if state!="blow" and heat>0 and int(elapsed*60)%14==0: game.flair.puff(position+Vector3.UP*2.0*size,1,.8,"f0f4ff",.22)
	match state:
		"rest":
			face_to(dir)
			drift(dir,distance,1.6,4.0,2.2,dt,others)
			if timer<=0 and pause<=0 and distance<6.2 and not crowded(others):
				attack_index += 1
				charge_dir = dir
				if distance<2.3 and attack_index%2==0:
					plan = "lid"
					trace.disc(stage,position,2.9)
					show_tell(.74,.7)
				else:
					plan = "jet"
					var way = atan2(charge_dir.x,charge_dir.z)
					trace.fan(stage,position,JET+.2,way-(ARC+.16)*strafe,way+(ARC+.16)*strafe)
					show_tell(.86,1.7)
		"tell":
			face_to(charge_dir)
			shrink_tell()
			if timer<=0:
				tell.hide()
				if plan=="lid":
					trace.hide()
					state = "rest"
					timer = 1.6
					release = .29
					game.flair.wave(position,"fff3e0",6.0,.4)
					game.flair.puff(position,12,6.5,"f6f8ff",.6)
					game.sound.cue_at("slam",position,1.5,-7)
					game.test_low(.60,position,2.9,1.6,0.0,self)
				else:
					state = "blow"
					timer = SWEEP
					steam = 0
					game.sound.cue_at("wind",position,1.7,-5)
		"blow":
			var t = 1-clampf(timer/SWEEP,0,1)
			var way = charge_dir.rotated(Vector3.UP,lerpf(-ARC,ARC,smoothstep(0,1,t))*strafe)
			face_to(way)
			steam = minf(1,steam+dt*5)
			trace.shift(stage,position)
			trace.sweep(1)
			trace.spend(maxf(0,smoothstep(0,1,t)-.08))
			var reach = JET*steam
			for i in 2:
				var far = randf()*reach
				game.flair.add(game.flair.PUFF,position+way*(.9+far*.2)+Vector3.UP*1.1*size,"f4f8ff" if i==0 else "ffd9b0",.3+.16*far/JET,.34,way*(9+4*randf()),2.2,1.2)
			game.saga.duo.all(scald.bind(way,reach))
			if timer<=0 and state=="blow":
				trace.hide()
				state = "stuck"
				timer = 1.3
				strafe *= -1
				heat = maxf(.2,heat)

# It reads its way under the floor and comes up in the middle of your sentence.
func worm(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			drift(dir,distance,2.6,5.0,1.7,dt,others)
			if timer<=0 and distance<11:
				state = "sink"
				timer = .42
				game.sound.cue_at("seed",position,.6,-6)
				game.flair.crack(position,"a5673f",1.0)
		"sink":
			sunk = 1-clampf(timer/.42,0,1)
			if int(elapsed*40)%3==0: game.flair.puff(position,1,2.0,"fff6e4",.24)
			if timer<=0:
				state = "under"
				timer = 2.6
		"under":
			sunk = 1
			push(dir*minf(distance,dt*(6.4 if furious else 5.5)))
			trail(dt)
			if (distance<.8 and timer<2.0) or timer<=0:
				if timer>-5.0 and crowded(others): return
				trace.disc(stage,position,1.45)
				show_tell(.62,.8)
				state = "mound"
				aim_point = position
		"mound":
			sunk = 1
			shrink_tell()
			position = aim_point+Vector3(randf_range(-.05,.05),0,randf_range(-.05,.05))
			if int(elapsed*60)%4==0: game.flair.puff(position,2,2.6,"fff6e4",.26)
			if timer<=0:
				position = aim_point
				tell.hide()
				trace.hide()
				sunk = 0
				state = "leap"
				timer = .5
				game.flair.crack(position,"ffcf8a",1.6)
				game.flair.puff(position,12,5.5,"fff6e4",.44)
				game.sound.cue_at("slam",position,1.35,-6)
				if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.06)
				game.test_low(1.7,position,1.45,2.0,0.0,self)
		"leap":
			hop = 1.7*sin(PI*clampf(timer/.5,0,1))
			if timer<=0:
				hop = 0
				state = "stuck"
				timer = 2.2
				game.flair.puff(position,6,2.6,"f2e2d4",.3)
				game.sound.cue_at("plate",position,.8,-12)
		"stuck":
			if timer<=0:
				state = "rest"
				timer = 1.3
				strafe *= -1

func trail(dt):
	pages -= dt
	if pages>0: return
	pages = .07
	game.flair.puff(position,1,1.2,"fff6e4",.26)
	game.flair.stain(position,"8a5a3a",.7,1.1)
	if int(elapsed*4)!=int((elapsed-.07)*4): game.sound.cue_at("soil",position,randf_range(.8,1.2),-8)

# Breathes in the whole ring, then has a go at everybody who came with it.
func cock(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			drift(dir,distance,3.4,6.6,3.1,dt,others)
			if timer<=0 and distance<9.5 and not crowded(others):
				attack_index += 1
				charge_dir = dir
				if attack_index%2==1:
					plan = "gale"
					show_tell(.62,.6)
				else:
					plan = "quills"
					aim_angles = [-.42,-.14,.14,.42]
					trace.lane(stage,9.4,.143,aim_angles,false)
					show_tell(.74,1.4)
		"tell":
			shrink_tell()
			if timer<=0:
				tell.hide()
				trace.hide()
				if plan=="quills":
					release = .29
					state = "rest"
					timer = 1.5
					strafe *= -1
					for angle in aim_angles:
						game.hostile_shot(position,charge_dir.rotated(Vector3.UP,angle),false)
						game.battle.shots.back().owner = self
				else:
					state = "inhale"
					timer = 1.5
					trace.disc(stage,position,2.75)
					game.sound.cue_at("wind",position,.8,-3)
		"inhale":
			whirl = move_toward(whirl,1.0,dt*1.6)
			if distance<10:
				var pull = 4.3*smoothstep(0,.35,1.5-timer)
				game.saga.draught -= dir*pull*(0.0 if game.dash>0 or distance<.9 else 1.0)
			var a = elapsed*9
			for i in 2:
				var r = 5.5*fposmod(timer*1.3+i*.5,1.0)+.8
				game.flair.add(game.flair.CURL,position+Vector3(cos(a+PI*i)*r,.5+.2*i,sin(a+PI*i)*r),"dff6ff",.5,.26,Vector3(-sin(a+PI*i),.1,cos(a+PI*i))*5,1.3,1)
			trace.shift(stage,position)
			trace.sweep(1-timer/1.5)
			if timer<=0:
				trace.hide()
				state = "gust"
				timer = .3
				game.flair.wave(position,"dff6ff",6.2,.36)
				game.flair.puff(position,12,7.0,"e8fbff",.5)
				game.sound.cue_at("dash",position,.7,-4)
				game.test_low(1.9,position,2.75,2.2,0.0,self)
		"gust":
			if timer<=0 and state=="gust":
				state = "dizzy"
				timer = 2.0
				strafe *= -1
		"dizzy":
			whirl = move_toward(whirl,0,dt*.7)
			push(Vector3(sin(elapsed*5),0,cos(elapsed*4.1))*dt*1.4)
			if int(elapsed*60)%6==0: game.battle.mote(position+Vector3(cos(elapsed*6)*.7,2.3,sin(elapsed*6)*.7),"ffe27a",Vector3.UP*.2,.12,.2)
			if timer<=0:
				state = "rest"
				timer = .8
	if state in ["rest","tell"]: whirl = move_toward(whirl,0,dt*2)

# It cannot hit what it cannot see, so it always lights the candle first.
func snuffer(dt,distance,dir,others):
	match state:
		"rest":
			dim = move_toward(dim,0,dt*3)
			face_to(dir)
			drift(dir,distance,3.6,6.2,2.5,dt,others)
			if timer<=0 and distance<10.5:
				state = "fade"
				timer = .45
				game.sound.cue_at("shift",position,.6,-6)
		"fade":
			face_to(dir)
			dim = 1-clampf(timer/.45,0,1)
			if timer<=0:
				state = "dark"
				timer = 1.5+.5*absf(sin(elapsed))
				game.flair.puff(position+Vector3.UP,6,2.0,"3a2a5c",.5)
		"dark":
			dim = 1
			# Round to wherever the hero is not looking.
			var spot = Map.on_land(stage,game.player.position-game.spirit.facing*2.7)
			var gap = Map.flat(spot-position)
			push(gap.limit_length(dt*8.5))
			face_to(dir)
			if int(elapsed*60)%5==0: game.battle.mote(position+Vector3(0,1.35,0)+Vector3(randf_range(-.1,.1),0,randf_range(-.1,.1)),"e79bff",Vector3.UP*.7,.15,.6)
			if int(elapsed*60)%16==0: game.flair.stain(position,"4a2a8a",.55,1.2)
			if timer<=0 and (gap.length()<1.6 or timer<-1.0) and (timer<-6.0 or not crowded(others)):
				charge_dir = dir
				path(3.1,1.12,.7)
				show_tell(.72,1.1)
				game.flair.flash(position+Vector3.UP*1.4,"ffd98a",2.6,.5)
				game.flair.add(game.flair.RING,position+Vector3.UP*1.4,"ffe6a8",.3,.4,Vector3.ZERO,5,0)
				game.sound.cue_at("tinkle",position,.6,-4)
		"tell":
			dim = move_toward(dim,0,dt*6)
			if timer>.22:
				charge_dir = dir
			face_to(charge_dir)
			shrink_tell()
			if timer<=0:
				tell.hide()
				trace.hide()
				state = "charge"
				timer = .24
				game.sound.cue_at("dash",position,.8,-7)
		"charge":
			push(charge_dir*dt*(13.0 if distance>1.2 else 2.0))
			if game.test_low(1.0,position+charge_dir*.7,1.12,2.2,0.0,self): timer = minf(timer,.02)
			if timer<=0 and state=="charge":
				state = "rest"
				timer = 2.0
				strafe *= -1

# One of them cartwheels. Two of them cartwheel at each other, with you between.
func doll(dt,distance,dir,others):
	var other = twin.get_ref() if twin else null
	if other and other.hp<=0: other = null
	match state:
		"rest":
			var goal = dir
			if other and is_instance_valid(other):
				# Stand opposite the other half.
				var away_ = Map.flat(game.player.position-other.position).normalized()
				goal = Map.flat(game.player.position+away_*4.2-position)
				push(goal.limit_length(1.0)*dt*4.4)
				apart(others,dt)
			else: drift(dir,distance,2.8,4.4,3.6,dt,others)
			face_to(dir)
			if timer<=0 and distance<6.8 and not crowded(others):
				charge_dir = dir
				path(6.24,.88)
				show_tell(.58,1.7)
				if other and is_instance_valid(other) and other.state=="rest" and other.stun<=0 and other.dazed<=0: other.timer = minf(other.timer,.24)
		"tell":
			shrink_tell()
			if timer<=0:
				tell.hide()
				trace.hide()
				state = "leap"
				timer = .52
				combo_left = 1
				game.sound.cue_at("shift",position,1.7,-9)
				game.sound.cue_at("dash",position,1.5,-10)
		"leap":
			push(charge_dir*dt*12.0)
			hop = .35*absf(sin(TAU*clampf(timer/.52,0,1)))
			if game.test_low(.95,position,.88,1.7,0.0,self): timer = 0
			if timer<=0:
				hop = 0
				state = "rest"
				timer = 1.5 if half else 1.15
				strafe *= -1

# Tick, and a small step. Tock, and a ring to jump over.
func metronome(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			apart(others,dt)
			if hop>0: push(dir*dt*(3.6 if distance>3.2 else -1.5))
			hop = .34*maxf(0,sin(PI*clampf(timer/.34,0,1))) if timer<.34 and timer>0 else 0.0
			if timer<=0:
				hop = 0
				beat += 1
				if beat%2==1 or pause>0 or distance>11:
					timer = tempo()
					game.sound.cue_at("block",position,1.6,-12)
				elif crowded(others):
					# It waits for the bar line like everybody else.
					beat -= 1
					timer = .12
				else: show_tell(.6,.55)
		"tell":
			face_to(dir)
			shrink_tell()
			if timer<=0:
				tell.hide()
				release = .29
				state = "rest"
				timer = tempo()
				chime()

func tempo(): return .62 if furious else (.86 if hp<maximum*.5 else 1.08)

func scald(way,reach):
	var spot = Map.flat(game.player.position-position)
	var along = spot.dot(way)
	var old = Map.flat(game.dodge_origin-position)
	var reached = along>.3 and along<reach and (spot-way*along).length()<.34+.08*along and game.spirit.position.y<1.15
	var was = old.dot(way)>.3 and old.dot(way)<reach and (old-way*old.dot(way)).length()<.7
	if reached or was: game.test_zone(reached,was,self)

func chime():
	var n = kit.node(self)
	kit.part(n,"line",Vector3.ZERO,Vector3(1,1,1),"ff4a6a",1)
	kit.part(n,"line",Vector3.UP*.12,Vector3(.96,1,.96),"ffc8a8",1)
	kit.part(n,"line",Vector3.UP*.24,Vector3(1,1,1),"ff4a6a",1)
	n.top_level = true
	n.global_position = position+Vector3.UP*.3
	n.reset_physics_interpolation()
	hoops.append({"node":n,"at":position,"r":.6,"spent":false})
	game.flair.wave(position,"ffb0bc",3.0,.3)
	game.flair.crack(position,"ff9aa8",.9)
	game.sound.cue_at("chime",position,.6,-3)
	game.sound.cue_at("slam",position,1.6,-12)

func spread(dt):
	for i in range(hoops.size()-1,-1,-1):
		var h = hoops[i]
		var before = h.r
		h.r += dt*6.6
		h.node.scale = Vector3(h.r,1,h.r)
		var a = h.r*7
		for j in 3: game.flair.add(game.flair.PUFF,h.at+Vector3(cos(a+j*2.1),.12,sin(a+j*2.1))*Vector3(h.r,1,h.r),"ffd0c0",.2,.25,Vector3.UP,1.5)
		game.saga.duo.all(hummed.bind(h,before))
		if h.r>HUM or h.r>Map.radius(stage)*1.7:
			h.node.queue_free()
			hoops.remove_at(i)

func hummed(h,before):
	var mark = "spent" if game.saga.duo.side==0 else "spent_two"
	var gap = Map.flat(game.player.position-h.at).length()
	if h.get(mark,false) or gap<=before-.35 or gap>=h.r+.3: return
	var low = game.spirit.position.y<.42
	if low or game.dash>0:
		game.test_zone(low,game.perfect_window>0,self)
		h[mark] = low

# Whoever can hear it keeps up.
func conduct(dt,others):
	if pause>0: return
	for ally in others:
		if ally==self or ally.hp<=0 or ally.guardian or ally.get("role")==METRONOME or ally.state!="rest": continue
		ally.timer -= dt*.6
		if int(elapsed*60)%24==0: game.battle.mote(ally.position+Vector3.UP*2.2,"ff9aa8",Vector3.UP*.9,.12,.5)

func mime(q,coil,tremble,pace):
	match role:
		POPPER:
			q.head = Vector3.ZERO
			q.rise += .07*absf(sin(elapsed*6))*pace
			if state=="tell":
				q.squash = .24*coil
				q.lean = Vector3(.02,0,.05*tremble)
				for i in 2: q.arms[i] = Vector3(.5*coil,0,(i*2-1)*.7*coil)
			elif state=="serve":
				q.squash = -.16 if release>.1 else .12
				q.lean = Vector3(-.12,0,.04*sin(elapsed*30))
				for i in 2: q.arms[i] = Vector3(-2.4,0,(i*2-1)*.5)
			elif state=="reload":
				# Pumps its own lever, crossly.
				var pump = sin(elapsed*13)
				q.lean = Vector3(.16,-.25,.05*pump)
				q.squash = .05+.05*pump
				q.arms = [Vector3(.3,0,-.3),Vector3(-.9+.7*pump,0,.5)]
		STOKER:
			q.head = Vector3(.05*sin(elapsed*23)*heat,0,.06*sin(elapsed*19)*heat)
			if state=="tell":
				q.squash = -.14*coil if plan=="jet" else .24*coil
				q.lean = Vector3(-.26*coil,0,.05*tremble)
				q.head.x = -.12*coil+.1*sin(elapsed*44)*coil
				for i in 2: q.arms[i] = Vector3(-.5*coil,0,(i*2-1)*1.0*coil)
			elif state=="blow":
				q.lean = Vector3(.20,0,.03*sin(elapsed*40))
				q.squash = .05+.02*sin(elapsed*50)
				for i in 2: q.arms[i] = Vector3(.8,0,(i*2-1)*.7)
			elif state=="stuck":
				q.lean = Vector3(.24,0,.05*sin(elapsed*5))
				q.squash = .12+.03*sin(elapsed*9)
		WORM:
			var wave = sin(elapsed*4.6)
			q.lean += Vector3(.05*wave,0,.10*sin(elapsed*3.1)+.12*sin(elapsed*9)*pace)
			q.squash += .05*wave
			if state=="sink": q.lean = Vector3(.5,elapsed*7,0)
			elif state=="leap":
				q.lean = Vector3(-.25,0,0)
				q.squash = -.24
				for i in 2: q.arms[i] = Vector3(-2.6,0,(i*2-1)*.4)
			elif state=="stuck":
				var tug = sin(elapsed*12)
				q.lean = Vector3(.12*tug,.2*sin(elapsed*6),.26*tug)
				q.squash = .04*tug
				for i in 2: q.arms[i] = Vector3(-2.0+.7*sin(elapsed*12+PI*i),0,(i*2-1)*.8)
		COCK:
			q.lean *= .5
			q.head = Vector3(.16*maxf(0,sin(elapsed*5)),.3*sin(elapsed*1.7),0)
			for i in 2: q.arms[i] = Vector3(0,0,(i*2-1)*(.12+.1*sin(elapsed*5.2)))
			if state=="tell":
				q.lean = Vector3(-.2*coil,0,.04*tremble)
				q.squash = -.10*coil
				for i in 2: q.arms[i] = Vector3(-.3*coil,0,(i*2-1)*.95*coil)
			elif state=="inhale":
				q.lean = Vector3(.12,0,.10*sin(elapsed*8))
				for i in 2: q.arms[i] = Vector3(0,0,(i*2-1)*.6)
			elif state=="gust":
				q.squash = .2
				for i in 2: q.arms[i] = Vector3(0,0,-(i*2-1)*.5)
			elif state=="dizzy":
				q.lean = Vector3(.2*sin(elapsed*4.3),0,.3*cos(elapsed*3.7))
				q.head = Vector3(.3,0,.5*sin(elapsed*5))
			elif release>0:
				q.lean.x = .5
				for i in 2: q.arms[i] = Vector3(-.8,0,(i*2-1)*.2)
		SNUFFER:
			q.rise += .07+.05*sin(elapsed*2.0)
			q.arms = [Vector3(-.15+.05*sin(elapsed*2),0,-.12),Vector3(-.10,0,.08)]
			if state=="fade": q.arms[0] = Vector3(-1.1,0,.6)
			elif state=="tell":
				q.arms = [Vector3(-2.3*coil,0,-.5*coil),Vector3(-.5,0,.5)]
				q.lean = Vector3(-.26*coil,-.4*coil,.02*tremble)
			elif state=="charge":
				q.arms = [Vector3(.55,.6,0),Vector3(.2,0,.7)]
				q.lean = Vector3(.5,.45,0)
		DOLL:
			q.rise += .09*absf(sin(elapsed*5.4))
			q.lean.z += .08*sin(elapsed*5.4)
			q.head.z = .22*sin(elapsed*2.7)
			for i in 2: q.arms[i] = Vector3(0,.2*sin(elapsed*5.4),(i*2-1)*(.10+.16*sin(elapsed*5.4+i*PI)))
			if state=="tell":
				q.lean = Vector3(0,.7*coil,-.3*coil+.03*tremble)
				for i in 2: q.arms[i] = Vector3(0,0,(i*2-1)*1.1*coil)
			elif state=="leap":
				q.lean = Vector3(0,PI*.5,0)
				q.wheel = -TAU*1.0*clampf(1-timer/.52,0,1)
				q.hinge = 1.05
				for i in 2: q.arms[i] = Vector3(0,0,(i*2-1)*.9)
				for i in 2: q.feet[i] = Vector3(0,0,(i*2-1)*.5)
		METRONOME:
			var sway = sin(elapsed*PI/maxf(.2,tempo()))
			q.lean.z = .05*sway
			q.head.z = -.10*sway
			for i in 2: q.arms[i] = Vector3(-.5+.35*sway*(i*2-1),0,(i*2-1)*.25)
			if state=="tell":
				q.squash = -.12*coil
				q.rise += .22*coil
				for i in 2: q.arms[i] = Vector3(-1.9*coil,0,(i*2-1)*.7*coil)
			elif release>0:
				q.squash = .28
				for i in 2: q.arms[i] = Vector3(.5,0,(i*2-1)*.9)

func animate(dt):
	super.animate(dt)
	if model==null: return
	var hidden = 1.0
	match role:
		POPPER:
			for k in ["a","b"]:
				var n = joints["slice_"+k]
				var up = -.5
				if state=="tell": up = -.22+.06*sin(elapsed*50)*ready_blend
				elif state=="rest": up = -.05
				elif state=="serve": up = -.05 if (k=="a")==(salvo%2==0) else -.5
				elif state=="reload": up = lerpf(-.5,-.05,smoothstep(1.0,0.0,timer))
				n.position = rests["slice_"+k]+Vector3.UP*lerpf(n.position.y-rests["slice_"+k].y,up,1-exp(-dt*22))
		WORM:
			hidden = 1.0-sunk
			model.position.y -= 2.35*size*sunk
			if state=="leap": model.rotation.y += TAU*1.5*clampf(1-timer/.5,0,1)
			if state=="stuck": model.position.y -= .42*size
			shadow.visible = sunk<.6
		COCK:
			model.rotation.y += whirl*elapsed*17 if whirl>.01 else 0.0
			joints.foot_cross.rotation.y -= dt*(.6+22*whirl)
		SNUFFER:
			hidden = 1.0-dim
			joints.flame.scale = Vector3.ONE*(1+.16*sin(elapsed*23)+.05*sin(elapsed*61))*(2.4 if state=="tell" else (.02 if dim>.5 else 1.0))
			shadow.visible = dim<.6
		DOLL:
			var thin = .56 if half else 1.0
			model.scale.x *= thin
			model.scale.z *= thin
		METRONOME:
			var swing_ = sin(elapsed*PI/maxf(.2,tempo()))
			if state=="tell": swing_ = 1.0
			joints.needle.rotation.z = lerpf(joints.needle.rotation.z,.62*swing_*(.2 if pause>0 or dazed>0 else 1.0),1-exp(-dt*26))
	if role in [WORM,SNUFFER]:
		model.visible = hidden>.02
		ringed.visible = ringed.visible and hidden>.5
		if role==SNUFFER and gloom!=dim:
			gloom = dim
			for n in joints.values(): if n is MeshInstance3D: n.set_instance_shader_parameter("veil",dim*.9)
