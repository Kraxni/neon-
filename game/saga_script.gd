extends RefCounted
## Every word of The Fifth Corner that is not a button. Nobody speaks. All of it
## is carved in stones or folded into envelopes, and none of it opens by itself.
##
## What is true, which no single page says. Four things hold a space open: one
## is a place, two a distance, three a floor, four an inside. Fire, Water, Root
## and Wind are those four. A fifth thing equally far from all of them has no
## place in the room; the direction it lies in is time. The bell hangs there.
## One stroke reached the four corners together, and that was now.
##
## An hour is one slice of a solid that is all there at once. Seen whole, a
## person is long, and the pale figures are the rest of your own length.
##
## A bell is rung with its tongue. You are the tongue, and the day's last minute:
## to ring is to be spent. Whoever climbed first could not do it, cut the tongue
## out and began the day again, and the line bent round until its ends met. The
## keeper at the top is you, further along. The husks are minutes that have been
## used too often.
##
## Two hands write the letters. A is the keeper, patient, asking you to go home.
## B is the walker, hurried, taking notes. Both burnt the left thumb on the same
## kettle, cross their sevens and count stairs in fours. Leave it at that.
const TITLE = "The Fifth Corner"
const CHAPTERS = [
	{"name":"The First Hour","sub":"It has already burnt","par":900,"power":0},
	{"name":"Drowned Noon","sub":"What goes down comes round","par":1140,"power":1},
	{"name":"The Long Afternoon","sub":"Something is about to","par":1160,"power":2},
	{"name":"The Held Storm","sub":"It is only ever passing","par":1240,"power":3},
	{"name":"Midnight Without Hands","sub":"Nothing here can tell you when","par":1420,"power":3},
	{"name":"The Thirteenth Hour","sub":"One corner short of a world","par":1280,"power":3},
	{"name":"The Bell","sub":"From here, everything is equally far","par":1680,"power":3}]
const HALL = {"name":"The Landing","sub":"Seven doors, and nobody at any of them"}

# Labels, in the keeper's hand, on jars that seconds were kept in. One an hour.
# The last of them is the one that knows what you are.
const JARS = [
	"On the label: Eleven minutes. Nobody had asked for them",
	"On the label: One whole tide, less the part where it turns",
	"On the label: An afternoon, unopened. Not to be shaken",
	"On the label: Just after the door slams. Still ringing",
	"On the label: Empty. It was full when I put the lid on",
	"On the label: This one is not here. Kindly do not break it",
	"On the label: The last minute of the day. It has got out again"]

# Said in the margin the first time somebody stands and looks at it, hour by hour.
const BELL = [
	"A bell, a long way off. Nothing is holding it up",
	"The same bell. The sea got to it first",
	"The same bell. Something had time to grow",
	"The same bell. Somebody tried to ring it from outside",
	"Twelve strokes round the waist, and a space where one was filed off",
	"There is nothing there, and it is the shape of the bell",
	"From below you can see right up into it. It has no tongue"]

# Carved, and older than the letters. The hour each one stands in is part of
# its name.
const STONES = {
	"hall1":["Set down one thing, and there is a here.","Two, and there is a distance.","Three, and there is a floor.","Four, and there is an inside.","You are in the inside."],
	"hall2":["Now set down a fifth, as far from each of the four as they are from one another.","You will not find the place. It is not in the room.","Ask when."],
	"hall3":["It hung here. One stroke reached all four corners together, and that was called now.","It has not been now for a long time."],
	"ash1":["Fire keeps the corner of what is over.","Nobody is warmed by it twice.","You can only have been warm."],
	"ash2":["This hour was cut from the others and set apart.","It goes on burning, because nobody has told it that it is finished."],
	"ash3":["The clock had three hands.","When it stopped, they went on without it.","This is the quickest of them. It has been late from the beginning."],
	"tide1":["Water keeps the corner of what returns.","The river does not remember you.","It simply has not finished with you."],
	"tide2":["A shadow tells the hour by leaning.","At noon it lies down under your feet and says nothing.","It has been noon here for so long that the shadows no longer know which way is late."],
	"tide3":["You have stood on this stone before.","That is not a riddle. Look at the step."],
	"root1":["Root keeps the corner of what is to come.","A seed is a tree that has not been told yet."],
	"root2":["Whatever is said here is folded up and kept.","Speak low. It is nearly full."],
	"root3":["They say the hours follow one another.","They stand side by side, like slices of one fruit.","It is only you who goes through."],
	"gale1":["Wind keeps the corner of what is passing.","It has never once been here.","It has only gone by."],
	"gale2":["A thing may arrive before it is sent.","This is rare, and it is usually a thank-you."],
	"gale3":["Four of them carry it.","Nobody has looked to see whether there is anyone inside.","They have agreed to be tired instead."],
	"dark1":["There are no hands here.","Something still goes round."],
	"dark2":["Cut a solid, and you get a shape.","Cut it again a little further on, and the shape has moved.","That is all that moving is."],
	"dark3":["Seen whole, you are very long.","One end of you is a beginning.","You have met some of the middle."],
	"flat1":["Take one corner from the four, and what is left has no inside.","Mind where you step. There is nothing under the drawing."],
	"flat2":["This hour was never on the clock.","It is what was left over when the others were put back in a hurry."],
	"flat3":["What nobody mentions does not go away.","It comes here, and it stands.","It has no face, because nobody described one."],
	"last1":["Every corner is the same distance from here.","That is the whole secret of the place, and it is no help at all."],
	"last2":["A bell is an empty room with one person in it, who is thrown against the walls.","Somebody could not bear that, and let them out."],
	"last3":["The one who keeps this door came up these stairs.","So did the one before.","They were not different people."]}

# The post: [the stamp, what it says, whose hand]. Three to an hour, and then
# one more to each from its longer way round.
const LETTERS = [
	["Stamped: the last evening","You will find this one first, so I am writing it last. Please go home. There is a chair, and the window is open. You do not have to see how it ends. I saw it for both of us.","A"],
	["Stamped: this morning","Woke by a fire I don’t remember lighting. Nearly out, so I must have been here a while. Burnt my left thumb on the kettle. Going up to look at the bell.","B"],
	["Stamped: the last evening","The small grey ones are not wicked. They are minutes that have been used too many times. Every time I began the day again, I had to make it out of something.","A"],
	["Stamped: noon","No shadow. I walked all the way round myself to make sure. It has been noon since I got here, and I got here hours ago.","B"],
	["Stamped: noon, much later","You will come to a step with a hollow worn into it. Put your foot there. It fits, does it not? It took a long time to make it fit.","A"],
	["Stamped: noon","Whatever you drop in the water here comes back. Dropped a coin. It came back wet. Dropped it again. It came back before I let go.","B"],
	["Stamped: no hour given","Do not say your name in this place. It keeps everything it hears, and it has heard yours so many times already.","A"],
	["Stamped: half past three","Found a book in my own handwriting. I cross my sevens, and so does it. I have never written a book. Read the last page. Put it back.","B"],
	["Stamped: half past three","Planted a seed I found on the path. No reason. It seemed rude to keep it in my pocket.","B"],
	["Stamped: ten to five","A storm that won’t break. Every drop is hanging, and I can walk between them. Where I’ve walked there is a tunnel in the rain, the shape of me. There is another tunnel beside it.","B"],
	["Stamped: any time now","Turn the vane, if you like. You will. Somebody has already thanked you for it.","A"],
	["Stamped: ten to five","They carry the litter and never set it down. I asked who was inside. They walked faster.","B"],
	["Stamped: midnight","Can’t tell if I have been climbing for a minute or a year. The clock up here has a face with nothing on it. I keep thinking that it is looking at me.","B"],
	["Stamped: midnight","The day has one minute left. It has had one minute left for longer than all the rest of it lasted. I kept that minute. I gave it a coat.","A"],
	["Stamped: midnight","There is a brazier burning up here, and nobody near it. I know that dent. It was cold when I passed it, the first morning. I should have lit it. Perhaps I did.","B"],
	["Stamped: thirteen o’clock","This hour is my fault. I put the world back together one corner short, and by the time I noticed, there were things living in it.","A"],
	["Stamped: thirteen o’clock","Everything is flat. Turned a stone round and it wasn’t there. Turned it back, and it was. I have stopped turning things round.","B"],
	["Stamped: thirteen o’clock","The one with no face had a heap of envelopes with no names on them. One was still warm. It’s in my coat. I’ll open it when I know who it’s from.","B"],
	["Stamped: one minute left","Four, eight, twelve. Lost count. There is somebody at the top of the stairs, and they are wearing my coat.","B"],
	["Stamped: one minute left","If you ring it, the day will be over, and so will you. It will have been a whole day. I have never managed to believe that was enough. Perhaps you will.","A"],
	["Stamped: one minute left","I am not your enemy. I am only further along.","A"],
	["Not stamped","There’s somebody on the far island. They stand the way I stand. When I wave, they wave. They start first.","B"],
	["Stamped: noon, much later","I did try. I want you to know that. I had the rope in my hand. Then I understood what a bell is rung with.","A"],
	["Stamped: no hour given","People say that time passes. It does not. It stands there, all of it, like a hill. You are the one walking over, and I am the one who would not come down.","A"],
	["Stamped: any time now","I know how many stairs there are. You will count them too, in fours, under your breath. I could tell you the number. But you like to be sure.","A"],
	["Stamped: midnight","The dark is not the end of the day. It is the day, seen from the side.","A"],
	["Stamped: thirteen o’clock","My left thumb still hurts where the kettle caught it. You would think that it might have stopped by now.","A"],
	["Stamped: tomorrow","If this gets delivered, it worked.","B"]]
# On the landing, once every other one has been found.
const LAST_LETTER = ["No stamp, and no name","You found them all. So did I, every time. It never once changed what I did at the top of the stairs. But then, nobody had ever written back. Turn this over. It is blank. It is yours.","A"]

# Read at the very end, and only then. Which one depends on where you walk.
const ENDINGS = {
	"back":["Rung",["You take hold of the rope. It was never tied to the bell. It is tied to you.","One stroke. It reaches the fire, the water, the root and the wind together, and that moment is now.","Far below, seven islands begin to lean towards each other.","The day was exactly as long as it should have been.","Somewhere it is morning, and somebody has left a fire going."]],
	"keep":["Kept",["You walk past the rope and through the door. Behind it are a chair, a pair of shears, and a window.","It is a good window. All seven hours can be seen from it at once, and in the first of them a small figure, sitting up beside a fire.","There is paper in the drawer.","You will write to them. You will ask them, kindly, not to come."]],
	"gold":["The Fifth Corner",["There are four of you at the rope already: the one who was, the one who comes back, the one who will be, and the one who is only passing.","You are the fifth.","Carried by one, the last minute is the end. Carried by five, it is only a minute.","It strikes. It is now, in every corner.","And then, for the first time in a very long time, there is another one."]]}

# One line in the margin, the first time something new is met.
const MEETINGS = {
	"met8":"Slow, and it does not flinch. Keep out of the circle",
	"met9":"The shield only faces one way",
	"met10":"It is mending the others",
	"met11":"Nothing under the canopy can be hurt. Not while it is held",
	"met12":"What it spills will burn",
	"met13":"Three shots, and then nothing for a while",
	"met14":"Run with the steam, not into it",
	"met15":"The floor is moving",
	"met16":"It breathes in first",
	"met17":"There is something here. It needs a light to strike",
	"met18":"It has a middle. Do not stand there",
	"met19":"Every second beat",
	"met_late":"This one has gone round so often that it no longer flinches"}
const WARES = [
	{"id":"edge","name":"The Longer Edge","cost":60,"note":"Every weapon reaches further."},
	{"id":"heart1","name":"Another Flame","cost":80,"note":"One more flame."},
	{"id":"magnet","name":"Lodestone","cost":90,"note":"Seconds drift towards you."},
	{"id":"thanks","name":"The Answer","cost":120,"note":"A parry restores a flame, now and then."},
	{"id":"wave","name":"The Last Word","cost":150,"note":"The last stroke throws an elemental bolt."},
	{"id":"heart2","name":"One Flame More","cost":180,"note":"Another flame."},
	{"id":"sky","name":"A Step in the Air","cost":220,"note":"Double jump with every element."}]
