extends RefCounted
## Drive the complete optional path with movement keys on a temporary save.
## No teleportation between the dock, vault, bridge or return vent.
const W = preload("res://game/west.gd")
var t
var g
var held = []
var h

func drive(keys):
	for key in held+keys:
		if (key in held)!=(key in keys): t.press_key(key,key in keys)
	held = keys

func walk(point,margin=.76):
	for frame in 350:
		var gap = point-g.player.position
		if gap.length()<=margin: break
		var move = []
		if gap.x<-.11: move.append(KEY_A)
		if gap.x>.11: move.append(KEY_D)
		if gap.z<-.11: move.append(KEY_W)
		if gap.z>.11: move.append(KEY_S)
		drive(move)
		t.tick(1)
		if g.speed.length()<.01 and frame>30: break
	drive([])
	t.tick(8)
	t.check(g.player.position.distance_to(point)<margin+.36,"walk to %s (reached %s)"%[point,g.player.position])

func use():
	t.press_key(KEY_F,true)
	t.tick(1)
	t.press_key(KEY_F,false)
	t.tick(2)

func reload_profile():
	g.config.clear()
	t.check(g.config.load(g.save_path)==OK,"read Cinderhollow from disk")
	g.start(true)

func run(suite):
	t = suite
	g = t.g
	h = g.hollow
	g.start(false)
	g.battle.clear()
	g.quiet=true
	g.player.position=W.DOCK
	use()
	t.check(h.progress==0 and not h.gate.visible and not h.pier.visible,"no shortcut before first stanza")
	t.check(g.Flight.ground(W.LANDING,1,0).x> -12,"closed west dock")
	g.opened = 1
	t.tick(2)
	t.check(h.nearby==0 and h.gate.visible,"west dock after clearing Lantern Rise")
	use()
	t.check(h.progress==1 and h.fire>0 and h.pier.visible,"ember opens a bridge")
	for pair in [[W.RAMP,W.PIER],[W.FOOT,W.TIP]]:
		var max_gap = 0.0
		for i in 101:
			for z in [-1.27,0,1.27]:
				var p = pair[0].lerp(pair[1],i*.01)+Vector3.BACK*z
				max_gap = maxf(max_gap,g.Flight.ground(p,1,3).distance_to(p))
		t.check(max_gap<.001,"footing follows the deck across its full width")
	walk(W.LANDING)
	t.check(not h.gate.visible and h.inside,"ashvines dissolve and bridge descends")
	walk(W.BRIN,1.07)
	use()
	t.check(g.message.begins_with("Brin") and h.greeting>0,"Brin speaks and animates")
	walk(W.WHEELS[0],1.14)
	use()
	t.check(h.wheels==[0,0] and g.message.contains("Water"),"spout requires unlocked Water")
	g.chapter=3
	g.opened=3
	g.verse=2
	g.seeds=21
	g.gifts=6
	g.save_game()
	reload_profile()
	t.check(h.progress==1 and h.wheels==[0,0] and not h.opal,"dock persists without later rewards")
	g.warp(0)
	t.press_key(KEY_V,true)
	t.press_key(KEY_LEFT,true)
	t.check(g.mode=="atlas" and g.slot==6,"map selects west when east garden is unavailable")
	t.press_key(KEY_LEFT,false)
	t.press_key(KEY_ENTER,true)
	t.press_key(KEY_ENTER,false)
	t.press_key(KEY_V,false)
	t.check(g.mode=="play" and g.player.position==W.LANDING and g.camera.heading>1.56,"arrive in Cinderhollow facing west")
	g.camera.reset_view()
	g.camera.follow(.01,g.player.position,0,false,false,true)
	g.attune(1)
	walk(W.WHEELS[1],1.17)
	use()
	t.check(h.wheels==[0,0] and g.message.contains("dry"),"a dry second valve cannot rotate")
	walk(W.WHEELS[0],1.16)
	use()
	t.check(h.wheels==[1,0] and h.flows[0][1].visible and h.geode.visible,"divert water to open the vault")
	reload_profile()
	t.check(h.geode.visible and h.wheels==[1,0],"valve direction restored")
	g.warp(6)
	g.camera.reset_view()
	g.camera.follow(.01,g.player.position,0,false,false,true)
	g.attune(1)
	walk(Vector3(-26.7,-1.44,6.45))
	walk(W.GEODE,1.48)
	use()
	t.check(h.opal and h.ornaments.visible and not h.geode.visible,"find the opal inside the crystal vault")
	walk(Vector3(-28,-1.44,6.12))
	walk(W.WHEELS[0],1.16)
	use()
	t.check(h.wheels==[2,0] and h.jets[1].visible and not h.flows[0][1].visible,"flow now reaches the second spout")
	walk(W.WHEELS[1],1.12)
	use()
	t.check(h.progress==2 and h.sapling.visible and h.flows[1][1].visible,"watering the seed")
	walk(W.SEED,1.19)
	use()
	t.check(h.progress==2 and not h.roots.visible,"the bridge waits for Nature")
	g.attune(2)
	use()
	t.check(h.progress==3 and h.growth>0 and h.roots.visible,"calling the living bridge")
	walk(W.FOOT)
	walk(W.TIP)
	walk(W.VENT,1.05)
	t.check(is_equal_approx(h.roots.scale.x,1.0),"bridge fully unfurled")
	use()
	t.check(h.riding==0,"only Wind can ride up")
	g.attune(3)
	var launch = g.player.position
	use()
	t.check(g.player.position.distance_to(launch)<.31,"lift eases in from the launch position")
	t.tick(16)
	t.check(h.riding==1 and not g.effects.contact.visible and g.player.position.y>W.VENT.y,"ascend off the ground")
	t.press_key(KEY_SHIFT,true)
	t.press_key(KEY_J,true)
	t.press_key(KEY_SPACE,true)
	t.tick(5)
	t.check(g.dash==0 and g.jump==0 and g.battle.shots.is_empty(),"no dodging or casting on the lift")
	for key in [KEY_SHIFT,KEY_J,KEY_SPACE]: t.press_key(key,false)
	t.tick(86)
	t.check(h.riding==0 and h.progress==4 and g.player.position.distance_to(W.RETURN)<.12,"land safely in the aerie")
	walk(W.ALTAR,1.5)
	use()
	t.check(h.progress==5 and not h.lens.visible,"earned the Dawn Lens")
	walk(W.RETURN,1.05)
	g.attune(0)
	use()
	t.tick(105)
	t.check(g.player.position.distance_to(W.VENT)<.1 and h.riding==0,"ride back in any form")
	g.attune(3)
	use()
	t.tick(18)
	g.respawn()
	t.check(h.riding==0 and not h.inside and h.progress==5,"checkpoint cancels travel but retains rewards")
	reload_profile()
	t.check(g.chapter==3 and g.verse==2 and g.seeds==21 and g.gifts==6 and h.opal and h.progress==5,"journey and rewards persist side by side")
	g.battle.clear()
	g.battle.wave(0)
	var b = g.battle
	var foe = b.enemies.front()
	b.bolt(foe.position+Vector3.UP,Vector3.BACK,0,true,4)
	b.bolt(foe.position+Vector3.RIGHT*8,Vector3.BACK,0,true,4)
	b.bolt(foe.position+Vector3.UP,Vector3.BACK,0)
	for i in 3: b.mark_hit(foe,i)
	t.check(b.shots[0].left==0 and b.shots[1].left>0 and b.shots[2].left>0,"Dawn Lens dispels only nearby hostile shots")
	g.start(false)
	t.check(h.progress==0 and h.wheels==[0,0] and not h.opal and not h.pier.visible and not h.ornaments.visible,"fresh profile clears discoveries")
