extends RefCounted
## Drives the rides and chases through the real keys, looking no further ahead
## than a player can see. Shared by the story test and the capture scripts.
const Map = preload("res://game/chart.gd")
var g
var s
var held = []
var hopped = 0.0
# How far ahead it looks on a track, and how late it still goes under a press.
var look = .32
var nerve = .77

func event(code,on):
	var e = InputEventKey.new()
	e.physical_keycode = code
	e.pressed = on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func hold(keys):
	for k in held+keys:
		if (k in held)!=(k in keys): event(k,k in keys)
	held = keys

func hop():
	for on in [true,false]:
		var e = InputEventKey.new()
		e.physical_keycode = KEY_SPACE
		e.pressed = on
		g._unhandled_input(e)

func steer():
	var r = s.flight.rush if s.flight and s.flight.has("rush") else null
	if r==null or not "style" in r or not r.style.has("form"): return hold([])
	var keys = []
	if r.style.form=="air":
		var want = r.safe(r.s+r.speed*.25)
		# Keep clear of the sweeping hands: move along, not across.
		for t in r.things:
			if t.kind!="hand" or t.s<r.s or t.s>r.s+16: continue
			var wait = (t.s-r.s)/r.speed
			var turn = t.get("spin",t.s)+t.rate*wait
			var d = Vector2.from_angle(turn)
			if absf(want.cross(d))<1.5: want += d.orthogonal()*(1 if want.dot(d.orthogonal())>=0 else -1)*2.2
		if want.x<r.a-.25: keys.append(KEY_A)
		if want.x>r.a+.25: keys.append(KEY_D)
		if want.y>r.b+.25: keys.append(KEY_W)
		if want.y<r.b-.25: keys.append(KEY_S)
		return hold(keys)
	var want = r.safe(r.s+r.speed*look)
	if r.style.form=="lanes":
		var lane = clampi(roundi(r.safe(r.s+r.speed*.10)/r.style.half)+1,0,2)
		if lane<r.lane and held.is_empty(): keys.append(KEY_A)
		if lane>r.lane and held.is_empty(): keys.append(KEY_D)
	else:
		# Allow for the drift that is already there.
		var at = r.a+r.va*.12
		if want<at-.12: keys.append(KEY_A)
		if want>at+.12: keys.append(KEY_D)
	hold(keys)
	if r.b>0: return
	for h in r.holes:
		var room = h[0]-r.s
		if room>0 and room<r.speed*.09 and r.a>h[2]-.2 and r.a<h[3]+.2: return hop()
	for t in r.things:
		if t.kind=="bar" and t.on and t.s>r.s and t.s-r.s<r.speed*.24 and absf(t.a-r.a)<t.wide+.2: return hop()

# Which keys give this direction in the world, with the lens where it is.
func go(d):
	var want = Map.flat(d).normalized().rotated(Vector3.UP,-s.bearing())
	var keys = []
	if want.x<-.38: keys.append(KEY_A)
	if want.x>.38: keys.append(KEY_D)
	if want.z<-.38: keys.append(KEY_W)
	if want.z>.38: keys.append(KEY_S)
	hold(keys)

# Run from plate to plate ahead of whatever is behind.
func flee():
	var r = s.pursuit
	if r==null or r.state!="run": return hold([])
	var at = g.player.position
	var here = r.plats.find(s.stand)
	var next = null
	if here>=0 and here<r.plats.size()-1: next = r.plats[here+1]
	elif here<0 and aim: next = aim
	else:
		# The first ground past the last plate.
		var past = r.plats[-1]
		for p in s.world.plats:
			if p.shape=="disc" and p.p.z<past.p.z and Map.flat(p.p-past.p).length()<9: next = p
	if next==null: return hold([])
	if s.stand==next and aim: aim = null
	else: aim = next
	var goal = s.world.nearest(next,at,.9)
	var way = Map.flat(goal-at)
	if s.rooted:
		if next.has("stamp") and r.beat(next)+.85/2.7>nerve and r.beat(next)<.98 and r.gap()>4.0:
			if s.stand==null or not s.stand.has("stamp") or r.beat(s.stand)<.70: return hold([])
		go(way)
		var edge = at+way.normalized()*.42
		if airtime>0:
			event_space(false)
			airtime = 0
		if s.stand and not s.world.over(s.stand,edge,0.0):
			event_space(true)
			airtime = 1
	elif way.length()<.25: hold([])
	else: go(way)
var aim = null
var airtime = 0

func event_space(on):
	var e = InputEventKey.new()
	e.physical_keycode = KEY_SPACE
	e.pressed = on
	g._unhandled_input(e)
