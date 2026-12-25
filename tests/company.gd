extends SceneTree
## The bell: who answers it and when, what each friend does once they are here,
## and that nobody is left standing about afterwards.
const PATH = "user://test-company.cfg"
const Map = preload("res://game/chart.gd")
const Words = preload("res://game/saga_script.gd")
var checks = 0
var failed = 0
var g
var c

func check(ok,what):
	checks += 1
	if not ok:
		failed += 1
		print("FAIL ",what)

func _initialize(): run.call_deferred()

func ticks(n):
	for i in n:
		g._physics_process(1/60.0)
		while g.mode=="talk": quiet()

func quiet():
	if g.saga.asking(): g.saga.choose(g.saga.options().size()-1)
	else: g.saga.skip_scene()

func ring():
	g.saga.arena = g.saga.world.arenas[0]
	c.reset()
	g.battle.clear()
	g.saga.spills.clear()
	g.saga.wave = 0
	g.saga.wave_delay = 0
	g.saga.understudies.clear()
	g.health = 5
	g.invincible = 0
	g.dash = 0
	g.blade.reset()
	g.saga.place_hero(g.saga.arena.center)
	g.spirit.facing = Vector3.FORWARD
	c.charge = 1

func foe(role,x,z):
	if g.saga.arena==null: ring()
	var f = g.saga.summon([x,z,role,2])
	f.maximum *= 4
	f.hp = f.maximum
	f.dropping = false
	f.state = "rest"
	f.timer = 99
	return f

func until(cond,most=600):
	for i in most:
		if cond.call(): return true
		ticks(1)
	return cond.call()

func run():
	DirAccess.remove_absolute(PATH)
	g = load("res://grove.tscn").instantiate()
	g.save_path = PATH
	root.add_child(g)
	g.set_physics_process(false)
	g.options.level = 1
	g.saga.begin(false)
	c = g.saga.company
	while g.mode=="talk": quiet()
	who()
	bell()
	nettle()
	tock()
	bombazine()
	vesper()
	almanac()
	goodbye()
	last()
	asking()
	keys()
	print("%d company checks, %d failed"%[checks,failed])
	g.sound.stop_all()
	g.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(PATH)
	quit(int(failed>0))

func who():
	var s = g.saga
	var had = []
	for n in 8:
		s.done = n
		s.level = 0
		had.append(c.friends())
	check(had[0].is_empty() and had[1]==["nettle"] and had[2]==["nettle","tock"],"the first two join one hour at a time")
	check(had[4]==["nettle","tock","bombazine"],"Bombazine will run once he has read his own note")
	check(had[5]==["vesper"],"while the others are lost only the Evening can hear it")
	check(had[7].size()==5,"after the end everybody comes")
	s.done = 5
	s.level = 5
	s.flags["seen:nettle6"] = true
	check(c.friends()==["nettle","vesper"],"whoever has been found can hear it again")
	s.flags.clear()
	for q in c.ORDER:
		check(Words.CALLS[q].size()>=2 and Words.JOINS.has(q) and c.DOES.has(q),"%s knows what to say"%q)

func bell():
	g.saga.done = 7
	g.saga.arms = [0,1,2,3]
	for q in c.ORDER: g.saga.bonds.append("bell:"+q)
	g.saga.enter(1)
	while g.mode=="talk": quiet()
	c.chosen = "nettle"
	c.charge = 0
	c.fill(.5)
	check(c.charge==0,"nothing warms the bell outside a fight")
	ring()
	var f = foe(5,0,-2.0)
	c.charge = 0
	check(not c.ring(),"a cold bell brings nobody")
	g.battle.brawl.reset()
	g.saga.on_parry()
	g.saga.answer()
	check(is_equal_approx(c.charge,c.PARRY),"a parry warms it")
	c.fill(2)
	check(c.charge==1 and c.ready(),"and it fills to the brim")
	for actor in g.saga.world.arenas:
		if actor.actor=="nettle": check(false,"hour two has no duel with Nettle")
	g.saga.arena.actor = "nettle"
	check(c.now()!="nettle" and c.now()!="","you cannot ring for whoever you are fighting")
	g.saga.arena.actor = ""
	f.hp = 0

func nettle():
	ring()
	c.chosen = "nettle"
	var f = foe(5,0,-3.2)
	check(c.ring() and c.charge==0,"the bell rings once")
	check(not c.ring(),"and not again while somebody is here")
	check(until(func(): return c.here("nettle"),60),"she steps out of the door")
	ticks(20)
	check(Map.flat(c.node.position-g.player.position).length()<3.2,"she stands by you")
	var hp = g.health
	g.invincible = 0
	g.hurt_player(Vector3.FORWARD,f)
	check(g.health==hp and c.blows==1,"the first blow is hers")
	check(f.dazed>0 or f.daze>0 or f.stagger>0,"and she answers it")
	g.invincible = 0
	g.hurt_player(Vector3.FORWARD,f)
	check(g.health==hp and c.blows==0,"so is the second")
	g.invincible = 0
	var full = f.hp
	g.hurt_player(Vector3.FORWARD,f)
	check(g.health<hp,"the third is yours")
	check(until(func(): return f.hp<full or not is_instance_valid(f),120),"she leaves with a lunge")
	check(until(func(): return c.part=="",240),"and goes home")
	check(c.node==null and c.door==null,"taking the door with her")

func tock():
	ring()
	c.chosen = "tock"
	foe(5,0,-4)
	c.ring()
	check(until(func(): return c.here("tock"),60) and is_equal_approx(g.saga.flow(),c.SLOW),"the minute stretches")
	g.saga.held = 1.0
	check(g.saga.flow()<.1,"a held minute still holds")
	g.saga.held = 0.0
	check(until(func(): return c.part=="",560) and g.saga.flow()==1.0,"and lets go")

func bombazine():
	ring()
	c.chosen = "bombazine"
	var a = foe(5,0,-3.0)
	var b = foe(5,.6,-6.0)
	var hp = a.hp+b.hp
	g.health = 1
	g.battle.surge = 0
	c.ring()
	check(until(func(): return c.part=="leave",420),"he delivers")
	check((a.hp if is_instance_valid(a) else 0)+(b.hp if is_instance_valid(b) else 0)<hp,"through whoever was in the way")
	check(g.health==2 and g.battle.surge>=.5,"with a heart for the last one, and a parcel")
	ring()
	foe(5,0,-3.0)
	g.health = 4
	c.ring()
	until(func(): return c.part=="leave",420)
	check(g.health==4,"no free hearts otherwise")

func vesper():
	ring()
	c.chosen = "vesper"
	var f = foe(5,0,-2.2)
	c.ring()
	check(until(func(): return c.here("vesper"),60),"the light goes")
	f.timer = 0
	f.state = "rest"
	g.saga.turns.reset()
	check(not g.saga.turns.may(f),"nobody starts anything in the dark")
	check(c.weight(f)>2 and is_equal_approx(c.weight(f),1.25),"the first blow from the dark is the heavy one")
	check(until(func(): return c.part=="",560),"he gives it back")
	check(g.saga.direction.wanted==1.0 and c.weight(f)==1.0,"all of it")
	g.saga.turns.reset()
	ticks(40)
	check(g.saga.turns.may(f) or g.saga.turns.held[0],"and the talking starts again")

func almanac():
	ring()
	c.chosen = "almanac"
	var f = foe(5,0,-4)
	f.show_tell(4.0)
	g.battle.bolt(g.player.position+Vector3(0,1,-8),Vector3.BACK,2,true,.5)
	c.ring()
	check(until(func(): return c.touched.has("cut"),120),"she finds the place")
	check(not is_instance_valid(f) or f.hp<=0 or f.state!="tell" and f.stun>1,"and takes the blow out of it")
	check(g.battle.shots.all(func(q): return not q.enemy or q.left<=0),"with everything in the air")
	until(func(): return c.part=="",240)

# A scene, a death or the last foe never leaves anybody behind.
func goodbye():
	var s = g.saga
	ring()
	c.chosen = "tock"
	foe(5,0,-4)
	c.ring()
	ticks(40)
	s.speak([["wick","Look up! Six o’clock’s lit! That’s one stitch back in."]])
	check(c.part=="" and c.node==null and s.flow()==1.0,"a scene sends them home")
	while g.mode=="talk": quiet()
	ring()
	c.chosen = "vesper"
	foe(5,0,-4)
	c.ring()
	ticks(40)
	s.respawn()
	check(c.part=="" and c.node==null and s.direction.wanted==1.0,"so does starting again")
	ring()
	c.chosen = "nettle"
	var f = foe(5,0,-4)
	c.ring()
	ticks(40)
	f.hp = 0
	s.arena.waves = [[]]
	s.wave = 0
	check(until(func(): return c.part=="" and c.node==null,400),"and so does winning")
	g.mode = "play"

func last():
	var s = g.saga
	s.enter(s.LAST)
	while g.mode=="talk": quiet()
	ring()
	c.charge = 0
	foe(5,0,-4)
	var came = []
	for i in range(1,4):
		c.verse(i)
		check(until(func(): return c.part!="",200),"verse %d brings somebody who was not asked"%i)
		came.append(c.who)
		until(func(): return c.part=="",900)
		if g.battle.enemies.is_empty(): foe(5,0,-4)
	check(came==["tock","bombazine","nettle"],"in the order they promised")
	c.last_light({"hp":10,"maximum":100})
	check(until(func(): return c.who=="vesper",60),"and the Evening lets the dark in at the end")
	c.reset()

func asking():
	var s = g.saga
	s.enter(s.HUB)
	while g.mode=="talk": quiet()
	c.chosen = "nettle"
	var tockman = s.world.props.filter(func(q): return q.kind=="person" and q.who=="tock")
	check(not tockman.is_empty(),"Tock is in the Waiting Room")
	s.chat(tockman[0])
	while g.mode=="talk" and not s.asking(): s.advance()
	check(s.asking() and s.options().size()==2,"he can be asked along")
	s.choose(0)
	while g.mode=="talk": s.advance()
	check(c.chosen=="tock","and says yes")
	s.chat(tockman[0])
	check(s.lines.size()==1,"nobody is asked twice")
	while g.mode=="talk": s.advance()
	g.mode = "pause"
	check(g.menu_items()[1]=="With you: Tock","the pause page says who it is")
	g.activate(g.menu_items()[1])
	check(c.chosen=="bombazine" and g.mode=="pause","and changes it")
	c.charge = .4
	s.save()
	s.begin(true)
	check(c.chosen=="bombazine" and is_equal_approx(c.charge,.4),"and the page remembers")
	while g.mode=="talk": quiet()

func keys():
	var Keys = load("res://game/keys.gd")
	Keys.load_from({KEY_H:KEY_Z})
	check(Keys.source(KEY_Z)==KEY_H,"a key chosen before there was a bell stays chosen")
	check(Keys.bound[KEY_Z]!=KEY_Z and Keys.source(Keys.bound[KEY_Z])==KEY_Z,"and the bell takes a free one")
	Keys.reset()
