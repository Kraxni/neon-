extends Control
## A 1280 x 720 canvas. All emblems and menu hitboxes share these coordinates.
const Sheet = preload("res://game/score_sheet.gd")
const Atlas = preload("res://game/atlas.gd")
const Map = preload("res://game/chart.gd")
const Tongue = preload("res://game/tongue.gd")
const Keys = preload("res://game/keys.gd")
const ROMAN = preload("res://art/fonts/cormorant/Cormorant-SemiBold.woff2")
const HAND = preload("res://art/fonts/cormorant/Cormorant-Italic.woff2")
const TEXT = preload("res://art/fonts/alegreya_sans/AlegreyaSans-Medium.woff2")
const GOLD = Color("e6c48c")
const GLOW = Color("fff3d8")
const PAPER = Color("efe6d4")
const NIGHT = Color("101017")
const GLASS = Color("12121bdc")
const PEARL = Color("e9e5dc")
const DIM = Color("a3a0aa")
const MID = Vector2(640,360)
var game
var bold = FontVariation.new()
var display = FontVariation.new()
var script_ = FontVariation.new()
var hitboxes := []
# How solid whatever is being drawn now is. The story fades its panels with it.
var ink = 1.0
var shade = GradientTexture2D.new()
var menu_shade = GradientTexture2D.new()
var damage = GradientTexture2D.new()
# A band of light that thins out at both ends.
var sheen = GradientTexture2D.new()

func setup(scene):
	game=scene
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bold.base_font = TEXT
	display.base_font = ROMAN
	# The slanted one is thin, and it is read over a fight.
	script_.base_font = HAND
	script_.variation_embolden = .7
	script_.fallbacks = [TEXT]
	bold.fallbacks = [ROMAN]
	display.fallbacks = [TEXT]
	for texture in [shade,menu_shade,damage]:
		texture.gradient = Gradient.new()
		texture.width = 512
		texture.height = 288
	sheen.gradient = Gradient.new()
	sheen.width = 256
	sheen.height = 4
	sheen.gradient.colors = PackedColorArray([Color(1,1,1,0),Color(1,1,1,1),Color(1,1,1,0)])
	sheen.gradient.offsets = PackedFloat32Array([0,.5,1])
	shade.fill_from = Vector2(.5,.46)
	shade.fill_to = Vector2(1.05,1.05)
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.gradient.colors = PackedColorArray([Color("0a0a1200"),Color("0a0a1200"),Color("0a0a1273")])
	shade.gradient.offsets = PackedFloat32Array([0,.44,1])
	menu_shade.fill_to = Vector2(.76,0)
	menu_shade.gradient.colors = PackedColorArray([Color("0b0b12fa"),Color("0d0d14de"),Color("0d0d1400")])
	menu_shade.gradient.offsets = PackedFloat32Array([0,.51,1])
	damage.fill=GradientTexture2D.FILL_RADIAL
	damage.fill_from = Vector2(.5,.5)
	damage.fill_to = Vector2(1.0,.86)
	# The edges take it. The middle stays clear: that is where the next one comes from.
	damage.gradient.offsets = PackedFloat32Array([0,.50,.74,1])
	damage.gradient.colors = PackedColorArray([Color("7a080000"),Color("a8100600"),Color("8c0c0858"),Color("3c0206d8")])

func button_at(pos):
	for i in hitboxes.size():
		if hitboxes[i].has_point(pos): return i
	return -1

# What a string looks like to this player: their language, their keys.
func say(s): return Keys.fill(Tongue.of(s))

func tone(c): return c if ink>=1 else Color(c,c.a*ink)

func measure(s,px,f=null): return (f if f else bold).get_string_size(say(s),HORIZONTAL_ALIGNMENT_LEFT,-1,px).x

# "wide" shrinks a long translation until it fits its frame.
func words(s,p,px,color=PEARL,center=true,f=null,outline=0,wide=0):
	if not f: f=bold
	s = say(s)
	if wide>0:
		while px>11 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>wide: px -= 1
	var start = p
	if center: start.x -= f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
	start=start.round()
	if outline>0: draw_string_outline(f,start,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,outline,tone(Color(NIGHT,color.a)))
	draw_string(f,start,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tone(color))

func poly(p,points,color,scale_by=1.0):
	var pts = PackedVector2Array()
	for pair in points: pts.append(p+Vector2(pair[0],pair[1])*scale_by)
	draw_colored_polygon(pts,tone(color))
	# A filled shape has steps along its edge; a hair of the same colour takes them off.
	pts.append(pts[0])
	draw_polyline(pts,tone(color),hair,true)

# The same, for shapes that grew: every blunt corner is taken off, the points stay.
var hair = .7
var rounded = {}
func grown(p,points,color,scale_by=1.0):
	var key = hash(points)
	if not rounded.has(key): rounded[key] = round_off(points)
	poly(p,rounded[key],color,scale_by)

static func round_off(points):
	var now = points
	for pass_ in 2:
		var out = []
		for i in now.size():
			var a = Vector2(now[i-1][0],now[i-1][1])
			var b = Vector2(now[i][0],now[i][1])
			var c = Vector2(now[(i+1)%now.size()][0],now[(i+1)%now.size()][1])
			if absf((b-a).angle_to(c-b))>1.25: out.append([b.x,b.y])
			else:
				var q = b.lerp(a,.25)
				var r = b.lerp(c,.25)
				out.append([q.x,q.y])
				out.append([r.x,r.y])
		now = out
	return now

func line(a,b,c,w=1.4):
	draw_line(a,b,tone(c),w,true)

func circle(p,r,c):
	draw_circle(p,r,tone(c),true,-1,true)

func rim(p,r,c,w=1.3):
	draw_arc(p,r,0,TAU,64,tone(c),w,true)

func band(p,w,h,clr,tip=11):
	var x = w*.5
	var y = h*.5
	poly(p,[[-x,0],[-x+tip,-y],[x-tip,-y],[x,0],[x-tip,y],[-x+tip,y]],clr)

# What the hand is on: light lying across the line, and nothing round it.
func lit(p,w,h):
	draw_texture_rect(sheen,Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),false,tone(Color(GOLD,.24)))
	for s in [-.5,.5]: draw_texture_rect(sheen,Rect2(p+Vector2(-w*.5,s*h-.7),Vector2(w,1.4)),false,tone(Color(GOLD,.75)))

func choice(p,w,h,text,bright,px=26,wide=0):
	hitboxes.append(Rect2(p-Vector2(w,h)*.5,Vector2(w,h)))
	if bright:
		lit(p,w,h)
		var out = minf(measure(text,px,display),wide if wide>0 else 9999)*.5+20
		for s in [-1,1]: diamond(p+Vector2(s*out,0),4,GOLD)
	words(text,p+Vector2(0,px*.29),px,GLOW if bright else Color(PEARL,.72),true,display,4,wide)

func diamond(p,r,c):
	poly(p,[[0,-1],[1,0],[0,1],[-1,0]],c,r)

func star(p,r,c):
	poly(p,[[0,-1],[.22,-.25],[.74,0],[.22,.23],[0,1],[-.22,.23],[-.74,0],[-.22,-.25]],c,r)

func emblem(p,r,i,c):
	draw_set_transform(p,0,Vector2.ONE*r/20.0)
	hair = 1.1*20.0/r
	var o = Vector2.ZERO
	match i:
		0:
			grown(o,[[0,-18],[9,-8],[9,-3],[13,-6],[15,5],[11,13],[4,17],[-6,16],[-14,9],[-15,1],[-10,-8],[-8,-2],[-4,-4]],c)
			grown(o,[[1,-4],[7,5],[6,11],[1,15],[-4,13],[-7,7]],NIGHT)
		1:
			circle(Vector2(0,5),12,c)
			poly(o,[[-10.7,0],[0,-18],[10.7,0]],c)
			draw_arc(Vector2(0,5),7,.36,1.98,12,tone(NIGHT),2.6,true)
		2:
			grown(o,[[-12,10],[-13,3],[-10,-6],[-4,-11],[16,-16],[13,2],[9,10],[2,13],[-6,13],[9,-9]],c)
			line(Vector2(-14,16),Vector2(1,-3),c,2.7)
		3:
			for k in 2:
				var end = Vector2(5+6*k,-10+9*k)
				draw_arc(end,5,-PI,PI/2,22,tone(c),3.3,true)
				line(Vector2(-15+k*3,end.y+5),end+Vector2(0,5),c,3.4)
			draw_arc(Vector2(0,13),4,-PI/2,PI,20,tone(c),3.1,true)
			line(Vector2(-9,9),Vector2(0,9),c,3)
	draw_set_transform(Vector2.ZERO)
	hair = .7

func logo(p):
	for side in [-1,1]:
		for k in 3:
			var a = 58-k*14
			var offset_y = k*9
			poly(p,[[side*20,offset_y-6],[side*(a+39),offset_y-21],[side*(a+22),offset_y-7],[side*26,offset_y+1]],GOLD)
		line(p+Vector2(side*96,-7),p+Vector2(side*179,-7),GOLD,1)
		diamond(p+Vector2(side*182,-7),3,GOLD)
		star(p+Vector2(side*120,-23),4,PAPER)
		star(p+Vector2(side*54,-37),7,GOLD)
	for i in 24:
		var d = Vector2.UP.rotated(i*TAU/24)
		line(p+d*29,p+d*(36 if i%2==0 else 32),GOLD)
	circle(p,27,NIGHT)
	rim(p,26,GOLD,2)
	rim(p,22,GOLD,1)
	star(p,39,GOLD)
	diamond(p,10,PAPER)
	diamond(p,6,NIGHT)
	words("Elementa",p+Vector2(0,135),92,Color("1b1822"),true,display,10)
	words("Elementa",p+Vector2(0,130),92,GOLD,true,display)
	words("Elementa",p+Vector2(0,128),92,PAPER,true,display)
	var y = p.y+161
	words(" ".join(Array(say("THE BELLWAKE ISLES").split(""))),Vector2(p.x,y+6),16,GOLD,true,null,0,276)
	for side in [-1,1]:
		line(Vector2(p.x+side*143,y),Vector2(p.x+side*228,y),GOLD,1)
		star(Vector2(p.x+side*230,y),6,GOLD)

func menu():
	# What used to be the whole game keeps its own front page inside the new one.
	var first = game.mode=="bonus"
	var x = 342 if first else 640
	var y = 402 if first else 446
	if first:
		draw_texture_rect(menu_shade,Rect2(Vector2.ZERO,MID*2),false)
		logo(Vector2(x,151))
		words("Where it all began: five islands, and four elements to wake.",Vector2(x,348),17,PEARL,true,null,0,560)
	else:
		draw_rect(Rect2(Vector2.ZERO,MID*2),Color("0a0a11cc"))
		y = 286
		var caption = ""
		var context = "The Bellwake Isles"
		match game.mode:
			"pause":
				caption = "Paused"
				context = game.saga.place().name if game.saga.active else Map.PLACES[game.stage]
				if game.saga.active: y = 300
			"lost":
				caption = "Faded into mist"
				context = "The last lantern is still lit." if game.saga.active else "Your sunseeds and restored chimes are safe."
				y = 383
			"confirm":
				caption = "Start over?"
				context = "This will replace your saved journey."
				y = 380
			"help":
				caption = "Controls"
				context = "Swing again just as a stroke ends to land it On the dot."
				y = 586
				# Asked from the front page, the answer is the story's.
				var tale = game.saga.active or game.previous=="title"
				var keys = ["{W}{A}{S}{D}  /  Arrows","Right drag  /  {Q} {E}","Wheel  /  {C}","{Space}  /  {Shift}","Hold click  /  {J}","1 – 4  /  Tab","{F}  /  {R}","{M}  /  F11"]
				if game.pad: keys = ["Left stick","Right stick","Press right stick","A  /  B","Hold RT","LB  /  RB","Y  /  Left stick press","Menu"]
				var lines = ["Move","Turn the camera","Zoom  /  Reset camera","Jump  /  Dodge roll","Chain 3 casts / Counter","Switch elements","Use, read  /  Nova","Mute  /  Full screen"]
				if game.pad:
					lines[2]="Reset camera"
					lines[7]="Pause"
				if tale and not game.pad and game.free_look:
					keys[1] = "Mouse  /  {Q} {E}"
					keys[4] = "Right click  /  {J}"
				keys.append("D-pad up  /  LT" if game.pad else "{L}  /  {K}  /  {Ctrl}")
				lines.append("Charge  /  Sprint" if game.pad else "Charge  /  Sprint  /  Walk")
				keys.append("X  /  Hold X" if game.pad else "Left click  /  Hold, {G}" if tale else "{H}  /  Right click")
				lines.append("Weapon  /  Weapon’s own art" if tale else "Bellblade")
				keys.append("D-pad down" if game.pad else "{T}  /  Middle click")
				lines.append("Lock   /   Flick stick to switch" if game.pad else "Lock   /   {X} to switch")
				if tale and not game.saga.company.friends().is_empty():
					keys.append("D-pad left" if game.pad else "{Z}")
					lines.append("Ring for another of you")
				y += 26*(keys.size()-11)
				band(Vector2(x,402+13*(keys.size()-11)),680,326+26*(keys.size()-11),GLASS,24)
				for i in keys.size():
					words(keys[i],Vector2(350,280+i*26),19,GOLD,false,null,0,330)
					words(lines[i],Vector2(697,280+i*26),19,PEARL,false,null,0,245)
		# A long list wants the room more than its heading does.
		var up = 52.0 if game.mode=="pause" and game.menu_items().size()>8 else 0.0
		for side in [-1,1]: line(Vector2(x+side*14,122-up),Vector2(x+side*120,122-up),Color(GOLD,.6),1.2)
		diamond(Vector2(x,122-up),6,GOLD)
		words(caption,Vector2(x,192-up*1.1),56 if up==0 else 50,PAPER,true,display,6,760)
		words(context,Vector2(x,235-up*1.24),21,PEARL,true,bold,5)
	var choices = game.menu_items()
	var pitch = 50 if first or choices.size()>6 else 58
	if choices.size()>7:
		pitch = 48
		y = 290
	# A long list closes up instead of running off the page.
	var slim = choices.size()>8
	if slim:
		pitch = 39 if choices.size()<11 else 36
		y = 282 if choices.size()<11 else 278
	if game.mode=="pause" and slim:
		pitch = 36
		y = 216
	var gap = 0.0
	for j in choices.size():
		# What you have, how it plays, and the ways out.
		if game.mode=="pause" and slim and choices[j] in ["Controls","Return to lantern","Start again"]: gap += 11
		var p = Vector2(x,y+j*pitch+gap)
		var bright = game.slot==j
		var tall = pitch-1 if slim else 49
		choice(p,360,tall,choices[j],bright,26 if not slim else 22,300)
	if game.mode in ["bonus","pause"]: footing(x,694 if choices.size()>8 else 668)

func footing(x,y=668):
	var footer = "D-pad    Select      /      A    Confirm" if game.pad else "Arrows    Select      /      Enter    Confirm      /      {M}    "+("Unmute" if game.sound.muted else "Mute")
	words(footer,Vector2(x,y),16,DIM,true,bold,3)

# What is left of you is counted in flames.
func heart(p,full):
	var c = Color("f08a3c") if full else Color("3a3742")
	grown(p,[[0,-15],[5,-8],[9,-1],[9,6],[5,11],[0,13],[-5,11],[-9,6],[-9,0],[-5,-5],[-2,-9]],NIGHT,1.12)
	grown(p,[[0,-13],[4,-7],[7,-1],[7,5],[4,9],[0,11],[-4,9],[-7,5],[-7,0],[-4,-5],[-1,-9]],c)
	if full: grown(p,[[0,-4],[3,1],[4,5],[2,8],[0,9],[-2,8],[-4,5],[-2,1]],Color("ffe6b4"))

func stats():
	var width = 30*game.max_hearts()+42
	band(Vector2(19+width*.5,47),width,48,GLASS,15)
	for i in game.max_hearts(): heart(Vector2(54+30*i,47),i<game.health)
	band(Vector2(85,88),119,33,GLASS)
	rim(Vector2(51,88),10,GOLD,1.6)
	diamond(Vector2(51,88),7,GOLD)
	words("%d / 20"%game.seed_count(),Vector2(98,94),17,PAPER)
	if game.archive.inside:
		band(Vector2(1085,57),348,71,GLASS,22)
		words("Drowned Archive",Vector2(1085,51),21,GOLD,true,display)
		words(game.archive.task(),Vector2(1085,77),18,PEARL)
		if game.save_failed: words("Save unavailable",Vector2(992,121),16,PAPER,true,bold,4)
		elif game.last_save>0: words("Saved",Vector2(992,121),16,PAPER,true,bold,4)
		return
	if game.garden.inside:
		band(Vector2(1085,57),348,71,GLASS,22)
		words("Pip the Lamplighter",Vector2(1085,51),20,GOLD,true,display)
		words("Ask Pip for a clue in the center",Vector2(1085,77),17,PEARL)
		return
	if game.hollow.inside:
		var area = ["Brin’s Forge","The Breathing Rock","Sunrise Aerie"][game.hollow.W.destination(game.player.position)]
		band(Vector2(1085,57),348,71,GLASS,22)
		words("Cinderhollow",Vector2(1085,51),21,GOLD,true,display)
		words(area,Vector2(1085,77),18,PEARL)
		if game.save_failed: words("Save unavailable",Vector2(1085,129),16,PAPER,true,bold,4)
		elif game.last_save>0: words("Saved",Vector2(1085,129),16,PAPER,true,bold,4)
		return
	var place = Map.PLACES[game.stage]
	band(Vector2(1085,57),348,71,GLASS,22)
	words(place,Vector2(1085,51),21,GOLD,true,display,0,320)
	var task = ""
	if game.chapter<game.opened:
		if game.opened<5: task = "Cross to "+Map.PLACES[game.opened]
		elif game.seed_count()<20: task = "Find the remaining sunseeds"
		elif game.gifts!=14: task = "Trace the constellations"
		elif game.garden.tier<4: task = "Restore Pip’s garden"
		elif game.hollow.progress<5: task = "Explore Cinderhollow"
		elif not game.hollow.opal: task = "Find the dusk opal"
		elif not game.archive.board.pearl: task = "Dive into the east bath"
		else: task = "All secrets found"
	elif game.chapter==4:
		task = "Play the final melody" if game.quiet else "Free the last note"
	elif game.target!=null:
		task = Map.VERSES[game.chapter][game.verse]
	elif game.guarding: task = "Defeat the sentry"
	else: task = "Clear the husks   •   %d left"%game.battle.enemies.size()
	words(task,Vector2(1085,77),18,PEARL,true,null,0,330)
	if game.chapter<4 and game.opened==game.chapter:
		var total = Map.SCORES[game.chapter].size()
		for i in total:
			var p = Vector2(1085+(i-(total-1)*.5)*21,94)
			diamond(p,9,NIGHT)
			diamond(p,6,GOLD if game.verse>i else Color("626178"))
	if game.save_failed: words("Save unavailable",Vector2(1085,129),16,PAPER,true,bold,4)
	elif game.last_save>0: words("Saved",Vector2(1085,129),16,PAPER,true,bold,4)

func wheel():
	var center = Vector2(640,651)
	band(center,364,56,GLASS,27)
	for k in 4:
		var p = center+Vector2((k-1.5)*79,0)
		var active = game.element==k
		var unlocked = k<=game.chapter
		var color = Color(Map.COLORS[k])
		var r = 36 if active else 26
		if active:
			p.y -= 5
			circle(p,r+5,NIGHT)
			rim(p,r+3,GOLD,2.6)
		circle(p,r,NIGHT)
		rim(p,r-2,color if unlocked else Color("56576e"),2)
		if unlocked:
			emblem(p,r*.79,k,color)
		else:
			rim(p-Vector2(0,4),5,Color("9992a5"),2)
			draw_rect(Rect2(p-Vector2(7,2),Vector2(14,10)),Color("9992a5"))
		if not game.pad:
			circle(p+Vector2(-r*.75,r*.68),11,GOLD if active else NIGHT)
			words(str(k+1),p+Vector2(-r*.75,r*.68+5),14,NIGHT if active else DIM)
		if active:
			draw_arc(p,r+3,-PI*.5,TAU*(1-clampf(game.recovery/game.recovery_length,0,.9999))-PI*.5,64,PEARL,2.6,true)
	words(Map.ELEMENTS[game.element],center+Vector2(0,53),18,PEARL,true,bold,5)
	var use = "Use" if game.saga.active else "Chime"
	words("X   Blade   /   RT   Cast   /   Y   "+use if game.pad else ("Click   Strike   /   Right click   Cast   /   {F}   " if game.own_mouse() else "Click   Cast   /   {H}   Blade   /   {F}   ")+use,Vector2(37,686),17,PEARL,false,bold,5)
	if game.saga.active: words("Menu   Pause" if game.pad else "Esc   Pause",Vector2(1200,686),17,PEARL,true,bold,5)
	else: words("View   Map   /   Right   Mastery" if game.pad else "{V}   Map    /    {P}   Mastery    /    Esc   Pause",Vector2(1068,686),17,PEARL,true,bold,5)

func mark(point,el,danger=false):
	var cam = game.camera
	var screen = cam.unproject_position(point)
	var behind = cam.is_position_behind(point)
	var v = screen-MID
	if behind:
		v *= -1
		v.y = abs(v.y)
	var edge = behind or abs(v.x)>588 or abs(v.y)>232
	if edge:
		if v.length_squared()<.01: v = Vector2.DOWN
		screen = MID+v/maxf(abs(v.x)/588,abs(v.y)/232)
	var color = Color(Map.COLORS[el]) if el>=0 else GOLD
	if danger: color = Color('ff7366')
	var p = screen+Vector2(0,4*sin(game.elapsed*3))
	var dir = v.normalized() if edge else Vector2.DOWN
	var arrow = p+dir*26
	draw_colored_polygon(PackedVector2Array([arrow+dir*7,arrow+dir.orthogonal()*7,arrow-dir.orthogonal()*7]),color)
	circle(p,22,NIGHT)
	rim(p,20,color,2)
	if danger: words("!",p+Vector2(0,8),24,PAPER)
	elif el>=0: emblem(p,16,el,color)
	else: star(p,14,color)

func objective():
	if game.archive.inside or game.archive.at_pool():
		game.archive.draw(self)
		return
	if game.stage==1 and game.quiet and game.opened>1 and not game.archive.board.visited:
		mark(game.archive.T.POOL+Vector3.UP*2.,1)
	if game.hollow.inside or game.hollow.nearby==0 or (game.hollow.unlock_time>0 and game.player.position.x< -6):
		game.hollow.draw(self)
		return
	if game.stage==0 and game.opened>0 and game.hollow.progress==0 and game.player.position.x< -4:
		mark(game.hollow.W.DOCK+Vector3.UP*2.64,0)
	if game.garden.inside:
		game.garden.draw(self)
		return
	var key = "Y" if game.pad else "F"
	if game.loom.id>0:
		band(Vector2(640,539),286,42,GLASS)
		words(key+"    Trace the stars",Vector2(640,546),20,GOLD)
		return
	var boss = game.chapter==4
	if game.stage==0 and game.opened>0 and game.player.position.x>5 and game.garden.tier<=game.chapter and game.garden.tier<4:
		mark(Map.HAVEN+Vector3.UP*2,game.garden.tier)
	if game.opened>game.chapter:
		if game.opened<5:
			mark(Map.landing(game.opened)+Vector3.UP*1.8,-1)
		return
	if boss and game.quiet:
		band(Vector2(640,67),299,58,GLASS,21)
		for i in game.melody.size():
			var p = Vector2(640+46*(i-2),67)
			var e = game.melody[i]
			circle(p,20,NIGHT)
			if i==game.played: rim(p,21,GOLD,2)
			emblem(p,17,e,Color(Map.COLORS[e]) if i>=game.played else Color("676676"))
		mark(Map.CENTERS[4]+Vector3(0,2.5,-8),game.needed())
	elif game.target!=null:
		mark(game.target.pos+Vector3.UP*3.4,game.needed())
	elif not boss and not game.guarding and game.battle.aim==null and not game.battle.enemies.is_empty():
		mark(game.battle.enemies[0].position+Vector3.UP*3.2,-1)
	if game.close_enough() and (not boss or game.quiet):
		var name_el = Map.ELEMENTS[game.needed()]
		var correct = game.element==game.needed()
		var msg = key+"    Play "+name_el if correct else ("Switch to "+name_el if game.pad else str(game.needed()+1)+"    Switch to "+name_el)
		band(Vector2(640,539),286,42,GLASS)
		words(msg,Vector2(640,546),20,Color(Map.COLORS[game.needed()]))

func cadence():
	var b = game.battle
	var meter = Vector2(949,619)
	var fraction = b.charge_time/b.WINDUP if b.charging or b.heavy_ready else 1-b.heavy_rest/b.HEAVY_REST
	var tint_heavy = Color(Map.COLORS[game.element]) if b.heavy_rest<=0 else DIM
	band(meter,172,38,GLASS)
	var prompt = "Release" if b.charge_time>=b.WINDUP else ("Up" if game.pad else "L")+"   Charge"
	words(prompt,meter+Vector2(0,4),17,GOLD if fraction>=1 else PEARL)
	if fraction>0: line(meter+Vector2(-66,12),meter+Vector2(-66+132*fraction,12),tint_heavy,3)
	var p = Vector2(640,492) if b.counter>0 else Vector2(343,618)
	if b.counter>0:
		band(p,254,43,GLASS,18)
		words("Perfect   /   %s  Counter"%("RT" if game.pad else "J"),p+Vector2(0,4),18,GOLD)
		line(p+Vector2(-97,13),p+Vector2(-97+194*b.counter/.95,13),GOLD,3)
	elif b.combo>0 and not b.enemies.is_empty():
		var tint = Color(Map.COLORS[b.last_element])
		band(p,116,32,GLASS,15)
		for i in 3:
			var point = p+Vector2((i-1)*28,0)
			diamond(point,8,DIM if i>=b.combo else GOLD)
			diamond(point,6,NIGHT if i>=b.combo else tint)
		if b.combo==3: star(p+Vector2(28,0),11,PAPER)

func combat():
	var tale = game.saga.active
	if not tale: cadence()
	if game.options.aid: outline_danger()
	for enemy in game.battle.enemies:
		var p = enemy.position+Vector3.UP*([2.11,2.55,4.4,4.21,2.28,3.11][enemy.kind])
		var is_boss = enemy.guardian!=null
		var weak = Color(Map.COLORS[enemy.weak])
		if is_boss:
			if game.camera.is_position_behind(enemy.position) or not game.camera.is_position_in_frustum(enemy.position+Vector3.UP):
				mark(enemy.position+Vector3.UP*1.22,enemy.weak,enemy.state in ["tell","charge"])
			var actor = enemy.guardian
			var fade = 1.0-smoothstep(1.08,1.7,actor.intro)
			var width = 458+36.0*sin(PI*fade)
			if game.saga.active:
				# Slim, so that it never stands in front of whoever it belongs to.
				band(Vector2(640,42),width+3,65,Color("6e6048"),22)
				band(Vector2(640,42),width,62,GLASS,22)
				words(actor.name_tag,Vector2(640,38),20,PAPER,true,display)
				emblem(Vector2(442,32),11,enemy.weak,weak)
				words("Use "+Map.ELEMENTS[enemy.weak],Vector2(458,37),14,weak,false)
			else:
				band(Vector2(640,60),width+3,95,Color("6e6048"),28)
				band(Vector2(640,60),width,92,GLASS,28)
				words(actor.name_tag,Vector2(640,46),22,PAPER,true,display)
				emblem(Vector2(514,89),12,enemy.weak,weak)
				words("Use "+Map.ELEMENTS[enemy.weak],Vector2(532,94),16,weak,false)
			for beat in actor.phase_count:
				var q = Vector2(842-(actor.phase_count-1-beat)*21,32) if game.saga.active else Vector2(708+beat*23,88)
				diamond(q,8,Color("4c4a56") if beat!=enemy.phase else GOLD)
				diamond(q,5,GOLD if beat<=enemy.phase else NIGHT)
			var hint = ""
			if actor.opening>0: hint = "Guard broken"
			elif actor.show_call>0: hint = actor.caption
			elif actor.shift>0 and enemy.kind==2: hint = "Jump the pulse"
			var low = 92 if game.saga.active else 128
			if actor.scored:
				Sheet.paint(self,enemy,99)
				low = 143
				if actor.watching: hint = "Beat its company first"
				elif actor.open_now(): hint = "Out of breath. Hit it now!"
			if hint!="":
				band(Vector2(640,low),measure(hint,18)+62,34,NIGHT,15)
				words(hint,Vector2(640,low+6),18,GOLD)
		elif game.camera.is_position_behind(p) or not game.camera.is_position_in_frustum(p):
			var danger = enemy.state in ["tell","charge"]
			if enemy==game.battle.aim or danger: mark(p,enemy.weak,danger)
			continue
		var xy = Vector2(640,55 if game.saga.active else 61) if is_boss else game.camera.unproject_position(p)
		var length = 334 if is_boss else 54 if tale else 65
		var facing = enemy==game.battle.aim or enemy==game.battle.locked
		# Nobody unhurt, idle and out of reach needs a bar.
		if tale and game.options.quiet and not is_boss and not facing and enemy.hp>=enemy.maximum and enemy.state!="tell" and enemy.mark<0:
			if enemy.guarded(): ward(xy)
			continue
		var a = xy-Vector2(length*.5,0)
		draw_rect(Rect2(a-Vector2(3,6),Vector2(length+6,12)),NIGHT)
		draw_rect(Rect2(a-Vector2(0,3),Vector2(length*float(enemy.hp)/enemy.maximum,6)),Color("ff596b"))
		if is_boss:
			var phases = enemy.guardian.phase_count
			for j in range(1,phases):
				draw_rect(Rect2(a+Vector2(j*length/float(phases)-1.5,-4),Vector2(3,8)),NIGHT)
		if enemy.state=="tell":
			var progress = clampf(1-enemy.timer/enemy.windup,0,1)
			var start = a+Vector2(0,8)
			draw_rect(Rect2(start,Vector2(length,5)),NIGHT)
			draw_rect(Rect2(start,Vector2(length*progress,5)),GOLD if progress<.75 else PEARL)
			words("!",xy+Vector2(length*.5+16,7),24,PAPER,true,bold,5)
		if enemy==game.battle.locked:
			var body_point = enemy.position+Vector3.UP*enemy.body.position.y
			if game.camera.is_position_in_frustum(body_point):
				var center = game.camera.unproject_position(body_point)
				var r = 18.0+14.0*smoothstep(.0,.28,game.battle.reticle)
				for corner in 4:
					var v = Vector2.RIGHT.rotated(PI*.5*corner+PI*.25)
					var side_line = v.orthogonal()*5.2
					var from = center+v*r
					var end = center+v*(r+5.2)
					for dir in [-1,1]:
						line(from+side_line*dir,end,NIGHT,4.6)
						line(from+side_line*dir,end,GOLD,2.4)
			for side in [-1,1]:
				var hook = xy+Vector2(side*(length*.5+6),0)
				line(hook+Vector2(-side*7,-10),hook,GOLD,3)
				line(hook+Vector2(-side*7,10),hook,GOLD,3)
		if enemy.guarded():
			var center = xy-Vector2(0,20)
			if tale and game.options.quiet: ward(center)
			else:
				band(center,78,24,NIGHT,10)
				words("Guard",center+Vector2(0,5),15,GOLD)
		if enemy.stagger>0: star(xy+Vector2(0,18),10,GOLD)
		if enemy.chord and game.chapter>=2:
			var pair = xy+Vector2(length*.5+33,-17)
			band(pair,55,21,NIGHT,8)
			var slot = -1
			for el in 4:
				if enemy.chord&(1<<el):
					diamond(pair+Vector2(slot*13,0),6,Color(Map.COLORS[el]))
					slot += 1
			star(pair+Vector2(13,0),7,PAPER)
			line(pair+Vector2(-18,10),pair+Vector2(-18+36*enemy.chord_time/2.45,10),GOLD,2)
		if is_boss: continue
		if enemy.mark>=0 and not enemy.chord:
			var end=xy+Vector2(length*.5+12,0)
			circle(end,8,NIGHT)
			diamond(end,6,Color(Map.COLORS[enemy.mark]))
		if enemy==game.battle.aim and not enemy.guarded():
			diamond(xy-Vector2(0,18),7,GOLD)
		if game.chapter>=1 and (facing or not tale or not game.options.quiet):
			var icon = a-Vector2(15,0)
			circle(icon,13,NIGHT)
			emblem(icon,11,enemy.weak,weak)
	var taken = []
	# The prompt over a dazed foe matters more than any number.
	var ripe = game.battle.brawl.ripe() if game.saga.active else null
	if ripe:
		var over = ripe.position+Vector3.UP*(ripe.body.position.y+1.1)
		if not game.camera.is_position_behind(over):
			var q = game.camera.unproject_position(over)-Vector2(0,52)
			taken.append({"x":q.x,"y":q.y,"wide":68.0,"word":""})
	for i in range(game.battle.numbers.size()-1,-1,-1): bruise(game.battle.numbers[i],taken)

# A small shield: somebody is behind something.
func ward(p):
	poly(p,[[0,-11],[9,-7],[8,3],[0,11],[-8,3],[-9,-7]],NIGHT,1.25)
	poly(p,[[0,-11],[9,-7],[8,3],[0,11],[-8,3],[-9,-7]],GOLD)
	poly(p,[[0,-7],[0,7],[-5,1],[-6,-4]],Color("b98240"))

# How large a number or a word off a blow is.
func print_size(number,figure):
	if game.saga.active: return (31 if number.strong else 23) if figure else (25 if number.strong else 21)
	return (30 if number.strong else 22) if figure else (25 if number.strong else 21)

# Where a number or a word off a blow may stand. The newest keeps its place and the
# older ones move up. Nothing is printed over anything else, no word is said twice
# in one spot and two words are plenty: whatever has no room is dropped for good.
func berth(number,taken):
	if number.has("lost") or game.camera.is_position_behind(number.pos): return null
	var spot = game.camera.unproject_position(number.pos)
	# A tall champion must not print its bruises over its own name.
	if game.saga.boss and spot.x>400 and spot.x<880: spot.y = maxf(spot.y,190)
	# The top right corner belongs to the count of blows.
	if game.saga.active and spot.y<175: spot.x = minf(spot.x,1050)
	var figure = number.text.left(1).is_valid_int()
	var px = print_size(number,figure)
	var wide = measure(number.text,px)*.5
	if not figure:
		var words = taken.filter(func(r): return r.word!="")
		if words.size()>=(2 if number.strong else 1) or words.any(func(r): return r.word==number.text and absf(r.x-spot.x)<280): number.lost = true
	var free = false
	for k in 5:
		# (A lambda keeps the value it was born with, so it is made afresh for each row.)
		var hit = taken.filter(func(r): return absf(r.x-spot.x)<r.wide+wide+6 and absf(r.y-spot.y)<29)
		free = hit.is_empty()
		if free: break
		spot.y = hit.map(func(r): return r.y).min()-30
	if number.has("lost") or not free:
		number.lost = true
		return null
	taken.append({"x":spot.x,"y":spot.y,"wide":wide,"word":"" if figure else number.text})
	return spot

# It lands large, settles, and thins out as it goes.
func bruise(number,taken):
	if not number.has("whole") or number.life>number.whole: number.whole = maxf(number.life,.3)
	var spot = berth(number,taken)
	if spot==null: return
	var figure = number.text.left(1).is_valid_int()
	var px = print_size(number,figure)
	var age = number.whole-number.life
	var pop = 1.0+.5*pow(maxf(0,1-age/.13),2) if number.strong else 1.0+.3*maxf(0,1-age/.09)
	var fade = clampf(number.life/(.14 if game.saga.active else .22),0,1)
	var tint = GOLD if number.strong else PEARL
	if figure and number.has("school") and number.strong: tint = Color(Map.COLORS[number.school]).lerp(PAPER,.55)
	elif not figure and number.strong: tint = Color("fff6dc")
	var face = bold
	var rim = 9 if number.strong else 7
	if game.saga.active:
		# Said once, under its breath.
		face = display if figure else script_
		rim = 5
		if not figure: tint = PAPER
	var x = -measure(number.text,px,face)*.5
	draw_set_transform(spot,0,Vector2.ONE*pop)
	draw_string_outline(face,Vector2(x,0),say(number.text),HORIZONTAL_ALIGNMENT_LEFT,-1,px,rim,Color(NIGHT,.8*fade))
	draw_string(face,Vector2(x,0),say(number.text),HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(tint,tint.a*fade))
	draw_set_transform(Vector2.ZERO)

func _draw():
	hitboxes.clear()
	draw_texture_rect(shade,Rect2(Vector2.ZERO,MID*2),false)
	if game.saga.page.draw(self): return
	if game.mode=="won":
		finale()
		return
	if game.mode=="mastery":
		game.mastery.draw(self,game)
		return
	if game.mode=="atlas":
		Atlas.draw(self,game)
		return
	if game.mode=="settings":
		settings()
		return
	if game.mode=="keys":
		key_sheet()
		return
	if game.mode=="guide":
		guide()
		return
	if game.mode=="loom":
		game.loom.paint(self)
		return
	if game.mode!="play":
		menu()
		return
	if game.spirit.hurt>0: hurt_veil()
	combat()
	objective()
	stats()
	constellations()
	surge_meter()
	wheel()
	if game.message_time>0: toast()
	if game.fading>0: fade()

func toast():
	var lift = 26 if game.saga.active else 0 # Clears the marker above the element wheel.
	var w = measure(game.message,19)+72
	var x = 640.0
	# In a champion's ring the hero stands low and the champion high, so news
	# keeps to the side.
	if game.saga.active and is_instance_valid(game.saga.boss) and game.mode=="play":
		x = 48+w*.5
		lift = 389
		if game.saga.scored(): lift -= 44
	band(Vector2(x,579-lift),w,36,GLASS,16)
	words(game.message,Vector2(x,586-lift),19,PAPER)

func hurt_veil():
	draw_texture_rect(damage,Rect2(Vector2.ZERO,MID*2),false,Color(1,1,1,minf(1,game.spirit.hurt*3.6)))

func fade():
	draw_rect(Rect2(Vector2.ZERO,MID*2),Color(NIGHT,game.fading*1.85))
	# Only a slow machine is ever in the dark for long enough to see a hand go round.
	var wait = smoothstep(.7,1.3,game.rehearsal.since) if game.rehearsal.busy() else 0.0
	if wait<=0: return
	var c = Vector2(640,360)
	var a = game.rehearsal.since*TAU*.5
	draw_arc(c,17,0,TAU,48,Color(GOLD,.35*wait),1.5,true)
	draw_line(c,c+Vector2(sin(a),-cos(a))*12,Color(GOLD,.9*wait),2,true)

func settings():
	draw_rect(Rect2(Vector2.ZERO,MID*2),Color("08080ec2"))
	band(MID,968,638,Color("12121be8"),62)
	for side in [-1,1]:
		var d = Vector2(side,0)
		var q = Vector2(640,92)
		line(q+d*144,q+d*366,Color("866d58"),1.5)
		star(q+d*369,6,GOLD)
	words("Settings",Vector2(640,107),42,PAPER,true,display)
	var o = game.options
	var choices = game.menu_items()
	var accent = Color("c9bfa4")
	var last = choices.size()-1
	var tabs = []
	for j in choices.size():
		var bright = game.slot==j
		var p = Vector2(640,218+j*52) if j<last else Vector2(640,566)
		var w = 248 if j==last else 712
		hitboxes.append(Rect2(p-Vector2(w*.5,24),Vector2(w,48)))
		if bright:
			lit(p,w+40,46)
		elif j<last: line(p+Vector2(-330,26),p+Vector2(330,26),Color("34323e"),1)
		var label = choices[j].split("   /   ")
		if j==last:
			words("Back",p+Vector2(0,7),21,GLOW if bright else PAPER)
			continue
		var id = o.rows()[j]
		var color = GLOW if bright else PEARL
		if bright: diamond(p-Vector2(314,0),5,GOLD)
		words(label[0],p+Vector2(-292,7),20,color,false,null,0,300)
		if label.size()<2:
			for k in 3: diamond(p+Vector2(196+k*20,0),4,GOLD if bright else accent)
			continue
		if id in o.MIXES:
			var level = o.volume(id)
			for k in 4:
				var q = p+Vector2(30+k*25,0)
				band(q,24,9,(GLOW if bright else accent) if k<level else Color("55525c88"),4)
		words(label[1],p+Vector2(216,7),20,GLOW if bright else accent,true,null,0,164)
		if bright:
			for side in [-1,1]:
				var tip = p+Vector2(216+side*91,0)
				line(tip+Vector2(-side*6,-6),tip,GOLD,2)
				line(tip,tip+Vector2(-side*6,6),GOLD,2)
	for i in o.SHEETS.size():
		var p = Vector2(640+(i-2)*152,154)
		var open = o.sheet==i
		hitboxes.append(Rect2(p-Vector2(72,20),Vector2(144,40)))
		if open: lit(p,164,36)
		words(o.SHEETS[i][0],p+Vector2(0,6),18,GLOW if open else PEARL,true,null,0,122)
	var hint = "Settings could not be saved." if game.save_failed else o.HINTS[o.rows()[game.slot]] if game.slot<last else "Settings are saved as you change them."
	words(hint,Vector2(640,617),18,GOLD,true,null,0,850)
	words("D-pad to adjust     /     LB / RB to change page     /     B to return" if game.pad else "Arrows to adjust     /     {Q} / {E} to change page     /     Esc to return",Vector2(640,645),16,DIM,true,null,0,850)

# Every action beside its key, in two columns.
func key_sheet():
	var o = game.options
	draw_rect(Rect2(Vector2.ZERO,MID*2),Color("08080ec2"))
	band(MID,1080,660,Color("12121be8"),62)
	words("Keys",Vector2(640,92),40,PAPER,true,display)
	var choices = game.menu_items()
	for j in choices.size():
		var bright = game.slot==j
		var p = Vector2(378+524*floori(j/13.0),144+(j%13)*36.5)
		hitboxes.append(Rect2(p-Vector2(250,18),Vector2(500,36)))
		if bright: lit(p,540,36)
		else: line(p+Vector2(-236,18),p+Vector2(236,18),Color("34323e"),1)
		words(choices[j],p+Vector2(-230,7),19,GLOW if bright else PEARL,false,null,0,300)
		if j>=Keys.ACTIONS.size(): continue
		var asked = o.waiting==j
		band(p+Vector2(168,0),124,30,Color("2a2836"),9)
		words("..." if asked else Keys.label(Keys.ACTIONS[j][1]),p+Vector2(168,7),18,GOLD if asked or bright else PAPER,true,null,0,112)
	if o.waiting>=0:
		lit(Vector2(640,633),760,44)
		words("Press a new key     /     Esc to keep the old one",Vector2(640,640),19,GLOW,true,null,0,620)
	else: words("Pick an action, then press its new key.",Vector2(640,640),18,GOLD)

# The colour aid: whatever is about to hurt gets a shape of its own, black and
# white, so nothing depends on telling red from green.
func outline_danger():
	var cam = game.camera
	for shot in game.battle.shots:
		var at = shot.node.global_position
		if not shot.enemy or cam.is_position_behind(at) or not cam.is_position_in_frustum(at): continue
		var q = cam.unproject_position(at)
		rim(q,17,NIGHT,7)
		rim(q,17,PAPER,3)
	for foe in game.battle.enemies:
		if foe.hp<=0 or not foe.state in ["tell","charge","leap"]: continue
		var p = foe.position+Vector3.UP*(foe.body.position.y+1.5)
		if cam.is_position_behind(p) or not cam.is_position_in_frustum(p): continue
		var q = cam.unproject_position(p)-Vector2(0,34)
		poly(q,[[0,-20],[21,16],[-21,16]],NIGHT)
		poly(q,[[0,-14],[15,12],[-15,12]],PAPER)
		words("!",q+Vector2(0,10),20,NIGHT)

func guide():
	var decks = [
		["The journey","Tune the marked shrines and clear the husks to lower each gate."],
		["Weakness","The icon by a health bar shows which element deals double damage."],
		["Reactions","Hit one foe with two different elements within 2.6 seconds."],
		["Full chord","Add a third element within 2.45 seconds to gain Nova and recharge {L}."],
		["Steam","Fire + Water slows groups. Water + Nature restores one heart."],
		["Gales","Wind + Water clears shots. Wind + Nature roots smaller foes."],
		["Wildfire","Add Fire to Nature or Wind for an explosion."],
		["Nova","Hits fill the star. Release it to clear shots and blast nearby foes."],
		["Sunseeds","Jump for high seeds. Each five adds a heart."],
		["Observatories","Seek blue glass paths off the main trail for permanent powers."],
		["Weapon","Swing again just as a stroke ends to land it On the dot. Dash to thrust, jump to plunge."],
		["Parry","A white glint means a blow is coming. Swing then to parry, or roll through it."]]
	draw_rect(Rect2(Vector2.ZERO,MID*2),Color("0e0e16e8"))
	words("Field notes",Vector2(640,117),42,PAPER,true,display)
	for j in decks.size():
		var y=164+36*j
		words(decks[j][0],Vector2(174,y),19,GOLD,false,null,0,190)
		words(decks[j][1],Vector2(377,y),18,PEARL,false,null,0,790)
	var pos=Vector2(640,616)
	choice(pos,303,48,"Back",true)

func surge_meter():
	var p=Vector2(90,617)
	var value=game.battle.surge
	var full=value>=1
	var gold=GOLD if full else Color("c6b9ad")
	band(p+Vector2(60,0),198,37,GLASS)
	circle(p,30,NIGHT)
	rim(p,28,Color("5d5660"),2.4)
	if value>0: draw_arc(p,28,-PI/2,value*TAU-PI/2,66,GOLD,3.4,true)
	star(p,19+sin(game.elapsed*6)*3 if full else 14.0,gold)
	words(("LS" if game.pad else "R")+"   Nova",p+Vector2(43,6),18,gold,false)

func constellations():
	for i in 3:
		var p=Vector2(165+24*i,88)
		diamond(p,12,NIGHT)
		star(p,8,GOLD if game.gifts&(2<<i) else Color("71728a"))
	if game.stage in [1,2,3] and game.quiet and game.gifts&(1<<game.stage)==0:
		var q=Map.branch(game.stage)[0]+Vector3.UP*2.4
		var eye=game.camera
		if eye.is_position_behind(q): return
		var pos=eye.unproject_position(q)
		if abs(pos.x-640)>590 or pos.y<140 or pos.y>540: return
		circle(pos,17,NIGHT)
		star(pos,13,Color("74fcea"))
		words("Observatory",pos+Vector2(0,-24),17,PAPER,true,bold,5)

func finale():
	var p=Vector2(340,132)
	draw_texture_rect(menu_shade,Rect2(Vector2.ZERO,MID*2),false)
	star(p,33,GOLD)
	for side in [-1,1]:
		line(p+Vector2(32*side,0),p+Vector2(160*side,0),GOLD)
		diamond(p+Vector2(168*side,0),5,GOLD)
	words("The isles sing",Vector2(340,223),51,PAPER,true,display)
	words("again",Vector2(340,280),51,PAPER,true,display)
	words("A familiar song carries the sky ray home.",Vector2(340,347),20,PEARL)
	var stars=int(game.gifts&2!=0)+int(game.gifts&4!=0)+int(game.gifts&8!=0)
	words("%d / 20  Sunseeds      •      %d / 3  Constellations"%[game.seed_count(),stars],Vector2(340,392),19,GOLD)
	for j in 2:
		var q=Vector2(340,491+j*59)
		choice(q,340,49,game.menu_items()[j],game.slot==j)
