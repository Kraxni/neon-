extends SceneTree
## godot --headless --script res://tests/duo.gd
## Two heroes on one screen: coming, going, fighting, falling, and leaving the
## one who plays alone exactly as they were.
var g
var s
var d
var checks = 0
var failed = 0
var path = "user://duo-%s.cfg"%Time.get_ticks_usec()

func _initialize(): call_deferred("run")

func check(ok,msg):
	checks += 1
	if not ok:
		printerr("FAILED: ",msg)
		failed += 1

func tick(n=1,talk=true):
	for i in n:
		g._physics_process(1/60.0)
		if talk and g.mode=="talk": s.end_scene()

func key(code,down=true):
	var e = InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	g._unhandled_input(e)

func pad(button,device=1,down=true):
	var e = InputEventJoypadButton.new()
	e.button_index = button
	e.device = device
	e.pressed = down
	g._unhandled_input(e)

func hold(code,down):
	var e = InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func enter(hour):
	s.enter(hour)
	s.end_scene()
	for k in s.Script_.SCENES: s.flags["seen:"+k] = true
	s.world.storm = null
	tick(2)

# Everything one hero is, so that the other can be shown not to touch it.
func self_of(n):
	var out = []
	for k in d.BODY.slice(3): out.append(g.get(k) if n==d.side else d.their(k))
	return out

func run():
	seed(7)
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	s = g.saga
	d = s.duo
	check(not d.join(-1),"nobody joins the title screen")
	s.begin(false)
	s.arms = [0,1,2,3]
	s.done = 6
	s.end_scene()
	enter(0)
	var one = g.player
	var alone = g.get_child_count()
	check(d.mine.is_empty() and not d.on,"alone, there is no second hero anywhere")
	joining(one)
	walking(one)
	fighting(one)
	helping()
	scenes()
	places()
	outing()
	leaving(one,alone)
	print("%d duo checks, %d failed"%[checks,failed])
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(failed)

func joining(one):
	key(KEY_ESCAPE)
	check("Play with a friend" in g.menu_items(),"the pause page asks for a friend")
	g.slot = g.menu_items().find("Play with a friend")
	key(KEY_ENTER)
	check(g.mode=="invite","and shows how")
	key(KEY_ESCAPE)
	check(g.mode=="pause" and not d.on,"changing your mind changes nothing")
	g.mode = "play"
	pad(JOY_BUTTON_START,1)
	check(d.on and d.device==1 and g.mode=="play","a second controller joins with Start")
	check(g.player==one and d.side==0 and d.hero(1)!=one,"player one is still player one")
	check(g.port==0,"and keeps the first controller")
	check(d.hero(1).position.distance_to(one.position)<2.6,"the two stand side by side")
	check(d.their(&"health")==s.max_hearts(),"with a full row of hearts")
	d.leave()
	check(not d.on and not d.mine[0].visible,"and can leave at once")
	g.mode = "invite"
	pad(JOY_BUTTON_A,0)
	check(d.on and d.device==0 and g.port!=0,"with a single controller, the friend gets it")
	d.leave()
	check(g.port==0,"which goes back afterwards")
	g.mode = "invite"
	g.slot = 0
	key(KEY_ENTER)
	check(d.on and d.device==-1,"or both share the keyboard")

func walking(one):
	var before = one.position
	hold(KEY_RIGHT,true)
	var there = d.hero(1).position
	tick(30)
	hold(KEY_RIGHT,false)
	check(d.hero(1).position.distance_to(there)>1.0,"the arrows move the second hero")
	check(one.position.distance_to(before)<.05,"and no longer the first")
	d.beside()
	tick(20)
	there = d.hero(1).position
	hold(KEY_W,true)
	tick(20)
	hold(KEY_W,false)
	check(one.position.distance_to(before)>.6 and Vector3(there-d.hero(1).position).length()<.05,"W moves the first and not the second")
	tick(20)
	key(KEY_N)
	tick(4)
	check(d.soul(1).position.y>.2 and g.spirit.position.y<.05,"one jumps, the other stands")
	tick(60)
	key(KEY_U)
	check(d.their(&"dash")>0 and g.dash<=0,"one rolls, the other stands")
	tick(40)
	enter(3)
	var el = g.element
	var other = d.their(&"element")
	key(KEY_B)
	check(d.their(&"element")!=other and g.element==el,"each picks an element of their own")
	key(KEY_1 if g.element!=0 else KEY_2)
	check(g.element!=el and d.their(&"element")!=other,"in both directions")
	enter(0)
	d.put(one.position+Vector3(0,0,24),Vector3.FORWARD)
	tick(2)
	check(d.carried,"a straggler is fetched in a bubble")
	tick(160)
	check(not d.carried and d.hero(1).position.distance_to(one.position)<3,"and set down beside the first")
	var falls = s.falls
	var hearts = g.health
	d.within(func(): s.slip())
	check(d.carried and s.falls==falls and g.health==hearts,"a fall of the second costs nobody anything")
	tick(160)
	var wallet = s.wallet
	var coin = s.world.props.filter(func(q): return q.kind=="coin" and q.on)[0]
	d.put(coin.p,Vector3.FORWARD)
	d.touch(1/60.0)
	d.within(func(): for i in 30: d.touch(1/60.0))
	check(s.wallet>wallet or not coin.on,"the second hero picks things up")
	d.beside()
	tick(3)

func fighting(one):
	var b = g.battle
	b.clear()
	var solo = b.spawn(0,one.position+Vector3(0,0,-3)) if b.has_method("spawn") else null
	if solo==null:
		enter_ring()
		solo = b.enemies[0]
	var full = solo.maximum
	check(full>0,"somebody to fight")
	var hearts = [g.health,d.their(&"health")]
	g.invincible = 0
	d.within(func(): g.invincible = 0)
	g.hurt_player()
	check(g.health==hearts[0]-1 and d.their(&"health")==hearts[1],"a blow lands on one hero only")
	d.beside()
	d.within(func(): g.invincible = 0)
	g.invincible = 0
	g.test_hit(d.hero(1).position,.4)
	check(d.their(&"health")==hearts[1]-1,"wherever the second stands, a blow can land")
	g.invincible = 0
	d.within(func(): g.invincible = 0)
	g.test_hit((one.position+d.hero(1).position)*.5,4.0)
	check(g.health==hearts[0]-2 and d.their(&"health")==hearts[1]-2,"a wide one hits both")
	g.health = s.max_hearts()
	d.within(func(): g.health = s.max_hearts())
	# A strike and a cast by the second hero.
	solo.hp = solo.maximum
	d.put(solo.position+Vector3(0,0,1.7),Vector3.FORWARD)
	key(KEY_I)
	key(KEY_I,false)
	var hp = solo.hp
	for i in 60:
		tick()
		if not is_instance_valid(solo) or solo.hp<hp: break
	check(not is_instance_valid(solo) or solo.hp<hp,"the second hero's blade bites")
	tick(50)
	if b.enemies.is_empty(): enter_ring()
	solo = b.enemies[0]
	var shots = b.shots.size()
	d.within(func():
		g.recovery = 0
		b.cooldown = 0)
	key(KEY_O)
	tick(4)
	check(b.shots.size()!=shots or d.their_hands(&"cooldown")>0,"and casts")
	# A reaction shared by two.
	solo.mark = -1
	solo.chord = 0
	solo.hp = 9999
	b.surge = .2
	d.within(func(): b.surge = .2)
	b.mark_hit(solo,0,false)
	var mine = [b.surge,d.their_hands(&"surge")]
	check(solo.mark==0,"player one leaves a mark")
	var got = d.within(func(): return b.mark_hit(solo,1,false))
	check(got>19 and d.their_hands(&"surge")>mine[1] and b.surge>mine[0],"player two answers it, and both are paid")
	solo.mark = -1
	solo.chord = 0
	b.mark_hit(solo,0,false)
	var less = b.mark_hit(solo,1,false)
	check(less<got,"answering yourself is worth the old amount")
	b.surge = 1.0
	d.within(func(): b.surge = 1.0)
	solo.hp = 9999
	solo.position = one.position+Vector3(2,0,0)
	b.nova()
	hp = solo.hp
	d.beside()
	d.within(func(): b.nova())
	check(d.rang==[-9.0,-9.0] and solo.hp<hp-60,"two novas together ring twice")
	b.surge = 0
	b.clear()
	s.arena = null

func enter_ring():
	var a = s.world.arenas[0]
	s.place_hero(a.center)
	d.beside()
	s.enter_arena(a)
	tick(200)

func helping():
	d.beside()
	g.battle.clear()
	s.arena = null
	g.invincible = 0
	g.health = 1
	g.hurt_player()
	check(g.mode=="play" and d.out[0],"one down is not the end")
	key(KEY_SPACE)
	check(g.jump<=0,"whoever is down stays down")
	d.put(g.player.position+Vector3(5,0,0),Vector3.FORWARD)
	tick(30)
	check(d.out[0] and d.help[0]==0,"from far away nothing happens")
	d.put(g.player.position+Vector3(1,0,0),Vector3.FORWARD)
	tick(100)
	check(not d.out[0] and g.health==2,"standing close helps them up with two hearts")
	d.within(func():
		g.health = 1
		g.invincible = 0
		g.hurt_player())
	check(d.out[1] and g.mode=="play","the second can go down too")
	for way in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var q = g.player.position+way*3.2
		if s.world.footing(q,q.y+.5):
			d.put(q,way)
			break
	for i in 900:
		g.health = 5
		tick()
		if not d.out[1]: break
	check(not d.out[1] and d.their(&"health")==1,"and wakes alone in the end, with one heart")
	g.health = 1
	g.invincible = 0
	g.hurt_player()
	d.within(func():
		g.health = 1
		g.invincible = 0
		g.hurt_player())
	check(g.mode=="lost","both down is the end")
	g.respawn()
	g.mode = "play"
	check(not d.out[0] and not d.out[1] and g.health==s.max_hearts() and d.their(&"health")==s.max_hearts(),"and both start again")
	check(d.side==0,"nobody has changed places")

func scenes():
	tick(3)
	d.put(g.player.position+Vector3(0,0,9),Vector3.FORWARD)
	s.speak([["wick","Hello."],["wick","Goodbye."]])
	tick(2,false)
	check(g.mode=="talk" and d.hero(1).position.distance_to(g.player.position)<3,"both are there when people talk")
	s.end_scene()
	tick(2)
	check(g.mode=="play" and d.on and d.hero(1).visible,"and afterwards")

func places():
	for hour in [1,2,3,4,5,6,-1,0]:
		enter(hour)
		check(d.on and d.hero(1).position.distance_to(g.player.position)<3.5,"hour %d starts with two"%hour)
		check(s.world.footing(d.hero(1).position,d.hero(1).position.y+.5)!=null,"on solid ground")
		tick(120)
		check(d.side==0 and g.mode=="play","two seconds of it leave everything in its place")
	# Every ride and chase, with a passenger.
	for hour in 7:
		enter(hour)
		for r in s.world.runs:
			var chase = r.has_method("wake")
			if chase:
				s.place_hero(r.plats[0].p)
				s.stand = r.plats[0]
				for i in 200:
					tick()
					if r.state=="run": break
				check(r.state=="run","%s begins"%r.name_)
				tick(90)
				check(d.on and d.side==0,"%s takes two"%r.name_)
				r.state = "over"
				s.pursuit = null
				s.flight = null
				d.carried = false
		for item in s.world.props.filter(func(q): return q.kind=="mount"):
			var ride = item.ride
			if not ride.has_method("hop"): continue
			s.place_hero(item.p)
			d.beside()
			ride.board()
			tick(150)
			check(ride.on and d.carried and d.hero(1).position.distance_to(g.player.position)<4,"ride %d carries both"%hour)
			if ride.style.form!="air":
				for i in 200:
					g.invincible = 1
					tick()
					if ride.b<=.02 and ride.falling<=0: break
				key(KEY_N)
				tick(3)
				check(ride.b>.05,"and either can make it hop")
			s.respawn()
			tick(2)
			check(not d.carried and d.hero(1).visible,"and sets both down")
	enter(0)

func outing():
	check(d.on,"two before the outing")
	s.outing = {"set":true}
	d.arrive()
	check(not d.on and d.joined and not d.hero(1).visible,"outings are for one")
	s.outing = null
	d.arrive()
	check(d.on and d.hero(1).visible,"and the other is back afterwards")

func leaving(one,alone):
	key(KEY_ESCAPE)
	g.slot = g.menu_items().find("Player two leaves")
	check(g.slot>=0,"the pause page lets them go")
	key(KEY_ENTER)
	check(not d.on and not d.joined and g.mode=="play" and g.player==one,"player one goes on alone")
	hold(KEY_RIGHT,true)
	var p = one.position
	tick(20)
	hold(KEY_RIGHT,false)
	check(one.position.distance_to(p)>.5,"with the arrows back")
	g.health = 1
	g.invincible = 0
	g.dash = 0
	g.hurt_player()
	check(g.mode=="lost","and alone, down is down")
	d.join(-1)
	s.close() if s.has_method("close") else null
	check(not d.joined,"leaving the story sends everybody home")
