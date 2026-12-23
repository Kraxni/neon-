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
var arts = 0
var show_opal = true
var page = 0
var change_time = 0
var choose_time = 0
const SKILLS = [
	["Kiln bloom","Cinder step"], ["Rain glass","Backwash"],
	["Heartleaf","Wild pollen"], ["Featherstep","Second wind"]]
const ACTIONS = [
	[["A charged hit leaves a spark.","It erupts after a short delay."],["A perfect dodge sets nearby","foes alight for three ticks."]],
	[["After a charged hit, block one","shot in the next 4.5 seconds."],["A finisher draws nearby husks","in and slows their movement."]],
	[["Charged hits grow a flower.","Touch it to recover a heart."],["React with Nature to seed","nearby unmarked enemies."]],
	[["An aerial finisher restores one","spent jump per flight."],["A perfect dodge renews your","dash and charged cast."]]]
const NEED = [1,2,3,5]
const TASKS = ["Burn the ashvines","Water the seed","Grow the living bridge","Claim the Dawn Lens"]
const TREE = preload("res://game/mastery_view.gd")

func load_profile(g,resume):
	branches = int(g.config.get_value("profile","branches",0))&15 if resume else 0
	dye = clampi(g.config.get_value("profile","dye",0),0,g.garden.tier) if resume else 0
	arts = int(g.config.get_value("profile","forge_arts",0))&255 if resume else 0
	show_opal = bool(g.config.get_value("profile","show_opal",true)) if resume else true
	g.hollow.ornaments.visible = g.hollow.opal and show_opal
	page = 0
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
	return total+int(g.archive.board.pearl)*3+int(g.archive.board.memories&1)+int((g.archive.board.memories>>1)&1)+g.hollow.progress+int(g.hollow.opal)*2

func level(g):
	return 1+floori(experience(g)/10.0)

func available(g,el):
	return equipped(g,el)>=0 and g.hollow.progress>=NEED[el]

func forge(g,el):
	if not available(g,el): return -1
	var value = (arts>>(el*2))&3
	return value-1 if value in [1,2] else -1

func select_page(g,el):
	page = posmod(el,4)
	g.slot = 2*page+maxi(0,equipped(g,page))
	change_time = Time.get_ticks_msec()

func choose(g,index):
	if index<0 or index>=22: return
	if index in [17,18,19,20]:
		select_page(g,index-17)
		g.sound.cue("shift",1.19,-18)
		return
	if not g.quiet: return
	if index==8:
		if g.garden.tier==0: return
		dye = (dye+1)%(g.garden.tier+1)
		recolor(g)
	elif index<8:
		var el = index>>1
		if equipped(g,el)<0: return
		branches = (branches&~(1<<el))|((index%2)<<el)
	elif index<17:
		var el = (index-9)>>1
		if not available(g,el): return
		var bit = el*2
		arts = (arts&~(3<<bit))|((((index-9)%2)+1)<<bit)
	elif index==21 and g.hollow.opal:
		show_opal = not show_opal
		g.hollow.ornaments.visible = show_opal
	else: return
	choose_time=Time.get_ticks_msec()
	g.sound.cue("chime",1.19,-14)
	g.save_game()

func input_page(g,key,button,mouse,event):
	var page_shift = int(key==KEY_E or button==JOY_BUTTON_RIGHT_SHOULDER)-int(key==KEY_Q or button==JOY_BUTTON_LEFT_SHOULDER)
	if key in [KEY_1,KEY_2,KEY_3,KEY_4]:
		choose(g,17+key-KEY_1)
		return
	if page_shift!=0:
		choose(g,17+posmod(page+page_shift,4))
		return
	var slots = [page*2,page*2+1,page*2+9,page*2+10,8,21]
	var focus = maxi(0,slots.find(g.slot))
	var inc = int(key in [KEY_S,KEY_DOWN] or button==JOY_BUTTON_DPAD_DOWN)-int(key in [KEY_W,KEY_UP] or button==JOY_BUTTON_DPAD_UP)
	if inc!=0: g.slot=slots[posmod(focus+2*inc,6)]
	if key in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D] or button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
		g.slot=slots[focus^1]
	if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or button==JOY_BUTTON_A: choose(g,g.slot)
	if mouse==MOUSE_BUTTON_LEFT:
		var hit = g.hud.button_at(event.position)
		if hit>=0:
			g.slot = hit
			choose(g,hit)

func draw(h,g):
	TREE.draw(h,g,self)
