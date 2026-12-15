extends RefCounted
## The four page buttons share a 2 x 3 control grid. Keep stable hit indices
## for the original garden branches, coat cycle and mouse navigation.
const Map = preload("res://game/chart.gd")
const WIRE = Color("4b5671")
const INK = Color("10152d")
const LAPIS = Color("1b2945")
const GREEN = Color("9fe7bb")

static func card(h,p,w,b,tint,focus,live):
	var edge = h.GOLD if focus else tint if live else WIRE
	h.band(p,w,b,edge,15)
	h.band(p,w-(6 if focus else 3),b-(6 if focus else 3),LAPIS.lerp(tint,.116) if live else Color("161f39"),14)
	if focus:
		h.diamond(p-Vector2(w*.5,0),8,h.GOLD)
		h.diamond(p+Vector2(w*.5,0),8,h.GOLD)

static func seal(h,p,el,tint,size,on):
	h.circle(p,size,INK)
	h.rim(p,size-2,tint,2)
	if on:
		h.rim(p,size+3,Color(tint,.47),1.)
		for j in 4:
			h.diamond(p+Vector2.RIGHT.rotated(PI*.5*j)*(size+2),4.3,h.GOLD)
	h.emblem(p,size*.69,el,tint)

static func lock_icon(h,q,col):
	h.draw_arc(q-Vector2(0,3),5.,PI,TAU,15,col,1.8,true)
	h.draw_rect(Rect2(q-Vector2(7,3),Vector2(14,11)),col)
	h.circle(q+Vector2(0,2),1.8,INK)

static func draw(h,g,m):
	var el = m.page
	var tint = Color(Map.COLORS[el])
	var now = Time.get_ticks_msec()
	var time = now*.001
	var arrival = smoothstep(0.,.23,(now-m.change_time)*.001)
	var flash = 1.-smoothstep(0.,.33,(now-m.choose_time)*.001)
	if g.camera.still_view:
		arrival = 1.
		flash = .0
		time = 0.
	h.hitboxes.resize(22)
	h.hitboxes.fill(Rect2())
	h.draw_rect(Rect2(0,0,1280,720),Color("0e132cf7"))
	var center = Vector2(792,331)
	for i in range(4):
		h.rim(center,218+i*43,Color(tint,.072),1.1)
	for j in 46:
		var a = j*2.3999+time*.017
		var q = center+Vector2(cos(a),sin(a)*.72)*(253+fposmod(j*77.31,233))
		if q.y>95 and q.y<625:
			h.star(q,1.3+2.8*absf(sin(j*2.1+time*.71)),Color(tint,.31))
	h.words("Elemental mastery",Vector2(65,73),37,h.PAPER,false,h.display)
	var xp = m.experience(g)
	var level = m.level(g)
	h.words("Spirit level  %d"%level,Vector2(687,57),20,h.GOLD,false)
	h.words("%d XP"%xp,Vector2(971,57),18,h.PEARL)
	for j in 10:
		var p = Vector2(687+21*j,73)
		h.band(p,19,6,h.GOLD if xp%10>j or xp>=68 else WIRE,2)
	h.words("Nova  +%d%%"%((level-1)*2),Vector2(1144,61),20,h.PAPER)
	h.line(Vector2(62,100),Vector2(1218,100),WIRE)
	for side in [-1,1]:
		h.diamond(Vector2(640+side*578,100),5,h.GOLD)
	h.words("ATTUNEMENT",Vector2(73,150),15,h.DIM,false)
	for i in 4:
		var hue = Color(Map.COLORS[i])
		var point = Vector2(197,210+i*91)
		var active = i==el
		var el_open = g.chapter>=i
		var color = hue if el_open else WIRE
		if i<3: h.line(point+Vector2(-84,29),point+Vector2(-84,62),WIRE,2.)
		if active:
			h.band(point,268,75,Color(color,.32),20)
			h.diamond(point+Vector2(131,0),6,h.GOLD)
		if g.slot==17+i: h.rim(point-Vector2(84,0),37,h.GOLD,1.5)
		seal(h,point-Vector2(84,0),i,color,29.,active)
		h.words(Map.ELEMENTS[i],point+Vector2(-37,-1),21,h.PAPER if active else h.DIM,false,h.display)
		var subtitle = "Find this element"
		if el_open:
			subtitle = "Find the flower" if m.equipped(g,i)<0 else m.TITLES[i][m.equipped(g,i)]
		h.words(subtitle,point+Vector2(-36,21),15,h.DIM,false)
		if m.available(g,i): h.star(point+Vector2(98,0),11,h.GOLD if m.forge(g,i)>=0 else color)
		h.hitboxes[17+i]=Rect2(point-Vector2(132,37),Vector2(264,74))
	h.words("LB   /   RB     Change form" if g.pad else "Q   /   E     Change form",Vector2(198,567),16,h.GOLD)
	h.words("%d of 4 flowers restored"%g.garden.tier,Vector2(198,602),16,h.DIM)
	h.line(Vector2(365,135),Vector2(365,617),WIRE)
	var left = 600.
	var right = 1010.
	for row in 2:
		var branch = m.equipped(g,el) if row==0 else m.forge(g,el)
		var open = m.equipped(g,el)>=0 if row==0 else m.available(g,el)
		var header = 143.+row*189
		var tag = "Garden   /   "+Map.ELEMENTS[el] if row==0 else "Cinderhollow   /   "+Map.ELEMENTS[el]
		if not open:
			tag = "Restore the "+Map.ELEMENTS[el]+" flower with Pip" if row==0 else m.TASKS[el]+" in Cinderhollow"
			if row==1 and g.hollow.progress>=m.NEED[el]: tag = "Forge ready   /   Restore the flower first"
		var t = tint if open else h.DIM
		h.words(tag,Vector2(805,header),19,t,true,h.display)
		var y = header+91.+(1.-arrival)*(6+row*8)
		var line_y = header+19.
		for side in 2:
			var chosen = branch==side
			var link = tint if chosen else WIRE
			var p = Vector2(left if side==0 else right,y)
			h.line(Vector2(805,line_y),Vector2(p.x,line_y),link,2.)
			h.line(Vector2(p.x,line_y),Vector2(p.x,p.y-54),link,2.)
			h.diamond(Vector2(p.x,line_y),4,link)
			var index = el*2+side+row*9
			var focus = g.slot==index
			card(h,p,384,114,t,focus,chosen)
			h.hitboxes[index] = Rect2(p-Vector2(192,57),Vector2(384,114))
			if not open: lock_icon(h,p+Vector2(-157,-25),WIRE.lightened(.37))
			elif chosen: h.star(p+Vector2(-157,-25),12.+(flash*6 if focus else 0.),h.GOLD)
			else: h.rim(p+Vector2(-157,-25),8.2,WIRE,1.5)
			var title = m.TITLES[el][side] if row==0 else m.SKILLS[el][side]
			h.words(title,p-Vector2(0,17),22,t if chosen else h.PAPER,true,h.display)
			if row==0:
				h.words(m.NOTES[el][side],p+Vector2(0,19),16,h.PEARL if open else h.DIM)
			else:
				for row_idx in 2: h.words(m.ACTIONS[el][side][row_idx],p+Vector2(0,10+row_idx*22),16,h.PEARL if open else h.DIM)
		h.diamond(Vector2(805,line_y),6,h.GOLD if open else WIRE)
	var coat = Vector2(left,558)
	card(h,coat,384,61,h.GOLD,g.slot==8,false)
	h.circle(coat-Vector2(149,0),14,Color(m.COATS[m.dye]))
	h.rim(coat-Vector2(149,0),14,h.GOLD)
	h.words("Coat   /   "+m.DYES[m.dye],coat+Vector2(0,6),19,h.PEARL)
	h.hitboxes[8]=Rect2(coat-Vector2(192,30),Vector2(384,60))
	var opal = Vector2(right,558)
	card(h,opal,384,61,Color("d6aaff"),g.slot==21,g.hollow.opal and m.show_opal)
	if g.hollow.opal: h.diamond(opal-Vector2(149,0),14,Color("dfbeff"))
	else: lock_icon(h,opal-Vector2(149,0),h.DIM)
	var state = "Shown" if m.show_opal else "Hidden"
	h.words("Dusk Opal   /   "+state if g.hollow.opal else "Find the Dusk Opal",opal+Vector2(0,6),19,h.PEARL)
	h.hitboxes[21]=Rect2(opal-Vector2(192,30),Vector2(384,60))
	var hint = "Equip one skill from each pair. Change freely after combat." if g.quiet else "Clear the island to change skills and clothing."
	h.words(hint,Vector2(805,625),17,h.DIM)
	h.line(Vector2(62,645),Vector2(1218,645),WIRE)
	h.words("D-pad    Select      /      A    Equip      /      B    Close" if g.pad else "Arrows    Select      /      Enter    Equip      /      P    Close",Vector2(640,687),18,h.GOLD)
