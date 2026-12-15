extends RefCounted
## Exercise the same input edge detection and physics that run in play.
func run(t):
	var g = t.g
	var b = g.battle
	g.start(false)
	b.clear()
	b.wave(2)
	var foes = b.enemies.duplicate()
	var origin = g.player.position
	for i in 4:
		foes[i].position = origin+Vector3.FORWARD.rotated(Vector3.UP,-i*PI/2)*4.81
	b.toggle_lock()
	t.check(b.locked==foes[0],"lock the forward target")
	t.press_key(KEY_X,true)
	t.press_key(KEY_X,false)
	t.check(b.locked==foes[1] and b.aim==foes[1],"next target towards screen right")
	b.camera_axis(1.)
	b.camera_axis(.96)
	t.check(b.locked==foes[2],"stick flick moves once even when held")
	b.camera_axis(.1)
	b.camera_axis(-1.)
	t.check(b.locked==foes[1],"stick flick selects in both directions")
	foes[2].hp=0
	foes[3].position = origin+Vector3.LEFT*17
	b.focus_next()
	t.check(b.locked==foes[0],"skip dead and distant foes and wrap")
	b.toggle_lock()
	t.check(b.locked==null and b.camera_axis(.88)==.88,"right stick returns to manual orbit")
	b.clear()
	var cam = g.camera
	cam.obstacles = []
	cam.still_view = false
	var coast = []
	for rate in [30,60,120]:
		cam.reset_view()
		cam.follow(.1,origin,0,false,false,true)
		var dt = 1./rate
		var peak = 0.0
		for i in rate:
			var gap = Vector3.RIGHT*4.87
			var prior = cam.yaw
			cam.follow(dt,origin,.0,false,false,false,Vector3.ZERO,gap)
			peak = maxf(peak,absf(cam.yaw-prior)/dt)
		var hero = cam.unproject_position(origin+Vector3.UP*1.04)
		var enemy = cam.unproject_position(origin+Vector3.RIGHT*4.87+Vector3.UP)
		t.check(peak<6.21 and cam.yaw< -1.23,"bounded lock turn %d Hz"%rate)
		t.check(hero.x<623 and enemy.x>641 and enemy.x-hero.x>78,"shoulder framing separates actors %d Hz"%rate)
		var before = cam.yaw
		for i in rate:
			cam.follow(dt,origin,.0,false,false,false,Vector3.ZERO,Vector3.RIGHT*(.17 if i%2==1 else -.17))
		t.check(absf(cam.yaw-before)<.055,"no flip across point-blank charge %d Hz"%rate)
		cam.adjust(.47,.13)
		before = cam.heading
		for i in rate: cam.follow(dt,origin,.0,false,false)
		t.check(absf(angle_difference(cam.yaw,before))<.002 and cam.shoulder<.002,"manual orbit settles %d Hz"%rate)
		cam.reset_view()
		cam.follow(.01,origin,0,false,false,true)
		g.player.position=origin
		g.speed=Vector3.ZERO
		t.press_key(KEY_W,true)
		for i in floori(rate*.5): g.travel(dt)
		t.press_key(KEY_W,false)
		for i in floori(rate*.3): g.travel(dt)
		coast.append(origin.z-g.player.position.z)
		t.check(g.speed.is_zero_approx(),"no drift after release %d Hz"%rate)
	t.check(coast.max()-coast.min()<.034,"matched displacement on acceleration and braking "+str(coast))
	cam.obstacles = g.island.blocks
	g.respawn()
	b.clear()
	t.check(b.crosses(Vector3(-3,0,0),Vector3(3,0,0),Vector3.ZERO,.61,.86),"swept horizontal hit")
	t.check(b.crosses(Vector3(0,3,0),Vector3(0,-3,0),Vector3.ZERO,.61,.86),"swept landing projectile")
	t.check(not b.crosses(Vector3(-3,0,0),Vector3(3,4,0),Vector3.ZERO,.61,.86),"passes above before the horizontal interval")
	t.check(not b.crosses(Vector3(-3,0,.62),Vector3(3,0,.62),Vector3.ZERO,.61,.86),"narrow sidestep outside footprint")
	var player = g.player.position
	g.invincible = 0.
	b.bolt(player+Vector3(-1.45,.86,0),Vector3.RIGHT,0,true,34)
	b.advance(.1,b.shots.back())
	t.check(g.health==4 and b.shots.back().left==0,"a low frame rate cannot tunnel through a player")
	g.respawn()
	g.invincible=0
	g.spirit.position.y=1.38
	g.dodge()
	b.bolt(player+Vector3(-1.42,.86,0),Vector3.RIGHT,0,true,32)
	b.advance(.1,b.shots.back())
	t.check(g.health==5 and b.counter==0,"a jump clear of a low bolt does not award a false counter")
	g.respawn()
	var far = b.enemies[0]
	var near = b.enemies[1]
	far.position = player+Vector3.FORWARD*3.49
	near.position = player+Vector3.FORWARD*1.51
	b.bolt(player+Vector3.UP,Vector3.FORWARD,2)
	var shot = b.shots.back()
	shot.speed = 36
	b.advance(.115,shot)
	t.check(near.hp<near.maximum and far.hp==far.maximum,"non-piercing cast reaches the first foe along the path")
	var saved = far.hp
	near.hp = near.maximum
	b.bolt(player+Vector3.UP,Vector3.FORWARD,0)
	shot = b.shots.back()
	shot.speed = 36
	b.advance(.115,shot)
	t.check(near.hp<near.maximum and far.hp<saved,"Fire splashes within its radius after a swept impact")
	g.start(false)
