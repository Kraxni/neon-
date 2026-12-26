extends SceneTree
## Languages, keys, difficulty, comfort settings and the three saved days.
const Tongue = preload("res://game/tongue.gd")
const Keys = preload("res://game/keys.gd")
const Words = preload("res://game/saga_script.gd")
var g
var count = 0
var failed = 0

func check(ok,what):
	count += 1
	if ok: return
	failed += 1
	print("FAIL  ",what)

func _initialize(): call_deferred("run")

# Keys meant for the game once went into an open script and stopped it, three times.
# A machine that cannot keep up is asked for less, one thing at a time.
func easing():
	var c = g.options.clarity
	var held = c.held
	c.held = false
	c.use(false)
	c.use(true)
	var top = c.step
	var seen = []
	for i in 9:
		c.judge(30.0,31.0)
		seen.append([c.step,c.tired,c.eased])
	check(c.step==0 and c.tired and c.eased==c.EASED.size()-1,"a slow card ends at the least")
	check(seen[top]==[0,true,0],"plain edges come before a smaller picture")
	check(is_equal_approx(g.get_viewport().scaling_3d_scale,c.EASED[-1]),"and the picture is drawn smaller")
	c.judge(2.0,8.0)
	check(c.eased==c.EASED.size()-2,"a bad minute is forgiven")
	c.judge(30.0,31.0)
	c.judge(2.0,8.0)
	check(c.eased==c.EASED.size()-1,"but only once")
	c.first()
	c.step = 0
	c.tired = true
	c.judge(9.0,10.0)
	check(c.eased==0,"a card that manages sixty a second is left alone")
	c.use(false)
	c.first()
	c.judge(30.0,31.0)
	check(c.eased==1 and g.get_viewport().scaling_3d_scale<1,"without smooth edges there is still that to save on")
	c.first()
	c.use(g.options.edges and not g.low)
	c.held = held

# Behind the dark everything is shown once, and then it lets go.
func dark():
	var r = g.rehearsal
	check(not r.busy(),"nothing is rehearsed where nothing is seen")
	r.forced = true
	r.known = false
	r.effects()
	check(r.busy(),"the first dark is for the effects")
	var n = 0
	while r.busy() and n<200:
		await process_frame
		n += 1
	check(n<30 and r.props.is_empty() and not r.lamp.visible,"it is over in a moment and leaves nothing (%d)"%n)
	g.saga.begin(false)
	g.saga.done = 6
	for hour in [0,4]:
		g.saga.enter(hour)
		check(r.busy(),"an hour opens in the dark")
		var page = g.mode
		press(KEY_ESCAPE)
		check(g.mode==page,"nothing is chosen on a page nobody sees yet")
		var at = g.elapsed
		n = 0
		while r.busy() and n<300:
			g._physics_process(1/60.0)
			await process_frame
			n += 1
		check(n<90 and g.elapsed==at and g.fading>.5,"and nobody moves until it is ready (%d)"%n)
		check(g.camera.current,"the hero's own view is back")
		var missing = r.faces().filter(func(q): return not load("res://game/wreck.gd").shelf.has(q))
		check(missing.is_empty(),"whoever is met in hour %d is ready"%hour)
		g._physics_process(1/60.0)
		check(g.elapsed>at,"then it begins")
	r.forced = false
	var all = Array(DirAccess.get_files_at("res://art")).filter(func(f): return f.ends_with(".gdshader")).map(func(f): return f.get_basename())
	for id in r.EFFECTS: check(id in all,"%s is there to rehearse"%id)

# What hangs in the air, and what is written over it.
func weather():
	var air = g.effects.hanging
	g.low = false
	for hour in 7:
		g.saga.begin(false)
		g.saga.done = 6
		g.saga.enter(hour)
		air.tick(1/60.0)
		check(air.hour==hour and air.visible and air.multimesh.visible_instance_count==air.AIR[hour].count,"hour %d has its own air"%hour)
	g.low = true
	air.tick(1/60.0)
	check(not air.visible,"the quick picture goes without it")
	g.low = false
	# News, an envelope and a line in the margin, all at once: one above the other.
	var page = g.saga.page
	g.saga.enter(0)
	g.fading = 0.0
	for news in [0.0,9.0]:
		g.mode = "play"
		g.message = "Something was found"
		g.message_time = news
		g.saga.letter_time = 6.0
		g.saga.margin = "It has been a quarter past for a very long time."
		g.saga.margin_time = 9.0
		for i in 60:
			g.hud.queue_redraw()
			await process_frame
		check(page.ceiling<540 and page.perch<=page.ceiling-14,"a line in the margin stays above the prompt (%d over %d)"%[page.perch,page.ceiling])
	g.message_time = 0.0
	g.saga.letter_time = 0.0
	g.saga.margin_time = 0.0

func desk():
	var lock = load("res://tools/script_lock.gd").new() if ResourceLoader.exists("res://tools/script_lock.gd") else null
	check(lock!=null,"scripts can be locked in the editor")
	var plugin = FileAccess.get_file_as_string("res://addons/debug_menu/plugin.gd")
	check(plugin.contains("res://tools/script_lock.gd") and "res://addons/debug_menu/plugin.cfg" in ProjectSettings.get_setting("editor_plugins/enabled"),"the editor starts the lock by itself")
	var all = FileAccess.get_file_as_string("res://grove.gd")
	for f in DirAccess.get_files_at("res://game"): if f.ends_with(".gd"): all += FileAccess.get_file_as_string("res://game/"+f)
	for old in ["audio","sound","music"]: check(not all.contains('"res://game/%s.gd"'%old),"a damaged %s.gd cannot stop the game"%old)
	if lock==null: return
	var page = CodeEdit.new()
	root.add_child(page)
	root.add_child(lock)
	var type = func():
		page.grab_focus()
		for letter in "zsd":
			var e = InputEventKey.new()
			e.unicode = letter.unicode_at(0)
			e.pressed = true
			root.push_input(e)
	type.call()
	check(page.text=="zsd","keys do reach an open script")
	lock.settle([page])
	type.call()
	check(page.text=="zsd","a locked script takes no keys")
	for case in [[KEY_K,true,false,false],[KEY_UP,false,true,false],[KEY_V,true,false,false],[KEY_DELETE,false,false,false],[KEY_C,true,false,true],[KEY_DOWN,false,false,true],[KEY_F5,false,false,true]]:
		var e = InputEventKey.new()
		e.keycode = case[0]
		e.ctrl_pressed = case[1]
		e.alt_pressed = case[2]
		check(lock.guarded() and lock.harmless(e)==case[3],"shortcut %s on a locked script"%e.as_text())
	lock.writing = true
	lock.settle([page])
	type.call()
	check(page.text.length()==6 and not lock.guarded(),"it can be written in again on request")
	var fixed = CodeEdit.new()
	fixed.editable = false
	for writing in [false,true]:
		lock.writing = writing
		lock.settle([fixed])
	check(not fixed.editable,"a page Godot keeps shut stays shut")
	for n in [page,fixed,lock]: n.free()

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

# Things in the files that begin with a capital and are never on the screen.
const PARTS = ["GeometryInstance3D","MeshInstance3D","Node3D","Elementa","Next medal at ","Prop","Tile","Envelope","GlassLit","Bird","Ring","IsleS","IsleM","IsleF","SlabCrack","SlabMove","Slab","LampPost","Glass",
	"Stand","WpnFire","WpnWater","WpnNature","WpnWind","Pole","FlagDye","Claw","GemDye","PropGemDye","Crate","Pouffe","Hub","Hand","Burner","Ring%d","Windrose","Barrel","Stele","GateFoot","Gate",
	"Rope","Door","DoorDye","DoorKnob","Counter","Board","Tower","TowerHead","Lectern","Shelf","Urn0","Urn1","Urn2","Decor%d","Far%d","WallDye","Plate","Trunk","PropBellDye","Projector","DuskOpal","Mirror",
	"Brazier","Elder","Ctrl","Alt","Basin","Plot","Vane","VaneTop","The bell calls: ","This crystal wants ","Take the ","It needs "]

func spoken():
	var all = [Words.TITLE,Words.HALL.name,Words.HALL.sub]
	for l in Words.LETTERS+[Words.LAST_LETTER]: all += [l[0],l[1]]
	for id in Words.STONES: all += Words.STONES[id]
	for kind in Words.ENDINGS: all += [Words.ENDINGS[kind][0]]+Words.ENDINGS[kind][1]
	for c in Words.CHAPTERS: all += [c.name,c.sub]
	for w in Words.WARES: all += [w.name,w.note]
	var Secrets = load("res://game/secrets.gd")
	all += Secrets.DO+Secrets.DONE+Secrets.GRAVE
	for name in Secrets.NAMES: for tail in ["1 of 4","Four of them, and you"]: all.append(name+"    •    "+tail)
	all += load("res://game/saga.gd").BOSSES.keys()
	var Moments = load("res://game/moments.gd")
	all += Moments.TRACK+Moments.RAILS+Moments.AIR+["Run!","Jump!","7 of 9","7 in a row"]
	for table in [Moments.RIDES,Moments.CHASES,Moments.DECKS]:
		for id in table:
			all += [table[id].title,table[id].goal]
			if table[id].has("text"): all.append(table[id].text)
	for id in load("res://game/ride.gd").STYLES: all.append(load("res://game/ride.gd").STYLES[id].text)
	var tips = load("res://game/saga_hud.gd").TIPS
	for id in tips: all += tips[id] if tips[id] is Array else [tips[id]]
	var Company = load("res://game/company.gd")
	for who in Company.ORDER: all += [Company.DOES[who],Company.ACTS[who],"The bell calls: "+Company.NAMES[who],Company.NAMES[who]+"    •    You left somebody behind there. Ring, and they will come"]
	all += ["The bell calls: nobody","The bell is warm    •    Press {Z}","From the dark"]
	all += Words.MEETINGS.values()+["Found you","Put out","In two"]
	# Wagers, coats, and every line on the board and the pages around it.
	var Wagers = load("res://game/wagers.gd")
	for q in Wagers.WAGERS+[Wagers.ROUND,load("res://game/small_hours.gd").NIGHT]: all += [q.name,q.rule]
	for e in Wagers.ENCORES: all += [e.title,e.name]
	# The night, the album and the darkroom.
	var Night = load("res://game/small_hours.gd")
	all += Night.HOURS
	for f in Night.FAVOURS: all += [f.name,f.text]
	var Album = load("res://game/album.gd")
	for e in Album.FOES+Album.CHAMPIONS: all += [e.name,e.lore,e.tip]
	all += load("res://game/darkroom.gd").PAPERS+load("res://game/darkroom.gd").POSES+["What you have met","Take a picture"]
	all += Wagers.COATS.map(func(c): return c.name)
	var quoted = RegEx.create_from_string("\"([^\"]*)\"")
	var starts = RegEx.create_from_string("^[A-Z%].*[a-z]{2}")
	for file in ["notice_board","outing","album","darkroom","saga","saga_hud","saga_world","secrets","company","foyer","glance","gaps","arsenal","duo","foe","brawl","keys","options","voyage","pursuit","tricks","spill"]:
		var found = quoted.search_all(FileAccess.get_file_as_string("res://game/%s.gd"%file)).map(func(m): return m.get_string(1))
		found = found.filter(func(t): return starts.search(t)!=null and not t in PARTS and not t.begins_with("Bell") and not (t.contains(" ")==false and (t.begins_with("Ride") or t.begins_with("Prop"))))
		all += found.map(func(t): return t.strip_edges())
	all.append("Next medal at 1:55")
	# Every objective, read straight out of the levels.
	var aim = RegEx.create_from_string("w\\.goal\\([^\"]*\"[^\"]*\".*?,\"([^\"]+)\",\"[^\"]*\"\\)")
	for file in ["saga_levels","saga_acts"]:
		var found = aim.search_all(FileAccess.get_file_as_string("res://game/%s.gd"%file))
		check(found.size()>=14,"%s names its objectives (%d)"%[file,found.size()])
		all += found.map(func(m): return m.get_string(1))
	if "--list" in OS.get_cmdline_user_args(): FileAccess.open("user://words.txt",FileAccess.WRITE).store_string("\n".join(all))
	return all.filter(func(s): return s.lstrip(".")!="").map(func(s): return s.replace("%d","7").replace("%02d","07"))

func languages():
	Tongue.choose("fr")
	var lost = spoken().filter(func(s): return Tongue.render(s)==null)
	for s in lost: print("      untranslated: ",s)
	check(lost.is_empty(),"%d story lines have no French"%lost.size())
	check(Tongue.of("Wave 3 of 12")=="Vague 3 sur 12","numbers survive translation")
	check(Tongue.of("Face the Omission")!="Face the Omission","names sit well in a sentence")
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
		var arena = g.saga.world.arenas[0]
		g.saga.place_hero(arena.center)
		g.saga.enter_arena(arena)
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
	check(g.menu_items().slice(0,2)==["Continue story","The days"],"the front page offers the open story first")
	g.activate("The days")
	check(g.mode=="story","a saved story opens the book")
	g.activate("Another day")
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

# Whatever blocks the view is real glass, and solid again once it is not.
func glass():
	var Sheer = load("res://game/sheer.gd")
	var Cast = load("res://game/saga_cast.gd")
	for mat in [Cast.skin(),g.kit.material("6b4553",0)]:
		var n = MeshInstance3D.new()
		n.material_override = mat
		Sheer.veil(n,.5)
		check(n.material_override!=mat and n.material_override.shader.code.contains("SHEER"),"it thins out in the way")
		check(n.material_override.get_shader_parameter("dye")==mat.get_shader_parameter("dye"),"and keeps its colour")
		Sheer.veil(n,1.0)
		Sheer.veil(n,0.0)
		check(n.material_override==mat and not n.has_meta("solid"),"and is itself again")
		n.free()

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
	glass()
	desk()
	easing()
	await dark()
	await weather()
	g.free()
	for p in [path]: DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("%d option checks, %d failed"%[count,failed])
	quit(mini(failed,1))
