extends Node3D
## The sculpted body of an hour's champion. It takes the place of the sentry
## rig and acts out whatever the fight underneath is doing.
const Cast = preload("res://game/saga_cast.gd")
const LOOKS = {"The Second Hand":["second",1.35],"The Gnomon":["gnomon",1.08],"The Hush":["hush",1.14],"The Procession":["procession",1.06],"The Minute Hand":["minute",1.36],"The Omission":["omission",1.12],"The Hour Hand":["hour",1.5]}
# The ones that do not trouble the ground.
const AFLOAT = ["hush","omission","minute","hour"]
var mood = ""
var pose = ""
var talking = 0
var who = ""
var foe
var game
var colour = 0
var body
var size = 1.0
var clock = 0.0
var stride = 0.0
var previous
var joints = {}
var rests = {}
var turns = {}
var speeds = {}
var ember = 1.0
var skins = []
var rocked = Vector3.ZERO
var posture = Vector3.ZERO
var rocked_speed = Vector3.ZERO
var gathered = 0.0
var was_casting = false
var act = preload("res://game/gravitas.gd").new()
var leaving = -1.0
var arrive = 0.0
var proud = 0.0
const MENDING = 1.5
var sinew = preload("res://game/sinew.gd").new()

func setup(actor,title):
	foe = actor
	game = actor.game
	colour = actor.affinity
	who = LOOKS[title][0]
	size = LOOKS[title][1]
	body = load("res://art/story/boss_%s.glb"%who).instantiate()
	add_child(body)
	for n in body.find_children("*","Node3D",true,false):
		joints[String(n.name)] = n
		rests[String(n.name)] = n.position
		if n is MeshInstance3D:
			n.material_override = Cast.skin()
			n.lod_bias = Cast.DETAIL
			skins.append(n)
	sinew.wear("boss_"+who,joints)
	# Found now, while everybody is looking at the entrance, not at the last blow.
	if foe.game and foe.game.flair:
		foe.game.flair.wreck.cut("boss_"+who)
		if foe.game.saga.active: assemble()

# Nobody walks in. What was left of it on the last time round gets up.
func assemble():
	body.scale = Vector3.ONE*size
	if not foe.game.flair.wreck.gather("boss_"+who,joints,MENDING,self,{"ring":2.5*size**.5,"floor":foe.position.y}): return
	arrive = MENDING
	body.visible = false
	foe.game.sound.cue_at("rise",foe.position,.5,-5)

func whole():
	body.visible = true
	var fx = foe.game.flair
	fx.wreck.settle(self)
	foe.flash = .14
	pose = "cheer"
	proud = 1.0
	fx.wave(foe.position,fx.HOT[colour],6.4,.5)
	fx.wreck.kicked = 0
	fx.wreck.kick(foe.position,2.0)
	fx.puff(foe.position,12,5.5,"e6dce8",.6)
	foe.game.sound.cue_at("slam",foe.position,.7,-3)
	if not foe.game.camera.still_view: foe.game.camera.shake = maxf(foe.game.camera.shake,.16)

func jolt(dir,amount): rocked_speed += dir.rotated(Vector3.UP,-foe.rotation.y)*amount*6.5

func bend(id,rot,shift=Vector3.ZERO,soft=11.0):
	if not joints.has(id): return
	# Limbs swing on springs, so a blow follows through; clockwork does not.
	var held = turns.get(id,Vector3.ZERO)
	if soft>=60: held = rot
	else:
		var v = speeds.get(id,Vector3.ZERO)
		for i in 2:
			v += ((rot-held)*soft*soft*1.5-v*soft*1.45)/120.0
			held += v/120.0
		speeds[id] = v
	turns[id] = held
	joints[id].rotation = held
	joints[id].position = rests[id]+shift

func tick(dt,_gap=Vector3.ZERO):
	clock += dt
	if arrive>0:
		arrive -= dt
		if arrive<=0: whole()
	# It has manners: nothing begins while it is being looked at.
	if arrive>0 or proud>0 or foe.game.camera.sitter: foe.timer = maxf(foe.timer,.6)
	if proud>0:
		proud -= dt
		if proud<=0: pose = ""
	act.tick(foe,dt)
	var own = act.weight
	var at = foe.position
	if previous==null: previous = at
	var pace = clampf(Vector2(at.x-previous.x,at.z-previous.z).length()/maxf(.001,dt*3),0,1)
	previous = at
	stride += dt*(2+9*pace)
	var ready = foe.ready_blend if foe.state=="tell" else 0.0
	var rush = foe.state=="charge"
	var cast = clampf(foe.release/.29,0,1)
	var hurt = foe.stagger>0 or foe.stun>0
	var dizzy = foe.dazed>0
	var spent = foe.guardian!=null and foe.guardian.open_now()
	var anger = foe.phase*.5
	var step = sin(stride)
	var hover = .35+.16*sin(clock*2.1) if who in AFLOAT else 0.0
	if dizzy or spent: hover = 0
	var squash = .09*ready-.08*float(rush)-.12*cast+.016*sin(clock*2.4)
	if foe.flash>0: squash += .07*sin(foe.flash/.14*PI)
	squash = lerpf(squash,act.squash,own)
	body.scale = body.scale.lerp(Vector3(1+squash,1-squash,1+squash)*size,.4)
	body.position = Vector3(0,hover+.07*absf(step)*pace,0)+act.shift*own
	var lean = Vector3(-.2*ready+.34*float(rush)+.22*cast+(.3 if dizzy else 0.0),0,.035*sin(clock*1.6)+(.15*sin(clock*4) if dizzy else 0.0)+(.09*sin(clock*34) if hurt else 0.0))
	rocked_speed += (-rocked*150.0-rocked_speed*11.0)*minf(dt,.03)
	rocked = (rocked+rocked_speed*minf(dt,.03)).limit_length(.32)
	var brink = smoothstep(.72,1.0,1-foe.timer/maxf(.01,foe.windup)) if foe.state=="tell" else 0.0
	lean += Vector3(-.1*brink,0,.03*brink*sin(clock*64))
	lean = lean.lerp(act.lean,own)
	posture = Vector3(lerpf(posture.x,lean.x,.3),lean.y if own>.99 and act.last==act.WHEEL and act.after>0 else lerp_angle(posture.y,lean.y,.3),lerpf(posture.z,lean.z,.3))
	body.rotation = posture+Vector3(rocked.z,0,-rocked.x)*.55
	show_strain(dt,ready,cast)
	ember = move_toward(ember,1.0+2.4*ready+.7*anger if not dizzy and not spent else .3,dt*12)
	for skin in skins:
		skin.set_instance_shader_parameter("flash",maxf(clampf(foe.flash/.14,0,1),.26*brink*(.75+.25*sin(clock*34))))
		if skin==joints.get("head_mesh"): skin.set_instance_shader_parameter("ember",ember)
	var nod = Vector3(.07*sin(clock*1.9)-.16*ready,.14*sin(clock*.9),.05*sin(clock*1.4))
	if spent: nod = Vector3(.42+.10*sin(clock*5.4),.12*sin(clock*1.7),0)
	if dizzy: nod = Vector3(.35,.3*sin(clock*5),.25*cos(clock*5))
	if talking: nod.x += .1*sin(clock*13)
	bend("head",nod)
	bend("jaw",Vector3(.0,0,.04*sin(clock*21)*float(rush or ready>.2)),Vector3(0,-.07*(ready+cast+float(talking!=0)*absf(sin(clock*9))),0))
	bend("key",Vector3(0,0,turns.get("key",Vector3.ZERO).z+.03+.24*ready+.12*float(rush)+anger*.03),Vector3.ZERO,60)
	bend("hand",Vector3(0,0,-clock*(.8+anger*3+9*ready)) ,Vector3.ZERO,60)
	var snip = .42+.16*sin(clock*2.2) if ready<=0 else lerpf(.5,.95,ready)
	if cast>0: snip = 0.0
	bend("blade_a",Vector3(0,-snip*.5,0),Vector3.ZERO,30)
	bend("blade_b",Vector3(0,snip*.5,0),Vector3.ZERO,30)
	bend("hem",Vector3(.05*sin(clock*1.7)-.12*pace,.12*sin(clock*.8),.05*cos(clock*1.4)))
	for s in [-1,1]:
		var k = "_l" if s>0 else "_r"
		if who=="procession": bend("foot"+k,Vector3(.05*sin(stride*4+s),0,0),Vector3(0,.05*absf(sin(stride*3+s))*pace,0))
		else: bend("foot"+k,Vector3(s*step*.6*pace,0,0),Vector3(0,maxf(0,s*step)*.2*pace,0))
		var arm = Vector3(-s*step*.4*pace+.05*sin(clock*2+s),0,s*(.07+.05*sin(clock*2.2)))
		if dizzy: arm = Vector3(.2,0,s*.1)
		elif ready>0: arm = Vector3(-2.7*ready,0,s*(.45+.25*brink)) if who!="procession" or s==(1 if foe.attack_index%2 else -1) else Vector3(-.6*ready,0,s*.5)
		elif cast>0: arm = Vector3(-.35,0,-s*.25)
		elif rush: arm = Vector3(-1.5,0,s*.3) if who!="procession" else Vector3(.7,0,s*.9)
		elif pose=="cheer" or pose=="point": arm = Vector3(-1.9,0,s*.35)
		arm = arm.lerp(act.arms[(s+1)/2],own)
		bend("arm"+k,arm,Vector3.ZERO,26.0 if own>.3 else 11.0)
		var beat = sin(clock*(3.6 if not rush else 14.0))
		var fold = .62 if dizzy or spent else 0.0
		bend("wing"+k,Vector3(0,s*(.32*beat+.3*ready),s*(.13*beat+.3*ready-fold)),Vector3.ZERO,30)
		bend("tip"+k,Vector3(0,s*(.36*sin(clock*(3.6 if not rush else 14.0)-.9)+.25*ready),s*(.1*beat-.2*ready-fold*.5)),Vector3.ZERO,30)
		var i = 1 if s>0 else 0
		sinew.fold[1-i] = .16+.75*smoothstep(.2,1.4,absf(turns["arm"+k].x))*(1-cast)+.25*absf(step)*pace
	sinew.tick(dt)

# How far into its leave a champion comes to pieces.
const BREAK = .74

# Beaten: it winds down, forgets what it was holding, and lets every second go.
func leave(dt):
	leaving += dt
	clock += dt
	var t = leaving/1.7
	var fall = smoothstep(.12,.55,t)
	body.rotation = Vector3(.55*fall+.05*sin(clock*31)*(1-fall),sin(clock*6)*.35*(1-fall),.14*sin(clock*22)*(1-t))
	var gone = smoothstep(.55,BREAK,t)
	body.scale = Vector3(1+.06*fall,1-.12*fall,1+.06*fall)*size*(1+.03*gone*sin(clock*70))
	bend("head",Vector3(.5*fall,.4*sin(clock*7)*(1-fall),.25*sin(clock*5)))
	bend("jaw",Vector3.ZERO,Vector3(0,-.12,0))
	for k in ["_l","_r"]:
		var s = 1 if k=="_l" else -1
		bend("arm"+k,Vector3(-1.6*(1-fall)+.3*fall,0,s*(1.1*(1-fall)+.15)))
		bend("wing"+k,Vector3(0,0,-s*.8*fall))
	bend("key",Vector3(0,0,turns.get("key",Vector3.ZERO).z-dt*14*(1-fall)),Vector3.ZERO,60)
	bend("hand",Vector3(0,0,clock*16*(1-fall)),Vector3.ZERO,60)
	sinew.tick(dt)
	for skin in skins:
		skin.set_instance_shader_parameter("flash",.55*gone*gone)
		if skin==joints.get("head_mesh"): skin.set_instance_shader_parameter("ember",1.0-.9*fall+4.0*gone)
	var fx = game.flair
	if randf()<dt*26:
		var a = randf()*TAU
		fx.add(fx.BEAD,global_position+Vector3(cos(a)*.9,randf_range(.4,2.4),sin(a)*.9),"9fe8ff",.17,.9,Vector3(cos(a)*1.4,2.6,sin(a)*1.4),.4,1,-1)
	if t>=BREAK:
		fx.wreck.fall_apart("boss_"+who,joints,size,Vector3.ZERO,global_position*Vector3(1,0,1)+Vector3.UP*fx.game.player.position.y,{"life":fx.wreck.LINGER,"force":1.35})
		fx.quake(global_position,colour,1.2)
		fx.puff(global_position,14,5.0,"f4e6da",.7)
		fx.flash(global_position+Vector3.UP,Color("fff0c8"),3.4,.35)
		game.sound.cue_at("crack",global_position,.6,-3)
		game.sound.cue_at("open",global_position,.55,-8)
		queue_free()
		return false
	return true

# Strength gathers at the chest, leaves with the blow, and boils off a
# champion who has lost patience.
func show_strain(dt,ready,cast):
	var fx = foe.game.flair
	if fx==null or foe.hp<=0: return
	var at = foe.position+Vector3.UP*2.1*size
	if ready>.2:
		gathered += dt
		if gathered>.03:
			gathered = 0.0
			var a = randf()*TAU
			var out = Vector3(cos(a),randf_range(-.7,.9),sin(a))*2.9
			fx.add(fx.BEAD,at+out,fx.HOT[foe.affinity],.13,.34,-out*2.9,.35,0)
	var casting = cast>0
	if casting and not was_casting:
		fx.wave(foe.position,fx.HOT[foe.affinity],6.2,.44)
		fx.add(fx.STAR,at+Vector3.BACK.rotated(Vector3.UP,foe.rotation.y)*1.1,"fff4dc",1.5,.2,Vector3.ZERO,1.4,0)
		fx.puff(foe.position,8,4.6,"f4e6da",.5)
		fx.flash(at,fx.HOT[foe.affinity],1.8,.22)
		foe.game.camera.punch(Vector3.DOWN,.35)
	was_casting = casting
	if foe.phase>0 and randf()<dt*(3.0+3.0*foe.phase):
		var a = randf()*TAU
		fx.add([fx.FLAME,fx.BEAD,fx.LEAF,fx.CURL][foe.affinity],foe.position+Vector3(cos(a)*1.1,randf_range(.5,2.6)*size,sin(a)*1.1),fx.HOT[foe.affinity],randf_range(.14,.26),.7,Vector3.UP*1.7,.4,1,0)
	fx.watch(foe,2.5*size,.95,2.0)
