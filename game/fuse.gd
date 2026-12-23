extends "res://game/keeper.gd"
## Fusewicks run at the player and go off. A blade stroke bats them away,
## lit, into whoever is standing on the far side.
const FUSE = 1.25
const BLAST = 2.7
var fuse = -1.0
var flying = 0.0
var heading = Vector3.ZERO
var flame
var shell

func build(world,index,type,element,p):
	super.build(world,index,type,element,p)
	maximum = 30
	hp = 30
	radius = .58
	for n in body.get_children(): n.visible = false
	shell = kit.node(body,Vector3.DOWN*.18)
	kit.part(shell,"orb",Vector3.ZERO,Vector3.ONE*1.12,"2c2147")
	kit.part(shell,"hoop",Vector3.ZERO,Vector3(1.2,1.8,1.2),GOLD)
	kit.part(shell,"disc",Vector3.UP*.56,Vector3(.42,.2,.42),GOLD)
	kit.part(shell,"disc",Vector3(.05,.76,0),Vector3(.09,.34,.09),"e8d4b0",0,Vector3(0,0,-.3))
	flame = kit.part(shell,"drop",Vector3(.12,1.0,0),Vector3(.26,.42,.26),"ffb03a",1)
	for s in [-1,1]:
		kit.part(shell,"orb",Vector3(.2*s,.08,.5),Vector3(.24,.28,.1),"fff4d8",1)
		kit.part(shell,"orb",Vector3(.17*s,.07,.56),Vector3(.1,.14,.07),"2a1430")
		kit.part(shell,"bud",Vector3(.28*s,-.6,.08),Vector3(.34,.2,.46),GOLD)

func guarded(): return false

func interrupt(): pass

func swat(dir):
	flying = .75
	heading = dir
	fuse = .75
	flash = .14
	game.sound.cue_at("plate",position,1.35,-5)
	game.burst(position+Vector3.UP*.7,"ffd27a",14,3)
	return true

func take_hit(damage,el,dir):
	if hp<=0: return
	# Bolts light the fuse early instead of popping it on the spot.
	push(dir*(1.1 if el==3 else .4))
	flash = .14
	if fuse<0 or fuse>.45: fuse = .45
	game.hit_effect(position+Vector3.UP*.9,damage,el,false,get_instance_id())

func explode():
	if hp<=0: return
	hp = 0
	state = "gone"
	var batted = flying>0
	game.battle.pulse(position+Vector3.UP*.3,"ffb04a",BLAST*2.4)
	game.battle.pulse(position+Vector3.UP*.6,"fff0b0",BLAST*1.7)
	game.burst(position+Vector3.UP*.6,"ff8a3a",28,5)
	game.sound.cue_at("downbeat",position,.7,-2)
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.12)
	for foe in game.battle.enemies:
		if foe==self or foe.hp<=0: continue
		var gap = Map.flat(foe.position-position)
		if gap.length()>BLAST+foe.radius: continue
		if foe.has_method("swat"): foe.fuse = minf(foe.fuse if foe.fuse>=0 else .2,.2)
		else:
			foe.break_guard()
			foe.take_hit(70 if batted else 34,0,gap.normalized())
	if not batted and absf(game.spirit.position.y)<1.6: game.test_hit(position,BLAST,INF,0.0,self)

func step(dt,others):
	animate(dt)
	flame.scale = Vector3(.26,.42,.26)*(1+.35*sin(elapsed*31))
	shell.rotation.x = 0.0
	if hp<=0: return
	if flying>0:
		flying -= dt
		push(heading*dt*15)
		shell.rotation.x = elapsed*16
		for foe in others:
			if foe==self or foe.hp<=0: continue
			if Map.flat(foe.position-position).length()<foe.radius+radius+.1:
				flying = .1
				explode()
				return
		if flying<=0:
			flying = .1
			explode()
		return
	var gap = Map.flat(game.player.position-position)
	if gap.length()>.1: rotation.y = atan2(gap.x,gap.z)
	if fuse>=0:
		fuse -= dt
		body.scale = Vector3.ONE*(1+.17*absf(sin(fuse*(26-12*fuse))))
		tell.show()
		tell.scale = Vector3.ONE*BLAST*(1.0-.25*maxf(0,fuse))
		if fuse<=0: explode()
		return
	if gap.length()<1.9:
		fuse = FUSE
		game.sound.cue_at("warn",position,1.7,-8)
		return
	push(gap.normalized()*dt*3.7)
	for other in others:
		if other==self: continue
		var apart = Map.flat(position-other.position)
		if apart.length()<radius+other.radius+.3: push(apart.normalized()*dt*2.5)
