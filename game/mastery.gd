extends RefCounted
## Flowers unlock one branch per element. Switching is free outside battle.
const Map = preload("res://game/chart.gd")
const TITLES = [
	["Afterglow","Sunburst"], ["Breakwater","Undertow"],
	["Orchard","Bramble ring"], ["Slipstream","Crosswind"]]
const NOTES = [
	["Finishers burn for three extra hits.","Blast nearby foes in a wider circle."],
	["Finishers wash away nearby bolts.","Heavy casts launch five streams."],
	["Heal every third Nature hit.","Finishers root nearby husks."],
	["Air dodges recover twice as fast.","Finishers curl back for a second pass."]]
const COATS = ["233c79","732f58","246376","453875","8f4732"]
const DYES = ["Midnight","Rosewood","Sea glass","Iris","Copper"]
var branches = 0
var dye = 0

func load_profile(g,resume):
	branches = int(g.config.get_value("profile","branches",0))&15 if resume else 0
	dye = clampi(g.config.get_value("profile","dye",0),0,g.garden.tier) if resume else 0
	recolor(g)

func recolor(g):
	g.spirit.dye(COATS[dye])

func equipped(g,el):
	if el>=g.garden.tier or el>g.chapter: return -1
	return (branches>>el)&1

func experience(g):
	var total = g.seed_count()+g.garden.tier*3+mini(5,g.opened)*4
	for i in range(1,4):
		if g.gifts&(1<<i): total += 3
	return total+g.hollow.progress+int(g.hollow.opal)*2

func level(g):
	return 1+floori(experience(g)/10.0)

func choose(g,index):
	if not g.quiet or index<0: return
	if index==8:
		dye = (dye+1)%(g.garden.tier+1)
		recolor(g)
	elif index<8:
		var el = index>>1
		if equipped(g,el)<0: return
		branches = (branches&~(1<<el))|((index%2)<<el)
	else: return
	g.sound.cue("chime",1.19,-14)
	g.save_game()

func draw(h,g):
	h.draw_rect(Rect2(0,0,1280,720),Color("101731f7"))
	h.words("Garden mastery",Vector2(640,67),39,h.PAPER,true,h.display)
	var xp = experience(g)
	h.words("Spirit level %d     •     %d XP     •     %d of 4 flowers"%[level(g),xp,g.garden.tier],Vector2(640,102),19,h.GOLD)
	h.words("Each level above the first adds 2% to Nova damage.",Vector2(640,130),16,h.DIM)
	for el in 4:
		var y = 198+el*102
		var active = equipped(g,el)
		var color = Color(Map.COLORS[el]) if active>=0 else h.DIM
		var origin = Vector2(148,y)
		h.circle(origin,36,h.NIGHT)
		h.rim(origin,34,color,2)
		h.emblem(origin,25,el,color)
		h.words(Map.ELEMENTS[el],origin+Vector2(50,6),21,color,false,h.display)
		h.line(origin+Vector2(147,0),origin+Vector2(176,0),color,2)
		for side in 2:
			var index = el*2+side
			var p = Vector2(516+419*side,y)
			var chosen = active==side
			if g.slot==index: h.band(p,409,92,h.GOLD,14)
			h.band(p,403,86,Color("273950") if chosen else Color("181f39"),13)
			if chosen: h.star(p+Vector2(-170,0),13,color)
			var desc = NOTES[el][side]
			if active<0: desc = "Restore the "+Map.ELEMENTS[el]+" flower with Pip"
			h.words(TITLES[el][side],p-Vector2(0,4),19,color,true,h.display)
			h.words(desc,p+Vector2(0,22),16,h.PEARL if active>=0 else h.DIM)
			h.hitboxes.append(Rect2(p-Vector2(201,43),Vector2(402,86)))
	var coat = Vector2(640,592)
	h.band(coat,375,52,h.GOLD if g.slot==8 else Color("293957"))
	h.words("Coat   /   "+DYES[dye],coat+Vector2(0,7),20,h.NIGHT if g.slot==8 else h.PAPER)
	h.hitboxes.append(Rect2(coat-Vector2(188,26),Vector2(376,52)))
	h.words("Select one skill per flower. Change freely while the island is clear." if g.quiet else "Defeat the local enemies to change skills and clothes.",Vector2(640,652),17,h.PAPER)
	h.words("D-pad   Select      A   Equip      B   Close" if g.pad else "Arrows   Select      Enter   Equip      P   Close",Vector2(640,687),17,h.GOLD)
