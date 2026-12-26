extends RefCounted
## No two rings alike. Each arena has something let into its floor, worn nearly
## flat, and a few large quiet things standing round it that do not look away.
var w
var hour = 0
var c
var r = 8.0
var high = .055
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
		_: if String(data.id).begins_with("gap"): crack()

# --- Floor ----------------------------------------------------------------

func tile(x,z,sx,sz,tint,yaw=0.0):
	if Vector2(x,z).length()+maxf(sx,sz)*.5>r*.93: return
	w.put("Tile",c+Vector3(x,high,z),Vector3(sx,.45,sz),tint,yaw)

func polar(a,d,wide,deep,tint): tile(sin(a)*d,cos(a)*d,wide,deep,tint,a)

func band(d,n,deep,tints,turn=0.0):
	for i in n: polar(TAU*(i+turn)/n,d,TAU*d/n*.93,deep,tints[i%tints.size()])

func grid(step,choose):
	var n = int(r/step)
	for i in range(-n,n+1):
		for j in range(-n,n+1):
			var tint = choose.call(i,j)
			if tint!="": tile(i*step,j*step,step*.93,step*.93,tint)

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

func rings(at):
	for k in at.size(): band(r*at[k],int(r*at[k]*4.4),.34 if k%2 else .62,[plain,deep] if k%2 else [deep,dark,deep])
	watchers(0)

func rays(n,far):
	for i in n:
		for k in 5: polar(TAU*i/n,r*(.2+(far-.2)*(k+.5)/5),lerpf(.18,.7,k/4.0)*(1.0 if i%2 else .55),r*(far-.2)/5*.94,deep if i%2 else dark)
	band(r*.13,7,.6,[gold])
	watchers(1)

func strip():
	# Two people have walked up and down this one until it shows.
	for i in range(-7,8): tile(0,i*1.12,2.9,1.04,plain if i%2 else pale)
	for s in [-1,1]:
		for i in range(-6,7): tile(s*1.75,i*1.12,.2,1.0,dark)
	for i in [-3,3]: tile(0,i*1.12+.02,3.1,.14,gold)
	watchers(2)

# Twelve strokes and as many hands as are left.
func dial(size,hands):
	for i in 12: polar(TAU*i/12,r*size,.5 if i%3==0 else .26,1.5 if i%3==0 else .85,gold if i%3==0 else dark)
	band(r*(size+.12),64,.2,[deep])
	band(r*.12,8,.6,[dark])
	for k in hands.size():
		for i in 4: polar(hands[k],r*.2+i*(.95-.25*k),lerpf(.55,.2,i/3.0),.9-.24*k,dark)
	watchers(3)

func spiral(arms):
	for a in arms:
		for i in 26:
			var t = (i+1)/26.0
			polar(TAU*a/arms+t*4.6,r*.86*t,.34+.5*t,.5,[plain,deep,dark][a])
	watchers(1)

func moth():
	# Seen from above it is a pair of wings.
	for s in [-1,1]:
		for k in 4:
			for i in 9:
				var a = lerpf(.5,2.7,i/8.0)
				var d = r*(.26+.17*k)*(1.0-.22*absf(a-1.2))
				tile(s*sin(a)*d,cos(a)*d,.8,.4,[dark,plain,deep,dark][k],s*a)
		band(.1,1,.2,[gold])
	for i in range(-3,4): tile(0,i*.8,.36,.72,gold if i%2 else dark)
	watchers(2)

func cross():
	for turn in [.42,-1.1]:
		for i in range(-9,10):
			var p = Vector2.from_angle(turn)*i*1.05
			tile(p.x,p.y,.26,1.7,dark,-turn)
			for s in [-1,1]:
				var q = p+Vector2.from_angle(turn).orthogonal()*s*.62
				tile(q.x,q.y,1.06,.14,plain,-turn)
	watchers(0)

func moon():
	# Whatever a big disc covers and a smaller one does not.
	grid(.62,func(i,j):
		var p = Vector2(i,j)*.62
		if p.length()<r*.66 and p.distance_to(Vector2(r*.3,-r*.12))>r*.52: return pale if (i*7+j*3)%5 else plain
		return deep if (i*13+j*29)%23==0 else "")
	watchers(1)

func star(points):
	for i in points:
		var long = i%2==0
		for k in 6: polar(TAU*i/points,r*(.18+(.68 if long else .4)*(k+.5)/6),lerpf(.8,.12,(k+.5)/6),r*(.68 if long else .4)/6*.95,plain if long else dark)
	band(r*.88,60,.2,[deep])
	band(r*.1,6,.5,[gold])
	watchers(2)

func cracked():
	for a in 7:
		var p = Vector2.ZERO
		var turn = TAU*a/7+.3
		for i in 9:
			tile(p.x,p.y,.10+.05*(i%2),.98,dark,PI/2-turn)
			turn += .55*sin(i*2.7+a*1.9)
			p += Vector2.from_angle(turn)*.94
	watchers(3)

# Squares, seven to a row. One of them has been walked round for years.
func days(found):
	var cell = r*.235
	for i in range(-3,4):
		for j in range(-2,3):
			if (i*5+j*3)%7==2 and not found: continue
			tile(i*cell,j*cell+.35,cell*.93,cell*.93,plain if posmod(i+j,2) else deep)
	high += .03
	tile(-cell,.35,cell*.8,cell*.8,dark if not found else gold)
	high -= .03
	watchers(0)

func petals(n):
	for i in n:
		for k in 5: polar(TAU*i/n,r*(.26+.12*k),TAU*r*.5/n*sin((k+.6)/5.2*PI)*.8,r*.11,deep if (i+k)%2 else plain)
	band(r*.88,50,.2,[dark])
	watchers(2)

func three():
	for k in 3:
		var a = TAU*k/3+PI
		var q = Vector2(sin(a),cos(a))*r*.45
		for i in 12: tile(q.x+sin(TAU*i/12)*r*.25,q.y+cos(TAU*i/12)*r*.25,.6,.22,gold if i%3==0 else dark,TAU*i/12)
		for i in 3: tile(q.x+sin(.9+k)*(.3+i*.5),q.y+cos(.9+k)*(.3+i*.5),.18,.5,dark,.9+k)
	watchers(1)

func waves():
	for j in range(-6,7):
		for i in range(-9,10): tile(i*.8,j*1.15+.34*sin(i*.8+j*1.3),.8,.2 if j%2 else .36,deep if j%2 else plain,-.27*cos(i*.8+j*1.3))
	watchers(3)

func roots():
	for a in 9:
		var p = Vector2.from_angle(TAU*a/9+.2)*.9
		var turn = TAU*a/9+.2
		for i in 10:
			tile(p.x,p.y,lerpf(.44,.1,i/9.0),.8,dark if a%2 else deep,PI/2-turn)
			turn += .34*sin(i*1.3+a*2.1)
			p += Vector2.from_angle(turn)*.74
	band(.7,7,.7,[gold])
	watchers(0)

func lights(n):
	for i in n:
		var a = TAU*i/n
		for k in 6: tile(sin(a)*r*.68+sin(k*TAU/6)*.44,cos(a)*r*.68+cos(k*TAU/6)*.44,.44,.2,dark,k*TAU/6)
		tile(sin(a)*r*.68,cos(a)*r*.68,.3,.3,gold if i%3 else plain,a)
	band(r*.3,16,.24,[deep])
	watchers(2)

func orbits():
	for k in 4: band(r*(.24+.2*k),[14,28,42,56][k],.12,[deep])
	for k in 4:
		var a = 1.1+k*1.9
		for i in 6: tile(sin(a)*r*(.24+.2*k)+sin(i*TAU/6)*.34,cos(a)*r*(.24+.2*k)+cos(i*TAU/6)*.34,.42,.42,[gold,plain,dark,pale][k],i*TAU/6)
	watchers(1)

func figures():
	# The same person, all the way round.
	for i in 14:
		var a = TAU*i/14
		polar(a,r*.84,.34,.34,dark if i!=5 else gold)
		for k in 3: polar(a,r*.84-.5-k*.4,.34+.14*k,.38,dark if i!=5 else gold)
	band(r*.2,9,.3,[deep])
	watchers(3)

func swing():
	# Where a weight has worn a groove, left and right, for years.
	for i in range(-12,13):
		var a = PI+i*.055
		for k in 2: tile(sin(a)*r*1.1,cos(a)*r*1.1+r*.62-k*.5,.46,.44,dark if k else deep,a)
	for i in range(-6,7): tile(i*.95,-r*.3,.1,.8 if i%3 else 1.5,gold if i%3==0 else plain)
	band(r*.87,48,.2,[dark])
	watchers(0)

func seventh():
	# Seven slices. One is bare.
	for i in 6:
		var a = TAU*i/7
		for k in 5: polar(a,r*(.2+.155*k),TAU*r*(.2+.155*k)/7*.86,r*.14,[deep,plain,dark][i%3])
	band(r*.1,6,.6,[gold])
	watchers(2)

func crack():
	# Between the minutes: a floor that never quite joined up.
	for k in 9:
		var t = (k-4)/4.5
		tile(sin(k*2.1)*.7,t*r*.82,.4-.24*absf(t),1.5,pale,.4*(1 if k%2 else -1))
	crowd([["Decor0",1.6],["Decor1",1.7],["Decor2",1.7],["Decor3",1.6]],.9,5.38,2.2,.5)
