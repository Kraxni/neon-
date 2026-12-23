extends Node3D
## Optional discovery under the eastern pool. Main-island checkpoint, bell
## sequence and encounter flags are owned by grove and never move on a dive.
const T = preload("res://game/tidemirrors.gd")
const Art = preload("res://game/archive_art.gd")
const Map = preload("res://game/chart.gd")
const MEMORY = [
	"Nemi    •    When the bells cracked, the ray caught their last four notes.",
	"Nemi    •    She folded those notes into a tiny coat. Your coat.",
	"Nemi    •    The Keeper trapped the silence between the notes. It grew hungry."]
const GUIDE = 9
const EXIT = 10
var g
var board = T.new()
var inside = false
var chamber
var marker
var nearby = -1
var distance = 0.
var seen = 0
var response = .0
var ready_to_claim = false
var hint = 0

func build(world):
	g=world
	board.restore(-1,0)
	marker=g.kit.node(self,T.POOL+Vector3.UP*.117)
	g.kit.part(marker,"WaveRing",Vector3.ZERO,Vector3.ONE*1.34,"ffd582",1,Vector3(PI*.5,0,0))
	g.kit.part(marker,"FirstRay",Vector3.UP*.043,Vector3.ONE*.51,"abffff",1,Vector3(-PI*.5,.0,0))
	for j in 5:
		g.kit.part(marker,"orb",Vector3(.68*cos(j*2.3),.25+.082*j,.68*sin(j*2.3)),Vector3.ONE*.09,"bcfaff",1)
	marker.hide()

func save_profile():
	g.config.set_value("profile","tide_facets",board.encode())
	g.config.set_value("profile","tide_archive",board.encode_flags())

func load_profile(resume):
	var old=resume and g.opened>1 and g.chapter>=1
	var packed=int(g.config.get_value("profile","tide_facets",-1)) if old else -1
	var flags=int(g.config.get_value("profile","tide_archive",0)) if old else 0
	board.restore(packed,flags if flags>=0 and flags<=15 else 0)

func surface():
	inside=false
	if chamber: chamber.hide()
	g.camera.environment=null
	g.camera.obstacles=g.island.blocks
	nearby=-1
	response=.0
	ready_to_claim=false
	marker.visible=g.opened>1 and g.quiet

func enter():
	surface()
	if not chamber:
		chamber=Art.new()
		add_child(chamber)
		chamber.build(g.kit)
	inside=true
	board.visited=true
	board.trace()
	g.camera.environment=chamber.env
	g.camera.obstacles=[]
	for prop in chamber.props:
		g.camera.obstacles.append([T.CENTER+prop[0],prop[1],prop[2]])
	g.player.position=T.CENTER+T.LANDING
	g.camera.orbit=maxf(.294,g.camera.orbit)
	chamber.show()
	distance=128.
	ready_to_claim=board.open()
	chamber.align(board,true)
	chamber.tick(0.,board,T.LANDING,distance,g.low,ready_to_claim)
	chamber.reset_physics_interpolation()
	hint=0
	seen=0
	g.sound.cue("dive",1.,-11)
	g.save_game()

func leave_pool():
	g.warp(1)
	g.player.position=T.POOL+Vector3.BACK*1.98
	g.camera.follow(.1,g.player.position,0,false,false,true)
	g.camera.reset_physics_interpolation()
	g.player.reset_physics_interpolation()
	g.sound.cue("water",1.07,-13)
	g.shout("Back at the Copper Baths")

func at_pool():
	return not inside and g.stage==1 and g.opened>1 and g.quiet and Map.flat(g.player.position-T.POOL).length_squared()<3.52

func resolve(p):
	return T.ground(p,ready_to_claim and chamber.opening>=.994,chamber.props)

func choose_nearby(local):
	var closest=2.38
	nearby=-1
	for i in 11:
		var p=T.GUIDE if i==GUIDE else (T.FERRY if i==EXIT else T.position_at(i))
		var d=local.distance_to(p)
		if d<closest and (i!=EXIT or d<1.82):
			nearby=i
			closest=d

func tick(dt):
	if not inside:
		marker.visible=g.opened>1 and g.quiet
		if marker.visible and g.stage==1:
			marker.rotation.y+=dt*.57
			for j in range(2,7):
				var mote=marker.get_child(j)
				mote.position.y=fmod(.29*j+g.elapsed*.43,1.43)
				mote.scale=Vector3.ONE*(.033+.071*sin(PI*mote.position.y/1.43))
		return
	var local=g.player.position-T.CENTER
	choose_nearby(local)
	response=maxf(.0,response-dt)
	distance=minf(128.,distance+dt*32.)
	chamber.tick(dt,board,local,distance,g.low,ready_to_claim)
	if response>0 or distance<board.length: return
	var caught=board.settle()
	if caught>=0:
		var west=caught==T.WEST
		var p=T.CENTER+T.position_at(caught)+Vector3.UP*1.04
		g.burst(p,Map.GOLD,23,3.2)
		g.sound.cue_at("answer",p,.89 if west else 1.2,-9)
		g.shout(MEMORY[0 if west else 1],5.21)
		g.save_game()
	elif board.open() and not ready_to_claim:
		ready_to_claim=true
		g.sound.cue("open",.84)
		g.shout("The north curtain falls. Climb to the pearl.",3.7)
		g.save_game()

func clue():
	if board.pearl:
		seen+=1
		return MEMORY[(seen-1)%3].trim_prefix("Nemi    •    ")
	if board.open(): return "I’ll keep the way clear. Take the pearl to the north."
	if board.memories==3: return "Both shells remember. Let the beam run north through the middle."
	if hint%3==0: return "Fire turns a mirror one way. Water turns it back."
	if hint%3==1: return "A flat mirror lets light through. Tilt two alike to bend around a corner."
	return "Light the far "+("left" if (board.memories&1)==0 else "right")+" shell. Start with the mirror by the source."

func interact():
	if not inside:
		if not at_pool(): return false
		if g.element!=1:
			g.shout("Only Water can pass through the pool.")
			return true
		board.visited=true
		g.warp(7)
		return true
	if nearby==EXIT:
		leave_pool()
	elif nearby==GUIDE:
		g.spirit.react()
		g.sound.cue_at("tinkle",T.CENTER+T.GUIDE+Vector3.UP,1.07,-13)
		g.shout("Nemi    •    "+clue(),5.65)
		hint+=1
	elif nearby in [T.WEST,T.EAST]:
		if board.memories&(1<<(nearby-T.WEST)):
			g.shout(MEMORY[nearby-T.WEST],5.21)
		else: g.shout("Bend the light into this shell.")
	elif nearby==T.NORTH and ready_to_claim:
		if board.claim():
			g.shout("Ebb Pearl    •    Your counters call a second Water spell.",5.)
			g.spirit.react()
			g.sound.cue("win",1.15,-13)
			g.burst(T.CENTER+T.position_at(T.NORTH)+Vector3.UP,"9effff",36,4.1)
			g.save_game()
		else: g.shout(MEMORY[2],5.21)
	elif nearby in range(6) and response<=0 and not board.pearl:
		if not board.turn(nearby,g.element):
			g.shout("Choose Fire or Water to turn the mirror.")
			return true
		g.spirit.chime_time=.45
		g.sound.cue_at("facet",T.CENTER+T.position_at(nearby)+Vector3.UP,[.83,1.,1.26][board.facets[nearby]],-10)
		g.burst(T.CENTER+T.position_at(nearby)+Vector3.UP,Map.COLORS[g.element],8,1.51)
		distance=.0
		response=.28
		ready_to_claim=false
		g.save_game()
	return true

func task():
	if board.pearl: return "Ebb Pearl   •   Counter echo"
	if ready_to_claim: return "Claim the Ebb Pearl"
	if board.memories==3: return "Send the light north"
	return "Light both shells     %d / 2"%int(board.memories!=0)

func draw(h):
	var key="Y" if g.pad else "F"
	var msg=""
	if not inside:
		if not at_pool(): return
		msg=key+"    Dive into the archive" if g.element==1 else "Switch to Water to dive"
	else:
		compass(h)
		if nearby==EXIT: msg=key+"    Return to the Baths"
		elif nearby==GUIDE: msg=key+"    Speak to Nemi"
		elif nearby in [T.WEST,T.EAST]:
			if board.memories&(1<<(nearby-T.WEST)): msg=key+"    Hear the memory"
			else: msg="Angle the beam into this shell"
		elif nearby==T.NORTH and ready_to_claim:
			msg=key+("    Hear the memory" if board.pearl else "    Take the Ebb Pearl")
		elif nearby in range(6) and not board.pearl:
			msg=key+"    Turn with "+Map.ELEMENTS[g.element] if g.element<2 else "Switch to Fire or Water"
		elif board.pearl:
			h.mark(T.CENTER+T.FERRY+Vector3.UP,-1)
		elif ready_to_claim: h.mark(T.CENTER+T.position_at(T.NORTH)+Vector3.UP*2.54,-1)
		elif g.message_time<.1: msg="Fire and Water turn the mirrors in opposite directions"
	if msg!="":
		var w=h.bold.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+78
		h.band(Vector2(640,533),w,36,h.GLASS)
		h.words(msg,Vector2(640,539),18,h.GOLD)

func compass(h):
	var center=Vector2(1152,427)
	var scale_factor=6.38
	h.circle(center,104,h.GLASS)
	h.rim(center,100,Color("4d7383"),1.4)
	h.words("N",center+Vector2(0,-104),15,h.GOLD,true,h.bold,3)
	for i in range(1,board.path.size()):
		h.line(center+board.path[i-1]*scale_factor,center+board.path[i]*scale_factor,Color("8ffffa"),3)
	for j in 6:
		var p=center+T.LOCATIONS[j]*scale_factor
		h.circle(p,10,h.NIGHT)
		h.rim(p,10,h.GOLD if nearby==j else h.DIM,1.2)
		var angle=[0.,-PI/4,PI/4][board.facets[j]]
		var dir=Vector2(7,0).rotated(angle)
		if board.facets[j]==0: h.circle(p,2,h.PEARL)
		else: h.line(p-dir,p+dir,h.PEARL,2.4)
	for j in 3:
		var p=center+T.LOCATIONS[j+6]*scale_factor
		h.diamond(p,11,h.GOLD if (board.open() if j==2 else board.memories&(1<<j)) else h.DIM)
		h.diamond(p,7,h.NIGHT)
		if (board.memories&(1<<j)) or (j==2 and board.open()): h.star(p,6,h.GOLD)
	var local=g.player.position-T.CENTER
	var anchor=center+Vector2(local.x,local.z)*scale_factor
	h.circle(anchor,7,h.NIGHT)
	h.circle(anchor,5,h.PAPER)
	h.line(anchor,anchor+Vector2.UP.rotated(-g.camera.yaw)*12,h.PAPER,2)
