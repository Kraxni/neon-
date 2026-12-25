extends "res://tests/outings.gd"
## godot --headless --path . -s tests/tale.gd
## The story as a story: every branch of every scene can be read to its end, what
## was chosen comes back later, Wick keeps the distance she has been given a
## reason for, and small talk is only made by people who are there.
const Words = preload("res://game/saga_script.gd")

func run():
	path = "user://tale-%s.cfg"%Time.get_ticks_usec()
	g = load("res://grove.tscn").instantiate()
	g.save_path = path
	root.add_child(g)
	g.set_physics_process(false)
	s = g.saga
	s.begin(false)
	while g.mode=="talk": press(KEY_ENTER)
	s.arms = [0,1,2,3]
	branches()
	quarrel(true)
	quarrel(false)
	letter()
	form()
	asides()
	company()
	shape()
	finish()

# Says a scene through, taking the options in the order given.
func hear(id,picks=[]):
	var said = []
	var asked = 0
	s.play(id)
	for guard in 200:
		if g.mode!="talk" or s.lines.is_empty(): break
		if s.asking():
			s.choose(picks[asked] if asked<picks.size() else 0)
			asked += 1
			continue
		said.append(s.lines[s.line][1])
		s.shown = 9999
		s.advance()
	check(g.mode!="talk","%s comes to an end"%id)
	return said

func tags(list,out):
	for item in list:
		if not item is Dictionary: continue
		for k in ["if","unless"]: if item.has(k): out[item[k]] = true
		if item.has("say"): tags(item.say,out)
	return out

func branches():
	for id in Words.SCENES:
		if id=="final7": continue
		var known = tags(Words.SCENES[id],{}).keys()
		for mask in 1<<known.size():
			for pick in 2:
				s.enter(6)
				s.lines = []
				g.mode = "play"
				s.done = 7
				s.bonds = ["hold"]
				for i in known.size(): if mask>>i&1: s.bonds.append(known[i])
				s.play(id)
				s.after = Callable()
				if id in Words.PASSING:
					check(g.mode=="play" and not s.asides.is_empty() and s.asides.all(func(q): return q is Array),"%s is said while you play"%id)
					s.asides = []
					continue
				if g.mode!="talk":
					check(false,"%s has nothing to say to %s"%[id,s.bonds])
					continue
				var heard = 0
				while g.mode=="talk" and heard<200:
					heard += 1
					if s.asking(): s.choose(pick)
					else:
						s.shown = 9999
						s.advance()
				check(heard<200,"%s ends, way %d.%d"%[id,mask,pick])

func at(level,done,bonds):
	s.done = done
	s.bonds = bonds.duplicate()
	for i in done: s.bonds.append("hub%d"%i)
	s.enter(level)
	while g.mode=="talk": s.skip_scene() if not s.asking() else s.choose(0)

# Told at once she sulks early and comes round early. Found out, she goes later and further.
func quarrel(tell):
	s.done = 4
	s.bonds = ["hub1","hub2","hub3"]
	s.enter(s.HUB)
	check(g.mode=="talk" and s.asleep,"she sleeps through the first of it")
	s.wake()
	s.lines = []
	g.mode = "play"
	check(s.apart()==0,"nobody has quarrelled yet")
	hear("hub4",[1 if tell else 0])
	check(not s.asleep,"and she is awake again afterwards")
	check(("told" in s.bonds)==tell and ("hid" in s.bonds)!=tell,"the choice is remembered")
	check(s.apart()==(2 if tell else 0),"in the Waiting Room she keeps her distance")
	s.enter(4)
	check(s.apart()==(2 if tell else 0),"and on the stairs")
	tick(60)
	var far = Map.flat(s.wick.position-g.player.position).length()
	check((far>2.4)==tell,"she is %.1f m away"%far)
	s.bark_rest = 0
	s.bark_time = 0
	s.on_parry()
	if tell: check(s.bark_time<=0,"she does not cheer")
	var said = hear("mid5")
	check(s.apart()==(0 if tell else 2),"halfway up it turns round")
	check(said.any(func(q): return "ONE MINUTE LONG" in q)!=tell,"mid5 fits what she knows")
	tick(90)
	far = Map.flat(s.wick.position-g.player.position).length()
	check((far>2.4)!=tell,"now %.1f m away"%far)
	if not tell:
		s.chills = 0
		s.bark_rest = 0
		s.bark_time = 0
		s.small_talk()
		check(s.bark_text==Words.COLD[0][1] or s.bark_text==load("res://game/tongue.gd").of(Words.COLD[0][1]),"small talk goes cold")
		hear("say_dark4")
		check(s.apart()==1,"the dark brings her as near as your hands")
	said = hear("ending",[0,0])
	check(said.any(func(q): return "on your shoulder again" in q)!=tell,"she only comes back if she was gone")
	check(not s.wick.visible and s.has("torn"),"and then she is gone")
	said = hear("fall7")
	check(said.any(func(q): return "woke me up to tell me" in q)==tell,"she remembers who told her")
	s.lines = []
	g.mode = "play"

func letter():
	for carried in [false,true]:
		at(3,3,["hub3"])
		hear("bomb4",[1 if carried else 0])
		check(("carried" in s.bonds)==carried and ("bombazine" in s.bonds)!=carried,"who has the letter")
		var said = hear("rescue5")
		check(said.any(func(q): return "MY round" in q)==carried,"and he comes back for it")

func form():
	at(6,6,[])
	s.wallet = 100
	hear("hub2",[0])
	check(s.wallet==160 and "signed" in s.bonds,"sixty seconds for a signature")
	var said = hear("hub4",[0])
	check(said.any(func(q): return "humming" in q),"and it costs a tune")
	hear("arrive7",[0])
	check(s.wallet==100 and "self" in s.bonds and not "signed" in s.bonds,"it can be torn up")
	s.bonds = []
	hear("hub2",[1])
	check("self" in s.bonds and s.wallet==100,"or never signed")

func asides():
	at(0,7,[])
	w = s.world
	var here = s.world.props.filter(func(q): return q.kind=="scene" and (q.id in Words.PASSING or Words.ASIDES.has(q.id.trim_prefix("say_"))))
	check(here.size()>=6,"some things are said in passing (%d)"%here.size())
	for item in here:
		s.asides = []
		s.bark_time = 0
		s.bark_rest = 0
		if item.need!="": s.flags[item.need] = true
		stand_at(item.p,Vector3.FORWARD)
		for i in 5:
			if g.mode!="play": break
			tick(1)
		check(g.mode=="play" and s.has("seen:"+item.id) and s.bark_time>0,"%s does not stop anybody"%item.id)

func company():
	at(5,5,[])
	for i in 8:
		s.bark_rest = 0
		s.bark_time = 0
		s.small_talk()
	check(s.bark_who=="vesper","only the Evening talks before the others are found")
	s.flags["seen:tock6"] = true
	s.bark_rest = 0
	s.bark_time = 0
	s.small_talk()
	check(s.bark_who=="tock","then Tock does")

# Lines a person can read in one look, and no one voice filling the play.
func shape():
	var count = {}
	var all = []
	for id in Words.SCENES: weigh(Words.SCENES[id],all)
	var long = []
	for item in all:
		count[item[0]] = count.get(item[0],0)+1
		if item[1].length()>190: long.append(item[1])
	check(long.is_empty(),"nobody makes a speech: %s"%[long])
	check(count.wick<all.size()*.33,"Wick has %d lines of %d"%[count.wick,all.size()])
	var posed = all.filter(func(q): return q.size()>3 and q[3]!="").size()
	print("%d lines, %d with a gesture of their own, %s"%[all.size(),posed,count])

func weigh(list,out):
	for item in list:
		if item is Dictionary:
			if item.has("say"): weigh(item.say,out)
			for o in item.get("options",[]): weigh(o[2],out)
		else: out.append(item)
