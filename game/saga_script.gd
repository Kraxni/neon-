extends RefCounted
## Every spoken line of The Missing Tuesday.
## A line is [speaker, words, mood, pose, cue]; only the first two are needed.
## A choice is {"ask", "options": [[label, what is remembered, reply lines]]}.
## {"if" or "unless": something remembered, "say": lines} depends on the past.
## For the cues see stage_cue() in saga.gd, for the poses saga_cast.gd.
##
## What happened, which nobody ever says in one go: the hero and Wick had one
## whole day together. At its last minute she said goodnight, and the hero could
## not bear it, and tore the hand off the great clock. That did not make it any
## easier to carry, so the hero asked Miss Almanac to take the day out of them.
## The Evening found the pieces and has been holding them together.
##
## What it costs. A day holds on to the ones beside it. Take one out and the week
## comes undone: first one forgets things, then people, then that one has
## forgotten. Nettle loses the end of a sentence, Tock loses Nettle, and then
## Miss Almanac offers Bombazine what the hero once asked for, and he says yes.
##
## How they talk. Wick runs on, shortens everything, and goes very plain when it
## hurts. Nettle gives orders. Tock corrects himself, and is worst with figures.
## Bombazine is LOUD when he lies and quiet when he does not. The Evening does
## not finish a sentence that hurts. Miss Almanac is kind, and never jokes. The
## hero only thinks. In French, Nettle says “vous” until the thirteenth hour.
##
## Leave the clues as clues. Wick believes that she ran away; let her. Nobody
## says who was saying “please” before she remembers it herself.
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
"prologue":[
	["wick","Don’t scream. I’ve already done it, for both of us.","happy","","shot:close"],
	["wick","Quick question. What was yesterday?"],
	["hero","( Monday. )","","","shot:hero"],
	["wick","And today?","","","shot:over"],
	["hero","( Wednesday. )"],
	["wick","There. You said it, and you didn’t even blink.","shock","reach"],
	["wick","There’s a day missing. A whole one. People walk round the hole and never look down.","","","picture:week"],
	["wick","I’m Wick. I fell out of it. I think I ran away. That’s what I’ve been telling people.","sly","","picture:falling"],
	["hero","( There is dried ink on your fingers. You have not written anything. )","sad","hold","picture:"],
	["wick","Silly question. Do we know each other?","soft","clasp","shot:close"],
	{"ask":"She is looking at your face as if there were a name written on it.","options":[
		["No.","",[
				["wick","No. No, course not. I’d know.","soft"]]],
		["I’m not sure.","",[
				["wick","Me neither. It’s annoying.","sly"]]]]},
	["wick","The way back in is up there. Hour by hour, like stairs. Somebody’s put the steps out.","","point","shot:sky"],
	["wick","I keep a list of the times we nearly die. It’s at zero. I’d like it to stay a short list.","happy","","shot:close"]],
"arrive1":[
	["wick","Six in the morning. Smell that? Wet grass. And toast, a long way off.","happy"],
	["wick","Hours are places, in here. This one’s been taken apart. Not smashed. Unscrewed.","sad"],
	["wick","Somebody meant to put it back. Pick up the blue bits, they’re seconds. We’ll need them."]],
"nettle1":[
	["nettle","Halt. Who goes there?","angry","point"],
	["wick","Just us! It’s six in the morning!","scared"],
	["nettle","Dame Nettle. Champion of noon. I train at six. Alone.","proud","crossed"],
	["nettle","That blade. Where did you get it?","","point","shot:over;1.5~on:hero"],
	["hero","( It was in your hand when you woke up on Wednesday. It was warm. )","","raise"],
	["nettle","You hold it like an umbrella. Correct that.","","","1.0~pose:slump"],
	["nettle","Three crates. Go.","","point"]],
"nettle1b":[
	["nettle","Good. Listen. I say things once.","","still"],
	["nettle","Four cuts. The fourth one lifts them. Jump after them, and go on cutting.","","cut"],
	["nettle","When they see stars, finish it. Or push them over the edge. Both are honest."],
	["nettle","When a blow arrives, strike at that instant. Not before. It goes back where it came from.","","crossed"],
	["nettle","I taught somebody that, once. It was raining, and they","soft","think","shot:close"],
	["nettle","...I have lost the end of that sentence. I had it this morning.","shock","still","shot:eyes"],
	["wick","That’s the hole. It starts with the ends of sentences.","scared","hide"],
	["nettle","Then do not stand there. Go.","angry","point"]],
"husks1":[
	["wick","Inklings! They come up when an hour’s been emptied. It’s what’s left at the bottom of the pen.","scared"],
	["wick","You hit them. I’ll shout. Everybody’s got a job.","happy","cheer"]],
"tock_tease":[
	["wick","Two crystals and no bridge. They want a bit of Fire. Throw some, or go and hit them.","","point"]],
"mem1":[
	["hero","( You know this place. You ran through it. You were not running away. )","sad","","shot:hero"],
	["hero","( You were carrying something very small. Your arms remember how carefully. )","","cup"],
	["wick","You’ve gone quiet. You’re always quiet, but this is a different one."],
	["wick","If it comes back, I’ve got a page for it. Well. I had. It’s been taken out. Really neatly. With a ruler.","shock"]],
"duel1":[
	["nettle","You are late.","proud","crossed"],
	["wick","We left before you! You’re a TORTOISE!","shock"],
	["nettle","I do not stop to chat."],
	["nettle","When I lunge, do not run. Strike as I arrive. If you flinch, I will see it.","angry","salute","shot:low"]],
"duel1b":[
	["nettle","Stop. Do that again.","shock","still","shot:close"],
	["nettle","That turn of the wrist. High, then home.","","salute"],
	["nettle","Nobody parries like that. I invented it. I have never shown it to a soul.","sad","think","1.7~on:hero;1.8~pose:hold"],
	["wick","Then how come..."],
	["nettle","I am aware of the question.","angry"],
	{"ask":"She is looking at your hands.","options":[
		["I don’t remember learning it.","nettle",[
				["nettle","And I do not remember teaching it. So there are two of us.","soft"],
				["nettle","That was an honest answer. I shall keep it.","soft","heart"]]],
		["Nobody taught me.","",[
				["nettle","Wrong.","angry"],
				["nettle","Come back when you have a better one.","","crossed"]]]]},
	["nettle","I shall be in the Waiting Room. I have a sentence to finish."]],
"end1":[
	["bombazine","STAND BACK! You are in the presence of BOMBAZINE! Explorer! Discoverer of eleven oceans!","proud","hips"],
	["wick","There’s four."],
	["bombazine","I discovered some of them TWICE!","proud"],
	["wick","What’s in the bag?","sly","point","0.9~on:bombazine;react:bombazine:scared:hold"],
	["bombazine","NOTHING! Maps! A sandwich! It is NOT a postman’s bag!","scared","hold"],
	["wick","...Nobody said postman.","","","on:bombazine;react:bombazine:shock:still"],
	["bombazine","No. No, quite right. Nobody did.","sad","","shot:close"],
	["bombazine","WELL! I shall ALLOW you to walk me to the Waiting Room!","proud","hips"],
	["wick","Look up! Six o’clock’s lit! That’s one stitch back in.","happy","","shot:sky"]],
"hub1":[
	["tock","Good evening! Or good morning. One of the two, I have it written down. Welcome to the Waiting Room.","happy","bow"],
	["tock","This is where people end up when they have lost a day. They come in, they sit down, and they ask me what they came for."],
	["wick","What do you tell them?"],
	["tock","That I shall look it up. I have nowhere to look it up.","sad","slump"],
	["tock","A day holds on to the ones beside it, you see. Take one out, and the week comes undone.","","think","shot:close"],
	["tock","First one forgets things. Then people. Then one forgets that one has forgotten. After that it is quite peaceful, actually.","sad","","dusk;2.6~on:nettle;react:nettle:sad"],
	["wick","How long have we got?","scared"],
	["tock","Until Sunday night. It is Wednesday. Well. I am fairly sure it is Wednesday.","scared","","lit"],
	["nettle","The doors lead to the hours. We light them all. That is the whole plan.","","point"],
	["nettle","Take this. I do not come when I am called. I come when that rings.","","offer","hold:nettle:bell;shot:close"],
	["tock","That is the bell from my counter!","shock","","shot:both:nettle"],
	["nettle","In a fight, ring it. Once. I have other things to do.","","crossed","pass:hero"]],
"board":[
	["tock","Oh, you found the board! People pin things to it. Dares, mostly. Mostly for you.","happy"],
	["tock","You can go back into any hour you have lit, against the clock. I am the clock. I volunteered, I think.","","hips"],
	["tock","What you mended stays mended. I do check.","soft"]],
"board5":[
	["vesper","Somebody left a board of things to do again. I have not taken it down. It seemed... early."],
	["vesper","Any hour that you lit. None of it changes what happened. I did ask.","sad"]],
"arrive2":[
	["tock","You came! I had worked it out, there was a one hundred and fourteen percent chance of it! No. Sorry. That is my temperature.","happy","cheer"],
	["tock","This is my orchard. It grows minutes. Something has wound it up, and I have lost the... the thing one turns the other way.","scared"],
	["wick","You’ve only got one hand."],
	["tock","I had two on Monday. I thought I had put it down somewhere.","shock","think"],
	["tock","There is a spear of mine by the edge. Do take it. And mind the pistons, they are not, strictly speaking, off.","","point"]],
"arm1":[
	["tock","You found it! High Tide! I built it to unblock a drain. It unblocked the drain. And the wall. And the neighbours.","happy"],
	["tock","Change to Water and it comes to your hand. Change back, and there is your sword again.","","point"],
	["wick","Press the number while you’re swinging! The new one starts with its best hit!","happy"]],
"arm2":[
	["wick","It’s a hammer. It’s asleep. Look, it’s breathing.","soft"],
	["wick","The label says The Long Nap. “Whoever it meets lies down.”"]],
"arm3":[
	["wick","Two little swords! No. They’re second hands. Off a clock. The very fast one, twice."],
	["hero","( They are already ticking in your grip. )"]],
"bombs2":[
	["tock","Fusewicks. Do not let them hug you. There is a nine percent chance that they explode.","scared"],
	["wick","Nine’s all right."],
	["tock","Per second! I ought to have said per second! Bat them at each other!","shock","reach"]],
"tall2":[
	["wick","It’s tidy here. It’s really tidy. Who tidies up in the middle of a disaster?"],
	["almanac","Somebody has to, dear.","soft","clasp","shot:close"],
	["almanac","Miss Almanac. I keep the calendar. When a day is too much for somebody, I put it away for them.","happy"],
	["wick","We’re looking for Tuesday!","happy"],
	["almanac","I know you are. I always know where everything is.","soft"],
	["almanac","And you. How well you look. Are you sleeping?","happy","reach"],
	["hero","( You have never seen her before. Your hand is already waving. )","shock","wave","shot:hero"],
	["almanac","I am so glad that it didn’t hurt.","soft","","shot:close"],
	["wick","What didn’t hurt?","scared","","0.9~on:hero;react:almanac:soft:clasp"],
	["almanac","Do go on. I shall be just behind you, with the dustpan.","happy","clasp","1.9~go:almanac:out"]],
"boss2":[
	["tock","The Overwinder. It keeps noon on time. I gave it a little turn of the key. Then another. I was upset.","scared"],
	["wick","How many?"],
	["tock","I lost count. I never lose count.","sad"]],
"end2":[
	["tock","Noon is lit. Thank you. And now I must tell you something, quickly, before I arrange it into something nicer.","soft"],
	["tock","A gentleman came. Tall hat. Quite out of breath. He asked whether one could build a jar large enough for a day.","sad","think","dusk"],
	["tock","He had it in his arms. One does not carry a thing that way. One carries a person that way.","sad","hold","shot:close"],
	["wick","So it was already broken.","shock"],
	["tock","It was dripping on my floor. And I said: “What an interesting problem.” That is what I said to him.","sad","slump","2.0~on:wick"],
	{"ask":"Tock’s one hand is going round and round.","options":[
		["It wasn’t your fault.","tock",[
				["tock","That is... statistically, that is very generous.","shock"],
				["tock","I am going to keep that. I have a little drawer for such things. There is nothing else in it.","soft","heart"]]],
		["You should have asked him.","",[
				["tock","Yes. I do have the right answer. It is three weeks late, that is all.","sad"]]]]},
	["nettle","Tall hat. Sad shoes. That is the Evening.","","","lit"],
	["nettle","He picks things up. He has never broken one. Somebody else did that.","angry","crossed"]],
"hub2":[
	["tock","Good evening, madam! I don’t believe we have been introduced.","happy","bow","face:tock:nettle;face:nettle:tock"],
	["nettle","...Tock. We have had tea together every day for forty years.","shock","still","shot:close;face:nettle:tock;face:tock:nettle;react:tock:happy"],
	["tock","Have we? Oh. Oh dear. Was I good company?","scared","","face:tock:nettle;face:nettle:tock;shot:both:nettle"],
	["nettle","Passable.","soft","","face:nettle:tock;face:tock:nettle"],
	["nettle","Dame Nettle. Champion of noon. How do you do.","sad","bow","face:nettle:tock;face:tock:nettle;react:tock:happy:bow;shot:both:tock"],
	["wick","First it’s things. Then it’s people.","sad"],
	["almanac","It needn’t be sad, you know. It is only sad for as long as one can tell.","soft","clasp","shot:low;go:almanac:tock"],
	["almanac","I have brought you a form. Whatever you find of Tuesday comes home to me. Sixty seconds, for your trouble.","happy","offer","go:almanac:hero;hold:almanac:form;shot:close"],
	{"ask":"Your hand already knows where the line is.","options":[
		["Sign it","signed",[
				["almanac","The very same hand. People so often change it, the second time.","happy"],
				["wick","What second time?","scared","","hold:almanac:"]]],
		["Put the pen down","self",[
				["almanac","Ah. You read it, this time.","sly","","hold:almanac:;shot:close"],
				["almanac","Never mind. It isn’t personal. It never is. I check.","soft"]]]]},
	["nettle","I have been hit by professionals. Not one of them smiled like that.","angry","crossed","hold:almanac:;go:almanac:home"],
	["tock","If you ring my bell, I could come as well. I can hold a minute back by the sleeve. Not for long.","soft","","go:tock:hero;shot:close"]],
"arrive3":[
	["wick","Half past three in the afternoon. Nobody’s ever stayed awake through all of it.","scared"],
	["wick","Don’t sit down. I sat down once. It was half past three for a year."]],
"echo3":[
	["wick","Lullaby bells. Hit one, let it sing, then play it back in the same order.","soft"]],
"library3":[
	["wick","It’s the post book. Every letter anybody ever sent on a Tuesday. It’s the same two names, every single week."],
	["wick","“From the Evening, to the Morning.” “From the Morning, to the Evening.”","soft"],
	["wick","They’ve never met. They can’t. When she comes in, he’s already gone.","shock"],
	["wick","He asks her what birds are like. He’s only ever seen them going home.","soft","","shot:close"],
	["wick","She asks about stars. He says they’re a bit like her, only further off.","sad"],
	["hero","( She has stopped reading out loud. You wait. )"],
	["wick","Last line. Three weeks ago. “From the Morning, to the Evening. Given to the postman.” And after that, nothing.","sad"],
	["wick","...What postman?","sly"]],
"sketch3":[
	["wick","Somebody’s drawn in the margin. It’s you! Those are your ears! And there’s a little dot next to you.","happy","point"],
	["hero","( The dot is on fire. It is laughing. Somebody took a long time over it. )","","hold","shot:hero"],
	["wick","It says Tuesday. We met on WEDNESDAY.","shock","","shot:close"],
	["wick","It’s some other dot. There must be loads of dots.","scared"],
	["hero","( That is how you draw when you are trying to keep something. )","sad"]],
"boss3":[
	["wick","That’s the Hushkeeper. It eats the ends of stories. It thinks it’s being kind.","scared"],
	["wick","I used to have a favourite. I only know it up to “and then”.","sad"]],
"end3":[
	["nettle","The library is awake. So am I. Regrettable."],
	["wick","Bombazine. There’s a book in there about a postman."],
	["bombazine","HA! Postmen! Never met one! Handsome fellows, I’m told! VERY unreliable!","scared","hips"],
	["wick","You’re holding that bag really tight.","soft","","on:bombazine;react:bombazine:scared:hold"],
	{"ask":"He is holding it with both flippers.","options":[
		["Say nothing. Wait.","bombazine",[
				["bombazine","You’re not going to ask.","shock","hold"],
				["bombazine","I was going to say it. Just now. I had my mouth open.","sad","hold","shot:close"],
				["bombazine","Tomorrow. I shall say it tomorrow. GOOD DAY!","scared","","1.8~go:bombazine:out"]]],
		["Open the bag.","",[
				["bombazine","There is a SANDWICH in there! It is a PRIVATE sandwich!","angry","hold"],
				["bombazine","GOOD DAY!","scared","","0.5~go:bombazine:out"]]]]},
	["nettle","He will say it. He needs one more day.","soft"]],
"hub3":[
	["bombazine","I should like to say something. To everybody. Before supper.","sad","hold","shot:close"],
	["bombazine","I am not... The truth is that I am not an...","sad","still","go:almanac:bombazine;1.7~on:almanac;react:almanac:soft:reach"],
	["almanac","Oh, Captain. Look at you. Three weeks, and it still hurts.","soft","reach","face:almanac:bombazine;face:bombazine:almanac;shot:both:bombazine"],
	["almanac","I could put it away for you. Only that one day. You wouldn’t feel a thing.","soft","clasp","face:almanac:bombazine;face:bombazine:almanac;shot:close;2.0~on:bombazine;react:bombazine:sad:slump"],
	["wick","Don’t listen to her! Bombazine! SAY it!","angry","reach","react:bombazine:scared:still;1.6~on:bombazine"],
	{"ask":"He looks at you. He looks very tired.","options":[
		["Shake your head.","",[
				["bombazine","I know. I know. But only for tonight.","sad","slump","shot:eyes"]]],
		["Look away.","",[
				["bombazine","No. Quite. One can’t ask that of people.","sad","slump","shot:eyes"]]]]},
	["almanac","There we are.","happy","cut","dusk;face:almanac:bombazine;face:bombazine:almanac;shot:both:bombazine;react:bombazine:sad:still;react:tock:scared:hide;react:nettle:shock"],
	["hero","( It makes a very small sound. You have heard it before. )","shock","","snip;shot:hero;dim"],
	["bombazine","HELLO! What a splendid room! Is this somebody’s bag?","happy","hips","shot:close;lit"],
	["tock","It is... it is yours.","scared","","face:tock:bombazine;face:bombazine:tock;shot:both:bombazine"],
	["bombazine","Mine? Good heavens, no. I am an explorer.","happy"],
	["hero","( His voice does not wobble at the end. He is not lying any more. )","sad","","shot:hero"],
	["almanac","You see? Lighter.","happy","clasp","shot:low;go:almanac:hero"],
	["almanac","They do stand about in doorways, afterwards. As if they had come in for something. It passes.","soft","","react:bombazine:sad:think;1.8~on:bombazine"],
	["hero","( You are standing in a doorway. )","shock","","shot:alone"]],
"arrive4":[
	["wick","Five o’clock. Everybody’s going home at once. Even the weather."],
	["wick","He asked if it was somebody’s bag. He’d carried it for three weeks.","sad"],
	["wick","That’s Wind, that is. Jump, then jump again, on nothing. And if the floor goes yellow, don’t be on it.","","point"]],
"bomb4":[
	["bombazine","HELLO AGAIN! I followed you! I am told that this bag is mine! It weighs a TON!","happy","hips"],
	["wick","Open it.","soft"],
	["bombazine","There is only a letter. “To the Evening.” It’s all creased. Somebody kept taking it out and putting it back.","","hold","hold:bombazine:letter"],
	["bombazine","And a note. “Too late now. Say you’re an explorer.”","shock"],
	["bombazine","What a dreadful thing to have done. Who would do that?","sad","","shot:close;dusk"],
	["hero","( He looks at the note for a long time. The rain gets into the ink. )","","","on:bombazine;react:bombazine:sad:hold"],
	["bombazine","...That is how I do my B.","shock","still","shot:eyes"],
	["wick","You could just not know. Nobody’d say anything.","soft"],
	["bombazine","I have tried that already, apparently.","soft"],
	["bombazine","I don’t remember it. Not one bit of it. But it’s my writing. So it was me.","sad","heart"],
	{"ask":"He holds the letter out to you. His flipper is shaking.","options":[
		["It’s your round, postman.","bombazine",[
				["bombazine","I’ll get lost.","scared","hold"],
				["wick","So ask the way."],
				["bombazine","ASK? ...Does that work?","shock"]]],
		["I’ll take it for you.","carried",[
				["bombazine","Yes. Yes, that’s safer. Thank you.","sad","offer","1.2~pass:hero"],
				["hero","( It weighs nothing at all. He goes on holding out his flipper. )","sad","offer","1.6~on:bombazine;react:bombazine:sad:offer"]]]]},
	["bombazine","If you’re ever in trouble, RING! I shan’t remember why I’m running. But I’ll RUN!","proud","hips","shot:close"]],
"mem4":[
	["hero","( The station clock says one minute to midnight. It is only painted on. You are cold, all at once. )","scared","","shot:hero;dim"],
	["hero","( Somebody is saying “please”. Over and over. You know that voice. )"],
	["wick","What? Why are you looking at me like I’m about to go out?","scared","","shot:close;lit"]],
"boss4":[
	["wick","Old Rush Hour! It’s been stuck in its own traffic for three weeks! When the ground drums, jump!","shock"]],
"end4":[
	["wick","That’s five o’clock lit. There’s only the dark one left."],
	["wick","I said I was from Tuesday. I didn’t say which bit.","sad","","shot:close;dusk"],
	["wick","I’m the end of it. The very last minute. When I’ve finished burning, that’s the day done.","sad"],
	["wick","It isn’t sad. It’s like being the last page. Somebody’s got to be.","soft"],
	["wick","Only I never did it. I remember getting ready. I remember somebody’s hands.","scared","","1.8~on:hero;1.8~pose:hold"],
	["wick","I’ve always said I ran away. It’s the sort of thing I’d do.","sad"],
	{"ask":"Her flame has gone very small.","options":[
		["I’d have run too.","",[
				["wick","No you wouldn’t. ...But thanks.","soft"]]],
		["I don’t think you ran.","",[
				["wick","Then what happened?","shock"],
				["hero","( You don’t know. The trouble is that you nearly do. )","sad"]]]]},
	["wick","Come on. Before I think about it.","","","lit"]],
"hub4":[
	["hero","( Wick has fallen asleep in a thimble. Everybody waits until they are sure. )","","","asleep;shot:wide;dusk"],
	{"if":"signed","say":[
		["hero","( You were humming. You cannot find the rest of the tune. You had it this morning. )","sad"]]},
	["tock","I have done the sum about the jar. Twice. I was hoping to be wrong.","scared","","face:tock:nettle;face:nettle:tock;shot:both:nettle"],
	["tock","The day did not wear out. It was stopped. Cleanly, at one minute to midnight.","sad","","shot:close;2.6~on:nettle;react:nettle:shock:still"],
	["tock","One would have to climb the great clock, take hold of the long hand, and pull. It would burn. One would really have to want to.","shock","reach"],
	["nettle","You. Show me your hands.","","point","shot:close;go:nettle:hero"],
	["hero","( There is a long scar across each palm. You had supposed that everybody had those. )","shock","hold","shot:hero;dim"],
	["nettle","And that is not a sword. Look at the length of it.","sad","still","0.4~on:hero;0.4~pose:raise"],
	["tock","Oh.","","","shot:eyes;react:nettle:sad:still"],
	["nettle","Does the little one know?","soft","","shot:close;dusk;1.3~on:wick"],
	["nettle","Then wrap them up. You burned them on the teapot. That is what you will say.","","offer","hold:nettle:cloth"],
	{"ask":"She is holding out a strip of clean cloth.","options":[
		["Wrap your hands. Say nothing.","hid",[
				["nettle","Good. After midnight. Not before.","","","pass:hero"],
				["hero","( It is a good bandage. You feel worse than you did without it. )","sad","hold","1.4~hold:hero:"]]],
		["Wake her up. Tell her.","told",[
				["wick","What? What is it? Why’s everybody got that face on?","scared","","awake;shot:close;lit;hold:nettle:"],
				["hero","( You turn your hands over. )","sad","hold"],
				["wick","...That’s as long as a clock hand.","shock","","shot:eyes"],
				["wick","I asked you. The very first day. I asked you if we knew each other.","sad","","shot:close"],
				["wick","I need to be somewhere that isn’t your shoulder. For a bit.","sad","away","shot:close"],
				["nettle","That took more nerve than anything I could teach you.","soft"]]]]},
	["nettle","We go up tonight. Finish your tea.","","crossed","lit;hold:hero:;hold:nettle:cup"],
	["tock","Are you coming too, madam? I do hope so. You remind me of somebody I like.","soft","","face:tock:nettle;face:nettle:tock;shot:both:nettle"],
	["nettle","...Yes. I am coming.","sad","still","face:nettle:tock;face:tock:nettle;shot:eyes"]],
"arrive5":[
	["vesper","Good evening. It is always good evening, now. I have seen to that.","soft","bow"],
	{"unless":"told","say":[
		["wick","It’s him! Give back Tuesday!","angry","reach"]]},
	{"if":"told","say":[
		["wick","Give back Tuesday. Please. We’re having a row, and we need it.","angry"]]},
	["vesper","I mean to. The moment the post arrives. It is only... delayed.","proud"],
	["vesper","If the day ends, then the letter did not come. But the day has not ended. So you see.","","think"],
	["vesper","And you. You look rested.","shock","still","shot:close"],
	["vesper","I suppose that was the idea.","sad"],
	["wick","What’s that supposed to mean?","scared"],
	["vesper","Do go home. After eleven the floor becomes...","soft"],
	["hero","( He does not finish. There is less floor than there was. )","","","shot:hero"]],
"mid5":[
	{"unless":"told","say":[
		["wick","Nettle! You came!","happy"],
		["nettle","I am holding the stairs. They were leaning."],
		["wick","How are your hands? You’ve had that on all day. Let’s see. I’m good with burns.","soft"],
		["hero","( The cloth comes loose before you can close your fingers. )","shock","hold","shot:hero;dusk;hold:hero:cloth;1.2~hold:hero:"],
		["wick","That’s not a teapot.","shock","","shot:eyes"],
		["nettle","Little one.","sad"],
		["wick","You knew. ...You BOTH knew?","shock","","1.1~on:nettle;react:nettle:sad:slump"],
		["nettle","I was waiting for a good moment.","sad","slump"],
		["wick","I’m ONE MINUTE LONG! And you were waiting for a good MOMENT?","angry","reach","shot:close"],
		["wick","I asked you. The very first day. I asked you if we knew each other.","sad","","dim"],
		["wick","And when you found out, you told me it was a teapot.","sad"],
		["wick","I’ll light the way. That’s my job. But I’m not sitting on you.","","away"],
		["nettle","That was my doing. Go on up. Do not run after her. Walk.","sad","slump","lit"]]},
	{"if":"told","say":[
		["nettle","I am holding the stairs. They were leaning."],
		["wick","I’ve been thinking. For nine hundred steps. I counted."],
		["wick","You didn’t have to tell me. I was asleep. You could have just let me be asleep.","soft","","shot:close"],
		["wick","I’m still cross. But I’m going to be cross from here.","soft"],
		["hero","( Your shoulder is warm again. )","soft","","shot:hero"],
		["nettle","I told you to hide it from her. I was wrong. Do not get used to hearing that.","soft"]]}],
"say_dark4":[
	["wick","Those things put candles out. That’s all they do. One of them looked at me like I was next on the list.","scared"],
	{"unless":"told","say":[
		["hero","( She has come back as far as your hands. She does not look at you. )","soft","cup","shot:close"],
		["wick","I’m not back. I’m cold. It’s different.","sad"]]},
	["hero","( You close your hands round her. The scars are exactly in the way. )","sad","cup"],
	["wick","...Did it hurt?","soft","","shot:close;dusk"],
	{"ask":"She is asking about the clock.","options":[
		["I don’t remember.","",[
				["wick","That’s the worst thing you could have said. ...Keep your hands like that.","sad"]]],
		["Not as much as this.","",[
				["wick","...Good. No. Not good. You know what I mean. Keep your hands like that.","soft"]]]]}],
"say_ride4":[
	["wick","I know this banister. I came down it. Really fast. Somebody was carrying me.","shock"],
	["hero","( You remember the wind. You remember somebody laughing, and not which of you it was. )","soft"],
	["wick","...One go. Then I’m cross again.","happy"]],
"boss5":[
	["vesper","You have come all this way to tell me that it is late.","soft","","shot:wide;dusk"],
	["vesper","Each day I come in, and the sky is still warm where she was standing. That is all I have ever had of her.","sad","heart","shot:close"],
	["vesper","I will not turn the page on a letter that has not come.","","still","shot:low"],
	["wick","If the day never ends, there’s never a morning! It’s YOU keeping her out!","angry","reach"],
	["vesper","...I had thought of everything but that.","shock","still","shot:close;dim"],
	["hero","( That is not true. You can see it. He has thought of it every night. )","","","shot:hero"],
	["vesper","En garde.","angry","salute","shot:low;lit"]],
"phase5":[
	["vesper","I remember every sunset I ever made. Allow me.","proud","cheer"]],
"rescue5":[
	["bombazine","POST! POOOOOST! Mind your heads!","happy","cheer"],
	["wick","BOMBAZINE!","happy"],
	{"unless":"carried","say":[
		["bombazine","I got lost FOUR TIMES! And I ASKED THE WAY! A lady drew me a MAP!","proud","hips"]]},
	{"if":"carried","say":[
		["bombazine","Give me back that letter! It’s MY round! I was halfway home, and I couldn’t STAND it!","proud","reach"]]},
	["bombazine","I can’t hand a letter to a gentleman who is WHIRLING! Hold him still!","","point"]],
"ending":[
	["bombazine","Sir. One letter. Three weeks late. I can’t remember why, but it was my fault.","sad","offer","shot:wide;dusk;hold:bombazine:letter"],
	["vesper","...Her handwriting. There is still sun in the ink.","shock","hold","shot:close;pass:vesper"],
	{"ask":"His hands are shaking too much to open it.","options":[
		["Turn your back. It’s his letter.","vesper",[
				["hero","( You look at the stars. There are more of them than there need to be. )","soft","","shot:sky"],
				["vesper","...Thank you. One line, then. She has left the light on.","soft","heart","shot:close"]]],
		["Ask him what it says.","",[
				["vesper","“Every day I leave the sky warm for you, in case you have cold hands.”","soft","hold"],
				["vesper","“I hear that we meet twice a day. People stop in the street to look. Nobody has thought to tell us.”","sad","hold"]]]]},
	["vesper","She writes about tomorrow. And I have been sitting on it.","sad","","shot:close"],
	["wick","So let it go! Open the jar!","happy","","lit;hold:vesper:"],
	["vesper","I was not keeping it in, little minute. I was keeping it from falling apart.","sad","hold"],
	["wick","I know. It was already broken. I know who. What I don’t know is why.","sad"],
	["hero","( You were very high up. Your hands were burning. Somebody was saying “please”. )","shock","reach","picture:clock;dim"],
	["hero","( It was you. And a very small voice was saying: “It’s all right. It’s only midnight.” )","sad","hold","shot:hero"],
	["wick","...That’s me. That’s my voice.","shock","","picture:;shot:close"],
	["wick","I was saying goodnight. And you wouldn’t let me.","soft"],
	["wick","You broke a whole day so that I wouldn’t go out.","soft"],
	["wick","That’s the stupidest thing anybody’s ever done for me. ...It’s the only thing anybody’s ever done for me.","sad"],
	{"unless":"told","say":[
		["hero","( She is on your shoulder again. She does not mention it. )","soft","","shot:hero;dusk"]]},
	["wick","But hang on. How come you didn’t know?","","think","shot:close;lit"],
	["wick","You don’t forget a thing like that. You CAN’T forget a thing like that.","scared"],
	["vesper","No. One has to ask.","sad","slump","shot:close"],
	["almanac","And it was asked so nicely.","happy","clasp","shot:wide;react:vesper:shock:still;react:bombazine:scared:hide;react:wick:scared"],
	["almanac","It was raining. There you were at my door. “Take it out,” you said. “All of it. Her too.”","soft","","shot:low;dusk;hold:almanac:form"],
	{"if":"signed","say":[
		["almanac","And then you signed again. I did think that was thorough.","sly"]]},
	["wick","...“Her too.”","shock","still","shot:close;dim;hold:almanac:"],
	{"ask":"Everybody is looking at you.","options":[
		["It’s my writing. So it was me.","owned",[
				["bombazine","...Yes. That’s how one says it.","soft","heart","shot:close"],
				["wick","You had me taken OUT?","sad","","shot:eyes"]]],
		["I don’t remember.","",[
				["wick","No! You wouldn’t! That was the whole IDEA!","angry","","shot:close"]]]]},
	["almanac","One day, not wanted. Back to its drawer. Do stand clear of the dotted line.","proud","cut","shot:low;lit"],
	["wick","No. Wait. Wait, I haven’t finished being angry with","scared","reach","shake;shot:close"],
	["hero","( A very small sound. Like a page. )","shock","reach","tear;shot:hero;dim"],
	["hero","( Your shoulder is lighter. )","sad","slump","shot:alone"]],
"hub5":[
	["vesper","Do come in. Mind the floor. Some of it has been put away.","soft"],
	["hero","( There is a thimble on the counter, with tea in it. It is still a little warm. )","sad","slump","shot:hero"],
	["vesper","The others went after her. Dame Nettle was first through the door. They have not...","sad"],
	["vesper","Miss Almanac has the whole of Tuesday now. On Sunday night she shreds whatever nobody has claimed."],
	["hero","( This is what you asked for. It is very quiet. )","sad","slump","shot:alone;dusk"],
	["vesper","I might have warned you, at the foot of the stairs. I said that you looked rested. As warnings go, that was... insufficient.","sad","","shot:close;lit"],
	["vesper","There is an hour that is on no clock. I have spent a good deal of time at the end of the day. I know where the door is.","proud"],
	["vesper","That bell will not bring any of them, now. It might bring me. I have never been sent for. I believe that I should like it.","soft","","shot:close"]],
"arrive6":[
	["hero","( White. Not snow. Not light. Paper. )","sad","","sad"],
	["vesper","The thirteenth hour. She puts here whatever does not fit. The thirtieth of February. A great many birthdays."],
	["vesper","Do not sit down. One sits down, and one becomes a margin.","soft"],
	["hero","( You look at your shoulder. You have done it every ten steps. )","sad","slump","shot:hero"],
	["vesper","I waited three weeks for something to come up my stairs. I do not recommend it. Today I thought that I might... go down.","soft","heart","shot:close"],
	["vesper","It is Saturday. I looked."]],
"nettle6":[
	["shadow","You were quicker at noon.","","","face:shadow:nettle;face:nettle:shadow"],
	["nettle","I was younger at noon.","angry","salute","face:nettle:shadow;face:shadow:nettle;shot:both:shadow"],
	["vesper","Her shadow. She fought it for forty years, until the day it did not turn up."],
	["nettle","It says that I leave nothing behind me but a good chair. It is right.","sad","slump","shot:close"],
	{"ask":"The shadow raises its blade. High, then home. So do you.","options":[
		["You taught me.","nettle",[
				["nettle","...It was raining.","shock","still","shot:eyes"],
				["nettle","You came up my hill, soaked through, and asked me how one stops a thing that cannot be stopped. I said that one does not. And I taught you to parry.","soft","heart"],
				["nettle","There. That was the end of my sentence.","soft"]]],
		["Then teach me now.","nettle",[
				["nettle","Here? In the middle of nothing?","shock"],
				["nettle","...Elbow up. Higher. There. That is everything I know.","","salute"],
				["nettle","Now two of us know it. You may leave off the “Dame”.","soft","heart","shot:close"]]]]},
	["shadow","Hm. Then I can go in. My feet are cold.","soft","bow"],
	["nettle","Where is the little one?","angry","crossed"],
	["hero","( You look at your shoulder. )","sad","slump","shot:hero"],
	["nettle","...Show me who to hit.","angry","point","shot:low"]],
"shadow6":[
	["vesper","Things that were left out. They are not wicked. They would only like to be...","sad"],
	["nettle","Then we put them down gently. Blade up.","soft","salute"]],
"tock6":[
	["hero","( Tock is standing very straight. His key has stopped. He is holding a box, and there is a label on it: NETTLE. )","sad","","shot:close"],
	["nettle","He went to look for me. In all this.","shock","still","shot:close"],
	{"ask":"The key is stiff, and very cold.","options":[
		["Wind him. Slowly. Count for him.","tock",[
				["tock","...four, five, six. Oh. You counted. Nobody ever does that for the clock.","soft","","shot:eyes"]]],
		["Let Nettle do it.","tock",[
				["nettle","One. Two. Stand up straight, man.","soft","reach","go:nettle:tock;shot:both:tock"],
				["tock","...three. I know that voice.","soft","","shot:eyes"]]]]},
	["tock","NETTLE! Two sugars! The good chair! You cheat at draughts! It was all in here! It had a LABEL on it!","happy","cheer","shot:close;go:nettle:tock;face:tock:nettle;1.6~shot:both:nettle"],
	["nettle","...I do not cheat at draughts.","soft","","face:nettle:tock;face:tock:nettle"],
	["tock","No. Of course you don’t.","soft","heart"],
	["hero","( She is still holding his key. She does not seem to have noticed. )","soft","","on:nettle;react:nettle:soft:reach"],
	["tock","The bridge is stuck. It has mislaid its colours, I think. It needs a green, a, a purple, and a red.","","think"]],
"hold6":[
	["tock","You know that is not a sword. It is the long hand of the great clock. And the minute you stopped is still in it.","soft","point"],
	["tock","Hold it up, and everything stops, except for you. For two seconds. Nearly three.","","salute","pose:raise;0.8~on:hero"],
	["vesper","That is a dangerous thing to give to somebody who misses someone.","sad","","1.8~on:hero;1.8~pose:hold"],
	["nettle","Nobody else would know what it is worth.","soft"]],
"bomb6":[
	["bombazine","LAND HO! A completely blank continent! I am on the very edge of the MAP! There IS no map!","happy","cheer"],
	["nettle","Are you lost?"],
	["bombazine","Yes. Completely.","soft","still","shot:eyes"],
	["bombazine","But I’ve been lost in better places than this for YEARS! It’s the one thing I’m really GOOD at!","proud","hips"],
	{"ask":"Everybody is looking at the postman.","options":[
		["Then you go first.","bombazine",[
				["bombazine","Nobody has ever... I’ve got something in my eye.","shock","heart","shot:close"],
				["bombazine","RIGHT! What gets thrown away gets thrown DOWN! So the bin’s that way! And over a bin, there’s always a DESK!","proud","point"]]],
		["Which way is the tower?","",[
				["bombazine","That way! You can smell the pencils!","proud","point"]]]]},
	["vesper","That is, I regret to say, perfectly sound.","","think"]],
"boss6":[
	["vesper","The Unfiled. Every day that anybody ever left out. They have found each other.","sad"],
	["tock","There is a leap year in there! And somebody’s entire August!","scared","reach"],
	["nettle","It is not wicked. It is tired of waiting. I know that stance.","soft","salute"]],
"end6":[
	["hero","( There is a page stuck to the last page. It is the one that was cut out of the list. With a ruler. )","shock","hold","shot:hero;hold:hero:page"],
	["hero","( “TUESDAY. Things to do. One: breakfast. Two: everything. Three: say that it’s all right. I’ll be told that it isn’t.” )","sad","hold","dusk"],
	["vesper","I do not suppose you need me to...","soft"],
	["hero","( You fold it once. You put it where she used to sit. )","angry","heart","shot:hero;lit;0.9~hold:hero:"],
	["nettle","That is the right face. Keep it on.","proud","","shot:close"]],
"night_open":[
	["tock","There. Twelve of them, all in a row. They were behind the boiler.","happy"],
	["hero","( Twelve small hours. One of them is still warm. )"],
	["tock","They are not off any clock of mine. Somebody used them all up in a single night, and then hid them.","soft","","shot:close"],
	["nettle","Everybody has a night like that. One does not ask whose.","soft"]],
"night_won":[
	["hero","( There was a chair by the window, in every one of them. It was always the same chair. )","soft","","shot:hero"],
	["tock","And was there anybody in it?","scared","","shot:close"],
	["hero","( No. But the cushion was warm. And somebody had kept count along the windowsill, in pencil. All twelve. )","soft","","shot:hero"],
	["nettle","Then they sat it out to the end. There is no other way to win against a night.","proud"],
	["hero","( Four strokes, and one across. You have always done your fives like that. )","shock","","shot:alone"]],
"hub6":[
	["tock","Everybody is here! I counted twice, and I know ALL the names!","happy"],
	["bombazine","I’m very frightened. I thought I’d just say so. It’s quicker.","scared","still","shot:close"],
	["nettle","I take the noon gate. Tock, the gears. Bombazine, the letterbox. She will not have locked the letterbox.","","point"],
	["bombazine","Nobody EVER does!","happy"],
	["vesper","And I shall hold back the dark. I am, after all, mostly made of...","proud","heart"],
	["nettle","We know. Drink your tea.","soft"],
	["nettle","Listen to me. You are not going up there to fetch her back. She is not a parcel. You are going to say to her what you have to say.","","reach","shot:close;dusk;go:nettle:hero"]],
"arrive7":[
	["almanac","You are exactly on time. I do like that in a person.","happy","clasp"],
	["almanac","You think that I took something from you. Do try to remember which of us knocked.","soft","","shot:low"],
	["hero","( You are holding a page from a list. )","angry","hold","shot:hero;hold:hero:page"],
	["almanac","We do find those in the wastepaper. Do come up, dear. Mind the edges. They are very sharp.","happy","","hold:hero:"],
	{"if":"signed","say":[
		["almanac","And you have signed for it twice. Sixty seconds, paid in full.","sly","offer","hold:almanac:form"],
		{"ask":"She is holding the form up to the light.","options":[
			["Tear it up. Give the seconds back.","self",[
					["almanac","That is not how one... that was the CARBON COPY.","shock","still","1.0~hold:almanac:"],
					["hero","( The rest of the tune comes back. All of it, all at once. )","proud","","shot:hero"]]],
			["It’s only a form.","",[
					["almanac","That is what everybody says. It is why they work so well.","happy"]]]]}]}],
"gate7":[
	["nettle","Noon gate. Held. There were forty of them. I asked them to leave.","proud","crossed"],
	["nettle","Go up. And if you get the chance to be merciful, take it. It is harder than all the rest.","soft","","shot:close"]],
"gears7":[
	["tock","I asked the gears what they were FOR! They didn’t know! Nobody had ever...","happy","cheer"],
	["tock","So they have stopped to think about it. You have four minutes. No. Five. No. Do go!","scared","point"]],
"post7":[
	["bombazine","I came in by the LETTERBOX! It was SNUG!","proud","hips"],
	["bombazine","This was under her blotter. I don’t think anybody was meant to find it.","soft","offer","shot:close;hold:bombazine:crayons"],
	["hero","( A child’s calendar, in crayon. Every square is coloured in but one. “Tues. Nobody came.” )","sad","hold","shot:hero;dusk;pass:hero"]],
"boss7":[
	["almanac","There. Everybody in, and the door shut. That is how it ought to be done.","happy","clasp","shot:wide"],
	["hero","( You put the crayon calendar on the desk between you. )","soft","offer","hold:hero:crayons"],
	["almanac","...That is not yours.","shock","still","shot:close;pass:almanac"],
	["almanac","It was my birthday. I had written everybody’s name on a little card.","sad","hold","shot:close;dusk"],
	["almanac","I sat up very straight until it was dark. And I found that if I folded the day small enough, it stopped hurting.","soft","hold","shot:high;dim"],
	["almanac","It was the first one I ever took out. So do not tell me that I don’t know what I am selling.","angry","cut","shot:low;lit;hold:almanac:"]],
"phase7a":[
	["almanac","Do hold STILL! You are making it UNTIDY!","angry","cut"]],
"phase7b":[
	["wick","HELLO! HELLO! I’M IN THE BIN! IT’S ME! I’M IN THE BIN, AND I’M STILL ANGRY!","happy","","back"],
	["hero","( ! )","shock"],
	["almanac","That minute has been CANCELLED!","angry","point"]],
"fall7":[
	["almanac","But then there will only be... bits. Everywhere. Who is going to put it all back in order?","sad","slump","shot:high;dusk"],
	{"ask":"She has cut herself on the edge of a page. She has not noticed.","options":[
		["Whose names were on the cards?","mercy",[
				["almanac","...I could tell you all of them.","shock","still","shot:close"],
				["almanac","Nobody has ever asked. I left a column for it.","sad","heart"]]],
		["It was always personal.","",[
				["almanac","Yes.","sad","slump"],
				["almanac","I did check, you know. I checked every year.","sad"]]]]},
	["wick","There you are.","soft","","shot:close;lit"],
	["wick","I had loads of things to shout at you. I’d put them in order. I had two whole days."],
	["wick","And I got to the end of them. Do you know what was at the end?","soft"],
	["wick","I’d said goodnight. I wasn’t scared. I never ran away. You were the one saying please.","soft","","shot:sky;dusk;1.9~on:hero;1.9~pose:cup"],
	["hero","( Yes. )","sad","cup","shot:hero"],
	{"if":"owned","say":[
		["wick","You said it was your writing. I heard that. I was only half a page by then, but I heard it.","soft","","shot:close"]]},
	{"unless":"owned","say":[
		["wick","You said you didn’t remember. That’s all right. I do. I’ll do it for both of us.","soft","","shot:close"]]},
	{"if":"told","say":[
		["wick","And you woke me up to tell me. Nobody made you.","soft"]]},
	["wick","I’m not cross any more. It took AGES.","happy","","lit"]],
"count7":[
	["tock","If I may. There is a hole in that clock. I have measured it. It is exactly one minute wide.","soft","","shot:wide;lit"],
	["wick","I know. That’s me.","sad"],
	["tock","It is one minute wide. It does not say whose.","soft","point","shot:close"]],
"final7":[
	{"ask":"The great clock is waiting. The Bellblade is very warm.","options":[
		["Say goodnight. Put the hand back.","end:back",[]],
		["Not yet. Keep hold of it.","end:keep",[]],
		["Ask the others what they kept.","end:gold",[]]]}],
"short7":[
	["tock","We have {total}. It takes sixty. I counted in both directions.","sad"],
	["wick","It’s all right. It was a really nice thing to ask.","soft"],
	["hero","( There are people here to whom you never quite said the right thing. There are letters still out there. It could be sixty, one day. )","sad"]],
"endback":[
	["hero","( It fits. Of course it fits. )","soft","","picture:back"],
	["wick","There. That’s all I was trying to tell you, the first time.","happy"],
	["wick","You’ll have to tell me about tomorrow. I’ve never been.","soft"],
	["wick","I’m not the last minute there is, you know. I’m only Tuesday’s. They have one every week.","soft","","dusk"],
	["wick","Are you going to say it, this time?","soft","","picture:;shot:close"],
	["hero","Goodnight, Wick.","soft","cup","shot:hero"],
	["wick","Fifty-eight. Oh, it isn’t dark at all. It’s only quiet. Fifty-nine.","happy","","dim;shot:eyes"]],
"endkeep":[
	["wick","You’re not going to? Really? We just... stay?","shock"],
	["hero","( You are holding it very tightly. )","sad","cup","picture:keep"],
	["wick","All right. Tuesday, then. Breakfast. And after that, breakfast.","happy"],
	["vesper","I know that face. I wore it for three weeks.","sad","","picture:;shot:close;dusk"],
	["vesper","I will not stop you. I have not the right. But she will be standing in the warm part of the sky, wondering what has...","sad"],
	["wick","...Oh.","sad"],
	["wick","We can go back up whenever you want. The clock’s not going anywhere. That’s sort of the problem with it.","soft","","shot:alone"]],
"endgold":[
	{"if":"nettle","say":[
		["nettle","It rained on my hill, one afternoon, and somebody came up it to ask me something. I was keeping that.","soft","heart"]]},
	{"if":"tock","say":[
		["tock","Somebody was kind to a clock that had stopped. It is in the little drawer. Do take it.","soft","offer"]]},
	{"if":"bombazine","say":[
		["bombazine","The gentleman’s face, when the post came. I look at it on Sundays. You have it.","soft","offer"]]},
	{"if":"vesper","say":[
		["vesper","A few moments in which everybody looked at the stars, and nobody looked at me. You cannot imagine how...","soft","offer"]]},
	{"if":"self","say":[
		["hero","( And one of your own. The climb up to the clock. She was telling you about toast. )","sad"]]},
	["hero","( And out of the envelopes, everything that people had meant to say, and never got round to. {letters} seconds of it. )","soft"],
	["hero","( {total}. )","shock","cup"],
	["wick","That’s not one minute to midnight. That’s a new one. There’s nothing in it yet.","shock","","shot:close"],
	["wick","What do I do with it?","scared","","shot:high"],
	["nettle","Whatever you like. That is generally the idea.","soft"],
	["hero","( The hand goes home. Tuesday ends the way good days do, all at once, with everybody still talking. )","soft","","picture:gold"],
	["hero","( And one minute later, there is still somebody on your shoulder. )","happy","","picture:;shot:hero;lit"]],
"epilogue_back":[
	["nettle","Wednesday. Overrated.","proud","crossed"],
	["tock","There is a zero percent chance that I am crying. No. Sorry. That is my temperature.","sad"],
	["bombazine","Postman Bombazine, reporting! Nine letters delivered! TWO of them to the right houses!","proud","salute"],
	{"if":"mercy","say":[
		["bombazine","And one for you, miss. It’s thirty years late. That one wasn’t me.","soft","offer","shot:close;hold:bombazine:letter;face:bombazine:almanac;1.8~shot:both:almanac"],
		["almanac","“We are so sorry. We had it down as Wednesday.”","shock","hold","shot:close;pass:almanac"],
		["almanac","...They came. They came on the Wednesday. And I had already put it away.","sad","heart","shot:eyes"]]},
	{"unless":"mercy","say":[
		["tock","Somebody has filled in every birthday on the wall calendar. In very neat pencil. Nobody saw who.","soft"]]},
	["wick","Psst. It’s me. It’s Tuesday.","happy","","shot:close"],
	["wick","Sit down. I’ve only got the one day, and I don’t want to spend it talking about me. How were the others?","soft"],
	["hero","( You tell her. All six. It takes until dark, and nobody minds. )","happy"]],
"epilogue_keep":[
	["wick","Good morning! It’s Tuesday!","happy"],
	["tock","It is precisely the same as yesterday. I have never been so accurate. I do not care for it.","sad"],
	["nettle","I beat my shadow again. The same way. At the same time.","sad"],
	["wick","I’ve been thinking. About the clock. No rush. We’ve got ages.","soft"],
	["wick","That’s what I’ve been thinking about.","sad","","shot:close"]],
"epilogue_gold":[
	["wick","It’s Wednesday! I’ve never SEEN one! It smells completely different!","happy"],
	["nettle","She has been like this since midnight.","soft","crossed"],
	["bombazine","Post for the spark! Her very first! I asked the way ELEVEN TIMES!","happy","cheer"],
	{"if":"mercy","say":[
		["bombazine","And one for you, miss. It’s thirty years late. That one wasn’t me.","soft","offer","shot:close;hold:bombazine:letter;face:bombazine:almanac;1.8~shot:both:almanac"],
		["almanac","“We are so sorry. We had it down as Wednesday.”","shock","hold","shot:close;pass:almanac"],
		["almanac","...They came. They came on the Wednesday. And I had already put it away.","sad","heart","shot:eyes"]]},
	{"unless":"mercy","say":[
		["almanac","Somebody asked me for a day back. Nobody ever had. I had to look up how it is done.","soft","clasp"]]},
	["tock","And there is somebody at the door. Two somebodies.","happy","point","hold:almanac:"],
	["morning","Oh! It’s you. You’re much taller than your handwriting.","shock","","shot:close;go:morning:left;go:vesper:right;face:morning:vesper;face:vesper:morning"],
	["vesper","And you are... yes. I had a sentence. I had three weeks to prepare it, and now I...","shock","still","shot:close;face:vesper:morning;face:morning:vesper"],
	["morning","We only have a minute.","soft","reach","face:morning:vesper;face:vesper:morning;shot:both:vesper"],
	["vesper","I am told that it is a very good one.","soft","reach","face:vesper:morning;face:morning:vesper;shot:both:morning"],
	["wick","That’s my minute. I lent it to them. Look at them. Look.","happy","","shot:close"],
	["wick","...Right. New list. “Times we nearly lived.” Number one.","proud"]],
"found0":[
	["wick","A glove! Just the one. It’s got a tiny sword sewn on it.","shock","","hold:hero:glove;pose:hold;on:hero"],
	["wick","I know somebody who only ever hides one hand behind her back.","sly"]],
"found1":[
	["wick","It’s a cog. It’s got “41” scratched on it. And a very small smiley face.","soft","","hold:hero:cog;pose:hold;on:hero"],
	["wick","How many cogs does Tock say he’s got? Forty. He says it a lot.","shock"]],
"found2":[
	["wick","A bookmark! Somebody stopped at page nine. Who stops at page nine?","shock","","hold:hero:marker;pose:hold;on:hero"],
	["hero","( It smells of armour polish. On the back, in tiny letters: “No kissing so far.” )","happy"]],
"found3":[
	["wick","It’s a map! It’s got one road on it and one house, and an arrow that says home, do not lose.","shock","","hold:hero:map;pose:hold;on:hero"],
	["wick","...Oh, Bombazine.","soft"]],
"found4":[
	["hero","( A coat button. When you tip it, a sunset runs round the edge. )","soft","hold","hold:hero:button;shot:hero"],
	["wick","He’s been doing his coat up wrong for three weeks and nobody had the heart to say.","soft"]],
"found5":[
	["hero","( A red crayon, worn right down. Somebody has bitten the end, thinking hard. )","soft","hold","hold:hero:stub;shot:hero"],
	["hero","( It is the red of every ring round every Tuesday you have seen so far. )","sad"]],
"keep0":[
	["nettle","That is not mine.","angry","","hold:hero:glove;pose:offer"],
	["nettle","It is the left one. I have been telling people it was a style of fencing.","sad","hold","pass:nettle"],
	["nettle","Somebody sewed that on for me. The stitching is dreadful. I have never let anybody mend it.","soft","heart"],
	["nettle","Your hand. No. Like this. NOW wait for the blow. You see? There was always more time than you thought.","proud","salute"]],
"keep1":[
	["tock","Forty-one! But that is not possible. I have forty. I count them every night to get to sleep.","shock","hold","hold:hero:cog;pose:offer;0.9~pass:tock"],
	["tock","And I always lie there feeling there is one missing. I assumed that was simply what evenings were like.","sad"],
	["tock","Oh! Oh, it goes just HERE. Oh, that is much quieter. Give me your weapon, quickly, before I cry on something electrical.","happy","heart","hold:tock:"]],
"keep2":[
	["nettle","I do not read romances.","angry","crossed","hold:hero:marker"],
	["hero","( You say nothing. You hold out the bookmark. )","happy","offer"],
	["nettle","...Does he come back for her? On page ten?","scared","hold","pass:nettle"],
	["nettle","Do not tell me. I shall find out like anybody else. Sitting down. With a biscuit.","soft"],
	["nettle","And next time you fall, tuck your shoulder. The first one is free, if you do it properly.","proud"]],
"keep3":[
	["bombazine","My map! The one my mother drew! I told everybody I had it by heart!","shock","hold","hold:hero:map;pose:offer;0.7~pass:bombazine"],
	["bombazine","I did not have it by heart. I have been living in the letterbox.","sad","slump"],
	["bombazine","It is only one road! Look! It was only ever one road!","happy"],
	["bombazine","I shall go for supper. And I shall tell you a postman’s secret: they ALL keep change in the left pocket.","proud","hips"]],
"keep4":[
	["vesper","I had wondered about the draught.","shock","","hold:hero:button;pose:offer;0.8~pass:vesper"],
	["vesper","It came off the night I ran up the clock tower. I did not notice. One does not, when one is running towards something.","sad","heart"],
	["vesper","It holds the last few seconds before dark. They are the slow ones. Do borrow them.","soft","offer","pass:hero"]],
"keep5":[
	["almanac","Where did you find that? I have looked in every drawer. I have looked under H, for Hurt.","shock","hold","hold:hero:stub;pose:offer;0.7~pass:almanac"],
	["almanac","I drew a ring round it, you know. Every year. In case somebody walked past and wondered what it was for.","sad"],
	["almanac","When is yours? No, do not be modest. Hold still. There. A ring right round it. Now nobody can miss.","happy","reach"]],
"keep6":[
	["wick","It’s a candle. A birthday one. It’s never been lit.","shock","","hold:hero:candle;pose:hold"],
	["wick","I’ve never had a birthday. I’ve only had a day.","soft"],
	["wick","Hold it still. I’m going to be very careful.","soft"],
	["wick","There! That’s me, that is. That bit’s me. You carry it. Then you’ve always got one more than you thought.","happy"]],
"say_tray0":[
	["wick","Breakfast for two. Look. One of the cups is a thimble.","soft"],
	["hero","( There is a very small bite out of the toast. The porridge is still warm. )","","think","shot:hero"],
	["wick","I’ve never been here. I’d remember. I’ve got a list of everywhere I’ve been.","shock"],
	["wick","...It’s exactly my size, though.","soft","","shot:close"]],
"say_worm2":[
	["wick","They’ve been eating the margins. That’s where people write the true bits.","angry"],
	["wick","There’s a bit left. “Ask her about the bell.” And here: “She keeps humming it.”","soft"],
	["hero","( You were humming. You stop. )","shock","","shot:hero"],
	["wick","Whoever it was draws ears on their capitals.","sly"]],
"say_home3":[
	["wick","You can see in all the windows from here. Everybody’s getting their shoes off.","soft"],
	["wick","They’ve laid the table for four, in that one. There’s three of them.","","point"],
	["wick","They keep counting the plates. Look. They’re laughing, but they keep on counting.","scared","","shot:close;dusk"],
	["hero","( Somebody takes the fourth plate away, and wipes the place where it was. )","sad","","shot:hero"],
	["wick","...Let’s go faster.","sad","","lit"]],
"say_ride5":[
	["vesper","There is no road from here. There is, however, a pencil."],
	["hero","( It has been chewed. You know those teeth. They are yours. )","shock","","shot:hero"],
	["vesper","Then this is not the first time that you have had to draw your way out. Do not stop to look at it.","soft"]],
"say_doll5":[
	["vesper","She cuts them out herself. All of them holding hands. She was very fond of them.","sad"],
	["nettle","And then?"],
	["vesper","And then she needed them to be useful.","sad"],
	["hero","( One of them has a name on the back, in pencil. It has been rubbed out. You can still read it. “Tues.” )","shock","","shot:hero"]],
"say_blank6":[
	["hero","( Tuesday. A white room, very clean. There is a nail in the wall, and nothing on it. )","sad","","shot:hero"],
	["vesper","Every other day has a floor of its own. She could not think what to put here. Or else she could.","soft"],
	["nettle","One does not keep a room empty for something one has forgotten.","soft","","shot:close"],
	["hero","( You hang the page on the nail, to see. Then you take it back. )","angry","","shot:hero"]],
"say_friday6":[
	["tock","I have found her diary. Every square is filled in.","shock"],
	["vesper","What does it say?"],
	["tock","“Busy.” That is all it says. “Busy.” Three hundred and sixty times.","sad","","shot:close"],
	["nettle","Hm. I had one of those.","soft"]]
}

# Said over the shoulder when a place comes into view. Nobody has to stop.
# Scenes that go by as captions while you play: nobody takes the controls from
# you to say them, Wick least of all.
const PASSING = ["arrive1","husks1","tock_tease","arm1","arm2","arm3","bombs2","boss2","arrive3","echo3","boss3","arrive4","boss4","say_ride4","phase5","shadow6","gears7","phase7a","found0","found1","found2","found3","found4","found5"]
const ASIDES = {
	"ride0":[["wick","That saucer’s moving. I’m not saying get in the saucer. I’m saying there’s a saucer.","sly"]],
	"late0":[["wick","That alarm clock’s looking at us. When it rings, run.","scared"]],
	"scales0":[["wick","Stand on one side and the other side goes up. Dawdle, and it goes without you."]],
	"tiles0":[["wick","Butter every tile. Once each. No walking on the butter."]],
	"hammer1":[["tock","That is the Noon Press. There was a lever to stop it. It, um. It pressed the lever.","scared"]],
	"ride1":[["tock","My delivery cart! One turn of the key and it goes all day! I never got as far as the brakes!","happy"]],
	"belts1":[["tock","The floor delivers. Nobody ever told it where. Mind which way it is going."]],
	"bottles1":[["wick","Two bottles, two plates. How hard can it be?"]],
	"topple2":[["wick","Don’t touch the shelves. ...I touched one. Sorry. RUN.","scared"]],
	"ride2":[["wick","You can see all the way down to the last page. Somebody’s fallen asleep in it."]],
	"pages2":[["wick","The pages turn over when you jump. If the one you want’s hanging down, hop on the spot."]],
	"balloon3":[["wick","Stand on a balloon and it goes up. Give it a second. No fidgeting."]],
	"ride3":[["bombazine","Take the umbrella! It is only a parachute with a HANDLE!","proud"]],
	"deck3":[["wick","It’s a roundabout that goes somewhere. It says low bridges. So duck."]],
	"night4":[["wick","The bottom of the stairs has gone. Something’s eating them. Go up. Go UP.","scared"]],
	"stars4":[["vesper","I hung those steps myself. They last as long as the lamp does. Strike it, and do not linger.","soft"]],
	"rub5":[["vesper","That is the Correction. It takes out whatever was written by mistake. We had better not be here."]],
	"paint5":[["tock","The floor only holds you up if you are the same colour! Change on the way over! In the air!","happy"],["tock","Red is Fire, blue is Water, green is Nature, and the purple one is Wind."]],
	"lift6":[["nettle","The lift is original. So is the rope. Do not stand under anything."]],
	"ride6":[["bombazine","The clockwork’s going BACKWARDS! Everything that fell is falling UP! So did I! TWICE!","happy"]],
	"week6":[["tock","She has given every day a floor! Monday is weighed. Wednesday is on its way to work. Thursday turns over when you jump.","happy"]]}

# Said along the way without stopping anybody: hour, then lines in order.
const BANTER = {
	0:[
		["wick","That teapot’s an island. Somebody’s having a really big breakfast."],
		["wick","Don’t look down. I looked down. There’s just more six o’clock."],
		["wick","You’re humming. I know that one. How do I know that one?","soft"],
		["wick","You keep looking behind you. There’s nobody there. I checked. Twice, because of you."],
		["wick","Toast is just bread that’s been told off.","sly"],
		["wick","If you get lost, stay put and shout. That’s what I do. Nobody finds me, but it passes the time."]],
	1:[
		["wick","No shadows! They’re all squashed underneath us. Mine tickles."],
		["wick","Tock says these trees grow minutes. I ate one. I feel a bit later."],
		["tock","Do not worry about the steam! It is mostly harmless! Half! Half harmless!","scared"],
		["wick","Nettle’s still on about that sentence. I heard her trying out endings.","soft"],
		["tock","That kettle has worked here for thirty years. It has asked for nothing. Well. Water."],
		["wick","Every belt in here goes somewhere else. How does anybody get anywhere?","sly"]],
	2:[
		["wick","Shh. That book just rolled over."],
		["wick","Forty years of tea. And he asked her name.","sad"],
		["wick","If you hear me snoring, hit something. Not me."],
		["wick","These pages smell of rain. Did it rain, on Tuesday? I ought to know that."],
		["wick","You wouldn’t do that, would you? Forget who I am. In the middle of a sentence.","sad"],
		["wick","You turn the pages like you’ve done it before. You do everything like you’ve done it before.","soft"]],
	3:[
		["wick","An umbrella. An umbrella. An umbrella. Is that a trombone?"],
		["wick","Lightning! It’s like me, but rude!","happy"],
		["wick","“Lighter,” she said. He was lighter. So’s an empty bag.","angry"],
		["wick","Everybody’s running home. I never thought about it, before. Where home is.","sad"],
		["wick","There’s a cake behind that window. I’m not saying anything. I’m saying where the window is.","sly"],
		["wick","One more hour after this. The dark one. I’ve got a funny feeling about that one.","scared"]],
	4:[
		["wick","It’s so quiet. You can hear the candles thinking."],
		["vesper","You are making excellent time. I say so with some... regret.","sad"],
		["wick","That star’s got my name. It’s on the chart. “Wick. Very small. Rather loud.”","soft"],
		["vesper","The lamps are for anybody who is lost. Do use them. I never liked to... watch people fall."],
		["wick","A lamp goes out, you light it again. That’s all. I’m just saying. About lamps.","sad"],
		["wick","Whatever’s at the top. Thanks. I’m saying it now, in case it gets loud.","soft"]],
	5:[
		["vesper","She talked a great deal, your friend. I find that I leave gaps for her.","sad"],
		["nettle","Walk as if the ground is there. It usually takes the hint."],
		["bombazine","LEFT at the nothing! Then straight on past the OTHER nothing!","proud"],
		["tock","The clock struck thirteen! Thirteen! I have waited for that my whole life!","happy"],
		["nettle","Chin up. She would be talking, by now. Imagine that she is.","soft"],
		["vesper","Somebody was very worried in this margin. One can tell by the crossings out.","sad"],
		["tock","I put one chair next to another chair. That is all I tidied. They look happier.","soft"]],
	6:[
		["nettle","Shoulders down. Chin up. I shall say that I was not watching.","proud"],
		["bombazine","I am in the WALLS! Do not be alarmed! It’s all LETTERBOX in here!","happy"],
		["vesper","The dark is quite well behaved tonight. I told it who you were.","soft"],
		["nettle","A metronome is a coward with good timing. Break its nerve."],
		["tock","I met a clock in there that has never once been late. We had nothing to say to each other."],
		["bombazine","I have posted myself to FRIDAY! It cost ONE STAMP!","proud"],
		["vesper","I looked in at Tuesday, on my way up. I have left the light... on.","soft"]]}
# When she is not speaking to you. She still does her job.
const COLD = [
	["wick","Mind the edge. I’m only saying it because it’s my job.","sad"],
	["wick","I’m not talking to you. I’m lighting you.","sad"],
	["wick","You’re humming again. Stop it. ...No. Carry on.","sad"],
	["wick","I had a list of questions. I’ve crossed them all out except one.","sad"]]

# Rotating small talk in the Waiting Room, by chapters finished.
const CHAT = {
"bombazine":[
	["Lost? I? I am ELSEWHERE! It is a different thing!"],
	["I once stared down a tiger for SIX HOURS! It was a rug. It had no idea who it was DEALING with!","Ticket eight thousand and two! They are on NINE! I have excellent posture for waiting!"],
	["What bag? There is no bag! That is a HUMP!","If anyone asks about a letter... Nobody’s asked? Good. Good."],
	["HELLO! Have we met? I meet such a lot of people, and all of them for the FIRST TIME!","I feel MARVELLOUS! I do keep stopping in doorways. I expect it’s the draught."],
	["I read the note again. I still don’t remember. I keep it in my breast pocket. It’s mine."],
	["I came back for my umbrella. No I didn’t. I came back because it’s warm."],
	["I’ve written my will. It’s mostly sandwiches."],
	["Ninety-one letters delivered! And one duck! The duck wasn’t addressed! We talked it THROUGH!"]],
"nettle":[
	["Seconds go into your sword arm. Not into hats."],
	["At noon nobody has a shadow. I fought mine for forty years. One day it did not come.","That sentence. I still do not have the end of it."],
	["I poured him his tea. Two sugars. He asked me how I knew.","He asked me whether I come here often."],
	["Postman, explorer. I do not mind which. I mind that he was not the one who chose.","Paper knights block a plain cut. So do not send a plain cut. Send the hammer."],
	["He introduced himself again this morning. That makes eleven times. Always so polite.","The Evening will be courteous. Do not be fooled. Parry the manners."],
	["I am only passing. Sharpen that."],
	["I do not say comforting things. I will be standing next to you. It is the same thing, but taller.","Eat something. One does not storm a building on nerves."],
	["The Evening came to watch me duel. He stayed until the end. He clapped.","I am teaching Tock to cheat at draughts. He apologises to the board."]],
"tock":[
	["Your estimated wait is minus four minutes. No. Sorry. Yes. Minus four."],
	["The Endless Queue is through there. It is a fight that does not stop. People find it restful. Well. One person did.","My friend Nettle says that I worry too much. I have made a list of what does not worry me. It is blank."],
	["That lady with the sword always sets out two cups. I don’t like to ask her who the other one is for."],
	["The nurses with the lamps mend everybody else. It is very admirable. Hit them first.","Forty cogs. I count them every night. It is the right number. It does not feel like the right number."],
	["I have written it on my sleeve: “The lady with the sword is kind.” That way, tomorrow, I will know.","Midnight has never once been wound. Somebody up there is holding it up by hand."],
	["I am only here to check on the kettle. It is a kettle."],
	["I have set out her thimble. I know that she is not here. The thimble is a separate matter.","If this does not work, it has been a statistically remarkable pleasure."],
	["It is exactly now! I checked! It is my first correct answer, and I should like it framed."]],
"almanac":[
	["Do mind the carpet."],
	["Do mind the carpet."],
	["People do come back, you know. They never remember why. I make them tea."],
	["He sleeps so well now. You might look a little pleased.","Do tell me if anything hurts. Anything at all, dear."],
	["Up you go. I shall be along to collect."],
	["..."],
	["..."],
	["A gentleman came for his day this morning. He was holding it all wrong. He wouldn’t let go of it.","Your birthday is in the book. I have underlined it. Twice. I am trying not to be strange about it."]],
"morning":[
	["I’ve got an hour before sunrise. I thought that for once I’d use the front door."]],
"vesper":[
	["..."],
	["..."],
	["..."],
	["..."],
	["..."],
	["She left a scorch mark on the counter. About so big. I will not have it wiped.","I have never been in a room in the daytime. Everything is so... certain."],
	["I have left her a note, in case. It says where I have gone. I have never had anywhere to have gone before."],
	["I have written back. It took all evening. I believe that is what evenings are... yes. That is what they are for."]]
}

# Whoever answers the bell: coming in, in the middle, going home, and the last fight.
const CALLS = {
"nettle":[
	["Behind me.","I happened to be passing.","Somebody rang."],
	["Sloppy.","I have seen that one before."],
	["The rest is not my business.","Elbow in. Always."],
	["I said that I would take the noon gate. I have taken it."]],
"tock":[
	["Sorry! Is this a bad moment? I can make it a longer one.","Nobody move! Well. Everybody move, but slowly."],
	["That is all the minutes I had on me.","Time. Oh, I have always wanted to say that."],
	["Sorry."],
	["The gears are holding! I counted the teeth!"]],
"bombazine":[
	["SPECIAL DELIVERY! Mind your BACKS!","POST! It’s HEAVY and I can’t STOP!"],
	["WRONG ADDRESS! Coming BACK!","Nobody IN! I’ll try AGAIN!"],
	["Sign HERE!"],
	["She FORGOT the LETTERBOX!"]],
"vesper":[
	["Allow me to lower the lights.","It is later than they think."],
	["There. One can see again. A pity.","I must give it back. The dark is only lent to me."],
	["Good evening."],
	["I promised to hold back the dark. I find that I would rather let it in."]],
"almanac":[
	["Do hold still, dears.","I’ll just take that part out."],
	["There. Much tidier.","They won’t miss it."]]}
# Asked in the Waiting Room to be the one who comes.
const JOINS = {
	"nettle":["Evidently.","proud","salute"],
	"tock":["Me? Oh. Yes. I shall write it on the other sleeve.","happy","clasp"],
	"bombazine":["DELIGHTED! What are we doing?","happy","cheer"],
	"vesper":["I shall bring a coat. One always should, after... yes.","soft","bow"],
	"almanac":["I’ll fetch my good scissors, dear.","happy","clasp"]}

const FALLS = [
	"Nearly dead, number %d. I’m not upset. I’m KEEPING RECORDS.",
	"Number %d! We went down! I specifically said NOT down!",
	"That’s %d. I had my eyes shut for most of it.",
	"%d now. The clouds are starting to say hello.",
	"Number %d. You flapped. It didn’t help, but I respected it."]
const COLD_FALLS = [
	"%d. Are you all right? ...I’m asking for the list.",
	"Number %d. I looked. I wasn’t going to look."]
# Without Wick, somebody else has to say something.
const QUIET_FALLS = [
	"That is %d, I believe. She would have wanted it written down.",
	"Number %d. I have put it on her list. I hope that is... all right."]
const CHEERS = [
	"Again! Hit it again! It’s still moving a bit!",
	"I helped! I did the shouting!",
	"That one was MINE! ...It wasn’t, but it was close!",
	"Did you see us? I saw us!",
	"OFF the edge! Bye! Write to us!"]
const MEETINGS = {
	"met11":"An umbrella! Nothing hurts them under there! Hit the one who’s HOLDING it!",
	"met12":"It’s spilling it on PURPOSE! Don’t stand in the ink! Fire lights it! Under THEM, I mean!",
	"met13":"It’s throwing BREAKFAST at us! Three slices, and then it reloads! That’s when!",
	"met14":"Mind the spout! Run round with it, or jump over! And pour some WATER on it!",
	"met15":"It’s gone under the FLOOR! Watch the pages! When it bulges, dodge! Or thump the ground!",
	"met16":"It’s breathing US in! Run the other way! It gets dizzy after. So would I.",
	"met17":"Where’s it gone?! It has to light its candle to see you! Hit it THEN!",
	"met18":"She’s made of paper! When she splits in two, keep out of the middle!",
	"met19":"Jump on the TOCK! And everybody speeds up when that thing ticks! Get it first!",
	"met_late":"That one’s wearing a crown! You get that for staying late! It won’t flinch!"}
const PARRIES = [
	"MANNERS!",
	"Nettle would nod at that. A tiny bit.",
	"You’re ALLOWED to do that?!"]

# Shouted across the ring when a champion changes its tune.
const TAUNTS = {
	"Dame Nettle":[["nettle","Good. That was the polite half."]],
	"The Overwinder":[["tock","Oh dear, it is calling the Fusewicks! Bat them BACK! At it! Not at me!","shock"],["tock","A hundred and ninety percent wound! That should not be a PERCENTAGE!","scared"]],
	"The Hushkeeper":[["wick","It ate the middle of my sentence! It ate the","shock"],["wick","Whatever it’s about to do, don’t let it finish!","scared"]],
	"Old Rush Hour":[["wick","It’s brought more traffic!","shock"],["wick","It’s honking! That means it’s nearly had enough!","happy"]],
	"The Unfiled":[["nettle","It is getting cross. Good. Cross is slow."],["tock","It is mostly Februaries now! Aim for the Februaries!","scared"]]}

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
