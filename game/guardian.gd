extends RefCounted
## Patterns are shared motifs. The regional sentries teach them separately,
## then the Keeper plays its own four arrangements in the final arena.
const Map = preload("res://game/chart.gd")
enum { RUSH, VOLLEY, WHEEL, RAIN, FAN, PULSE, STAFF, DOUBLE, CROSS, CUT }
const NAMES = ["","The Copper Diver","The Petal Weaver","The Cloud Drummer","The Hollow Keeper"]
const CALL = [
	"Sidestep the charge", "Move between the paths", "Slip between the spokes",
	"Leave the circles", "Dodge the fan", "Jump the pulse",
	"Pass between the lanterns", "Jump both pulses", "Move between circles", "Step off the dotted line"]
const PAGES = [
	[],
	[[RAIN,RAIN],[CROSS,STAFF,RAIN]],
	[[FAN,VOLLEY],[STAFF,FAN,VOLLEY]],
	[[PULSE,VOLLEY],[DOUBLE,STAFF,PULSE]],
	[[VOLLEY,RAIN,RUSH],[RUSH,CROSS,VOLLEY],[STAFF,FAN,RUSH],[DOUBLE,WHEEL,STAFF]]]
const WARD = [2,0,3,1]
const BRASS = "f6bc54"
var foe
var kit
var game
var intro = 0.0
var shift = 0.0
var opening = 0.0
var show_call = 0.0
var pieces = []
var glyphs = []
var guard = 0.0
var caption = ""
var name_tag = ""
var pages = []
var phase_count = 2

func bind(actor):
	foe = actor
	game = actor.game
	kit = actor.kit
	name_tag = NAMES[foe.theme]
	arrange(PAGES[foe.theme])
	intro = 1.7
	# Suspended armor and instruments pivot independently of the body.
	var tint = Map.COLORS[foe.affinity]
	match foe.theme:
		1:
			for side in [-1,1]:
				var shell = kit.node(foe.body,Vector3(.68*side,.037,.15))
				shell.scale.x = side
				kit.part(shell,"HuskPlate",Vector3.ZERO,Vector3(1.64,2.15,1.32),"d07839")
				kit.part(shell,"HuskPlate",Vector3(0,0,.073),Vector3(1.44,1.88,1.56),"306573")
				for k in 3:
					kit.part(shell,"bud",Vector3(-.21+.1*k,.18-.18*k,.47),Vector3.ONE*.146,"ffd589",1)
				pieces.append(shell)
			kit.part(foe.body,"HuskCowl",Vector3.UP*.39,Vector3(.89,1.46,.86),"c96e36")
			kit.part(foe.body,"hoop",Vector3.UP*.44,Vector3(1.48,1,1.48),BRASS)
		2:
			for side in [-1,1]:
				var harp = kit.node(foe.body,Vector3(.61*side,.08,.17))
				harp.scale.x = side
				for j in 5:
					var end = Vector3(.21+j*.18,.83+sin(.68*j)*.46,-.3)
					var base = Vector3(.21+j*.18,-.53+j*.09,-.3)
					var height = end.y-base.y
					kit.part(harp,"disc",(end+base)*.5,Vector3(.026,height,.026),tint,1)
					kit.part(harp,"PearlFruit",base,Vector3(.17,.23,.17),"ffb861",1)
					kit.part(harp,"HuskPlume",end,Vector3(1.27,.86,.81),"ff87af" if j%2 else "f8b158",0,Vector3(-.26,0,-.67))
					kit.part(harp,"bud",end,Vector3(.35,.17,.2),"6c405b")
				kit.pack(harp)
				pieces.append(harp)
		3:
			for side in [-1,1]:
				var drum = kit.node(foe.body,Vector3(1.06*side,-.19,0))
				kit.part(drum,"KeeperDrum",Vector3.ZERO,Vector3(.76,.77,.76),"d74866")
				for top in [-1,1]:
					kit.part(drum,"disc",Vector3.UP*.3*top,Vector3(.93,.123,.93),BRASS)
				kit.part(drum,"disc",Vector3.UP*.37,Vector3(.774,.044,.774),"ffe5ad")
				kit.part(drum,"disc",Vector3.UP*.41,Vector3(.49,.041,.49),"5c2854")
				var mallet = kit.node(drum,Vector3(.48*side,.55,-.3))
				kit.part(mallet,"disc",Vector3.UP*.34,Vector3(.067,.84,.067),BRASS)
				kit.part(mallet,"bud",Vector3.UP*.8,Vector3.ONE*.25,tint,1)
				glyphs.append(mallet)
				kit.pack(drum)
				pieces.append(drum)
		4:
			for j in 4:
				var note = kit.node(foe.body)
				kit.part(note,"box",Vector3.ZERO,Vector3(.17,.17,.17),Map.COLORS[WARD[j]],1,Vector3(0,0,PI/4))
				kit.part(note,"line",Vector3.ZERO,Vector3.ONE*.37,BRASS,1,Vector3(PI/2,0,0))
				pieces.append(note)

func arrange(phrases):
	pages = phrases
	phase_count = pages.size()

func pose(dt):
	intro = maxf(intro-dt,0.0)
	shift = maxf(shift-dt,0.0)
	opening = maxf(opening-dt,0.0)
	show_call = maxf(show_call-dt,0.0)
	guard = maxf(guard-dt,0.0)
	var clock = foe.elapsed
	var rise = smoothstep(.42,1.7,intro)
	var flare = sin(PI*shift/.94)
	foe.body.position.y -= rise*1.43
	foe.body.rotation.x -= .46*rise+.24*flare
	foe.body.rotation.y = sin(PI*rise)*.65+sin(PI*shift/.94)*.32
	for j in pieces.size():
		var n = pieces[j]
		var side = j*2-1
		var flutter = sin(clock*2.4+j*.85)
		match foe.theme:
			1:
				n.rotation.z = -side*(.19+.18*flutter+foe.ready_blend*.72+flare)
				n.rotation.y = side*(.26+.131*flutter+.63*foe.ready_blend)
			2:
				n.rotation.z = -side*(.27+.18*flutter+foe.ready_blend*.41+flare*.63)
				n.rotation.y = side*(.31+.14*flutter+.37*foe.ready_blend)
			3:
				n.position.y = -.19+.14*flutter+.31*foe.ready_blend
				n.rotation.x = .66+.14*flutter
				n.rotation.z = -.24*side
				glyphs[j].rotation.z = side*(1.1+.36*sin(clock*4.2+j*PI)-.54*foe.ready_blend+1.15*foe.release/.29)
			4:
				var a = clock*(.53+foe.phase*.17)+j*PI*.5
				n.position = Vector3(sin(a),.26+.16*sin(clock*3+a),cos(a))*(1.13+.21*foe.ready_blend)
				n.scale = Vector3.ONE*(1.26+.25*flare if j==foe.phase else .52)
				n.visible = j>=foe.phase and game.mode!="talk"

func choose():
	var phrase = pages[foe.phase]
	var action = phrase[foe.attack_index%phrase.size()]
	caption = CALL[action]
	show_call = 1.86
	if action in [STAFF,DOUBLE,CROSS]: show_call = 3.45
	return action

func windup():
	return [.92,.88,1.04,.78,.84,.81,.71,.79,.82,.62][foe.attack]-.031*foe.phase

func shift_if_due():
	if foe.phase>=phase_count-1: return
	if foe.hp>foe.maximum*(1.0-float(foe.phase+1)/phase_count): return
	foe.phase += 1
	foe.attack_index = 0
	foe.state = "rest"
	foe.timer = .79
	foe.tell.hide()
	foe.trace.hide()
	# Retire hazards from the previous movement before teaching the next one.
	game.battle.refrain.reset()
	for shot in game.battle.shots:
		if shot.enemy: shot.left = 0
	shift = .94
	opening = 0
	show_call = 0
	foe.stun = 0
	if foe.kind==2:
		foe.set_element(WARD[foe.phase])
		game.shout("The Keeper shifts    •    Use "+Map.ELEMENTS[foe.weak],2.15)
		game.battle.refrain.ring(foe.position,.45,foe)
	else:
		game.shout(name_tag+"    •    %s verse"%["First","Second","Third","Last"][foe.phase],1.44)
	game.sound.cue_at("downbeat",foe.position,.83,-8)
	game.sound.cue("chime",.95+.07*foe.phase,-15)
	game.battle.ribbons.hit(foe.position+Vector3.UP*.25,foe.affinity,2.4)
	game.burst(foe.position+Vector3.UP,Map.COLORS[foe.affinity],18,2.4)

func interrupt(el,perfect):
	if foe.state!="tell" or guard>0: return
	if not perfect and el!=foe.weak: return
	guard = 4.6
	foe.tell.hide()
	foe.trace.hide()
	foe.stagger = .49
	foe.timer = .81
	foe.state = "rest"
	opening = 1.16
	show_call = 0
	game.battle.pulse(foe.position+Vector3.UP,BRASS,4.18)
	game.sound.cue_at("plate",foe.position,.85,-9)

func strike():
	var spells = game.battle.refrain
	var pos = foe.position
	var dir = foe.charge_dir
	var target = game.player.position
	var across = dir.cross(Vector3.UP)
	match foe.attack:
		RAIN,CROSS:
			for j in [-1,0,1]: spells.rain_at(target+across*j*2.9,absf(j)*.23,foe)
			if foe.attack==CROSS:
				for j in [-1,1]: spells.rain_at(target+dir*j*2.9,.43,foe)
		FAN:
			spells.fan(pos,dir,foe,3 if foe.phase>0 else 2)
		PULSE,DOUBLE:
			spells.ring(pos,0,foe)
			if foe.attack==DOUBLE: spells.ring(pos,1.09,foe)
		CUT:
			# First straight at you, then the ways you might run.
			var angle = atan2(dir.x,dir.z)
			game.saga.cut(target,angle,0.0)
			for j in mini(3,foe.phase+1): game.saga.cut(target+game.speed.limit_length(5)*.3*j,angle+[PI/2,.8,-.8][j],.42*(j+1))
		STAFF:
			spells.score_wall(foe,dir,foe.strafe)
		_: return false
	foe.state = "rest"
	foe.timer = 1.83 if foe.attack in [STAFF,DOUBLE] else 1.31
	game.sound.cue_at("downbeat",pos,1.09,-8)
	return true
