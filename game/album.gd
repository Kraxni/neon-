extends RefCounted
## The album: everybody who has ever stood in a ring, one picture each, and the
## one being looked at turning slowly on a stand. Strangers are only outlines.
## Champions show the music they play from, and can be asked for an encore.
const Map = preload("res://game/chart.gd")
const Text = preload("res://game/saga_script.gd")
const Cast = preload("res://game/saga_cast.gd")
const Foe = preload("res://game/foe.gd")
const Champion = preload("res://game/champion.gd")
const Sinew = preload("res://game/sinew.gd")
const Guardian = preload("res://game/guardian.gd")
const Book = preload("res://game/wagers.gd")
const Sheet = preload("res://game/score_sheet.gd")
const ENCORE = 25
const SHUT = 26
const COLUMNS = 5
const CELL = 96.0
const CORNER = Vector2(122,146)
# Who they are, the hour they come from, what is known, and what helps.
const FOES = [
	{"role":0,"hour":0,"name":"Snooze","lore":"It was set for somebody. It rang until they had gone, and then it went on ringing.","tip":"Two bites close up, one pounce from afar. After either it is winded, and yours"},
	{"role":7,"hour":0,"name":"Inkling","lore":"The dots of a great many i’s. Nobody asked them before the letters were thrown away.","tip":"Quick, small, gone in a blow or two. Let them come to you, then sweep"},
	{"role":1,"hour":0,"name":"Quill","lore":"It has written down everything you did today. It has left the last column empty.","tip":"It backs away from anybody close. Follow it to the edge, where it runs out of room"},
	{"role":4,"hour":0,"name":"Windup Beetle","lore":"Somebody turned the key and meant to come back.","tip":"It charges in one straight line. Let it run into the edge of the ring, and it sees stars"},
	{"role":8,"hour":0,"name":"The Backlog","lore":"All the things that could wait. They have waited.","tip":"Every blow of its costs two hearts, and it never flinches. Get out of the circle, then hit back"},
	{"role":13,"hour":0,"name":"Burnt Breakfast","lore":"Set for two. Only one of them ever came down.","tip":"Three slices, and it has to reload. That is when"},
	{"role":6,"hour":1,"name":"Fusewick","lore":"It has a second and a quarter to live, and spends it running towards people.","tip":"Bat it with the blade. It goes off wherever it lands, and it does not mind among whom"},
	{"role":12,"hour":1,"name":"Spiller","lore":"An apology, still in the bottle.","tip":"Keep out of the puddles. Fire lights them, and they do not care who is standing there"},
	{"role":9,"hour":1,"name":"Knight of the Second Hand","lore":"It guards the exact moment at which it was too late.","tip":"Its shield stops plain cuts from the front. A heavy blow, an art or its own back will do"},
	{"role":14,"hour":1,"name":"Boilover","lore":"It has been about to say something since noon.","tip":"Run around with the spout, or jump it. Three hits of Water put it out"},
	{"role":11,"hour":2,"name":"Umbrella Keeper","lore":"It carried one for somebody else, every day, in case.","tip":"Nothing under the umbrella gets hurt. Beat the one who holds it first"},
	{"role":10,"hour":2,"name":"Night Nurse","lore":"There is sand left in her. She will not say how much, or whose.","tip":"She mends the others for as long as she is on her feet. She is always the first to go for"},
	{"role":5,"hour":2,"name":"Paper Crane","lore":"Make a thousand of them and you may have a wish. This is number nine hundred and ninety-nine.","tip":"Step off the line when it folds itself up. Its beak stays in the floor for a good while"},
	{"role":15,"hour":2,"name":"Bookworm","lore":"It has eaten every last page, and still asks people how it ends.","tip":"It is under the pages. A plunge, a heavy blow or a hammer shakes it out"},
	{"role":16,"hour":3,"name":"Weathercock","lore":"It always knew which way the wind was blowing. It never once went along.","tip":"Run from the pull, then hit it while it is dizzy"},
	{"role":17,"hour":4,"name":"Snuffer","lore":"It goes round last, when everybody has gone to bed, and makes sure.","tip":"You only see it by its candle, and it has to light that to strike. Hit it then"},
	{"role":18,"hour":5,"name":"Paper Doll","lore":"Cut out along the line, holding hands with somebody who was cut out too.","tip":"Half way through she comes in two. Keep out of the middle, and finish one half first"},
	{"role":19,"hour":6,"name":"Metronome","lore":"It has never hurried in its life. It has only ever watched other people do it.","tip":"Jump the ring on every second beat. While it ticks everybody else is faster, so it goes first"}]
const CHAMPIONS = [
	{"look":"nettle","name":"Dame Nettle","hour":0,"lore":"She taught half the town to stand up straight. The other half left before the end.","tip":"She always finishes on a lunge. Sidestep it, and she needs a moment"},
	{"look":"overwinder","name":"The Overwinder","hour":1,"lore":"A clock that was so afraid to stop that it never once told the time.","tip":"The hands go round the floor, and one jump clears them. The charge comes last"},
	{"look":"hushkeeper","name":"The Hushkeeper","hour":2,"lore":"It collects whatever people were about to say. The shelves are very nearly full.","tip":"When the ring becomes a book, run to the bright page. It shuts the book last of all"},
	{"look":"rushhour","name":"Old Rush Hour","hour":3,"lore":"Everybody aboard is on the way home. It has not occurred to any of them to ask whose.","tip":"Three lanes. One is always left open. Find it before the lights change"},
	{"look":"vesper","name":"The Evening","hour":4,"lore":"He keeps what other people cannot bear to. He has run out of pockets.","tip":"Four verses, and the colour that hurts him changes with every one of them"},
	{"look":"unfiled","name":"The Unfiled","hour":5,"lore":"All the days that nobody wanted to look at again, wearing one another.","tip":"Stand on a square that is not marked, and do not grow fond of it"},
	{"look":"almanac","name":"Miss Almanac","hour":6,"lore":"She has never thrown a day away. She has only ever done what she was asked.","tip":"Step off the dotted line before the scissors close. They always come last, and they always leave her open"}]
var saga
var game
var from = "board"
var shown = -1
var stage
var lens
var stand
var doll = null
var turn = 0.0
var clock = 0.0
var poke = 0.0
var booth
var booth_lens
var sitter = null
var sitting = -1
var wait = 0
var sky = [Color("151a3c"),Color("8d98c8")]
var foot = Vector2(.5,.85)
# One small picture of everybody, taken the first time the album is opened.
var prints = {}
var blank = false

func setup(controller):
	saga = controller
	game = saga.game
	blank = DisplayServer.get_name()=="headless"

func card(i): return FOES[i] if i<FOES.size() else CHAMPIONS[i-FOES.size()]

func champion(i): return i>=FOES.size() and i<ENCORE

func beaten(i): return saga.tamed.get(card(i).name if champion(i) else str(card(i).role),0)

# Met in the ring, or simply too far behind you not to have been.
func known(i):
	if beaten(i)>0 or saga.done>card(i).hour: return true
	return not champion(i) and "met%d"%card(i).role in saga.bonds

func tally(): return range(ENCORE).filter(known).size()

func items():
	var list = []
	for i in ENCORE: list.append("album%d"%i)
	return list+["Encore","Close the album"]

func steer(slot,across,down):
	if slot>=ENCORE:
		if across: return ENCORE+SHUT-slot
		return 20+4*(slot-ENCORE) if down<0 else (0 if slot==ENCORE else 4)
	if across: return slot/COLUMNS*COLUMNS+posmod(slot%COLUMNS+across,COLUMNS)
	var row = slot/COLUMNS+down
	if row<0 or row>4: return ENCORE if slot%COLUMNS<3 else SHUT
	return row*COLUMNS+slot%COLUMNS

func open(where,at=0):
	from = where
	game.mode = "album"
	game.slot = at
	look(at)
	saga.page.shown = ""

func shut():
	game.mode = from
	game.slot = saga.board.ALBUM if from=="board" else 1
	if doll: doll.queue_free()
	doll = null
	shown = -1

func activate(choice):
	if choice.begins_with("album"):
		var i = int(choice.trim_prefix("album"))
		if i==shown and game.slot==i: poke = 1.0
		game.slot = i
		look(i)
		return true
	match choice:
		"Encore":
			if not willing(shown):
				game.sound.cue("warn",1.4,-12)
				return true
			var h = card(shown).hour
			shut()
			saga.board.came_from = saga.board.ALBUM
			saga.Outing.open(saga,"encore",h)
		"Close the album": shut()
		_: return false
	return true

# An encore is asked for at the notice board, of somebody who has been beaten.
func willing(i): return from=="board" and champion(i) and saga.done>card(i).hour

# --- The stand and the booth ----------------------------------------------------

func room(size,fov):
	var v = SubViewport.new()
	v.size = size
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	saga.add_child(v)
	var cam = Camera3D.new()
	cam.fov = fov
	v.add_child(cam)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0,0,0,0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("d8d0ff")
	env.environment.ambient_light_energy = .72
	v.add_child(env)
	for lamp in [["fff0d8",1.15,Vector3(-34,-32,0)],["8fa8ff",.5,Vector3(-12,150,0)]]:
		var sun = DirectionalLight3D.new()
		sun.light_color = Color(lamp[0])
		sun.light_energy = lamp[1]
		sun.rotation_degrees = lamp[2]
		v.add_child(sun)
	return [v,cam]

# A figure that only has to stand there and breathe.
class Mannequin extends Node3D:
	var model
	var joints = {}
	var rests = {}
	var sinew = null
	var figure = null
	var clock = 0.0
	var tall = 2.0
	var wide = 1.0
	var middle = Vector3.ZERO

	func wear(entry,soft):
		if entry.has("role"):
			var look = Foe.ROLES[entry.role][0] if Foe.ROLES.has(entry.role) else "fuse"
			model = Foe.fetch(look)
			model.scale = Vector3.ONE*(Foe.ROLES[entry.role][5] if Foe.ROLES.has(entry.role) else 1.0)
			dress("foe_"+look,soft)
		elif entry.look in ["overwinder","hushkeeper","rushhour","unfiled"]:
			model = load("res://art/story/boss_%s.glb"%entry.look).instantiate()
			dress("boss_"+entry.look,soft)
		else:
			# Measured before it is given a soft body, which moves its pieces about.
			model = load("res://art/story/%s.glb"%entry.look).instantiate()
			add_child(model)
			measure()
			model.free()
			figure = load("res://game/saga_cast.gd").new().make(entry.look,self)
			figure.turn = false

	func dress(shape,soft):
		add_child(model)
		for n in model.find_children("*","Node3D",true,false):
			joints[String(n.name)] = n
			rests[String(n.name)] = n.position
			if n is MeshInstance3D:
				var held = n.mesh.surface_get_material(0)
				n.material_override = Cast.painted(held.albedo_texture) if held is BaseMaterial3D and held.albedo_texture else Cast.skin()
		measure()
		if soft and Sinew.fits(shape):
			sinew = Sinew.new()
			sinew.wear(shape,joints)

	func measure():
		var box = AABB()
		var first = true
		for n in model.find_children("*","MeshInstance3D",true,false):
			var at = Transform3D.IDENTITY
			var up = n
			while up!=self:
				at = up.transform*at
				up = up.get_parent()
			var b = at*n.mesh.get_aabb()
			box = b if first else box.merge(b)
			first = false
		tall = box.size.y
		wide = Vector2(box.size.x,box.size.z).length()
		middle = box.get_center()

	func tick(dt,poke=0.0):
		clock += dt
		if figure:
			figure.tick(dt)
			return
		var breath = sin(clock*2.1)
		if joints.has("body"):
			joints.body.scale = Vector3(1-.012*breath,1+.018*breath,1-.012*breath)*(1+.06*sin(poke*PI))
			joints.body.rotation = Vector3(-.10*sin(poke*PI*2),0,.02*sin(clock*1.3))
		if joints.has("head"): joints.head.rotation = Vector3(.04*sin(clock*1.7)-.2*sin(poke*PI),.16*sin(clock*.8),.04*sin(clock*1.1))
		for i in 2:
			var id = ["arm_l","arm_r"][i]
			if joints.has(id): joints[id].rotation = Vector3(.10*sin(clock*1.6+i),0,(i*2-1)*(-.08-.07*breath-.5*sin(poke*PI)))
		for id in ["key","hand","gear"]:
			if joints.has(id): joints[id].rotation.z = clock*(1.2 if id=="key" else -.7)
		if sinew: sinew.tick(dt)

func look(i):
	if i==shown or i>=ENCORE: return
	shown = i
	turn = -.45
	poke = 1.0
	if doll: doll.queue_free()
	doll = null
	if blank: return
	if stage==null:
		var made = room(Vector2i(640,520),26)
		stage = made[0]
		lens = made[1]
		stand = Node3D.new()
		stage.add_child(stand)
	doll = Mannequin.new()
	stand.add_child(doll)
	doll.wear(card(i),true)
	aim(lens,doll,640.0/520)
	# A stage in the colours of the hour, and the round it stands on.
	sky = [Color(saga.ZENITH[card(i).hour]).darkened(.62),Color(saga.HORIZON[card(i).hour])]
	foot = lens.unproject_position(Vector3(0,doll.middle.y-doll.tall*.5,0))/Vector2(stage.size)

func aim(cam,who,ratio,close=1.0):
	var high = (maxf(who.tall*.62,who.wide*.56/ratio)+.15)*close
	var away = high/tan(deg_to_rad(cam.fov*.5))
	var at = Vector3(0,who.middle.y,0)
	cam.look_at_from_position(at+Vector3(0,away*.13,away),at)

# One picture every other frame, until everybody has had theirs taken.
func pose():
	if blank: return
	if booth==null:
		var made = room(Vector2i(144,144),24)
		booth = made[0]
		booth_lens = made[1]
	if sitter:
		if Engine.get_frames_drawn()<wait: return
		var img = booth.get_texture().get_image()
		if img: prints[sitting] = ImageTexture.create_from_image(img)
		sitter.queue_free()
		sitter = null
		return
	for i in ENCORE:
		if prints.has(i): continue
		sitting = i
		sitter = Mannequin.new()
		booth.add_child(sitter)
		sitter.wear(card(i),false)
		sitter.tick(.4)
		sitter.rotation.y = -.4
		aim(booth_lens,sitter,1.0,.74)
		booth.render_target_update_mode = SubViewport.UPDATE_ONCE
		wait = Engine.get_frames_drawn()+2
		return

func tick(dt):
	clock += dt
	if game.slot<ENCORE: look(game.slot)
	turn += dt*.55
	poke = maxf(0,poke-dt*2.2)
	if doll:
		doll.rotation.y = turn
		doll.tick(dt,poke)
		stage.render_target_update_mode = SubViewport.UPDATE_ONCE
	pose()

# --- The page ---------------------------------------------------------------------

func draw(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d26d8"))
	h.band(h.MID,1216,694,Color("241a34fa"),34)
	h.words("The album",Vector2(336,72),36,h.PAPER,true,h.display)
	h.words("%d of 25 faces"%tally(),Vector2(336,98),17,h.DIM)
	for i in ENCORE:
		var p = CORNER+Vector2(i%COLUMNS,i/COLUMNS)*CELL+Vector2(16,18)
		var bright = game.slot==i
		var on = known(i)
		h.hitboxes.append(Rect2(p-Vector2.ONE*46,Vector2.ONE*92))
		var edge = h.GOLD if bright else (Color("c98f4a") if champion(i) else Color("5d5688"))
		h.band(p,91,91,edge if bright or on else Color("3a3558"),12)
		h.band(p,85,85,Color("384a86") if bright else (Color("2a2f5e") if on else Color("1a1b38")),10)
		if prints.has(i):
			h.draw_texture_rect(prints[i],Rect2(p-Vector2.ONE*41,Vector2.ONE*82),false,Color.WHITE if on else Color(.03,.03,.09,.9))
		if not on: h.words("?",p+Vector2(0,11),30,Color("7c78a8"),true,h.display)
		elif champion(i):
			var e = saga.encores.get(str(card(i).hour))
			if e: saga.board.coin(h,p+Vector2(31,30),9,saga.Outing.grade(e.hurts))
	page(h)
	var ready = willing(shown)
	for k in 2:
		var slot = ENCORE+k
		var p = Vector2([212,476][k],662)
		var bright = game.slot==slot
		h.hitboxes.append(Rect2(p-Vector2(124,20),Vector2(248,40)))
		h.band(p,252,40,h.GOLD if bright else Color("0f1230"),15)
		h.words(["Encore","Close the album"][k],p+Vector2(0,7),19,h.NIGHT if bright else (h.PAPER if k or ready else h.DIM),true,null,0,226)

func page(h):
	var e = card(shown)
	var on = known(shown)
	var x = 930.0
	# The stand it turns on.
	var frame = Rect2(x-248,30,496,403)
	h.band(Vector2(x,238),560,396,sky[1].darkened(.35),30)
	h.band(Vector2(x,238),554,390,sky[0],29)
	for k in 5: h.circle(Vector2(x,250),196-k*26,Color(sky[1],.045))
	for k in 3:
		h.draw_set_transform(frame.position+foot*frame.size,0,Vector2(1,.2))
		h.circle(Vector2.ZERO,186-k*26,sky[0].lerp(sky[1],.22+.13*k))
	h.draw_set_transform(Vector2.ZERO)
	for i in 14:
		var q = Vector2(x-250+fmod(i*173.0,500),70+fmod(i*97.0+clock*7,300))
		h.star(q,1.6+1.2*sin(i+clock*1.4),Color(h.GOLD,.35))
	if doll: h.draw_texture_rect(stage.get_texture(),frame,false,Color.WHITE if on else Color(.05,.05,.13))
	if not on:
		h.words("Not met yet",Vector2(x,476),30,h.DIM,true,h.display)
		h.words("Somebody from a later hour",Vector2(x,510),18,h.DIM)
		return
	h.words(e.name,Vector2(660,462),31,h.GOLD if champion(shown) else h.PAPER,false,h.display,0,380)
	h.words(Text.CHAPTERS[e.hour].name,Vector2(660,486),16,h.DIM,false,null,0,300)
	var n = beaten(shown)
	if n>0: h.words("Beaten once" if n==1 else "Beaten %d times"%n,Vector2(1200-h.measure("Beaten once" if n==1 else "Beaten %d times"%n,16),486),16,h.DIM,false)
	var y = 518
	for row in lines(h,e.lore,18,546):
		h.words(row,Vector2(660,y),18,h.PEARL,false)
		y += 23
	y += 6
	for row in lines(h,e.tip,18,546):
		h.words(row,Vector2(660,y),18,Color("ffd98a"),false)
		y += 23
	if champion(shown): music(h,e)

func lines(h,text,px,width):
	return Array(saga.page.fold(h.say(text),h.bold,px,width))

# What it plays, verse by verse, down the side of the stand.
func music(h,e):
	var set_ = saga.BOSSES[e.name].pages
	if set_.is_empty(): set_ = Guardian.PAGES[4]
	var best = saga.encores.get(str(e.hour))
	for v in set_.size():
		var y = 84+v*37
		for i in set_[v].size():
			var p = Vector2(706+i*34,y)
			var move = set_[v][i]
			var tone = Sheet.LEAP if move in Guardian.LOW else Sheet.DODGE
			h.band(p,30,30,tone,7)
			h.band(p,26,26,h.NIGHT.lerp(tone,.16),6)
			Sheet.icon(h,move,p,tone.lerp(Color.WHITE,.45))
		h.star(Vector2(706+set_[v].size()*34,y),9,Sheet.OPEN)
	if saga.done<=e.hour: return
	var at = Vector2(1172,84)
	saga.board.coin(h,at,15,saga.Outing.grade(best.hurts) if best else 0)
	h.words("Encore",at+Vector2(-24-h.measure("Encore",16),6),16,h.PEARL,false)
	if best:
		var lost = saga.board.lost(best.hurts)
		h.words(lost,at+Vector2(8-h.measure(lost,15),36),15,h.DIM,false)
