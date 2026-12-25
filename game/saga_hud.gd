extends RefCounted
## Story interface. Draws on the shared 1280 x 720 canvas through the main HUD,
## and keeps one live portrait of whoever is speaking.
const Map = preload("res://game/chart.gd")
const Text = preload("res://game/saga_script.gd")
const Cast = preload("res://game/saga_cast.gd")
const Arsenal = preload("res://game/arsenal.gd")
const Tongue = preload("res://game/tongue.gd")
const TIPS = {
	"blade":["Left click or {H}     Swing the Bellblade","X     Swing the Bellblade"],
	"parry":"Swing just as a blow lands to parry it",
	"weapon":"Walk up and take it",
	"art":["Hold left click, or press {G}, for the weapon’s own art","Hold X for the weapon’s own art"],
	"plunge":"Jump, then swing. Land on a head and you bounce straight back up",
	"fire":["Cast with right click or {J}, or strike with the blade","Cast with RT, or strike with the blade"],
	"water":["Press 2 for Water, then cast or strike","RB for Water, then cast or strike"],
	"nature":["Press 3 for Nature. The high lamp needs a cast from below","RB for Nature. The high lamp needs a cast from below"],
	"bounce":"Hop onto the mushroom",
	"swat":"Bat the Fusewicks at the other husks",
	"slide":"Strike a block to send it sliding. Ring the bell to reset",
	"mirror":["Strike a mirror, or press {F}, to turn it","Strike a mirror, or press Y, to turn it"],
	"echo":"Strike a bell to begin, then repeat the song",
	"trace":"Step on every tile once to light the path",
	"pan":"The pan sinks under you and lifts the other. Don’t wait too long",
	"belt":"The arrows show which way the belt runs",
	"page":"Every jump turns the pages over. Hop on the spot to swap them",
	"balloon":"Stand still on the deck and it takes you up",
	"star":"Strike the star lamp, then cross before it goes out",
	"hue":["Each floor holds only its own element. Press 1 to 4, even in the air","Each floor holds only its own element. RB and LB change it, even in the air"],
	"reload":"Three slices, then it has to reload",
	"putout":"Three hits of Water put a kettle out",
	"worm":"A heavy blow shakes them out of the floor",
	"cock":"Run from the pull, then hit it while it is dizzy",
	"snuffer":"It lights its candle to strike. Hit it then",
	"doll":"Cut one in two and both halves fight. Keep moving",
	"tempo":"Jump the ring on every second beat",
	"dry":"Fire, Water, Nature, Wind. Be quick",
	"chord":"Mix elements on one foe for reactions",
	"switch":"Watch the icon beside each foe for its weakness",
	"weak":"Use the element shown under the name",
	"draft":"Jump into the rising air. Wind jumps twice",
	"tube":["Press {F} at the tube","Press Y at the tube"],
	"mount":["Press {F} when you are ready","Press Y when you are ready"],
	"run":["Something is awake. Keep running, and {K} runs faster","Something is awake. Keep running, and LT runs faster"],
	"climb":["Climb. {K} runs faster","Climb. LT runs faster"],
	"timed":"Wind, then Fire, then Water. Be quick",
	"hold":["Press {V} to hold the minute. Everything stops but you","Press Back to hold the minute. Everything stops but you"]}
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
	if who=="hero": return
	if viewport==null: open_viewport()
	if not faces.has(who):
		faces[who] = saga.cast.make(who,viewport)
		faces[who].rotation.y = -.22
		# Where the head is at rest. Nobody is framed in the middle of a hop.
		faces[who].set_meta("aim",faces[who].head.position)
	for key in faces: faces[key].visible = key==who
	var f = faces[who]
	f.talking = 1.8
	var aim = f.get_meta("aim")+Vector3(0,{"wick":.1,"bombazine":.02,"nettle":.05,"tock":.05}.get(who,.14),0)
	var distance = {"wick":2.7,"bombazine":3.9,"nettle":2.7,"tock":2.9}.get(who,3.1)
	eye.position = aim+Vector3(0,.12,distance)
	eye.look_at_from_position(eye.position,aim,Vector3.UP)

func tick(dt):
	if faces.has(shown): faces[shown].tick(dt)

var folded = []
var fold_key = ""
func fold(text,font,px,width):
	var key = "%s/%d/%d"%[text,px,width]
	if key==fold_key: return folded
	var rows = [""]
	for word in text.split(" "):
		var trial = word if rows.back()=="" else rows.back()+" "+word
		if font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width and rows.back()!="": rows.append(word)
		else: rows[-1] = trial
	fold_key = key
	folded = rows
	return rows

# A portrait is cut to its frame, whatever somebody has on their head.
static var DISC = PackedVector2Array(range(48).map(func(i): return Vector2.from_angle(TAU*i/48)))
func face(h,p,r,who):
	var tint = Color(Cast.TINT[who])
	h.circle(p,r+5,h.NIGHT)
	h.circle(p,r,tint.darkened(.62))
	if who=="hero": h.star(p,r*.62,h.GOLD)
	elif viewport:
		# Drawn faces ask for one fresh frame, so nothing renders behind a menu.
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		h.draw_colored_polygon(Array(DISC).map(func(q): return p+q*(r+1)),Color.WHITE,PackedVector2Array(Array(DISC).map(func(q): return Vector2(.5,.5)+q*.5/1.08)),viewport.get_texture())
	h.rim(p,r+3,tint,3)

func talk(h):
	if saga.picture!="": illustrate(h)
	for y in [0,672]: h.draw_rect(Rect2(0,y,1280,48),h.NIGHT)
	if saga.notice_time>0:
		var fade = minf(1,saga.notice_time*2)
		h.star(Vector2(640-h.measure(saga.notice,18)*.5-22,24),9,Color(h.GOLD,fade))
		h.words(saga.notice,Vector2(640,31),18,Color(h.GOLD,fade))
	if saga.asking():
		question(h)
		return
	var item = saga.lines[saga.line]
	var text = saga.words()
	var who = item[0]
	var tint = Color(Cast.TINT[who])
	if saga.picture!="" and plates.get(saga.picture)!=null: return caption(h,who,text,tint)
	# The panel grows upwards when the player asked for larger letters.
	var px = 29 if game.options.large else 23
	var step = 37 if game.options.large else 31
	var rows = fold(text,h.bold,px,740)
	var up = maxf(0,(rows.size()-1)*step-62)+(6 if game.options.large else 0)
	h.band(Vector2(668,566-up*.5),964,164+up,tint.darkened(.25),26)
	h.band(Vector2(668,566-up*.5),956,157+up,Color("121831f4"),25)
	face(h,Vector2(214,552),92,who)
	h.words(Cast.NAMES[who],Vector2(334,527-up),27,tint,false,h.display)
	if Cast.TITLES.has(who): h.words(Cast.TITLES[who],Vector2(350+h.measure(Cast.NAMES[who],27,h.display),526-up),16,h.DIM,false)
	var left = int(saga.shown)
	for i in rows.size():
		h.words(rows[i].substr(0,left),Vector2(334,564-up+i*step+(3 if game.options.large else 0)),px,h.PEARL,false)
		left -= rows[i].length()+1
		if left<=0: break
	if saga.shown>=text.length(): h.diamond(Vector2(1112,622+3*sin(Time.get_ticks_msec()*.007)),8,h.GOLD)
	h.words("A   Next       B   Skip chatter" if game.pad else "Enter   Next       Esc   Skip chatter",Vector2(1120,702),16,h.DIM,true,null,0,300)

# Under a picture the words sit in the lower margin and leave the page alone.
func caption(h,who,text,tint):
	var rows = fold(text,h.bold,21,1010)
	h.draw_rect(Rect2(0,606,1280,114),h.NIGHT)
	h.line(Vector2(0,606),Vector2(1280,606),tint.darkened(.25),2)
	h.words(Cast.NAMES[who],Vector2(56,646),22,tint,false,h.display)
	var left = int(saga.shown)
	for i in rows.size():
		h.words(rows[i].substr(0,left),Vector2(212,644+i*28),21,h.PEARL,false)
		left -= rows[i].length()+1
		if left<=0: break
	if saga.shown>=text.length(): h.diamond(Vector2(1240,640+3*sin(Time.get_ticks_msec()*.007)),8,h.GOLD)
	h.words("A   Next" if game.pad else "Enter   Next",Vector2(1204,702),15,h.DIM)

# Your turn to say something.
func question(h):
	var list = saga.options()
	var top = 604-list.size()*54
	h.band(Vector2(640,top-42),760,54,h.NIGHT,18)
	h.words(saga.words(),Vector2(640,top-35),20,h.PEARL,true,null,0,730)
	for i in list.size():
		var q = Vector2(640,top+18+i*56)
		var bright = game.slot==i
		h.hitboxes.append(Rect2(q-Vector2(330,25),Vector2(660,50)))
		h.band(q,664,51,h.GOLD if bright else Color("4a4f7a"),22)
		if not bright: h.band(q,660,47,Color("121831f4"),22)
		h.words(list[i][0],q+Vector2(0,8),23,h.NIGHT if bright else h.PAPER,true,null,0,630)
	h.words("A   Choose" if game.pad else "{W} / {S}   Move       Enter   Choose",Vector2(1120,702),16,h.DIM,true,null,0,300)

# A full page of the storybook behind the words, drifting very slightly.
var plates = {}
func illustrate(h):
	if not plates.has(saga.picture):
		var path = "res://art/story/page_%s.webp"%saga.picture
		plates[saga.picture] = load(path) if ResourceLoader.exists(path) else null
	var plate = plates[saga.picture]
	if plate==null: return
	var t = Time.get_ticks_msec()*.00012
	var zoom = 1.05+.02*sin(t)
	var size = Vector2(1280,720)*zoom
	h.draw_texture_rect(plate,Rect2((Vector2(1280,654)-size)*.5+Vector2(9*sin(t*1.7),6*cos(t)),size),false)

# While something else is doing the walking: how far, how many, which keys.
func rush(h):
	var r = saga.flight.rush if saga.flight else saga.pursuit
	corner(h)
	second(h)
	if saga.bark_time>0: bark(h)
	if game.message_time>0: h.toast()
	var riding = r.get("on")==true
	var part = clampf(r.s/r.length,0,1) if riding else clampf((r.along(game.player.position)-r.from)/(r.to-r.from),0,1)
	var a = Vector2(440,676)
	var b = Vector2(840,676)
	h.line(a,b,h.NIGHT,12)
	h.line(a,a.lerp(b,part),h.GOLD,6)
	h.diamond(b,11,h.NIGHT)
	h.diamond(b,8,h.PEARL)
	if not riding:
		# The other mark on the line is the reason for running.
		var behind = clampf((r.front-r.from)/(r.to-r.from),0,1)
		h.line(a,a.lerp(b,behind),Color("ff5a4a"),6)
		h.circle(a.lerp(b,behind),10,h.NIGHT)
		h.circle(a.lerp(b,behind),7+1.2*sin(game.elapsed*12),Color("ff5a4a"))
	h.diamond(a.lerp(b,part),13,h.NIGHT)
	h.diamond(a.lerp(b,part),9,h.PAPER)
	if riding:
		if r.combo>1: h.words("%d in a row"%r.combo,Vector2(640,646),20,h.GOLD,true,h.display,6)
		if r.age<7.0:
			var tip = h.say(r.style.keys[int(game.pad)])
			var fade = minf(1,(7.0-r.age)*2)
			h.band(Vector2(640,606),h.measure(tip,19)+70,42,Color(h.GLASS,.92*fade))
			h.words(tip,Vector2(640,613),19,Color(h.PEARL,fade))

func play(h):
	if saga.rushing(): return rush(h)
	veil(h)
	h.combat()
	marker(h)
	corner(h)
	second(h)
	h.surge_meter()
	bell(h)
	h.wheel()
	steel(h)
	if saga.bark_time>0: bark(h)
	if saga.letter_time>0: note(h)
	elif saga.report: outcome(h)
	var b = game.blade
	flair(h)
	stillness(h)
	if b.streak>=4:
		var pop = 1.0+.25*maxf(0,b.streak_time-2.35)
		h.words("%d hits"%b.streak,Vector2(1130,330),roundi(32*pop),h.GOLD,true,h.display,11)
		h.line(Vector2(1070,346),Vector2(1070+120*b.streak_time/2.6,346),h.GOLD,3)
	if game.message_time>0 and saga.letter_time<=0: h.toast()

# The Evening leaves you one lamp's worth of light. Tock leaves you the clock.
static var shade = null
func veil(h):
	var company = saga.company
	var gloom = company.gloom
	if gloom<=0: return
	var at = game.player.position+Vector3.UP
	var c = Vector2(640,392) if game.camera.is_position_behind(at) else game.camera.unproject_position(at)
	if shade==null:
		shade = GradientTexture2D.new()
		shade.fill = GradientTexture2D.FILL_RADIAL
		shade.fill_from = Vector2(.5,.5)
		shade.fill_to = Vector2(1,.5)
		shade.width = 256
		shade.height = 256
		shade.gradient = Gradient.new()
		shade.gradient.offsets = PackedFloat32Array([0.0,.10,.24,.5,1.0])
		shade.gradient.colors = PackedColorArray([Color(1,1,1,0),Color(1,1,1,.05),Color(1,1,1,.62),Color(1,1,1,.86),Color(1,1,1,.92)])
	var night = not company.amber
	h.draw_texture_rect(shade,Rect2(c-Vector2.ONE*1550,Vector2.ONE*3100),false,Color(.035,.02,.17,.92*gloom) if night else Color(.62,.25,.05,.46*gloom))
	if night: return
	var turn = game.elapsed*.35
	for i in 60:
		var way = Vector2.from_angle(TAU*i/60.0+turn)
		h.line(c+way*(318 if i%5 else 300),c+way*336,Color(1,.88,.6,.8*gloom),7 if i%5==0 else 3.4)
	h.line(c+Vector2.from_angle(-turn*9)*226,c+Vector2.from_angle(-turn*9)*330,Color(1,.93,.72,.9*gloom),7)

# Who will come, how warm the bell is, and which key it hangs on.
const FRIENDS = preload("res://art/story/friends.webp")
func bell(h):
	var company = saga.company
	var who = company.who if company.part!="" else company.now()
	if who=="": return
	var here = company.part!=""
	var full = company.charge>=1 and not here
	var tint = Color(company.TINT[who])
	var beat = sin(game.elapsed*6)
	var p = Vector2(90,556)
	var r = 26.0+(1.5*beat if full else 0.0)+5.0*company.glow
	h.band(p+Vector2(84,0),246,40,h.GLASS)
	h.circle(p,r+6,h.NIGHT)
	h.circle(p,r,tint.darkened(.55 if full or here else .72))
	var i = company.ORDER.find(who)
	var face = PackedVector2Array(Array(DISC).map(func(q): return Vector2((i+.5+q.x*.46)/company.ORDER.size(),.5+q.y*.46)))
	h.draw_colored_polygon(Array(DISC).map(func(q): return p+q*r),Color.WHITE if full or here else Color(.62,.62,.74),face,FRIENDS)
	h.rim(p,r+3,Color("746274"),2.4)
	var part = clampf(1-company.since/company.STAY[who],0,1) if company.part=="act" else (float(here) if here else company.charge)
	if part>0: h.draw_arc(p,r+3,-PI/2,part*TAU-PI/2,66,tint if here else h.GOLD if full else tint.lerp(h.PEARL,.35),4.0,true)
	var name = saga.cast.NAMES[who]
	h.words(("D-pad left" if game.pad else "{Z}")+"   "+Tongue.of(name),p+Vector2(43,-1),17,h.GOLD if full else (tint if here else Color("c6b9ad")),false,null,0,150)
	h.words(company.ACTS[who],p+Vector2(43,15),12,Color(h.PEARL,.9 if full or here else .55),false,null,0,150)

# The other player: school, hearts, nova, and how to be helped up.
func second(h):
	var duo = saga.duo
	if not duo.on: return
	var el = duo.their(&"element")
	var most = game.max_hearts()
	var left = duo.their(&"health")
	var p = Vector2(56,496)
	var tint = Color(Map.COLORS[el])
	var width = 26*most+64
	h.band(p+Vector2(width*.5+4,0),width,40,h.GLASS,14)
	h.circle(p,28,h.NIGHT)
	h.rim(p,25,tint,2.4)
	h.emblem(p,18,el,tint)
	var surge = duo.their_hands(&"surge")
	if surge>0: h.draw_arc(p,25,-PI/2,-PI/2+TAU*surge,48,h.GOLD,3.6,true)
	for i in most:
		h.draw_set_transform(p+Vector2(48+26*i,0),0,Vector2.ONE*.86)
		h.heart(Vector2.ZERO,i<left)
	h.draw_set_transform(Vector2.ZERO)
	h.words("Dally",p+Vector2(34,-27),16,h.GOLD,false,h.display,5)
	if surge>=1: h.words(["Full: nova!","Left stick: nova!"][int(duo.device>=0)],p+Vector2(34+h.measure("Dally",16,h.display)+14,-27),15,h.PEARL,false,null,4)
	if duo.fresh>0 and saga.bark_time<=0:
		var fade = minf(1,duo.fresh)
		var rows = duo.keys()
		h.band(Vector2(196,166+rows.size()*13),354,rows.size()*26+34,Color(h.GLASS,.92*fade),16)
		for i in rows.size():
			h.words(rows[i][0],Vector2(42,176+i*26),16,Color(h.GOLD,fade),false,null,0,140)
			h.words(rows[i][1],Vector2(192,176+i*26),16,Color(h.PEARL,fade),false,null,0,164)
	for i in 2: over(h,i)

func over(h,i):
	var duo = saga.duo
	var at = duo.at(i)+Vector3.UP*(2.05 if not duo.out[i] else 1.9)
	if game.camera.is_position_behind(at) or i==1 and duo.carried: return
	var p = game.camera.unproject_position(at)
	if not duo.out[i]:
		if game.battle.enemies.is_empty() and duo.fresh<=0: return
		var tint = Color(Map.COLORS[game.element if i==0 else duo.their(&"element")])
		h.poly(p,[[-9,-9],[9,-9],[0,5]],h.NIGHT,1.35)
		h.poly(p,[[-9,-9],[9,-9],[0,5]],tint)
		return
	h.circle(p,30,h.NIGHT)
	h.draw_arc(p,25,-PI/2,-PI/2+TAU*maxf(.001,duo.wait[i]/duo.WAIT),48,Color(h.DIM,.6),3,true)
	h.draw_arc(p,25,-PI/2,-PI/2+TAU*maxf(.001,duo.help[i]/duo.HELP),48,h.GOLD,6,true)
	h.heart(p,duo.help[i]>0)
	if duo.help[i]<=0: h.words("Stand close",p+Vector2(0,-40),17,h.GOLD,true,null,5)

# Somebody else sits down.
func invite(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0c1228af"))
	h.band(Vector2(640,350),1060,560,Color("0c1531ee"),46)
	h.words("Two at once",Vector2(640,142),44,h.PAPER,true,h.display,6)
	h.words("A friend plays Dally, on this screen, for as long as they like.",Vector2(640,180),20,h.PEARL)
	var sides = [["With a controller","Press A on it now",saga.duo.keys(0)],["On this keyboard","Player one keeps the mouse",saga.duo.keys(-1)]]
	for i in 2:
		var x = 146+508*i
		h.band(Vector2(x+240,357),484,288,Color("1a2348"),18)
		h.words(sides[i][0],Vector2(x+240,250),24,h.GOLD,true,h.display)
		h.words(sides[i][1],Vector2(x+240,278),17,h.DIM)
		var rows = sides[i][2]
		for j in rows.size():
			h.words(rows[j][0],Vector2(x+26,312+j*27),18,h.GOLD,false,null,0,206)
			h.words(rows[j][1],Vector2(x+244,312+j*27),18,h.PEARL,false,null,0,220)
	buttons(h,game.menu_items(),Vector2(640,548),54)

# A fight's result, one line, gone before the next step.
func outcome(h):
	var r = saga.report
	var fade = minf(1,minf(r.left*2.4,(3.6-r.left)*7))
	var p = Vector2(640,178-14*(1-fade))
	var parts = ["%d:%02d"%[int(r.time)/60,int(r.time)%60]]
	if r.rank>0: parts.append(game.battle.brawl.RANKS[r.rank])
	if r.has("got"): parts = ["%d of %d"%[r.got,r.total]]
	elif r.time==0: parts = []
	if r.clean: parts.append("Untouched")
	if r.prize>0: parts.append("+%d seconds"%r.prize)
	var text = "       ".join(parts)
	var w = h.measure(text,20)+90
	h.band(p,w,46,Color(h.GLASS,.92*fade),18)
	h.words(text,p+Vector2(0,7),20,Color(h.GOLD if r.clean else h.PEARL,fade))

# The weapon in hand, and how rested every weapon's art is.
func steel(h):
	var blade = game.blade
	var names = blade.Arsenal
	for i in 4:
		if not saga.armed(i) or i>game.chapter: continue
		var active = blade.tool==i and game.element==i
		var p = Vector2(640+(i-1.5)*79,651-(5 if active else 0))
		var r = 45 if active else 33
		var ratio = 1-blade.rest_ratio(i)
		h.draw_arc(p,r,PI*.75,PI*2.25,40,h.NIGHT,6,true)
		h.draw_arc(p,r,PI*.75,PI*.75+PI*1.5*ratio,40,h.GOLD if ratio>=1 else Color(Map.COLORS[i]),3.4,true)
	var tint = Color(Map.COLORS[game.element])
	var tool = blade.tool
	h.band(Vector2(1150,622),212,58,h.GLASS,20)
	h.words(names.NAMES[tool],Vector2(1150,616),18,h.PAPER,true,h.display)
	var ready = blade.rests[tool]<=0
	h.words(("Hold X   " if game.pad else "{G}   ")+names.ARTS[tool],Vector2(1150,638),15,h.GOLD if ready else h.DIM)
	h.line(Vector2(1070,648),Vector2(1070+160*(1-blade.rest_ratio(tool)),648),tint,2.6)

# The held minute: a clock drawn on the air, running out.
func stillness(h):
	if not "hold" in saga.bonds: return
	var p = Vector2(1236,536)
	var ready = saga.held_rest<=0 and saga.held<=0
	h.circle(p,26,h.NIGHT)
	h.draw_arc(p,22,-PI/2,-PI/2+TAU*(1-saga.held_rest/saga.HOLD_REST),40,h.GOLD if ready else h.DIM,3.4,true)
	h.line(p,p+Vector2(0,-14),h.PAPER,3)
	h.line(p,p+Vector2(9,3),h.PAPER,3)
	h.words("Back" if game.pad else "{V}",p+Vector2(0,44),15,h.GOLD if ready else h.DIM)
	if saga.held<=0: return
	var left = saga.held/saga.HOLD
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color(.86,.9,1.0,.13*minf(1,saga.held*4)))
	var c = Vector2(640,392)
	h.draw_arc(c,196,-PI/2,-PI/2+TAU*left,96,Color(1,.95,.76,.85),5,true)
	for i in 12: h.line(c+Vector2.from_angle(i*TAU/12)*178,c+Vector2.from_angle(i*TAU/12)*190,Color(1,.95,.76,.6),3)
	h.line(c+Vector2.from_angle(-PI/2+TAU*left)*150,c+Vector2.from_angle(-PI/2+TAU*left)*192,h.GOLD,5)

# Style rank under the objective, and a cue over whoever is ready to be finished.
func flair(h):
	var brawl = game.battle.brawl
	var r = brawl.rank()
	if r>0:
		var tint = Color([h.PEARL,h.PEARL,Color("9fe8c8"),Color("8fd4ff"),Color("ffb0d8"),h.GOLD][r])
		h.band(Vector2(1130,268),190,50,Color(h.GLASS,.62),14)
		h.words(brawl.RANKS[r],Vector2(1130,268),roundi(25*(1+.9*brawl.pop)),tint,true,h.display,9,176)
		h.line(Vector2(1070,282),Vector2(1190,282),h.NIGHT,6)
		h.line(Vector2(1070,282),Vector2(1070+120*fposmod(brawl.style,1.0),282),tint,4)
	var ripe = brawl.ripe()
	for foe in game.battle.enemies:
		var p = foe.position+Vector3.UP*(foe.body.position.y+1.1)
		if foe.hp<=0 or game.camera.is_position_behind(p) or not game.camera.is_position_in_frustum(p): continue
		var q = game.camera.unproject_position(p)
		if foe==ripe:
			var text = ("X" if game.pad else "Click" if game.own_mouse() else "{H}")+"   Finish"
			h.band(q-Vector2(0,58),h.measure(text,18)+44,34,h.NIGHT,12)
			h.words(text,q-Vector2(0,52),18,h.GOLD)
		elif foe.daze>.05 and foe.guardian==null:
			for i in 4: h.diamond(q+Vector2(-21+14*i,-34),5,h.GOLD if foe.daze>i*.25 else h.NIGHT)

func next_goal():
	if saga.between() and saga.outing==null:
		for item in saga.world.props:
			if item.kind=="keep" and item.on: return {"flag":"","p":item.p+Vector3.UP*3.4,"text":"Something glints at the far end","hint":""}
		for item in saga.world.props:
			if item.kind=="gap" and item.way=="out": return {"flag":"","p":item.p+Vector3.UP*2,"text":"Step back into the hour","hint":""}
	for g in saga.world.goals:
		if not saga.has(g.flag): return g
	if saga.level==saga.HUB:
		for item in saga.world.props:
			if item.kind=="person" and saga.owed_to(item.who)>=0: return {"flag":"","p":item.p+Vector3.UP*2.4,"text":"Somebody here is missing something","hint":""}
	return null

func marker(h):
	if saga.flight: return
	var found = null if saga.arena else saga.world.usable()
	var key = "Y" if game.pad else "{F}"
	if found:
		var text = key+"    "+found[1]
		h.band(Vector2(640,532 if game.message_time<=0 else 506),h.measure(text,20)+76,42,h.GLASS)
		h.words(text,Vector2(640,539 if game.message_time<=0 else 513),20,h.GOLD)
	var goal = next_goal()
	if goal==null or not game.battle.enemies.is_empty(): return
	h.mark(goal.p,-1)
	if TIPS.has(goal.hint) and goal.p.distance_to(game.player.position)<13 and found==null:
		var tip = TIPS[goal.hint]
		if tip is Array: tip = tip[int(game.pad)]
		h.band(Vector2(640,532 if game.message_time<=0 else 506),h.measure(tip,18)+70,38,h.GLASS)
		h.words(tip,Vector2(640,538 if game.message_time<=0 else 512),18,h.PEARL)

func shard(h,p,r):
	h.diamond(p,r+2,h.NIGHT)
	h.diamond(p,r,Color("8ef6ff"))

func corner(h):
	var width = 30*game.max_hearts()+42
	h.band(Vector2(19+width*.5,47),width,48,h.GLASS,15)
	for i in game.max_hearts(): h.heart(Vector2(54+30*i,47),i<game.health)
	if saga.owed>0 and game.health<game.max_hearts():
		# The heart just lost can still be won back while its ring lasts.
		var q = Vector2(54+30*game.health,47)
		var part = saga.repaid/saga.price()
		var glow = Color("8ef6ff")
		h.heart(q,false)
		for k in 5: h.diamond(q+Vector2.from_angle(-PI/2+TAU*k/5)*21,4,glow if k<part*5-.01 else h.NIGHT)
		h.circle(q+Vector2(0,1),7*part+1.5*sin(game.elapsed*14)*(1-part)+2,glow)
		h.draw_arc(q,16,-PI/2,-PI/2+TAU*saga.owed/saga.OWED,32,glow,2.6,true)
		h.words("Hit back",Vector2(19+width+52,53),16,glow)
	if saga.outing: saga.board.clock(h)
	else:
		h.band(Vector2(87,88),123,33,h.GLASS)
		shard(h,Vector2(49,88),8)
		h.words(str(saga.wallet),Vector2(98,94),17,h.PAPER)
	if saga.level>=0 and saga.outing==null:
		for i in 4:
			var p = Vector2(172+26*i,88)
			h.band(p,24,18,h.NIGHT,2)
			h.band(p,20,14,h.GOLD if (saga.letters>>saga.post(saga.level,i))&1 else Color("5c5b73"),1)
	var goal = next_goal()
	var task = goal.text if goal else ("Choose an hour" if saga.level<0 else "")
	if saga.outing and task=="": task = saga.board.task()
	if saga.arena:
		if saga.arena.endless: task = "Wave %d     Best %d"%[saga.wave+1,saga.queue_best]
		elif saga.boss==null:
			var left = game.battle.enemies.size()+saga.understudies.size()
			task = "%d left in this wave"%left if left>0 else ("Here come the next ones" if saga.wave+1<saga.arena.waves.size() else "That was all of them")
	h.band(Vector2(1070,57),378,71,h.GLASS,22)
	h.words(saga.place().name,Vector2(1070,51),20,h.GOLD,true,h.display,0,340)
	h.words(task,Vector2(1070,77),17,h.PEARL,true,null,0,344)
	if game.save_failed: h.words("Save unavailable",Vector2(1070,121),16,h.PAPER,true,h.bold,4)
	elif game.last_save>0: h.words("Saved",Vector2(1070,134),16,h.PAPER,true,h.bold,4)

func bark(h):
	var fade = minf(1,saga.bark_time*4)
	var bark_px = 22 if game.options.large else 18
	var gap = bark_px+5
	var rows = fold(saga.bark_text,h.bold,bark_px,300)
	var tall = maxf(62,30+rows.size()*gap)
	var p = Vector2(262,150+tall*.5)
	h.band(p,428,tall,Color(h.GLASS,.9*fade),16)
	face(h,Vector2(66,150+tall*.5),36,saga.bark_who)
	for i in rows.size(): h.words(rows[i],Vector2(118,150+tall*.5+6+(i-(rows.size()-1)*.5)*gap),bark_px,Color(h.PEARL,fade),false)

func note(h):
	var item = Text.LETTERS[saga.last_letter]
	var fade = minf(1,minf(saga.letter_time*2,(7.5-saga.letter_time)*4))
	var rows = fold(h.say(item[1]),h.bold,20,470)
	var tall = 108+rows.size()*27
	var p = Vector2(640,560-tall*.5)
	h.band(p,580,tall,Color("fff1d6",fade),4)
	h.band(p,566,tall-12,Color("d9925c",fade*.35),4)
	h.band(p,562,tall-16,Color("fff1d6",fade),4)
	h.words(item[0],p+Vector2(0,-tall*.5+44),24,Color("8a3d36",fade),true,h.display)
	for i in rows.size(): h.words(rows[i],p+Vector2(0,-tall*.5+78+i*27),20,Color("3b2545",fade))
	h.words("Undelivered letter     %d / 28"%bits(saga.letters),p+Vector2(0,tall*.5-14),15,Color("a0705a",fade))

func buttons(h,items,centre,gap=58):
	for j in items.size():
		var q = centre+Vector2(0,j*gap)
		var bright = game.slot==j
		h.hitboxes.append(Rect2(q-Vector2(190,24),Vector2(380,48)))
		h.band(q,392,49,h.GOLD,20)
		if not bright: h.band(q,388,46,h.NIGHT,20)
		h.words(items[j],q+Vector2(0,7),21,h.NIGHT if bright else h.PAPER,true,null,0,360)

func shop(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d26a8"))
	h.band(h.MID,860,640,Color("0c1531f0"),50)
	h.words("Tock’s counter",Vector2(640,98),40,h.PAPER,true,h.display)
	shard(h,Vector2(596,132),9)
	h.words("%d seconds"%saga.wallet,Vector2(616,139),20,h.PEARL,false)
	for i in Text.WARES.size()+2:
		var p = Vector2(640,184+i*54)
		var bright = game.slot==i
		h.hitboxes.append(Rect2(p-Vector2(370,25),Vector2(740,50)))
		if bright: h.band(p,744,50,h.GOLD,18)
		else: h.line(p+Vector2(-350,27),p+Vector2(350,27),Color("343650"),1)
		var ink = h.NIGHT if bright else h.PAPER
		if i>=Text.WARES.size():
			h.words(["The workbench","Leave the counter"][i-Text.WARES.size()],p+Vector2(0,7),21,ink)
			continue
		var ware = Text.WARES[i]
		h.words(ware.name,p+Vector2(-346,7),21,ink,false,null,0,186)
		h.words(ware.note,p+Vector2(-150,7),17,h.NIGHT if bright else h.DIM,false,null,0,415)
		if ware.id in saga.owned: h.words("Yours",p+Vector2(312,7),19,ink)
		else:
			shard(h,p+Vector2(284,0),7)
			h.words(str(ware.cost),p+Vector2(322,7),20,ink if saga.wallet>=ware.cost or bright else Color("d97a84"))

# Every weapon can be taken apart and put back together two ways.
func smith(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d26a8"))
	h.band(h.MID,1120,640,Color("0c1531f0"),50)
	h.words("The workbench",Vector2(640,98),40,h.PAPER,true,h.display)
	shard(h,Vector2(596,132),9)
	h.words("%d seconds"%saga.wallet,Vector2(616,139),20,h.PEARL,false)
	for i in 8:
		var arm = i/2
		var known = arm in saga.arms
		var p = Vector2(612+(i%2)*358,202+arm*112)
		var bright = game.slot==i
		var form = Arsenal.FORMS[arm][i%2]
		var mine = "form%d%d"%[arm,i%2] in saga.owned
		var worn = saga.forms[arm]==i%2
		if i%2==0:
			h.emblem(Vector2(148,p.y),24,arm,Color(Map.COLORS[arm]) if known else h.DIM)
			h.words(Arsenal.NAMES[arm] if known else "Not yet found",Vector2(184,p.y+8),22,h.PAPER if known else h.DIM,false,h.display,0,220)
		h.hitboxes.append(Rect2(p-Vector2(172,48),Vector2(344,96)))
		h.band(p,344,96,h.GOLD if bright else (Color("26406a") if worn else Color("1a2348")),14)
		var ink = h.NIGHT if bright else (h.PAPER if known else h.DIM)
		h.words(form[0],p+Vector2(-150,-14),21,ink,false,null,0,180)
		h.words(form[1],p+Vector2(-150,16),15,h.NIGHT if bright else h.DIM,false,null,0,300)
		if worn: h.words("In hand",p+Vector2(150-h.measure("In hand",15),-14),15,ink,false)
		elif mine: h.words("Yours",p+Vector2(150-h.measure("Yours",15),-14),15,ink,false)
		elif known:
			shard(h,p+Vector2(100,-20),6)
			h.words(str(Arsenal.FORM_COST),p+Vector2(114,-14),16,ink if saga.wallet>=Arsenal.FORM_COST or bright else Color("d97a84"),false)
	var q = Vector2(640,642)
	h.hitboxes.append(Rect2(q-Vector2(170,22),Vector2(340,44)))
	if game.slot==8: h.band(q,344,44,h.GOLD,14)
	h.words("Back to the counter",q+Vector2(0,7),20,h.NIGHT if game.slot==8 else h.PAPER)

func verdict():
	if saga.level==4: return "Tuesday is gone"
	if saga.level==5: return "Everybody who can be found has been found"
	if saga.level<saga.LAST: return "The hour is lit again"
	return {"back":"Tuesday is over. It will be back.","keep":"It is still Tuesday","gold":"A minute that never was"}.get(saga.chosen,"Tuesday is over")

func tally(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0b0d2699"))
	h.band(Vector2(640,342),760,560,Color("0c1531ee"),50)
	h.words(saga.place().name,Vector2(640,130),40,h.PAPER,true,h.display)
	h.words(verdict(),Vector2(640,166),20,h.GOLD)
	var medals = saga.medals()
	var names = ["Restored","Sure-footed","On time"]
	for i in 3:
		var p = Vector2(640+(i-1)*150,236)
		h.star(p,38,h.GOLD if medals[i] else Color("3c3f5c"))
		h.words(names[i],p+Vector2(0,60),17,h.PEARL if medals[i] else h.DIM,true,null,0,140)
	var found = range(4).filter(func(i): return (saga.letters>>saga.post(saga.level,i))&1).size()
	var par = saga.place().par
	var rows = [["Seconds found",str(saga.earned)],["Letters",("%d / 4"%found)],["Falls","%d     3 or fewer for a star"%saga.level_falls],
		["Time","%d:%02d     under %d:%02d for a star"%[int(saga.level_time)/60,int(saga.level_time)%60,par/60,par%60]]]
	for i in rows.size():
		h.words(rows[i][0],Vector2(400,342+i*30),19,h.DIM,false)
		h.words(rows[i][1],Vector2(600,342+i*30),19,h.PEARL,false)
	var kept = saga.kept(saga.level)
	h.words(saga.Gaps.KEEPS[saga.level].name if kept else "Something is still lost in here",Vector2(690,372),17,h.GOLD if kept else h.DIM,false)
	if saga.level==saga.LAST: h.words("What the others have kept     %d of 60"%saga.minute(),Vector2(640,464),18,h.GOLD)
	buttons(h,game.menu_items(),Vector2(640,506))

# The front page. The day is only an outline until somebody has put it back.
const DAYS = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]
func cover(h):
	h.draw_texture_rect(h.menu_shade,Rect2(Vector2.ZERO,h.MID*2),false)
	var x = 342.0
	var home = not saga.read("endings",[]).is_empty()
	h.words("Elementa",Vector2(x,92),30,h.GOLD,true,h.display)
	for side in [-1,1]:
		h.line(Vector2(x+side*92,82),Vector2(x+side*196,82),Color(h.GOLD,.6),1.2)
		h.star(Vector2(x+side*202,82),5,h.GOLD)
	var rows = ["The Missing","Tuesday"]
	# Every language puts the day somewhere else.
	var day = 1 if Tongue.lang=="en" else 0
	for i in 2:
		var size = 70
		var p = Vector2(x,168+i*72)
		if i==day and not home: hollow(h,rows[i],p,size)
		else:
			h.words(rows[i],p+Vector2(0,4),size,Color("713647"),true,h.display,0,560)
			h.words(rows[i],p,size,h.GOLD if i==day else h.PAPER,true,h.display,0,560)
	week(h,Vector2(x,298),home)
	var note = "Nobody has asked where it went. Yet." if not saga.exists() else "%d of 7 hours lit     %d / 28 letters"%[saga.read("done",0),bits(saga.read("letters",0))]
	h.words(note,Vector2(x,358),17,h.PEARL,true,null,0,560)
	var items = game.menu_items()
	for j in items.size():
		var q = Vector2(x,402+j*43)
		var bright = game.slot==j
		h.hitboxes.append(Rect2(q-Vector2(170,21),Vector2(340,42)))
		if bright:
			h.band(q,348,42,h.GOLD,18)
			for side in [-1,1]: h.star(q+Vector2(side*146,0),8,h.NIGHT)
		h.words(items[j],q+Vector2(0,7),22,h.NIGHT if bright else h.PAPER,true,null,0 if bright else 4,270)
	h.footing(x)

func hollow(h,text,p,size):
	var said = Tongue.of(text)
	var wide = h.display.get_string_size(said,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var at = p-Vector2(wide*.5,0)
	h.draw_string_outline(h.display,at,said,HORIZONTAL_ALIGNMENT_LEFT,-1,size,7,h.GOLD)
	h.draw_string(h.display,at,said,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("171a36"))

# Seven leaves on a wire, and the place where there ought to be another one.
func week(h,p,home):
	h.line(p+Vector2(-206,-27),p+Vector2(206,-27),Color(h.GOLD,.55),1.6)
	for i in 7:
		var q = p+Vector2((i-3)*58,0)
		var gone = i==1 and not home
		var sway = .05*sin(game.title_time*1.3+i*1.9)
		h.draw_set_transform(q-Vector2(0,27),sway)
		if gone:
			h.draw_colored_polygon(PackedVector2Array([Vector2(-21,2),Vector2(21,2),Vector2(21,11),Vector2(14,15),Vector2(8,10),Vector2(1,17),Vector2(-6,11),Vector2(-13,16),Vector2(-21,9)]),Color("cbb9a4"))
		else:
			h.draw_rect(Rect2(-21,2,42,46),h.GOLD if i==1 else Color("f6ead2"))
			h.draw_rect(Rect2(-21,2,42,12),Color("c2584f"))
		h.draw_circle(Vector2(0,1),3.4,Color("8a5a72"))
		if not gone: h.words(DAYS[i],Vector2(0,37),16,Color("3b2348"),true,null,0,40)
		h.draw_set_transform(Vector2.ZERO)

func story(h):
	h.draw_texture_rect(h.menu_shade,Rect2(Vector2.ZERO,h.MID*2),false)
	var erase = game.mode=="story_confirm"
	h.star(Vector2(342,168),30,h.GOLD)
	if game.mode=="stories":
		h.words("Choose a story",Vector2(342,262),44,h.PAPER,true,h.display,6,560)
		buttons(h,game.menu_items(),Vector2(342,340))
		return
	h.words("Start over?" if erase else Text.TITLE,Vector2(342,262),44,h.PAPER,true,h.display,6,600)
	h.words("This erases the story, its seconds and letters." if erase else "Empty page" if not saga.exists() else "%d of 7 hours lit     %d / 28 letters"%[saga.read("done",0),bits(saga.read("letters",0))],Vector2(342,304),20,h.PEARL,true,null,0,600)
	buttons(h,game.menu_items(),Vector2(342,408))

static func bits(value):
	var n = 0
	for i in 28: n += (int(value)>>i)&1
	return n

# Returns true when the story owns this frame.
func draw(h):
	match game.mode:
		"title": cover(h)
		"story","story_confirm","stories": story(h)
		"shop": shop(h)
		"smith": smith(h)
		"tally": tally(h)
		"board": saga.board.board(h)
		"coats": saga.board.coats(h)
		"result": saga.board.result(h)
		"album": saga.board.album.draw(h)
		"favour": saga.board.favour(h)
		"photo": saga.darkroom.draw(h)
		"talk": talk(h)
		"invite": invite(h)
		"play":
			if not saga.active: return false
			if game.spirit.hurt>0: h.hurt_veil()
			play(h)
		"lost":
			if saga.outing==null: return false
			h.hurt_veil()
			play(h)
		_: return false
	if game.fading>0: h.fade()
	return true
