extends Node3D
## The forge gives each restored flower a second specialization. The
## projectiles remember their cast, even when the player attunes mid-flight.
const Map = preload("res://game/chart.gd")
const FUSE = .72
const WARD = 4.5
const FLOWER = 8.
var game
var battle
var charge_ring
var shutter
var bud
var flame
var flower
var fuse = 0.
var ward = 0.
var garden = 0.
var spent = false
var clock = 0.

func setup(owner_game):
	game = owner_game
	battle = game.battle
	var k = game.kit
	charge_ring = k.node(self)
	k.part(charge_ring,"line",Vector3.ZERO,Vector3(5.94,1,5.94),"ff995e",1)
	flame = k.node(charge_ring)
	for j in 8:
		var axis = Vector3.BACK.rotated(Vector3.UP,TAU*j/8.)
		k.part(flame,"needle",axis*1.41+Vector3.UP*.177,Vector3(.21,.42,.26),"ffcd70",1,Vector3(.42,j*TAU/8.,0))
	k.part(flame,"CopperWheel",Vector3.UP*.03,Vector3(2.59,.53,2.59),"dc604b",1)
	k.pack(flame)
	shutter = k.node(self)
	for j in 3:
		var a = TAU*j/3
		var pos = Vector3.BACK.rotated(Vector3.UP,a)*.78
		k.part(shutter,"drop",pos,Vector3(.141,.415,.186),"a5faff",20,Vector3(.13,a,.36))
		k.part(shutter,"orb",pos+Vector3.UP*.29,Vector3.ONE*.094,"efffff",1)
	for i in 2:
		k.part(shutter,"line",Vector3.UP*(.34*i-.17),Vector3(1.54,.29,1.54),"6fd9ff",1,Vector3(.24,i*PI,0))
	k.pack(shutter)
	bud = k.node(self)
	k.part(bud,"FurnaceFern",Vector3.ZERO,Vector3(1.1,.72,1.1),"77c267",8)
	k.part(bud,"line",Vector3.UP*.068,Vector3.ONE*1.67,"b6ef71",1)
	flower = k.node(bud)
	for j in 6:
		var a = TAU*j/6
		k.part(flower,"bud",Vector3.BACK.rotated(Vector3.UP,a)*.248,Vector3(.219,.157,.479),"fff2aa",1,Vector3(-.29,a,0))
	k.part(flower,"bud",Vector3.UP*.042,Vector3(.283,.24,.28),"ffb841",1)
	k.part(flower,"line",Vector3.UP*.47,Vector3.ONE*.38,"fcffca",1,Vector3(PI*.5,0,0))
	k.part(flower,"box",Vector3.UP*.47,Vector3(.22,.066,.067),"e1ff81",1)
	k.part(flower,"box",Vector3.UP*.47,Vector3(.066,.22,.067),"e1ff81",1)
	k.pack(flower)
	reset()

func reset():
	fuse = 0.
	ward = 0.
	garden = 0.
	spent = false
	charge_ring.hide()
	shutter.hide()
	bud.hide()

func flare(pos,radius,burn):
	battle.pulse(pos,Map.COLORS[0],radius*2.)
	battle.ribbons.hit(pos+Vector3.UP*.32,0,1.41,true)
	game.burst(pos+Vector3.UP*.47,"ff9245",17,3.45)
	game.sound.cue_at("fire",pos,.76,-14)
	for foe in battle.enemies:
		var gap = Map.flat(foe.position-pos)
		if foe.hp<=0 or gap.length()>radius+foe.radius: continue
		if burn:
			game.burst(foe.position+Vector3.UP*.7,"ff743e",6,2.37)
			foe.burn_ticks = maxi(foe.burn_ticks,3)
			foe.burn_clock = .32
		else:
			foe.take_hit(18,0,gap.normalized())

func dodge():
	var art = game.mastery.forge(game,game.element)
	if game.element==0 and art==1: flare(game.dodge_origin+Vector3.UP*.16,3.35,true)
	if game.element==3 and art==1:
		game.recovery = 0.
		battle.heavy_rest = 0.
		battle.pulse(game.player.position+Vector3.UP*.79,Map.COLORS[3],3.1)

func impact(foe,shot):
	if shot.art<0 or shot.triggered or not shot.finisher or not shot.primary: return
	shot.triggered = true
	var pos = foe.position+Vector3.UP*.14
	match shot.element:
		0:
			if shot.art==0 and shot.charged:
				fuse = FUSE
				charge_ring.position = pos
				charge_ring.show()
				charge_ring.reset_physics_interpolation()
		1:
			if shot.art==0 and shot.charged:
				ward = WARD
				shutter.position = game.player.position+Vector3.UP
				shutter.show()
				shutter.reset_physics_interpolation()
			elif shot.art==1:
				battle.pulse(pos,"91e8ff",7.68)
				for j in 12:
					var axis = Vector3.RIGHT.rotated(Vector3.UP,TAU*j/12)
					battle.mote(pos+axis*3.6,"99eaff",-axis*7.4,.084,.47,2.43)
				for other in battle.enemies:
					if other==foe or other.hp<=0 or not other.is_husk(): continue
					var gap = Map.flat(pos-other.position)
					if gap.length()>4.92 or gap.length()<1.1: continue
					battle.burst(other.position+Vector3.UP*.52,"abf9ff",6,1.07)
					other.push(gap.normalized()*minf(1.64,gap.length()-1.1))
					other.slow = maxf(other.slow,1.44)
		2:
			if shot.art==0 and shot.charged:
				garden = FLOWER
				bud.position = pos
				bud.show()
				bud.reset_physics_interpolation()
		3:
			if shot.art==0 and game.double_jump and not spent and game.spirit.position.y>.06:
				spent = true
				game.double_jump = false
				battle.pulse(game.player.position+Vector3.UP*game.spirit.position.y,"edd6ff",2.39)
				game.sound.cue("jump",1.46,-16)
				game.shout("Featherstep   •   Jump again",1.)

func pollen(foe):
	for other in battle.enemies:
		if other==foe or other.hp<=0 or other.chord>0 or other.mark>=0: continue
		if other.position.distance_squared_to(foe.position)>30.25: continue
		other.mark = 2
		other.mark_timer = 2.65
		battle.pulse(other.position+Vector3.UP*.16,"b4ee75",2.14)
		game.burst(other.position+Vector3.UP*.84,"b6ef71",8,1.87)

func block():
	# Do not steal the counter when the player has already evaded the shot.
	if ward<=0 or game.invincible>0 or game.dash>0: return false
	ward = 0.
	shutter.hide()
	var pos = game.player.position+Vector3.UP*(.84+game.spirit.position.y)
	battle.pulse(pos,"bfffff",2.43)
	game.burst(pos,"89edff",19,3.46)
	game.sound.cue("water",1.26,-12)
	game.shout("Rain glass   •   Shot blocked",1.1)
	return true

func tick(dt):
	clock += dt
	if game.spirit.position.y<=.01: spent=false
	if fuse>0:
		fuse = maxf(0.,fuse-dt)
		flame.rotation.y += dt*(4.54+4.37*(1.-fuse/FUSE))
		flame.scale = Vector3.ONE*(.17+fuse/FUSE*1.69)
		if fuse<=0:
			charge_ring.hide()
			flare(charge_ring.position,2.97,false)
	if ward>0:
		ward = maxf(.0,ward-dt)
		shutter.visible = ward>0
		shutter.position = game.player.position+Vector3.UP*(.83+game.spirit.position.y)
		shutter.rotation.y = clock*1.74
		shutter.scale = Vector3.ONE*(.62+.38*smoothstep(.0,.37,ward))
	if garden>0:
		garden = maxf(.0,garden-dt)
		var t = minf(garden,FLOWER-garden)
		bud.scale = Vector3.ONE*(.03+.97*smoothstep(.0,.4,t))
		flower.position.y = .51+.058*sin(clock*3.)
		flower.rotation.y = .55*sin(clock*1.48)
		if garden<FLOWER-.33 and game.health<game.max_hearts() and game.player.position.distance_to(bud.position)<1.37:
			garden = 0.
			game.saga.tonic()
			battle.pulse(bud.position,"bbef79",2.21)
			game.sound.cue("seed",1.11,-12)
		if garden<=0: bud.hide()
