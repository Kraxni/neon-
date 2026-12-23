extends RefCounted
## The route uses the same handedness as the world. A marker rotates with the camera.
const Map = preload("res://game/chart.gd")
const POINTS = [Vector2(682,550),Vector2(546,446),Vector2(705,342),Vector2(549,238),Vector2(669,134)]
const REEF = Color("274466")
const STARS = Color("8bf5f5")
const ENTRY = Color("172341")

static func draw(hud,g):
	hud.draw_rect(Rect2(0,0,1280,720),Color("0c1232f5"))
	hud.words("The Bellwake Isles",Vector2(640,65),35,hud.PAPER,true,hud.display)
	for i in 4:
		var c = hud.GOLD if i<g.opened else REEF
		hud.draw_dashed_line(POINTS[i],POINTS[i+1],c,3,7)
		if i==0: continue
		var p = POINTS[i]
		var s = Map.side(i).x
		var a = p+Vector2(s*199,0)
		var lit = g.gifts&(1<<i)!=0
		var light = hud.GOLD if lit else STARS if i<=g.chapter else REEF
		hud.line(p,a,light,2)
		hud.circle(a,26,ENTRY)
		hud.rim(a,25,light,2)
		hud.star(a,18,light)
		var msg = a+Vector2(s*134,0)
		hud.words(g.loom.NAMES[i],msg-Vector2(0,1),20,hud.PAPER,true,hud.display)
		hud.words(g.loom.GIFTS[i] if lit else "Observatory",msg+Vector2(0,22),15,light)
	for i in 5:
		var p = POINTS[i]
		var c = Color(Map.COLORS[i]) if i<4 else hud.GOLD
		var visited = i<=g.chapter
		var color = c if visited else REEF
		var s = 1 if i%2 else -1
		hud.circle(p,36,ENTRY)
		if i==g.slot:
			hud.rim(p,42,hud.GOLD,2)
			hud.diamond(p+Vector2(-s*42,0),7,hud.GOLD)
		hud.rim(p,34,color,3)
		if i==4: hud.star(p,25,color)
		else: hud.emblem(p,24,i,color)
		var label = p+Vector2(s*170,0)
		hud.words(Map.PLACES[i],label,20,hud.GOLD if g.slot==i else hud.PEARL if visited else hud.DIM,true,hud.display)
		for k in 4:
			var q=label+Vector2(19*(k-1.5),19)
			hud.diamond(q,7,hud.GOLD if g.has_seed(4*i+k) else REEF)
		hud.hitboxes.append(Rect2(Vector2(minf(p.x,label.x)-76,p.y-41),Vector2(322,82)))
	if g.opened>0:
		var east = POINTS[0]+Vector2(179,0)
		hud.line(POINTS[0]+Vector2(42,0),east,hud.GOLD,2)
		hud.circle(east,22,ENTRY)
		hud.star(east,16,hud.GOLD)
		if g.garden.tier>0:
			hud.hitboxes.append(Rect2(east-Vector2(34,36),Vector2(242,72)))
			if g.slot==5: hud.rim(east,30,hud.GOLD,3)
		hud.words("East garden",east+Vector2(116,-2),20,hud.PAPER,true,hud.display)
		hud.words("%d / 4 flowers"%g.garden.tier,east+Vector2(116,21),16,STARS)
		if g.garden.tier==0: hud.hitboxes.append(Rect2())
		var west = Vector2(365,550)
		var color = hud.GOLD if g.hollow.progress>0 else REEF
		hud.draw_dashed_line(west,west+Vector2(51,0),color,3,6)
		hud.circle(west,22,ENTRY)
		hud.emblem(west,16,0,Color("ff9b66"))
		if g.hollow.progress>0:
			hud.hitboxes.append(Rect2(west-Vector2(257,36),Vector2(292,72)))
			if g.slot==6: hud.rim(west,30,hud.GOLD,3)
		hud.words("Cinderhollow",west-Vector2(133,2),20,hud.PAPER,true,hud.display)
		var label = "Burn the west vines" if g.hollow.progress==0 else ("%d / 5   •   "%g.hollow.progress+("Opal found" if g.hollow.opal else "Opal hidden"))
		hud.words(label,west+Vector2(-133,21),16,STARS)
	var deep=Vector2(929,446)
	if g.opened>1 and g.chapter>=1:
		hud.draw_dashed_line(deep-Vector2(73,0),deep,hud.GOLD if g.archive.board.visited else REEF,3,7)
		hud.circle(deep,24,ENTRY)
		hud.rim(deep,24,STARS,2)
		hud.emblem(deep,15,1,STARS)
		if g.slot==7: hud.rim(deep,31,hud.GOLD,3)
		hud.words("Drowned Archive",deep+Vector2(139,0),19,hud.PAPER,true,hud.display)
		var detail="Dive at the east bath" if not g.archive.board.visited else g.archive.task()
		hud.words(detail,deep+Vector2(139,23),15,STARS)
		if g.archive.board.visited: hud.hitboxes.append(Rect2(deep-Vector2(38,39),Vector2(299,78)))
	var point = POINTS[g.stage]
	var delta = g.player.position-Map.CENTERS[g.stage]
	if g.archive.inside: point=deep
	elif g.hollow.inside: point=Vector2(365,550)
	elif g.garden.inside: point.x+=179
	elif g.stage in [1,2,3] and delta.dot(Map.side(g.stage))>Map.RADII[g.stage]:
		point.x+=Map.side(g.stage).x*199
	else: point+=Vector2(delta.x,delta.z)*1.85
	var angle=-g.camera.yaw
	var pts=PackedVector2Array()
	for v in [Vector2(0,-13),Vector2(10,10),Vector2(0,6),Vector2(-10,10)]: pts.append(point+v.rotated(angle))
	hud.circle(point,14,hud.NIGHT)
	hud.draw_colored_polygon(pts,hud.PEARL)
	var prompt="Choose a restored island to travel" if g.quiet else "Travel opens when the husks are gone"
	if g.slot==7: prompt="Return to the Drowned Archive" if g.quiet else "Clear the husks to dive"
	elif g.slot==1 and g.archive.board.visited and g.quiet: prompt="Right   /   Select the Drowned Archive"
	elif g.slot==6:
		prompt = "Travel to Brin’s forge" if g.quiet else "Clear the husks to return to Brin"
	elif g.slot==5:
		prompt = "Travel to Pip’s garden" if g.quiet else "Clear the husks to return to Pip"
	elif g.slot>g.chapter: prompt="Visit this island to unlock travel"
	elif g.slot==0 and g.hollow.progress>0 and g.quiet: prompt="Left   /   Select Cinderhollow"+("       Right   /   East garden" if g.garden.tier>0 else "")
	elif g.slot==0 and g.garden.tier>0 and g.quiet: prompt="Right   /   Select Pip’s garden"
	hud.words(prompt,Vector2(640,627),19,hud.GOLD)
	hud.words("D-pad    Select      /      A    Travel      /      B    Close" if g.pad else "Arrows    Select      /      Enter    Travel      /      V    Close",Vector2(640,672),17,hud.DIM)
