extends Node3D
## The Lamplighter's Garden. All coordinates share the overworld's origin.
const Map = preload("res://game/chart.gd")
const C = Map.HAVEN
const GOLD = "ffc660"
const INK = "2c3556"
const SEA = "298582"
const POS = [Vector3(-2.75,0,-2.6),Vector3(2.75,0,-2.6),Vector3(2.75,0,2.6),Vector3(-2.75,0,2.6)]
const NAMES = ["Kiln","Pool","Bough","Sail"]
const HINTS = [
	"Feed a spark to the kiln.",
	"Draw water at the pool, then cool the kiln.",
	"Bring rain from the pool. Wake the bough. Kindle its fruit.",
	"Lift a seed at the sail. Root it, water it, then send it skyward."
]
const SONGS = [[0],[1,0],[1,2,0],[3,2,1,3]]
const MEMORY = [
	"Your first spark fell from the ray’s lantern. I caught it in this kiln.",
	"Our bellmakers once ferried rain between the isles on her wings.",
	"The Keeper sealed the winds to save our orchards. The trapped song turned bitter.",
	"You carry the four notes he forgot. Even a broken bell can sing again."
]
var game
var kit
var bridge
var pip
var wings = []
var lamps = []
var blooms = []
var tier = 0
var step = 0
var nearby = -1
var inside = false
var shroud
var memory = 0
var banner = 0.0
var pulse_time = 0.0

func build(g):
	game = g
	kit = g.kit
	bridge = kit.node(self)
	for i in 19:
		var p = Map.garden_path(i/18.0)
		kit.add("box",p-Vector3.UP*.065,Vector3(.54,.14,2.66),"ac5640" if i%2 else "ca7854",0,Vector3(0,0,.16))
		for side in [-1,1]:
			var q = p+Vector3.BACK*side*1.24
			kit.add("box",q,Vector3(.54,.16,.15),GOLD,0,Vector3(0,0,.16))
			if i%3: continue
			kit.add("disc",q+Vector3.UP*.25,Vector3(.16,.65,.16),INK)
			kit.add("bell",q+Vector3.UP*.62,Vector3(.29,.29,.29),"ffb752",1)
			if i>=3: kit.beam("disc",q+Vector3.UP*.39,q+Vector3(-1.55,.14,0),.058,GOLD)
	kit.flush(bridge)
	kit.add("peak",C-Vector3.UP*4.3,Vector3(13,8.5,13),"51557c",0,Vector3(PI,0,0))
	kit.add("disc",C-Vector3.UP*.38,Vector3(13,.76,13),"51ac87",2)
	kit.add("disc",C,Vector3(10.1,.055,10.1),"366876")
	for r in [2.9,9.25,9.8,12.6]:
		kit.add("line",C+Vector3.UP*.04,Vector3(r,.7,r),GOLD)
	for j in 16:
		var a = j*TAU/16
		var d = Vector3.RIGHT.rotated(Vector3.UP,a)
		kit.add("box",C+d*2.89+Vector3.UP*.038,Vector3(2.7,.015,.048),"d09652",0,Vector3(0,a,0))
		kit.add("box",C+d*1.81+Vector3.UP*.051,Vector3(.22,.016,.22),GOLD,0,Vector3(0,a+PI/4,0))
		kit.add("box",C+d*4.35+Vector3.UP*.052,Vector3(.21,.016,.21),"70dfcf",1,Vector3(0,a+PI/4,0))
	for side in [-1,1]:
		var trunk = C+Vector3(3.5,0,5.05*side)
		var fork = trunk+Vector3(.25,2.15,side*.58)
		kit.beam("bell",trunk-Vector3.UP*.32,fork,.67,"73384b",6)
		for k in 4:
			var branch = fork+Vector3(k*.64-.85,1.22+sin(k*3.7)*.61,-side*cos(k*2.3))
			kit.beam("bell",fork-Vector3.UP*.34,branch,.29,"8d4347",6)
			kit.add("bud",branch,Vector3(2.62,1.56,2.47),["ca4263","f76d74","ff9d78","bc3867"][k],6)
			var lamp = branch-Vector3.UP*(1.36+.28*cos(k*8))
			kit.beam("disc",branch,lamp,.033,INK)
			kit.add("bell",lamp,Vector3(.34,.48,.34),"ffb94d",1)
			kit.add("disc",lamp-Vector3.UP*.21,Vector3(.36,.05,.36),INK)
	for j in 32:
		var a = TAU*j/32
		var d = Vector3.RIGHT.rotated(Vector3.UP,a)
		var q = C+d*6.14
		kit.add("stone",q-Vector3.UP*1.51,Vector3(1.33,2.95,1.35),"536284")
		if d.x<-.89: continue
		kit.add("bud",q,Vector3(1.66,.82,1.58),SEA)
		for k in 5:
			var p = q+Vector3.RIGHT.rotated(Vector3.UP,k*2.4)*.48
			kit.add("bud",p+Vector3.UP*(.27+.12*sin(j+k)),Vector3(.39,.54,.36),["ae5489","f98a84","ffcc88"][k%3],3)
	for i in 4:
		var p = C+POS[i]
		kit.add("disc",p+Vector3.UP*.07,Vector3(2,.14,2),INK)
		kit.add("disc",p+Vector3.UP*.14,Vector3(1.78,.08,1.78),SEA)
		kit.add("hoop",p+Vector3.UP*.18,Vector3(1.63,.42,1.63),Map.COLORS[i],1)
		for j in 6:
			var a = TAU*j/6
			var v = Vector3.RIGHT.rotated(Vector3.UP,a)
			kit.add("drop",p+v*.43+Vector3.UP*.32,Vector3(.32,.62,.34),GOLD,0,Vector3(0,a,-.61))
		var orb = kit.node(self,p+Vector3.UP*.97)
		kit.part(orb,"needle",Vector3.UP*.21,Vector3(.61,.48,.61),Map.COLORS[i],1)
		kit.part(orb,"needle",Vector3.DOWN*.21,Vector3(.61,.48,.61),Map.COLORS[i],1,Vector3(PI,0,0))
		lamps.append(orb)
		var b = kit.node(self,C+POS[i].normalized()*5.63)
		for j in 5:
			var a = TAU*j/5
			kit.part(b,"roseleaf",Vector3.UP*.34,Vector3.ONE*1.74,Map.COLORS[i],0,Vector3(-.88,a,0))
		kit.part(b,"bud",Vector3.UP*.9,Vector3.ONE*.55,GOLD,1)
		blooms.append(b)
	kit.flush(self)
	# A copper hoop suspended between the two halves of the old bell.
	var arc = C+Vector3(4.95,2.22,0)
	for r in [3.85,4.32]:
		kit.add("hoop",arc,Vector3(r,.63,r),"bc6644",6,Vector3(0,0,PI/2))
	for j in 12:
		var d = Vector3.UP.rotated(Vector3.RIGHT,TAU*j/12)
		kit.add("bud",arc+d*1.92,Vector3.ONE*.25,GOLD,1)
	for j in 8:
		var a = j*TAU/8
		var d = Vector3.UP.rotated(Vector3.RIGHT,a)
		kit.add("needle",arc+d*1.08,Vector3(.31,.68,.29),GOLD,1,Vector3(a,0,0))
	kit.flush(self)
	shroud = kit.part(self,"orb",arc,Vector3.ONE*1.38,"634c82",0)
	pip = kit.node(self,C+Vector3.UP*1.36)
	kit.part(pip,"orb",Vector3.ZERO,Vector3(.76,.92,.68),INK)
	kit.part(pip,"bell",Vector3.UP*.25,Vector3(.91,.38,.86),"ffb449")
	kit.part(pip,"bud",Vector3.UP*.53,Vector3.ONE*.22,"fff7c5",1)
	for side in [-1,1]:
		kit.part(pip,"orb",Vector3(.136*side,-.077,.304),Vector3(.094,.19,.085),"fffbc9",1)
		var wing = kit.node(pip,Vector3(.21*side,.03,0))
		kit.part(wing,"tidefin",Vector3.ZERO,Vector3.ONE*1.16,"ffbd58",1,Vector3(0,0,-side*.87))
		kit.part(wing,"tidefin",Vector3.ZERO,Vector3.ONE*.82,"fc7476",0,Vector3(0,0,-side*1.9))
		wings.append(wing)

func reset(value):
	tier = clampi(value,0,4)
	step = 0
	memory = 0
	banner = 0.0
	pulse_time = 0.0
	nearby = -1
	inside = false
	refresh()

func refresh():
	bridge.visible = game.opened>0
	for i in 4:
		blooms[i].visible = tier>i
		blooms[i].scale = Vector3.ONE
	shroud.material_override = kit.material("fff7c9" if tier==4 else "634c82",1 if tier==4 else 0)

func tick(dt):
	banner = maxf(0,banner-dt)
	pulse_time = maxf(0,pulse_time-dt)
	bridge.visible = game.opened>0
	var pos = game.player.position
	nearby = -1
	inside = pos.distance_to(C)<6.65
	if not inside:
		step = 0
		banner = 0.0
	if pos.distance_squared_to(C)>900: return
	var t = game.elapsed
	var gap = pos-C
	pip.position.y = C.y+1.31+.13*sin(t*3.4)
	if gap.length()>.18: pip.rotation.y = lerp_angle(pip.rotation.y,atan2(gap.x,gap.z),1-exp(-dt*7))
	pip.rotation.z = .09*sin(3*t)+.18*sin(pulse_time*PI*4)
	pip.position.y += .21*sin(PI*pulse_time)
	wings[0].rotation.y = sin(t*14)*.84
	wings[1].rotation.y = -wings[0].rotation.y
	if gap.length()<1.75: nearby = 4
	for i in 4:
		if pos.distance_to(C+POS[i])<1.47: nearby = i
		lamps[i].rotation.y = t*1.3+i
		lamps[i].position.y = C.y+.95+.12*sin(t*3+i)
		lamps[i].scale = Vector3.ONE*(1.19 if nearby==i else .81)
		blooms[i].rotation.y = t*.33+i
		if i==tier-1:
			var growth = clampf(1.0-pulse_time,0,1)
			blooms[i].scale = Vector3.ONE*(.04+.96*smoothstep(0,.65,growth)+.12*sin(PI*growth))
		if inside:
			var marked = tier<4 and game.chapter>=tier and i in SONGS[tier].slice(0,step)
			lamps[i].position.y += .25 if marked else 0.0

func interact():
	if not inside: return false
	if nearby==4:
		game.spirit.react()
		banner = 0
		if tier<4 and tier<=game.chapter: game.shout("Pip   •   "+HINTS[tier],5)
		elif tier>0:
			game.shout("Pip   •   "+MEMORY[memory%tier],5)
			memory += 1
		return true
	if nearby<0: return true
	if tier>=4 or tier>game.chapter:
		game.shout("The garden sings." if tier==4 else "Find "+Map.ELEMENTS[tier]+" at "+Map.PLACES[tier]+".")
		return true
	if game.element!=nearby:
		game.shout("Match the "+NAMES[nearby].to_lower()+" with "+Map.ELEMENTS[nearby]+".")
		return true
	if SONGS[tier][step]!=nearby:
		step = 0
		game.sound.cue("warn",.82,-14)
		game.shout("Pip   •   "+HINTS[tier],4)
		return true
	banner = 0
	game.spirit.chime_time = .68
	game.sound.cue("chime",.85+.16*step)
	game.battle.pulse(lamps[nearby].position,Map.COLORS[nearby],2.45)
	step += 1
	if step==SONGS[tier].size():
		game.burst(blooms[tier].position+Vector3.UP,Map.COLORS[tier],26,2.8)
		game.shout("Pip   •   "+MEMORY[tier],5)
		tier += 1
		step = 0
		game.heal()
		banner = 4.5
		pulse_time = 1.0
		refresh()
		game.save_game()
	return true

func draw(h):
	var key = "Y" if game.pad else "F"
	h.band(Vector2(640,68),400,88,h.GLASS)
	h.words("Lamplighter’s Garden",Vector2(640,58),23,h.GOLD,true,h.display)
	var access = "D-pad right" if game.pad else "P"
	var line = "All four songs restored   •   "+access+"   Mastery"
	if tier<4:
		line = "Return with "+Map.ELEMENTS[tier]+" from "+Map.PLACES[tier]
		if tier<=game.chapter:
			line = Map.ELEMENTS[tier]+"   /   "+str(step)+" of "+str(SONGS[tier].size())+(" note" if tier==0 else " notes")
	h.words(line,Vector2(640,89),17,h.PAPER)
	if banner>0:
		var label = Map.ELEMENTS[tier-1]+" mastery   •   "+game.mastery.DYES[tier]+" coat   /   "+access
		if game.mastery.available(game,tier-1): label = Map.ELEMENTS[tier-1]+"   •   "+game.mastery.DYES[tier]+"   •   Forge skills ready   /   "+access
		var y = 144-18*smoothstep(3.95,4.5,banner)
		h.band(Vector2(640,y),458,40,h.GLASS)
		h.words(label,Vector2(640,y+6),18,h.GOLD)
	elif step>0:
		var notes = SONGS[tier]
		for n in notes.size():
			var pt = Vector2(640+(n-(notes.size()-1)*.5)*35,132)
			h.circle(pt,16,h.NIGHT)
			if n<step: h.emblem(pt,13,notes[n],Color(Map.COLORS[notes[n]]))
			else: h.diamond(pt,6,h.GOLD if n==step else h.DIM)
	for i in 4:
		var p = lamps[i].position+Vector3.UP*.89
		if game.camera.is_position_behind(p): continue
		var xy = game.camera.unproject_position(p)
		h.words(NAMES[i],xy,17,Color(Map.COLORS[i]),true,h.bold,4)
	if nearby>=0 and (nearby==4 or (tier<4 and tier<=game.chapter)):
		var label = "Speak with Pip" if nearby==4 else "Play the "+NAMES[nearby].to_lower()
		h.band(Vector2(640,535),284,38,h.GLASS)
		if nearby!=4 and game.element!=nearby:
			label = "Attune "+Map.ELEMENTS[nearby]
			key = "RB" if game.pad else str(nearby+1)
		h.words(key+"   "+label,Vector2(640,541),18,h.PAPER)
