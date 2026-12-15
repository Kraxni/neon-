extends RefCounted
var g
var b
var m
var player
var foe
var other
var test

func prepare(el,path):
	g.quiet=true
	b.clear()
	g.attune(el,false)
	m.choose(g,9+2*el+path)
	g.quiet=false
	b.wave(0)
	g.invincible=0
	g.dash=0
	g.recovery=0
	g.perfect_window=0
	g.hit_pause=0
	g.speed=Vector3.ZERO
	g.spirit.position.y=0
	g.player.position=player
	foe=b.enemies[0]
	other=b.enemies[1]
	for actor in [foe,other]:
		actor.stage=3
		actor.state="rest"
		actor.timer=8.
		actor.hp=500
	foe.position=player+Vector3.FORWARD*2.2
	other.position=foe.position+Vector3.RIGHT*2.34
	b.aim=foe

func hit(charged=true):
	b.heavy_ready=charged
	b.combo=2
	b.shoot()
	for s in b.shots:
		if s.primary and not s.enemy and s.hits.is_empty():
			test.check(s.art==m.forge(g,s.element),"capture forge art at cast")
			b.strike(foe,s)
			return
	test.check(false,"expected a central shot")

func incoming():
	b.bolt(g.player.position+Vector3.UP*.86,Vector3.RIGHT,0,true,1.)
	var shot=b.shots.back()
	shot.owner=foe
	b.advance(.01,shot)

func run(suite):
	test=suite
	g=test.g
	m=g.mastery
	b=g.battle
	var a=b.arts
	g.start(false)
	g.quiet=true
	g.chapter=3
	g.opened=3
	g.respawn()
	player=g.Map.CENTERS[3]+Vector3(0,0,3.)
	b.clear()
	g.garden.reset(4)
	for i in 4:
		m.choose(g,i*2+9)
		test.check(m.forge(g,i)==-1,"a flower needs its matching discovery")
		g.hollow.progress=m.NEED[i]
		m.choose(g,9+2*i+i%2)
		test.check(m.forge(g,i)==i%2,"unlock specialty for element %d"%i)
	var before = m.arts
	g.quiet=false
	m.choose(g,10)
	test.check(m.arts==before,"combat locks specializations")
	g.quiet=true
	g.hollow.opal=true
	m.choose(g,21)
	test.check(not m.show_opal and not g.hollow.ornaments.visible,"hide opal while keeping it")
	g.config.clear()
	test.check(g.config.load(g.save_path)==OK,"specializations written to disk")
	g.start(true)
	test.check(m.arts==before and not m.show_opal and g.hollow.opal and not g.hollow.ornaments.visible,"forge choices and opal preference persist")
	test.press_key(KEY_P,true)
	test.press_key(KEY_P,false)
	for key in [KEY_2,KEY_DOWN,KEY_RIGHT,KEY_ENTER]:
		test.press_key(key,true)
		test.press_key(key,false)
	test.check(g.mode=="mastery" and m.page==1 and m.forge(g,1)==1 and g.slot==12,"select Water specialization from keyboard")
	for key in [KEY_E,KEY_DOWN,KEY_DOWN,KEY_RIGHT,KEY_ENTER]:
		test.press_key(key,true)
		test.press_key(key,false)
	test.check(m.page==2 and m.show_opal and g.hollow.ornaments.visible,"switch page and restore cosmetic")
	test.press_key(KEY_ESCAPE,true)
	test.press_key(KEY_ESCAPE,false)
	prepare(0,0)
	hit()
	var hp=other.hp
	test.check(a.fuse>.7 and a.charge_ring.visible,"delayed ember left by charged cast")
	a.tick(.35)
	test.check(other.hp==hp,"spark waits to erupt")
	a.tick(.39)
	test.check(other.hp<hp and not a.charge_ring.visible,"spark erupts once and clears its telegraph")
	prepare(0,1)
	g.dodge()
	g.test_hit(g.dodge_origin,.43)
	test.check(foe.burn_ticks==3 and b.counter>0,"Cinder step leaves the counter available")
	prepare(1,0)
	hit()
	test.check(a.ward>4. and a.shutter.visible,"Rain glass active")
	var hearts=g.health
	incoming()
	test.check(g.health==hearts and a.ward==0 and not a.shutter.visible,"first shot blocked")
	incoming()
	test.check(g.health==hearts-1,"second shot gets through")
	prepare(1,0)
	hit()
	g.dodge()
	incoming()
	test.check(a.ward>0 and b.counter>0 and b.challenger==foe,"ward preserves the counter window")
	prepare(1,1)
	var d=other.position.distance_to(foe.position)
	hit(false)
	test.check(other.slow>0 and other.position.distance_to(foe.position)<d-.6,"Backwash groups nearby husks")
	prepare(2,0)
	g.health=1
	hit()
	test.check(a.garden>7. and a.bud.visible,"healing flower planted")
	a.tick(.4)
	test.check(g.health==1,"distant flower cannot heal")
	g.player.position=a.bud.position
	a.tick(.1)
	a.tick(.1)
	test.check(g.health==2 and a.garden==0 and not a.bud.visible,"flower heals once on contact")
	prepare(2,1)
	b.mark_hit(foe,0)
	hit(false)
	test.check(other.mark==2 and other.mark_timer>2.5,"Wild pollen spreads on a Nature reaction")
	prepare(3,0)
	g.double_jump=true
	g.spirit.position.y=.93
	hit(false)
	test.check(a.spent and not g.double_jump,"Featherstep returns the aerial jump")
	g.double_jump=true
	a.tick(.1)
	b.cooldown=0
	hit(false)
	test.check(g.double_jump,"only one extra jump in a flight")
	g.spirit.position.y=0
	a.tick(.1)
	test.check(not a.spent,"landing refreshes Featherstep")
	prepare(3,1)
	b.heavy_rest=1.
	g.dodge()
	test.check(g.recovery>0,"dodge has recovery until timing is confirmed")
	g.test_hit(g.dodge_origin,.31)
	test.check(g.recovery==0 and b.heavy_rest==0 and b.counter>0,"Second wind refreshes both abilities")
	g.start(false)
	test.check(m.arts==0 and m.show_opal and a.garden==0 and a.ward==0 and a.fuse==0,"no lingering effects on a fresh journey")
