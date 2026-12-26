extends "res://game/keeper.gd"
## The story's own creatures. Four wear new bodies over the classic husk
## habits; four fight in ways of their own. Every one is a set of loose joints
## moved here, so blows, stuns and juggling show on the whole body.
const Cast = preload("res://game/saga_cast.gd")
const INKLING = 7
const BRUTE = 8
const KNIGHT = 9
const NURSE = 10
const BROLLY = 11
const SPILLER = 12
# One for each hour. How they fight is in resident.gd.
const POPPER = 13
const STOKER = 14
const WORM = 15
const COCK = 16
const SNUFFER = 17
const DOLL = 18
const METRONOME = 19
# How far an umbrella reaches, and how little gets through.
const SHELTER = 3.9
const DRY = .25
# look, which classic row it borrows, stamina, growth, radius, size
const ROLES = {
	0:["blot",0,72,20,.6,1.04],1:["quill",1,58,17,.6,.94],4:["beetle",4,96,20,.72,1.0],5:["crane",5,56,16,.62,1.0],
	7:["inkling",0,24,6,.42,.74],8:["brute",0,250,46,.98,1.3],9:["knight",0,128,24,.62,1.04],10:["glass",1,74,16,.55,1.0],11:["brolly",0,96,18,.6,1.0],12:["spiller",1,84,17,.62,1.04],
	13:["popper",0,94,16,.7,1.2],14:["stoker",0,156,20,.74,1.1],15:["worm",0,134,18,.62,1.04],16:["cock",0,90,17,.62,1.02],17:["snuffer",0,84,17,.56,.86],18:["doll",0,92,17,.55,1.02],19:["metronome",0,132,20,.72,1.06]}
# Where each one's face is: height, and how far in front.
const FACES = {0:[.98,.5],1:[1.6,.3],4:[.64,.9],5:[1.75,.95],7:[.52,.42],8:[1.16,.66],9:[1.82,.3],10:[1.82,.28],11:[1.56,.3],12:[.62,.62],
	13:[.74,.46,1.3],14:[.84,.62,1.5],15:[1.5,.5,1.95],16:[1.7,.66,2.1],17:[1.78,.25,1.98],18:[1.72,.1,2.12],19:[.53,.56,2.2]}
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
var walking = false
var ringed
var mend = 2.6
var clang = 0.0
# The way the last blow pushed, still ringing through the body.
var recoil = Vector3.ZERO
var recoil_speed = Vector3.ZERO
var last_blow = Vector3.ZERO
var arrive = 0.0
var mending = false
var tips = {}
var strode = 0.0
var landing = 0.0
var was_up = false
const INKS = {0:"2c2468",1:"1f5f62",4:"6a4a22",5:"8a2a42",7:"6a2a6a",8:"5a2338",9:"2a3f86",10:"2a7a62",11:"8a6320",12:"2438a8",13:"8a3a24",14:"6a2a22",15:"5a2a3a",16:"1f5a62",17:"3a2470",18:"8a2a44",19:"6a1a30"}
# Joints swing on springs towards the pose of the moment, so everything that
# winds up also follows through.
var swings = {}
var spent = 0.0
var struck = false
var ember = 1.0
# Kept late: twice the stamina, a crown, and no manners about being hit.
var elite = false
var poise = 0
var furious = false
var folded = 0.0
var open = 1.0
var roof
var sinew = preload("res://game/sinew.gd").new()

static var stock = {}

static func fetch(look):
	if not stock.has(look): stock[look] = load("res://art/story/foe_%s.glb"%look)
	return stock[look].instantiate()

func build(world,index,type,element,p):
	role = type
	var card = ROLES[role]
	super.build(world,index,card[1],element,p)
	maximum = roundi((card[2]+Map.rank(stage)*card[3])*(1.85 if role<INKLING or role>BRUTE else 1.35))
	hp = maximum
	radius = card[4]
	size = card[5]*(1.16 if elite else 1.0)
	if elite:
		maximum = roundi(maximum*1.9)
		radius *= 1.1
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
			n.lod_bias = Cast.DETAIL
	ringed = kit.part(self,"thread",Vector3.UP*.12,Vector3(1.2,1,1.2)*(radius+.35),Map.COLORS[element],1)
	if role!=4:
		for id in ["arm_l","arm_r"]:
			if joints.has(id+"_mesh"): tips[id] = furthest(joints[id+"_mesh"].mesh)
	sinew.wear("foe_"+card[0],joints)
	if elite: crown_it()
	if role==BROLLY: roof = kit.part(self,"thread",Vector3.UP*.1,Vector3(1,1,1)*SHELTER,"f2c53d",1)
	arrive = .42
	animate(0)
	if game.flair:
		# In the hours nobody arrives: they are put back together where they fell.
		if game.saga.active and role!=SNUFFER and game.flair.wreck.gather("foe_"+card[0],joints,.62,self,{"ring":1.25*size+.3,"floor":position.y}):
			mending = true
			arrive = .62
			model.visible = false
		game.flair.wreck.cut("foe_"+card[0])
		game.flair.stain(position,INKS.get(role,"3b2a9c"),1.1*size,.9)
		game.flair.add(game.flair.RING,position+Vector3.UP*.7*size,"fff3dc",.3*size,.34,Vector3.ZERO,4.2,0)
		game.flair.puff(position,6,2.4,"efe3f2",.38*size)
		if game.saga.active: game.flair.entrance(position,Map.COLORS[element],size)

# The point of an arm that a swing is drawn from: a fist, a pin, a pen.
static var ends = {}
static func furthest(mesh):
	if ends.has(mesh): return ends[mesh]
	var best = Vector3.ZERO
	for v in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if v.length_squared()>best.length_squared(): best = v
	ends[mesh] = best
	return best

func is_husk(): return true

func crown_it():
	for n in model.find_children("*","MeshInstance3D",true,false): n.set_instance_shader_parameter("wash",Color(.80,.72,.66))
	var face = FACES[role]
	var top = kit.node(joints.head,Vector3(0,face[2] if face.size()>2 else face[0]+(.62 if role in [0,8,12] else .46),0)-rests.body-rests.head)
	# A broken ring of ticks: one for every time round.
	kit.part(top,"line",Vector3.ZERO,Vector3(.62,.62,.62),"d9a25a",.6)
	for i in 9:
		var a = TAU*i/12
		kit.part(top,"box",Vector3(sin(a)*.34,.02,cos(a)*.34),Vector3(.022,.022,.13 if i%3==0 else .07),"efcf94",.6,Vector3(0,a,0))
	game.battle.numbers.append({"pos":position+Vector3.UP*3,"text":"Once too often","life":1.4,"strong":true})

# Somebody under an open umbrella.
func covered():
	if role==BROLLY: return false
	return game.battle.enemies.any(func(q): return q!=self and q.get("role")==BROLLY and q.sheltering() and Map.flat(q.position-position).length()<SHELTER)

func sheltering(): return role==BROLLY and hp>0 and folded<=0 and lift<=0 and dazed<=0 and stun<=0 and state!="charge"

func jolt(dir,amount):
	last_blow = dir
	recoil_speed += dir.rotated(Vector3.UP,-rotation.y)*amount*11.0

func shudder():
	if model: model.position.x = randf_range(-.07,.07)

func bow_out():
	if role==SPILLER and not dropping: game.saga.spills.pour(position,1.6)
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
	game.sound.cue_at("crack",position,1.0,-6)

# A knight reads plain cuts to the front. Heavy blows, arts and backs get through.
func swat(dir):
	if role!=KNIGHT or not guarded(): return false
	if dir.dot(Vector3.BACK.rotated(Vector3.UP,rotation.y))>-.15: return false
	clang = .22
	timer = minf(timer,.12)
	push(dir*.35)
	game.sound.cue_at("block",position,1.0,-7)
	game.burst(position+Vector3.UP*1.1-dir*.6,"fff3c8",9,2.8)
	if block_feedback<=0:
		game.battle.numbers.append({"pos":position+Vector3.UP*2.2,"text":"Blocked","life":.6,"strong":false})
		block_feedback = .5
	return true

# Shoved by somebody else: the big one hardly notices, the small one flies.
# Its own steps go exactly as far as its marks say they will.
func push(v): super.push(v if walking else v*(.18 if heavyweight() else (1.35 if role==INKLING else 1.0)))

func interrupt(answered=false):
	if heavyweight(): return
	if elite and dazed<=0:
		# It takes three to make this one lose its place.
		poise += 1
		if poise<3: return
		poise = 0
	hop = 0
	plan = ""
	if role==BROLLY and folded<=0:
		folded = 2.8
		game.battle.numbers.append({"pos":position+Vector3.UP*2.7,"text":"Folded","life":.8,"strong":true})
		game.sound.cue_at("crack",position,1.25,-8)
	super.interrupt(answered)

# Turning a blow aside costs whoever threw it.
func parried():
	game.battle.brawl.dazzle(self,{BRUTE:.55,KNIGHT:.6,INKLING:1.0}.get(role,.45))

func take_hit(damage,el,dir):
	if hp>0 and role==BRUTE and dazed<=0 and state!="rest": damage = maxi(1,roundi(damage*.7))
	if state=="stuck": damage = roundi(damage*1.5)
	if hp>0 and covered():
		damage = maxi(1,roundi(damage*DRY))
		if block_feedback<=0:
			game.battle.numbers.append({"pos":position+Vector3.UP*2.3,"text":"Kept dry","life":.7,"strong":false})
			block_feedback = .7
	super.take_hit(damage,el,dir)
	if elite and hp>0 and hp<maximum*.5 and not furious:
		furious = true
		timer = minf(timer,.3)
		game.battle.numbers.append({"pos":position+Vector3.UP*3,"text":"Overtime","life":1.0,"strong":true})
		game.flair.wave(position,"ffcf5a",4.4,.45)
		game.sound.cue_at("warn",position,.6,-6)

func next_windup():
	return super.next_windup()*.8

func strike():
	super.strike()
	if state=="rest": timer *= .72

const PUNCH = 2.6
const HOP = 3.7
func show_tell(seconds,sound=1.0):
	state = "tell"
	timer = seconds*game.options.terms().tell*(.78 if furious else (.9 if elite else 1.0))
	windup = timer
	tell.visible = not trace.visible
	tell.scale = Vector3.ONE*(1+radius*.82)
	game.sound.cue_at("tell",position,sound,-7)

# The path a body is about to take, from where it stands to the last place it
# can still touch anybody. Turns with its owner until the owner commits.
func path(travel,half,lead=0.0): trace.lane(stage,travel+lead+half,half,[0.0],true)

# Two hearts: anything with a crown on, and everything the big one does.
func heavy_blow():
	if elite or role==BRUTE: return true
	if role==KNIGHT: return combo_left<=1
	return role==4

# One at a time, or a crowd stops being readable. See turns.gd.
func crowded(others):
	if game.saga.turns.on(): return not game.saga.turns.may(self)
	var busy = 0
	for ally in others:
		if ally!=self and ally.hp>0 and ally.state in ["tell","charge","leap","blow","serve","mound","inhale"]: busy += 1
	return busy>=(3 if role==INKLING else 2)+int(game.saga.duo.on)

func apart(others,dt):
	for other in others:
		if other==self or other.hp<=0: continue
		var gap = Map.flat(position-other.position)
		if gap.length()<radius+other.radius+.3: push(gap.normalized()*dt*3.0)

func think(dt,distance,dir,others):
	walking = true
	var busy = decide(dt,distance,dir,others)
	walking = false
	return busy

func decide(dt,distance,dir,others):
	match role:
		1: return skip_back(distance,dir)
		4: return bonk()
	if state=="sleep":
		state = "rest"
		timer = .5+fmod(elapsed,.8)
	clang = maxf(0,clang-dt)
	match role:
		0: blot(dt,distance,dir,others)
		5: crane(dt,distance,dir,others)
		INKLING: inkling(dt,distance,dir,others)
		BRUTE: brute(dt,distance,dir,others)
		KNIGHT: knight(dt,distance,dir,others)
		NURSE: nurse(dt,distance,dir,others)
		BROLLY: brolly(dt,distance,dir,others)
		SPILLER: spiller(dt,distance,dir,others)
	return true

# Close work: two quick bites. Further off, a pounce that leaves it winded.
func blot(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			var side = dir.cross(Vector3.UP)*strafe
			if distance>3.0: push((dir+side*.35).normalized()*dt*3.5)
			else: push((side*.8-dir*.35)*dt*2.4)
			apart(others,dt)
			if timer<=0 and distance<6.6:
				if crowded(others): timer = .24
				elif distance<2.9:
					plan = "bite"
					combo_left = 2
					charge_dir = dir
					face_to(dir)
					path(1.8,.88,.45)
					show_tell(.46,1.25)
				else:
					plan = "pounce"
					charge_dir = dir
					show_tell(.60,.95)
		"tell":
			face_to(charge_dir)
			shrink_tell()
			if timer<=0:
				tell.hide()
				trace.hide()
				if plan=="bite":
					state = "charge"
					timer = .17
				else:
					state = "leap"
					timer = .50
					aim_point = Map.on_land(stage,game.player.position+game.speed.limit_length(6)*.22)
					leap = Map.flat(aim_point-position).limit_length(6.4)/.5
					trace.disc(stage,Map.on_land(stage,position+leap*.5),1.25)
					game.sound.cue_at("jump",position,.9,-12)
		"charge":
			push(charge_dir*dt*(10.5 if distance>1.25 else 2.0))
			if game.test_low(.80,position+charge_dir*.45,.88,1.7,0.0,self): timer = 0
			if timer<=0 and state=="charge":
				combo_left -= 1
				if combo_left>0 and distance<3.6:
					charge_dir = dir
					face_to(dir)
					path(1.8,.88,.45)
					show_tell(.30,1.45)
				else:
					state = "rest"
					timer = 1.05+.35*absf(sin(elapsed))
					strafe *= -1
		"leap":
			push(leap*dt)
			hop = 1.75*sin(PI*clampf(timer/.5,0,1))
			trace.sweep(1-timer/.5)
			if timer<=0:
				trace.hide()
				hop = 0
				state = "rest"
				timer = 1.35
				strafe *= -1
				game.flair.wave(position,"cbb8ff",2.6,.3)
				game.flair.puff(position,7,3.2,"f2e2d4",.36)
				game.sound.cue_at("plate",position,.9,-14)
				game.test_low(.60,position,1.25,1.0,0.0,self)

# It throws a fan of folded darts, or folds up and comes down beak first. A
# beak in the floor is an invitation.
func crane(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			hop = move_toward(hop,0,dt*4)
			var side = dir.cross(Vector3.UP)*strafe
			if distance<4.2: push((-dir+side*.6).normalized()*dt*3.0)
			elif distance>7.4: push((dir+side*.4).normalized()*dt*3.0)
			else: push(side*dt*2.3)
			apart(others,dt)
			if timer<=0 and distance<9.2:
				if crowded(others): timer = .25
				else:
					attack_index += 1
					charge_dir = dir
					if attack_index%2==0:
						plan = "shot"
						aim_angles = [-.26,0.0,.26]
						trace.lane(stage,9.8,.143,aim_angles,false)
						show_tell(.72,1.45)
					else:
						plan = "dive"
						path(clampf(distance+.5,2.0,8.0),.82)
						show_tell(.74,1.15)
		"tell":
			shrink_tell()
			if plan=="dive":
				hop = move_toward(hop,1.15,dt*2.8)
				if timer>.2:
					charge_dir = dir
					face_to(dir)
			if timer<=0:
				tell.hide()
				trace.hide()
				if plan=="dive":
					state = "swoop"
					timer = .34
					# Down the marked path, not after whoever has just left it.
					leap = charge_dir*(trace.distance-.82)/.34
					game.sound.cue_at("dash",position,1.35,-9)
				else:
					release = .29
					state = "rest"
					timer = 1.5
					strafe *= -1
					for angle in aim_angles:
						game.hostile_shot(position,charge_dir.rotated(Vector3.UP,angle),false)
						game.battle.shots.back().owner = self
		"swoop":
			push(leap*dt)
			hop = lerpf(-.66,1.15,clampf(timer/.34,0,1))
			if game.test_low(.95,position,.82,1.5,0.0,self): timer = 0
			if timer<=0:
				state = "stuck"
				timer = 1.35
				hop = -.66
				game.flair.crack(position,"e8d9b8",.9)
				game.flair.puff(position,6,2.6,"f2e2d4",.32)
				game.sound.cue_at("plate",position,1.7,-13)
		"stuck":
			hop = -.66
			if timer<=0:
				state = "rest"
				timer = .8
				strafe *= -1

# The writer never lets anybody read over its shoulder.
func skip_back(distance,dir):
	if state!="rest" or distance>2.7 or evade_time>0: return false
	state = "swoop"
	timer = FLIGHT
	swept = -dir*3.0+dir.cross(Vector3.UP)*strafe*.9
	evade_time = 2.8
	game.flair.puff(position,4,1.8,"f2e2d4",.28)
	return true

# A charge that meets the edge of the ring ends in stars.
func bonk():
	if state!="charge": return false
	var out = Map.flat(position-Map.center(stage))
	if out.length()<Map.radius(stage)-radius-1.32 or out.normalized().dot(charge_dir)<.35: return false
	state = "rest"
	timer = .4
	broken = 0
	recoil_speed -= Vector3.BACK*9
	game.flair.sparks(position+Vector3.UP+charge_dir*.7,-charge_dir,10,"ffe08a",8,1.0)
	game.sound.cue_at("block",position,.8,-5)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.07)
	game.battle.brawl.dazzle(self,1.0)
	return true

func shrink_tell():
	var progress = clampf(1-timer/windup,0,1)
	if trace.visible:
		# Shoved while it gathers: the round goes with it.
		if trace.top_level: trace.shift(stage,position)
		trace.sweep(progress)
	tell.rotation.y = progress*PI
	tell.scale = Vector3.ONE*(1+radius*.82)*(1-.48*progress)

func face_to(dir): if dir.length()>.1: rotation.y = atan2(dir.x,dir.z)

func inkling(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			var side = dir.cross(Vector3.UP)*strafe
			if distance>3.1: push((dir+side*.45).normalized()*dt*6.4)
			else: push((side-dir*.25)*dt*4.4)
			apart(others,dt)
			if timer<=0 and distance<4.2:
				if crowded(others): timer = .22
				else:
					charge_dir = dir
					strafe *= -1
					path(HOP,.72)
					show_tell(.42,1.9)
		"tell":
			shrink_tell()
			if timer<=0:
				tell.hide()
				trace.hide()
				state = "leap"
				timer = .36
				game.sound.cue_at("jump",position,1.6,-14)
		"leap":
			push(charge_dir*dt*HOP/.36)
			hop = 1.0*sin(PI*clampf(timer/.36,0,1))
			if game.test_low(.60,position,.72,1.5,0.0,self): timer = 0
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
					path(PUNCH,1.35,1.1)
					show_tell(.62,.62)
				elif distance<10:
					plan = "stamp"
					show_tell(.55,.5)
		"tell":
			shrink_tell()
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
					trace.disc(stage,aim_point,2.7)
					game.sound.cue_at("wind",position,.6,-6)
		"charge":
			push(charge_dir*dt*PUNCH/.24)
			swing = maxf(0,swing-dt)
			game.test_hit(position+charge_dir*1.1,1.35,2.0,0.0,self)
			if timer<=0:
				combo_left -= 1
				if combo_left>0:
					charge_dir = dir
					face_to(dir)
					path(PUNCH,1.35,1.1)
					show_tell(.38,.7)
				else:
					state = "rest"
					timer = 1.25
		"leap":
			position = Map.on_land(stage,position+leap*dt)
			hop = 4.2*sin(PI*clampf(timer/.82,0,1))
			trace.sweep(1-timer/.82)
			if timer<=0:
				trace.hide()
				hop = 0
				state = "rest"
				timer = 1.7
				game.flair.wave(position,"ff6a62",5.4,.44)
				game.flair.wave(position,"ffd9a8",3.6,.6)
				game.flair.crack(position,"ff7a4a",2.2)
				game.flair.puff(position,12,6.0,"f2e2d4",.62)
				game.flair.wreck.kick(position,1.7)
				game.flair.sparks(position+Vector3.UP*.3,Vector3.UP,10,"ffc58a",9,1.4)
				game.camera.punch(Vector3.DOWN,.8)
				game.sound.cue_at("slam",position,.95,-4)
				if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.13)
				game.test_low(.60,position,2.7,1.4,0.0,self)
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
					path(3.2,1.08,.7)
					show_tell(.52,1.15)
		"tell":
			shrink_tell()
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
			if game.test_low(1.0,position+charge_dir*.7,1.08,2.0,0.0,self): timer = minf(timer,0.02)
			if timer<=0 and state=="charge":
				combo_left -= 1
				if combo_left>0:
					charge_dir = dir
					face_to(dir)
					path(3.2,1.08,.7)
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

# It stands between the hero and whoever is most in need of an umbrella.
func brolly(dt,distance,dir,others):
	folded = maxf(0,folded-dt)
	match state:
		"rest":
			face_to(dir)
			var ward = null
			for other in others:
				if other==self or other.hp<=0 or other.get("role")==BROLLY or other.has_method("explode"): continue
				if ward==null or Map.flat(other.position-game.player.position).length()<Map.flat(ward.position-game.player.position).length(): ward = other
			if ward:
				var spot = ward.position+Map.flat(ward.position-game.player.position).normalized()*1.5
				var gap = Map.flat(spot-position)
				if gap.length()>.4: push(gap.normalized()*dt*(3.6 if folded<=0 else 1.8))
			elif distance>2.6: push((dir+dir.cross(Vector3.UP)*strafe*.4).normalized()*dt*3.2)
			apart(others,dt)
			if timer<=0 and distance<(3.6 if ward else 5.4) and not crowded(others):
				charge_dir = dir
				path(3.95,1.08,.7)
				show_tell(.66,1.05)
		"tell":
			shrink_tell()
			if timer<=0:
				tell.hide()
				trace.hide()
				state = "charge"
				timer = .42
				game.sound.cue_at("wind",position,1.25,-8)
		"charge":
			push(charge_dir*dt*9.4)
			if int(elapsed*24)%2==0: game.flair.add(game.flair.CURL,position+Vector3.UP*1.1+charge_dir,"ffe9a8",.5,.22,charge_dir*2,1.4,2)
			if game.test_low(1.0,position+charge_dir*.7,1.08,2.0,0.0,self): timer = 0
			if timer<=0 and state=="charge":
				state = "rest"
				timer = 1.9
				strafe *= -1

# It improves the floor.
func spiller(dt,distance,dir,others):
	match state:
		"rest":
			face_to(dir)
			var side = dir.cross(Vector3.UP)*strafe
			if distance<4.6: push((-dir+side*.6).normalized()*dt*2.7)
			elif distance>7.8: push((dir+side*.3).normalized()*dt*2.7)
			else: push(side*dt*1.6)
			apart(others,dt)
			if timer<=0 and distance<10 and not crowded(others):
				attack_index += 1
				plan = "tip" if distance<2.6 else ("shower" if attack_index%3==0 else "ladle")
				charge_dir = dir
				show_tell(.62 if plan=="tip" else .8,.8)
		"tell":
			face_to(dir)
			shrink_tell()
			if timer<=0:
				tell.hide()
				release = .29
				state = "rest"
				timer = 2.5
				strafe *= -1
				var from = position+Vector3.UP*1.4
				var aim_at = Map.on_land(stage,game.player.position+game.speed.limit_length(6)*.35)
				if plan=="tip":
					game.saga.spills.pour(position+dir*.8)
					recoil_speed += Vector3.BACK*6
					state = "swoop"
					timer = .3
					leap = -dir*9
				else:
					game.saga.spills.lob(from,aim_at,stage)
					if plan=="shower":
						for i in 2: game.saga.spills.lob(from,Map.on_land(stage,aim_at+dir.rotated(Vector3.UP,PI*.5+PI*i)*3.4),stage)
				game.sound.cue_at("jump",position,.6,-8)
		"swoop":
			push(leap*dt)
			hop = .7*sin(PI*clampf(timer/.3,0,1))
			if timer<=0:
				hop = 0
				state = "rest"
				timer = 1.6

# How a resident holds itself. Written over the shared poses.
func mime(_q,_coil,_tremble,_pace): pass

# One damped spring per joint. Stiff for a blow, loose for cloth.
func swing_to(id,goal,dt,k=130.0,c=15.0):
	var s = swings.get(id)
	if s==null:
		s = [goal,Vector3.ZERO]
		swings[id] = s
	if dt>0:
		var h = minf(dt,.034)*.5
		for i in 2:
			s[1] += ((goal-s[0])*k-s[1]*c)*h
			s[0] += s[1]*h
	return s[0]

func turn(id,rot,dt,k=130.0,c=15.0,lift_by=Vector3.ZERO):
	if not joints.has(id): return
	joints[id].rotation = swing_to(id,rot,dt,k,c)
	joints[id].position = rests[id]+lift_by

func animate(dt):
	super.animate(dt)
	body.visible = false
	if model==null: return
	swing = maxf(0,swing-dt) if role<INKLING else swing
	var pace = clampf(Map.flat(position-previous).length()/maxf(.001,dt*2.6),0,1) if dt>0 else 0.0
	var stepping = sin(motion*1.35)
	var stars = dazed>0 and lift<=0
	var tumble = lift>0
	var telling = state=="tell"
	var striking = state in ["charge","leap","swoop","blow","serve","gust"]
	var through = clampf(1-timer/maxf(.01,windup),0,1) if telling else 0.0
	# Down into the crouch fast, hold it, then sink a last inch before the blow.
	var coil = (smoothstep(0,.38,through)+.22*smoothstep(.7,1.0,through)) if telling else 0.0
	var tremble = smoothstep(.62,1.0,through)*sin(elapsed*74)
	if striking or release>.24: struck = true
	elif struck:
		struck = false
		spent = 1.0
	spent = maxf(0,spent-dt*1.15) if state in ["rest","stuck"] else 0.0
	var tired = smoothstep(0,1,spent)
	var breath = sin(elapsed*2.4)
	# Everybody walks: a bob, a roll of the hips and a lean into it.
	var lean = Vector3(.13*pace,.05*stepping*pace,.075*stepping*pace)
	var rise = .055*absf(stepping)*pace
	var squash = .018*breath-.03*absf(stepping)*pace
	var head = Vector3(.05*breath-.08*pace,.12*sin(elapsed*1.1),.04*sin(elapsed*1.7)-.06*stepping*pace)
	var arms = [Vector3(.45*stepping*pace+.05*breath,0,-.10-.05*breath),Vector3(-.45*stepping*pace+.05*breath,0,.10+.05*breath)]
	var feet = [Vector3(-stepping*.8*pace,0,0),Vector3(stepping*.8*pace,0,0)]
	var wings = [Vector3.ZERO,Vector3.ZERO]
	var hem = Vector3(.24*pace,0,-.05*stepping*pace)
	var plume = Vector3(-.3*pace+.05*breath,0,.05*sin(elapsed*1.9))
	var stiff = 130.0
	var damp = 15.0
	var hinge = 0.0
	var lunge = Vector3.ZERO
	var roll = 0.0
	if tired>0:
		lean.x += .20*tired
		squash += .07*tired*(1+.6*sin(elapsed*9))
		head.x += .34*tired
		for i in 2: arms[i] += Vector3(-.25*tired,0,0)
	if telling:
		stiff = 230
		damp = 24
		lean = Vector3(-.24*coil,0,.03*tremble)
		squash = .16*coil
		head = Vector3(-.2*coil,0,.05*tremble)
		for i in 2: arms[i] = Vector3(-.9*coil,0,(i*2-1)*.8*coil)
	elif striking:
		stiff = 850
		damp = 44
		lean = Vector3(.42,0,0)
		squash = -.15
		head = Vector3(.18,0,0)
		for i in 2: arms[i] = Vector3(-1.5,0,-(i*2-1)*.15)
	match role:
		0:
			if telling and plan=="pounce":
				squash = .30*coil
				lean.x = .26*coil
				for i in 2: arms[i] = Vector3(1.1*coil,0,(i*2-1)*.5)
			elif telling:
				for i in 2: arms[i] = Vector3(-2.1*coil,0,(i*2-1)*.95*coil)
			elif state=="leap":
				var up = clampf(timer/.5,0,1)
				lean.x = lerpf(.85,-.45,up)
				for i in 2: arms[i] = Vector3(-2.5 if up>.35 else -1.0,0,(i*2-1)*.5)
				for i in 2: feet[i] = Vector3(.9-1.6*(1-up),0,0)
			elif state=="charge":
				lean = Vector3(.5,.35 if combo_left%2==0 else -.35,0)
				for i in 2: arms[i] = Vector3(-1.75,0,-(i*2-1)*.3) if (combo_left%2==0)==(i==0) else Vector3(.7,0,(i*2-1)*.5)
		1:
			if telling:
				squash = -.09*coil
				arms = [Vector3(-2.75*coil,0,-.35),Vector3(-.5*coil,0,.5*coil)]
				plume.x = -.7*coil
			elif release>0:
				lean.x = .34
				arms[0] = Vector3(-1.15,0,.2)
				stiff = 700
				damp = 40
				plume.x = .7
			elif state=="swoop":
				lean.x = -.42
				hem.x = -.75
				for i in 2: arms[i] = Vector3(-1.2,0,(i*2-1)*.9)
		4:
			feet = [Vector3(0,-.42*stepping*pace,0),Vector3(0,-.42*stepping*pace,0)]
			arms = [Vector3(0,.42*stepping*pace,0),Vector3(0,.42*stepping*pace,0)]
			lean = Vector3(.02*breath,0,.05*stepping*pace)
			wings = [Vector3(0,0,-.03*breath),Vector3(0,0,.03*breath)]
			if telling:
				var paw = maxf(0,sin(elapsed*19))*coil
				lean = Vector3(-.26*coil,0,.02*tremble)
				head = Vector3(.55*coil,0,.12*sin(elapsed*19)*coil)
				arms = [Vector3(-.75*paw,0,0),Vector3(-.75*maxf(0,-sin(elapsed*19))*coil,0,0)]
				wings = [Vector3(.12,0,-.32*coil),Vector3(.12,0,.32*coil)]
			elif state=="charge":
				var gallop = sin(elapsed*34)
				lean = Vector3(.10+.06*gallop,0,0)
				head = Vector3(.42,0,0)
				feet = [Vector3(0,-.6*gallop,0),Vector3(0,-.6*gallop,0)]
				arms = [Vector3(0,.6*gallop,0),Vector3(0,.6*gallop,0)]
				wings = [Vector3(.2,0,-.62-.2*sin(elapsed*60)),Vector3(.2,0,.62+.2*sin(elapsed*60))]
		5:
			var beat = sin(elapsed*6.6)
			hinge = 1.0
			lean = Vector3(.10+.05*sin(elapsed*3.3),0,.06*sin(elapsed*1.3))
			squash = 0.0
			head = Vector3(-.08*beat,.15*sin(elapsed*1.1),0)
			wings = [Vector3(0,0,-.46*beat-.12),Vector3(0,0,.46*beat+.12)]
			feet = [Vector3(0,0,-.5*sin(elapsed*6.6-1.0)),Vector3(0,0,.5*sin(elapsed*6.6-1.0))]
			if telling:
				var high = 1.15 if plan=="shot" else 1.42
				lean.x = (-.55 if plan=="shot" else .55)*coil
				head.x = -.45*coil if plan=="shot" else .3*coil
				wings = [Vector3(0,0,-high*coil+.03*tremble),Vector3(0,0,high*coil+.03*tremble)]
				feet = [Vector3(0,0,-.35*coil),Vector3(0,0,.35*coil)]
			elif release>0:
				lean.x = .5
				wings = [Vector3(0,.5,.75),Vector3(0,-.5,-.75)]
				stiff = 700
				damp = 40
			elif state=="swoop":
				lean.x = 1.05
				head.x = -.1
				wings = [Vector3(0,1.05,-.55),Vector3(0,-1.05,.55)]
				feet = [Vector3(0,.3,0),Vector3(0,-.3,0)]
			elif state=="stuck":
				var tug = sin(elapsed*15)*smoothstep(1.3,1.0,timer)
				lean = Vector3(1.25+.10*tug,.1*tug,.12*sin(elapsed*9))
				head = Vector3(.25-.2*tug,0,0)
				wings = [Vector3(0,.3,-.7-.5*tug),Vector3(0,-.3,.7+.5*tug)]
				feet = wings
		INKLING:
			if telling: squash = .32*coil
			elif state=="leap":
				hinge = .55
				roll = TAU*clampf(1-timer/.36,0,1)
				squash = -.08
			else: rise += .10*absf(sin(elapsed*7.0+get_instance_id()%7))*(.35+pace)
		BRUTE:
			var hand = 0 if combo_left%2==0 else 1
			var turnway = 1.0 if hand==0 else -1.0
			if telling and plan=="stamp":
				squash = .20*coil
				lean = Vector3(-.12*coil,0,.02*tremble)
				for i in 2: arms[i] = Vector3(-2.75*coil,0,(i*2-1)*.35)
			elif telling:
				lean = Vector3(-.10*coil,-.55*turnway*coil,.02*tremble)
				head = Vector3(0,.5*turnway*coil,0)
				arms[hand] = Vector3(1.0*coil,0,(hand*2-1)*.75*coil)
				arms[1-hand] = Vector3(-.95*coil,0,0)
			elif state=="charge":
				lean = Vector3(.36,.62*turnway,0)
				head = Vector3(.05,-.5*turnway,0)
				arms[hand] = Vector3(-1.75,0,-(hand*2-1)*.3)
				arms[1-hand] = Vector3(.7,0,(1-2*hand)*.5)
			elif state=="leap":
				var up = clampf(timer/.82,0,1)
				lean.x = lerpf(.35,-.35,smoothstep(.12,.5,up))
				for i in 2: arms[i] = Vector3(lerpf(-1.0,-2.9,smoothstep(.06,.25,up)),0,(i*2-1)*.35)
				for i in 2: feet[i] = Vector3(-.8,0,0)
		KNIGHT:
			# Three different blows: a lunge, a sweep and a chop.
			arms[1] = Vector3(-.42,-.5,0) if guarded() else Vector3(.35,.35,.2)
			arms[1].x -= .6*clang/.22
			lean.x -= .16*clang/.22
			if telling:
				arms[0] = [Vector3(-2.35*coil,0,-.3),Vector3(-2.35*coil,0,-.3),Vector3(-.35*coil,-1.5*coil,-.2),Vector3(.75*coil,0,-.35*coil)][clampi(combo_left,0,3)]
				lean = Vector3(-.12*coil,-.5*coil,.02*tremble)
				head = Vector3(0,.42*coil,0)
			elif state=="charge":
				var done = 1-clampf(timer/.19,0,1)
				arms[0] = [Vector3(.35,0,0),Vector3(.35,0,0),Vector3(-.25,lerpf(-.6,1.35,done),0),Vector3(.38,.1,0)][clampi(combo_left,0,3)]
				lean = Vector3(.42,.42,0)
				if combo_left==3: lunge = Vector3(0,.18,.62)*sin(PI*minf(1,done*1.2))
				head = Vector3(-.2,-.35,0)
				feet = [Vector3(.8,0,0),Vector3(-.95,0,0)]
			if broken>0 and state=="rest": lean.x += .1
		NURSE:
			rise += .10+.06*sin(elapsed*2.2)
			feet = [Vector3(.3,0,0),Vector3(.3,0,0)]
			if telling:
				rise += .28*coil
				squash = -.07*coil
				lean.x = -.12*coil
				arms = [Vector3(-2.5*coil,0,-.5*coil),Vector3(-2.5*coil,0,.5*coil)] if plan=="mend" else [Vector3(-.3,0,-.5),Vector3(-1.9*coil,0,.1)]
		BROLLY:
			arms[0] = Vector3(.06*breath+.10*stepping*pace,0,.03*sin(elapsed*1.9))
			if telling:
				arms[0] = Vector3(1.35*coil,0,0)
				lean = Vector3(-.16*coil,-.5*coil,.02*tremble)
			elif state=="charge":
				arms[0] = Vector3(1.55,0,0)
				lean = Vector3(.30,.2,0)
				feet = [Vector3(.8*sin(elapsed*34),0,0),Vector3(-.8*sin(elapsed*34),0,0)]
			elif folded>0:
				arms[0] = Vector3(.9+.1*sin(elapsed*9),0,-.5)
				head.x += .3
		SPILLER:
			lean.z += .10*sin(elapsed*3.2)
			if telling:
				squash = .22*coil
				arms = [Vector3(1.1*coil,0,-.4*coil),Vector3(-.4*coil,0,.6*coil)] if plan!="tip" else [Vector3(-2.2*coil,0,-.5),Vector3(-2.2*coil,0,.5)]
				lean = Vector3(-.28*coil,0,.03*tremble)
			elif release>0:
				lean = Vector3(.62,0,0)
				arms = [Vector3(-1.7,0,.1),Vector3(.5,0,.4)]
				stiff = 700
				damp = 40
	var wheel = 0.0
	if role>=POPPER:
		var q = {"lean":lean,"squash":squash,"rise":rise,"head":head,"arms":arms,"feet":feet,"hinge":hinge,"wheel":wheel}
		mime(q,coil,tremble,pace)
		lean = q.lean
		squash = q.squash
		rise = q.rise
		head = q.head
		hinge = q.hinge
		wheel = q.wheel
	if tumble:
		stiff = 90
		damp = 9
		lean = Vector3(-.75-.5*sin(elapsed*5),0,.35*sin(elapsed*7))
		head = Vector3(-.5+.3*sin(elapsed*9),0,.3*cos(elapsed*8))
		for i in 2:
			arms[i] = Vector3(-1.4+.6*sin(elapsed*17+i*2),0,(i*2-1)*1.3)
			feet[i] = Vector3(.7*sin(elapsed*16+i*3),0,0)
	elif stars:
		lean = Vector3(.14,0,.20*sin(elapsed*4.2))
		head = Vector3(.3+.28*sin(elapsed*5),0,.36*cos(elapsed*5))
		for i in 2: arms[i] = Vector3(-.15,0,(i*2-1)*(.15+.15*sin(elapsed*5+i)))
	elif stagger>0 and not striking and not heavyweight():
		# Thrown back, not merely shaken.
		var hit = smoothstep(0,.3,stagger)
		lean += Vector3(-.42*hit,0,.12*sin(elapsed*31)*hit)
		head = Vector3(-.55*hit,0,.2*sin(elapsed*27)*hit)
		for i in 2: arms[i] = Vector3(-.7*hit,0,(i*2-1)*.95*hit)
	if flash>0: squash += .15*sin(flash/.14*PI)
	if was_up and lift<=0 and hop<=0: landing = .3
	was_up = lift>0 or hop>0
	landing = maxf(0,landing-dt)
	if landing>0: squash += .32*sin(landing/.3*PI*1.5)*landing/.3
	recoil_speed += (-recoil*190.0-recoil_speed*13.0)*minf(dt,.03)
	recoil += recoil_speed*minf(dt,.03)
	recoil = recoil.limit_length(.75)
	arrive = maxf(0,arrive-dt)
	var grown = 1.0
	if mending and arrive<=0:
		mending = false
		model.visible = true
		flash = maxf(flash,.13)
		game.flair.wreck.settle(self)
	if arrive>0 and not mending:
		var t = 1.0-arrive/.42
		grown = maxf(.02,1.0+2.7*pow(t-1.0,3)+1.7*pow(t-1.0,2))
		for i in 2: arms[i] = Vector3(-2.4*(1-t),0,(i*2-1)*.8)
	var held = swing_to("lean",lean,dt,stiff,damp)
	var press = swing_to("squash",Vector3(squash,rise,0),dt,stiff*1.6,damp*1.25)
	var fat = clampf(press.x,-.3,.42)
	model.scale = Vector3(1+fat*.8,1-fat,1+fat*.8)*size*grown
	var float_by = .82+.14*sin(elapsed*3.4) if role==5 else 0.0
	var pose = Vector3(held.x+roll,held.y,held.z+wheel)
	var over = Vector3(recoil.z,0,-recoil.x)
	if dropping: pose.x = elapsed*9
	if role==4 and broken>0 and not tumble:
		# Off its feet: a beetle on its back is everybody's favourite beetle.
		var flip = smoothstep(0,.25,broken)
		pose.x = -PI*.5*flip
		press.y += .55*flip
		for i in 2:
			feet[i] = Vector3(0,.7*sin(elapsed*13+i),0)
			arms[i] = Vector3(0,.7*sin(elapsed*13+i+2),0)
	# On its feet, a body leans from the hips and leaves its boots where they are.
	var upright = not (tumble or dropping) and broken<=0 and role!=5 and wheel==0
	joints.body.rotation = Vector3(held.x,held.y,held.z)*(.6 if upright else 0.0)
	if upright: pose -= joints.body.rotation
	model.rotation = pose+over
	model.position = Vector3(0,lift+hop+float_by+press.y,0)
	if tumble or dropping: hinge = .7
	if hinge>0:
		var middle = Vector3.UP*hinge*size
		model.position += middle-Basis.from_euler(model.rotation)*middle
	# A blow that nothing but an answer can stop lights its owner up.
	var glare = .34*smoothstep(.45,1.0,coil)*(.75+.25*sin(elapsed*34)) if telling and game.saga.active else 0.0
	for id in joints:
		if joints[id] is MeshInstance3D: joints[id].set_instance_shader_parameter("flash",maxf(clampf(flash/.14,0,1),glare))
	# Whatever light is left in them gathers behind the eyes before a blow.
	ember = move_toward(ember,1.0+2.6*coil if telling else (.35 if stars else 1.0),dt*14)
	for id in ["head_mesh","body_mesh"]:
		if joints.has(id): joints[id].set_instance_shader_parameter("ember",ember)
	turn("head",head,dt,stiff,damp*.8)
	for i in 2:
		var k = ["_r","_l"][i]
		var out = i*2-1
		if role==5:
			turn("wing"+k,wings[i],dt,maxf(stiff,320),26)
			turn("tip"+k,feet[i],dt,maxf(stiff*.6,200),17)
		else:
			turn("arm"+k,arms[i],dt,stiff,damp*.85,lunge if i==0 else Vector3.ZERO)
			turn("foot"+k,feet[i],dt,maxf(stiff,300),28,Vector3(0,maxf(0,out*stepping)*.10*pace,0))
			turn("shell"+k,wings[i],dt,300,20)
	# Cloth and feathers arrive late to everything.
	var drag = swings.lean[1]*-.045+Vector3(recoil_speed.z,0,-recoil_speed.x)*-.05
	drag = drag.limit_length(.8)
	turn("hem",hem-Vector3(held.x,held.y,held.z)*.45+drag,dt,75,7)
	turn("tail",plume+drag*1.4+Vector3(0,.35*sin(elapsed*(3+5*pace)),0),dt,70,6)
	turn("crest",plume+drag*1.2,dt,85,6.5)
	if role==BROLLY:
		open = move_toward(open,.22 if folded>0 else 1.0,dt*(7 if folded>0 else 3.2))
		joints.canopy.scale = Vector3(open,lerpf(2.3,1.0,open),open)
		joints.canopy.rotation = Vector3(0,joints.canopy.rotation.y+dt*(26 if state=="charge" else .7),0)
		roof.visible = sheltering() and not tumble
		roof.scale = Vector3.ONE*SHELTER*(1.0+.012*sin(elapsed*5))
		if sheltering() and int(elapsed*60)%5==0:
			for ally in game.battle.enemies:
				if ally!=self and ally.hp>0 and ally.is_husk() and not ally.has_method("explode") and ally.get("role")!=BROLLY and Map.flat(ally.position-position).length()<SHELTER:
					game.battle.mote(ally.position+Vector3(sin(elapsed*3)*.7,2.1,cos(elapsed*3)*.7),"ffe07a",Vector3.DOWN*.5,.1,.5)
	if joints.has("key"):
		var wound = joints.key.rotation.y+dt*(1.2+15*coil+(9.0 if state=="charge" else 0.0))
		joints.key.rotation = Vector3(0,wound,0)
	if joints.has("sand"): joints.sand.scale = Vector3(1,.75+.25*absf(sin(elapsed*.8)),1)
	if game.flair:
		var face = joints.head.to_global(Vector3(0,FACES[role][0],FACES[role][1])-rests.body-rests.head)-position
		if not away(): game.flair.watch(self,face.y,Vector2(face.x,face.z).length(),size)
		if state=="charge" and hp>0:
			for id in tips:
				if id=="arm_l" and role==KNIGHT: continue
				if role in [BRUTE,0] and (id=="arm_l")!=(combo_left%2!=0): continue
				var m = joints.get(id.replace("arm","fore"),joints[id]).global_transform
				game.flair.swipe(str(get_instance_id(),id),m*(tips[id]*.45),m*(tips[id]*1.12),"ff8a5c")
		strode += pace*dt
		if strode>.34 and lift<=0 and hop<=0 and role not in [5,NURSE,WORM,COCK,SNUFFER]:
			strode = 0.0
			game.flair.puff(position-Vector3.BACK.rotated(Vector3.UP,rotation.y)*.3,1,.5,"f3e6da",.17*size)
	for i in 2:
		if role!=5: sinew.fold[1-i] = .2+.8*coil+.35*absf(stepping)*pace-(.15 if striking else 0.0)
	sinew.tick(dt)
	ringed.visible = lift<=0 and hop<=0 and hp>0
	body.position.y = 1.0*size+lift+hop+float_by*.6
