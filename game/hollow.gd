extends Node3D
## Brin's aqueduct. Separate durable discoveries from animation progress,
## so travelling away or loading a save cannot strand a player mid-flight.
const W = preload("res://game/west.gd")
const Map = preload("res://game/chart.gd")
const POINTS = [W.DOCK,W.BRIN,W.WHEELS[0],W.WHEELS[1],W.GEODE,W.SEED,W.VENT,W.RETURN,W.ALTAR]
const ACTIONS = ["Burn the ashvines","Speak with Brin","Turn the spring spout","Turn the garden spout","Take the dusk opal","Grow the living bridge","Ride to the aerie","Ride down to the forge","Claim the Dawn Lens"]
const FORMS = [0,-1,1,1,-1,2,3,-1,-1]
const HINTS = [
	"The bellmakers sent rain through these pipes. Turn the brass mouths with Water.",
	"Look behind the orange caps. A little water coaxes a jewel from the wall.",
	"The second mouth waters the root. Nature will do the rest.",
	"Look up! Ride the warm air with Wind. It still knows the way.",
	"The lens! We lit the sky ray’s lantern with it, before the Keeper fell silent.",
	"She shook one spark from her lantern. Little one, you’ve been home all along."
]
const DURATION = 1.64
var game
var progress = 0
var wheels = [0,0]
var opal = false
var inside = false
var nearby = -1
var riding = 0
var timer = 0.0
var takeoff = Vector3.ZERO
var greeting = 0.0
var growth = 0.0
var fire = 0.0
var gate
var pier
var roots
var brin
var sapling
var geode
var lens
var eyes = []
var wings = []
var ears = []
var spouts = []
var jets = []
var flows = []
var vents = []
var ornaments
var tips = 0
var unlock_time = .0
var unlocked = 0

func build(g):
	game = g
	preload("res://game/hollow_art.gd").new().build(self)
	ornaments = game.kit.node(game.spirit)
	for s in [-1,1]:
		var offset = Vector3(.44*s,1.55,.03)
		game.kit.part(ornaments,"needle",offset,Vector3(.092,.162,.09),"d7a4ff",22,Vector3(0,.12,.41*s))
		game.kit.part(ornaments,"bud",offset-Vector3.UP*.12,Vector3.ONE*.052,"fff4bd",1)
	load_profile(false)

func save_profile():
	game.config.set_value("profile","hollow",progress)
	game.config.set_value("profile","sluices",wheels[0]+3*wheels[1])
	game.config.set_value("profile","opal",opal)

func load_profile(resume):
	var maximum = [1,2,3,5,5][game.chapter] if game.opened>0 else 0
	progress = clampi(game.config.get_value("profile","hollow",0),0,maximum) if resume else 0
	var bits = clampi(game.config.get_value("profile","sluices",0),0,8) if progress>0 else 0
	wheels = [bits%3,floori(bits/3.0)]
	opal = progress>0 and game.config.get_value("profile","opal",false)
	reset()

func reset():
	riding = 0
	inside = false
	nearby = -1
	greeting = 0
	tips = 0
	unlock_time = .0
	timer = 0
	growth = 0
	fire = 0
	for i in 2:
		spouts[i].rotation.y = direction(i)
	refresh()

func direction(i):
	var axis = W.OUTLETS[i][wheels[i]]-W.WHEELS[i]
	return atan2(axis.x,axis.z)

func refresh():
	gate.visible = game.opened>0 and (progress==0 or fire>0)
	gate.scale.y = maxf(.01,smoothstep(0,.64,fire)) if progress>0 else 1.0
	pier.visible = progress>=1
	roots.visible = progress>=3
	roots.scale = Vector3(1,1,1).lerp(Vector3(.01,.01,.61),smoothstep(.0,.84,growth))
	sapling.visible = progress>=2
	sapling.scale = Vector3.ONE*(1.15 if progress>=3 else .76)
	for i in 2:
		jets[i].visible = i==0 or wheels[0]==2
		for j in 3:
			flows[i][j].visible = jets[i].visible and wheels[i]==j
	lens.visible = progress<5
	geode.visible = wheels[0]==1 and not opal
	ornaments.visible = opal and game.mastery.show_opal

func tick(dt):
	var pos = game.player.position
	var t = game.elapsed
	unlock_time = maxf(.0,unlock_time-dt)
	nearby = -1
	inside = progress>0 and game.stage==0 and pos.x< -12 and pos.z> -17
	if opal:
		ornaments.rotation.y = .18*sin(t*1.62)
		ornaments.position.y = .046*cos(t*3.8)
	if growth>0 or fire>0 or gate.visible!=(game.opened>0 and progress==0):
		growth = maxf(0,growth-dt)
		fire = maxf(0,fire-dt)
		refresh()
		if growth>0 and not game.low:
			game.battle.mote(W.FOOT.lerp(W.TIP,roots.scale.x)+Vector3.BACK*sin(t*25),"b5ef6a",Vector3.UP*1.7,.17,.46)
	if game.stage!=0 or game.opened<1 or pos.x> -4: return
	if riding==0:
		var best = 2.11
		for i in POINTS.size():
			if i==0 and progress!=0: continue
			if i>0 and progress==0: continue
			if i==4 and not geode.visible: continue
			if i==5 and progress>=3: continue
			if i==6 and progress<3: continue
			if i==7 and progress<4: continue
			if i==8 and progress!=4: continue
			var dist = pos.distance_to(POINTS[i])
			if dist<best:
				nearby = i
				best = dist
	if not inside: return
	greeting = maxf(0,greeting-dt)
	var gap = pos-W.BRIN
	var bounce = sin(PI*greeting)
	brin.position.y = W.BRIN.y+1.42+.108*sin(t*3.6)+.21*bounce
	if gap.length()>.26: brin.rotation.y = lerp_angle(brin.rotation.y,atan2(gap.x,gap.z),1-exp(-dt*6))
	brin.rotation.z = .079*sin(t*3.1)+.17*bounce
	brin.rotation.x = .14*sin(greeting*TAU*1.68)
	for i in 2:
		var side = i*2-1
		wings[i].rotation.z = side*(sin(t*13.1)*.41+.075*cos(t*26.2))
		ears[i].rotation.z = side*(.058*sin(t*3.6+i)+.24*bounce)
		eyes[i].scale.y = .172*(1-.952*pow(maxf(cos(1.77*t),0),192))
		spouts[i].rotation.y = lerp_angle(spouts[i].rotation.y,direction(i),1-exp(-dt*8.4))
		vents[i].rotation.y = -t*1.84
		vents[i].position.y = W.CENTERS[i+1].y+.12*sin(t*2.2)
	lens.rotation.z = t*.42
	lens.position.y = W.ALTAR.y+1.98+.093*sin(t*2.6)
	geode.rotation.y = t*1.7
	geode.position.y = W.GEODE.y+1.82+.13*sin(t*3.2)
	sapling.rotation.y = t*.48
	if not game.low and int(t*15)!=int((t-dt)*15):
		var seed_pos = pos+Vector3(5.8*sin(t*27),-.23,6.2*cos(t*17.8))
		game.battle.mote(seed_pos,"ffc685" if pos.x> -42 else "f7dfff",Vector3(.24,1.46,.09),.076,2.94)

func hint():
	if progress==1:
		if game.chapter==0: return "Wake Water at the Copper Baths. It will turn the brass mouths."
		if wheels[0]==2: return HINTS[2]
		return HINTS[tips%2]
	if progress==2: return HINTS[2]
	if progress==3: return HINTS[3]
	return HINTS[4+tips%2]

func interact():
	if nearby<0: return inside
	if riding!=0: return true
	if nearby==1:
		greeting = 1
		game.spirit.react()
		game.sound.cue_at("chime",W.BRIN,1.66,-15)
		game.shout("Brin   •   "+hint(),5.8)
		tips += 1
		return true
	var form = FORMS[nearby]
	if form>game.chapter:
		game.shout("Find "+Map.ELEMENTS[form]+" at "+Map.PLACES[form]+" first.")
		return true
	if form>=0 and game.element!=form:
		game.shout("Switch to "+Map.ELEMENTS[form]+" to "+ACTIONS[nearby].to_lower()+".")
		return true
	var p = POINTS[nearby]+Vector3.UP*.74
	var tint = Map.COLORS[form] if form>=0 else Map.GOLD
	var note = ""
	var prior = progress
	match nearby:
		0:
			progress = 1
			fire = .64
			note = "Cinderhollow   •   Follow the copper lamps to Brin"
		2,3:
			var i = nearby-2
			if i==1 and wheels[0]!=2:
				game.shout("This spout is dry. Send the spring to it first.")
				return true
			wheels[i] = (wheels[i]+1)%3
			if wheels[0]==2 and wheels[1]==1:
				progress = maxi(progress,2)
				note = "The seed drinks. Call to it with Nature." if progress==2 else "Water runs under the bridge again."
			elif i==0 and wheels[0]==1 and not opal: note = "Something glitters in the crystal vault."
			elif i==0 and wheels[0]==2: note = "The second spout is running."
			else: note = "The rain trickles into an empty basin."
		4:
			opal = true
			note = "Dusk Opal   •   A pair of violet sparks now follows you."
		5:
			if progress<2:
				game.shout("The roots need water from the second spout.")
				return true
			progress = 3
			growth = .84
			note = "A living bridge   •   Catch the updraft on the far side"
		6,7:
			riding = 1 if nearby==6 else -1
			timer = 0
			game.jump = 0
			game.jump_buffer = 0
			game.double_jump = false
			game.dash = 0
			game.dash_buffer = 0
			game.speed = Vector3.ZERO
			game.battle.cancel_charge()
			game.attack_buffer = false
			game.queued_cast = 0
			game.spirit.position.y = 0
			takeoff = game.player.position-(W.VENT if riding>0 else W.RETURN)
			game.sound.cue("open",1.28,-12)
			game.burst(p,Map.COLORS[3],21,3.3)
			nearby = -1
			return true
		8:
			progress = 5
			note = "Dawn Lens   •   Full chords now dispel nearby enemy shots."
	if prior<progress:
		for i in 4:
			if progress==game.mastery.NEED[i] and game.mastery.available(game,i):
				unlock_time = 4.3
				unlocked = i
	game.spirit.chime_time = .68
	game.sound.cue("chime" if nearby in [2,3,4] else "open",1.0+.044*nearby,-12)
	game.burst(p,tint,26,3.3)
	game.battle.pulse(p,tint,3.26)
	game.shout(note,3.6)
	nearby = -1
	refresh()
	game.save_game()
	return true

func ride(dt):
	if riding==0: return false
	timer = minf(DURATION,timer+dt)
	var u = timer/DURATION
	var old = game.player.position
	game.player.position = W.flight(u if riding>0 else 1-u)+takeoff*(1-smoothstep(0,.34,u))
	var v = (game.player.position-old)/dt
	game.spirit.animate(dt,W.flat(v),sin(PI*u)*1.41,0)
	game.camera.follow(dt,game.player.position,.32,false,false,false,W.flat(v))
	if not game.low: game.battle.mote(game.player.position+Vector3.UP*.33,Map.COLORS[3],Vector3(.073,-.91,.08),.19,.46)
	if timer>=DURATION:
		if riding>0 and progress<4:
			progress = 4
			game.save_game()
		game.sound.cue("chime",1.35,-13)
		game.burst(game.player.position,Map.COLORS[3],17,1.86)
		riding = 0
	return true

func goal():
	if progress==0: return 0
	if progress==1:
		if game.chapter==0: return 1
		if wheels[0]==1 and not opal: return 4
		return 3 if wheels[0]==2 else 2
	if progress==2: return 5
	if W.destination(game.player.position)==2:
		return 8 if progress==4 else 7
	if progress<5: return 6
	if not opal: return 4 if wheels[0]==1 else 2
	return -1

func draw(h):
	var target = goal()
	var key = "Y" if game.pad else "F"
	if inside:
		h.band(Vector2(640,56),412,62,h.GLASS)
		var task = ["","Route the spring to the seed","Wake the watered seed","Ride the updraft","Find the Dawn Lens","The bellmakers’ forge sings again"][progress]
		if target==4: task = "Follow the water into the vault"
		if target==1: task = "Ask Brin about the spring"
		if target==7: task = "Return to the forge"
		if target==2 and progress==5: task = "Find the hidden opal"
		if riding!=0: task = "The bellmakers’ updraft"
		elif target>=0 and FORMS[target]>game.chapter: task = "Return with "+Map.ELEMENTS[FORMS[target]]
		h.words(task,Vector2(640,63),20,h.PAPER)
	if unlock_time>0:
		var msg = Map.ELEMENTS[unlocked]+" forge skills ready   /   "+("D-pad right" if game.pad else "P")
		h.band(Vector2(640,119),351,38,h.GLASS)
		h.words(msg,Vector2(640,125),17,Color(Map.COLORS[unlocked]))
	if riding!=0: return
	if target>=0 and target!=nearby:
		h.mark(POINTS[target]+Vector3.UP*2.49,FORMS[target])
	if nearby<0: return
	var prompt = key+"   "+ACTIONS[nearby]
	var el = FORMS[nearby]
	if el>game.chapter: prompt = "Find "+Map.ELEMENTS[el]+" at "+Map.PLACES[el]
	elif el>=0 and game.element!=el:
		prompt = ("Switch to " if game.pad else str(el+1)+"   Attune ")+Map.ELEMENTS[el]
	elif nearby==3 and wheels[0]!=2: prompt = "Dry   •   Turn the spring spout first"
	elif nearby==5 and progress<2: prompt = "Dry   •   Feed the seed with water"
	h.band(Vector2(640,531),380,40,h.GLASS)
	h.words(prompt,Vector2(640,538),18,h.GOLD)
