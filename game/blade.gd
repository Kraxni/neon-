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
var arc
var arc_paint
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

func setup(world):
	game = world
	hand = sword(game.spirit.wrists[1],Vector3(0,-.12,.1))
	hand.rotation = Vector3(1.75,0,0)
	sheath = sword(game.spirit.body,Vector3(.05,1.02,-.36))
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
	twin = game.kit.node(game.spirit.wrists[0],Vector3(0,-.12,.1))
	twin.rotation = Vector3(1.75,0,0)
	forged(3,twin)
	arc = MeshInstance3D.new()
	arc.mesh = ImmediateMesh.new()
	arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arc_paint = StandardMaterial3D.new()
	arc_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	arc_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arc_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	arc_paint.vertex_color_use_as_albedo = true
	arc.material_override = arc_paint
	arc.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	arc.extra_cull_margin = 4
	add_child(arc)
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

func moves():
	return Arsenal.MOVES[tool] if game.saga.active else STROKES

func rest_ratio(i): return clampf(rests[i]/Arsenal.REST[i],0,1)

func reset():
	act = -1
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
	streak = 0
	streak_time = 0
	drawn = 0
	arc.hide()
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
	rests[tool] = Arsenal.REST[tool]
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

func press():
	if plunging or act>=0: return
	drawn = 2.6
	game.battle.cancel_charge()
	if game.spirit.position.y>.75 and game.battle.brawl.aloft():
		# A juggled foe keeps the hero in the air as well.
		if step>=0: buffered = .24
		else: begin()
		return
	if game.spirit.position.y>.75:
		plunging = true
		step = -1
		game.jump = -PLUNGE_SPEED
		game.sound.cue("wind",.8,-12)
		return
	if parry_rest<=0:
		parry_time = PARRY
		parry_rest = .62
	if step>=0:
		buffered = .24
		return
	begin()

func begin():
	buffered = 0
	age = 0
	landed = false
	air = game.spirit.position.y>.4
	if air: game.jump = maxf(game.jump,3.1)
	var ripe = null if air else game.battle.brawl.ripe()
	game.battle.brawl.victim = ripe
	if ripe:
		step = 3
		move = STOP
	elif game.dash>0:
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
	stance = move[6] if move.size()>6 else (4 if move==THRUST else 3 if move==STOP else step)
	blow = move[7] if move.size()>7 else ("thrust" if move==THRUST else ["cut","cut","spin","heavy"][step])
	var foe = target()
	chase = 0
	if foe:
		var gap = Map.flat(foe.position-game.player.position)
		game.spirit.facing = gap.normalized()
		# Cross the floor to whoever is next instead of swinging at the air.
		if game.saga.active and game.saga.arena: chase = clampf((gap.length()-foe.radius-move[2]*.55)/(move[1]+.05),0,26)
		if chase>12: game.burst(game.player.position+Vector3.UP*.5,Map.COLORS[game.element],6,1.6)
	game.sound.cue("dash",[1.5,1.65,1.4,1.0,1.8,1.2][stance]*(.75 if tool==2 else 1.0),-17)

var last = -1
var air = false
func step_after():
	return last if chain>0 else -1

func target():
	if is_instance_valid(game.battle.brawl.victim) and game.battle.brawl.victim.hp>0: return game.battle.brawl.victim
	if game.battle.locked: return game.battle.locked if is_instance_valid(game.battle.locked) else null
	var best = null
	var score = 7.4 if game.saga.active and game.saga.arena else 4.6
	for foe in game.battle.enemies:
		if foe.hp<=0: continue
		var gap = Map.flat(foe.position-game.player.position)
		var value = gap.length()-foe.radius-.8*gap.normalized().dot(game.spirit.facing)
		if value<score:
			score = value
			best = foe
	return best

# Extra forward travel, without walking through whoever is being struck.
func glide():
	if act>=0: return act_glide()
	if step<0 or age>move[1]+.09: return Vector3.ZERO
	var foe = target()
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
	game.sound.cue("plate",1.3,-7)
	game.sound.cue("answer",1.25,-9)
	var p = game.player.position+Vector3.UP+game.spirit.facing*.6
	game.battle.pulse(p,Map.GOLD,4.2)
	game.burst(p,"fff6c4",22,3.6)
	game.battle.numbers.append({"pos":p+Vector3.UP,"text":"Parry","life":.8,"strong":true})
	if is_instance_valid(source) and source.hp>0:
		if game.saga.active: source.parried()
		if source.is_husk(): source.interrupt()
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
	var edge = game.saga.reach_bonus()
	reach += edge
	for foe in game.battle.enemies.duplicate():
		if not is_instance_valid(foe) or foe.hp<=0: continue
		var gap = Map.flat(foe.position-center)
		if gap.length()>reach+foe.radius: continue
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
		foe.take_hit(roundi(power*(1.35 if game.battle.counter>0 else 1.0))+game.battle.mark_hit(foe,el),el,dir)
		if foe.is_husk() and is_instance_valid(foe) and foe.hp>0: foe.push(dir*(.95 if finisher else .22))
		game.battle.brawl.struck(foe,dealt,dir)
		hits += 1
	if game.saga.struck(center+facing*reach*.5,reach*.62 if half<PI else reach,el,facing): hits += 1
	if hits>0:
		streak += hits
		streak_time = 2.6
		game.battle.surge = minf(1,game.battle.surge+.07*minf(hits,3))
		game.hit_pause = maxf(game.hit_pause,.058 if finisher else .024)
		if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.07 if finisher else .02)
		if game.battle.counter>0:
			game.battle.counter = 0
			game.battle.challenger = null
	return hits

func land():
	if not plunging: return
	plunging = false
	chain = 0
	var p = game.player.position
	contact(p,3.1,PI,30,true,"plunge")
	game.battle.pulse(p+Vector3.UP*.2,Map.GOLD,6.6)
	game.battle.pulse(p+Vector3.UP*.25,Map.COLORS[game.element],4.8)
	game.burst(p+Vector3.UP*.3,Map.COLORS[game.element],22,3.8)
	game.sound.cue("plate",.72,-7)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.11)
	game.spirit.cast_pose(3)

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
				game.sound.cue("dash",1.2+.08*act_beat,-14)
				game.battle.pulse(p+Vector3.UP*(.5+.15*act_beat),"ff8a45",6.2)
				game.burst(p+Vector3.UP,"ffb24a",7,3.4)
			if act_age>.86:
				contact(p,3.4,PI,26,true,"heavy")
				game.battle.ribbons.hit(p+Vector3.UP*.5,0,2.6,true)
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
				game.battle.mote(p+Vector3(randf_range(-.5,.5),randf_range(.2,1.8),randf_range(-.5,.5)),"9fefff",-act_dir*4+Vector3.UP,.2,.4)
				if int(act_age*30)!=int((act_age-dt)*30): game.battle.pulse(p+Vector3.UP*.3,"7fe4ff",3.4)
			if act_beat==0 and act_age>.12:
				act_beat = 1
				game.saga.struck(p+act_dir*2,3.0,el,act_dir)
				game.sound.cue("water",.8,-6)
			if act_age>.5: act = -1
		2:
			if act_age>.12 and act_beat==0 and (game.saga.grounded() or act_age>1.1):
				act_beat = 1
				contact(p,4.7,PI,42,true,"quake")
				game.battle.ribbons.hit(p+Vector3.UP*.2,2,4.2,true)
				for i in 3: game.battle.pulse(p+Vector3.UP*(.2+.2*i),["ffffff","b8f070","5fae4a"][i],11-2.4*i)
				game.burst(p+Vector3.UP*.3,"b8f070",34,5)
				game.sound.cue("plate",.5,-3)
				if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.2)
				var crowd = 0
				for foe in game.battle.enemies:
					if Map.flat(foe.position-p).length()<5.2:
						crowd += 1
						if foe.is_husk(): foe.stun = maxf(foe.stun,1.6)
				if crowd>=3: game.heal()
				act_age = 2.0
			if act_beat==1 and act_age>2.24: act = -1
		3:
			if act_age<.34:
				for foe in game.battle.enemies:
					var gap = Map.flat(p-foe.position)
					if foe.hp>0 and foe.is_husk() and gap.length()<8 and gap.length()>1.7: foe.push(gap.normalized()*dt*15)
				var a = act_age*34
				for i in 3: game.battle.mote(p+Vector3(cos(a+i*2.1),.3+.4*i,sin(a+i*2.1))*(4-act_age*8),"e2d0ff",Vector3.UP*2,.17,.3)
			elif act_age>.34+act_beat*.075 and act_beat<9:
				act_beat += 1
				var last_one = act_beat==9
				contact(p,3.5,PI,24 if last_one else 8,last_one,"heavy" if last_one else "cut")
				game.battle.ribbons.hit(p+Vector3.UP*1.1+Vector3(randf_range(-1.4,1.4),randf_range(-.5,.6),randf_range(-1.4,1.4)),3,1.5)
				game.sound.cue("dash",1.5+.06*act_beat,-13)
				act_dir = act_dir.rotated(Vector3.UP,2.4)
				game.spirit.facing = act_dir
			if act_age>1.1: act = -1
	if act<0:
		chain = 0
		game.invincible = maxf(game.invincible,.2)

func tick(dt):
	relay = maxf(0,relay-dt)
	for i in 4: rests[i] = maxf(0,rests[i]-dt)
	if hold_time>=0:
		hold_time += dt
		if hold_time>.3:
			hold_time = -1
			art()
	arm()
	if act>=0: perform(dt)
	parry_time = maxf(0,parry_time-dt)
	parry_rest = maxf(0,parry_rest-dt)
	chain = maxf(0,chain-dt)
	buffered = maxf(0,buffered-dt)
	streak_time = maxf(0,streak_time-dt)
	if streak_time<=0: streak = 0
	if step<0 and not plunging: drawn = maxf(0,drawn-dt)
	show_blade()
	if plunging:
		drawn = 2.6
		game.battle.mote(game.player.position+Vector3.UP*(game.spirit.position.y+1),Map.COLORS[game.element],Vector3.UP*2,.16,.3)
	if step<0: return
	age += dt
	if not landed and age>=move[1]:
		landed = true
		var hits = contact(game.player.position,move[2],move[3],move[4],blow in ["thrust","heavy","quake"],blow)
		if blow=="quake": quake()
		if hits>0: game.sound.cue("hit",[1.1,1.25,.95,.72,1.35,.9][stance]*(.7 if tool==2 else 1.0),-10)
		if step==moves().size()-1 and game.saga.owns("wave"):
			var from = game.player.position+Vector3.UP
			game.battle.bolt(from,game.spirit.facing,game.element)
			game.battle.shots.back().power = 1.4
	if buffered>0 and age>move[1]+.09:
		last = step
		chain = .5
		step = -1
		begin()
	elif age>=move[0]:
		last = step
		chain = .42
		step = -1

func quake():
	var p = game.player.position+game.spirit.facing*1.4
	game.battle.pulse(p+Vector3.UP*.2,"b8f070",8.4)
	game.battle.pulse(p+Vector3.UP*.3,Map.GOLD,5.6)
	game.burst(p+Vector3.UP*.2,"d9c08a",20,3.8)
	game.sound.cue("plate",.55,-6)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.13)

# Layered over the locomotion pose after the spirit has animated.
func pose():
	var s = game.spirit
	if plunging:
		s.arms[1].rotation = Vector3(-2.5,0,.2)
		s.arms[0].rotation = Vector3(-2.3,0,-.2)
		s.body.rotation.x = .35
		s.sync_rig()
	draw_arc_mesh()
	if act>=0: pose_act()
	if step<0: return
	var u = clampf(age/move[0],0,1)
	var swing = smoothstep(0,.42,u)
	var fade = 1.0-smoothstep(.62,1.0,u)
	var arm = s.arms[1]
	if tool==3 and stance in [0,1,5]:
		s.arms[0].rotation = s.arms[0].rotation.lerp(Vector3(-1.45,lerpf(-1.4,1.3,swing) if stance!=1 else lerpf(1.3,-1.3,swing),-.25),fade)
	match stance:
		0:
			arm.rotation = arm.rotation.lerp(Vector3(-1.45,lerpf(1.5,-1.3,swing),.25),fade)
			s.body.rotation.y += lerpf(.7,-.6,swing)*fade
		1:
			arm.rotation = arm.rotation.lerp(Vector3(-1.45,lerpf(-1.4,1.4,swing),.25),fade)
			s.body.rotation.y += lerpf(-.7,.6,swing)*fade
		4:
			arm.rotation = arm.rotation.lerp(Vector3(-1.6,lerpf(.5,-.06,swing),0),fade)
			s.body.rotation.y += lerpf(.6,-.35,swing)*fade
			s.body.rotation.x += .16*swing*fade
		5:
			arm.rotation = arm.rotation.lerp(Vector3(lerpf(-2.4,-1.0,swing),lerpf(1.2,-1.2,swing),.2),fade)
			s.body.rotation.x += .3*swing*fade
		2:
			arm.rotation = arm.rotation.lerp(Vector3(-1.5,-.2,.9),fade)
			s.rotation.y = s.face-TAU*smoothstep(0,.8,u)
		3:
			arm.rotation = arm.rotation.lerp(Vector3(lerpf(-3.0,-.55,smoothstep(.22,.55,u)),0,0),fade)
			s.arms[0].rotation = s.arms[0].rotation.lerp(Vector3(lerpf(-2.9,-.5,smoothstep(.22,.55,u)),0,0),fade)
			s.body.rotation.x += lerpf(-.35,.45,smoothstep(.22,.55,u))*fade
	s.sync_rig()

func pose_act():
	var s = game.spirit
	match act:
		0,3:
			s.rotation.y = s.face-act_age*(26 if act==0 else 34)
			s.arms[1].rotation = Vector3(-1.5,-.2,.9)
			s.arms[0].rotation = Vector3(-1.5,.2,-.9)
		1:
			s.arms[1].rotation = Vector3(-1.6,0,0)
			s.arms[0].rotation = Vector3(-1.3,.3,0)
			s.body.rotation.x = .5
		2:
			var down = act_beat>0
			s.arms[1].rotation = Vector3(-.5 if down else -3.0,0,0)
			s.arms[0].rotation = Vector3(-.5 if down else -2.9,0,0)
			s.body.rotation.x = .45 if down else -.3
	s.sync_rig()

func draw_arc_mesh():
	var mesh = arc.mesh
	mesh.clear_surfaces()
	var u = clampf(age/move[0],0,1) if step>=0 else 1.0
	arc.visible = step>=0 and u>.1
	if not arc.visible: return
	var origin = game.player.position+Vector3.UP*(1.0+game.spirit.position.y)
	var facing = game.spirit.facing
	var reach = move[2]+game.saga.reach_bonus()*.8
	var half = minf(move[3],2.9)
	var head = smoothstep(.08,.5,u)
	var alpha = 1.0-smoothstep(.5,1.0,u)
	var tint = Color(Map.COLORS[game.element]).lerp(Color(Map.GOLD),.45 if stance==3 else .1)
	# Three bands: a soft tail, a body in the school's colour, a white hot rim.
	var bold = 1.0 if game.saga.active else .8
	for ring in [[.28,.66,0.0,.72,tint.darkened(.12),tint],[.66,.9,.72,1.0,tint,Color("fffdf2")],[.9,1.08,1.0,0.0,Color("fffdf2"),tint]]:
		sweep_band(mesh,ring,origin,facing,reach,half,head,alpha*bold)

func sweep_band(mesh,ring,origin,facing,reach,half,head,alpha):
	# Tip the rim up so a flat cut still reads from behind the hero.
	var lift = 0.0 if stance==3 else 1.05
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var steps = 22
	for i in steps+1:
		var t = float(i)/steps
		var sweep = lerpf(-half,half,t*head)*(1 if stance in [0,2,5] else -1)
		var dir = facing.rotated(Vector3.UP,-sweep)
		var y = Vector3.UP*(.5-1.0*t if stance==0 else (-.45+.9*t if stance==1 else 0.0))
		if stance==3:
			var a = lerpf(-1.9,.72,t*head)
			dir = facing*cos(a)-Vector3.UP*sin(a)
			y = facing.cross(Vector3.UP)*.16
		if stance==4:
			dir = facing
			y = facing.cross(Vector3.UP)*lerpf(-.42,.42,t)*(1.15-head*.6)
		var strength = alpha*smoothstep(0,.55,t)
		if stance==4: strength = alpha*sin(PI*t)
		for side in 2:
			mesh.surface_set_color(Color(ring[4+side],strength*ring[2+side]))
			mesh.surface_add_vertex(origin+dir*reach*ring[side]+y+Vector3.UP*((ring[side]-.4)*lift))
	mesh.surface_end()
