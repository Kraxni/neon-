extends RefCounted
## Story interface. Draws on the shared 1280 x 720 canvas through the main HUD,
## and keeps one live portrait of whoever is speaking.
const Map = preload("res://game/chart.gd")
const Text = preload("res://game/saga_script.gd")
const Cast = preload("res://game/saga_cast.gd")
const TIPS = {
	"blade":["H or right click     Swing the Bellblade","X     Swing the Bellblade"],
	"parry":["Swing just as a blow lands to parry it","Swing just as a blow lands to parry it"],
	"plunge":["Jump, then swing in the air to plunge","Jump, then swing in the air to plunge"],
	"fire":["Cast with left click, or strike with the blade","Cast with RT, or strike with the blade"],
	"water":["Press 2 for Water, then cast or strike","RB for Water, then cast or strike"],
	"nature":["Press 3 for Nature. The high lamp needs a cast from below","RB for Nature. The high lamp needs a cast from below"],
	"bounce":["Hop onto the mushroom","Hop onto the mushroom"],
	"swat":["Bat the Fusewicks at the other husks","Bat the Fusewicks at the other husks"],
	"slide":["Strike a block to send it sliding. Ring the bell to reset","Strike a block to send it sliding. Ring the bell to reset"],
	"mirror":["Strike a mirror, or press F, to turn it","Strike a mirror, or press Y, to turn it"],
	"echo":["Strike a bell to begin, then repeat the song","Strike a bell to begin, then repeat the song"],
	"trace":["Step on every tile once to light the path","Step on every tile once to light the path"],
	"chord":["Mix elements on one foe for reactions","Mix elements on one foe for reactions"],
	"switch":["Watch the icon beside each foe for its weakness","Watch the icon beside each foe for its weakness"],
	"weak":["Use the element shown under the name","Use the element shown under the name"],
	"draft":["Jump into the rising air. Wind jumps twice","Jump into the rising air. Wind jumps twice"],
	"tube":["Press F at the tube","Press Y at the tube"],
	"timed":["Wind, then Fire, then Water. Be quick","Wind, then Fire, then Water. Be quick"]}
var saga
var game
var viewport
var eye
var faces = {}
var shown = ""

func setup(controller):
	saga = controller
	game = saga.game

func open_viewport():
	viewport = SubViewport.new()
	viewport.size = Vector2i(384,384)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	saga.add_child(viewport)
	eye = Camera3D.new()
	eye.fov = 30
	viewport.add_child(eye)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0,0,0,0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("d8ccff")
	env.environment.ambient_light_energy = .7
	viewport.add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30,-28,0)
	viewport.add_child(sun)

func portrait(who):
	shown = who
	if who=="hero" or viewport==null: return
	if not faces.has(who):
		faces[who] = saga.cast.make(who,viewport)
		faces[who].rotation.y = -.22
	for key in faces: faces[key].visible = key==who
	var f = faces[who]
	f.talking = 1.8
	var aim = f.head.position+Vector3(0,{"wick":.12,"bombazine":-.12,"nettle":-.02,"tock":-.02,"vesper":.12}[who],0)
	var distance = {"wick":3.1,"bombazine":4.3,"nettle":2.9,"tock":3.0,"vesper":4.4}[who]
	eye.position = aim+Vector3(0,.12,distance)
	eye.look_at_from_position(eye.position,aim,Vector3.UP)

func show_viewport(value):
	if value and viewport==null: open_viewport()
	if viewport: viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if value else SubViewport.UPDATE_DISABLED

func tick(dt):
	if faces.has(shown): faces[shown].tick(dt)

static func fold(text,font,px,width):
	var rows = [""]
	for word in text.split(" "):
		var trial = word if rows.back()=="" else rows.back()+" "+word
		if font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width and rows.back()!="": rows.append(word)
		else: rows[-1] = trial
	return rows

func face(h,p,r,who):
	var tint = Color(Cast.TINT[who])
	h.circle(p,r+5,h.NIGHT)
	h.circle(p,r,tint.darkened(.62))
	if who=="hero": h.star(p,r*.62,h.GOLD)
	elif viewport: h.draw_texture_rect(viewport.get_texture(),Rect2(p-Vector2.ONE*r*1.08,Vector2.ONE*r*2.16),false)
	h.rim(p,r+3,tint,3)

func talk(h):
	for y in [0,672]: h.draw_rect(Rect2(0,y,1280,48),h.NIGHT)
	var item = saga.lines[saga.line]
	var who = item[0]
	var tint = Color(Cast.TINT[who])
	h.band(Vector2(668,566),964,164,tint.darkened(.25),26)
	h.band(Vector2(668,566),956,157,Color("121831f4"),25)
	face(h,Vector2(214,552),92,who)
	h.words(Cast.NAMES[who],Vector2(334,527),27,tint,false,h.display)
	if Cast.TITLES.has(who): h.words(Cast.TITLES[who],Vector2(350+h.display.get_string_size(Cast.NAMES[who],HORIZONTAL_ALIGNMENT_LEFT,-1,27).x,526),16,h.DIM,false)
	var left = int(saga.shown)
	var rows = fold(item[1],h.bold,23,740)
	for i in rows.size():
		h.words(rows[i].substr(0,left),Vector2(334,564+i*31),23,h.PEARL,false)
		left -= rows[i].length()+1
		if left<=0: break
	if saga.shown>=item[1].length(): h.diamond(Vector2(1112,622+3*sin(Time.get_ticks_msec()*.007)),8,h.GOLD)
	h.words("A   Next       B   Skip scene" if game.pad else "Enter   Next       Esc   Skip scene",Vector2(1120,702),16,h.DIM)

func play(h):
	h.combat()
	marker(h)
	corner(h)
	h.surge_meter()
	h.wheel()
	if saga.bark_time>0: bark(h)
	if saga.letter_time>0: note(h)
	var b = game.blade
	if b.streak>=4:
		var pop = 1.0+.25*maxf(0,b.streak_time-2.35)
		h.words("%d hits"%b.streak,Vector2(1130,330),roundi(34*pop),h.GOLD,true,h.display,7)
		h.line(Vector2(1070,346),Vector2(1070+120*b.streak_time/2.6,346),h.GOLD,3)
	if game.message_time>0 and saga.letter_time<=0:
		var w = h.bold.get_string_size(game.message,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+72
		h.band(Vector2(640,579),w,36,h.GLASS,16)
		h.words(game.message,Vector2(640,586),19,h.PAPER)

func next_goal():
	for g in saga.world.goals:
		if not saga.has(g.flag): return g
	return null

func marker(h):
	if saga.flight: return
	var found = null if saga.arena else saga.world.usable()
	var key = "Y" if game.pad else "F"
	if found:
		var text = key+"    "+found[1]
		h.band(Vector2(640,532),h.bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+76,42,h.GLASS)
		h.words(text,Vector2(640,539),20,h.GOLD)
	var goal = next_goal()
	if goal==null or not game.battle.enemies.is_empty(): return
	h.mark(goal.p,-1)
	if TIPS.has(goal.hint) and goal.p.distance_to(game.player.position)<13 and found==null:
		var tip = TIPS[goal.hint][int(game.pad)]
		h.band(Vector2(640,532),h.bold.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+70,38,h.GLASS)
		h.words(tip,Vector2(640,538),18,h.PEARL)

func shard(h,p,r):
	h.diamond(p,r+2,h.NIGHT)
	h.diamond(p,r,Color("8ef6ff"))

func corner(h):
	var width = 30*game.max_hearts()+42
	h.band(Vector2(19+width*.5,47),width,48,h.GLASS,15)
	for i in game.max_hearts(): h.heart(Vector2(54+30*i,47),i<game.health)
	h.band(Vector2(87,88),123,33,h.GLASS)
	shard(h,Vector2(49,88),8)
	h.words(str(saga.wallet),Vector2(98,94),17,h.PAPER)
	if saga.level>=0:
		for i in 3:
			var p = Vector2(172+26*i,88)
			h.band(p,24,18,h.NIGHT,2)
			h.band(p,20,14,h.GOLD if (saga.letters>>(saga.level*3+i))&1 else Color("5c5b73"),1)
	var goal = next_goal()
	var task = goal.text if goal else ("Choose an hour" if saga.level<0 else "")
	if saga.arena:
		if saga.arena.id=="queue": task = "Wave %d     Best %d"%[saga.wave+1,saga.queue_best]
		elif saga.boss==null: task = "%d left in this wave"%game.battle.enemies.size()
	h.band(Vector2(1070,57),378,71,h.GLASS,22)
	h.words(saga.place().name,Vector2(1070,51),20,h.GOLD,true,h.display)
	h.words(task,Vector2(1070,77),17,h.PEARL)
	if game.save_failed: h.words("Save unavailable",Vector2(1070,121),16,h.PAPER,true,h.bold,4)
	elif game.last_save>0: h.words("Saved",Vector2(1070,121),16,h.PAPER,true,h.bold,4)

func bark(h):
	var fade = minf(1,saga.bark_time*4)
	var rows = fold(saga.bark_text,h.bold,18,300)
	var tall = maxf(62,30+rows.size()*23)
	var p = Vector2(262,150+tall*.5)
	h.band(p,428,tall,Color(h.GLASS,.9*fade),16)
	face(h,Vector2(66,150+tall*.5),36,saga.bark_who)
	for i in rows.size(): h.words(rows[i],Vector2(118,150+tall*.5+6+(i-(rows.size()-1)*.5)*23),18,Color(h.PEARL,fade),false)

func note(h):
	var item = Text.LETTERS[saga.last_letter]
	var fade = minf(1,minf(saga.letter_time*2,(7.5-saga.letter_time)*4))
	var rows = fold(item[1],h.bold,20,470)
	var tall = 108+rows.size()*27
	var p = Vector2(640,560-tall*.5)
	h.band(p,580,tall,Color("fff1d6",fade),4)
	h.band(p,566,tall-12,Color("d9925c",fade*.35),4)
	h.band(p,562,tall-16,Color("fff1d6",fade),4)
	h.words(item[0],p+Vector2(0,-tall*.5+44),24,Color("8a3d36",fade),true,h.display)
	for i in rows.size(): h.words(rows[i],p+Vector2(0,-tall*.5+78+i*27),20,Color("3b2545",fade))
	h.words("Undelivered letter     %d / 15"%saga.letter_count(),p+Vector2(0,tall*.5-14),15,Color("a0705a",fade))

func buttons(h,items,centre,gap=58):
	for j in items.size():
		var q = centre+Vector2(0,j*gap)
		var bright = game.slot==j
		h.hitboxes.append(Rect2(q-Vector2(190,24),Vector2(380,48)))
		h.band(q,392,49,h.GOLD,20)
		if not bright: h.band(q,388,46,h.NIGHT,20)
		h.words(items[j],q+Vector2(0,7),21,h.NIGHT if bright else h.PAPER)

func shop(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d26a8"))
	h.band(h.MID,860,640,Color("0c1531f0"),50)
	h.words("Tock’s counter",Vector2(640,98),40,h.PAPER,true,h.display)
	shard(h,Vector2(596,132),9)
	h.words("%d seconds"%saga.wallet,Vector2(616,139),20,h.PEARL,false)
	for i in Text.WARES.size()+1:
		var p = Vector2(640,190+i*56)
		var bright = game.slot==i
		h.hitboxes.append(Rect2(p-Vector2(370,25),Vector2(740,50)))
		if bright: h.band(p,744,50,h.GOLD,18)
		else: h.line(p+Vector2(-350,27),p+Vector2(350,27),Color("343650"),1)
		var ink = h.NIGHT if bright else h.PAPER
		if i==Text.WARES.size():
			h.words("Leave the counter",p+Vector2(0,7),21,ink)
			continue
		var ware = Text.WARES[i]
		h.words(ware.name,p+Vector2(-346,7),21,ink,false)
		h.words(ware.note,p+Vector2(-150,7),17,h.NIGHT if bright else h.DIM,false)
		if ware.id in saga.owned: h.words("Yours",p+Vector2(312,7),19,ink)
		else:
			shard(h,p+Vector2(284,0),7)
			h.words(str(ware.cost),p+Vector2(322,7),20,ink if saga.wallet>=ware.cost or bright else Color("d97a84"))

func tally(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d2699"))
	h.band(Vector2(640,330),760,520,Color("0c1531ee"),50)
	h.words(saga.place().name,Vector2(640,130),40,h.PAPER,true,h.display)
	h.words("The hour is lit again" if saga.level<4 else "Tuesday is over. Thank goodness.",Vector2(640,166),20,h.GOLD)
	var medals = saga.medals()
	var names = ["Restored","Sure-footed","On time"]
	for i in 3:
		var p = Vector2(640+(i-1)*150,236)
		h.star(p,38,h.GOLD if medals[i] else Color("3c3f5c"))
		h.words(names[i],p+Vector2(0,60),17,h.PEARL if medals[i] else h.DIM)
	var found = 0
	for i in 3: found += (saga.letters>>(saga.level*3+i))&1
	var par = saga.place().par
	var rows = [["Seconds found",str(saga.earned)],["Letters",("%d / 3"%found)],["Falls","%d     3 or fewer for a star"%saga.level_falls],
		["Time","%d:%02d     under %d:%02d for a star"%[int(saga.level_time)/60,int(saga.level_time)%60,par/60,par%60]]]
	for i in rows.size():
		h.words(rows[i][0],Vector2(400,342+i*30),19,h.DIM,false)
		h.words(rows[i][1],Vector2(600,342+i*30),19,h.PEARL,false)
	buttons(h,game.menu_items(),Vector2(640,490))

func story(h):
	h.draw_texture_rect(h.menu_shade,Rect2(Vector2.ZERO,h.MID*2),false)
	var erase = game.mode=="story_confirm"
	h.star(Vector2(342,168),30,h.GOLD)
	h.words("Start over?" if erase else Text.TITLE,Vector2(342,262),44,h.PAPER,true,h.display,6)
	h.words("This erases the story, its seconds and letters." if erase else "%d of 5 hours lit     %d / 15 letters"%[saga.read("done",0),bits(saga.read("letters",0))],Vector2(342,304),20,h.PEARL)
	if not erase: h.words("Your classic journey is kept separately.",Vector2(342,332),17,h.DIM)
	buttons(h,game.menu_items(),Vector2(342,408))

static func bits(value):
	var n = 0
	for i in 15: n += (int(value)>>i)&1
	return n

# Returns true when the story owns this frame.
func draw(h):
	match game.mode:
		"story","story_confirm": story(h)
		"shop": shop(h)
		"tally": tally(h)
		"talk": talk(h)
		"play":
			if not saga.active: return false
			if game.spirit.hurt>0: h.draw_texture_rect(h.damage,Rect2(Vector2.ZERO,h.MID*2),false,Color(1,1,1,game.spirit.hurt*2.4))
			play(h)
		_: return false
	if game.fading>0: h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color(h.NIGHT,game.fading*1.85))
	return true
