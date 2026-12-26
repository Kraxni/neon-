extends RefCounted
## Story interface. Draws on the shared 1280 x 720 canvas through the main HUD.
## Nothing in here talks. There is a page for reading what has been found, and
## a page that keeps it.
const Map = preload("res://game/chart.gd")
const Text = preload("res://game/saga_script.gd")
const Arsenal = preload("res://game/arsenal.gd")
const Tongue = preload("res://game/tongue.gd")
const ITALIC = preload("res://art/fonts/cormorant/Cormorant-Italic.woff2")
# Two hands that are not quite two: the keeper's and the walker's.
const HANDS = {"A":preload("res://art/fonts/hands/HomemadeApple.woff2"),"B":preload("res://art/fonts/hands/NothingYouCouldDo.woff2")}
const INKS = {"A":Color("2a2338"),"B":Color("40281e")}
const TIPS = {
	"blade":["Left click or {H}     Swing the Bellblade","X     Swing the Bellblade"],
	"parry":"Swing just as a blow lands to parry it",
	"weapon":"Walk up and take it",
	"art":["Hold left click, or press {G}, for the weapon’s own art","Hold X for the weapon’s own art"],
	"plunge":"Jump, then swing. Land on a head and you bounce straight back up",
	"fire":["Cast with right click or {J}, or strike with the blade","Cast with RT, or strike with the blade"],
	"water":["Press 2 for Water, then cast or strike","RB for Water, then cast or strike"],
	"nature":["Press 3 for Nature. The high lamp needs a cast from below","RB for Nature. The high lamp needs a cast from below"],
	"bounce":"Step onto the cap",
	"swat":"Swing just before one goes off, and it is theirs",
	"slide":"Strike a block to send it sliding. Ring the bell to reset",
	"mirror":["Strike a mirror, or press {F}, to turn it","Strike a mirror, or press Y, to turn it"],
	"echo":"Strike a bell to begin, then ring them in the same order",
	"trace":"Step on every tile once to light the path",
	"pan":"One side sinks under you and lifts the other. Do not wait too long",
	"belt":"The marks show which way the floor runs",
	"page":"Every jump turns the floor over. Hop on the spot to turn it back",
	"balloon":"Stand still on the deck and it takes you up",
	"star":"Strike the lamp, then cross before it goes out",
	"hue":["Each floor holds only its own element. Press 1 to 4, even in the air","Each floor holds only its own element. RB and LB change it, even in the air"],
	"reload":"Three shots, then it has nothing left for a moment",
	"putout":"Three hits of Water put it out",
	"worm":"A heavy blow shakes them out of the floor",
	"cock":"Run from the pull, then hit it while it is dizzy",
	"snuffer":"It has to light a candle to strike. Hit it then",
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
var glance = preload("res://game/glance.gd").new()

func setup(controller):
	saga = controller
	game = saga.game
	glance.setup(saga)

# Lines that fit a width. The last few answers are kept, since they are asked
# for again every frame.
var folds = {}
func fold(text,font,px,width):
	var key = [text,font,px,width]
	if folds.has(key): return folds[key]
	if folds.size()>80: folds.clear()
	var rows = [""]
	for word in text.split(" "):
		var trial = word if rows.back()=="" else rows.back()+" "+word
		if font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width and rows.back()!="": rows.append(word)
		else: rows[-1] = trial
	folds[key] = rows
	return rows

# --- Reading ----------------------------------------------------------------

func reading(h):
	var r = saga.reading
	if saga.curfew:
		var bar = 64.0*smoothstep(0,.9,saga.curfew.age)
		for y in [0.0,720.0-bar]: h.draw_rect(Rect2(-600,y,2480,bar),Color.BLACK)
	if r==null: return
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color(.02,.02,.035,.84*smoothstep(0,.35,r.age)))
	if r.look=="stone": carving(h,h.MID-Vector2(0,14),r.title,r.rows,r.age,960)
	else: sheet(h,h.MID-Vector2(0,16),r.title,r.rows[0],r.look,r.age)
	if r.age>saga.written():
		var tint = Color(h.PEARL,.72*smoothstep(0,.5,r.age-saga.written()))
		h.words("A   Close" if game.pad else "Enter   Close",Vector2(640,694),17,tint)

func stature(h,rows,title,px,width):
	var sum = rows.reduce(func(t,row): return t+fold(h.say(row),h.display,px,width-190).size(),0)
	return (sum+.46*(rows.size()-1))*px*1.24+(76.0 if title!="" else 0.0)

# Words cut in stone come up one line at a time, the way they were cut.
func carving(h,mid,title,rows,age,width,large=true):
	var px = (40 if game.options.large else 34) if large else 23
	# What says more is cut smaller.
	while large and px>24 and stature(h,rows,title,px,width)>484: px -= 1
	var step = px*1.24
	var lines = []
	for i in rows.size():
		for line in fold(h.say(rows[i]),h.display,px,width-190): lines.append([line,i])
		lines.append(["",i])
	lines.pop_back()
	var tall = stature(h,rows,title,px,width)
	var w = width*.5
	var q = tall*.5+(76 if large else 34)
	var show = smoothstep(0,.45,age)
	var body = PackedVector2Array([mid+Vector2(-w+16,-q),mid+Vector2(w*.31,-q-7),mid+Vector2(w-30,-q+3),mid+Vector2(w,-q+40),mid+Vector2(w-7,q*.4),mid+Vector2(w,q-22),mid+Vector2(w-22,q),mid+Vector2(-w*.2,q+6),mid+Vector2(-w+10,q-4),mid+Vector2(-w,q-60),mid+Vector2(-w+6,-q*.3),mid+Vector2(-w-2,-q+24)])
	var tones = PackedColorArray(Array(body).map(func(v): return Color("33313b").lerp(Color("17161d"),clampf((v.y-mid.y+q)/(2*q),0,1))*Color(1,1,1,show)))
	h.draw_colored_polygon(PackedVector2Array(Array(body).map(func(v): return v+Vector2(6,12))),Color(0,0,0,.5*show))
	h.draw_polygon(body,tones)
	h.draw_polyline(body.slice(0,4),Color(1,.97,.9,.20*show),1.6,true)
	var y = mid.y-tall*.5+step*.76
	if title!="":
		h.words(title,Vector2(mid.x,y),px+12,Color(h.GOLD,show),true,h.display,0,width-150)
		y += 76
	for line in lines:
		var up = smoothstep(0,.8,age-.35-.62*line[1])
		if line[0]!="" and up>0:
			h.words(line[0],Vector2(mid.x,y-1.4),px,Color(0,0,0,.75*up),true,h.display)
			h.words(line[0],Vector2(mid.x,y+1.2),px,Color(1,1,1,.12*up),true,h.display)
			h.words(line[0],Vector2(mid.x,y),px,Color(h.PAPER,.94*up),true,h.display)
		y += step if line[0]!="" else step*.46

# A letter, folded in three, with whatever it was stamped with.
func sheet(h,mid,title,text,hand,age,large=true):
	var font = HANDS[hand]
	var px = ((29 if game.options.large else 25) if hand=="A" else (33 if game.options.large else 29)) if large else (18 if hand=="A" else 21)
	var step = px*(1.72 if hand=="A" else 1.42)
	var w = 350.0 if large else 262.0
	var lines = fold(h.say(text),font,px,2*w-(112 if large else 76))
	var q = maxf(lines.size()*step*.5+(84 if large else 56),150)
	var show = smoothstep(0,.4,age)
	var lean = -.012 if hand=="A" else .016
	h.draw_set_transform(mid+Vector2(0,22*(1-show)),lean)
	var body = PackedVector2Array([Vector2(-w,-q),Vector2(-w*.2,-q+3),Vector2(w-2,-q-2),Vector2(w,-q*.33),Vector2(w-4,q*.33),Vector2(w+1,q-3),Vector2(w*.3,q),Vector2(-w+3,q+2),Vector2(-w-2,q*.33),Vector2(-w+3,-q*.33)])
	var tones = PackedColorArray(Array(body).map(func(v): return Color("d6c8a8").lerp(Color("a99876"),clampf(absf(v.x)/w*.28+(v.y+q)/(2*q)*.42,0,1))*Color(1,1,1,show)))
	h.draw_colored_polygon(PackedVector2Array(Array(body).map(func(v): return v+Vector2(8,13))),Color(0,0,0,.45*show))
	h.draw_polygon(body,tones)
	for s in [-.33,.33]:
		h.draw_line(Vector2(-w,q*s),Vector2(w,q*s),Color(.24,.16,.08,.20*show),2.0,true)
		h.draw_line(Vector2(-w,q*s+2),Vector2(w,q*s+2),Color(1,.98,.9,.22*show),1.4,true)
	# Postmark.
	var stamp = Vector2(w-(70 if large else 50),-q+(56 if large else 42))
	var ring = Color(.42,.18,.14,.55*show)
	for r in ([33.0,27.0] if large else [23.0,19.0]): h.draw_arc(stamp,r,0,TAU,48,ring,1.6,true)
	for i in 4: h.draw_line(stamp+Vector2(-(66 if large else 48),-9+6*i),stamp+Vector2(-(36 if large else 26),-9+6*i),ring,1.4,true)
	for a in [-1.9,.35]: h.draw_line(stamp,stamp+Vector2.from_angle(a)*(20 if large else 13),ring,2.2,true)
	h.words(title,Vector2(-w+(56 if large else 38),-q+(52 if large else 38)),22 if large else 17,Color(.42,.18,.14,.92*show),false,ITALIC,0,2*w-(250 if large else 176))
	var left = int(maxf(0,age-.3)*230) if large else 9999
	var y = -lines.size()*step*.5+step*.72+(18 if large else 12)
	for line in lines:
		if left>0: h.words(line.substr(0,left),Vector2(-w+(56 if large else 38),y),px,Color(INKS[hand],show),false,font)
		left -= line.length()+1
		y += step
	h.draw_set_transform(Vector2.ZERO)

# It went wrong: the light closes to whoever fell. The rest of it is in dirge.gd.
var dark = null
func gone(h):
	var down = saga.dirge.age
	var lens = game.camera
	var feet = game.player.position+Vector3.UP*.5
	var at = lens.unproject_position(feet) if not lens.is_position_behind(feet) else h.MID
	if dark==null:
		dark = GradientTexture2D.new()
		dark.gradient = Gradient.new()
		dark.gradient.offsets = PackedFloat32Array([0,.09,.19,.31,1])
		dark.gradient.colors = PackedColorArray([Color(.02,.02,.045,.0),Color(.02,.02,.045,.10),Color(.02,.02,.045,.58),Color(.02,.02,.045,.88),Color(.02,.02,.045,.94)])
		dark.fill = GradientTexture2D.FILL_RADIAL
		dark.fill_from = Vector2(.5,.5)
		dark.fill_to = Vector2(1,.5)
		dark.width = 512
		dark.height = 512
	h.draw_texture_rect(dark,Rect2(at-Vector2.ONE*1500,Vector2.ONE*3000),false,Color(1,1,1,smoothstep(0,.8,down)))
	var said = smoothstep(.45,1.0,down)
	h.words("Not this time",Vector2(640,112),58,Color(h.PAPER,said),true,h.display,6,760)
	h.words("The last lantern is still lit.",Vector2(640,152),20,Color(h.PEARL,said*.85),true,ITALIC,5)
	if is_instance_valid(saga.boss) and said>0: reached(h,said,down)
	if down>.3: h.choice(Vector2(640,672),420,48,"Go back to the lantern",true,26,360)
	else: h.hitboxes.append(Rect2(430,648,420,48))

# How far into a champion's song it was.
func reached(h,k,down):
	var foe = saga.boss
	var verses = foe.guardian.phase_count
	var part = clampf(1.0-float(foe.hp)/maxf(1,foe.maximum),0,1)*smoothstep(.9,1.9,down)
	var from = Vector2(430,196)
	var to = Vector2(850,196)
	h.line(from,to,Color(h.PEARL,.28*k),2)
	h.line(from,from.lerp(to,part),Color(h.GOLD,k),3)
	for i in range(1,verses): h.diamond(from.lerp(to,float(i)/verses),4,Color(h.GOLD if part>=float(i)/verses else h.PEARL,(1.0 if part>=float(i)/verses else .5)*k))
	var q = from.lerp(to,part)
	h.diamond(q,8,Color(h.NIGHT,k))
	h.diamond(q,6,Color(h.GLOW,k))
	h.words(foe.guardian.name_tag,Vector2(640,226),17,Color(h.PEARL,.8*k),true,h.display,4)

# One line in the margin, for as long as it takes to read.
var perch = 580.0
func margin(h):
	if saga.margin_time<=0 or saga.margin=="": return
	var fade = minf(1,minf(saga.margin_time*1.6,1.0))
	# Above the name of the element, and above whatever else is being said.
	# Under a champion everything else is said at the side, so it stays low there
	# and never runs across the one who has to be watched.
	var beside = is_instance_valid(saga.boss)
	perch = lerpf(perch,512.0 if (game.message_time>0 and not beside) or saga.letter_time>0 and not saga.arena else 580.0,.2)
	var y = perch
	h.words(saga.margin,Vector2(640,y),25,Color(h.PAPER,fade),true,ITALIC,7,1080)

# An envelope in the pocket. It can wait.
func found(h):
	if saga.letter_time<=0 or saga.arena or saga.flight: return
	var fade = minf(1,minf(saga.letter_time*1.5,(9.0-saga.letter_time)*4))
	var text = ("Y" if game.pad else "{F}")+"    Read it"
	var free = saga.world.usable()==null
	var p = Vector2(640,532)
	if not free: return
	var w = h.measure(text,20)+112
	h.band(p,w,44,Color(h.GLASS,.86*fade),14)
	envelope(h,p+Vector2(-w*.5+36,0),1.0,Color(h.PAPER,fade))
	h.words(text,p+Vector2(-w*.5+66,7),20,Color(h.GOLD,fade),false)

func envelope(h,p,k,c):
	h.poly(p,[[-13,-9],[13,-9],[13,9],[-13,9]],h.NIGHT,k*1.14)
	h.poly(p,[[-13,-9],[13,-9],[13,9],[-13,9]],c,k)
	h.line(p+Vector2(-13,-9)*k,p+Vector2(0,2)*k,h.NIGHT,1.5*k)
	h.line(p+Vector2(0,2)*k,p+Vector2(13,-9)*k,h.NIGHT,1.5*k)

func jar(h,p,k,c):
	var body = [[-5,-10],[-4,-6],[-9,-1],[-9,5],[-5,11],[5,11],[9,5],[9,-1],[4,-6],[5,-10]]
	h.poly(p,body,h.NIGHT,k*1.18)
	h.poly(p,body,c,k)
	# Mended, like all of them.
	h.line(p+Vector2(-2,-7)*k,p+Vector2(2,-1)*k,h.NIGHT,1.3*k)
	h.line(p+Vector2(2,-1)*k,p+Vector2(-3,5)*k,h.NIGHT,1.3*k)
	h.line(p+Vector2(2,-1)*k,p+Vector2(7,3)*k,h.NIGHT,1.1*k)

func slate(h,p,k,c):
	h.poly(p,[[-8,11],[-9,-8],[-5,-13],[4,-12],[9,-6],[8,11]],h.NIGHT,k*1.16)
	h.poly(p,[[-8,11],[-9,-8],[-5,-13],[4,-12],[9,-6],[8,11]],c,k)
	for i in 3: h.line(p+Vector2(-4,-5+5*i)*k,p+Vector2(4,-5+5*i)*k,h.NIGHT,1.4*k)

# --- What has been found ------------------------------------------------------

const ROWS = 8
const COLUMNS = 8
const KEYS = ["ash","tide","root","gale","dark","flat","last","hall"]

# Four envelopes, three stones and the label off a jar to an hour. The landing has the stones, and one
# envelope that is not there until all the others are.
func holds(slot):
	var row = slot/COLUMNS
	var i = slot%COLUMNS
	if i==7: return {"jar":row,"have":"jar%d"%row in saga.bonds} if row<7 else null
	if i>3:
		var id = KEYS[row]+str(i-3)
		return {"stone":id,"have":"stone:"+id in saga.bonds}
	if row==7: return {"letter":saga.LETTERS,"have":"last_letter" in saga.bonds} if i==0 else null
	var n = saga.post(row,i)
	return {"letter":n,"have":(saga.letters>>n)&1==1}

func open_letters():
	game.previous = "pause"
	game.mode = "letters"
	game.slot = 0
	var row = saga.level if saga.level>=0 else 7
	for i in range(COLUMNS):
		var q = holds(row*COLUMNS+i)
		if q and q.have:
			game.slot = row*COLUMNS+i
			return
	for i in ROWS*COLUMNS:
		var q = holds(i)
		if q and q.have:
			game.slot = i
			return

func letter_items(): return range(ROWS*COLUMNS).map(func(i): return "found%d"%i)+["Put them away"]

func steer(slot,across,down):
	if slot>=ROWS*COLUMNS: return slot if across else ((ROWS-1)*COLUMNS if down<0 else 0)
	if across:
		for k in COLUMNS:
			slot = slot/COLUMNS*COLUMNS+posmod(slot%COLUMNS+across,COLUMNS)
			if holds(slot): return slot
	var row = slot/COLUMNS+down
	if row<0 or row>=ROWS: return ROWS*COLUMNS
	slot = row*COLUMNS+slot%COLUMNS
	return slot if holds(slot) else row*COLUMNS

func letters(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0a0a11ea"))
	h.words("What you have found",Vector2(64,78),42,h.PAPER,false,h.display,0,560)
	h.words("%d / 28 letters     %d / 24 stones     %d / 7 labels"%[bits(saga.letters),saga.bonds.filter(func(q): return str(q).begins_with("stone:")).size(),saga.bonds.filter(func(q): return str(q).begins_with("jar")).size()],Vector2(66,106),17,h.DIM,false)
	for row in ROWS:
		var y = 160+row*58
		var known = row==7 or row<=saga.done
		h.words(Text.HALL.name if row==7 else Text.CHAPTERS[row].name if known else ". . .",Vector2(66,y+7),22,h.PAPER if known else h.DIM,false,h.display,0,222)
		for i in COLUMNS:
			var slot = row*COLUMNS+i
			var q = holds(slot)
			var p = Vector2(316+44*i+(22 if i>3 else 0)+(22 if i>6 else 0),y)
			# Every place keeps its number, empty ones too.
			h.hitboxes.append(Rect2(p-Vector2(22,26),Vector2(44,52)) if q else Rect2(-99,-99,1,1))
			if q==null: continue
			var bright = game.slot==slot
			if bright: h.lit(p,78,50)
			if not q.have:
				h.diamond(p,4,Color(h.DIM,.42))
				continue
			var tint = h.GLOW if bright else Color("b9ad94")
			if q.has("jar"): jar(h,p,1.0,tint)
			elif q.has("stone"): slate(h,p,1.05,Color("a7a3ab") if not bright else h.GLOW)
			else: envelope(h,p,1.0,tint)
	h.choice(Vector2(230,664),330,40,"Put them away",game.slot>=ROWS*COLUMNS,24)
	var q = holds(game.slot) if game.slot<ROWS*COLUMNS else null
	var mid = Vector2(972,360)
	if q and q.have:
		if q.has("jar"):
			jar(h,mid-Vector2(0,96),4.4,Color("b9ad94"))
			var lines = fold(h.say(Text.JARS[q.jar]),h.display,27,430)
			for k in lines.size(): h.words(lines[k],mid+Vector2(0,36+34*k),27,h.PAPER,true,h.display,0,560)
		elif q.has("stone"): carving(h,mid,"",Text.STONES[q.stone],9.0,560,false)
		else:
			var item = saga.letter(q.letter)
			sheet(h,mid,item[0],item[1],item[2],9.0,false)
	elif game.slot<ROWS*COLUMNS: h.words("Not found yet",mid,24,Color(h.DIM,.7),true,ITALIC)

# While something else is doing the walking: how far, how many, which keys.
func rush(h):
	var r = saga.flight.rush if saga.flight else saga.pursuit
	glance.corner(h)
	second(h)
	margin(h)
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
	if game.camera.sitter: return introduce(h)
	if game.camera.overture>.06: return herald(h)
	veil(h)
	h.combat()
	marker(h)
	glance.corner(h)
	second(h)
	glance.tools(h)
	found(h)
	if saga.report: outcome(h)
	glance.flair(h)
	stillness(h)
	margin(h)
	if game.message_time>0: h.toast()

# Nothing on the screen but a figure and what it is called.
func introduce(h):
	var show = game.camera.portrait
	var bar = 62.0*show
	h.draw_rect(Rect2(0,0,1280,bar),Color.BLACK)
	h.draw_rect(Rect2(0,720-bar,1280,bar),Color.BLACK)
	var age = game.camera.sitter.age
	var fallen = game.camera.sitter.fallen
	var due = .35 if fallen else 1.35
	var lit = smoothstep(due,due+.4,age)*smoothstep(0,.4,game.camera.sitter.over-age)
	if lit<=0: return
	var name_ = game.camera.sitter.title
	var p = Vector2(96,590)
	h.words(name_,p+Vector2(2,3),58,Color(0,0,0,.55*lit),false,h.display)
	# Crossed off, in the same stroke that breaks it.
	var struck = smoothstep(1.24,1.42,age) if fallen else 0.0
	h.words(name_,p,58,Color(h.PAPER.lerp(h.DIM,struck),lit),false,h.display)
	var long = h.measure(name_,58,h.display)
	if fallen:
		if struck>0: h.draw_line(p+Vector2(-14,-14),p+Vector2(-14+(long+30)*struck,-20),Color(h.GOLD,lit),3.2,true)
		return
	h.draw_line(p+Vector2(2,20),p+Vector2(2+long*smoothstep(1.4,2.1,age),20),Color(h.GOLD,.8*lit),1.6,true)

# The hour, and what it says about itself.
func herald(h):
	var o = game.camera.opening
	var bar = 62.0*smoothstep(.06,.5,game.camera.overture)
	for y in [0.0,720.0-bar]: h.draw_rect(Rect2(-600,y,2480,bar),Color.BLACK)
	var lit = smoothstep(.55,1.2,o.age)*(1-smoothstep(3.0,3.8,o.age))
	if lit<=0: return
	var p = Vector2(96,556)
	# The one white hour is written in ink.
	var pale = saga.level==5
	var under = Color.WHITE if pale else Color.BLACK
	h.words(o.title,p+Vector2(2,3),76,Color(under,.5*lit),false,h.display)
	h.words(o.title,p,76,Color(Color("2a2438") if pale else h.PAPER,lit),false,h.display)
	var long = h.measure(o.title,76,h.display)
	h.draw_line(p+Vector2(3,22),p+Vector2(3+long*smoothstep(.8,1.9,o.age),22),Color(Color("8a6a34") if pale else h.GOLD,.85*lit),1.8,true)
	var sub = smoothstep(1.2,1.9,o.age)*lit
	h.words(o.line,p+Vector2(5,60),29,Color(under,.6*sub),false,h.display)
	h.words(o.line,p+Vector2(4,58),29,Color(Color("3a3250") if pale else h.PEARL,sub),false,h.display)

# The dark closes in to one lamp's worth of light, or the clock face does.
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
	h.words("The Other",p+Vector2(34,-27),17,h.GOLD,false,h.display,5)
	if surge>=1: h.words(["Full: nova!","Left stick: nova!"][int(duo.device>=0)],p+Vector2(34+h.measure("The Other",17,h.display)+14,-27),15,h.PEARL,false,null,4)
	if duo.fresh>0:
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
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("0a0a11af"))
	h.band(Vector2(640,350),1060,560,Color("12121bee"),46)
	h.words("Two at once",Vector2(640,142),44,h.PAPER,true,h.display,6)
	h.words("Somebody else plays you, a moment further along, on this screen.",Vector2(640,180),20,h.PEARL)
	var sides = [["With a controller","Press A on it now",saga.duo.keys(0)],["On this keyboard","Player one keeps the mouse",saga.duo.keys(-1)]]
	for i in 2:
		var x = 146+508*i
		h.band(Vector2(x+240,357),484,288,Color("201f2b"),18)
		h.words(sides[i][0],Vector2(x+240,250),24,h.GOLD,true,h.display)
		h.words(sides[i][1],Vector2(x+240,278),17,h.DIM)
		var rows = sides[i][2]
		for j in rows.size():
			h.words(rows[j][0],Vector2(x+26,312+j*27),18,h.GOLD,false,null,0,206)
			h.words(rows[j][1],Vector2(x+244,312+j*27),18,h.PEARL,false,null,0,220)
	buttons(h,game.menu_items(),Vector2(640,548),54)

# A fight's result: one word, a thread under it, and what it was worth.
var hush = null
func outcome(h):
	var r = saga.report
	var fade = minf(1,minf(r.left*2.4,(3.6-r.left)*7))
	var age = 3.6-r.left
	var parts = ["%d:%02d"%[int(r.time)/60,int(r.time)%60]]
	if r.rank>0: parts.append(game.battle.brawl.RANKS[r.rank])
	if r.has("got"): parts = ["%d of %d"%[r.got,r.total]]
	elif r.time==0: parts = []
	if r.clean: parts.append("Untouched")
	if r.prize>0: parts.append("+%d seconds"%r.prize)
	var y = 158.0
	# A soft dark behind the words: some of these skies are nearly white.
	if hush==null:
		hush = GradientTexture2D.new()
		hush.gradient = Gradient.new()
		hush.gradient.offsets = PackedFloat32Array([0,.35,.7,1])
		hush.gradient.colors = PackedColorArray([Color(.03,.03,.06,.74),Color(.03,.03,.06,.52),Color(.03,.03,.06,.14),Color(.03,.03,.06,0)])
		hush.fill = GradientTexture2D.FILL_RADIAL
		hush.fill_from = Vector2(.5,.5)
		hush.fill_to = Vector2(1,.5)
		hush.width = 256
		hush.height = 256
	h.draw_texture_rect(hush,Rect2(640-390,y-88,780,186),false,Color(1,1,1,fade))
	if r.has("title"):
		h.words(r.title,Vector2(640,y),46,Color(h.PAPER,fade),true,h.display,7,860)
		y += 20
	var out = 190*(1-pow(1-minf(1,age/.6),3))
	h.line(Vector2(640-out,y),Vector2(640+out,y),Color(h.GOLD,.8*fade),2)
	h.diamond(Vector2(640,y),5,Color(h.GOLD,fade))
	h.words("       ".join(parts),Vector2(640,y+30),20,Color(h.GOLD if r.clean else h.PEARL,fade*smoothstep(.25,.55,age)),true,null,6)

# The held minute: a clock drawn on the air, running out.
func stillness(h):
	if saga.held<=0: return
	var left = saga.held/saga.HOLD
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color(.86,.9,1.0,.13*minf(1,saga.held*4)))
	var c = Vector2(640,392)
	h.draw_arc(c,196,-PI/2,-PI/2+TAU*left,96,Color(1,.95,.76,.85),5,true)
	for i in 12: h.line(c+Vector2.from_angle(i*TAU/12)*178,c+Vector2.from_angle(i*TAU/12)*190,Color(1,.95,.76,.6),3)
	h.line(c+Vector2.from_angle(-PI/2+TAU*left)*150,c+Vector2.from_angle(-PI/2+TAU*left)*192,h.GOLD,5)

func next_goal():
	if saga.between() and saga.outing==null:
		for item in saga.world.props:
			if item.kind=="keep" and item.on: return {"flag":"","p":item.p+Vector3.UP*3.4,"text":"Something is waiting at the far end","hint":""}
		for item in saga.world.props:
			if item.kind=="gap" and item.way=="out": return {"flag":"","p":item.p+Vector3.UP*2,"text":"Step back into the hour","hint":""}
	for g in saga.world.goals:
		if not saga.has(g.flag): return g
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
	h.diamond(p,r,Color("d9c79c"))

func buttons(h,items,centre,gap=54):
	for j in items.size(): h.choice(centre+Vector2(0,j*gap),400,46,items[j],game.slot==j,27,360)

func shop(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("08080ea8"))
	h.band(h.MID,860,640,Color("12121bf0"),50)
	h.words("What is laid out",Vector2(640,98),44,h.PAPER,true,h.display)
	shard(h,Vector2(596,132),9)
	h.words("%d seconds"%saga.wallet,Vector2(616,139),20,h.PEARL,false)
	for i in Text.WARES.size()+2:
		var p = Vector2(640,184+i*54)
		var bright = game.slot==i
		h.hitboxes.append(Rect2(p-Vector2(370,25),Vector2(740,50)))
		if bright: h.lit(p,800,50)
		else: h.line(p+Vector2(-350,27),p+Vector2(350,27),Color("34323e"),1)
		var ink = h.GLOW if bright else h.PAPER
		if i>=Text.WARES.size():
			h.words(["The whetstone","Step away"][i-Text.WARES.size()],p+Vector2(0,7),21,ink)
			continue
		var ware = Text.WARES[i]
		h.words(ware.name,p+Vector2(-346,7),21,ink,false,null,0,186)
		h.words(ware.note,p+Vector2(-150,7),17,h.PEARL if bright else h.DIM,false,null,0,415)
		if ware.id in saga.owned: h.words("Yours",p+Vector2(312,7),19,ink)
		else:
			shard(h,p+Vector2(284,0),7)
			h.words(str(ware.cost),p+Vector2(322,7),20,ink if saga.wallet>=ware.cost or bright else Color("d97a84"))

# Every weapon can be taken apart and put back together two ways.
func smith(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("08080ea8"))
	h.band(h.MID,1120,640,Color("12121bf0"),50)
	h.words("The whetstone",Vector2(640,98),44,h.PAPER,true,h.display)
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
		h.band(p,344,96,Color("3a3630") if worn else Color("201f2b"),14)
		if bright: h.lit(p,344,94)
		var ink = h.GLOW if bright else (h.PAPER if known else h.DIM)
		h.words(form[0],p+Vector2(-150,-14),21,ink,false,null,0,180)
		h.words(form[1],p+Vector2(-150,16),15,h.PEARL if bright else h.DIM,false,null,0,300)
		if worn: h.words("In hand",p+Vector2(150-h.measure("In hand",15),-14),15,ink,false)
		elif mine: h.words("Yours",p+Vector2(150-h.measure("Yours",15),-14),15,ink,false)
		elif known:
			shard(h,p+Vector2(100,-20),6)
			h.words(str(Arsenal.FORM_COST),p+Vector2(114,-14),16,ink if saga.wallet>=Arsenal.FORM_COST or bright else Color("d97a84"),false)
	h.choice(Vector2(640,642),344,44,"Back to the slab",game.slot==8,24)

func verdict():
	if saga.level<saga.LAST: return ["The fire can go out now","The water has somewhere to go","It has been told","It broke, in the end","It is allowed to be tomorrow","Four corners again"][saga.level]
	return {"back":"It has been a whole day","keep":"One minute left","gold":"Equally far from everything"}.get(saga.chosen,"It has been a whole day")

func tally(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.MID*2),Color("08080e99"))
	h.band(Vector2(640,342),760,560,Color("12121bee"),50)
	h.words(saga.place().name,Vector2(640,130),40,h.PAPER,true,h.display)
	h.words(verdict(),Vector2(640,166),20,h.GOLD)
	var medals = saga.medals()
	var names = ["Walked","Sure-footed","In time"]
	for i in 3:
		var p = Vector2(640+(i-1)*150,236)
		h.diamond(p,19,h.NIGHT)
		h.diamond(p,15,h.GOLD if medals[i] else Color("3b3944"))
		h.words(names[i],p+Vector2(0,60),17,h.PEARL if medals[i] else h.DIM,true,null,0,140)
	var found = range(4).filter(func(i): return (saga.letters>>saga.post(saga.level,i))&1).size()
	var par = saga.place().par
	var rows = [["Seconds found",str(saga.earned)],["Letters",("%d / 4"%found)],["Falls","%d     3 or fewer to count"%saga.level_falls],
		["Time","%d:%02d     under %d:%02d to count"%[int(saga.level_time)/60,int(saga.level_time)%60,par/60,par%60]]]
	for i in rows.size():
		h.words(rows[i][0],Vector2(400,342+i*30),19,h.DIM,false)
		h.words(rows[i][1],Vector2(600,342+i*30),19,h.PEARL,false)
	var kept = saga.kept(saga.level)
	h.words(saga.Gaps.KEEPS[saga.level].name if kept else "Something is still between the minutes",Vector2(690,372),17,h.GOLD if kept else h.DIM,false)
	if saga.level==saga.LAST: h.words("Corners     %d of 4"%preload("res://game/simplex.gd").bits(saga.corners),Vector2(640,464),18,h.GOLD)
	buttons(h,game.menu_items(),Vector2(640,506))

# The front page. The landing is behind it, with the figure turning over the bell.
func cover(h):
	h.draw_texture_rect(h.menu_shade,Rect2(Vector2.ZERO,h.MID*2),false)
	var x = 342.0
	h.words("Elementa",Vector2(x,140),27,h.GOLD,true,h.display)
	for side in [-1,1]: h.line(Vector2(x+side*78,131),Vector2(x+side*190,131),Color(h.GOLD,.5),1.1)
	h.words(Text.TITLE,Vector2(x,222),76,h.PAPER,true,h.display,0,580)
	h.words("Four of them make a place. Ask when the fifth is." if not saga.exists() else "%d of 7 hours     %d / 28 letters"%[saga.read("done",0),bits(saga.read("letters",0))],Vector2(x,272),23,Color(h.PEARL,.8),true,ITALIC,0,560)
	var items = game.menu_items()
	for j in items.size(): h.choice(Vector2(x,366+j*45),400,42,items[j],game.slot==j,27,380)
	h.footing(x)

func story(h):
	h.draw_texture_rect(h.menu_shade,Rect2(Vector2.ZERO,h.MID*2),false)
	var erase = game.mode=="story_confirm"
	if game.mode=="stories":
		h.words("Choose a day",Vector2(342,262),52,h.PAPER,true,h.display,6,560)
		buttons(h,game.menu_items(),Vector2(342,340))
		return
	h.words("Start over?" if erase else Text.TITLE,Vector2(342,262),56,h.PAPER,true,h.display,6,600)
	h.words("This erases the day, its seconds and its letters." if erase else "Nobody has woken here yet" if not saga.exists() else "%d of 7 hours     %d / 28 letters"%[saga.read("done",0),bits(saga.read("letters",0))],Vector2(342,304),20,h.PEARL,true,null,0,600)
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
		"read": reading(h)
		"letters": letters(h)
		"invite": invite(h)
		"play":
			if not saga.active: return false
			if game.spirit.hurt>0: h.hurt_veil()
			play(h)
		"lost":
			if saga.outing==null:
				if not saga.active: return false
				gone(h)
				return true
			h.hurt_veil()
			play(h)
		_: return false
	if game.fading>0: h.fade()
	return true
