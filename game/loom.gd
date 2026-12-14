extends RefCounted
## Constellations are four-bit ports, clockwise from north. The source is west of tile 3.
const Map = preload("res://game/chart.gd")
const GIFTS = ["","Stronger spells","Shorter dash recovery","Healing after each victory"]
const NAMES = ["","The Skylark","The Crown","The Serpent"]
const STARTS = [
	[],
	[3,5,9,12,3,9,5,6,12],
	[6,12,10,3,12,10,9,9,3],
	[9,12,9,12,10,9,6,6,3]]
const DELTAS = [-3,1,3,-1]
var stage = 0
var cells = []
var active = []
var selected = 3
var cursor = 0
var solved = false
var towers = []
var id = -1

func begin(index):
	stage=index
	cells=STARTS[index].duplicate()
	selected=3
	cursor=0
	scan()

func turn(i):
	if solved or i<0 or i>=9: return
	selected=i
	cells[i] = ((cells[i]<<1)&15) | (cells[i]>>3)
	scan()

func scan():
	active.clear()
	solved=false
	if (cells[3]&8)==0: return
	active.append(3)
	var index=0
	while index<active.size():
		var i=active[index]
		index+=1
		for k in 4:
			if not (cells[i] & (1<<k)): continue
			var j=i+DELTAS[k]
			if j<0 or j>8 or j in active: continue
			if (i%3==0 and k==3) or (i%3==2 and k==1): continue
			if cells[j]&(1<<((k+2)%4)): active.append(j)
	solved=5 in active and (cells[5]&2)!=0

func center(i):
	return Vector2(640+(i%3-1)*87,351+(floori(i/3.0)-1)*87)

func locate(p):
	for i in 9:
		if Rect2(center(i)-Vector2.ONE*41,Vector2.ONE*82).has_point(p): return i
	return -1

func paint(hud):
	var gold=hud.GOLD
	var ink=hud.NIGHT
	var color=Color("73faff")
	hud.draw_rect(Rect2(0,0,1280,720),Color("07112ccb"))
	hud.band(Vector2(640,347),784,510,Color("131731eb"),74)
	hud.words(NAMES[stage],Vector2(640,155),40,gold,true,hud.display)
	hud.words("Turn the tiles to send starlight from left to right.",Vector2(640,193),20,hud.PEARL)
	for i in 9:
		var p = center(i)
		var lit = i in active
		var stroke = color if lit else Color("989cb3")
		var square = Rect2(p-Vector2.ONE*41,Vector2.ONE*82)
		hud.draw_rect(square,Color("244361") if lit else Color("2c2e52"))
		if i==selected: hud.draw_rect(square,gold,false,3)
		for k in 4:
			if cells[i]&(1<<k):
				var d = Vector2.UP.rotated(k*PI/2)
				hud.line(p,p+d*43.5,stroke,6)
		hud.circle(p,12,ink)
		hud.rim(p,11,stroke,2)
		hud.star(p,7,stroke)
	for s in [-1,1]:
		var p = Vector2(640+s*186,351)
		var tint = color if s<0 or solved else gold
		hud.line(p,Vector2(640+s*130,351),tint,6)
		hud.circle(p,28,ink)
		hud.rim(p,26,tint,2)
		hud.star(p,19,tint)
	hud.words("Gift    /    "+GIFTS[stage],Vector2(640,524),21,gold)
	var tip = "D-pad   Move      A   Rotate      B   Leave" if hud.game.pad else "Click to rotate    /    Arrows + Enter    /    Esc to leave"
	hud.words(tip,Vector2(640,571),17,hud.DIM)

func build(land):
	var kit = land.kit
	for i in range(1,4):
		var center_at = Map.observatory(i)
		var d = Map.side(i)
		var pts = Map.branch(i)
		var dir = (pts[1]-pts[0]).normalized()
		var length = pts[0].distance_to(pts[1])
		var frame = Basis(Vector3.BACK,dir,Vector3.BACK.cross(dir))
		for j in 23:
			var p=pts[0]+dir*(j+.5)*length/23.0
			kit.add("box",p-Vector3.UP*.127,Vector3(2.99,length/23-.029,.28),"72dee6" if j%3 else "98f7e5",7,frame)
			for s in [-1,1]:
				kit.add("box",p+Vector3.BACK*1.49*s,Vector3(.165,length/23,.12),"f8b450",0,frame)
				if j%4==0:
					var post = p+Vector3.BACK*1.49*s
					kit.add("bell",post,Vector3(.37,1.7,.37),"235386",6)
					kit.add("bud",post+Vector3.UP*.89,Vector3.ONE*.32,"a6fff7",1)
		land.disk(center_at-Vector3.UP*.53,12.77,1.06,"374670")
		land.disk(center_at-Vector3.UP*.61,12.89,.21,"eaba65")
		kit.add("peak",center_at-Vector3.UP*4.1,Vector3(12,7,12),"57426e",0,Vector3(PI,0,0))
		for width in [2.6,3.3,7,8,11,12]:
			kit.add("line",center_at+Vector3.UP*.021,Vector3(width,1,width),"ffd481")
		for j in 12:
			var v = land.unit(j*PI/6)
			if v.dot(d)<-.81: continue
			var p = center_at+v*5.6
			var h = 2.2+sin(j*8.72)*1.13
			kit.add("needle",p+Vector3.UP*h*.5,Vector3(1.4,h,1.4),"5964a4",6)
			kit.add("needle",p+Vector3.UP*(h+.13),Vector3(.68,1.42,.68),"68efde",6)
			land.blocks.append([p,.61])
		var pivot=kit.node(land,center_at+Vector3.UP*1.72)
		for j in 3:
			kit.part(pivot,"line",Vector3.ZERO,Vector3.ONE*(1.8+j*.38),"ffdb6c",1,Vector3(.62,j*1.1,j*.92))
		var core=kit.part(pivot,"orb",Vector3.ZERO,Vector3.ONE*.68,"6bffff",1)
		towers.append([pivot,core])
		land.blocks.append([center_at,.5])
		kit.flush(land)

func tick(g):
	id=-1
	for i in range(1,4):
		var pair=towers[i-1]
		pair[0].rotation.y=g.elapsed*.91
		if g.player.position.distance_to(Map.observatory(i))<2.7 and (g.gifts&(1<<i))==0:
			id=i
