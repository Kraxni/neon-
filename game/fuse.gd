extends "res://game/keeper.gd"
## Fusewicks run at the player and go off. A blade stroke bats them away,
## lit, into whoever is standing on the far side.
const Cast = preload("res://game/saga_cast.gd")
const FUSE = 1.25
const BLAST = 2.7
var fuse = -1.0
var joints = {}
var flying = 0.0
var heading = Vector3.ZERO
var flame
var shell
var soles = [null,null]
var sinew = preload("res://game/sinew.gd").new()

func build(world,index,type,element,p):
	super.build(world,index,type,element,p)
	maximum = 30
	hp = 30
	radius = .58
	for n in body.get_children(): n.visible = false
	shell = load("res://art/story/foe_fuse.glb").instantiate()
	body.add_child(shell)
	shell.position = Vector3.DOWN*.8
	shell.scale = Vector3.ONE*1.2
	for n in shell.find_children("*","Node3D",true,false):
		joints[String(n.name)] = n
		if n is MeshInstance3D: n.material_override = Cast.skin()
		match String(n.name):
			"flame": flame = n
			"foot_l": soles[1] = n
			"foot_r": soles[0] = n
	sinew.wear("foe_fuse",joints)

func guarded(): return false

func interrupt(_answered=false): pass

func swat(dir):
	flying = .75
	heading = dir
	fuse = .75
	flash = .14
	game.sound.cue_at("plate",position,1.35,-5)
	game.burst(position+Vector3.UP*.7,"ffd27a",14,3)
	return true

func blasted(_power,_dir): fuse = .2 if fuse<0 else minf(fuse,.2)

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
	if game.flair: game.flair.wreck.fall_apart("foe_fuse",joints,1.0,Vector3.ZERO,position*Vector3(1,0,1)+Vector3.UP*game.player.position.y,{"force":1.9,"life":1.5})
	if not game.camera.still_view: game.camera.shake = maxf(game.camera.shake,.12)
	for foe in game.battle.enemies:
		if foe==self or foe.hp<=0: continue
		if game.saga.outing: game.saga.outing.struck("blast")
		var gap = Map.flat(foe.position-position)
		if gap.length()>BLAST+foe.radius: continue
		foe.blasted(70 if batted else 34,gap.normalized())
	if not batted: game.test_low(1.6,position,BLAST,INF,0.0,self)

func step(dt,others):
	animate(dt)
	flame.scale = Vector3.ONE*(1.05+.3*sin(elapsed*31))*(1.6 if fuse>=0 else 1.0)
	pulse.visible = false
	shell.rotation.z = .16*sin(elapsed*11)
	for i in 2:
		if soles[i]: soles[i].rotation.x = .9*sin(elapsed*22+PI*i)
	shell.rotation.x = 0.0
	sinew.tick(dt)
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
		if not trace.visible or Map.flat(trace.start-position).length_squared()>.01: trace.disc(stage,position,BLAST)
		trace.sweep(1-fuse/FUSE)
		if fuse<=0: explode()
		return
	if gap.length()<1.9 and game.saga.turns.may(self):
		fuse = FUSE
		game.sound.cue_at("warn",position,1.7,-8)
		return
	if gap.length()>1.7: push(gap.normalized()*dt*3.7)
	for other in others:
		if other==self: continue
		var apart = Map.flat(position-other.position)
		if apart.length()<radius+other.radius+.3: push(apart.normalized()*dt*2.5)
