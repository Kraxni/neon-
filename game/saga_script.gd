extends RefCounted
## Every spoken line of The Missing Tuesday. [speaker, words]
## Morning and Evening share one sky and have never met. They write.
const TITLE = "The Missing Tuesday"
const CHAPTERS = [
	{"name":"Six in the Morning","sub":"The hour that still has sleep in its eyes","par":330,"power":0},
	{"name":"Noon, More or Less","sub":"Where every shadow is standing on itself","par":420,"power":1},
	{"name":"Half Past Three","sub":"The hour nobody has ever stayed awake for","par":420,"power":2},
	{"name":"The Five O’Clock Storm","sub":"Everything is trying to get home at once","par":420,"power":3},
	{"name":"One Minute to Midnight","sub":"The day is nearly over. It has been for weeks.","par":600,"power":3}]
const NEWS = ["You begin with Fire","Noon returns Water","The afternoon returns Nature","The storm returns Wind, and your double jump","All four elements answer"]

const SCENES = {
"prologue":[
	["wick","Hello! Don’t scream. I screamed already, on behalf of both of us."],
	["wick","Quick question. What day was yesterday?"],
	["hero","( Monday. )"],
	["wick","And what day is today?"],
	["hero","( Wednesday. )"],
	["wick","SEE? Nobody else noticed! Somebody has stolen TUESDAY. The whole thing! With the lunches still in it!"],
	["wick","I’m Wick. I’m from Tuesday. I fell out through a gap at the edge, and I am coping extremely well."],
	["wick","If we climb back in we can walk through it, hour by hour, and find whoever took it."],
	["wick","I should mention I keep a list of every time we nearly die. It is currently at zero. I believe in us."]],
"arrive1":[
	["wick","Six in the morning! Smell that? That’s dew. And toast, from very far away."],
	["wick","Hours are PLACES in here. Somebody pulled the day apart to see what was inside."],
	["wick","Follow the loose seconds. The blue twinkly ones. Pick them up, they’re just lying about, it’s a disgrace."]],
"nettle1":[
	["nettle","Halt. State your hour."],
	["wick","Six o’clock! And... a guest?"],
	["nettle","Dame Nettle. Champion of Noon. I came to six o’clock to train. Nobody here to disappoint me."],
	["nettle","That is a Bellblade on your back. You carry it like an umbrella."],
	["nettle","Swing it. Three crates. They have wronged me."]],
"nettle1b":[
	["nettle","Hm. The crates are sorry."],
	["nettle","Four strokes make a sentence. The last one is the full stop. Hit hard with that."],
	["nettle","Swing just as a blow lands, and you turn it aside. That is called manners."],
	["nettle","And if you are in the air, come down like you mean it."],
	["wick","She’s wonderful. I’m terrified. Can we keep her?"]],
"husks1":[
	["wick","Husks! Those aren’t from Tuesday. Those are what’s left when an hour gets emptied out."],
	["wick","You do the hitting. I’ll do the shouting. We all have gifts."]],
"tock_tease":[
	["wick","Two crystals and no bridge. Classic six in the morning. Nothing’s open yet."],
	["wick","They look like they’d wake up for a bit of Fire. Throw some, or go and hit them."]],
"duel1":[
	["nettle","You are late. I walked, and I am a tortoise."],
	["wick","How did you even get PAST us?"],
	["nettle","Confidence. Now. One examination. Swords up."],
	["nettle","When I lunge, do not run. Swing as I arrive. If you flinch, I will know, and I will tell people."]],
"duel1b":[
	["nettle","...Hm. I yield. Mildly."],
	["wick","YOU BEAT HER! I’m putting that in a list! I’m starting a second list!"],
	["nettle","It has been forty years since anyone turned my blade. The last one was my own shadow."],
	["nettle","I will be in the Waiting Room. Resting. Not because of you."]],
"end1":[
	["bombazine","STAND BACK! You are in the presence of BOMBAZINE! Explorer! Pathfinder! Discoverer of eleven oceans!"],
	["wick","There are only four oceans."],
	["bombazine","I discovered some of them TWICE, madam."],
	["bombazine","I am not lost. I have been in this precise bush for nine days entirely on purpose."],
	["wick","What’s in the bag?"],
	["bombazine","NOTHING! Maps! Sandwiches! It is not a postman’s bag, if that is what you were going to say!"],
	["wick","...I wasn’t."],
	["bombazine","Splendid! Then I shall ALLOW you to escort me to the Waiting Room. It is where lost things go. So I have heard. From lost people."],
	["wick","One hour back. Look, up there, six o’clock is lit again! Only the rest of the day to go."]],
"arrive2":[
	["tock","Good evening! It is precisely noon. There is a one hundred and fourteen percent chance you are here to rescue me."],
	["wick","Is that... more than certain?"],
	["tock","I am a very accurate clock. I am right twice a day, and I have used both."],
	["tock","This is my orchard. It grows minutes. Something has wound it too tight and now it has opinions."],
	["tock","Noon always kept its Water cool. Here. Take it. Do mind the pistons, they are also awake."]],
"bombs2":[
	["tock","Ah. Fusewicks. Do not let them hug you. There is a nine percent chance of explosion."],
	["wick","ONLY nine?"],
	["tock","The remaining ninety-one percent is also explosion. Swat them at each other!"]],
"boss2":[
	["tock","The Overwinder. I built it to keep noon running on time. I may have used too much key."],
	["wick","How much is too much?"],
	["tock","It has not blinked since."]],
"end2":[
	["tock","Noon is lit! Listen, it is ticking! I had almost forgotten the...  oh dear. I must tell you something."],
	["tock","He asked for a jar. A gentleman in a tall hat. Very polite. ‘Could one build a jar’, he said, ‘large enough for a day?’"],
	["tock","It was such an interesting problem. I never asked what it was for. One should always ask what the jar is for."],
	["wick","Did he give a name?"],
	["tock","He signed the invoice ‘Yours, as ever, the Evening’."],
	["nettle","The Evening. Tall. Sad shoes. I know him. He used to watch the noon duels from the far edge of the sky."],
	["nettle","He never stayed. He is not permitted in the afternoon."]],
"arrive3":[
	["wick","Half past three. Oh no. Nobody has ever stayed awake through all of half past three."],
	["wick","Even the books are snoring. Tread softly, or bounce softly. The mushrooms are rather keen."],
	["wick","Take the afternoon’s Nature. It was growing on a windowsill. And do NOT sit down."]],
"echo3":[
	["wick","Lullaby bells! They sing in their sleep. Strike one, listen, and sing it back in the same order."]],
"library3":[
	["wick","A post book! Every letter ever sent on a Tuesday. Look at this one, same line every week..."],
	["wick","‘From: the Evening. To: the Morning.’ And under it, ‘From: the Morning. To: the Evening.’"],
	["wick","They WRITE to each other! Of course they do. They’ve never been in the sky at the same time."],
	["wick","And the last line. Three Tuesdays ago. ‘Morning to Evening. Given to the postman.’ And then nothing. It never arrived."],
	["wick","...Who was the postman?"]],
"boss3":[
	["wick","That’s the Hushkeeper. It eats the ends of stories so nobody has to be sad about them."],
	["wick","I had a favourite story once. I only remember it as far as ‘and then’."]],
"end3":[
	["nettle","The library is awake. I do not care for it. I was having a nap."],
	["bombazine","Marvellous work! I would have helped, but I was guarding the... rear. Of a different island."],
	["wick","Bombazine. There’s a book in there that says a postman lost a letter."],
	["bombazine","HA! Ha. Postmen! Unreliable fellows. Large. Handsome. I have never met one."],
	["wick","You’re sweating."],
	["bombazine","I am a MARINE ANIMAL, madam! ...I believe I hear an ocean. Good day!"]],
"arrive4":[
	["wick","Five o’clock! Everyone’s going home at once, including the weather."],
	["wick","This is the storm’s own Wind. Jump, and then jump AGAIN, on nothing at all. It’s disgusting and I love it."],
	["wick","If the floor glows yellow, be somewhere else. That’s good advice in general."]],
"bomb4":[
	["bombazine","Ah. You found me. I was just... leaving. Heroically. In the other direction."],
	["wick","Open the bag."],
	["bombazine","...I was going to deliver it. I want you to know that. It was the most important letter on my round."],
	["bombazine","But there was a fog, and I took a wrong turn, and I was late. And then I was so late that I was ashamed."],
	["bombazine","So I said I was an explorer. Nobody asks an explorer why he is not where he should be."],
	["bombazine","He has been sitting there with the whole day in a jar, waiting for the post. Because of ME."],
	["wick","Then come with us. We’ll all be late together."],
	["bombazine","I cannot. I am not brave. I only ever described it. ...Take the letter. Please."],
	["wick","No. It’s your round, postman. You know where we’ll be."]],
"boss4":[
	["wick","Old Rush Hour! It’s been stuck in its own traffic for three weeks and it is FURIOUS."],
	["wick","Jump when the ground drums!"]],
"end4":[
	["wick","That’s five o’clock lit. One left. The dark one."],
	["wick","Listen, there’s something I ought to say. I told you I’m from Tuesday. I didn’t say which bit."],
	["wick","I’m the last minute. Eleven fifty-nine. When I burn down, the day’s over. That’s what I’m for."],
	["wick","I didn’t fall out through a gap. I ran. I heard midnight coming and I just... didn’t want to be finished."],
	["wick","So if the day’s stuck, it’s a little bit me as well. I thought you should know who you’re walking with."],
	["hero","( Still a very important spark. )"],
	["wick","...That is the nicest thing anyone has ever thought at me. Come on. Before I count to a big number."]],
"arrive5":[
	["vesper","Good evening. It is always good evening. I have seen to that."],
	["wick","It’s HIM! Give back Tuesday!"],
	["vesper","I intend to, little minute. The moment the post arrives. I am certain it is only delayed."],
	["vesper","If the day ends, you see, then the letter did not come. But it has not ended. So it may still. That is simply logic."],
	["vesper","Do go home. The floor becomes unreliable after eleven."]],
"mid5":[
	["wick","He’s not even angry. I had a whole speech for if he was angry."],
	["nettle","Grief with good posture. The most dangerous kind."],
	["wick","Nettle! You came!"],
	["nettle","I was asleep nearby. Go on up. I will hold the stairs. They look at me strangely."]],
"boss5":[
	["vesper","You have come a long way to tell me that it is late."],
	["vesper","Each day I come in, and the sky is still warm where she was standing. That is all I have ever had of her. Warm sky, and Tuesdays."],
	["vesper","I will not turn the page on a letter that has not come."],
	["wick","If you never let the day end, there’s never another morning! You’re the one keeping her out!"],
	["vesper","...That is not logic. That is only true."],
	["vesper","En garde."]],
"phase5":[
	["vesper","I remember every sunset I ever made. Allow me to show you some."]],
"rescue5":[
	["bombazine","POST! POOOOOST! Special delivery! Mind your heads!"],
	["wick","BOMBAZINE!"],
	["bombazine","I got lost FOUR times on the way here! I asked for DIRECTIONS! It was the bravest thing I have ever done!"],
	["bombazine","I cannot give it to him while he is swirling about like that. Hold him still, there’s a good hero!"]],
"ending":[
	["bombazine","Sir. One letter. Three weeks late. It is entirely my fault and I am not an explorer."],
	["vesper","...It is her handwriting. The ink still has sunlight in it."],
	["vesper","‘Dear Evening. Every day I leave the sky warm for you, in case your hands are cold.’"],
	["vesper","‘You asked if we might ever meet. I have thought about it all week. I think we do, you know. Twice a day. We just call it something else.’"],
	["vesper","‘I will leave the light on. Same time tomorrow? Yours, as ever, Morning.’"],
	["vesper","Tomorrow. She asked about tomorrow. And I have been sitting on it."],
	["wick","So. Somebody has to finish the day. That’s me. That’s my bit."],
	["hero","( ... )"],
	["wick","Don’t look like that. I did the counting. Every time we nearly died, we didn’t. That’s a very good list."],
	["wick","And I worked something out. I’m not the last minute there is. I’m the last minute of TUESDAY."],
	["wick","They have those every week."],
	["wick","Fifty-seven. Fifty-eight. Oh, it’s not dark at all. It’s just... quiet. Fifty-nine..."]],
"epilogue":[
	["nettle","Wednesday. Hm. Overrated."],
	["tock","There is a zero percent chance that I am crying. I have used that one already as well."],
	["bombazine","Postman Bombazine, reporting! I have delivered nine letters today. Two of them to the correct houses!"],
	["vesper","I have written back. It took all evening. I believe that is what evenings are for."],
	["wick","PSST! It’s me! It’s next Tuesday! Did you miss me? Don’t answer, I kept count!"],
	["wick","I have the ENTIRE day. Twenty-four hours! And a list with nothing on it yet."],
	["wick","So. What nearly kills us first?"]]
}

# Rotating small talk in the Waiting Room, by chapters finished.
const CHAT = {
"bombazine":[
	["Lost? I? Madam, I am THOROUGHLY ELSEWHERE.","I once stared down a tiger for six hours. It turned out to be a rug. It had no idea who it was dealing with."],
	["Ticket number eight thousand and two. They are on nine. I have excellent posture for waiting.","This lounge reminds me of the Antarctic. Fewer chairs in the Antarctic."],
	["The secret of navigation is confidence. The other secret is a map. I have the first one."],
	["If anyone asks about a letter, you never saw me. If anyone asks about a sandwich, it was like that already."],
	["...Go on ahead. I am only tying my shoe. It is a very long shoe."],
	["Ninety-one letters delivered! And one duck. The duck was not addressed. We talked it through."]],
"nettle":[
	["Spend your seconds on your sword arm. Seconds spent on hats are wasted.","A shield is just a door you are scared behind."],
	["At noon nobody has a shadow. I fought mine for forty years. I won when it stopped turning up."],
	["I am not asleep. I am ambushing a dream."],
	["You are improving. I dislike how proud I am."],
	["He will be polite. Do not be fooled. Parry the manners."],
	["The Evening came to watch me duel. He stayed until the end. He clapped."]],
"tock":[
	["Welcome to the Waiting Room! Your estimated wait is minus four minutes.","The Endless Queue is through there. It is a fight that does not stop. People find it relaxing."],
	["I have calculated the odds of success. They are a number."],
	["I built a jar for a day. I am now building a door for one. It seems only polite."],
	["Do you know, I have been ‘almost six’ since I was made. It is a hopeful sort of hour."],
	["Midnight has never once been wound. Whatever is up there has been holding it by hand."],
	["It is exactly now! I checked. It is my first correct answer and I would like it framed."]]
}

const FALLS = [
	"Death-adjacent incident number %d. I’m not upset. I’m KEEPING RECORDS.",
	"Number %d! We went down! I specifically said not down!",
	"That’s %d. For the record, I closed my eyes for most of it.",
	"%d now. The clouds are starting to recognise us.",
	"Incident %d. You flapped. It didn’t help, but I respected it."]
const CHEERS = ["Yes! Hit it again! It’s still a bit there!","I helped! With the shouting!","That’s what you get for being hollow!","Did you see us? I saw us!"]
const PARRIES = ["MANNERS!","Nettle would nod at that. Slightly.","You can just DO that?!"]

# Shouted across the ring when a champion changes its tune.
const TAUNTS = {
	"Dame Nettle":[["nettle","Good. That was the polite half."]],
	"The Overwinder":[["tock","Oh dear, it has called the Fusewicks! Bat them BACK at it!"],["tock","It is now one hundred and ninety percent wound!"]],
	"The Hushkeeper":[["wick","It ate the middle of my sentence! It ate the"],["wick","Don’t let it finish! No, DO let it finish! Whichever one is bad for it!"]],
	"Old Rush Hour":[["wick","It’s brought more traffic!"],["wick","It’s honking! That’s how you know it’s nearly done!"]]}

# Undelivered post, three for each hour.
const LETTERS = [
	["To the moon","You left your light on again. We don’t mind. The cat likes it."],
	["To whom it may concern","It has stopped concerning me, so I am passing it on. Good luck."],
	["To Dame Nettle","I demand a rematch. Yours, your shadow. P.S. Noon doesn’t suit me. How is four?"],
	["To the sea","Please return my left boot. I will be needing it for the other foot."],
	["To Grandmother","I have eaten the emergency cake. It was not an emergency. It is now."],
	["To Tock","Your warranty expired yesterday. Or will do. We could not tell from your form."],
	["To the author","Loved it, but why does it end? Could you please write ‘and then’ at the bottom?"],
	["To my nap","I miss you. Same place tomorrow? I’ll bring the blanket."],
	["To a ghost","You are welcome to stay, but we’d like the stairs back between two and four."],
	["To Number Nine","You keep getting my post, and I keep getting your weather."],
	["To the thunder","Sorry I shouted back. I was only little."],
	["To Captain Anybody","I would like to be an explorer. I am large and I get lost easily. Is that enough? B."],
	["To tomorrow","No rush."],
	["To the Morning","I thought I saw you today, at the very edge. It was only a window. It was still nice. E."],
	["To Wick","If you’re reading this, you made it all the way to the end and you didn’t run. Told you. Love, Wick."]]

const WARES = [
	{"id":"edge","name":"Long Edge","cost":60,"note":"The Bellblade reaches further."},
	{"id":"heart1","name":"Stout Heart","cost":80,"note":"One more heart."},
	{"id":"magnet","name":"Loose Change","cost":90,"note":"Seconds drift towards you."},
	{"id":"thanks","name":"Good Manners","cost":120,"note":"A parry restores a heart."},
	{"id":"wave","name":"Full Stop","cost":150,"note":"The fourth stroke throws an elemental bolt."},
	{"id":"heart2","name":"Stouter Heart","cost":180,"note":"Another heart."},
	{"id":"sky","name":"Second Thoughts","cost":220,"note":"Double jump with every element."}]
