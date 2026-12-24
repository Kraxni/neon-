extends RefCounted
## Fourteen big moments, two in every hour. Seven rides, five chases and two
## decks that travel. Charts are read left to right, one word per beat; the
## signs are explained in ride.gd.
const TRACK = ["Steer with {A} {D}.  Space hops.  {W} leans in, {S} drags your heels","Steer with the left stick.  A hops"]
const RAILS = ["{A} {D} change rails.  Space hops","Left stick changes rails.  A hops"]
const AIR = ["Steer with {W} {A} {S} {D}.  Go through the hoops","Steer with the left stick.  Go through the hoops"]
const RIDES = {
	"ride0":{"style":"milk","title":"Spilt Milk","goal":"Get in the saucer","hint":"mount","keys":TRACK,"drop":58.0,"sway":8.0,"bends":2.5,
		"chart":". >.... . ..#.. . .#.#. . #...# ..#.. . - . #.... ##... . ...## ....# . ^ . . . ..>.. . .#.#. ..#.. .#.#. . - . ~~~.. . ..~~~ . - ..>.. = . ##..# . #..## . ^ . . . .#.#. #...# . - .~~~. . ##.## . ..#.. #.>.# .",
		"says":[[.06,"wick","SUGAR! Go round the sugar!"],[.45,"wick","Is it supposed to go DOWN this much?"],[.84,"wick","I can see a floor! I LOVE floors!"]]},
	"ride1":{"style":"cogs","title":"The Long Spring","goal":"Get in the cart","hint":"mount","keys":RAILS,"drop":34.0,"sway":9.0,"bends":3.0,"beat":10.0,"hump":3.4,
		"chart":". . .#. . #.. . ..# .#. . _._ . - . #.# . .x. .x. . ..> . xx. xx. . . .xx .xx . ^ . . . #.. .#. . ..# . - . ~~. . .~~ . x.x x.x . - #.# . ..x ..x .xx . ^ . . . _#_ . #_# . x.. x.. . .>. . - . .#. . #.# .",
		"says":[[.06,"tock","Three rails! Change with a flick! Do not change with a thought!"],[.42,"wick","That rail just ENDS! WHY does it end?"],[.84,"tock","The stopping is coming up! Please think light thoughts!"]]},
	"ride2":{"style":"dream","title":"Page Nine","goal":"Fall into the book","hint":"mount","keys":AIR,"drop":300.0,"pool":["RideTome","RideQuill","hand","RideTome","PropPouffe"],
		"says":[[.07,"wick","Arms out! Fall like you MEAN it!"],[.45,"wick","Mind the quills! They’re still writing!"],[.84,"wick","I can see The End! It’s got a CARPET!"]]},
	"ride3":{"style":"gust","title":"Somebody’s Umbrella","goal":"Open the umbrella","hint":"mount","keys":AIR,"rows":46,"beat":9.5,"drop":-10.0,"sway":8.0,"bends":2.0,"hump":6.0,"pool":["RideThunder","bolt","PropCrate","bolt","RideThunder"],"size":1.5,
		"says":[[.07,"wick","You’re STEERING! With an UMBRELLA!"],[.45,"wick","Not the clouds with EYEBROWS!"],[.84,"wick","Down there! Dry land! Well. LAND!"]]},
	"ride4":{"style":"stars","title":"The Long Banister","goal":"Slide down the banister","hint":"mount","keys":RAILS,"drop":62.0,"sway":10.0,"bends":3.0,"beat":10.0,"hump":2.4,
		"chart":". . #.. .#. . ..# . - . x.. x.. . #.# . ..x ..x . .#. x#. x.. . ^ . . . ..> . #_. . ._# . xx. xx. xx. . - . .xx .xx .xx . ~~. . .~~ . ^ . . . - . x.x x_x x.x . #.# - . .#. x#. . ..x #.x . >.. - . #.# .",
		"says":[[.06,"wick","FASTER than last time!"],[.44,"wick","That star’s got a hole in it! HOP!"],[.84,"wick","Don’t let go! I mean it! Not EVER!"]]},
	"ride5":{"style":"ink","title":"One Long Line","goal":"Ride the pencil","hint":"mount","keys":TRACK,"drop":26.0,"sway":10.0,"bends":3.5,"beat":9.6,"hump":3.0,"size":1.05,
		"chart":". ..#.. . ##... . ...## . - . .~~~. . = . #.#.. . ..#.# . ^ . . . ..>.. ##.## . - . xx... xx... . . ...xx ...xx . ~~~.. . - . ..~~~ . = . #.#.# . .#.#. . ^ . . . x...x x.#.x x...x . - . = . ~~... ...~~ . >.... ##.## .",
		"says":[[.06,"vesper","Do not lift it from the page."],[.44,"vesper","Blots. Somebody cried here. Go round."],[.86,"vesper","And... full stop."]]},
	"ride6":{"style":"rewind","title":"The Week Backwards","goal":"Fall upwards","hint":"mount","keys":AIR,"drop":-300.0,"pool":["hand","RideCog","RideWeight","hand","RideCog"],"size":.95,
		"says":[[.07,"bombazine","SPLENDID! You are plummeting MAGNIFICENTLY!"],[.45,"bombazine","Mind the hands! They are going ROUND!"],[.84,"bombazine","Prepare to land on the CEILING! Which is a FLOOR!"]]}}
const CHASES = {
	"late0":{"kind":"alarm","title":"Rise and Shine","goal":"Cross the toast rack","hint":"run",
		"says":[[.10,"wick","It’s RINGING! I can hear it in my TEETH!"],[.45,"wick","I’m up! I’m UP! Somebody tell it I’m up!"],[.80,"wick","Five more minutes! FIVE MORE..."]]},
	"hammer1":{"kind":"press","title":"The Noon Press","goal":"Get through the Noon Press","hint":"run",
		"says":[[.08,"tock","The ring glows before it drops! I was very proud of the ring!"],[.48,"wick","WHO makes a corridor like this?"],[.82,"tock","In hindsight, I do see it!"]]},
	"topple2":{"kind":"shelves","title":"Overdue","goal":"Tiptoe past the shelves","hint":"run",
		"says":[[.08,"wick","SORRY! Sorry! I’m sorry, everybody!"],[.46,"wick","That’s all of HISTORY! It’s coming down in ORDER!"],[.80,"wick","Nearly at Z! RUN TO Z!"]]},
	"night4":{"kind":"dark","title":"Lights Out","goal":"Climb, and don’t look down","hint":"climb",
		"says":[[.10,"wick","Up! Up! UP! It’s eaten the third step!"],[.48,"wick","I’m a LIGHT! I’m supposed to be GOOD at this!"],[.82,"wick","I can see a candle! Go to the CANDLE!"]]},
	"rub5":{"kind":"eraser","title":"The Correction","goal":"Stay on the page","hint":"run",
		"says":[[.10,"vesper","It is fond of edges. Stay off the edges."],[.48,"vesper","It missed a bit. It will go back for it."],[.84,"vesper","There. Ink. It cannot do ink."]]}}
const DECKS = {
	"deck3":{"kind":"traffic","title":"The 5:05 Roundabout","text":"Board the 5:05","goal":"Catch the 5:05","hint":"mount","deck":"RideTurntable","gap":30.0,"rise":2.0,"radius":9.6,"rank":3,
		"waves":[[[-4,-3,5,2],[4,-3,5,2],[0,-5,0,2],[0,-2,7,2]],[[0,-6,11,2],[-4,-3,9,2],[4,-3,7,2],[-2,-5,7,2]],[[-4,-4,8,2],[4,-4,5,2,"late"],[0,-6,6,2],[0,-2,7,2]]]},
	"lift6":{"kind":"lift","title":"Going Up","text":"Step onto the lift","goal":"Take the lift","hint":"mount","deck":"RideLiftdeck","gap":15.0,"rise":17.0,"radius":9.6,"rank":3,
		"waves":[[[-4,-3,9,1],[4,-3,1,0],[0,-5,4,3],[0,-2,7,2]],[[0,-6,10,3],[-4,-3,12,1],[4,-3,8,0],[0,-2,7,3]],[[-4,-4,11,2,"late"],[4,-4,9,3],[0,-6,6,0],[-3,1,7,1],[3,1,7,1]]]}}

# The chart as rows; a full stop alone is an empty beat.
static func chart(m):
	if not m.has("chart"): return []
	var list = []
	for word in m.chart.split(" ",false): list.append("" if word=="." else word)
	return list
