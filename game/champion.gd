extends Node3D
## The sculpted body of an hour's champion. It takes the place of the sentry
## rig and acts out whatever the fight underneath is doing.
const Cast = preload("res://game/saga_cast.gd")
const LOOKS = {"The Overwinder":["overwinder",1.12],"The Hushkeeper":["hushkeeper",1.12],"Old Rush Hour":["rushhour",1.1],"The Unfiled":["unfiled",1.12]}
var mood = ""
var pose = ""
var talking = 0
var who = ""
var foe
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
var rocked_speed = Vector3.ZERO
var gathered = 0.0
var was_casting = false

func setup(actor,title):
	foe = actor
	who = LOOKS[title][0]
	size = LOOKS[title][1]
	body = load("res://art/story/boss_%s.glb"%who).instantiate()
	add_child(body)
	for n in body.find_children("*","Node3D",true,false):
		joints[String(n.name)] = n
		rests[String(n.name)] = n.position
		if n is MeshInstance3D:
			n.material_override = Cast.skin()
			skins.append(n)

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
	var anger = foe.phase*.5
	var step = sin(stride)
	var hover = .35+.16*sin(clock*2.1) if who in ["hushkeeper","unfiled"] else 0.0
	if dizzy: hover = 0
	var squash = .09*ready-.08*float(rush)-.12*cast+.016*sin(clock*2.4)
	if foe.flash>0: squash += .07*sin(foe.flash/.14*PI)
	body.scale = body.scale.lerp(Vector3(1+squash,1-squash,1+squash)*size,.4)
	body.position.y = hover+.07*absf(step)*pace
	var lean = Vector3(-.2*ready+.34*float(rush)+.22*cast+(.3 if dizzy else 0.0),0,.035*sin(clock*1.6)+(.15*sin(clock*4) if dizzy else 0.0)+(.09*sin(clock*34) if hurt else 0.0))
	rocked_speed += (-rocked*150.0-rocked_speed*11.0)*minf(dt,.03)
	rocked = (rocked+rocked_speed*minf(dt,.03)).limit_length(.32)
	var brink = smoothstep(.72,1.0,1-foe.timer/maxf(.01,foe.windup)) if foe.state=="tell" else 0.0
	lean += Vector3(-.1*brink,0,.03*brink*sin(clock*64))
	body.rotation = body.rotation.lerp(lean,.2)+Vector3(rocked.z,0,-rocked.x)*.55
	show_strain(dt,ready,cast)
	ember = move_toward(ember,1.0+2.4*ready+.7*anger if not dizzy else .3,dt*12)
	for skin in skins:
		skin.set_instance_shader_parameter("flash",clampf(foe.flash/.14,0,1))
		if skin.get_parent()==joints.get("head"): skin.set_instance_shader_parameter("ember",ember)
	var nod = Vector3(.07*sin(clock*1.9)-.16*ready,.14*sin(clock*.9),.05*sin(clock*1.4))
	if dizzy: nod = Vector3(.35,.3*sin(clock*5),.25*cos(clock*5))
	if talking: nod.x += .1*sin(clock*13)
	bend("head",nod)
	bend("jaw",Vector3(.0,0,.04*sin(clock*21)*float(rush or ready>.2)),Vector3(0,-.07*(ready+cast+float(talking!=0)*absf(sin(clock*9))),0))
	bend("key",Vector3(0,0,turns.get("key",Vector3.ZERO).z+.03+.24*ready+.12*float(rush)+anger*.03),Vector3.ZERO,60)
	bend("hand",Vector3(0,0,-clock*(.8+anger*3+9*ready)) ,Vector3.ZERO,60)
	bend("hem",Vector3(.05*sin(clock*1.7)-.12*pace,.12*sin(clock*.8),.05*cos(clock*1.4)))
	for s in [-1,1]:
		var k = "_l" if s>0 else "_r"
		if who=="rushhour": bend("foot"+k,Vector3(.05*sin(stride*4+s),0,0),Vector3(0,.05*absf(sin(stride*3+s))*pace,0))
		else: bend("foot"+k,Vector3(s*step*.6*pace,0,0),Vector3(0,maxf(0,s*step)*.2*pace,0))
		var arm = Vector3(-s*step*.4*pace+.05*sin(clock*2+s),0,s*(.07+.05*sin(clock*2.2)))
		if dizzy: arm = Vector3(.2,0,s*.1)
		elif ready>0: arm = Vector3(-2.7*ready,0,s*(.45+.25*brink)) if who!="rushhour" or s==(1 if foe.attack_index%2 else -1) else Vector3(-.6*ready,0,s*.5)
		elif cast>0: arm = Vector3(-.35,0,-s*.25)
		elif rush: arm = Vector3(-1.5,0,s*.3) if who!="rushhour" else Vector3(.7,0,s*.9)
		elif pose=="cheer" or pose=="point": arm = Vector3(-1.9,0,s*.35)
		bend("arm"+k,arm,Vector3.ZERO,24.0 if cast>0 or rush else 11.0)
		var beat = sin(clock*(3.6 if not rush else 14.0))
		var fold = .62 if dizzy else 0.0
		bend("wing"+k,Vector3(0,s*(.32*beat+.3*ready),s*(.13*beat+.3*ready-fold)),Vector3.ZERO,30)
		bend("tip"+k,Vector3(0,s*(.36*sin(clock*(3.6 if not rush else 14.0)-.9)+.25*ready),s*(.1*beat-.2*ready-fold*.5)),Vector3.ZERO,30)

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
