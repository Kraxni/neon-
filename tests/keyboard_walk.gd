extends RefCounted
## Shared keyboard driver for continuous optional-area traversal.
var t
var g
var held = []

func drive(keys):
	for key in held+keys:
		if (key in held)!=(key in keys): t.press_key(key,key in keys)
	held = keys

func walk(point,margin=.76):
	for frame in 350:
		var gap = point-g.player.position
		if gap.length()<=margin: break
		var move = []
		if gap.x<-.11: move.append(KEY_A)
		if gap.x>.11: move.append(KEY_D)
		if gap.z<-.11: move.append(KEY_W)
		if gap.z>.11: move.append(KEY_S)
		drive(move)
		t.tick(1)
		if g.speed.length()<.01 and frame>30: break
	drive([])
	t.tick(8)
	t.check(g.player.position.distance_to(point)<margin+.36,"walk to %s (reached %s)"%[point,g.player.position])

func use():
	t.press_key(KEY_F,true)
	t.tick(1)
	t.press_key(KEY_F,false)
	t.tick(2)


func tap(code):
	t.press_key(code,true)
	t.tick(1)
	t.press_key(code,false)
	t.tick(2)
