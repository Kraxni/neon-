extends Node3D
## Ink on the floor. It drags at the feet, then bites whoever stays in it. Every
## school does something else to it: Fire lights it under whoever is standing
## there, Water rinses it, Nature drinks it and flowers, Wind throws it.
const Map = preload("res://game/chart.gd")
const Warning = preload("res://game/warning.gd")
const SIZE = 1.9
const LIFE = 9.0
const GRACE = .95
const MOST = 7
const FLIGHT = .7
var game
var pools = []
var drops = []
var soak = 0.0

func setup(world): game = world

func clear():
	for p in pools: p.node.queue_free()
	for d in drops:
		d.node.queue_free()
		d.mark.queue_free()
	pools.clear()
	drops.clear()
	soak = 0.0

func sheet(size,at):
	var n = MeshInstance3D.new()
	n.mesh = PlaneMesh.new()
	n.mesh.size = Vector2.ONE*size*2
	n.material_override = ShaderMaterial.new()
	n.material_override.shader = preload("res://art/spill.gdshader")
	n.material_override.set_shader_parameter("seed",randf()*TAU)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(n)
	n.position = at+Vector3.UP*(.05+.004*(pools.size()%4))
	return n

# Thrown in an arc. A ring on the floor says where it is going.
func lob(from,to,stage):
	var ball = game.kit.part(self,"PropSplash",from,Vector3.ONE*1.05,"ffffff",40) if game.saga.active else game.kit.part(self,"orb",from,Vector3(.5,.5,.5),"2438a8",.3)
	ball.rotation.y = atan2(to.x-from.x,to.z-from.z)
	var ring = Warning.new()
	add_child(ring)
	ring.disc(stage,to,SIZE)
	drops.append({"node":ball,"mark":ring,"from":from,"to":to,"age":0.0,"stage":stage})

func pour(at,size=SIZE):
	if pools.size()>=MOST: drain(0)
	pools.append({"node":sheet(size,at),"at":at,"size":size,"age":0.0,"left":LIFE,"fire":0.0,"beat":0.0})
	game.flair.puff(at,8,3.0,"5a70e0",.34)
	game.sound.cue_at("wading",at,.7,-5)

# A fire of the hero's own. It only minds the others.
func ember(at,size=1.7,seconds=2.6):
	pour(at,size)
	pools.back().fire = seconds
	pools.back().left = seconds

func drain(i):
	pools[i].node.queue_free()
	pools.remove_at(i)

func inside(p,q): return Map.flat(p.at-q).length()<p.size*.86

func wading(): return pools.any(func(p): return p.fire<=0 and p.age>.2 and inside(p,game.player.position)) and game.spirit.position.y<.35 and game.dash<=0

func drag(): return .58 if wading() else 1.0

# A stroke or a bolt reached the floor here.
func touch(center,radius,el,dir):
	var used = false
	for i in range(pools.size()-1,-1,-1):
		var p = pools[i]
		if p.fire>0 or Map.flat(p.at-center).length()>p.size+radius: continue
		used = true
		match el:
			0:
				p.fire = 2.6
				p.left = 2.6
				game.sound.cue_at("shift",p.at,.7,-6)
				game.battle.numbers.append({"pos":p.at+Vector3.UP*1.4,"text":"Lit","life":.7,"strong":true})
			1:
				game.flair.wave(p.at,"9fe8ff",p.size*1.6,.4)
				game.burst(p.at+Vector3.UP*.3,Map.COLORS[1],14,3)
				drain(i)
			2:
				for k in 6: game.battle.mote(p.at+Vector3(randf_range(-1,1),.2,randf_range(-1,1))*p.size*.6,"ffc0d8",Vector3.UP*1.4,.2,.9)
				game.saga.pay(2,p.at+Vector3.UP)
				game.sound.cue_at("seed",p.at,1.3,-8)
				drain(i)
			3:
				var way = Map.flat(dir).normalized()
				for foe in game.battle.enemies:
					var gap = Map.flat(foe.position-p.at)
					if foe.hp>0 and gap.length()<4.6 and gap.dot(way)>-.4: foe.take_hit(12,3,way)
				game.flair.sparks(p.at+Vector3.UP*.4,way+Vector3.UP*.3,12,"8fa6ff",11,.8,.09)
				drain(i)
	return used

func tick(dt):
	for i in range(drops.size()-1,-1,-1):
		var d = drops[i]
		d.age += dt
		var t = minf(1,d.age/FLIGHT)
		d.node.position = d.from.lerp(d.to,t)+Vector3.UP*2.6*sin(PI*t)
		d.node.rotation.x = -.9*cos(PI*t)
		if game.saga.active and randf()<dt*26: game.flair.add(game.flair.INK,d.node.position,"141a3c",randf_range(.06,.15),.5,Vector3(randf_range(-.8,.8),.2,randf_range(-.8,.8)),.8,1,9)
		d.mark.sweep(t)
		if t<1: continue
		pour(d.to)
		game.test_hit(d.to,1.0,1.3)
		d.node.queue_free()
		d.mark.queue_free()
		drops.remove_at(i)
	var deep = wading()
	soak = soak+dt if deep else maxf(0,soak-dt*2)
	if soak>GRACE:
		soak = .25
		game.hurt_player()
	for i in range(pools.size()-1,-1,-1):
		var p = pools[i]
		p.age += dt
		p.left -= dt
		var mat = p.node.material_override
		mat.set_shader_parameter("grown",smoothstep(0,.32,p.age)*smoothstep(0,.6,p.left))
		mat.set_shader_parameter("bite",clampf(soak/GRACE,0,1) if deep and inside(p,game.player.position) else 0.0)
		mat.set_shader_parameter("burning",smoothstep(0,.2,p.fire))
		if p.fire>0:
			p.fire -= dt
			p.beat -= dt
			if p.beat<=0:
				p.beat = .42
				for k in 3: game.flair.add(game.flair.FLAME,p.at+Vector3(randf_range(-1,1),.2,randf_range(-1,1))*p.size*.7,"ff9a3c",.5,.55,Vector3.UP*2.4,.5,2)
				for foe in game.battle.enemies:
					if foe.hp>0 and foe.lift<=.3 and inside(p,foe.position): foe.take_hit(11,0,Vector3.ZERO)
		if p.left<=0: drain(i)
