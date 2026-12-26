extends Node3D
## A round deck that goes somewhere while the fight is on. The deck itself
## stands still in an empty corner of the sky and the hour rushes past it, so
## everything the battle knows about arenas stays true.
const Map = preload("res://game/chart.gd")
const O = Vector3(420,0,0)
var w
var saga
var game
var kit
var id = ""
var kind = ""
var arena = null
var shore = Vector3.ZERO
var item = null
var bits = []
var age = 0.0
var wait = 0.0
var ending = 0.0
var hazard = null
var pull = 0.0
var player = null
var hits = 0

func setup(world,kind_name,tag,ring,from,to,text):
	w = world
	saga = w.saga
	game = w.game
	kit = w.kit
	kind = kind_name
	id = tag
	arena = ring
	shore = O+to
	w.add_child(self)
	w.voyages.append(self)
	item = w.prop("mount",O+from,{"ride":self,"id":tag,"text":text})
	var small = Node3D.new()
	add_child(small)
	small.position = O+from+Vector3(0,.02,-1.6)
	piece(small,"RideTurntable" if kind=="traffic" else "RideLiftdeck",Vector3.ZERO,Vector3(1.9,5,1.9))
	var ink = preload("res://game/inlay.gd").new()
	ink.ring(1.66,.03,"b79c63",true)
	ink.sign_(3 if kind=="traffic" else 0,Vector2.ZERO,.62,"b79c63")
	ink.lay(small,Vector3.UP*.012)
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(tag)
	var c = arena.center
	for i in 54:
		var n = Node3D.new()
		add_child(n)
		var p = Vector3.ZERO
		var rate = 0.0
		if kind=="traffic":
			var side = 1 if i%2 else -1
			p = Vector3(side*rng.randf_range(13,46),rng.randf_range(-13,9),lerpf(-95,50,i/54.0))
			match i%6:
				0,1:
					p.x = side*12.5
					p.y = -.5
					piece(n,"RideLamppost",Vector3.ZERO,1.35,Vector3(0,PI if side>0 else 0.0,0))
				2: piece(n,"RideThunder",Vector3.ZERO,rng.randf_range(2.2,4.4))
				3: piece(n,w.land+"Far%d"%(i%4),Vector3.ZERO,rng.randf_range(1.0,1.7),Vector3(0,rng.randf()*TAU,0))
				4: piece(n,"RideBrolly",Vector3.ZERO,rng.randf_range(1.2,2.0),Vector3(rng.randf_range(-.8,.8),0,rng.randf_range(-.8,.8)))
				5:
					piece(n,w.land+"IsleF",Vector3.ZERO,rng.randf_range(2.4,5.0))
					piece(n,w.land+"Decor%d"%(i%6),Vector3.UP*.1,rng.randf_range(1.2,2.0))
			if i%6==4: rate = rng.randf_range(-1.5,1.5)
		else:
			var a = i*2.399
			var d = [16.5,17.5,21,15.0][i%4]+rng.randf_range(0,4)
			p = Vector3(sin(a)*d,lerpf(-52,62,i/54.0),cos(a)*d)
			if i%4<2:
				piece(n,"RideCog",Vector3.ZERO,Vector3(1,1.5,1)*rng.randf_range(3.2,6.2),Vector3(PI/2,a,0))
				rate = rng.randf_range(.3,.7)*(1 if i%3 else -1)
			elif i%4==2: piece(n,w.land+"Far%d"%(i%4),Vector3.ZERO,rng.randf_range(1.0,1.6),Vector3(0,a+PI,0))
			else: piece(n,"RideWeight",Vector3.ZERO,rng.randf_range(1.4,2.2),Vector3(0,a,0))
		n.position = c+p
		bits.append({"node":n,"p":p,"rate":rate})
	if kind=="lift":
		for i in 4:
			var a = TAU*(i+.5)/4
			for k in [-1,1]: kit.part(self,"box",c+Vector3(sin(a)*(arena.radius+.7)+k*.16,24,cos(a)*(arena.radius+.7)),Vector3(.1,52,.22),"d8ad6a",0).visibility_range_end = 200
	if kind=="traffic":
		hazard = Node3D.new()
		add_child(hazard)
		piece(hazard,"RideBarrier",Vector3.ZERO,Vector3(34,2.4,2.4))
		for k in [-1,1]: piece(hazard,"RideStopper",Vector3(k*(arena.radius+2.4),-1.3,0),1.2)
	else:
		hazard = Node3D.new()
		add_child(hazard)
		piece(hazard,"RideWeight",Vector3.ZERO,1.5)
		pull = 0
	hazard.hide()

func board():
	if saga.has(id): return ashore()
	game.fading = .5
	game.sound.cue("open",.9,-6)
	saga.place_hero(arena.center+Vector3(0,0,arena.radius-2.4))
	game.speed = Vector3.ZERO
	game.camera.heading = 0
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()
	wait = 5.0
	hits = 0
	if player==null and not game.sound.silent_driver:
		player = AudioStreamPlayer.new()
		add_child(player)
		player.stream = load("res://audio/story/%s.wav"%("rush" if kind=="traffic" else "rumble"))
		player.volume_db = -15+game.sound.gain_db(game.sound.effects_level)
		player.play()

func leave():
	if player: player.queue_free()
	player = null
	hazard.hide()
	pull = 0
	ending = 0

func here(): return Map.flat(game.player.position-arena.center).length()<arena.radius+4

func tick(dt):
	if not here():
		if player: leave()
		visible = Map.flat(game.player.position-item.p).length()<70
		return
	visible = true
	dt *= saga.flow()
	age += dt
	var c = arena.center
	for q in bits:
		if kind=="traffic":
			q.p.z += dt*27
			if q.p.z>52: q.p.z -= 147
		else:
			q.p.y -= dt*13
			if q.p.y<-52: q.p.y += 114
		q.node.position = c+q.p
		if q.rate!=0: q.node.get_child(0).rotate_object_local(Vector3.UP,dt*q.rate)
	if int(age*34)!=int((age-dt)*34):
		var way = Vector3(0,0,30) if kind=="traffic" else Vector3(0,-22,0)
		var a = randf()*TAU
		var from = c+(Vector3(randf_range(-14,14),randf_range(.5,7),-24) if kind=="traffic" else Vector3(sin(a)*13,20,cos(a)*13))
		game.flair.add(game.flair.LINE,from,"dfe8ff" if kind=="traffic" else "ffe8c0",.05,1.1,way,.3,.1,0,20)
	if not game.camera.still_view and game.mode=="play": game.camera.shake = maxf(game.camera.shake,.012)
	if saga.arena==arena: danger(dt)
	elif saga.has(id) and game.mode=="play":
		hazard.hide()
		ending += dt
		if ending>1.9: ashore()

func danger(dt):
	wait -= dt
	var c = arena.center
	if kind=="traffic":
		# A low bridge. Jump it; whoever does not duck is swept off their feet.
		if wait>0:
			hazard.hide()
			return
		if not hazard.visible:
			hazard.show()
			hazard.position = c+Vector3(0,.95,-46)
			game.shout("Jump!",1.5)
			game.sound.cue("warn",.9,-2)
			for foe in game.battle.enemies: foe.set_meta("swept",false)
		var was = hazard.position.z-c.z
		hazard.position.z += dt*19
		var z = hazard.position.z-c.z
		if z>-20 and int(age*12)!=int((age-dt)*12):
			for k in 5: game.flair.add(game.flair.LINE,c+Vector3((k-2)*3.2,.15,z+9),"ff7b6e",.05,.3,Vector3.ZERO,1,0,0,9)
		var hero = game.player.position.z-c.z
		if was<=hero+.35 and z>=hero-.35 and game.spirit.position.y<.72: 
			if game.invincible<=0 and game.dash<=0:
				hits += 1
				game.hurt_player(Vector3.BACK)
		for foe in game.battle.enemies.duplicate():
			if is_instance_valid(foe) and foe.hp>0 and not foe.get_meta("swept",true) and z>=foe.position.z-c.z:
				foe.set_meta("swept",true)
				foe.take_hit(34,foe.weak,Vector3.BACK)
		if z>42:
			hazard.hide()
			wait = randf_range(6.0,8.5)
	else:
		# Something above has come loose. The floor shows where.
		if wait>0: return
		if pull==0:
			var h = Map.flat(game.player.position-c).limit_length(arena.radius-2)
			hazard.position = c+h+Vector3.UP*24
			hazard.show()
			pull = .001
			game.sound.cue("warn",.8,-4)
			if hazard.get_child_count()<2:
				var ring = kit.part(hazard,"thread",Vector3.ZERO,Vector3(4.6,8,4.6),"ff7b6e",1)
				ring.top_level = true
			hazard.get_child(1).global_position = c+h+Vector3.UP*.14
			hazard.get_child(1).show()
		pull += dt
		var ring = hazard.get_child(1)
		ring.scale = Vector3(4.6,8,4.6)*(.4+.6*minf(1,pull/1.25))
		ring.scale.y = 8
		var y = 24*(1-pow(minf(1,pull/1.25),2.6))
		var was_up = hazard.position.y>c.y+.3
		hazard.position.y = c.y+y if pull<2.1 else c.y-9*pow(pull-2.1,2)
		if was_up and hazard.position.y<=c.y+.3:
			var p = hazard.position
			game.sound.cue("plate",.45,3)
			game.camera.shake = maxf(game.camera.shake,.2)
			game.flair.puff(p,12,5.0,"fff0dc",.7)
			game.battle.pulse(p+Vector3.UP*.2,"ffae89",9.0)
			ring.hide()
			if Map.flat(game.player.position-p).length()<2.3 and game.spirit.position.y<1.6 and game.invincible<=0 and game.dash<=0:
				hits += 1
				game.hurt_player(Map.flat(p-game.player.position))
			for foe in game.battle.enemies.duplicate():
				if is_instance_valid(foe) and foe.hp>0 and Map.flat(foe.position-p).length()<2.6: foe.take_hit(46,foe.weak,Map.flat(foe.position-p).normalized())
		if pull>3.0:
			hazard.hide()
			ring.hide()
			pull = 0
			wait = randf_range(4.5,6.5)

func ashore():
	leave()
	game.fading = .5
	game.sound.cue("open",1.2,-6)
	saga.place_hero(w.nearest(w.footing(shore,shore.y+.3),shore,.9))
	game.speed = Vector3.ZERO
	game.camera.follow(.01,game.player.position,0,false,false,true)
	game.camera.reset_physics_interpolation()
	saga.earn(id+"_ashore","")

func piece(parent,mesh,p=Vector3.ZERO,size=Vector3.ONE,rot=Vector3.ZERO):
	var n = kit.part(parent,mesh,p,size if size is Vector3 else Vector3.ONE*size,"ffffff",40,rot)
	n.visibility_range_end = 140
	return n
