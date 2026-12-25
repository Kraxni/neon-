extends SceneTree
## Every line has a recording in every language, and the game plays it well.
const Tongue = preload("res://game/tongue.gd")
const Speech = preload("res://game/speech.gd")
var g
var count = 0
var failed = 0

func check(ok,what):
	count += 1
	if ok: return
	failed += 1
	print("FAIL  ",what)

func _initialize(): call_deferred("run")

func run():
	g = load("res://grove.tscn").instantiate()
	g.save_path = "user://voices_test.cfg"
	DirAccess.remove_absolute(g.save_path)
	root.add_child(g)
	g.set_physics_process(false)
	g.sound.set_process(false)
	recordings()
	conversation()
	along_the_way()
	settings()
	DirAccess.remove_absolute(g.save_path)
	Tongue.choose("en")
	print("%d voice checks, %d failed"%[count,failed])
	g.free()
	quit(int(failed>0))

func recordings():
	var voice = g.sound.speech
	for lang in Tongue.LANGUAGES:
		Tongue.choose(lang)
		var seen = {}
		for item in Speech.script():
			var text = Speech.filled(item,item[1])
			var t = voice.take(item[0],text)
			seen[item[0]] = seen.get(item[0],0)+1
			check(t!=null,"%s, %s: %s"%[lang,item[0],text])
			if t==null: continue
			var spoken = Speech.filled(item,Tongue.of(Speech.ALOUD.get(item[1],item[1])))
			check(t[4]==spoken.md5_text().substr(0,6),"%s: the words have changed since “%s” was recorded"%[lang,spoken])
			check(t[2]>.25 and spoken.length()/t[2]<30 and t[2]<3.5+spoken.length()*.16,"%s: %.1f s for “%s”"%[lang,t[2],spoken])
			check(absf(t[3].length()*Speech.BEAT-t[2])<.11 and "3" in t[3]+"2","the mouth keeps up with “%s”"%spoken)
			var s = voice.stream(item[0],text)
			check(s and absf(s.get_length()-t[2])<.12,"“%s” can be played"%spoken)
		check(seen.size()==Speech.PEOPLE.size(),"everybody has a voice in "+lang)
	Tongue.choose("en")

func step(seconds):
	for i in int(seconds*60):
		g._physics_process(1/60.0)
		g.sound.mix(1/60.0,g)

func conversation():
	var saga = g.saga
	var voice = g.sound.speech
	saga.begin(false)
	step(.2)
	while g.mode=="talk": saga.skip_scene() if not saga.asking() else saga.choose(0)
	step(.2)
	check(not voice.speaking(),"nobody goes on talking after a scene is skipped")
	var line = Speech.script()[0]
	saga.speak([[line[0],line[1],line[2]],["hero","( Hm. )"],[line[0],line[1]]])
	check(voice.speaking() and voice.who==line[0],"a line is spoken as it appears")
	step(voice.length*.5)
	check(saga.shown<saga.words().length(),"the words do not run far ahead")
	check(g.sound.duck<.6,"the music leans back")
	var mouths = {}
	for i in 60:
		mouths[Speech.lips(line[0])] = true
		voice.left = voice.length*i/60.0
	check(mouths.size()>=3,"the mouth has shapes")
	check(Speech.lips("nettle")=="","nobody else moves theirs")
	saga.advance()
	saga.advance()
	check(not voice.speaking(),"the hero only thinks")
	saga.advance()
	saga.advance()
	check(voice.speaking(),"and the next one talks")
	voice.left = .01
	step(.05)
	check(not voice.speaking() and Speech.lips(line[0])=="","a line ends")
	while g.mode=="talk": saga.advance()
	step(1.2)
	check(g.sound.duck>.95,"and the music comes back")

func along_the_way():
	var saga = g.saga
	var voice = g.sound.speech
	saga.bark_rest = 0
	saga.bark("wick",saga.Script_.MEETINGS.met15,1.0)
	check(voice.speaking() and saga.bark_time>=voice.length,"a shout stays up until it has been said")
	var left = voice.left
	g.mode = "pause"
	g.sound.mix(.5,g)
	check(voice.left==left,"a pause holds the sentence")
	g.mode = "play"
	g.sound.mix(.1,g)
	check(voice.left<left,"and it goes on afterwards")
	saga.bark_rest = 0
	saga.bark("wick",saga.Script_.CHEERS[0])
	check(saga.bark_text!=saga.Script_.CHEERS[0],"a cheer waits its turn")
	saga.bark("nettle",saga.Script_.TAUNTS["Dame Nettle"][0][1])
	check(voice.who=="wick" and saga.asides.size()==1 and saga.asides[0][0]=="nettle","nobody is cut off in the middle of a sentence")
	saga.asides = []
	saga.bark_time = 0
	saga.bark("tock","You are 37 seconds short. I counted twice, and got two answers.")
	check(voice.who=="tock" and "37" in saga.bark_text,"any price can be refused aloud")
	check(voice.unread.is_empty(),"nothing went unread: "+str(voice.unread.keys()))
	g.mode = "title"
	g.sound.mix(.1,g)
	check(not voice.speaking(),"the title page is quiet")
	g.mode = "play"

func settings():
	var o = g.options
	var voice = g.sound.speech
	voice.level = 1
	saga_line()
	check(voice.speaking(),"quiet voices still talk")
	g.change_setting(o.VOICES,-1)
	check(voice.level==0 and not voice.speaking(),"turning voices off stops them at once")
	saga_line()
	check(not voice.speaking() and g.saga.reveal==48.0,"with voices off the words keep their own pace")
	g.saga.end_scene()
	voice.level = 4
	o.restore()
	check(voice.level==0,"and that is remembered")

func saga_line(): g.saga.speak([["wick",Speech.script()[0][1]]])
