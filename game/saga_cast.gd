extends RefCounted
## The people of the missing Tuesday. Models share the atelier's meshes, face
## local +Z, and expose the same small set of moving parts.
const NAMES = {"wick":"Wick","bombazine":"Bombazine","nettle":"Dame Nettle","tock":"Tock","vesper":"The Evening","hero":"You"}
const TITLES = {"wick":"A very important spark","bombazine":"Explorer (not lost)","nettle":"Champion of Noon","tock":"Clock, mostly accurate","vesper":"Collector of the last light"}
const TINT = {"wick":"ffcf5c","bombazine":"7fd4ff","nettle":"a8ed80","tock":"ffa766","vesper":"cf9dff","hero":"fff2cd"}
const VOICE = {"wick":2.1,"bombazine":.62,"nettle":.86,"tock":1.55,"vesper":.74,"hero":1.2}
var kit
var game

class Figure extends Node3D:
	var who = ""
	var body
	var head
	var eyes = []
	var limbs = []
	var extra = []
	var clock = 0.0
	var talking = 0.0
	var bounce = .06
	var turn = true
	func tick(dt,gap=Vector3.ZERO):
		clock += dt
		talking = maxf(0,talking-dt)
		var speak = minf(1,talking*4)
		body.position.y = bounce*sin(clock*2.6)+.07*speak*absf(sin(clock*13))
		body.rotation.z = .025*sin(clock*1.7)
		head.rotation.x = -.05*sin(clock*2.6)+.1*speak*sin(clock*11)
		head.rotation.z = .05*sin(clock*1.3)+.07*speak*sin(clock*6.3)
		var flat = Vector3(gap.x,0,gap.z)
		if turn and flat.length()>.4 and flat.length()<8: rotation.y = lerp_angle(rotation.y,atan2(flat.x,flat.z),1-exp(-dt*5))
		var blink = pow(maxf(0,cos(clock*1.31+who.length())),160)
		for eye in eyes: eye.scale.y = eye.get_meta("open")*(1-.92*blink)
		for i in limbs.size():
			var s = i*2-1
			limbs[i].rotation.z = s*(.12*sin(clock*2.6)+.35*speak*sin(clock*7+i))
			limbs[i].rotation.x = -.3*speak*absf(sin(clock*5+i))
		match who:
			"wick","vesper":
				for i in extra.size(): extra[i].rotation.y = (i*2-1)*.55*sin(clock*(19.0 if who=="wick" else 1.8))
			"tock": extra[0].rotation.z = clock*1.5
			"nettle": if talking<=0 and gap.length()>7: head.rotation.x = .35+.06*sin(clock*1.1)

func eye(f,parent,p,size,tint="17152d",lit=0):
	var n = kit.part(parent,"orb",p,size,tint,lit)
	n.set_meta("open",size.y)
	f.eyes.append(n)
	return n

func make(who,parent):
	var f = Figure.new()
	f.who = who
	parent.add_child(f)
	f.body = kit.node(f)
	match who:
		"wick": wick(f)
		"bombazine": bombazine(f)
		"nettle": nettle(f)
		"tock": tock(f)
		"vesper": vesper(f)
	return f

func wick(f):
	# A flame in a thimble hat, all eyebrows.
	f.bounce = .11
	f.head = kit.node(f.body,Vector3.UP*.95)
	var h = f.head
	kit.part(h,"drop",Vector3.UP*.17,Vector3(.8,1.12,.76),"ff8a3c",13)
	kit.part(h,"orb",Vector3.DOWN*.08,Vector3(.76,.7,.7),"ffc64a",1)
	kit.part(h,"orb",Vector3(0,-.12,.11),Vector3(.58,.5,.52),"fff0b0",1)
	for s in [-1,1]:
		eye(f,h,Vector3(.14*s,-.07,.35),Vector3(.11,.2,.07),"3a1730")
		kit.part(h,"box",Vector3(.15*s,.1,.37),Vector3(.19,.045,.05),"a6402f",0,Vector3(0,0,-.32*s))
		var wing = kit.node(h,Vector3(.3*s,-.02,-.14))
		wing.scale.x = s
		kit.part(wing,"MothWing",Vector3.ZERO,Vector3(.72,1,1),"ffe7a8",1,Vector3(0,0,.35))
		f.extra.append(wing)
	kit.part(h,"box",Vector3(0,-.24,.35),Vector3(.13,.04,.04),"a6402f")
	kit.part(h,"bell",Vector3(.08,.5,0),Vector3(.36,.3,.36),"6b7fd0",0,Vector3(0,0,-.22))
	kit.part(h,"hoop",Vector3(.05,.37,0),Vector3(.44,.9,.44),"ffd98a",0,Vector3(0,0,-.22))

func bombazine(f):
	# An enormous walrus in an explorer's coat, with a postman's bag he hides.
	f.bounce = .05
	var b = f.body
	kit.part(b,"orb",Vector3.UP*.95,Vector3(1.75,1.7,1.5),"2f5f86")
	kit.part(b,"orb",Vector3(0,.9,.24),Vector3(1.2,1.4,1.22),"f3ddb2")
	kit.part(b,"hoop",Vector3.UP*.72,Vector3(1.72,2.6,1.5),"7a4030")
	kit.part(b,"box",Vector3(0,.72,.86),Vector3(.3,.24,.07),"ffc85e",1)
	for i in 3: kit.part(b,"bud",Vector3(0,1.0+.22*i,.87-.06*i),Vector3.ONE*.11,"ffc85e",1)
	for s in [-1,1]:
		kit.part(b,"bud",Vector3(.42*s,.12,.16),Vector3(.6,.3,.86),"4a2f3c")
		var arm = kit.node(b,Vector3(.78*s,1.25,.05))
		kit.part(arm,"drop",Vector3(.12*s,-.36,.06),Vector3(.46,.86,.46),"2f5f86",0,Vector3(0,0,PI+.2*s))
		kit.part(arm,"bud",Vector3(.2*s,-.76,.12),Vector3(.36,.4,.36),"9a7f86")
		f.limbs.append(arm)
	kit.part(b,"box",Vector3(-.78,.75,-.35),Vector3(.24,.6,.7),"9b5a35",0,Vector3(0,.3,0))
	kit.part(b,"box",Vector3(-.88,.86,-.35),Vector3(.09,.32,.74),"c98049",0,Vector3(0,.3,0))
	f.head = kit.node(b,Vector3(0,1.95,.1))
	var h = f.head
	kit.part(h,"orb",Vector3.ZERO,Vector3(1.24,1.02,1.1),"9a7f86")
	for s in [-1,1]:
		eye(f,h,Vector3(.25*s,.13,.49),Vector3(.13,.17,.09))
		kit.part(h,"bud",Vector3(.25*s,.3,.47),Vector3(.32,.1,.14),"fff4dd",0,Vector3(0,0,.2*s))
		kit.part(h,"orb",Vector3(.2*s,-.15,.5),Vector3(.45,.36,.36),"b89aa0")
		kit.part(h,"needle",Vector3(.2*s,-.48,.52),Vector3(.13,.5,.13),"fffbe8",0,Vector3(PI,0,0))
		for k in 3: kit.part(h,"HuskPlume",Vector3(.1*s,-.16-.05*k,.62),Vector3(.62,.72-.12*k,.5),"fff4dd",0,Vector3(.1,0,-s*(1.45+.24*k)))
	kit.part(h,"orb",Vector3(0,.0,.62),Vector3(.24,.18,.17),"5b3b48")
	kit.part(h,"orb",Vector3(0,.4,-.02),Vector3(1.05,.62,1.0),"d8b06a")
	kit.part(h,"disc",Vector3(0,.33,.02),Vector3(1.56,.08,1.5),"d8b06a")
	kit.part(h,"hoop",Vector3(0,.4,0),Vector3(1.1,1.8,1.05),"7a4030")
	kit.part(h,"hoop",Vector3(.25,.13,.54),Vector3(.32,.7,.32),"ffc85e",0,Vector3(PI/2,0,0))

func nettle(f):
	# Small, ancient and entirely unimpressed.
	f.bounce = .025
	var b = f.body
	kit.part(b,"HuskShell",Vector3(0,.8,-.2),Vector3(.72,1.05,.78),"52733f",0,Vector3(-1.15,0,0))
	kit.part(b,"HuskRim",Vector3(0,.76,-.05),Vector3(.7,1.4,.8),"f1c069",0,Vector3(-1.15,0,0))
	kit.part(b,"orb",Vector3(0,.68,.12),Vector3(.86,1.05,.72),"e8d79c")
	kit.part(b,"KeeperDrum",Vector3(0,.46,.08),Vector3(.72,.45,.68),"8a3f4a")
	for s in [-1,1]:
		kit.part(b,"bud",Vector3(.25*s,.1,.14),Vector3(.38,.26,.5),"86a45c")
		var arm = kit.node(b,Vector3(.46*s,.95,.1))
		kit.part(arm,"drop",Vector3(.1*s,-.25,.08),Vector3(.27,.6,.27),"86a45c",0,Vector3(0,0,PI+.3*s))
		kit.part(arm,"HuskPlate",Vector3(.06*s,.02,.04),Vector3(.42*s,.36,.7),"f1c069")
		f.limbs.append(arm)
	kit.part(f.limbs[1],"needle",Vector3(.22,.05,.34),Vector3(.15,1.5,.07),"fff6d6",1,Vector3(.35,0,-.1))
	kit.part(f.limbs[1],"bell",Vector3(.2,-.52,.16),Vector3(.3,.14,.2),"d98644",0,Vector3(.35,0,-.1))
	f.head = kit.node(b,Vector3(0,1.42,.22))
	var h = f.head
	kit.part(h,"disc",Vector3(0,-.28,-.06),Vector3(.3,.4,.3),"86a45c")
	kit.part(h,"orb",Vector3.ZERO,Vector3(.68,.6,.7),"98b86a")
	kit.part(h,"orb",Vector3(0,-.11,.22),Vector3(.46,.3,.36),"b4cd84")
	for s in [-1,1]:
		eye(f,h,Vector3(.17*s,.06,.3),Vector3(.12,.08,.08))
		kit.part(h,"HuskPlume",Vector3(.06*s,.13,.31),Vector3(.46,.46,.5),"fdfdf2",0,Vector3(.2,0,-s*1.72))
	kit.part(h,"HuskCowl",Vector3(0,.06,-.03),Vector3(.44,.52,.48),"f1c069")
	kit.part(h,"FlightPlume",Vector3(0,.36,-.08),Vector3(.8,.72,.8),"e8505b",0,Vector3(-.5,0,0))

func tock(f):
	# A cuckoo who moved out of the clock and took most of it along.
	var b = f.body
	kit.part(b,"PearLantern",Vector3.UP*.72,Vector3(.98,1.16,.9),"b8693f")
	kit.part(b,"disc",Vector3(0,.7,.42),Vector3(.62,.08,.62),"fff3d4",0,Vector3(PI/2,0,0))
	kit.part(b,"hoop",Vector3(0,.7,.46),Vector3(.7,1.4,.7),"ffc85e",0,Vector3(PI/2,0,0))
	kit.part(b,"box",Vector3(0,.8,.49),Vector3(.045,.24,.03),"3b2348")
	kit.part(b,"box",Vector3(.07,.7,.49),Vector3(.18,.04,.03),"3b2348")
	var key = kit.node(b,Vector3(0,.8,-.52))
	kit.part(key,"CopperWheel",Vector3.ZERO,Vector3(.62,1.5,.62),"ffc85e",0,Vector3(PI/2,0,0))
	kit.part(key,"box",Vector3.ZERO,Vector3(.9,.16,.1),"e0893f")
	f.extra.append(key)
	for s in [-1,1]:
		kit.part(b,"HuskClaw",Vector3(.2*s,.12,.08),Vector3(.5*s,.26,.6),"ffc85e")
		var wing = kit.node(b,Vector3(.46*s,.92,0))
		kit.part(wing,"LaurelLeaf",Vector3(.02*s,-.02,0),Vector3(.95*s,.72,1.2),"7d3f4f",0,Vector3(PI,0,0))
		f.limbs.append(wing)
	f.head = kit.node(b,Vector3(0,1.46,.04))
	var h = f.head
	kit.part(h,"orb",Vector3.ZERO,Vector3(.86,.72,.74),"cf7d49")
	kit.part(h,"RedEaves",Vector3.UP*.25,Vector3(1.02,.46,.92),"7d3f4f")
	for s in [-1,1]:
		kit.part(h,"disc",Vector3(.2*s,.02,.33),Vector3(.4,.08,.4),"fffbe6",1,Vector3(PI/2,0,0))
		kit.part(h,"hoop",Vector3(.2*s,.02,.36),Vector3(.46,1.2,.46),"ffc85e",0,Vector3(PI/2,0,0))
		eye(f,h,Vector3((.2-.05*s)*s,.02,.39),Vector3(.13,.17,.06))
	kit.part(h,"needle",Vector3(0,-.12,.42),Vector3(.2,.3,.17),"ffb23e",0,Vector3(1.9,0,0))

func vesper(f):
	# Dusk in a long coat. The hat holds the first star.
	f.bounce = .13
	var b = f.body
	kit.part(b,"bell",Vector3.UP*1.05,Vector3(1.05,1.9,.95),"33245f")
	kit.part(b,"bell",Vector3.UP*.42,Vector3(1.32,.8,1.18),"4c2f7d")
	kit.part(b,"disc",Vector3.UP*.05,Vector3(1.32,.07,1.18),"ff9a6b",1)
	kit.part(b,"needle",Vector3(0,1.52,.36),Vector3(.44,.8,.2),"ffb27c",0,Vector3(PI,0,0))
	for i in 3: kit.part(b,"bud",Vector3(0,1.25-.26*i,.41+.035*i),Vector3.ONE*.09,"ffe0a0",1)
	for s in [-1,1]:
		var arm = kit.node(b,Vector3(.42*s,1.75,0))
		kit.part(arm,"drop",Vector3(.18*s,-.42,.06),Vector3(.28,1.05,.28),"4c2f7d",0,Vector3(0,0,PI+.34*s))
		kit.part(arm,"orb",Vector3(.36*s,-.92,.1),Vector3(.2,.24,.2),"fff0dc")
		f.limbs.append(arm)
		var cape = kit.node(b,Vector3(.2*s,1.82,-.24))
		for k in 3: kit.part(cape,"HuskPlume",Vector3(.06*s*k,0,-.05*k),Vector3(1.5*s,1.9-.2*k,1.4),["22194a","5a3590","ff8d70"][k],0,Vector3(.2,0,PI-s*(.22+.26*k)))
		f.extra.append(cape)
	f.head = kit.node(b,Vector3.UP*2.28)
	var h = f.head
	kit.part(h,"orb",Vector3.ZERO,Vector3(.68,.8,.64),"f3dcea")
	for s in [-1,1]:
		eye(f,h,Vector3(.14*s,.02,.29),Vector3(.1,.13,.06),"6b3fc0",1)
		kit.part(h,"box",Vector3(.15*s,.16,.3),Vector3(.18,.03,.04),"33245f",0,Vector3(0,0,.22*s))
		kit.part(h,"HuskPlume",Vector3(.26*s,-.28,-.06),Vector3(.8,.62,.9),"33245f",0,Vector3(0,0,-s*.5))
		kit.part(h,"HuskPlume",Vector3(.03*s,-.13,.32),Vector3(.3,.24,.3),"33245f",0,Vector3(0,0,-s*1.9))
	kit.part(h,"disc",Vector3.UP*.34,Vector3(1.12,.06,1.08),"22194a")
	kit.part(h,"bell",Vector3.UP*.72,Vector3(.66,.78,.64),"33245f",0,Vector3(PI,0,0))
	kit.part(h,"hoop",Vector3.UP*.4,Vector3(.7,1.6,.68),"ff9a6b",1)
	kit.part(h,"needle",Vector3(.2,.62,.36),Vector3(.16,.22,.08),"fff6cc",1)
	kit.part(h,"needle",Vector3(.2,.62,.36),Vector3(.16,.22,.08),"fff6cc",1,Vector3(PI,0,0))

# Guardians borrow the sentry rig and are dressed for the hour they swallowed.
func dress(foe,title):
	foe.guardian.name_tag = title
	var b = foe.body
	match title:
		"The Overwinder":
			var key = kit.node(b,Vector3(0,.1,-.86))
			kit.part(key,"CopperWheel",Vector3.ZERO,Vector3(1.7,2.4,1.7),"ffc85e",0,Vector3(PI/2,0,0))
			kit.part(key,"box",Vector3.BACK*-.2,Vector3(1.9,.3,.16),"e0893f")
			for s in [-1,1]: kit.part(b,"disc",Vector3(.25*s,.05,.72),Vector3(.4,.07,.4),"fff3d4",1,Vector3(PI/2,0,0))
		"The Hushkeeper":
			for s in [-1,1]:
				for k in 5: kit.part(b,"box",Vector3((.5+.05*k)*s,.74+.05*k,-.05*k),Vector3(.86,.05,1.1),"fff2d8" if k%2 else "d9566b",0,Vector3(0,.1*k*s,(.2+.13*k)*s))
			kit.part(b,"box",Vector3(0,-.2,.78),Vector3(.1,.5,.06),"ffe9a3",1)
		"Old Rush Hour":
			for k in 3:
				kit.part(b,"box",Vector3([-.5,.45,0][k],.72+.3*k,-.1),Vector3(.8,.46,.5),["b8693f","4f7f9a","d9566b"][k],0,Vector3(0,.4*k,[.2,-.24,.08][k]))
				kit.part(b,"hoop",Vector3([-.5,.45,0][k],.98+.3*k,-.1),Vector3(.3,.6,.3),"ffc85e",0,Vector3(PI/2,.4*k,0))
		"The Evening","Dame Nettle":
			for n in b.get_children(): n.visible = false
			var model = make("vesper" if title=="The Evening" else "nettle",foe)
			model.turn = false
			model.scale = Vector3.ONE*(1.55 if title=="The Evening" else 1.3)
			foe.set_meta("figure",model)
