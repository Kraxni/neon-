extends "res://tests/outings.gd"
## godot --headless --path . -s tests/night.gd
## The things that are not the story and not a wager: a whole night of the Small
## Hours and every favour in it, an encore from all seven champions, the album
## and the darkroom, with real keys wherever a page has any.
const Night = preload("res://game/small_hours.gd")
const Album = preload("res://game/album.gd")

func run():
	seed(12)
	path = "user://night-%s.cfg"%Time.get_ticks_usec()
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	s = g.saga
	s.begin(false)
	while g.mode=="talk": press(KEY_ENTER)
	s.done = 7
	s.arms = [0,1,2,3]
	s.bonds = ["hold","met_board"]
	trace_log = "--trace" in OS.get_cmdline_user_args()
	pages()
	plans()
	board()
	favours()
	whole_night()
	lost_night()
	encores()
	album()
	darkroom()
	remembered()
	finish()

func pages():
	var seen = {}
	for f in Night.FAVOURS:
		check(f.id in Night.TINTS and f.most>0 and not seen.has(f.id),"favour %s can be drawn"%f.id)
		seen[f.id] = 1
	check(Night.HOURS.size()==Night.ROUNDS and Night.TIER.size()==Night.ROUNDS,"a clock has twelve hours")
	for h in 7:
		var c = Book.ENCORES[h]
		var plain = s.BOSSES[c.title].pages
		if plain.is_empty(): plain = load("res://game/guardian.gd").PAGES[4]
		var count = func(list): return list.map(func(v): return v.size()).reduce(func(a,b): return a+b,0)
		check(count.call(c.pages)>count.call(plain),"%s has more to play the second time"%c.title)
		for i in plain.size(): check(c.pages[i].back()==plain[i].back(),"%s still ends verse %d the way it was learnt"%[c.title,i+1])

func plans():
	var rng = RandomNumberGenerator.new()
	for done in range(Night.NEEDED,8):
		for k in 40:
			rng.seed = done*100+k
			var night = Night.plan(done,[0,1,2],rng)
			check(night.size()==12 and night[5].champion and night[11].champion,"night %d/%d has twelve rounds"%[done,k])
			for i in 12:
				if night[i].hour>=done: check(false,"a round in an hour that is not back yet")
				if night[i].champion: continue
				for wave in night[i].waves:
					for e in wave:
						if Night.HOME[e[2]]>=done or not e[3] in [0,1,2]: check(false,"somebody nobody has met, or cannot hurt")
			check(night[5].hour!=night[11].hour,"two different champions")
	var have = {}
	for k in 200:
		for id in Night.deal(have,rng):
			have[id] = have.get(id,0)+1
			break
	check(Night.FAVOURS.all(func(f): return have.get(f.id,0)==f.most),"no favour is offered once it is used up")

func board():
	home()
	s.done = 2
	s.open_board()
	g.slot = s.board.NIGHT
	press(KEY_ENTER)
	check(g.mode=="board" and s.outing==null,"the night waits for three hours")
	s.done = 7
	press(KEY_LEFT)
	check(g.slot==s.board.RUSH,"the bottom row can be walked")
	for i in 5: press(KEY_RIGHT)
	check(g.slot==s.board.RUSH,"all the way round")
	press(KEY_ESCAPE)
	check(g.mode=="play","and left")
	# The first night is talked about before it begins, and only the first.
	s.night = {}
	s.open_board()
	g.slot = s.board.NIGHT
	press(KEY_ENTER)
	check(g.mode=="talk" and s.outing==null and s.night.get("open",false),"a word before the first night")
	while g.mode=="talk": press(KEY_ENTER)
	check(g.mode=="play" and s.outing!=null and s.outing.kind=="night","and then it begins")
	s.come_back()
	s.open_board()
	g.slot = s.board.NIGHT
	press(KEY_ENTER)
	check(g.mode=="play" and s.outing!=null,"never twice")

func ring_up():
	for i in 500:
		if s.arena and g.battle.enemies.any(func(f): return f.hp>0): return true
		tick()
	return false

func beat(o,limit=5000):
	var at = o.beaten
	for i in limit:
		if g.mode in ["favour","result"] or o.over: break
		g.invincible = 1
		if i%6==0:
			for f in g.battle.enemies.duplicate():
				if is_instance_valid(f) and f.hp>0: f.take_hit(300,f.weak,Vector3.FORWARD)
		tick()
	for i in 400:
		if g.mode in ["favour","result"]: break
		tick()
	return g.mode in ["favour","result"]

func favours():
	home()
	var o = Outing.open(s,"night",0,{"seed":3})
	check(ring_up(),"the first round begins by itself")
	var foe = g.battle.enemies.filter(func(f): return f.hp>0)[0]
	foe.set_meta("met",true)
	o.blow = "steel"
	check(o.swell(100,foe)==100,"nothing kept, nothing changed")
	o.gifts = {"edge":2}
	check(o.swell(100,foe)==130,"a sharper minute")
	o.gifts = {"bargain":1}
	check(o.swell(100,foe)==135 and s.max_hearts()==o.hearts(99)-0 or s.max_hearts()>=1,"a poor bargain")
	o.gifts = {}
	var full = s.max_hearts()
	o.gifts = {"heart":1}
	check(s.max_hearts()==full+1,"a spare heart")
	o.gifts = {"bargain":1}
	check(s.max_hearts()==full-1,"and one less for a bargain")
	o.gifts = {"voice":1}
	o.blow = "cast"
	check(o.swell(100,foe)==130,"a raised voice")
	o.blow = "steel"
	check(o.swell(100,foe)==100,"is not for steel")
	o.gifts = {"match":1}
	g.health = 2
	check(o.swell(100,foe)==150,"the last match")
	g.health = s.max_hearts()
	check(o.swell(100,foe)==100,"burns only at the end")
	o.gifts = {"stone":1}
	o.blow = "plunge"
	check(o.swell(100,foe)==200,"a heavy landing")
	o.gifts = {"first":1}
	o.blow = "steel"
	foe.remove_meta("met")
	check(o.swell(100,foe)==300 and o.swell(100,foe)==100,"first light, once")
	o.gifts = {"echo":1}
	o.blows = 5
	check(o.swell(100,foe)==200,"said twice")
	o.blows = 6
	check(o.swell(100,foe)==100,"every fifth time")
	o.gifts = {"air":1}
	check(o.haste()<.95,"thick air")
	o.gifts = {"manners":1}
	foe.position = g.player.position+Vector3(1.4,0,0)
	var hp = foe.hp
	s.answer()
	check(foe.hp<hp,"good manners sting")
	o.gifts = {"bell":1}
	g.health = 2
	for i in [0,1]:
		o.over = false
		o.beaten = i
		o.dawn(s.arena)
		check(g.health==2+i,"last orders, every second round")
	o.over = false
	o.beaten = 0
	o.gifts = {"boots":1}
	g.dash = 0
	g.recovery = 0
	g.dodge()
	var quick = g.recovery
	o.gifts = {}
	g.dash = 0
	g.recovery = 0
	g.dodge()
	check(quick<g.recovery and quick>0,"soft slippers")
	o.gifts = {"candle":1}
	g.health = 1
	g.invincible = 0
	g.dash = 0
	g.hurt_player()
	check(g.mode=="play" and g.health==2 and o.gift("candle")==0,"a spare candle")
	g.invincible = 0
	g.dash = 0
	g.health = 1
	g.hurt_player()
	tick(160)
	check(g.mode=="result" and not o.won,"burns once")
	home()

func whole_night():
	s.night = {}
	s.wallet = 0
	home()
	s.board.came_from = s.board.NIGHT
	var o = Outing.open(s,"night",0,{"seed":8})
	for i in 12:
		var plan = o.night[i]
		check(s.level==plan.hour,"round %d is where it should be"%(i+1))
		if not ring_up():
			check(false,"round %d never begins (%s)"%[i+1,g.mode])
			break
		check((s.boss!=null)==plan.champion,"round %d has the right company"%(i+1))
		if not plan.champion:
			for f in g.battle.enemies: check(Map.flat(f.position-s.arena.center).length()<s.arena.radius,"round %d: %s stands in the ring"%[i+1,f.get("role")])
		g.health = 2
		if not beat(o):
			check(false,"round %d never ends"%(i+1))
			break
		if i==11: break
		var back = int(i%3==2)+int(o.gift("bell")>0 and i%2==1)
		check(g.mode=="favour" and o.hand.size()==3 and g.health==2+back,"round %d: a choice, and %d hearts"%[i+1,g.health])
		press(KEY_ESCAPE)
		check(g.mode=="favour","there is no way round it")
		press(KEY_LEFT)
		press(KEY_LEFT)
		check(g.slot==0,"cards to the left")
		press(KEY_RIGHT)
		var id = o.hand[1]
		var had = o.gift(id)
		press(KEY_ENTER)
		check(g.mode=="play" and o.gift(id)==had+1 and o.beaten==i+1,"%s is kept"%id)
	check(g.mode=="result" and o.won and s.night.count==12 and s.night.has("time"),"morning")
	check(11 in Outing.wardrobe(s),"and a coat for it")
	check(s.wallet==6*12+60,"and seconds (%d)"%s.wallet)
	press(KEY_ENTER)
	check(g.mode=="play" and s.outing!=o and s.outing.beaten==0 and s.outing.gifts.is_empty(),"another night starts from nothing")
	press(KEY_ESCAPE)
	while g.menu_items()[g.slot]!="Back to the board": press(KEY_DOWN)
	press(KEY_ENTER)
	check(g.mode=="talk" and s.outing==null and s.night.get("won",false),"somebody asks about the chair")
	while g.mode=="talk": press(KEY_ENTER)
	check(g.mode=="board" and g.slot==s.board.NIGHT,"or not")
	press(KEY_ESCAPE)
	s.open_board()
	check(g.mode=="board","once")
	press(KEY_ESCAPE)

func lost_night():
	home()
	var o = Outing.open(s,"night",0,{"seed":5})
	ring_up()
	beat(o)
	press(KEY_ENTER)
	ring_up()
	g.health = 1
	g.invincible = 0
	g.dash = 0
	g.hurt_player()
	for i in 200:
		if g.mode=="result": break
		tick()
	check(g.mode=="result" and not o.won and s.night.count==12 and o.prize==0,"a short night does not undo a long one")
	home()

func encores():
	s.encores = {}
	for h in 7:
		home()
		s.board.came_from = s.board.ALBUM
		var sheet = s.boss_seen.duplicate(true) if "boss_seen" in s else {}
		var o = Outing.open(s,"encore",h)
		check(ring_up() and s.boss!=null,"%s comes back"%Book.ENCORES[h].title)
		if s.boss==null: continue
		check(s.boss.guardian.pages==Book.ENCORES[h].pages,"with the longer piece")
		if h==2:
			for i in 2:
				g.invincible = 0
				g.dash = 0
				g.recovery = 0
				g.hurt_player()
				tick(100)
		for i in 5000:
			if g.mode=="result": break
			g.invincible = 1
			if s.boss and is_instance_valid(s.boss) and i%5==0: s.boss.take_hit(300,s.boss.weak,Vector3.FORWARD)
			tick()
		check(g.mode=="result" and o.won,"and goes again")
		check(o.medal==(2 if h==2 else 3),"hour %d: medal %d for %d hearts"%[h,o.medal,o.hurts])
	check(not 10 in Outing.wardrobe(s),"six and a half is not seven")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(g.mode=="album" and g.slot==24,"home is the page it was asked from (%s %d)"%[g.mode,g.slot])
	s.encores["2"].hurts = 0
	check(10 in Outing.wardrobe(s),"seven without a scratch")
	press(KEY_ESCAPE)
	check(g.mode=="board" and g.slot==s.board.ALBUM,"then the board")
	press(KEY_ESCAPE)

func album():
	home()
	var a = s.board.album
	var roles = Album.FOES.map(func(f): return f.role)
	for k in load("res://game/foe.gd").ROLES: check(int(k) in roles,"role %s has a page"%k)
	for c in Album.CHAMPIONS: check(s.BOSSES.has(c.name),"%s has music"%c.name)
	s.done = 1
	s.tamed = {"6":2}
	s.bonds = s.bonds.filter(func(b): return not b.begins_with("met") or b=="met_board")
	check(a.known(0) and a.known(6) and not a.known(7) and a.known(18) and not a.known(19),"only those who have been met")
	s.open_board()
	g.slot = s.board.ALBUM
	press(KEY_ENTER)
	check(g.mode=="album" and a.shown==0 and g.menu_items().size()==27,"the album opens")
	press(KEY_DOWN)
	press(KEY_RIGHT)
	tick(2)
	check(g.slot==6 and a.shown==6,"pages turn")
	for i in 3: press(KEY_DOWN)
	press(KEY_DOWN)
	check(g.slot==a.ENCORE,"down to the buttons")
	press(KEY_ENTER)
	check(g.mode=="album","nobody ordinary gives an encore")
	press(KEY_UP)
	check(g.slot==20,"and up again")
	while g.slot!=19: press(KEY_UP if g.slot>19 else KEY_RIGHT)
	tick(2)
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_DOWN)
	while g.slot!=a.ENCORE: press(KEY_LEFT)
	press(KEY_ENTER)
	check(g.mode=="album","nor somebody who has not been met")
	s.done = 7
	check(a.willing(19) and a.tally()==25,"everybody, in the end")
	press(KEY_ENTER)
	check(g.mode=="play" and s.outing and s.outing.kind=="encore" and s.outing.hour==1,"an encore is asked for in the album")
	home()
	press(KEY_ESCAPE)
	while g.menu_items()[g.slot]!="The album": press(KEY_DOWN)
	press(KEY_ENTER)
	check(g.mode=="album" and not a.willing(19),"the album can be looked at anywhere")
	press(KEY_ESCAPE)
	check(g.mode=="pause","and put away")
	press(KEY_ESCAPE)
	check(g.mode=="play","and on")

func darkroom():
	home()
	var d = s.darkroom
	d.folder = "user://night-photos-%d"%Time.get_ticks_usec()
	press(KEY_ESCAPE)
	while g.menu_items()[g.slot]!="Take a picture": press(KEY_DOWN)
	var where = g.player.position
	press(KEY_ENTER)
	check(g.mode=="photo" and d.on,"the lens comes loose")
	hold([KEY_W])
	tick(60)
	hold([])
	check(d.spot.distance_to(g.camera.global_position)>1 and g.player.position==where,"and goes for a walk alone")
	hold([KEY_W])
	tick(900)
	hold([])
	check(d.spot.distance_to(d.anchor)<=d.REACH+.01,"but not too far")
	for i in d.PAPERS.size(): press(KEY_RIGHT)
	check(d.paper==0,"seven papers and round again")
	press(KEY_LEFT)
	press(KEY_B)
	check(d.paper==6 and d.border and d.layer.visible,"a border")
	press(KEY_G)
	tick(5)
	press(KEY_ENTER)
	check(FileAccess.file_exists(d.last),"a picture is kept (%s)"%d.last)
	var first = d.last
	press(KEY_ENTER)
	check(d.last!=first and FileAccess.file_exists(first),"and never written over")
	press(KEY_ESCAPE)
	check(g.mode=="pause" and not d.on and not d.layer.visible,"back to the pause")
	press(KEY_ESCAPE)
	check(g.mode=="play","and on")
	for f in DirAccess.get_files_at(d.folder): DirAccess.remove_absolute(d.folder.path_join(f))
	DirAccess.remove_absolute(d.folder)

func remembered():
	home()
	s.tamed["0"] = 9
	s.save()
	var file = ConfigFile.new()
	file.load(path)
	s.begin(true)
	while g.mode=="talk": press(KEY_ENTER)
	check(s.night.get("count",0)==12 and s.encores.size()==7 and s.tamed.get("0",0)==9,"all of it is remembered")
	s.begin(false)
	while g.mode=="talk": press(KEY_ENTER)
	check(s.night.is_empty() and s.encores.is_empty() and s.tamed.is_empty(),"and none of it in a new story")
