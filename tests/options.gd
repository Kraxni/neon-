extends SceneTree
## Languages, keys, difficulty, comfort settings and the three story books.
const Tongue = preload("res://game/tongue.gd")
const Keys = preload("res://game/keys.gd")
const Words = preload("res://game/saga_script.gd")
const Cast = preload("res://game/saga_cast.gd")
var g
var count = 0
var failed = 0

func check(ok,what):
	count += 1
	if ok: return
	failed += 1
	print("FAIL  ",what)

func _initialize(): call_deferred("run")

func spawn(path):
	if g: g.free()
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	g.sound.mute(true)

func press(code,down=true):
	var e = InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	g._unhandled_input(e)

func gather(node,into):
	if node is String: into.append(node)
	elif node is Dictionary:
		for key in ["say","ask"]: if node.has(key): gather_line(node[key],into)
		if node.has("options"):
			for o in node.options:
				into.append(o[0])
				gather_line(o[2],into)

func gather_line(list,into):
	if list is String:
		into.append(list)
		return
	for item in list:
		if item is Array: into.append(item[1])
		else: gather(item,into)

func spoken():
	var all = []
	for id in Words.SCENES: gather_line(Words.SCENES[id],all)
	for i in Words.BANTER: gather_line(Words.BANTER[i],all)
	for i in Words.ASIDES: gather_line(Words.ASIDES[i],all)
	gather_line(Words.COLD,all)
	for who in Words.CHAT: for talk in Words.CHAT[who]: all += talk
	for name in Words.TAUNTS: gather_line(Words.TAUNTS[name],all)
	for l in Words.LETTERS: all += l
	for c in Words.CHAPTERS: all += [c.name,c.sub]
	for w in Words.WARES: all += [w.name,w.note]
	all += Words.FALLS+Words.COLD_FALLS+Words.QUIET_FALLS+Words.CHEERS+Words.PARRIES+Cast.TITLES.values()
	var Moments = load("res://game/moments.gd")
	all += Moments.TRACK+Moments.RAILS+Moments.AIR+["Run!","Low bridge!","7 of 9","7 in a row"]
	for table in [Moments.RIDES,Moments.CHASES,Moments.DECKS]:
		for id in table:
			all += [table[id].title,table[id].goal]
			if table[id].has("text"): all.append(table[id].text)
			for l in table[id].get("says",[]): all.append(l[2])
	for id in load("res://game/ride.gd").STYLES: all.append(load("res://game/ride.gd").STYLES[id].text)
	var tips = load("res://game/saga_hud.gd").TIPS
	for id in tips: all += tips[id] if tips[id] is Array else [tips[id]]
	var Company = load("res://game/company.gd")
	for who in Words.CALLS: for page in Words.CALLS[who]: all += page
	for who in Company.ORDER: all += [Words.JOINS[who][0],Company.DOES[who],Company.ACTS[who],"With you: "+Cast.NAMES[who],Cast.NAMES[who]+" will come when you ring"]
	all += ["The bell is warm    •    Press {Z}","Come with me, next time.","Another day.","From the dark","Snipped"]
	all += Words.MEETINGS.values()+["Found you","Put out","In two"]
	# Wagers, coats, and every line on the board and the pages around it.
	var Wagers = load("res://game/wagers.gd")
	for q in Wagers.WAGERS+[Wagers.ROUND]: all += [q.name,q.text,q.rule,q.win,q.lose]
	for e in Wagers.ENCORES: all += [e.title,e.name,e.win,e.lose]
	# The night, the album and the darkroom.
	var Night = load("res://game/small_hours.gd")
	all += [Night.NIGHT.name,Night.NIGHT.text,Night.NIGHT.rule,Night.NIGHT.win,Night.NIGHT.lose]+Night.HOURS
	for f in Night.FAVOURS: all += [f.name,f.text]
	var Album = load("res://game/album.gd")
	for e in Album.FOES+Album.CHAMPIONS: all += [e.name,e.lore,e.tip]
	all += load("res://game/darkroom.gd").PAPERS+load("res://game/darkroom.gd").POSES+["The album","Take a picture","Restore three hours first"]
	all += Wagers.NEXT+Wagers.COATS.map(func(c): return c.name)
	var quoted = RegEx.create_from_string("\"([^\"]*)\"")
	var starts = RegEx.create_from_string("^[A-Z%].*[a-z]{2}")
	for file in ["notice_board","outing","album","darkroom"]:
		var found = quoted.search_all(FileAccess.get_file_as_string("res://game/%s.gd"%file)).map(func(m): return m.get_string(1))
		found = found.filter(func(t): return starts.search(t)!=null and not t in ["GeometryInstance3D","MeshInstance3D","Node3D","Elementa","Next medal at "])
		check(found.size()>9,"%s speaks (%d)"%[file,found.size()])
		all += found.map(func(t): return t.strip_edges())
	all.append("Next medal at 1:55")
	# Every objective, read straight out of the levels.
	var aim = RegEx.create_from_string("w\\.goal\\([^\"]*\"[^\"]*\".*?,\"([^\"]+)\",\"[^\"]*\"\\)")
	for file in ["saga_levels","saga_acts"]:
		var found = aim.search_all(FileAccess.get_file_as_string("res://game/%s.gd"%file))
		check(found.size()>=14,"%s names its objectives (%d)"%[file,found.size()])
		all += found.map(func(m): return m.get_string(1))
	return all.filter(func(s): return s.lstrip(".")!="").map(func(s): return s.replace("%d","7"))

func languages():
	Tongue.choose("fr")
	var lost = spoken().filter(func(s): return Tongue.render(s)==null)
	for s in lost: print("      untranslated: ",s)
	check(lost.is_empty(),"%d story lines have no French"%lost.size())
	check(Tongue.of("Wave 3 of 12")=="Vague 3 sur 12","numbers survive translation")
	check(Tongue.of("Talk to The Evening")=="Parler au Soir","names sit well in a sentence")
	check(Tongue.of("Music   /   75%")=="Musique   /   75%","settings are translated by halves")
	var font = g.hud.bold
	for table in Tongue.BOOKS.fr.values():
		for c in table: if c!=" " and c!="\u00a0" and not font.has_char(c.unicode_at(0)): check(false,"no glyph for "+c)
	Tongue.choose("en")
	check(Tongue.of("Wave 3 of 12")=="Wave 3 of 12","English is left alone")

func rows_and_pages():
	g.activate("Settings")
	var o = g.options
	for i in o.SHEETS.size():
		o.sheet = i
		for id in o.rows():
			if id in [o.REBIND,o.SCREEN]: continue
			var before = o.label(id)
			g.change_setting(id,1)
			check(o.label(id)!=before,"setting %d answers"%id)
			g.change_setting(id,-1)
			check(o.label(id)==before,"setting %d goes back"%id)
	o.sheet = 0
	press(KEY_TAB)
	check(o.sheet==1,"tab turns the page")
	press(KEY_Q)
	check(o.sheet==0,"and back")
	g.change_setting(o.LANGUAGE)
	g.change_setting(o.TEXT)
	g.change_setting(o.COLOURS)
	g.change_setting(o.LEVEL)
	g.load_options()
	check(Tongue.lang=="fr" and o.large and o.aid and o.level==2,"choices are kept")
	g.change_setting(o.LANGUAGE)
	g.change_setting(o.LEVEL,-1)
	g.change_setting(o.TEXT)
	g.change_setting(o.COLOURS)
	g.activate("Back")

func keys():
	g.activate("Settings")
	g.options.sheet = 1
	g.activate("Change the keys")
	check(g.mode=="keys","key page opens")
	g.slot = 6
	press(KEY_ENTER)
	check(g.options.waiting==6,"waits for a key")
	press(KEY_J)
	check(Keys.source(KEY_J)==KEY_H and Keys.source(KEY_H)==KEY_J,"a taken key is swapped, never lost")
	press(KEY_ENTER)
	press(KEY_ESCAPE)
	check(g.options.waiting<0 and g.mode=="keys" and Keys.source(KEY_J)==KEY_H,"escape keeps the old key")
	press(KEY_ENTER)
	press(KEY_3)
	check(Keys.source(KEY_3)==KEY_3,"element keys cannot be taken")
	check(Keys.fill("{H} / {Space}")=="J / Space","hints name the real key")
	g.load_options()
	check(Keys.source(KEY_J)==KEY_H,"keys are kept")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	g.saga.begin(false)
	while g.mode=="talk": g.saga.skip_scene()
	g.blade.reset()
	press(KEY_J)
	check(g.blade.busy(),"the new key strikes")
	Keys.reset()
	g.options.store()
	g.saga.close()

func difficulty():
	var o = g.options
	var seen = []
	for level in 3:
		o.level = level
		g.saga.begin(false)
		while g.mode=="talk": g.saga.skip_scene()
		var arena = g.saga.world.arenas[0]
		g.saga.place_hero(arena.center)
		g.saga.enter_arena(arena)
		while g.mode=="talk": g.saga.skip_scene()
		var foe = g.battle.enemies[0]
		foe.show_tell(1.0)
		g.invincible = 0
		g.dash = 0
		var hearts = g.max_hearts()
		g.hurt_player()
		seen.append([foe.maximum,foe.timer,hearts,g.invincible])
		check(absf(foe.windup-foe.timer)<.001,"the shrinking ring follows the longer wind-up")
		g.saga.close()
	check(seen[0][0]<seen[1][0] and seen[1][0]<seen[2][0],"foes grow tougher %s"%[seen])
	check(seen[0][1]>seen[1][1] and seen[1][1]>seen[2][1],"blows come faster")
	check(seen[0][2]==7 and seen[1][2]==5,"two more hearts in the gentle story")
	check(seen[0][3]>seen[2][3],"more mercy after a hit")
	o.level = 1

func books():
	var s = g.saga
	s.volume = 0
	s.begin(false)
	s.wallet = 41
	s.save()
	s.close()
	check(g.menu_items().slice(0,2)==["Continue story","The story books"],"the front page offers the open story first")
	g.activate("The story books")
	check(g.mode=="story","a saved story opens the book")
	g.activate("Other stories")
	check(g.mode=="stories" and g.menu_items().size()==4,"three books and a way back")
	g.activate(g.menu_items()[1])
	check(s.volume==1 and g.menu_items()[0]=="New story","the second book is empty")
	g.activate("New story")
	s.wallet = 7
	s.save()
	s.close()
	check(g.config.get_value("story","wallet",0)==41 and g.config.get_value("story2","wallet",0)==7,"books never mix")
	var path = g.save_path
	spawn(path)
	check(g.saga.volume==1 and g.saga.read("wallet",0)==7,"the open book is remembered")
	g.mode = "stories"
	g.activate(g.menu_items()[0])
	g.activate("Continue story")
	check(g.saga.wallet==41,"the first book is still there")
	g.saga.close()

func run():
	var path = "user://options-%d.cfg"%Time.get_ticks_usec()
	spawn(path)
	Tongue.choose("en")
	check(g.options.level==1 and not g.options.large and not g.options.aid,"plain defaults")
	languages()
	rows_and_pages()
	keys()
	difficulty()
	books()
	g.free()
	for p in [path]: DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("%d option checks, %d failed"%[count,failed])
	quit(mini(failed,1))
