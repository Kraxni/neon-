extends Node3D
## The Bellblade. Four grounded strokes, a dash thrust, a plunge from the air
## and a parry all share one hit test, so every target and prop reacts alike.
const Map = preload("res://game/chart.gd")
# duration, contact time, reach, half arc in radians, power, forward step
const STROKES = [
	[.29,.09,2.35,1.25,15,1.7],
	[.27,.08,2.35,1.25,16,1.7],
	[.36,.12,2.55,PI,17,.9],
	[.50,.20,3.05,1.75,34,3.1]]
const THRUST = [.30,.05,2.9,.75,26,7.5]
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

func setup(world):
	game = world
	hand = sword(game.spirit.wrists[1],Vector3(0,-.12,.1))
	hand.rotation = Vector3(1.75,0,0)
	sheath = sword(game.spirit.body,Vector3(.05,1.02,-.36))
	sheath.rotation = Vector3(0,0,2.45)
	arc = MeshInstance3D.new()
	arc.mesh = ImmediateMesh.new()
	arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arc_paint = StandardMaterial3D.new()
	arc_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	arc_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arc_paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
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

func reset():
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
	return step>=0 or plunging

# Weight on the feet while the blade is moving.
func pace():
	if plunging: return .25
	return .42 if step>=0 else 1.0

func press():
	if plunging: return
	drawn = 2.6
	game.battle.cancel_charge()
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
	if game.dash>0:
		step = 1
		move = THRUST
	else:
		step = (step_after()+1)%4
		move = STROKES[step]
	var foe = target()
	if foe: game.spirit.facing = Map.flat(foe.position-game.player.position).normalized()
	game.sound.cue("dash",[1.5,1.65,1.4,1.1][step],-17)

var last = -1
func step_after():
	return last if chain>0 else -1

func target():
	if game.battle.locked: return game.battle.locked if is_instance_valid(game.battle.locked) else null
	var best = null
	var score = 4.6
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
	if step<0 or age>move[1]+.09: return Vector3.ZERO
	var foe = target()
	if foe and Map.flat(foe.position-game.player.position).length()<foe.radius+.95: return Vector3.ZERO
	return game.spirit.facing*move[5]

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
		if source.is_husk(): source.interrupt()
		elif source.guardian: source.guardian.interrupt(source.weak,true)
		if Map.flat(source.position-game.player.position).length()>3.2:
			# A turned shot flies home.
			var dir = Map.flat(source.position-game.player.position).normalized()
			game.battle.bolt(p,dir,game.element,false,0.0,source)
			game.battle.shots.back().power = 1.8
	game.saga.on_parry()
	return true

func contact(center,reach,half,power,finisher):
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
		if foe.has_method("swat") and foe.swat(dir):
			hits += 1
			continue
		foe.take_hit(roundi(power*(1.35 if game.battle.counter>0 else 1.0))+game.battle.mark_hit(foe,el),el,dir)
		if foe.is_husk() and is_instance_valid(foe) and foe.hp>0: foe.push(dir*(.95 if finisher else .22))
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
	contact(p,3.1,PI,30,true)
	game.battle.pulse(p+Vector3.UP*.2,Map.GOLD,6.6)
	game.battle.pulse(p+Vector3.UP*.25,Map.COLORS[game.element],4.8)
	game.burst(p+Vector3.UP*.3,Map.COLORS[game.element],22,3.8)
	game.sound.cue("plate",.72,-7)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.11)
	game.spirit.cast_pose(3)

func tick(dt):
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
		var hits = contact(game.player.position,move[2],move[3],move[4],step==3 or move==THRUST)
		if hits>0: game.sound.cue("hit",[1.1,1.25,.95,.72][step],-10)
		if step==3 and game.saga.owns("wave"):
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

# Layered over the locomotion pose after the spirit has animated.
func pose():
	var s = game.spirit
	if plunging:
		s.arms[1].rotation = Vector3(-2.5,0,.2)
		s.arms[0].rotation = Vector3(-2.3,0,-.2)
		s.body.rotation.x = .35
		s.sync_rig()
	draw_arc_mesh()
	if step<0: return
	var u = clampf(age/move[0],0,1)
	var swing = smoothstep(0,.42,u)
	var fade = 1.0-smoothstep(.62,1.0,u)
	var arm = s.arms[1]
	match step:
		0:
			arm.rotation = arm.rotation.lerp(Vector3(-1.45,lerpf(1.5,-1.3,swing),.25),fade)
			s.body.rotation.y += lerpf(.7,-.6,swing)*fade
		1:
			arm.rotation = arm.rotation.lerp(Vector3(-1.45,lerpf(-1.4,1.4,swing),.25),fade)
			s.body.rotation.y += lerpf(-.7,.6,swing)*fade
			if move==THRUST: arm.rotation = Vector3(-1.6,0,0)
		2:
			arm.rotation = arm.rotation.lerp(Vector3(-1.5,-.2,.9),fade)
			s.rotation.y = s.face-TAU*smoothstep(0,.8,u)
		3:
			arm.rotation = arm.rotation.lerp(Vector3(lerpf(-3.0,-.55,smoothstep(.22,.55,u)),0,0),fade)
			s.arms[0].rotation = s.arms[0].rotation.lerp(Vector3(lerpf(-2.9,-.5,smoothstep(.22,.55,u)),0,0),fade)
			s.body.rotation.x += lerpf(-.35,.45,smoothstep(.22,.55,u))*fade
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
	var alpha = 1.0-smoothstep(.42,.95,u)
	var tint = Color(Map.COLORS[game.element]).lerp(Color(Map.GOLD),.45 if step==3 else .1)
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var steps = 22
	for i in steps+1:
		var t = float(i)/steps
		var sweep = lerpf(-half,half,t*head)*(1 if step in [0,2] else -1)
		var dir = facing.rotated(Vector3.UP,-sweep)
		var y = Vector3.UP*(.3-.6*t if step==0 else (-.25+.5*t if step==1 else 0.0))
		if step==3:
			var a = lerpf(-1.9,.72,t*head)
			dir = facing*cos(a)-Vector3.UP*sin(a)
			y = Vector3.ZERO
		if move==THRUST:
			dir = facing
			y = facing.cross(Vector3.UP)*lerpf(-.5,.5,t)*(1-head*.6)
		var strength = alpha*pow(t,1.4)
		mesh.surface_set_color(Color(tint,strength*.12))
		mesh.surface_add_vertex(origin+dir*reach*.42+y)
		mesh.surface_set_color(Color(tint,strength*.95))
		mesh.surface_add_vertex(origin+dir*reach+y)
	mesh.surface_end()
