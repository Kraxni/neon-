extends RefCounted
## Every spoken line of The Missing Tuesday.
## A line is [speaker, words, mood, pose]; the last two are optional.
## A choice is {"ask", "options": [[label, what is remembered, reply lines]]}.
## {"if" or "unless": something remembered, "say": lines} depends on the past.
## A line may end in a stage cue: see stage_cue() in saga.gd.
##
## What happened, which nobody ever says in one go: the hero and Wick had one
## whole day together. At its last minute she said goodnight, and the hero could
## not bear it, and tore the hand off the great clock. That did not make it any
## easier to carry, so the hero asked Miss Almanac to take the day out of them.
## She does that for people. The Evening found the pieces and kept them for
## reasons of his own. So nobody stole Tuesday: it was given away.
##
## Leave the clues as clues. Wick believes that she ran away; let her. Nobody
## explains what she is, what a day is worth, or who was saying “please”, until
## she remembers it herself. And nobody makes a speech about saving time.
const TITLE = "The Missing Tuesday"
const CHAPTERS = [
	{"name":"Six in the Morning","sub":"The hour that still has sleep in its eyes","par":900,"power":0},
	{"name":"Noon, More or Less","sub":"Where every shadow is standing on itself","par":1140,"power":1},
	{"name":"Half Past Three","sub":"The hour nobody has ever stayed awake for","par":1160,"power":2},
	{"name":"The Five O’Clock Storm","sub":"Everything is trying to get home at once","par":1240,"power":3},
	{"name":"One Minute to Midnight","sub":"The day is nearly over. It has been for weeks.","par":1420,"power":3},
	{"name":"Thirteen O’Clock","sub":"Where they put the things that do not fit","par":1280,"power":3},
	{"name":"The Last Minute","sub":"There is one left. It is yours.","par":1680,"power":3}]

# Who may be keeping something for you by the end, and what earned it. Each is
# worth ten seconds to the clock, though nobody ever says so.
const KEEPERS = {
	"nettle":["Dame Nettle","who taught you, and never said"],
	"tock":["Tock","who was told it was not his fault"],
	"bombazine":["Bombazine","who was allowed to find his own nerve"],
	"vesper":["The Evening","whose letter you did not read"],
	"self":["You","who would not sign for it"]}

const SCENES = {
"say_ride0":[
	["wick","That teapot’s been pouring milk since breakfast started. Nobody’s told it breakfast is over."],
	["wick","There’s a saucer. I’m not saying get in the saucer.","sly"],
	["wick","I’m saying there is a saucer.","happy"]],
"say_late0":[
	["wick","Why is that clock looking at us?","scared"],
	["wick","It’s set for six. It’s been six for weeks. It’s been ringing on the inside this whole time."],
	["wick","I think it wants to wake somebody up. Personally.","shock"]],
"say_hammer1":[
	["tock","Ah. That is the Noon Press. It stamps every noon flat, so that they stack.","sad"],
	["wick","And how do you turn it off?"],
	["tock","There was a lever."],
	["tock","It has been stamped.","sad"]],
"say_ride1":[
	["tock","My delivery cart! One turn of the key and it goes all day. I never quite worked out the stopping.","proud"],
	["wick","Then how did you get out of it?","shock"],
	["tock","Strictly speaking, I have not. I am simply between trips."]],
"say_topple2":[
	["wick","Don’t touch any of the shelves. They look like they’re thinking about it.","scared"],
	["hero","( Nobody has touched anything. )"],
	["wick","...I touched one.","sad"]],
"say_ride2":[
	["wick","That’s a very deep book. You can see all the way down to the end.","shock"],
	["hero","( The page is warm. It smells of last summer. )","soft"],
	["wick","Somebody fell asleep reading it. Now everything in it is falling asleep downwards."]],
"say_ride3":[
	["bombazine","BEHOLD! The explorer’s parachute!","proud"],
	["wick","That’s somebody’s umbrella."],
	["bombazine","It is a parachute with a HANDLE, madam. One holds on, and one is explored.","happy"]],
"say_deck3":[
	["wick","It’s a roundabout. That goes somewhere. That’s not how they work!","shock"],
	["wick","The sign says STANDING ROOM ONLY. And under that it says MIND THE LOW BRIDGES."],
	["wick","I’m not standing. I’m hovering. I’ll be fine. You mind them.","sly"]],
"say_night4":[
	["wick","Is it me, or is the bottom of the stairs not there any more?","scared"],
	["wick","It’s only the dark. It comes up when nobody’s looking."],
	["wick","So nobody look. No. Wait. Everybody look. No. Run.","shock"]],
"say_ride4":[
	["wick","I know this banister. I came down it very fast. I think somebody was carrying me."],
	["hero","( You remember the wind on your face. You remember that one of you was laughing. )","soft"],
	["wick","Shall we do it again? On purpose this time?","happy"]],
"say_rub5":[
	["vesper","That is the Correction. It removes whatever was written down by accident."],
	["vesper","Do not reason with it. It has never lost an argument. It simply has nobody left who disagrees.","sad"],
	["vesper","We should be elsewhere. Quickly, please."]],
"say_ride5":[
	["vesper","There is no road from here. But there is a pencil."],
	["hero","( It has been chewed. You know those teeth. They are yours. )","shock"],
	["vesper","Then it is your line. Draw it, and do not stop to look.","soft"]],
"say_lift6":[
	["nettle","The lift is original. So is the rope.","proud"],
	["nettle","Do not stand under anything. I say that as a general rule, and also about this lift."]],
"say_ride6":[
	["bombazine","The clockwork has gone into REVERSE! Everything that ever fell is falling UP!","shock"],
	["bombazine","So have I! Twice! I recommend it! Hold on to your hat!","happy"],
	["hero","( You do not have a hat. )"]],
"say_scales0":[
	["wick","Kitchen scales! Somebody was weighing out breakfast and never came back for the answer."],
	["wick","If you stand on that side, the other side goes up. If you stand on it for a long time, it goes up without you.","sly"],
	["wick","I don’t weigh anything. I checked. I stood on it for ages and it said “sorry?”","sad"]],
"say_tiles0":[
	["wick","Ooh. Somebody buttered half the floor and gave up."],
	["wick","Once each. That’s the rule with butter. Twice is showing off.","proud"]],
"say_tray0":[
	["wick","A breakfast tray. For two. Look, one of the cups is a thimble.","soft"],
	["hero","( The porridge is still warm. There is a very small bite out of the toast. )"],
	["wick","I’ve never been here before. I’d remember. I’ve got a list for places I’ve been.","shock"],
	["wick","...It’s a really good thimble, though. It’s exactly my size.","soft"]],
"say_belts1":[
	["tock","Ah! You have found the bottling plant. This is where noon is put into jars, for people who missed it.","proud"],
	["wick","The floor’s moving."],
	["tock","The floor is DELIVERING. It is only that nobody has told it to where.","happy"],
	["tock","I did think of adding a switch. Then it would have had to decide something, and it is only a floor.","soft"]],
"say_bottles1":[
	["wick","What’s in the bottles?"],
	["tock","The left one is twelve o’clock. The right one is also twelve o’clock, but from the other side.","proud"],
	["wick","What happens if you mix them up?","scared"],
	["tock","Lunch.","sad"]],
"say_pages2":[
	["wick","This chapter’s not finished! There’s only the odd pages. The even ones are hanging off the back."],
	["wick","I think they turn over when you jump. I jumped, and one hit me.","shock"],
	["hero","( Red side, blue side. One lies flat while the other one waits. )"],
	["wick","So if the one you want is hanging, just hop. Hop on the spot, very calmly, like someone with a plan.","sly"]],
"say_worm2":[
	["wick","They’ve been eating the margins. That’s where all the good bits get written!","angry"],
	["wick","This one says “ask her about the bell”. And this one says “she keeps humming it”. And it stops.","soft"],
	["hero","( You were humming. You stop. )","shock"],
	["wick","Whose handwriting is that? It’s got ears drawn on the capital letters.","sly"]],
"say_balloon3":[
	["wick","The five o’clock regatta! Everybody who’s sick of traffic just goes up."],
	["wick","You stand on it, and it thinks about it, and then it goes. You mustn’t fidget. I’ve been told that about a lot of things.","proud"],
	["hero","( The number on the balloon is nine. You have seen a good many nines today. )"],
	["wick","If lightning hits the balloon we’re going to have a very short conversation about whose idea this was.","scared"]],
"say_home3":[
	["wick","Look, you can see in all the windows from up here. Everybody’s getting their shoes off.","soft"],
	["wick","What’s it like? Going home. Is it just a place with your shoes in it?"],
	{"ask":"The spark is looking at the windows.","options":[
		["It’s wherever someone asks how it went.","",[["wick","...How did it go?","soft"],["hero","( You tell her. It takes a while. She interrupts eleven times. )","happy"]]],
		["Mostly shoes.","",[["wick","I knew it. I’m going to get some shoes. Really small ones. And put them somewhere.","happy"]]]]}],
"say_stars4":[
	["wick","It’s an observatory! That’s where stars go to be looked at."],
	["wick","The stairs are only there while the lamp’s lit. Give it a whack. Politely. It’s asleep, not stupid."],
	["vesper","I hung those myself. They do not last. It is rather the point of them.","soft"],
	["wick","He’s listening? Has he been listening this whole time? I said a thing about his hat!","shock"],
	["vesper","I thought it was a fair remark.","soft"]],
"say_dark4":[
	["wick","Those things go round putting candles out. That’s their whole job. Somebody pays them.","angry"],
	["wick","One of them looked at me. Not a nasty look. Like I was next on the sheet.","scared"],
	["hero","( You cup your hands round her. It is not very dignified. She lets you. )","soft"],
	["wick","I’m not scared. I’m only small in here because your hands are big."]],
"say_paint5":[
	["tock","I found a cupboard! It has every colour in it that she did not have a box for.","happy"],
	["vesper","The floor here is particular. It will hold only somebody wearing the same shade.","soft"],
	["nettle","So change your coat on the way over. I once changed in the middle of a duel. Nobody has mentioned it since.","proud"],
	["tock","Fire for red, Water for blue, Nature for green, and Wind for that one nobody can spell.","happy"]],
"say_doll5":[
	["vesper","She cuts them out herself, you know. All holding hands. She was very fond of them.","sad"],
	["nettle","And then?"],
	["vesper","And then she needed them to be useful.","sad"],
	["hero","( One of them has been given a name, in pencil, on the back. It has been rubbed out. You can still read it: “Tues.” )","shock"]],
"say_week6":[
	["tock","She has given every day its own floor! Monday is weighed. Wednesday is on its way to work.","happy"],
	["bombazine","THURSDAY TURNS OVER WHEN YOU JUMP! I found that out! I was having a lie down!","shock"],
	["nettle","And Tuesday?"],
	["tock","There is a floor for it. It is just that nothing has been drawn there.","sad"]],
"say_blank6":[
	["hero","( Tuesday. A white room, very clean. There is a small nail in the wall where something used to hang. )","sad"],
	["vesper","She could not bring herself to put anything else here. I should have expected a shelf, at the very least.","soft"],
	["nettle","People do not leave a room empty because they have forgotten it.","soft"],
	["hero","( You take the list out of your pocket, and hang it on the nail for a moment, to see. Then you take it with you. )","angry"]],
"say_friday6":[
	["bombazine","FRIDAY! Friday floats off early! I have always RESPECTED that about Friday!","happy"],
	["tock","Her diary is up here. It is completely full. Every single square.","shock"],
	["vesper","What does it say?"],
	["tock","“Busy.” It only says “busy”. It says it three hundred and sixty times.","sad"],
	["nettle","Hm. I kept one of those.","soft"]],
"prologue":[
	["wick","Don’t scream. I’ve already done it, for both of us.","happy","","shot:close"],
	["wick","What day was it yesterday?"],
	["hero","( Monday. )","","","shot:hero"],
	["wick","And today?","","","shot:over"],
	["hero","( Wednesday. )"],
	["wick","You see? Nobody else even stops there. They say it, and they go on buttering their toast.","shock"],
	["wick","There’s a day missing. I know, because I’m from it.","","","picture:week"],
	["wick","I’m Wick. I fell out at the edge. At least, that’s what I’ve been telling people.","sly","","picture:falling"],
	["hero","( There is dried ink on your fingers. You have not written anything. )","sad","","picture:"],
	{"ask":"The spark keeps looking at your face, as if for a name.","options":[
		["Are you all right?","",[["wick","Nobody’s ever asked me that. Or somebody has. It’s on the tip of something.","soft"]]],
		["Do I know you?","",[["wick","No! No. I’d remember. I think I’d remember.","scared"]]]]},
	["wick","The way back in is up there. Hour by hour, like stairs. Whoever did this will have left marks.","","","shot:sky"],
	["wick","I keep a list of the times we nearly die. It says zero. Let’s try not to need a second page.","happy","","shot:close"]],
"arrive1":[
	["wick","Six in the morning. Smell that? Dew. And toast, from very far away.","happy"],
	["wick","Hours are places, in here. You can walk about in them. There’s usually a rope."],
	["wick","Somebody took this one apart. Not smashed it. Unscrewed it. As if they meant to put it back.","sad"],
	["wick","Pick up the loose bits, would you? The blue ones. Somebody might ask for them."]],
"arm1":[
	["tock","Oh, marvellous, you found it! High Tide. I built it to unblock a drain. It unblocked the drain, the wall and the neighbours.","happy"],
	["tock","Change to Water and it comes to your hand. Change back, and there is your sword again."],
	["tock","Change in the MIDDLE of a fight and, well. Do stand well back from yourself.","sly"],
	["wick","He means press the number while you’re swinging! The new weapon starts with its best hit!","happy"]],
"arm2":[
	["wick","It’s a hammer. It’s asleep. The hammer is asleep, look, it’s breathing.","soft"],
	["hero","( It is very heavy, and seems to have been hoping for company. )"],
	["wick","The label says The Long Nap. “Whoever it meets lies down.” I think this is how they used to do bedtime.","shock"]],
"arm3":[
	["wick","Two little swords! No, wait. They’re second hands. Off a clock. The very fast hand, twice."],
	["wick","Every clock in this station is missing one. That’s why nobody here knows how late they are.","sad"],
	["hero","( They are already ticking in your grip. You are not sure who is keeping up with whom. )"]],
"nettle1":[
	["nettle","Halt. State your hour.","angry"],
	["wick","Six o’clock! And... a guest?","scared"],
	["nettle","Dame Nettle. Champion of Noon. I came to six o’clock to train. There is nobody here to disappoint me.","proud"],
	["nettle","That is a Bellblade on your back."],
	["hero","( You found it in your hand on Wednesday morning. It was warm. )"],
	["nettle","...Did you. Hm. You carry it like an umbrella.","sly"],
	["nettle","Swing it. Three crates. They have wronged me."]],
"nettle1b":[
	["nettle","Hm. The crates are sorry.","sly"],
	["nettle","Four strokes make a sentence. The last one is the full stop. It LIFTS. Leave the ground after them, and keep talking."],
	["nettle","Hit somebody until they see stars, and then finish it. Or hit them off the edge. I am a champion, not a saint."],
	["nettle","Swing just as a blow lands and you turn it aside. That is called manners."],
	["wick","She’s wonderful. I’m terrified. Can we keep her?","happy"]],
"husks1":[
	["wick","Inklings! They come up through the cracks when an hour’s been emptied. They’re what’s left in the pen.","scared"],
	["wick","You do the hitting. I’ll do the shouting. We all have gifts.","proud"]],
"tock_tease":[
	["wick","Two crystals and no bridge. Classic six in the morning. Nothing’s open yet."],
	["wick","They look like they’d wake up for a bit of Fire. Throw some, or go and hit them."]],
"mem1":[
	["hero","( You have been here before. You were running. You were not running away. )","sad"],
	["wick","You’ve gone quiet. You’re already very quiet, so that’s saying something."],
	["hero","( You were carrying something small. It weighed almost nothing. Your arms remember how carefully. )"],
	["wick","If anything comes back, I’ve got a page for it. Well. I had one. It’s been taken out. Very neatly. With a ruler.","shock"]],
"duel1":[
	["nettle","You are late. I walked, and I am a tortoise.","proud"],
	["wick","How did you even get past us?","shock"],
	["nettle","Confidence. Now. One examination. Swords up."],
	["nettle","When I lunge, do not run. Swing as I arrive. If you flinch I will know, and I will tell people.","angry"]],
"duel1b":[
	["nettle","...Hm. I yield. Mildly.","shock"],
	["wick","You beat her! I’m putting that in a list! I’m starting a second list!","happy"],
	["nettle","That turn of the wrist. High, then home. Nobody parries like that. Nobody was ever taught to.","sly"],
	["nettle","Except by one person. Who is me. And I have never had a pupil."],
	{"ask":"She is looking at your hands.","options":[
		["I don’t remember learning it.","nettle",[["nettle","No. Neither do I remember teaching it. And yet there it is, in your wrist, with my bad habits on it.","soft"],["nettle","That was an honest answer. I had given up on those. I shall remember it for both of us, since you do not seem able to."]]],
		["I taught myself.","",[["nettle","Then you have excellent taste in teachers.","proud"],["nettle","Hm. Come back to me when you have thought about that answer."]]]]},
	["nettle","I will be in the Waiting Room. Resting. Not because of you."]],
"end1":[
	["bombazine","STAND BACK! You are in the presence of BOMBAZINE! Explorer! Pathfinder! Discoverer of eleven oceans!","proud"],
	["wick","There are only four oceans."],
	["bombazine","I discovered some of them TWICE, madam.","proud"],
	["bombazine","I am not lost. I have been in this precise bush for three weeks entirely on purpose."],
	["wick","What’s in the bag?","sly"],
	["bombazine","NOTHING! Maps! Sandwiches! It is not a postman’s bag, if that is what you were going to say!","scared"],
	["wick","...I wasn’t."],
	["bombazine","Splendid! Then I shall ALLOW you to escort me to the Waiting Room. It is where lost things go. So I have heard. From lost people.","happy"],
	["wick","Look up! Six o’clock is lit again! One hour back, and nobody died. The list stands.","happy"]],

"hub1":[
	["tock","Oh, hello! Take a ticket. Welcome to the Waiting Room. It is where things go when they are between things.","happy"],
	["wick","What are you between?"],
	["tock","Appointments. I have been between the same two since spring."],
	["nettle","The doors go to the hours. The hours go to whoever took them. Sit down or do not. I am having the good chair.","proud"]],

"board":[
	["tock","Ah, you found the board! People have been pinning things to it. Mostly to you.","happy"],
	["tock","You can go back into any hour you have restored, and do it all over again, but against a clock. I volunteered to be the clock."],
	["tock","The other notices are wagers. Everybody here is sure you cannot do something. I have a list. It is alphabetical, and rude.","proud"],
	["tock","Nothing in there can be broken twice. The hour stays the way you left it. Only the bragging is real."]],
"board5":[
	["vesper","Somebody has left a board of things to do again. I thought it should stay up, until there is somebody to do them for."],
	["vesper","Any hour that you restored. Against a clock, or for a wager. None of it changes what happened. I did ask."]],

"arrive2":[
	["tock","Good evening! It is precisely noon. There is a one hundred and fourteen percent chance you are here to rescue me.","happy"],
	["wick","Is that... more than certain?"],
	["tock","I am a very accurate clock. I am right twice a day, and I have used both.","proud"],
	["tock","This is my orchard. It grows minutes. Something has wound it too tight and now it has opinions.","sad"],
	["wick","You’ve only got one hand."],
	["tock","Hm? Oh! So I have. I had two on Monday. I assumed I’d put it down somewhere. One does.","shock"],
	["tock","There is a spear of mine by the edge, for drains. Do mind the pistons. They are also awake."]],
"bombs2":[
	["tock","Ah. Fusewicks. Do not let them hug you. There is a nine percent chance of explosion.","scared"],
	["wick","Only nine?","happy"],
	["tock","The remaining ninety-one percent is also explosion. Swat them at each other!"]],
"tall2":[
	["wick","Have you noticed how neat it is? Up ahead. Somebody’s been through here with a ruler."],
	["almanac","They have, and thank you for noticing. One so rarely is.","happy"],
	["almanac","Almanac. Miss. Keeper of the Calendar. Fifty-two weeks, seven columns, no smudges. I am here about the mess.","proud"],
	["wick","Are you looking for Tuesday too?","happy"],
	["almanac","Looking for it? No, dear. I always know where everything is.","soft"],
	["almanac","And you. You do look well. I am so glad that it didn’t hurt.","happy"],
	["hero","( You have never seen her before. Your hand has already begun to wave. )","shock"],
	["wick","What didn’t hurt?","scared"],
	["almanac","Carry on. Do relight the hours, it makes them so much easier to count. I shall be just behind you with a dustpan.","happy"]],
"boss2":[
	["tock","The Overwinder. I built it to keep noon running on time. I may have used too much key.","scared"],
	["wick","How much is too much?"],
	["tock","It has not blinked since."]],
"end2":[
	["tock","Noon is lit. Listen, it is ticking. And I must tell you something, before I tidy it into something nicer.","sad"],
	["tock","He asked me for a jar. A gentleman in a tall hat. Very polite, very out of breath. “Could one build a jar,” he said, “large enough for a day?”"],
	["tock","He had it in his arms. The day. He was holding it the way one holds somebody.","sad"],
	["wick","So it was already broken? Before he had it?","shock"],
	["tock","I did not ask. It was such an interesting problem. One should always ask what the jar is for."],
	{"ask":"Tock’s one hand is going round and round.","options":[
		["You couldn’t have known.","tock",[["tock","That is statistically generous of you.","shock"],["tock","I shall think of it on bad afternoons. I have a small place where I keep such things.","soft"]]],
		["You should have asked.","",[["tock","Yes. That is the correct answer. It is the only one I have had all year.","sad"]]]]},
	["nettle","Tall hat. Sad shoes. That is the Evening. He used to watch the noon duels from the far edge of the sky."],
	["nettle","He collects things. He has never broken one in his life. You are looking for somebody else.","angry"]],

"hub2":[
	["almanac","Ah, the restoration committee. Two hours in and hardly a scorch mark. I have brought a form.","happy","offer"],
	["almanac","It says that whatever is found of Tuesday comes home to me. I look after the days that people cannot."],
	["wick","Cannot what?"],
	["almanac","Just that, dear. Cannot.","soft"],
	{"ask":"Sixty loose seconds, for a signature. Your hand already knows where the line is.","options":[
		["Sign it","signed",[["almanac","How lovely. The very same hand. People so often change it, the second time.","happy"],["wick","What second time?","scared"]]],
		["Put the pen down","self",[["almanac","Hm. You read it, this time.","sly"],["almanac","Never mind. Nothing is ever personal. I checked."]]]]},
	["nettle","I have fought a great many people. I have never been smiled at like that by any of them.","angry"]],

"arrive3":[
	["wick","Half past three. Oh no. Nobody has ever stayed awake through all of half past three.","scared"],
	["wick","Even the books are snoring. Tread softly, or bounce softly. The mushrooms are rather keen."],
	["wick","And do not sit down. I sat down once at half past three and it was still half past three for a year.","shock"]],
"echo3":[
	["wick","Lullaby bells! They sing in their sleep. Strike one, listen, and sing it back in the same order.","soft"]],
"sketch3":[
	["wick","Somebody’s been drawing in the margins. It’s you. Those are your ears. And there’s a little dot next to them.","happy"],
	["hero","( The dot has been drawn very carefully. It is on fire. It is laughing. )"],
	["wick","It’s dated Tuesday. I met you on Wednesday.","shock"],
	["hero","( The line is a little shaky. It is how you draw when you are trying to keep something. )","sad"],
	["wick","It’s a coincidence. Let’s not look at it any more. It gets sadder if you look at it.","scared"]],
"library3":[
	["wick","A post book! Every letter ever sent on a Tuesday. Look at this one, the same line every week..."],
	["wick","“From: the Evening. To: the Morning.” And under it, “From: the Morning. To: the Evening.”","soft"],
	["wick","They write to each other! Of course they do. They’ve never been in the sky at the same time.","shock"],
	["wick","Look, he asks what birds are like. He’s only ever seen them going home.","soft"],
	["wick","And she asks what stars are like, and he says... he says “rather like you, only further off, and there are more of them, which I have always felt was a mistake.”"],
	["wick","I’m fine. I’m a flame, we always look like this.","sad"],
	["wick","Here’s the last line. Three Tuesdays ago. “Morning to Evening. Given to the postman.” And then nothing. It never arrived."],
	["wick","...Who was the postman?","sly"]],
"boss3":[
	["wick","That’s the Hushkeeper. It eats the ends of stories so nobody has to be sad about them.","scared"],
	["wick","I had a favourite story once. I only remember it as far as “and then”.","sad"]],
"end3":[
	["nettle","The library is awake. I do not care for it. I was having a nap.","angry"],
	["bombazine","Marvellous work! I would have helped, but I was guarding the... rear. Of a different island.","happy"],
	["wick","Bombazine. There’s a book in there that says a postman lost a letter."],
	["bombazine","HA! Ha. Postmen! Unreliable fellows. Large. Handsome. I have never met one.","scared"],
	["wick","You’re sweating.","sly"],
	["bombazine","I am a MARINE ANIMAL, madam!","shock"],
	{"ask":"He is holding the bag with both flippers.","options":[
		["Say nothing. Let him get there.","bombazine",[["bombazine","...You are not going to ask.","shock"],["bombazine","Well. That is. I believe I hear an ocean.","sad"],["wick","He looked back. Did you see? He looked back twice.","soft"]]],
		["Open the bag.","",[["bombazine","I shall do no such thing! There is a sandwich in there of a very private nature!","angry"],["bombazine","Good DAY!"]]]]}],

"hub3":[
	["bombazine","Is it warm in here? It is warm in here. I may step out. For some weeks.","scared"],
	["almanac","Do sit, Captain. I was just telling the clock about my work.","happy"],
	["almanac","People come to me with a day they would rather not have had. I take it out for them. They sleep.","soft"],
	["tock","And where does it go?","shock"],
	["almanac","In a drawer, with a label. I am not a monster.","happy"],
	["nettle","And the people. Are they better?"],
	["almanac","They are lighter. It is not the same, but nobody has ever asked for one back.","soft"],
	["almanac","They do stand about in doorways, afterwards. As if they had come in for something.","sad"],
	["hero","( You are standing in a doorway. )","shock"]],

"arrive4":[
	["wick","Five o’clock! Everyone’s going home at once, including the weather.","shock"],
	["wick","This is the storm’s own Wind. Jump, and then jump again, on nothing at all. It’s disgusting and I love it.","happy"],
	["wick","If the floor glows yellow, be somewhere else. That’s good advice in general."]],
"bomb4":[
	["bombazine","Ah. You found me. I was just... leaving. Heroically. In the other direction.","scared"],
	["wick","Bombazine."],
	["bombazine","...I was going to deliver it. I want you to know that. It was the most important letter on my round.","sad"],
	["bombazine","But there was a fog, and I took a wrong turn, and I was late. And then I was so late that I was ashamed.","sad"],
	["bombazine","So I said I was an explorer. Nobody asks an explorer why he is not where he should be."],
	["bombazine","He has been sitting up there three weeks, waiting for the post. Because of ME.","sad"],
	{"ask":"He is holding out a small, very creased envelope.","options":[
		["It’s your round, postman.","bombazine",[["bombazine","I am not brave. I only ever described it.","sad"],["wick","You described it really well, though. You must have had a good look at it.","soft"],["bombazine","...You know where he is. I know where he is. I shall... consider the route.","shock"]]],
		["Give me the letter.","",[["bombazine","No! No. I. Hm.","shock"],["bombazine","How odd. I did not know I was going to say that.","soft"]]]]},
	["wick","We’ll all be late together. That’s practically a party.","happy"]],
"mem4":[
	["hero","( The station clock says eleven fifty-nine. It is a painting of a clock. You are very cold all at once. )","scared"],
	["hero","( Somebody was saying “please”. Over and over. You know the voice. You cannot think whose it is. )"],
	["wick","What? What is it? You’re looking at me like I’m about to go out.","scared"]],
"boss4":[
	["wick","Old Rush Hour! It’s been stuck in its own traffic for three weeks and it is furious.","shock"],
	["wick","Jump when the ground drums!"]],
"end4":[
	["wick","That’s five o’clock lit. One left. The dark one."],
	["wick","I told you I was from Tuesday. I didn’t say which bit.","sad"],
	["wick","I’m the end of it. Eleven fifty-nine. When I burn down, that’s the day done. It isn’t sad. It’s just what I’m for."],
	["wick","Only it didn’t happen. I remember getting ready. Then I remember falling, and somebody’s hands.","scared"],
	["wick","I’ve always supposed that I ran away. It’s the sort of thing I’d do. Isn’t it?"],
	{"ask":"Wick has burned very low.","options":[
		["I’d have run too.","",[["wick","Would you? You? You walk into things with teeth.","shock"],["wick","...That helps. I don’t know why that helps.","soft"]]],
		["I don’t think you did.","",[["wick","...Don’t say it like that. As if you’d been there.","shock"]]]]},
	["wick","Come on. Before I count to a big number."]],

"hub4":[
	["tock","I have done some arithmetic about the jar. I do not like it.","scared"],
	["tock","The day did not wear out. It stopped, cleanly, at eleven fifty-nine. One does not get that by accident."],
	["tock","One gets it by taking hold of the great clock and pulling the hand off. It would have been very hot. One would have had to want to.","shock"],
	["nettle","You. Show me your palms.","soft"],
	["hero","( There is a long scar across each of them. You had supposed that everybody had those. )","shock"],
	["nettle","...Finish your tea. We go up together tonight."]],

"arrive5":[
	["vesper","Good evening. It is always good evening. I have seen to that.","soft"],
	["wick","It’s him! Give back Tuesday!","angry"],
	["vesper","I intend to, little minute. The moment the post arrives. I am certain it is only delayed.","proud"],
	["vesper","If the day ends, you see, then the letter did not come. But it has not ended. So it may still. That is simply logic."],
	["vesper","And you.","shock"],
	["vesper","You look rested. I suppose that was the idea.","sad"],
	["wick","What does he mean?","scared"],
	["vesper","Do go home. The floor becomes unreliable after eleven.","soft"]],
"mid5":[
	["wick","He’s not even angry. I had a whole speech for if he was angry.","sad"],
	["nettle","Grief with good posture. The most dangerous kind."],
	["wick","Nettle! You came!","happy"],
	["nettle","I was asleep nearby. Go on up. I will hold the stairs. They look at me strangely.","proud"]],
"boss5":[
	["vesper","You have come a long way to tell me that it is late.","soft","","shot:wide;dusk"],
	["vesper","Each day I come in, and the sky is still warm where she was standing. That is all I have ever had of her. Warm sky, and Tuesdays.","sad","","shot:close"],
	["vesper","I will not turn the page on a letter that has not come.","","","shot:low"],
	["wick","If you never let the day end, there’s never another morning! You’re the one keeping her out!","angry"],
	["vesper","...That is not logic. That is only true.","shock","","shot:close;dim"],
	["vesper","En garde.","angry","","shot:low;lit"]],
"phase5":[
	["vesper","I remember every sunset I ever made. Allow me to show you some.","proud"]],
"rescue5":[
	["bombazine","POST! POOOOOST! Special delivery! Mind your heads!","proud"],
	["wick","BOMBAZINE!","happy"],
	["bombazine","I got lost FOUR times on the way here! I asked for DIRECTIONS! It was the bravest thing I have ever done!","happy"],
	["bombazine","I cannot give it to him while he is swirling about like that. Hold him still, there’s a good hero!"]],
"ending":[
	["bombazine","Sir. One letter. Three weeks late. It is entirely my fault and I am not an explorer.","sad","","shot:wide;dusk"],
	["vesper","...It is her handwriting. The ink still has sunlight in it.","shock","","shot:close"],
	{"ask":"His hands are shaking too much to open it.","options":[
		["Turn round. It’s his letter.","vesper",[["hero","( You look at the stars for a while. There are more of them than there need to be. )","soft"],["vesper","...Thank you. I shall tell you one line. She left the light on.","soft"]]],
		["Ask him to read it out.","",[["vesper","“Dear Evening. Every day I leave the sky warm for you, in case your hands are cold.”","soft"],["vesper","“You asked if we might ever meet. I think we do, you know. Twice a day. We just call it something else.”","sad"]]]]},
	["vesper","She asks about tomorrow. And I have been sitting on it.","sad","","shot:close;lit"],
	["wick","So give it back! Open the jar!","happy"],
	["vesper","I have not been keeping the day in, little minute. I have been keeping it together. It was broken when I found it.","sad"],
	["vesper","Somebody had climbed the great clock at one minute to midnight, and torn the long hand out of its face. I heard it from the other side of the sky.","","","shot:low;dusk"],
	["wick","Who?","shock"],
	["vesper","I should think it is on their back.","soft","","shot:over;dim"],
	["hero","( The Bellblade is warm. It has always been warm. It is exactly the length of a minute. )","shock","","picture:clock"],
	["hero","( You were very high up. Somebody was saying “please”. And a small voice said: “It’s all right. It’s only midnight.” )","sad","","shot:hero"],
	["wick","It was you.","shock","","picture:"],
	["wick","You stopped the whole day. How can you not remember that? I’d remember that.","sad","","shot:close"],
	["vesper","Nobody forgets a thing like that, little minute. One has to ask.","soft"],
	["almanac","And it was asked so nicely.","happy","point","shot:wide;lit"],
	["almanac","It was raining. “Take it out,” you said. “All of it. I can’t carry it home.” So I did. I have the form here.","soft","","shot:low"],
	{"if":"signed","say":[["almanac","And then you signed a second one. I did think that was thorough.","sly"]]},
	["almanac","One day, unwanted. Returned to the proper authority. Do stand clear of the perforations.","proud","cut","shot:low"],
	["wick","No. No no no, I’m still in it, I’m the end of it, I’m still","scared","","shake;shot:close"],
	["hero","( It makes a very small sound. Like a page. )","shock","","tear;shot:hero;dim"],
	["hero","( There is no list. There is nobody shouting. It is extremely quiet. )","sad","","shot:alone"]],

"hub5":[
	["vesper","Do come in. Mind the floor, some of it has been filed.","soft"],
	["hero","( The Waiting Room has never been empty before. There is a thimble on the counter, with tea in it, gone cold. )","sad"],
	["vesper","Miss Almanac has all of Tuesday now. Your friend was at the very end of it.","sad"],
	["hero","( This is what you asked for. You had forgotten that it would be so quiet. )","sad"],
	["vesper","The others went after her. They did not come back. There is only one place they can have been put."],
	["vesper","It is not on any clock. But I have spent a good deal of time at the end of the day, and I know where the door is.","proud"],
	["vesper","It opens at thirteen."]],

"arrive6":[
	["hero","( White. Not snow, not light. Paper. Nobody has written anything here. )","sad","","sad"],
	["vesper","Do not sit down. If you sit down in a place like this you become a margin.","soft"],
	["vesper","This is where she files what does not fit. The thirteenth hour. The thirtieth of February. A great many birthdays."],
	["vesper","I am afraid I have come without being asked. I find I cannot sit and wait for things any more.","soft"],
	["hero","( You look at your shoulder. There is nobody on it. )","sad"],
	["vesper","No. She is in what was torn. And what is torn goes to the tower to be shredded, at the end of the week.","sad"],
	["vesper","It is Saturday. I looked."]],
"nettle6":[
	["shadow","You were quicker at noon."],
	["nettle","I was younger at noon.","angry"],
	["vesper","It is her shadow. She fought it for forty years, until the day it stopped turning up. I suppose this is where it went."],
	["nettle","It says I taught nobody. Forty years a champion and I left nothing behind but a good chair.","sad"],
	{"ask":"The shadow raises its blade. High, then home. So do you.","options":[
		["You taught me.","nettle",[["nettle","...High, then home.","shock"],["nettle","It was a Tuesday. You came up my hill in the rain and asked how one stops a thing that cannot be stopped. I said: politely.","soft"],["shadow","Hm. That is a good pupil. I shall go in, then. My feet are cold."]]],
		["Then teach me now.","nettle",[["nettle","Ha! In the middle of a fight? On blank paper?","shock"],["nettle","...Elbow up. There. That is all of it. That is the entire secret.","soft"],["shadow","Hm. I shall go in, then."]]]]},
	["nettle","Where is the loud one? It is too quiet. I dislike it. Tell me who to hit.","angry"]],
"shadow6":[
	["vesper","Things that were left out, all of them. They are not wicked. They would only like to be on a list.","sad"],
	["nettle","Then we will put them down gently. Swords up."]],
"tock6":[
	["hero","( Tock is standing very straight. His key has stopped. His one hand points at nothing. )","sad"],
	["vesper","He has run down. He must have been winding everybody else.","sad"],
	["hero","( There is a note pinned to him, in case somebody tidy finds it. “DO NOT FILE. ONLY RESTING.” )"],
	{"ask":"The key is stiff and very cold.","options":[
		["Wind him. Slowly. Count for him.","tock",[["tock","...four, five, six! Good evening! I dreamed I was on time. It was awful, nobody was pleased to see me.","happy"],["tock","You counted. I heard you. Nobody ever counts for the clock.","soft"]]],
		["Give him the Bellblade to hold.","tock",[["tock","Oh! OH! That is my... no. That is not mine at all. That is very much bigger than mine.","shock"],["tock","But thank you for thinking so. It is a kind mistake. I collect those.","soft"]]]]},
	["tock","The bridge out of here is stuck. I believe I can persuade it. I shall ask it what it is FOR."]],
"hold6":[
	["tock","If that truly is the long hand of the great clock, then it still has its minute in it. The one you stopped."],
	["tock","Hold it up and it will do it again! Only for a breath. The day is over, there is nothing left to stop but a second or two.","happy"],
	["vesper","That is a dangerous thing to teach somebody who misses someone.","sad"],
	["nettle","That is exactly who should have it."]],
"bomb6":[
	["bombazine","LAND HO! I have discovered an entirely blank continent! I am on the very edge of the map! There IS no map!","happy"],
	["nettle","Are you lost?"],
	["bombazine","MADAM! I am the only person here who is NOT! I have been lost in better places than this for YEARS!","proud"],
	{"ask":"Everybody is looking at the postman.","options":[
		["Lead the way, Captain.","bombazine",[["bombazine","...Nobody has ever. Hm. Something in my eye. It is an ocean.","sad"],["bombazine","RIGHT! Everything that is thrown away is thrown DOWN. So the bin is that way. And above a bin, there is always a desk!","proud"]]],
		["Which way is the tower?","",[["bombazine","That way! I can smell the pencils! There is always a desk above a bin!","proud"]]]]},
	["vesper","That is, I am sorry to say, extremely sound."]],
"boss6":[
	["vesper","The Unfiled. Every day that was ever left out, all in one coat."],
	["tock","There is a leap year in there! And somebody’s entire August!","shock"],
	["bombazine","Is it cross?","scared"],
	["nettle","You would be."]],
"end6":[
	["hero","( Something is stuck to the inside of the last page. It is the first page of a list. The one that was cut out. )","shock"],
	["hero","( “TUESDAY. Things to do. One: breakfast. Two: everything. Three: tell my friend it’s all right. They’ll say it isn’t.” )","sad"],
	["vesper","I do not suppose you need me to say it."],
	["hero","( You fold it once. You put it where she used to sit. )","angry"],
	["nettle","Good. Now you look like a pupil of mine."]],

# The first time the Small Hours are opened, and the first time anybody sees
# them through to morning. Whose night it was is left for the player to notice.
"night_open":[
	["tock","There. Twelve of them, all in a row. They were behind the boiler, with the good string.","happy"],
	["hero","( They are very quiet. One of them is still warm. )"],
	["tock","They are not off any clock of mine. Somebody used them all up in a single night, and then put them where nobody would have to look at them.","soft"],
	["nettle","Everybody has a night like that. One does not ask whose.","soft"],
	["tock","I had not got as far as whose. I was going to ask why they are so heavy.","sad"]],
"night_won":[
	["hero","( There was a chair by the window, in every one of them. It was always the same chair. )","soft","","shot:hero"],
	["tock","And was there anybody in it?","scared","","shot:close"],
	["hero","( No. But the cushion was warm. And somebody had kept count along the windowsill, in pencil. All twelve. )","soft","","shot:hero"],
	["tock","All twelve? People do not usually count the last one. By then they have dropped off.","soft"],
	["nettle","Then they sat it out to the end. There is no other way to win against a night.","proud"],
	["hero","( Four strokes, and one across. You have always done your fives like that. )","shock","","shot:alone"]],
"hub6":[
	["tock","That is everybody. I counted twice, once in each direction.","soft"],
	["bombazine","Then let us wait no longer! In the Waiting Room! Ha! That was a joke. I am very frightened.","scared"],
	["nettle","I will take the noon gate. Tock, the gears. Captain, the letterbox. She will not have thought to lock the letterbox."],
	["vesper","And I shall hold back the dark. I am, after all, mostly made of it.","proud"],
	["vesper","You have the only thing she needs, and the only thing we need. Do try not to let go of it.","soft"]],

"arrive7":[
	["almanac","You are exactly on time. I do admire that, even now.","happy"],
	["almanac","You think that I took something from you. Do try to remember which of us knocked on whose door.","soft"],
	["hero","( You are holding a list. )","angry"],
	["almanac","Yes, we found several of those in the wastepaper. Do come up. Mind the edges, they’re very sharp. I am rather proud of them.","proud"],
	{"if":"signed","say":[["almanac","And you have signed for it twice. Sixty seconds, paid in full. You are what I call a regular.","sly"],
		{"ask":"She is holding the form up to the light.","options":[
			["Give the seconds back. Tear it up.","self",[["almanac","That is not how one... you have TORN it. That was a CARBON COPY.","shock"],["hero","( Your name comes away in your hand. It is nice to have it back. )","proud"]]],
			["It is only a form.","",[["almanac","That is what everybody says. It is why they work so well.","happy"]]]]}]}],
"gate7":[
	["nettle","Noon gate. Held. There were forty of them. I asked them to leave.","proud"],
	["nettle","Go on. And if you get the chance to be merciful, remember that I shall be told about it, and be unbearable."]],
"gears7":[
	["tock","I have asked the gears what they are for! They did not know! Nobody had ever asked them!","happy"],
	["tock","So they have stopped to think about it. You have, I estimate, exactly enough time.","proud"]],
"post7":[
	["bombazine","Came in by the letterbox! It was SNUG! I have delivered eleven complaints directly to her desk!","proud"],
	["bombazine","And I found this under the blotter. She has kept it for years.","soft"],
	["hero","( A child’s calendar, drawn in crayon. Every square is coloured in but one. “Tues. Nobody came.” )","sad"]],
"boss7":[
	["almanac","There. The last one in, and the door shut behind you. That is how it ought to be done.","happy","","shot:wide"],
	["hero","( You put the crayon calendar on the desk between you. )","soft"],
	["almanac","...That is not yours.","shock","","shot:close"],
	["almanac","It was my birthday. It was a Tuesday. I had written everybody’s names on little cards.","sad","","shot:close;dusk"],
	["almanac","I sat very straight until it got dark. And I found that if I folded the day small enough, it stopped.","soft","","shot:high;dim"],
	["almanac","It was the first one that I ever took out. So do not tell me that I don’t know what I am selling.","angry","cut","shot:low;lit"]],
"phase7a":[
	["almanac","Do hold still! You are making it UNTIDY!","angry"]],
"phase7b":[
	["wick","HELLO! HELLO! I’M IN THE BIN! IT’S ME! I’M IN THE BIN AND I’VE BEEN COUNTING!","happy","","back"],
	["hero","( ! )","shock"],
	["almanac","That minute has been CANCELLED.","angry"]],
"fall7":[
	["almanac","But then there will only be... bits. All over the floor. Who is going to put it back in order?","sad","","shot:high;dusk"],
	{"ask":"She has cut herself on the edge of a page. She does not seem to have noticed.","options":[
		["Whose names were on the cards?","mercy",[["almanac","...I could tell you all of them.","shock"],["almanac","Nobody has ever asked me that. I had an entire column for it.","sad"]]],
		["It was always personal.","",[["almanac","Yes.","sad"],["almanac","I did check, you know. I checked every year.","sad"]]]]},
	["wick","You came. You came and got me. You don’t even like paperwork.","happy","","shot:close;lit"],
	["wick","I remembered something, in the bin. I didn’t run away. I wasn’t even frightened.","soft","","shot:sky;dusk"],
	["wick","I’d said goodnight. You were the one saying please.","soft"],
	["hero","( Yes. )","sad","","shot:hero"],
	["wick","I’m not cross. Nobody’s ever broken anything that big for me.","soft","","shot:close"]],
"count7":[
	["tock","If I may. There is a hole in that clock, and I have been looking at it. It is exactly one minute wide.","soft","","shot:wide;lit"],
	["wick","I know. That’s me.","sad"],
	["tock","It is one minute wide. It does not say anywhere whose.","soft","","shot:close"]],
"final7":[
	{"ask":"The great clock is waiting. The Bellblade is very warm.","options":[
		["Say goodnight. Put the hand back.","end:back",[]],
		["Not yet. Keep hold of it.","end:keep",[]],
		["Ask the others what they kept.","end:gold",[]]]}],
"short7":[
	["tock","We have {total}. It wants sixty. I have counted in both directions.","sad"],
	["wick","It’s all right. It was a lovely thing to ask.","soft"],
	["hero","( There are people here you never quite said the right thing to. There are letters still out there. It could be sixty, one day. )","sad"]],
"endback":[
	["hero","( It fits. Of course it fits. )","soft","","picture:back"],
	["wick","There. That’s all I was trying to tell you, the first time.","happy"],
	["wick","You’ll want to know what to do with tomorrow. I’ve no idea. I never got that far. You’ll have to tell me."],
	["wick","I’m not the last minute there is, you know. I’m only Tuesday’s. They have those every week.","soft","","dusk"],
	["wick","Fifty-seven. Fifty-eight. Oh, it’s not dark at all. It’s just... quiet. Fifty-nine...","soft","","dim"]],
"endkeep":[
	["wick","You’re not going to? Really? We just... stay?","shock"],
	["hero","( You are holding it very tightly. )","sad","","picture:keep"],
	["wick","All right. Tuesday, then. We could have breakfast. And after that we could have breakfast.","happy"],
	["vesper","I know that face. I wore it for three weeks.","sad","","picture:;shot:close;dusk"],
	["vesper","I will not stop you. I have not the right. But she will be standing in the warm sky, wondering where I am.","sad"],
	["wick","...Oh.","sad"],
	["wick","We can go back up whenever you want, you know. The clock’s not going anywhere. That’s sort of the problem with it.","soft","","shot:alone"]],
"endgold":[
	{"if":"nettle","say":[["nettle","It rained on my hill, one afternoon, and somebody came up it to ask me something. I was keeping that.","soft"]]},
	{"if":"tock","say":[["tock","Somebody was kind to a clock that had stopped. I put it in a jar. I believe I know now what the jar was for.","happy"]]},
	{"if":"bombazine","say":[["bombazine","The look on a gentleman’s face when the post came. I take it out on Sundays. You may have it.","proud"]]},
	{"if":"vesper","say":[["vesper","A few moments in which somebody looked at the stars, and not at me. You cannot imagine how long they were.","soft"]]},
	{"if":"self","say":[["hero","( And one of your own. The walk up to the clock. She was telling you about toast. You have only just got it back. )","sad"]]},
	["hero","( And out of the envelopes, everything that people had meant to say, and not got round to. {letters} seconds of it. )","soft"],
	["hero","( {total}. )","shock"],
	["wick","That’s not eleven fifty-nine. That’s never been before. There’s nothing in it yet.","shock","","shot:close"],
	["wick","What do I do with it?","scared","","shot:high"],
	["nettle","Whatever you like. That is generally the idea.","soft"],
	["hero","( The hand goes home. Tuesday ends, the way a good day does, all at once and with everybody still talking. )","soft","","picture:gold"],
	["hero","( And one minute later, there is still somebody on your shoulder. )","happy","","picture:;shot:hero;lit"]],

"epilogue_back":[
	["nettle","Wednesday. Hm. Overrated.","proud"],
	["tock","There is a zero percent chance that I am crying. I have used that one already as well.","sad"],
	["bombazine","Postman Bombazine, reporting! I have delivered nine letters today. Two of them to the correct houses!","proud"],
	{"if":"mercy","say":[["almanac","I have opened all the drawers. Some people have come for theirs. They stay for tea. I had not planned for tea.","soft"]]},
	{"unless":"mercy","say":[["tock","Somebody has filled in every birthday on the wall calendar. In very neat pencil. Nobody saw who.","soft"]]},
	["wick","Psst. It’s me. It’s Tuesday.","happy"],
	["wick","Sit down. I’ve only got the one day, and I don’t want to spend it on me. How were the others?","soft"],
	["hero","( You tell her. All six. It takes until dark, and nobody minds. )","happy"]],
"epilogue_keep":[
	["wick","Good morning! It’s Tuesday!","happy"],
	["tock","It is precisely the same as yesterday. I have never been so accurate. I do not care for it.","sad"],
	["nettle","I beat my shadow again. In the same way. At the same time.","sad"],
	["wick","I’ve been thinking. About the clock. No rush. We’ve got ages.","soft"],
	["wick","That’s what I’ve been thinking about.","sad"]],
"epilogue_gold":[
	["wick","It’s Wednesday. I’ve never seen one. It’s got a completely different smell.","happy"],
	["nettle","She has been like this since midnight.","soft"],
	["bombazine","Post for the spark! First she has ever had! I ran! I was not lost ONCE! I took a map!","proud"],
	["almanac","Somebody asked for a day back. Nobody ever had. I had to look up how it is done.","soft"],
	["almanac","It throws the whole page out. I have decided to like it.","happy"],
	["tock","And there is somebody at the door. Two somebodies. There is a one hundred percent chance that you should look.","happy"],
	["morning","Oh! It’s you. You’re much taller than your handwriting.","shock"],
	["vesper","And you are... yes. Exactly that. That is exactly what I thought.","shock"],
	["morning","We only have a minute.","soft"],
	["vesper","I am told it is a very good one.","happy"],
	["wick","That’s my minute. I lent it to them. Look at them. Look.","happy"],
	["wick","...Right. New list. “Times we nearly lived.” Number one.","proud"]],
"found0":[
	["wick","A glove! Just the one. It’s got a tiny sword sewn on it.","shock"],
	["wick","I know somebody who only ever hides one hand behind her back.","sly"]],
"found1":[
	["wick","It’s a cog. It’s got “41” scratched on it. And a very small smiley face.","soft"],
	["wick","How many cogs does Tock say he’s got? Forty. He says it a lot.","shock"]],
"found2":[
	["wick","A bookmark! Somebody stopped at page nine. Who stops at page nine?","shock"],
	["hero","( It smells of armour polish. On the back, in tiny letters: “No kissing so far.” )","happy"]],
"found3":[
	["wick","It’s a map! It’s got one road on it and one house, and an arrow that says home, do not lose.","shock"],
	["wick","...Oh, Bombazine.","soft"]],
"found4":[
	["hero","( A coat button. When you tip it, a sunset runs round the edge. )","soft"],
	["wick","He’s been doing his coat up wrong for three weeks and nobody had the heart to say.","soft"]],
"found5":[
	["hero","( A red crayon, worn right down. Somebody has bitten the end, thinking hard. )","soft"],
	["hero","( It is the red of every ring round every Tuesday you have seen so far. )","sad"]],
"keep0":[
	["nettle","That is not mine.","angry"],
	["nettle","It is the left one. I have been telling people it was a style of fencing.","sad"],
	["nettle","My first pupil sewed that on. The stitching is dreadful. I have never let anybody mend it.","soft"],
	["nettle","Hold out your hand. No. Like this. NOW wait for the blow. You see? There was always more time than you thought.","proud"]],
"keep1":[
	["tock","Forty-one! But that is not possible. I have forty. I count them every night to get to sleep.","shock"],
	["tock","And I always lie there feeling there is one missing. I assumed that was simply what evenings were like.","sad"],
	["tock","Oh! Oh, it goes just HERE. Oh, that is much quieter. Give me your weapon, quickly, before I cry on something electrical.","happy"]],
"keep2":[
	["nettle","I do not read romances.","angry"],
	["hero","( You say nothing. You hold out the bookmark. )","happy"],
	["nettle","...Does he come back for her? On page ten?","scared"],
	["nettle","Do not tell me. I shall find out like anybody else. Sitting down. With a biscuit.","soft"],
	["nettle","And you: next time you fall, tuck your shoulder. The first one is free, if you do it properly.","proud"]],
"keep3":[
	["bombazine","My map! The one my mother drew! I told everybody I had it by heart!","shock"],
	["bombazine","I did not have it by heart. I have been living in the letterbox.","sad"],
	["bombazine","It is only one road! Look! It was only ever one road!","happy"],
	["bombazine","I shall go for supper. And I shall tell you a postman’s secret: they ALL keep change in the left pocket.","proud"]],
"keep4":[
	["vesper","I had wondered about the draught.","shock"],
	["vesper","It came off the night I ran up the clock tower. I did not notice. One does not, when one is running towards something.","sad"],
	["vesper","It holds the last few seconds before dark. They are the slow ones. Do borrow them.","soft"]],
"keep5":[
	["almanac","Where did you find that? I have looked in every drawer. I have looked under H, for Hurt.","shock"],
	["almanac","I drew a ring round it, you know. Every year. In case somebody walked past and wondered what it was for.","sad"],
	["almanac","When is yours? No, do not be modest. Hold still. There. A ring right round it. Now nobody can miss.","happy"]],
"keep6":[
	["wick","It’s a candle. A birthday one. It’s never been lit.","shock"],
	["wick","I’ve never had a birthday. I’ve only had a day.","soft"],
	["wick","Hold it still. I’m going to be very careful.","soft"],
	["wick","There! That’s me, that is. That bit’s me. You carry it. Then you’ve always got one more than you thought.","happy"]]
}

# Said along the way without stopping anybody: hour, then lines in order.
const BANTER = {
	0:[["wick","That teapot is an island. Somebody’s having a very big breakfast."],["wick","Don’t look down. I looked down. It’s just more six o’clock."],["wick","Do you hum? You’re humming. I know that one. How do I know that one?"],["wick","You keep looking behind you. There’s nobody there. I checked. Twice, because of you."],["wick","I’ve decided toast is just bread that’s been told off."],["wick","Six o’clock’s got a smell. It’s dew, and butter, and somebody being kind to a cat."],["wick","If you ever get lost, stand still and shout. That’s what I do. I don’t get found, but it passes the time."]],
	1:[["wick","No shadows! They’re all underneath us. Mine tickles."],["wick","Tock says these trees grow minutes. I ate one. I feel slightly later."],["tock","I am with you in spirit! My spirit is also running a little behind."],["wick","Nettle fought her own shadow for forty years. I can’t even win against a hiccup."],["wick","That kettle’s got a union badge. I think we’re the ones in the wrong here."],["tock","Do not worry about the steam. It is mostly opinions."],["wick","Every belt in here is going somewhere else. How does anybody get anywhere?"]],
	2:[["wick","Shhh. That book just rolled over."],["wick","If you hear me snoring, hit something. Not me."],["wick","Why would anybody eat the end of a story? That’s where the cake is."],["wick","The pages smell like rain. Did it rain on Tuesday? I ought to know that."],["wick","I read a page while you were jumping. It was upside down. The dragon still won."],["wick","If I had a book, I’d want it to be short, and for somebody to cry at the end, but in a nice way."],["wick","You turn pages like you’ve done it before. Everything you do is like you’ve done it before."]],
	3:[["wick","Lost umbrella. Lost umbrella. Lost... is that somebody’s trombone?"],["wick","I can see lightning! It’s like me, but with no manners!"],["wick","Everybody’s in such a hurry to get home. I never had to think about what home was."],["wick","One more hour after this one. Then it’s the late one. Then it’s... anyway! Jump!"],["wick","A weathercock only knows one thing, and it changes its mind about it."],["wick","Is it still a race if nobody else is going our way?"],["wick","That window’s got a cake in it. I’m not saying anything. I’m just saying where the window is."]],
	4:[["wick","It’s so quiet up here. You can hear the candles thinking."],["wick","I know these stairs. I came down them very fast."],["wick","If I go a bit dim it’s only the altitude."],["wick","Whatever’s at the top. Thank you. I’m saying it now in case it gets loud."],["wick","That star’s got the same name as me. It says so on the chart. “Wick. Very small. Rather loud.”"],["vesper","You are both making excellent time. I say so with some regret."],["wick","If a lamp goes out, you can light it again. I’m just mentioning it. As a fact. About lamps."]],
	5:[["vesper","She talked a great deal, your friend. I find I keep leaving gaps for her."],["nettle","Walk as if the ground is there. Usually it takes the hint."],["tock","I make it exactly thirteen o’clock! I have never been able to say that before!"],["bombazine","Left at the nothing! Straight on past the other nothing!"],["bombazine","I have been painted! I am a DIFFERENT SHAPE in green!"],["vesper","Somebody has been sick with worry in this margin. One can tell by the crossings out."],["nettle","The paper ones fight in pairs. So do we. Ours is better, it argues."],["tock","I have tidied one thing here. I put a chair next to another chair. They look happier."]],
	6:[["nettle","Shoulders down. Chin up. You are going to be magnificent, and I shall say I was not watching."],["tock","The third gear from the top would like you to know it is rooting for you."],["bombazine","I am in the WALLS! Do not be alarmed! It is a very large letterbox!"],["vesper","The dark is quite well behaved this evening. I told it who you were."],["nettle","A metronome is only a coward with good timing. Break its nerve."],["tock","I met a clock in there who has never been late. We had nothing to say to each other."],["bombazine","I have posted myself to Friday! It cost ONE STAMP!"],["vesper","I looked in at Tuesday again. I have left the light on."]]}

# Rotating small talk in the Waiting Room, by chapters finished.
const CHAT = {
"bombazine":[
	["Lost? I? Madam, I am THOROUGHLY ELSEWHERE.","I once stared down a tiger for six hours. It turned out to be a rug. It had no idea who it was dealing with."],
	["Ticket number eight thousand and two. They are on nine. I have excellent posture for waiting.","This lounge reminds me of the Antarctic. Fewer chairs in the Antarctic."],
	["The secret of navigation is confidence. The other secret is a map. I have the first one."],
	["If anyone asks about a letter, you never saw me. If anyone asks about a sandwich, it was like that already."],
	["...Go on ahead. I am only tying my shoe. It is a very long shoe."],
	["I keep looking at your shoulder. I expect everybody does. I am sorry. I shall look at your hat."],
	["I have written my will. It is mostly about sandwiches."],
	["Ninety-one letters delivered! And one duck. The duck was not addressed. We talked it through."]],
"nettle":[
	["Spend your seconds on your sword arm. Seconds spent on hats are wasted.","A shield is just a door you are scared behind."],
	["At noon nobody has a shadow. I fought mine for forty years. I won when it stopped turning up."],
	["A knight of paper will block a plain cut all day. So do not send a plain cut. Send the hammer.","I am not asleep. I am ambushing a dream."],
	["You are improving. I dislike how proud I am.","Change weapons in the middle of a thought. Nobody can parry a thought."],
	["He will be polite. Do not be fooled. Parry the manners."],
	["I do not say comforting things. I will be standing next to you. It is the same thing, but taller."],
	["Eat something. You cannot storm a building on nerves. I have tried. One gets shaky around the second floor."],
	["The Evening came to watch me duel. He stayed until the end. He clapped."]],
"tock":[
	["Welcome to the Waiting Room! Your estimated wait is minus four minutes.","The Endless Queue is through there. It is a fight that does not stop. People find it relaxing."],
	["I have calculated the odds of success. They are a number."],
	["The nurses with the lamps mend everybody else. It is very admirable. Hit them first.","I built a jar for a day. I am now building a door for one. It seems only polite."],
	["Do you know, I have been “almost six” since I was made. It is a hopeful sort of hour."],
	["Midnight has never once been wound. Whatever is up there has been holding it by hand."],
	["I have set out her cup. It is a thimble. I know she is not here. The probability of cups is separate."],
	["If this does not work, it has been a statistically remarkable pleasure."],
	["It is exactly now! I checked. It is my first correct answer and I would like it framed."]],
"almanac":[
	["Do mind the carpet."],["Do mind the carpet."],["People do come back, you know. They never remember why. I make them tea."],["I do so like a queue. It is the only honest shape."],["Up you go, dear. I shall be along to collect."],["..."],["..."],
	["Your birthday is in the book. I have underlined it. Twice. I am trying not to be strange about it."]],
"morning":[["I have an hour before sunrise. I thought that for once I would use the front door."]],
"vesper":[["..."],["..."],["..."],["..."],["..."],
	["I have never been in a room in the daytime. Everything is so... certain."],
	["I have left her a note, in case. It says where I have gone. I have never had anywhere to have gone before."],
	["I have written back. It took all evening. I believe that is what evenings are for."]]
}

const FALLS = [
	"Death-adjacent incident number %d. I’m not upset. I’m KEEPING RECORDS.",
	"Number %d! We went down! I specifically said not down!",
	"That’s %d. For the record, I closed my eyes for most of it.",
	"%d now. The clouds are starting to recognise us.",
	"Incident %d. You flapped. It didn’t help, but I respected it."]
# Without Wick, somebody else has to say something.
const QUIET_FALLS = ["That is %d, I believe. She would have wanted it written down.","Number %d. I have put it on her list. I hope that is all right."]
const CHEERS = ["Yes! Hit it again! It’s still a bit there!","I helped! With the shouting!","That’s what you get for being hollow!","Did you see us? I saw us!","OFF the edge! Goodbye! Write to us!"]
const MEETINGS = {
	"met11":"An umbrella! Nothing hurts them under there. Hit the one HOLDING it!",
	"met12":"It’s spilling on PURPOSE! Don’t stand in the ink. Fire lights it. Under THEM, I mean!",
	"met13":"It’s serving BREAKFAST at us! Three slices, then it has to reload. That’s when!",
	"met14":"Mind the spout! Run round with it, or jump it. And pour some WATER on that!",
	"met15":"It went under the FLOOR! Watch the pages! Dodge when it bulges, or thump the ground!",
	"met16":"It’s breathing US in! Run the other way! It gets dizzy after. I would too.",
	"met17":"Where did it go?! It has to light its candle to see you. Hit it THEN!",
	"met18":"She’s made of paper! If she comes in two, keep out of the middle!",
	"met19":"Jump on the TOCK! And everybody hurries when that thing’s ticking. Get it first!",
	"met_late":"That one’s wearing a crown. They only give you that for staying late. It won’t flinch!"}
const PARRIES = ["MANNERS!","Nettle would nod at that. Slightly.","You can just DO that?!"]

# Shouted across the ring when a champion changes its tune.
const TAUNTS = {
	"Dame Nettle":[["nettle","Good. That was the polite half."]],
	"The Overwinder":[["tock","Oh dear, it has called the Fusewicks! Bat them BACK at it!"],["tock","It is now one hundred and ninety percent wound!"]],
	"The Hushkeeper":[["wick","It ate the middle of my sentence! It ate the"],["wick","Don’t let it finish! No, DO let it finish! Whichever one is bad for it!"]],
	"Old Rush Hour":[["wick","It’s brought more traffic!"],["wick","It’s honking! That’s how you know it’s nearly done!"]],
	"The Unfiled":[["nettle","It is getting cross. Good. Cross is slow."],["tock","It is mostly Februaries now! Aim for the Februaries!"]]}

# Undelivered post: three for each hour, then one more each from its second act.
const LETTERS = [
	["To the moon","You left your light on again. We don’t mind. The cat likes it."],
	["To whom it may concern","It has stopped concerning me, so I am passing it on. Good luck."],
	["To Dame Nettle","I demand a rematch. Yours, your shadow. P.S. Noon doesn’t suit me. How is four?"],
	["To the sea","Please return my left boot. I will be needing it for the other foot."],
	["To Grandmother","I have eaten the emergency cake. It was not an emergency. It is now."],
	["To Tock","Your warranty expired yesterday. Or will do. We could not tell from your form."],
	["To the author","Loved it, but why does it end? Could you please write “and then” at the bottom?"],
	["To the signatory","Thank you for your custom. You may feel a little light. Please do not go looking. A."],
	["To the one with ears","You left your umbrella on my hill. It is still raining. It suits you. N."],
	["To Number Nine","You keep getting my post, and I keep getting your weather."],
	["To the thunder","Sorry I shouted back. I was only little."],
	["To Captain Anybody","I would like to be an explorer. I am large and I get lost easily. Is that enough? B."],
	["To tomorrow","No rush."],
	["To the Morning","I thought I saw you today, at the very edge. It was only a window. It was still nice. E."],
	["To Wick","If you’re reading this, you made it all the way to the end and you didn’t run. Told you. Love, Wick."],
	["To the thirtieth of February","We had the party anyway. There was a hat for you. It is still on the chair."],
	["To nobody","I expect you get a lot of these. I hope somebody reads them to you."],
	["To my shadow","You may have four o’clock. I was never using it. Come in when it is cold. N."],
	["To Miss A.","I am sorry we did not come on Tuesday. We had it down as Wednesday. We felt dreadful. We did not know how to say so."],
	["To the Evening","If you ever get a minute. M."],
	["To whoever stopped the clock","I was ready, you know. But nobody has ever held on to me like that. W."],
	["To the cook","We weighed ourselves on your scales. The spark says she is a teaspoon. Thank you for the toast."],
	["To the manager","I have worked here since noon and it is still noon. When is my break?"],
	["To chapter ten","Sorry about chapter nine. It didn’t know you were coming."],
	["To Mother","I am quite well and not at all lost. How is the house? Which one was it? B."],
	["To a small star","I could not find you a box, so I have hung you by the window. E."],
	["To the scissors","You said I could keep the last one. You said she looked like a friend. A."],
	["To Tuesday","There is a nail for you. There has always been a nail for you. I could not take it out. A."]]

const WARES = [
	{"id":"edge","name":"Long Edge","cost":60,"note":"Every weapon reaches further."},
	{"id":"heart1","name":"Stout Heart","cost":80,"note":"One more heart."},
	{"id":"magnet","name":"Loose Change","cost":90,"note":"Seconds drift towards you."},
	{"id":"thanks","name":"Good Manners","cost":120,"note":"A parry restores a heart, now and then."},
	{"id":"wave","name":"Full Stop","cost":150,"note":"The last stroke throws an elemental bolt."},
	{"id":"heart2","name":"Stouter Heart","cost":180,"note":"Another heart."},
	{"id":"sky","name":"Second Thoughts","cost":220,"note":"Double jump with every element."}]
