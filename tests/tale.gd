extends "res://tests/outings.gd"
## godot --headless --path . -s tests/tale.gd
## The story as something to be found: every stone and every envelope is there
## once, can be read, fits its page in both languages, and is kept. What is done
## in one hour shows in another. The day ends in one of three ways.
const Words = preload("res://game/saga_script.gd")
const Tongue = preload("res://game/tongue.gd")
const Secrets = preload("res://game/secrets.gd")

func run():
	path = "user://tale-%s.cfg"%Time.get_ticks_usec()
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	s = g.saga
	s.begin(false)
	shape()
	pages()
	places()
	pocket()
	kept()
	sown()
	corners()
	figures()
	endings()
	jars()
	bell()
	openings()
	steps()
	saved()
	finish()

# What is written, and how much of it.
func shape():
	check(Words.CHAPTERS.size()==7 and Words.LETTERS.size()==28 and Words.STONES.size()==24 and Words.ENDINGS.size()==3,"seven hours, 28 letters, 24 stones, three ends")
	var hands = {"A":0,"B":0}
	var once = {}
	for q in Words.LETTERS+[Words.LAST_LETTER]:
		hands[q[2]] += 1
		check(not once.has(q[1]),"no letter is sent twice")
		once[q[1]] = true
	check(hands.A>=10 and hands.B>=10,"two hands wrote them (%d, %d)"%[hands.A,hands.B])
	for id in Words.STONES: check(Words.STONES[id].size()<=5,"stone %s is short"%id)
	# Nobody has a name, and nobody speaks.
	var said = str(Words.LETTERS)+str(Words.STONES)+str(Words.ENDINGS)
	for name in ["Wick","Nettle","Tock","Bombazine","Vesper","Almanac","Tuesday"]: check(not name in said,"%s is gone"%name)
	check(not "TITLES" in s.cast.get_script().get_script_constant_map(),"there is no cast")

# Every page, open, in both languages, in both sizes: inside its frame.
func pages():
	var hud = s.page
	for lang in ["en","fr"]:
		Tongue.choose(lang)
		for large in [false,true]:
			g.options.large = large
			for id in Words.STONES: check(tall(hud,Words.STONES[id],"")<=322,"stone %s fits (%s)"%[id,lang])
			for kind in Words.ENDINGS: check(tall(hud,Words.ENDINGS[kind][1],Words.ENDINGS[kind][0])<=322,"ending %s fits (%s, %d)"%[kind,lang,tall(hud,Words.ENDINGS[kind][1],Words.ENDINGS[kind][0])])
			for q in Words.LETTERS+[Words.LAST_LETTER]: check(long(hud,q)<=322,"letter %s fits (%s, %d)"%[q[0],lang,long(hud,q)])
	Tongue.choose("en")
	g.options.large = false

func tall(hud,rows,title):
	var px = 40 if g.options.large else 34
	while px>24 and hud.stature(g.hud,rows,title,px,960)>484: px -= 1
	check(px>=27,"and can be read (%d)"%px)
	return hud.stature(g.hud,rows,title,px,960)*.5+76
func long(hud,q):
	var big = g.options.large
	var px = (29 if big else 25) if q[2]=="A" else (33 if big else 29)
	var rows = hud.fold(g.hud.say(q[1]),hud.HANDS[q[2]],px,588).size()
	return rows*px*(1.72 if q[2]=="A" else 1.42)*.5+84

# The first look at an hour is a long one, unless somebody is in a hurry.
func openings():
	s.bonds = s.bonds.filter(func(q): return not str(q).begins_with("open"))
	for hour in [0,3,6]:
		s.enter(hour)
		check(g.camera.opening!=null and g.message_time<=0,"hour %d opens on what hangs over it"%hour)
		var frames = 0
		while g.camera.opening and frames<600:
			g._physics_process(1/60.0)
			frames += 1
			if hour==3 and frames==60: g.camera.hurry()
		check(frames<(130 if hour==3 else 330),"and gives the lens back after %.1f s"%(frames/60.0))
		for i in 3: g._physics_process(1/60.0)
		var hero = g.camera.unproject_position(g.player.position+Vector3.UP)
		check(not g.camera.is_position_behind(g.player.position) and absf(hero.x/g.camera.get_viewport().get_visible_rect().size.x-.5)<.2,"with the hero in the middle of it")
		s.enter(hour)
		check(g.camera.opening==null,"once")
	s.enter(-1)
	check(g.camera.opening==null,"and never on the landing")

# The same thing in every sky, out of reach in all of them.
func bell():
	check(Words.BELL.size()==7,"a line an hour for it")
	Tongue.choose("fr")
	for q in Words.BELL: check(Tongue.of(q)!=q,"and in French")
	Tongue.choose("en")
	s.done = 7
	s.bonds = s.bonds.filter(func(q): return not str(q).begins_with("bell"))
	for hour in 7:
		s.enter(hour)
		var k = s.world.knell
		check(k!=null and k.get_children().any(func(q): return q.name=="Bell"),"hour %d has it"%hour)
		if k==null: continue
		check(k.get_child_count()==1+k.card.with.size(),"with what became of it there")
		check(k.position.length()<98-k.card.size*1.3*.75,"and all of it inside what the lens can see (%.0f)"%k.position.length())
		g.message_time = 0
		s.margin_time = 0
		s.arena = null
		var to = k.bearing()*k.FAR+Vector3.UP*(k.card.lip+k.card.size*.75)
		g.camera.global_basis = Basis.looking_at(-to)
		for i in 200: k.regard(1/60.0)
		check(not "bell%d"%hour in s.bonds,"nothing is said to somebody looking elsewhere")
		g.camera.global_basis = Basis.looking_at(to)
		for i in 200: k.regard(1/60.0)
		check("bell%d"%hour in s.bonds and s.margin==Words.BELL[hour],"stand and look, and there is a line")
		s.margin_time = 0

# Seconds, in jars. Out of the way, easily broken, and one of them labelled.
func jars():
	check(Words.JARS.size()==7,"one label an hour")
	Tongue.choose("fr")
	for q in Words.JARS: check(Tongue.of(q)!=q,"a label in French too")
	Tongue.choose("en")
	s.done = 7
	s.bonds = s.bonds.filter(func(q): return not str(q).begins_with("jar"))
	for hour in 7:
		s.enter(hour)
		var w = s.world
		check(w.jars.size()>=18 and w.jars.size()<=90,"hour %d keeps jars (%d)"%[hour,w.jars.size()])
		var astray = w.jars.filter(func(q): return w.footing(q.foot,q.foot.y+.1)==null)
		check(astray.is_empty(),"and all of them stand on something")
		var close = w.jars.filter(func(q): return w.props.any(func(o): return o.kind in ["letter","stone","lantern","self","finish"] and Map.flat(o.p-q.p).length()<1.4 and absf(o.p.y-q.p.y)<3))
		check(close.is_empty(),"and none hides anything else")
		for a in w.arenas:
			if a.endless or w.plats.any(func(q): return q.p==a.center and q.get("deck",false)): continue
			check(w.jars.any(func(q): return q.form==2 and Map.flat(q.p-a.center).length()<a.radius+1),"there is an hourglass by the ring of %s"%a.id)
		var named = w.jars.filter(func(q): return q.get("label",false))
		check(named.size()==1,"one has a label")
		if named.is_empty(): continue
		var before = w.jars.size()
		check(not s.page.holds(hour*s.page.COLUMNS+7).have,"nobody has read it yet")
		s.arena = null
		s.place_hero(named[0].foot+Vector3(0,0,.9))
		w.struck(named[0].p,.4,0,Vector3.FORWARD)
		check(w.jars.size()<before and not named[0].on,"a blow breaks it")
		check(s.page.holds(hour*s.page.COLUMNS+7).have and s.margin==Words.JARS[hour],"and the label is kept")
		check(g.flair.wreck.pieces.size()>=5,"in pieces")
		var other = w.jars[0]
		s.place_hero(other.foot+Vector3(.5,0,0))
		check(Map.flat(w.walls(other.foot+Vector3(.1,0,0),other.foot.y)-other.foot).length()>.4,"nobody walks through a jar")
		g.dash = .2
		w.jar_clock = 0
		w.mind_the_jars(.1)
		check(not other.on,"but a dodge goes straight through")
		g.dash = 0
	s.enter(0)
	check(s.world.jars.all(func(q): return not q.get("label",false)),"a label is found once")

# Steps that give way go in pieces, and the pieces come back before the step does.
func steps():
	var w = g.flair.wreck
	for hour in [0,1,3,4,5,6]:
		s.enter(hour)
		check(w.cut("slab_%d"%hour).size()>=9,"the steps of hour %d are cut"%hour)
		var weak = s.world.plats.filter(func(q): return q.crumble)
		check(not weak.is_empty(),"hour %d has steps that give way"%hour)
		if weak.is_empty(): continue
		var step = weak[0]
		w.sweep()
		s.place_hero(step.p+Vector3(0,40,0))
		step.wear = .9
		for i in 6: s.world.move_plat(step,1/60.0)
		check(not step.on and not step.node.visible and w.pieces.size()>=9,"it breaks (%d)"%w.pieces.size())
		for i in 122: s.world.move_plat(step,1/60.0)
		check(w.returning.size()>=9 and not step.on,"it is put back together")
		for i in 44:
			s.world.move_plat(step,1/60.0)
			w.tick(1/60.0)
			check(step.node.visible or not w.returning.is_empty(),"and there is never a gap")
			if step.on: break
		check(step.on and step.node.visible and step.wear==0 and not step.fell,"whole again")
		w.tick(.2)
		check(w.returning.is_empty(),"with nothing left over")
	w.sweep()
	w.kicked = 0
	w.kick(s.world.plats[0].p,1.2)
	var count = w.pieces.size()
	check(count>=6,"a heavy blow lifts stones (%d)"%count)
	w.kick(s.world.plats[0].p,1.2)
	check(w.pieces.size()==count,"but not twice at once")
	w.sweep()

# Where they are. Stones stand by the way, envelopes lie off it.
func places():
	var found = {}
	var stones = {}
	for hour in range(-1,7):
		s.done = 7
		s.enter(hour)
		check(g.mode=="play" and s.reading==null,"hour %d says nothing by itself"%hour)
		tick(90)
		check(g.mode=="play","nor after a while")
		for item in s.world.props:
			if item.kind=="letter":
				check(not found.has(item.index),"letter %d lies in one place"%item.index)
				found[item.index] = hour
			if item.kind=="stone":
				check(Words.STONES.has(item.id) and not stones.has(item.id),"stone %s stands in one place"%item.id)
				stones[item.id] = hour
		for kind in ["person","talk","actor"]: check(not s.world.props.any(func(q): return q.kind==kind),"nobody is standing about in hour %d"%hour)
	check(found.size()==28 and stones.size()==24,"all of them are somewhere (%d, %d)"%[found.size(),stones.size()])

# An envelope goes into the pocket, and waits.
func pocket():
	s.letters = 0
	s.enter(0)
	var item = s.world.props.filter(func(q): return q.kind=="letter")[0]
	s.place_hero(item.p)
	tick(6)
	check(not item.on and (s.letters>>item.index)&1==1 and g.mode=="play","picking up a letter does not open it")
	check(s.letter_time>0,"but it can be read")
	s.place_hero(s.world.spawn)
	tick(2)
	reader = true
	press(KEY_F)
	tick(2)
	check(g.mode=="read" and s.reading.look==Words.LETTERS[item.index][2],"on the interact key")
	var clock = s.level_time
	tick(20)
	check(s.level_time==clock,"the hour waits meanwhile")
	press(KEY_ESCAPE)
	tick(2)
	check(g.mode=="play" and s.letter_time==0,"and away it goes")
	reader = false
	press(KEY_F)
	tick(2)
	check(g.mode=="play","read once, it is on its own page")

# The page where everything stays.
func kept():
	press(KEY_ESCAPE)
	var n = g.menu_items().find("What you have found")
	check(g.mode=="pause" and n>=0,"the pause page leads to it")
	g.slot = n
	press(KEY_ENTER)
	check(g.mode=="letters","and it opens")
	check(g.menu_items().size()==65,"sixty-four places")
	for code in [KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_UP]: for i in 30:
		press(code)
		check(g.slot==s.page.ROWS*s.page.COLUMNS or s.page.holds(g.slot)!=null,"no dead places")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	check(g.mode=="play","and out again")
	# The last one only comes when all the others have.
	s.letters = (1<<27)-1
	s.enter(s.HUB)
	check(not s.world.props.any(func(q): return q.kind=="last_letter"),"twenty-seven are not enough")
	s.letters = (1<<28)-1
	s.enter(s.HUB)
	var last = s.world.props.filter(func(q): return q.kind=="last_letter")
	check(last.size()==1,"the last envelope lies on the landing")
	s.use(last[0])
	check(g.mode=="read" and not "last_letter" in s.bonds,"it is opened")
	s.shut_page()
	check("last_letter" in s.bonds and s.page.holds(7*s.page.COLUMNS).have,"and kept")

# Four things done for no reason, and what has become of them.
const PAIRS = [[0,0,4],[1,1,5],[2,2,6],[3,3,0]]
func sown():
	for q in PAIRS:
		s.left = []
		s.corners = 0
		s.enter(q[2])
		var way = s.world.plats.size()
		check(s.world.props.any(func(p): return p.kind in ["grave","bird"]),"element %d: something is missing in hour %d"%[q[0],q[2]])
		check(s.world.props.any(func(p): return p.kind=="corner" and p.el==q[0]),"and somebody stands out of reach")
		s.enter(q[1])
		var relic = s.world.props.filter(func(p): return p.kind=="relic")
		check(relic.size()==1 and relic[0].el==q[0],"hour %d has something to be done"%q[1])
		if relic.is_empty(): continue
		g.chapter = 3
		g.attune((q[0]+2)%4,false)
		s.use(relic[0])
		check(s.left.is_empty() and s.margin!="","it wants its own element")
		g.attune(q[0],false)
		s.use(relic[0])
		check(s.left==[q[0]] and s.margin==Secrets.DONE[q[0]],"and takes it")
		s.use(relic[0])
		check(s.left.size()==1,"once")
		s.enter(q[2])
		check(s.world.plats.size()>way and not s.world.props.any(func(p): return p.kind in ["grave","bird"]),"hour %d has changed (%d, %d)"%[q[2],way,s.world.plats.size()])

func corners():
	s.left = [0,1,2,3]
	s.corners = 0
	for q in PAIRS:
		s.enter(q[2])
		var one = s.world.props.filter(func(p): return p.kind=="corner")
		check(one.size()==1,"somebody is waiting in hour %d"%q[2])
		var plat = s.world.footing(one[0].p,one[0].p.y+.5)
		check(plat!=null,"on firm ground")
		s.place_hero(s.world.nearest(plat,one[0].p+Vector3(1.4,0,0),.5))
		for i in 330: tick()
		check((s.corners>>q[0])&1==1 and not one[0].on,"and gives up their corner")
		s.enter(q[2])
		check(not s.world.props.any(func(p): return p.kind=="corner"),"and is not there twice")
	check(s.corners==15 and s.secrets.whole(),"four corners")
	s.enter(s.HUB)
	check(s.world.props.filter(func(p): return p.kind=="kin").size()==5,"five of you on the landing")

# You, further along: near enough to see, never near enough to speak to.
func figures():
	var seen = 0
	for hour in 7:
		s.enter(hour)
		for item in s.world.props.filter(func(q): return q.kind=="self" and not q.far):
			var plat = s.world.footing(item.p,item.p.y+.5)
			check(plat!=null,"a figure in hour %d stands on something"%hour)
			if plat==null: continue
			var near = s.world.nearest(plat,item.p+Vector3(0,0,2.6),.4)
			s.place_hero(near)
			for a in s.world.arenas: s.flags[a.id] = true
			for i in 400:
				if not item.on: break
				tick()
			check(not item.on and g.mode=="play","and is gone when somebody comes close (hour %d)"%hour)
			seen += 1
	check(seen>=5,"%d of them on the way"%seen)

func endings():
	for q in [["rope",0,"back"],["rope",14,"back"],["rope",15,"gold"],["way",0,"keep"],["way",15,"keep"]]:
		s.endings = []
		s.corners = q[1]
		s.enter(6)
		for a in s.world.arenas: s.flags[a.id] = true
		var item = s.world.props.filter(func(p): return p.kind==q[0])[0]
		var hands = s.world.props.filter(func(p): return p.kind=="gathered").size()
		check(hands==(4 if q[1]==15 else 0),"%d hands on the rope"%hands)
		s.use(item)
		check(g.mode=="read" and s.finale and s.reading==null and s.curfew!=null,"something happens before anything is said")
		var long = 0
		if q[1]!=0:
			while s.reading==null and long<900:
				g._physics_process(1/60.0)
				long += 1
		else:
			for i in 50: g._physics_process(1/60.0)
			press(KEY_ENTER)
		check(long<700,"and it is over in %.1f seconds"%(long/60.0))
		for i in 30: g._physics_process(1/60.0)
		check(g.mode=="read" and s.finale and s.reading.title==Words.ENDINGS[q[2]][0],"%s with %d is %s"%q)
		press(KEY_ENTER)
		press(KEY_ENTER)
		check(g.mode=="tally" and s.endings==[q[2]] and s.done==7,"then the day is over")
		s.to_hub()
		check(not s.finale and g.mode=="play" and s.curfew==null and g.spirit.visible,"and the landing is quiet")

func saved():
	older()
	s.left = [1,3]
	s.corners = 10
	s.letters = 77
	s.bonds.append("stone:ash1")
	s.save()
	s.begin(true)
	check(s.left==[1,3] and s.corners==10 and s.letters==77 and "stone:ash1" in s.bonds and "keep" in s.endings,"everything is remembered")
	s.begin(false)
	check(s.left.is_empty() and s.corners==0 and s.letters==0 and s.endings.is_empty(),"and a new day knows nothing of it")

# A day saved by the version before this story: what was earned stays, and the
# new letters are still out there to be found.
func older():
	var at = s.section(s.volume)
	for hour in [3,s.HUB]:
		g.config.erase_section(at)
		for pair in [["started",true],["done",7 if hour==s.HUB else 3],["wallet",321],["letters",268435455],["falls",4],["owned",["heart"]],["arms",[0,1,2,3]],["forms",[-1,-1,-1,-1]],["level",hour],["flags",[]],["checkpoint","nowhere"],["bonds",["hold","met0","found2"]],["keeps",[2]],["returned",[1]],["endings",["mend"]],["company",["nettle",.5]],["coat",3]]:
			g.config.set_value(at,pair[0],pair[1])
		check(s.read("letters",0)==0,"an old day shows no letters it has not read")
		s.begin(true)
		for i in 30: g._physics_process(1/60.0)
		check(s.level==hour and s.active,"an old day opens where it was left (%d)"%hour)
		check(s.wallet==321 and s.done==(7 if hour==s.HUB else 3) and s.arms.size()==4 and 1 in s.returned and 2 in s.returned,"and keeps what it earned")
		check(s.letters==0 and s.endings.is_empty(),"its letters were other letters")
		check(s.company.now() in s.company.ORDER and s.company.card()!="","the bell calls somebody who exists")
		s.letters = 5
		s.save()
		check(g.config.get_value(at,"before",{}).get("letters",0)==268435455,"nothing of it is thrown away")
		s.begin(true)
		check(s.letters==5 and s.wallet==321,"and from then on it is a day like any other")
	s.begin(false)
	s.endings = ["keep"]
