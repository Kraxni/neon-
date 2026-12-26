extends SceneTree
## The bell: who answers it and when, what each of you does once they are here,
## and that nobody is left standing about afterwards.
const PATH = "user://test-company.cfg"
const Map = preload("res://game/chart.gd")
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
	who()
	bell()
	ember()
	tide()
	gale()
	root_()
	fifth()
	goodbye()
	last()
	choosing()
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
	check(had[0].is_empty() and had[1]==["ember"] and had[2]==["ember","tide"],"one stays behind in every corner that is passed")
	check(had[4]==["ember","tide","root","gale"] and had[6]==had[4],"four of them, and no more until the end")
	check(had[7]==c.ORDER,"and the fifth afterwards")
	for q in c.ORDER: for table in [c.NAMES,c.ACTS,c.DOES,c.STAY,c.TINT,c.ARMS]: check(table.has(q),"%s is complete"%q)

func bell():
	g.saga.done = 7
	g.saga.arms = [0,1,2,3]
	for q in c.ORDER: g.saga.bonds.append("bell:"+q)
	g.saga.enter(1)
	c.chosen = "ember"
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
	f.hp = 0

func ember():
	ring()
	c.chosen = "ember"
	var f = foe(5,0,-3.2)
	check(c.ring() and c.charge==0,"the bell rings once")
	check(not c.ring(),"and not again while somebody is here")
	check(until(func(): return c.here("ember"),60),"the one who was steps out")
	ticks(20)
	check(Map.flat(c.node.position-g.player.position).length()<3.2,"and stands by you")
	var hp = g.health
	g.invincible = 0
	g.hurt_player(Vector3.FORWARD,f)
	check(g.health==hp and c.blows==1,"the first blow does not reach you")
	check(f.dazed>0 or f.daze>0 or f.stagger>0,"and is answered")
	g.invincible = 0
	g.hurt_player(Vector3.FORWARD,f)
	check(g.health==hp and c.blows==0,"so is the second")
	g.invincible = 0
	var full = f.hp
	g.hurt_player(Vector3.FORWARD,f)
	check(g.health<hp,"the third is yours")
	check(until(func(): return f.hp<full or not is_instance_valid(f),120),"a lunge on the way out")
	check(until(func(): return c.part=="",240),"and back")
	check(c.node==null,"leaving nothing standing")

func tide():
	ring()
	c.chosen = "tide"
	foe(5,0,-4)
	c.ring()
	check(until(func(): return c.here("tide"),60) and is_equal_approx(g.saga.flow(),c.SLOW),"the minute stretches")
	g.saga.held = 1.0
	check(g.saga.flow()<.1,"a held minute still holds")
	g.saga.held = 0.0
	check(until(func(): return c.part=="",560) and g.saga.flow()==1.0,"and lets go")

func gale():
	ring()
	c.chosen = "gale"
	var a = foe(5,0,-3.0)
	var b = foe(5,.6,-6.0)
	var hp = a.hp+b.hp
	g.health = 1
	g.battle.surge = 0
	c.ring()
	check(until(func(): return c.part=="leave",420),"there and back")
	check((a.hp if is_instance_valid(a) else 0)+(b.hp if is_instance_valid(b) else 0)<hp,"through whoever was in the way")
	check(g.health==2 and g.battle.surge>=.5,"with a flame for the last one")
	ring()
	foe(5,0,-3.0)
	g.health = 4
	c.ring()
	until(func(): return c.part=="leave",420)
	check(g.health==4,"no free flames otherwise")

func root_():
	ring()
	c.chosen = "root"
	var f = foe(5,0,-2.2)
	c.ring()
	check(until(func(): return c.here("root"),60),"the light goes")
	f.timer = 0
	f.state = "rest"
	g.saga.turns.reset()
	check(not g.saga.turns.may(f),"nobody starts anything in the dark")
	check(c.weight(f)>2 and is_equal_approx(c.weight(f),1.25),"the first blow from the dark is the heavy one")
	check(until(func(): return c.part=="",560),"it comes back")
	check(g.saga.lamp_goal==1.0 and c.weight(f)==1.0,"all of it")
	g.saga.turns.reset()
	var before = g.saga.turns.spoken
	check(until(func(): return g.saga.turns.spoken>before,240),"and they begin again")

func fifth():
	ring()
	c.chosen = "fifth"
	var f = foe(5,0,-4)
	f.show_tell(4.0)
	g.battle.bolt(g.player.position+Vector3(0,1,-8),Vector3.BACK,2,true,.5)
	c.ring()
	check(until(func(): return c.touched.has("cut"),120),"it finds the place")
	check(not is_instance_valid(f) or f.hp<=0 or f.state!="tell" and f.stun>1,"and takes the blow out of it")
	check(g.battle.shots.all(func(q): return not q.enemy or q.left<=0),"with everything in the air")
	until(func(): return c.part=="",240)

# A page, a death or the last foe never leaves anybody behind.
func goodbye():
	var s = g.saga
	ring()
	c.chosen = "tide"
	foe(5,0,-4)
	c.ring()
	ticks(40)
	s.read_letter(0)
	check(c.part=="" and c.node==null and s.flow()==1.0,"opening a page sends them back")
	s.shut_page()
	ring()
	c.chosen = "root"
	foe(5,0,-4)
	c.ring()
	ticks(40)
	s.respawn()
	check(c.part=="" and c.node==null and s.lamp_goal==1.0,"so does starting again")
	ring()
	c.chosen = "ember"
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
	check(came==["tide","gale","ember"],"always in that order")
	c.last_light({"hp":10,"maximum":100})
	check(until(func(): return c.who=="root",60),"and the dark at the end")
	c.reset()

func choosing():
	var s = g.saga
	s.enter(s.HUB)
	c.chosen = "ember"
	var kin = s.world.props.filter(func(q): return q.kind=="kin")
	check(kin.size()==5,"all of you stand round the bell (%d)"%kin.size())
	for item in kin:
		s.use(item)
		check(c.chosen==item.who and g.mode=="play","%s is asked without a word"%item.who)
	c.chosen = "tide"
	g.mode = "pause"
	check(g.menu_items()[2]=="The bell calls: Tide","the pause page says who it is")
	g.activate(g.menu_items()[2])
	check(c.chosen=="root" and g.mode=="pause","and changes it")
	c.charge = .4
	s.save()
	s.begin(true)
	check(c.chosen=="root" and is_equal_approx(c.charge,.4),"and the page remembers")

func keys():
	var Keys = load("res://game/keys.gd")
	Keys.load_from({KEY_H:KEY_Z})
	check(Keys.source(KEY_Z)==KEY_H,"a key chosen before there was a bell stays chosen")
	check(Keys.bound[KEY_Z]!=KEY_Z and Keys.source(Keys.bound[KEY_Z])==KEY_Z,"and the bell takes a free one")
	Keys.reset()
