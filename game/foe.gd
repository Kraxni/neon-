extends "res://game/keeper.gd"
## The story's own creatures. Four wear new bodies over the classic husk
## habits; four fight in ways of their own. Every one is a set of loose joints
## moved here, so blows, stuns and juggling show on the whole body.
const Cast = preload("res://game/saga_cast.gd")
const INKLING = 7
const BRUTE = 8
const KNIGHT = 9
const NURSE = 10
# look, which classic row it borrows, stamina, growth, radius, size
const ROLES = {
	0:["blot",0,72,20,.6,.98],1:["quill",1,58,17,.6,1.0],4:["beetle",4,96,20,.72,1.05],5:["crane",5,56,16,.62,1.0],
	7:["blot",0,24,6,.42,.6],8:["brute",0,250,46,.98,1.42],9:["knight",0,128,24,.62,1.06],10:["glass",1,74,16,.55,.98]}
var role = 0
var model
var joints = {}
var rests = {}
var gem
var size = 1.0
var hop = 0.0
var leap = Vector3.ZERO
var aim_point = Vector3.ZERO
var plan = ""
var combo_left = 0
var swing = 0.0
var ringed
var mend = 2.6
var clang = 0.0
# The way the last blow pushed, still ringing through the body.
var recoil = Vector3.ZERO
var recoil_speed = Vector3.ZERO
var last_blow = Vector3.ZERO
var arrive = 0.0
var tips = {}
var strode = 0.0
var landing = 0.0
var was_up = false
const INKS = {0:"3b2a9c",1:"2f6b62",4:"6d8f3a",5:"c9a86a",7:"3b2a9c",8:"3a2f86",9:"b06a3a",10:"a4d8e6"}

static var stock = {}

static func fetch(look):
	if not stock.has(look): stock[look] = load("res://art/story/foe_%s.glb"%look)
	return stock[look].instantiate()

func build(world,index,type,element,p):
	role = type
	var card = ROLES[role]
	super.build(world,index,card[1],element,p)
	maximum = roundi((card[2]+Map.rank(stage)*card[3])*(1.5 if role<INKLING or role>BRUTE else 1.25))
	hp = maximum
	radius = card[4]
	size = card[5]
	for n in body.get_children(): n.visible = false
	model = fetch(card[0])
	add_child(model)
	model.scale = Vector3.ONE*size
	for n in model.find_children("*","Node3D",true,false):
		joints[String(n.name)] = n
		rests[String(n.name)] = n.position
		if n is MeshInstance3D:
			var held = n.mesh.surface_get_material(0)
			n.material_override = Cast.painted(held.albedo_texture) if held is BaseMaterial3D and held.albedo_texture else Cast.skin()
	ringed = kit.part(self,"thread",Vector3.UP*.12,Vector3(1.2,1,1.2)*(radius+.35),Map.COLORS[element],1)
	for id in ["arm_l","arm_r"]:
		if joints.get(id) is MeshInstance3D: tips[id] = furthest(joints[id].mesh)
	arrive = .42
	animate(0)
	if game.flair:
		game.flair.stain(position,INKS.get(role,"3b2a9c"),1.1*size,.9)
		game.flair.add(game.flair.RING,position+Vector3.UP*.7*size,"fff3dc",.3*size,.34,Vector3.ZERO,4.2,0)
		game.flair.puff(position,6,2.4,"efe3f2",.38*size)

# The point of an arm that a swing is drawn from: a fist, a pin, a pen.
func furthest(mesh):
	var best = Vector3.ZERO
	for v in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if v.length_squared()>best.length_squared(): best = v
	return best

func is_husk(): return true

func jolt(dir,amount):
	last_blow = dir
	recoil_speed += dir.rotated(Vector3.UP,-rotation.y)*amount*11.0

func shudder():
	if model: model.position.x = randf_range(-.07,.07)

func bow_out():
	game.flair.farewell(self,last_blow,INKS.get(role,"3b2a9c"))

func heavyweight(): return role==BRUTE and dazed<=0

func guarded():
	if role==KNIGHT: return hp>0 and broken<=0 and stagger<=0 and stun<=0 and dazed<=0 and lift<=0 and state in ["rest","sleep"]
	return super.guarded()

func break_guard():
	if role!=KNIGHT:
		super.break_guard()
		return
	if not guarded(): return
	broken = 2.2
	game.battle.numbers.append({"pos":position+Vector3.UP*2.4,"text":"Guard broken","life":.8,"strong":true})
	game.sound.cue_at("plate",position,.94,-10)

# A knight reads plain cuts to the front. Heavy blows, arts and backs get through.
func swat(dir):
	if role!=KNIGHT or not guarded(): return false
	if dir.dot(Vector3.BACK.rotated(Vector3.UP,rotation.y))>-.15: return false
	clang = .22
	timer = minf(timer,.12)
	push(dir*.35)
	game.sound.cue_at("plate",position,1.5,-9)
	game.burst(position+Vector3.UP*1.1-dir*.6,"fff3c8",9,2.8)
	if block_feedback<=0:
		game.battle.numbers.append({"pos":position+Vector3.UP*2.2,"text":"Blocked","life":.6,"strong":false})
		block_feedback = .5
	return true

func push(v): super.push(v*(.18 if heavyweight() else (1.35 if role==INKLING else 1.0)))

func interrupt():
	if heavyweight(): return
	hop = 0
	plan = ""
	super.interrupt()

# Turning a blow aside costs whoever threw it.
func parried():
	game.battle.brawl.dazzle(self,{BRUTE:.55,KNIGHT:.6,INKLING:1.0}.get(role,.45))

func take_hit(damage,el,dir):
	if hp>0 and role==BRUTE and dazed<=0 and state!="rest": damage = maxi(1,roundi(damage*.7))
	super.take_hit(damage,el,dir)

func next_windup():
	return super.next_windup()*.8

func strike():
	super.strike()
	if state=="rest": timer *= .72

func show_tell(seconds,sound=1.0):
	state = "tell"
	timer = seconds
	windup = seconds
	tell.show()
	tell.scale = Vector3.ONE*(1+radius*.82)
	game.sound.cue_at("warn",position,sound,-12)

# Only so many may wind up at once, or a crowd stops being readable.
func crowded(others):
	var busy = 0
	for ally in others:
		if ally!=self and ally.hp>0 and ally.state in ["tell","charge","leap"]: busy += 1
	return busy>=(3 if role==INKLING else 2)

func apart(others,dt):
	for other in others:
		if other==self or other.hp<=0: continue
		var gap = Map.flat(position-other.position)
		if gap.length()<radius+other.radius+.3: push(gap.normalized()*dt*3.0)

func think(dt,distance,dir,others):
	if role<INKLING: return false
	if state=="sleep":
		state = "rest"
		timer = .5+fmod(elapsed,.8)
	clang = maxf(0,clang-dt)
	match role:
		INKLING: inkling(dt,distance,dir,others)
		BRUTE: brute(dt,distance,dir,others)
		KNIGHT: knight(dt,distance,dir,others)
		NURSE: nurse(dt,distance,dir,others)
	return true

func shrink_tell():
	var progress = clampf(1-timer/windup,0,1)
	tell.rotation.y = progress*PI
	tell.scale = Vector3.ONE*(1+radius*.82)*(1-.48*progress)

func face_to(dir): if dir.length()>.1: rotation.y = atan2(dir.x,dir.z)

func inkling(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			var side = dir.cross(Vector3.UP)*strafe
			if distance>3.1: push((dir+side*.45).normalized()*dt*4.9)
			else: push((side-dir*.25)*dt*3.4)
			apart(others,dt)
			if timer<=0 and distance<4.2:
				if crowded(others): timer = .22
				else:
					charge_dir = dir
					strafe *= -1
					show_tell(.42,1.9)
		"tell":
			shrink_tell()
			if timer<=0:
				tell.hide()
				state = "leap"
				timer = .36
				game.sound.cue_at("jump",position,1.6,-14)
		"leap":
			push(charge_dir*dt*8.6)
			hop = 1.0*sin(PI*clampf(timer/.36,0,1))
			if game.test_hit(position,.78,1.5,0.0,self): timer = 0
			if timer<=0:
				hop = 0
				state = "rest"
				timer = 1.0+.4*absf(sin(elapsed))

func brute(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			if distance>2.4: push(dir*dt*2.0)
			apart(others,dt)
			if timer<=0 and not crowded(others):
				if distance<3.4:
					plan = "punch"
					combo_left = 2
					charge_dir = dir
					trace.lane(stage,4.2,1.15,[0.0],true)
					show_tell(.62,.62)
				elif distance<10:
					plan = "stamp"
					show_tell(.55,.5)
		"tell":
			shrink_tell()
			if trace.visible: trace.sweep(clampf(1-timer/windup,0,1))
			if timer<=0:
				tell.hide()
				trace.hide()
				if plan=="punch":
					state = "charge"
					timer = .24
					swing = .3
				else:
					state = "leap"
					timer = .82
					aim_point = Map.on_land(stage,game.player.position+game.speed.limit_length(5)*.35)
					leap = Map.flat(aim_point-position)/.82
					game.sound.cue_at("wind",position,.6,-6)
		"charge":
			push(charge_dir*dt*17/.18*.32)
			swing = maxf(0,swing-dt)
			game.test_hit(position+charge_dir*1.1,1.35,2.0,0.0,self)
			if timer<=0:
				combo_left -= 1
				if combo_left>0:
					charge_dir = dir
					face_to(dir)
					trace.lane(stage,4.2,1.15,[0.0],true)
					show_tell(.38,.7)
				else:
					state = "rest"
					timer = 1.25
		"leap":
			position = Map.on_land(stage,position+leap*dt)
			hop = 4.2*sin(PI*clampf(timer/.82,0,1))
			if timer>.05: game.battle.mote(aim_point+Vector3.UP*.15+Vector3.RIGHT.rotated(Vector3.UP,timer*40)*2.5,"ff5a6a",Vector3.UP*.4,.13,.2)
			if timer<=0:
				hop = 0
				state = "rest"
				timer = 1.7
				game.flair.wave(position,"ff6a62",5.4,.44)
				game.flair.wave(position,"ffd9a8",3.6,.6)
				game.flair.crack(position,"ff7a4a",2.2)
				game.flair.puff(position,12,6.0,"f2e2d4",.62)
				game.flair.sparks(position+Vector3.UP*.3,Vector3.UP,10,"ffc58a",9,1.4)
				game.camera.punch(Vector3.DOWN,.8)
				game.sound.cue_at("plate",position,.45,-3)
				if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.13)
				if absf(game.spirit.position.y)<1.0: game.test_hit(position,2.7,1.4,0.0,self)
				for other in others:
					if other!=self and other.hp>0 and Map.flat(other.position-position).length()<2.7: other.push(Map.flat(other.position-position).normalized()*1.4)

func knight(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			var side = dir.cross(Vector3.UP)*strafe
			if distance>3.6: push((dir+side*.5).normalized()*dt*3.1)
			elif distance<2.1: push((side-dir)*dt*2.2)
			else: push(side*dt*2.3)
			apart(others,dt)
			if timer<=0 and distance<5.4:
				if crowded(others): timer = .2
				else:
					combo_left = 3
					charge_dir = dir
					trace.lane(stage,4.6,.9,[0.0],true)
					show_tell(.52,1.15)
		"tell":
			shrink_tell()
			if trace.visible: trace.sweep(clampf(1-timer/windup,0,1))
			if timer<=0:
				tell.hide()
				trace.hide()
				state = "charge"
				timer = .19
				swing = .26
				game.sound.cue_at("dash",position,1.3,-10)
		"charge":
			swing = maxf(0,swing-dt)
			push(charge_dir*dt*(17 if distance>1.7 else 3))
			if game.test_hit(position+charge_dir*.7,1.15,2.0,0.0,self): timer = minf(timer,0.02)
			if timer<=0 and state=="charge":
				combo_left -= 1
				if combo_left>0:
					charge_dir = dir
					face_to(dir)
					trace.lane(stage,3.8,.9,[0.0],true)
					show_tell(.30,1.3)
				else:
					state = "rest"
					timer = 1.5
					broken = 1.2
					strafe *= -1

func nurse(dt,distance,dir,others):
	mend -= dt
	if state=="rest":
		face_to(dir)
		var side = dir.cross(Vector3.UP)*strafe
		if distance<6.5: push((-dir+side*.55).normalized()*dt*3.5)
		else: push(side*dt*1.4)
		apart(others,dt)
		var hurt = others.any(func(q): return q!=self and q.hp>0 and q.hp<q.maximum)
		if mend<=0 and hurt:
			plan = "mend"
			show_tell(1.15,1.6)
		elif timer<=0 and distance<9.5 and not crowded(others):
			plan = "shot"
			charge_dir = dir
			aim_angles = [0.0]
			trace.lane(stage,9.8,.143,aim_angles,false)
			show_tell(.8,1.4)
	elif state=="tell":
		shrink_tell()
		if trace.visible: trace.sweep(clampf(1-timer/windup,0,1))
		if plan=="mend":
			for other in others:
				if other==self or other.hp<=0 or other.hp>=other.maximum: continue
				var t = fmod(elapsed*1.7,1.0)
				game.battle.mote((position+Vector3.UP*1.2).lerp(other.position+Vector3.UP,t)+Vector3.UP*sin(PI*t),"8dffa8",Vector3.UP*.3,.13,.24)
		if timer<=0:
			tell.hide()
			trace.hide()
			state = "rest"
			timer = 2.2
			if plan=="mend":
				mend = 4.4
				strafe *= -1
				game.sound.cue_at("seed",position,1.4,-6)
				for other in others:
					if other==self or other.hp<=0: continue
					other.hp = mini(other.maximum,other.hp+maxi(8,roundi(other.maximum*(.02 if other.guardian else .22))))
					game.battle.pulse(other.position+Vector3.UP*.4,"8dffa8",3.4)
			else:
				game.hostile_shot(position,charge_dir,false)
				game.battle.shots.back().owner = self

func turn(name,rot,lift_by=Vector3.ZERO):
	if not joints.has(name): return
	joints[name].rotation = rot
	joints[name].position = rests[name]+lift_by

func animate(dt):
	super.animate(dt)
	body.visible = false
	if model==null: return
	swing = maxf(0,swing-dt) if role<INKLING else swing
	var pace = clampf(Map.flat(position-previous).length()/maxf(.001,dt*2),0,1)
	var step_ = sin(motion*1.35)
	var ready = ready_blend
	var limp = smoothstep(0,.4,stagger)
	var seeing_stars = dazed>0 and lift<=0
	var tumble = lift>0
	var float_by = 1.15+.16*sin(elapsed*3.4) if role==5 else 0.0
	model.position.y = lift+hop+float_by+.05*absf(step_)+(.02*sin(elapsed*3) if role!=8 else 0.0)
	var squash = .16*ready-.10*(1.0 if state in ["charge","leap","swoop"] else 0.0)
	if flash>0: squash += .13*sin(flash/.14*PI)
	# Come back to earth with a bounce, and rock with every blow.
	if was_up and lift<=0 and hop<=0: landing = .3
	was_up = lift>0 or hop>0
	landing = maxf(0,landing-dt)
	if landing>0: squash += .30*sin(landing/.3*PI*1.5)*landing/.3
	recoil_speed += (-recoil*190.0-recoil_speed*13.0)*minf(dt,.03)
	recoil += recoil_speed*minf(dt,.03)
	recoil = recoil.limit_length(.75)
	arrive = maxf(0,arrive-dt)
	var grown = 1.0
	if arrive>0:
		var t = 1.0-arrive/.42
		grown = maxf(.02,1.0+2.7*pow(t-1.0,3)+1.7*pow(t-1.0,2))
	model.scale = Vector3(1+squash,1-squash,1+squash)*size*grown
	model.position.x = 0
	var brink = smoothstep(.75,1.0,1-timer/maxf(.01,windup)) if state=="tell" else 0.0
	model.rotation = Vector3(-.30*ready-.16*brink-.42*limp,0,.06*sin(elapsed*2)+.2*limp*sin(elapsed*28)+.05*brink*sin(elapsed*70))
	if tumble: model.rotation = Vector3(-.75-.5*sin(elapsed*5),0,.35*sin(elapsed*7))
	if seeing_stars: model.rotation = Vector3(.12,0,.17*sin(elapsed*4.2))
	if dropping: model.rotation.x = elapsed*9
	if state=="charge" and role<INKLING: model.rotation.x = .42
	if role==4 and broken>0 and not tumble:
		# Off its feet: a beetle on its back is everybody's favourite beetle.
		var over = smoothstep(0,.25,broken)
		model.rotation.x = -PI*.5*over
		model.position.y += .55*over
	model.rotation += Vector3(recoil.z,0,-recoil.x)
	for node in joints.values():
		if node is MeshInstance3D: node.set_instance_shader_parameter("flash",clampf(flash/.14,0,1))
	var tilt = Vector3(.12*sin(elapsed*2.2)+.22*ready,.1*sin(elapsed*1.3),.05*sin(elapsed*1.7))
	if seeing_stars or tumble: tilt = Vector3(.25*sin(elapsed*5),0,.35*cos(elapsed*5))
	turn("head",tilt)
	for s in [-1,1]:
		var k = "_l" if s>0 else "_r"
		turn("foot"+k,Vector3(s*step_*.75*pace,0,0) if not tumble else Vector3(.6*sin(elapsed*16+s),0,0),Vector3(0,maxf(0,s*step_)*.09*pace,0))
		var arm = Vector3(-s*step_*.5*pace,0,s*(.08+.05*sin(elapsed*2.6)))
		if tumble or seeing_stars: arm = Vector3(-.4+.7*sin(elapsed*(17 if tumble else 5)+s*2),0,s*(1.0 if tumble else .25))
		elif role==BRUTE:
			if state=="tell" and plan=="stamp": arm = Vector3(-2.7*ready,0,s*.3)
			elif state=="tell": arm = Vector3(.95*ready,0,s*.5*ready) if (combo_left%2==0)==(s>0) else Vector3(-.7,0,0)
			elif state=="charge": arm = Vector3(-1.65,0,-s*.25) if (combo_left%2==0)==(s>0) else Vector3(.3,0,0)
			elif state=="leap": arm = Vector3(-2.9,0,s*.35)
		elif role==KNIGHT:
			if s>0: arm = Vector3(-.55 if guarded() else .25,-.55 if guarded() else .3,0)+Vector3(-.5*clang/.22,0,0)
			elif state=="tell": arm = Vector3(-2.4*ready,0,-.35)
			elif state=="charge" or swing>0: arm = Vector3(lerpf(.2,-1.9,clampf(swing/.26,0,1)),.3,0)
		elif role==NURSE and state=="tell": arm = Vector3(-2.3*ready,0,s*.4) if plan=="mend" or s>0 else arm
		elif state=="tell": arm = Vector3(-1.1*ready,0,s*.75*ready)
		elif state in ["leap","charge"]: arm = Vector3(-1.5,0,s*.4)
		turn("arm"+k,arm)
		var flap = sin(elapsed*(7.5 if state!="swoop" else 19))
		turn("wing"+k,Vector3(0,0,s*(.42*flap+.5*ready)))
		turn("tip"+k,Vector3(0,0,s*(.5*sin(elapsed*(7.5 if state!="swoop" else 19)-.9)+.35*ready)))
	if joints.has("key"): turn("key",Vector3(0,elapsed*(1.5+9*ready),0))
	if game.flair:
		game.flair.watch(self,1.05*size+hop,.45*size,size)
		if state=="charge" and hp>0:
			for id in tips:
				if id=="arm_l" and role==KNIGHT: continue
				if role==BRUTE and (id=="arm_l")!=(combo_left%2==0): continue
				var m = joints[id].global_transform
				game.flair.swipe(str(get_instance_id(),id),m*(tips[id]*.45),m*(tips[id]*1.12),"ff8a5c")
		strode += pace*dt
		if strode>.34 and lift<=0 and hop<=0 and role!=5:
			strode = 0.0
			game.flair.puff(position-Vector3.BACK.rotated(Vector3.UP,rotation.y)*.3,1,.5,"f3e6da",.17*size)
	ringed.visible = lift<=0 and hop<=0 and hp>0
	body.position.y = 1.0*size+lift+hop+float_by*.6
