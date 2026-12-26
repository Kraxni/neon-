extends RefCounted
## Fourteen big moments, two in every hour. Seven rides, five chases and two
## decks that travel. Charts are read left to right, one word per beat; the
## signs are explained in ride.gd.
const TRACK = ["Steer with {A} {D}.  Space hops.  {W} leans in, {S} drags your heels","Steer with the left stick.  A hops"]
const RAILS = ["{A} {D} change rails.  Space hops","Left stick changes rails.  A hops"]
const AIR = ["Steer with {W} {A} {S} {D}.  Go through the hoops","Steer with the left stick.  Go through the hoops"]
const RIDES = {
	"ride0":{"style":"milk","title":"The Ash Slide","goal":"Get in the bowl","hint":"mount","keys":TRACK,"drop":58.0,"sway":8.0,"bends":2.5,
		"chart":". >.... . ..#.. . .#.#. . #...# ..#.. . - . #.... ##... . ...## ....# . ^ . . . ..>.. . .#.#. ..#.. .#.#. . - . ~~~.. . ..~~~ . - ..>.. = . ##..# . #..## . ^ . . . .#.#. #...# . - .~~~. . ##.## . ..#.. #.>.# ."},
	"ride1":{"style":"cogs","title":"The Long Descent","goal":"Get in the cart","hint":"mount","keys":RAILS,"drop":34.0,"sway":9.0,"bends":3.0,"beat":10.0,"hump":3.4,
		"chart":". . .#. . #.. . ..# .#. . _._ . - . #.# . .x. .x. . ..> . xx. xx. . . .xx .xx . ^ . . . #.. .#. . ..# . - . ~~. . .~~ . x.x x.x . - #.# . ..x ..x .xx . ^ . . . _#_ . #_# . x.. x.. . .>. . - . .#. . #.# ."},
	"ride2":{"style":"dream","title":"The Fall","goal":"Step over the edge","hint":"mount","keys":AIR,"drop":300.0,"pool":["RideTome","RideQuill","hand","RideTome","PropPouffe"]},
	"ride3":{"style":"gust","title":"Between the Drops","goal":"Let the wind have you","hint":"mount","keys":AIR,"rows":46,"beat":9.5,"drop":-10.0,"sway":8.0,"bends":2.0,"hump":6.0,"pool":["RideThunder","bolt","PropCrate","bolt","RideThunder"],"size":1.5},
	"ride4":{"style":"stars","title":"The Dark Stair","goal":"Take the rail down","hint":"mount","keys":RAILS,"drop":62.0,"sway":10.0,"bends":3.0,"beat":10.0,"hump":2.4,
		"chart":". . #.. .#. . ..# . - . x.. x.. . #.# . ..x ..x . .#. x#. x.. . ^ . . . ..> . #_. . ._# . xx. xx. xx. . - . .xx .xx .xx . ~~. . .~~ . ^ . . . - . x.x x_x x.x . #.# - . .#. x#. . ..x #.x . >.. - . #.# ."},
	"ride5":{"style":"ink","title":"One Long Line","goal":"Follow the line","hint":"mount","keys":TRACK,"drop":26.0,"sway":10.0,"bends":3.5,"beat":9.6,"hump":3.0,"size":1.05,
		"chart":". ..#.. . ##... . ...## . - . .~~~. . = . #.#.. . ..#.# . ^ . . . ..>.. ##.## . - . xx... xx... . . ...xx ...xx . ~~~.. . - . ..~~~ . = . #.#.# . .#.#. . ^ . . . x...x x.#.x x...x . - . = . ~~... ...~~ . >.... ##.## ."},
	"ride6":{"style":"rewind","title":"The Day Backwards","goal":"Fall upwards","hint":"mount","keys":AIR,"drop":-300.0,"pool":["hand","RideCog","RideWeight","hand","RideCog"],"size":.95}}
const CHASES = {
	"late0":{"kind":"alarm","title":"The First Alarm","goal":"Cross before it wakes","hint":"run"},
	"hammer1":{"kind":"press","title":"The Noon Press","goal":"Get under it and out","hint":"run"},
	"topple2":{"kind":"shelves","title":"The Falling Shelves","goal":"Walk past the shelves","hint":"run"},
	"night4":{"kind":"dark","title":"The Dark Climbs","goal":"Climb, and keep climbing","hint":"climb"},
	"rub5":{"kind":"eraser","title":"The Correction","goal":"Keep ahead of the edge","hint":"run"}}
const DECKS = {
	"deck3":{"kind":"traffic","title":"The Turning Stone","text":"Step on","goal":"Step onto the turning stone","hint":"mount","deck":"RideTurntable","gap":30.0,"rise":2.0,"radius":9.6,"rank":3,
		"waves":[[[-4,-3,5,2],[4,-3,5,2],[0,-5,0,2],[0,-2,7,2]],[[0,-6,11,2],[-4,-3,9,2],[4,-3,7,2],[-2,-5,7,2]],[[-4,-4,8,2],[4,-4,5,2,"late"],[0,-6,6,2],[0,-2,7,2]]]},
	"lift6":{"kind":"lift","title":"The Lift","text":"Step on","goal":"Take the lift","hint":"mount","deck":"RideLiftdeck","gap":15.0,"rise":17.0,"radius":9.6,"rank":3,
		"waves":[[[-4,-3,9,1],[4,-3,1,0],[0,-5,4,3],[0,-2,7,2]],[[0,-6,10,3],[-4,-3,12,1],[4,-3,8,0],[0,-2,7,3]],[[-4,-4,11,2,"late"],[4,-4,9,3],[0,-6,6,0],[-3,1,7,1],[3,1,7,1]]]}}

# The chart as rows; a full stop alone is an empty beat.
static func chart(m):
	if not m.has("chart"): return []
	var list = []
	for word in m.chart.split(" ",false): list.append("" if word=="." else word)
	return list
