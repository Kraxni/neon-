extends RefCounted
## No two rings alike. Each arena has something let into its floor, worn nearly
## flat, and a few large quiet things standing round it that do not look away.
var w
var hour = 0
var c
var r = 8.0
var high = .074
# Everything let into this floor, drawn as strokes and laid as one sheet.
var ink = preload("res://game/inlay.gd").new()
# Four stones and one dull metal, all taken from the hour itself.
var pale
var plain
var deep
var dark
var gold

func dress(world,index,data):
	w = world
	hour = index
	c = data.center
	r = data.radius
	var path = Color(w.look.path)
	pale = path.lightened(.16).to_html(false)
	plain = path.to_html(false)
	deep = path.lerp(Color(w.look.trim),.5).to_html(false)
	dark = Color(w.look.trim).to_html(false)
	gold = Color("b79c63").lerp(path,.3).to_html(false)
	ink.limit = r*.95
	match data.id:
		"husks1": rings([.34,.62,.88])
		"husks2": rays(12,.86)
		"duel1": strip()
		"bombs2": dial(.7,[2.2])
		"overwinder": dial(.82,[2.2,5.6])
		"sleepers": spiral(2)
		"hushkeeper": moth()
		"gulls": rays(8,.8)
		"rushhour": cross()
		"shadows": moon()
		"evening": star(12)
		"shadow6": cracked()
		"unfiled": days(false)
		"noon7": star(16)
		"almanac": days(true)
		"toast0": rings([.2,.5,.8])
		"brunch0": petals(10)
		"boiler1": three()
		"shift1": waves()
		"margin2": roots()
		"stacks2": petals(14)
		"vane3": star(8)
		"gale3": spiral(3)
		"dark4": lights(12)
		"vigil4": orbits()
		"paper5": figures()
		"fold5": rays(16,.9)
		"tempo6": swing()
		"parade6": seventh()
		"deck3": deck(3)
		"lift6": deck(0)
		_: if String(data.id).begins_with("gap"): crack()
	ink.lay(w,c+Vector3.UP*(.014 if data.has("deck") else high))

# --- Floor ----------------------------------------------------------------

func at(a,d): return Vector2(sin(a),cos(a))*d

# Twelve strokes, or as many as there are, standing on a circle.
func strokes(n,d,long,wide,tint,metal=false,middle=Vector2.ZERO,every=3):
	for i in n:
		var big = i%every==0
		ink.blade(middle+at(TAU*i/n,d-(long if big else long*.5)),middle+at(TAU*i/n,d),wide if big else wide*.6,tint,metal,.78)

# The floor of something that travels: rings, hours, and the sign of what moves it.
func deck(kind):
	for k in [.33,.6,.9]:
		ink.ring(r*k,.06,dark)
		ink.ring(r*k+.16,.018,gold,true)
	strokes(12,r*.87,1.5,.10,gold,true)
	ink.sign_(kind,Vector2.ZERO,r*.2,gold)

# What has cracked and been mended with something better than stone.
func vein(from,turn,steps,wide,metal=true,seed=0.0):
	var way = [from]
	var a = turn
	for i in steps:
		a += .62*sin(i*2.7+seed*1.9)
		way.append(way[-1]+Vector2.from_angle(a)*(.72+.2*sin(i*1.7+seed)))
	ink.curve(way,[wide,.008],gold if metal else dark,metal,5)
	return way

# --- Onlookers ------------------------------------------------------------

func seat(angle,reach,piece,size,drop=0.0,twist=0.0):
	# An islet of its own, unless the way on or a side path needs the room.
	var d = Vector3(sin(angle),0,cos(angle))
	var p = c+d*(r+reach)-Vector3.UP*drop
	for plat in w.plats:
		if plat.p==c: continue
		var gap = plat.p-p
		if Vector2(gap.x,gap.z).length()<size*1.5+maxf(plat.size.x,plat.size.y)+plat.travel.length()+absf(plat.orbit)+.8 and absf(gap.y)<9: return null
	w.kit.add(w.land+"IsleF",p-Vector3.UP*.1,Vector3(size*1.5,size*1.7,size*1.5),"ffffff",40,Vector3(0,angle*3,0))
	var yaw = angle+PI+twist
	if piece!="": w.kit.add(w.land+piece,p,Vector3.ONE*size,"ffffff",40,Vector3(0,yaw,0))
	return p

func crowd(list,from=.62,to=5.66,reach=3.4,drop=.4):
	# Pieces in a horseshoe, open towards the way in.
	for i in list.size():
		var t = lerpf(from,to,(i+.5)/list.size())
		if absf(angle_difference(t,PI))<.3: continue
		seat(t,reach+list[i][1]*1.1+.8*(i%2),list[i][0],list[i][1],drop+.5*(i%3))

# Four large ones and four small, never the same four in the same places.
func watchers(turn):
	var list = []
	for i in 8: list.append(["Far%d"%((i/2+turn)%4),.95+.12*((i+turn)%3)] if i%2 else ["Decor%d"%((i*2+turn)%6),1.9+.2*(turn%2)])
	crowd(list)

# --- What is let into the stone --------------------------------------------

func rings(list):
	for k in list.size():
		ink.ring(r*list[k],.15 if k%2 else .24,deep if k%2 else dark)
		ink.ring(r*list[k]+(.26 if k%2 else .36),.022,gold,true)
	strokes(24,r*list[-1]-.42,.62,.055,dark,false,Vector2.ZERO,2)
	watchers(0)

func rays(n,far):
	for i in n:
		if i%2: ink.blade(at(TAU*i/n,r*.2),at(TAU*i/n,r*far),.26,dark,false,.62)
		else: ink.blade(at(TAU*i/n,r*.27),at(TAU*i/n,r*(far-.12)),.075,gold,true,.5)
	ink.ring(r*.16,.05,gold,true)
	ink.ring(r*.2,.018,gold,true)
	ink.ring(r*far+.1,.03,dark)
	watchers(1)

func strip():
	# Two people have walked up and down this one until it shows.
	var l = r*.66
	var s = 1.5
	for k in [[s,.075,dark,false],[s+.2,.02,gold,true]]:
		var way = []
		for i in 25: way.append(Vector2(cos(PI*i/24.0)*k[0],l+sin(PI*i/24.0)*k[0]*.8))
		for i in 25: way.append(Vector2(-cos(PI*i/24.0)*k[0],-l-sin(PI*i/24.0)*k[0]*.8))
		way.append(way[0])
		ink.stroke(way,k[1],k[2],k[3],true)
	ink.stroke([Vector2(-s+.2,0),Vector2(s-.2,0)],.03,gold,true)
	for e in [-1,1]:
		ink.stroke([Vector2(-s+.3,e*l*.5),Vector2(s-.3,e*l*.5)],.05,dark)
		ink.blade(Vector2(0,e*l*.62),Vector2(0,e*(l+.7)),.10,gold,true,.3)
	watchers(2)

# Twelve strokes and as many hands as are left.
func dial(size,hands):
	strokes(12,r*size+.55,1.5,.13,dark)
	ink.ring(r*(size+.12),.045,gold,true)
	ink.ring(r*(size+.12)-.16,.016,gold,true)
	ink.ring(r*.115,.05,dark)
	ink.dot(Vector2.ZERO,.16,gold,true)
	for k in hands.size():
		var a = hands[k]
		ink.blade(at(a+PI,r*.13),at(a,r*(size-.16-.22*k)),.11 if k==0 else .20,gold if k==0 else dark,k==0,.24)
	watchers(3)

func spiral(arms):
	for a in arms:
		for k in 2:
			var way = []
			var wide = []
			for i in 61:
				var t = (i+1)/61.0
				way.append(at(TAU*a/arms+t*4.6+k*.10,r*.9*t))
				wide.append(lerpf(.02,.20,sin(t*PI*.62)) if k==0 else .014+.012*t)
			ink.stroke(way,wide,[deep,dark,deep][a] if k==0 else gold,k==1)
	watchers(1)

func moth():
	# Seen from above it is a pair of wings.
	for s in [-1,1]:
		for k in 5:
			var way = []
			var wide = []
			for i in 25:
				var a = lerpf(.36,2.85,i/24.0)
				way.append(at(s*a,r*(.24+.15*k)*(1.0-.26*absf(a-1.15))))
				wide.append(.012+(.10 if k%2==0 else .03)*sin(PI*i/24.0))
			ink.stroke(way,wide,dark if k%2==0 else gold,k%2==1)
		for k in 4: ink.blade(at(s*(.7+.42*k),r*.2),at(s*(.7+.42*k),r*(.74-.08*absf(k-1.2))),.035,deep,false,.6)
		ink.ring(r*.085,.03,gold,true,at(s*1.12,r*.52))
		ink.dot(at(s*1.12,r*.52),r*.04,dark)
		ink.curve([Vector2(0,-2.4),Vector2(s*.5,-3.1),Vector2(s*1.3,-3.5)],[.04,.01],dark)
	ink.blade(Vector2(0,-2.5),Vector2(0,3.0),.24,gold,true,.3)
	watchers(2)

func cross():
	for turn in [.42,-1.1]:
		var d = Vector2.from_angle(turn)
		var o = d.orthogonal()
		for s in [-1,0,1]: ink.stroke([-d*r*.92+o*s*.44,d*r*.92+o*s*.44],.11 if s==0 else .024,dark if s==0 else gold,s!=0)
		for i in range(-3,4):
			if i!=0: ink.blade(d*i*r*.25-o*.78,d*i*r*.25+o*.78,.05,dark,false,.5)
	ink.ring(1.05,.05,gold,true)
	watchers(0)

func moon():
	# Whatever a big disc covers and a smaller one does not.
	var big = r*.62
	var way = []
	var wide = []
	for i in 49:
		var a = lerpf(-2.5,2.5,i/48.0)-1.9
		var fat = r*.17*pow(cos((i/48.0-.5)*PI),1.3)
		way.append(at(a,big-fat))
		wide.append(maxf(.01,fat))
	ink.stroke(way,wide,pale)
	ink.ring(big+.12,.022,gold,true)
	for i in 23:
		var q = at(i*2.4,r*(.30+.60*fposmod(i*.618,1.0)))
		if absf(q.length()-big)<.55 or q.distance_to(at(-1.9,big*.7))<r*.32: continue
		var k = .16+.10*(i%3)
		ink.blade(q-Vector2(0,k),q+Vector2(0,k),.03,gold,true,.5)
		ink.blade(q-Vector2(k*.7,0),q+Vector2(k*.7,0),.03,gold,true,.5)
	watchers(1)

func star(points):
	for i in points:
		var long = i%2==0
		ink.blade(at(TAU*i/points,r*.15),at(TAU*i/points,r*(.86 if long else .56)),(.36 if points<12 else .27) if long else .10,dark if long else gold,not long,.22)
	ink.ring(r*.12,.045,gold,true)
	ink.ring(r*.89,.05,dark)
	ink.ring(r*.89-.2,.016,gold,true)
	watchers(2)

func cracked():
	for a in 7:
		var way = vein(at(a,.2),TAU*a/7+.3,9,.075,true,a)
		vein(way[3],TAU*a/7+1.2,4,.035,true,a+3.0)
		vein(way[5],TAU*a/7-.7,3,.03,true,a+5.0)
	watchers(3)

# Squares, seven to a row. One of them has been walked round for years.
func days(found):
	var cell = r*.235
	var o = Vector2(0,.35)
	for i in range(-3,5):
		var x = (i-.5)*cell
		ink.stroke([o+Vector2(x,-2.5*cell),o+Vector2(x,2.5*cell)],.028,gold,true)
	for j in range(-2,4):
		var y = (j-.5)*cell
		ink.stroke([o+Vector2(-3.5*cell,y),o+Vector2(3.5*cell,y)],.028,gold,true)
	for i in range(-3,4):
		for j in range(-2,3):
			var q = o+Vector2(i,j)*cell
			if i==-1 and j==0: continue
			if (i*5+j*3)%7==2 and not found: ink.blade(q-Vector2(cell,cell)*.3,q+Vector2(cell,cell)*.3,.05,dark,false,.5)
			else: ink.dot(q+Vector2(-.3,-.3)*cell,.055,dark)
	var one = o+Vector2(-cell,0)
	if found:
		# Somebody went round it twice, and did not lift the pen.
		var way = []
		for i in 58: way.append(one+at(.5+i*.22,cell*(.385-.0022*i+.012*sin(i*.55))))
		ink.stroke(way,[.050,.018],gold,true)
		ink.dot(one,.09,gold,true)
	else: ink.stroke([one-Vector2(cell*.36,0),one+Vector2(cell*.36,0)],cell*.36,dark)
	watchers(0)

func petals(n):
	for k in 2:
		var m = n if k==0 else n/2
		var far = r*(.84 if k==0 else .5)
		for i in m:
			var a = TAU*(i+.5*k)/m
			for s in [-1,1]:
				var way = []
				for j in 19:
					var t = j/18.0
					way.append(at(a+s*(PI/m)*.92*pow(sin(PI*pow(t,.8)),.8),lerpf(r*.17,far,t)))
				ink.stroke(way,.045 if k==0 else .022,dark if k==0 else gold,k==1)
			if k==0: ink.blade(at(a,r*.3),at(a,far-.5),.03,deep,false,.4)
	ink.ring(r*.15,.04,gold,true)
	ink.ring(r*.9,.05,dark)
	watchers(2)

func three():
	for k in 3:
		var a = TAU*k/3+PI
		var q = at(a,r*.45)
		ink.ring(r*.31,.05,dark,false,q)
		ink.ring(r*.31-.15,.016,gold,true,q)
		strokes(12,r*.27,.42,.05,gold,true,q)
		ink.blade(q-at(.9+k,.3),q+at(.9+k,r*.2),.09,dark,false,.25)
		ink.blade(q-at(3.4-k,.3),q+at(3.4-k,r*.14),.12,dark,false,.25)
	ink.ring(r*.88,.03,gold,true)
	watchers(1)

func waves():
	for j in range(-7,8):
		var z = j*r*.115
		var half = sqrt(maxf(0,pow(r*.86,2)-z*z))
		if half<1.5: continue
		var way = []
		var wide = []
		for i in 65:
			var x = lerpf(-half,half,i/64.0)
			way.append(Vector2(x,z+.30*sin(x*.8+j*1.3)))
			wide.append((.10 if j%2==0 else .026)*pow(sin(PI*i/64.0),.5)+.004)
		ink.stroke(way,wide,dark if j%2==0 else gold,j%2!=0)
	watchers(3)

func roots():
	for a in 9:
		var way = [at(TAU*a/9,.75)]
		var turn = PI/2-TAU*a/9
		for i in 9:
			turn += .36*sin(i*1.3+a*2.1)
			way.append(way[-1]+Vector2.from_angle(turn)*r*.092)
		ink.curve(way,[.20,.012],dark if a%2 else deep)
		for i in [3,5]: ink.curve([way[i],way[i]+Vector2.from_angle(turn+.8)*.6,way[i]+Vector2.from_angle(turn+.5)*1.3],[.07,.008],dark)
	ink.ring(.72,.05,gold,true)
	ink.ring(.92,.016,gold,true)
	watchers(0)

func lights(n):
	ink.ring(r*.68,.03,dark)
	for i in n:
		var q = at(TAU*i/n,r*.68)
		ink.dot(q,.5,dark)
		ink.ring(.56,.022,gold,true,q)
		ink.dot(q,.15,gold if i%3 else plain,i%3!=0)
	ink.ring(r*.3,.10,dark)
	ink.ring(r*.3+.22,.016,gold,true)
	strokes(n,r*.55,.7,.05,deep)
	watchers(2)

func orbits():
	for k in 4: ink.ring(r*(.24+.2*k),.024 if k%2 else .045,gold if k%2 else dark,k%2==1)
	for k in 4:
		var q = at(1.1+k*1.9,r*(.24+.2*k))
		ink.dot(q,[.30,.42,.36,.5][k],dark if k%2 else gold,k%2==0)
		ink.ring([.30,.42,.36,.5][k]+.14,.018,gold,true,q)
	ink.dot(Vector2.ZERO,.34,gold,true)
	watchers(1)

func figures():
	# The same person, all the way round.
	for i in 14:
		var a = TAU*i/14
		var one = i==5
		ink.dot(at(a,r*.86),.19,gold if one else dark,one)
		ink.blade(at(a,r*.86-.3),at(a,r*.86-1.9),.26,gold if one else dark,one,.2)
	ink.ring(r*.2,.03,gold,true)
	ink.ring(r*.93-.1,.03,dark)
	watchers(3)

func swing():
	# Where a weight has worn a groove, left and right, for years.
	var top = Vector2(0,-r*.86)
	for k in 3: ink.arc(r*(1.22-.09*k),-.62+.05*k,.62-.05*k,[.16,.03,.018][k],dark if k==0 else gold,k>0,top)
	ink.blade(top,top+at(.36,r*1.1),.06,gold,true,.9)
	ink.dot(top+at(.36,r*1.13),.42,dark)
	ink.ring(.5,.025,gold,true,top+at(.36,r*1.13))
	for i in range(-6,7): ink.blade(top+at(i*.095,r*1.34),top+at(i*.095,r*(1.42 if i%3 else 1.5)),.045,dark,false,.4)
	ink.ring(r*.9,.04,dark)
	watchers(0)

func seventh():
	# Seven slices. One is bare.
	for i in 7:
		var a = TAU*(i-.5)/7
		ink.blade(at(a,r*.16),at(a,r*.86),.07,gold,true,.5)
		if i==6: continue
		for k in 4: ink.arc(r*(.32+.15*k),TAU*(i-.42)/7,TAU*(i+.42)/7,[.05,.02,.08,.02][k],dark if k%2==0 else deep)
	ink.ring(r*.12,.045,gold,true)
	ink.ring(r*.89,.045,dark)
	watchers(2)

func crack():
	# Between the minutes: a floor that never quite joined up.
	var way = []
	for k in 9: way.append(Vector2(sin(k*2.1)*.7,(k-4)/4.5*r*.9))
	ink.curve(way,.042,gold,true)
	for k in [1,3,5,7]: ink.curve([way[k],way[k]+Vector2(.9*(1 if k%4==1 else -1),.35),way[k]+Vector2(2.0*(1 if k%4==1 else -1),.2+.3*sin(k))],[.030,.006],gold,true)
	crowd([["Decor0",1.6],["Decor1",1.7],["Decor2",1.7],["Decor3",1.6]],.9,5.38,2.2,.5)
