extends RefCounted
## A champion's phrase, written out under its name: one small card for each
## move, in the order it plays them, and a star where it runs out of breath.
## A card stays blank until the move has been seen once. After that it is
## known, even on the next try, so losing teaches something.
const Guardian = preload("res://game/guardian.gd")
const Map = preload("res://game/chart.gd")
const TILE = 34.0
const STEP = 41.0
const DODGE = Color("ff6a6a")
const LEAP = Color("62d8ff")
const OPEN = Color("ffe08a")

static func paint(h,boss,y):
	var actor = boss.guardian
	var phrase = actor.phrase()
	var n = phrase.size()
	var x = 640-STEP*n*.5
	h.band(Vector2(640,y),STEP*(n+1)+18,TILE+14,h.NIGHT,14)
	var open = actor.open_now() or boss.dazed>0
	# The one being played, or the one coming next while it catches its breath.
	var busy = boss.state in ["tell","charge"] or boss.release>0 or boss.game.saga.turns.held[0]
	var now = clampi(actor.bar-1 if busy and actor.bar>0 else actor.bar,0,n)
	for i in n+1:
		var p = Vector2(x+STEP*i,y)
		var live = (open and i==n) or (not open and i==now and not actor.watching)
		var past = not open and i<now
		var tone = OPEN if i==n else (LEAP if phrase[i] in Guardian.LOW else DODGE)
		var known = i==n or actor.knows(boss.phase,i)
		var r = TILE*.5+(2.5+1.2*sin(Time.get_ticks_msec()*.009) if live else 0.0)
		if live: h.band(p,r*2+7,r*2+7,h.PAPER,9)
		h.band(p,r*2,r*2,tone if known else Color("4b4954"),7)
		h.band(p,r*2-5,r*2-5,h.NIGHT.lerp(tone,.30 if live else .13) if known else Color("24232d"),6)
		var ink = h.PAPER if live else (tone.lerp(Color.WHITE,.45) if known else Color("8c8a96"))
		if past: ink.a = .38
		if i==n: h.star(p,11,ink)
		elif known: icon(h,phrase[i],p,ink)
		else: h.words("?",p+Vector2(0,7),20,ink,true,h.bold)
	if open:
		# How long the opening lasts.
		var left = clampf(actor.winded/maxf(.01,actor.winded_full),0,1) if actor.open_now() else clampf(boss.dazed/3.4,0,1)
		var w = STEP*(n+1)
		h.draw_rect(Rect2(Vector2(640-w*.5,y+TILE*.5+9),Vector2(w,5)),h.NIGHT)
		h.draw_rect(Rect2(Vector2(640-w*.5,y+TILE*.5+9),Vector2(w*left,5)),OPEN)

static func icon(h,move,p,c):
	match move:
		Guardian.RUSH:
			for k in 2: h.poly(p+Vector2(-6+8*k,0),[[-4,-8],[4,0],[-4,8],[-1,0]],c)
		Guardian.VOLLEY:
			for k in 3: h.circle(p+Vector2(-7+7*k,5-5*k),3.0,c)
		Guardian.WHEEL:
			h.circle(p,3.2,c)
			for k in 6:
				var v = Vector2.RIGHT.rotated(TAU*k/6)
				h.line(p+v*5,p+v*10,c,2.6)
		Guardian.RAIN:
			for k in 3:
				var q = p+Vector2(-7+7*k,-3+6*(k%2))
				h.poly(q,[[0,6],[-3,0],[0,-7],[3,0]],c)
		Guardian.FAN:
			for k in 3: h.line(p+Vector2(0,8),p+Vector2(-9+9*k,-7-(3 if k==1 else 0)),c,2.8)
		Guardian.PULSE:
			h.rim(p,8,c,2.8)
			h.circle(p,2.4,c)
		Guardian.DOUBLE:
			h.rim(p,9.5,c,2.2)
			h.rim(p,5,c,2.2)
			h.circle(p,1.8,c)
		Guardian.STAFF:
			h.line(p+Vector2(-10,0),p+Vector2(-4,0),c,5)
			h.line(p+Vector2(4,0),p+Vector2(10,0),c,5)
			h.poly(p+Vector2(0,1),[[-3,6],[0,-6],[3,6]],c)
		Guardian.CROSS:
			for v in [Vector2(0,0),Vector2(8,0),Vector2(-8,0),Vector2(0,8),Vector2(0,-8)]: h.circle(p+v,2.8,c)
		Guardian.CUT:
			h.line(p+Vector2(-3,3),p+Vector2(8,-9),c,2.6)
			h.line(p+Vector2(3,3),p+Vector2(-8,-9),c,2.6)
			for s in [-1,1]: h.rim(p+Vector2(5.0*s,7),3.4,c,2.2)
		Guardian.HANDS:
			h.rim(p,10,c,2.0)
			h.line(p,p+Vector2(0,-7),c,2.6)
			h.line(p,p+Vector2(5,3),c,2.6)
		Guardian.BOOK:
			h.poly(p,[[-1,-6],[-10,-8],[-10,6],[-1,9]],c)
			h.poly(p,[[2,-6],[10,-8],[10,6],[2,9]],Color(c,c.a*.5))
		Guardian.TRAFFIC:
			for s in [-1,1]: h.line(p+Vector2(8*s,-10),p+Vector2(8*s,10),c,2.2)
			h.poly(p,[[0,-8],[5,0],[2,0],[2,8],[-2,8],[-2,0],[-5,0]],c)
		Guardian.SQUARES:
			for k in 9:
				if k!=4: h.draw_rect(Rect2(p+Vector2((k%3-1)*7-2.7,(k/3-1)*7-2.7),Vector2(5.4,5.4)),c)
