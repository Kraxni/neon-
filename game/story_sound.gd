extends Node
## The story's own score. Each hour keeps two stems running in the
## same bar, so the fight joins the tune instead of replacing it.
const HOURS = {-1:"hub",0:"morning",1:"noon",2:"afternoon",3:"storm",4:"midnight",5:"thirteen",6:"minute"}
const GAIN = {"tune":-4.0,"fight":-6.0,"solo":-4.0}
# Flourishes are written in F. Each hour hears them in its own key, and the
# minor hours in the major key next door.
const TUNING = {-1:0,0:2,1:-3,2:-2,3:-5,4:-1,5:-1,6:0}
const FADE = {"tune":.8,"fight":2.6,"solo":1.1}
var players = {}
var levels = {"tune":0.0,"fight":0.0,"solo":0.0}
var playing = {"tune":"","fight":"","solo":""}
var mute = false
var hush = 0.0

func setup(quiet):
	mute = quiet
	for part in levels:
		var p = AudioStreamPlayer.new()
		add_child(p)
		p.volume_db = -80
		players[part] = p

func titled(game):
	return game.mode in ["title","bonus","story","story_confirm","stories"] or (game.mode in ["guide","help","settings","keys"] and game.previous in ["title","bonus"])

func wanted(game):
	# What each part should be playing right now, and how loudly.
	var saga = game.saga
	if titled(game): return {"tune":["title",1.0],"fight":["",0.0],"solo":["",0.0]}
	if not saga.active: return {"tune":["",0.0],"fight":["",0.0],"solo":["",0.0]}
	var hour = HOURS[saga.level]
	var fighting = not game.battle.enemies.is_empty() or saga.rushing()
	var solo = ""
	# The ending is read to the slow piece.
	if game.mode=="read" and saga.finale: solo = "sad"
	elif fighting and is_instance_valid(saga.boss) and saga.boss.hp>0: solo = "almanac" if saga.arena and saga.arena.boss=="The Hour Hand" else "champion"
	return {"tune":[hour,0.0 if solo!="" else 1.0],"fight":[hour+"_fight",1.0 if fighting and solo=="" else 0.0],"solo":[solo,1.0 if solo!="" else 0.0]}

func mix(dt,game,gain):
	var want = wanted(game)
	hush = maxf(0,hush-dt)
	gain *= lerpf(1.0,.42,smoothstep(0,.7,hush))
	for part in levels:
		var id = want[part][0]
		var goal = want[part][1]
		# A different piece waits for the old one to leave the room, and an
		# empty stage has to be given its piece before it can fade anything in.
		if id!=playing[part]: goal = 0.0
		levels[part] = move_toward(levels[part],goal,dt*FADE[part])
		var p = players[part]
		if levels[part]<=0 and id!=playing[part]:
			p.stop()
			playing[part] = id
			if id!="":
				p.stream = load("res://audio/story/%s.ogg"%id)
				if p.stream!=null: p.stream.loop = true
		if mute or playing[part]=="" or p.stream==null: continue
		# Holding the minute drags the whole orchestra down with it.
		p.pitch_scale = lerpf(p.pitch_scale,.5 if game.saga.flow()<.5 else 1.0,minf(1,dt*5))
		p.volume_db = GAIN[part]+linear_to_db(maxf(.0001,gain*sin(levels[part]*PI*.5)))
		if part=="fight":
			# The band under the band: it comes in on the tune's own beat and
			# leaves the stand when nobody is fighting.
			if levels[part]<=0:
				if p.playing: p.stop()
			elif not p.playing and in_step(): p.play(fposmod(players.tune.get_playback_position(),p.stream.get_length()))
		elif not p.playing and levels[part]>0: p.play()

func in_step(): return players.tune.playing and playing.fight==playing.tune+"_fight"

func rest():
	for part in levels:
		levels[part] = 0.0
		playing[part] = ""
		players[part].stop()
