extends Node
## The Missing Tuesday's own score. Each hour keeps two stems running in the
## same bar, so the fight joins the tune instead of replacing it.
const HOURS = {-1:"hub",0:"morning",1:"noon",2:"afternoon",3:"storm",4:"midnight",5:"thirteen",6:"minute"}
const GAIN = {"tune":-10.0,"fight":-10.5,"solo":-8.5}
const FADE = {"tune":.8,"fight":2.6,"solo":1.1}
var players = {}
var levels = {"tune":0.0,"fight":0.0,"solo":0.0}
var playing = {"tune":"","fight":"","solo":""}
var syllables = {}
var talkers = []
var last = -1
var mute = false

func setup(quiet):
	mute = quiet
	for part in levels:
		var p = AudioStreamPlayer.new()
		add_child(p)
		p.volume_db = -80
		players[part] = p
	for i in 3:
		var t = AudioStreamPlayer.new()
		add_child(t)
		talkers.append(t)

func wanted(game):
	# What each part should be playing right now, and how loudly.
	var saga = game.saga
	if not saga.active: return {"tune":["",0.0],"fight":["",0.0],"solo":["",0.0]}
	var hour = HOURS[saga.level]
	var fighting = not game.battle.enemies.is_empty() and game.mode!="talk"
	var solo = ""
	if game.mode=="talk" and saga.mood_music=="sad": solo = "sad"
	elif fighting and is_instance_valid(saga.boss) and saga.boss.hp>0: solo = "almanac" if saga.arena and saga.arena.boss=="Miss Almanac" else "champion"
	return {"tune":[hour,0.0 if solo!="" else 1.0],"fight":[hour+"_fight",1.0 if fighting and solo=="" else 0.0],"solo":[solo,1.0 if solo!="" else 0.0]}

func mix(dt,game,gain):
	var want = wanted(game)
	for part in levels:
		var id = want[part][0]
		var goal = want[part][1]
		# A different piece waits for the old one to leave the room.
		if id!=playing[part] and playing[part]!="": goal = 0.0
		levels[part] = move_toward(levels[part],goal,dt*FADE[part])
		var p = players[part]
		if levels[part]<=0 and id!=playing[part]:
			p.stop()
			playing[part] = id
			if id!="":
				p.stream = load("res://audio/story/%s.ogg"%id)
				p.stream.loop = true
		if mute or playing[part]=="" or p.stream==null: continue
		# Holding the minute drags the whole orchestra down with it.
		p.pitch_scale = lerpf(p.pitch_scale,.5 if game.saga.flow()<.5 else 1.0,minf(1,dt*5))
		p.volume_db = GAIN[part]+linear_to_db(maxf(.0001,gain*sin(levels[part]*PI*.5)))
		if not p.playing and (levels[part]>0 or part=="fight"): p.play(players.tune.get_playback_position() if part=="fight" else 0.0)

func rest():
	for part in levels:
		levels[part] = 0.0
		playing[part] = ""
		players[part].stop()

func say(who,db):
	if who=="hero" or mute: return
	if not syllables.has(who):
		syllables[who] = []
		for i in 6: syllables[who].append(load("res://audio/story/voice_%s_%d.wav"%[who,i]))
	var pick = randi()%6
	if pick==last: pick = (pick+1)%6
	last = pick
	var t = talkers.pop_front()
	talkers.append(t)
	t.stream = syllables[who][pick]
	t.pitch_scale = randf_range(.95,1.07)
	t.volume_db = db
	t.play()
