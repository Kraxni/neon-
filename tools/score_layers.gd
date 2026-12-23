extends SceneTree
## Render original PCM layers for the 32-bar Bellwake piece and a close Foley set.
## Render once with Godot --headless --script tools/score_layers.gd, then import.
const RATE = 24000
const BEAT = .68
const CHORDS = [[38,45,52,54],[35,42,50,54],[31,38,47,54],[33,40,47,52],
	[35,42,50,54],[30,37,45,52],[31,38,47,50],[33,40,50,52]]
const ANSWER = [[69,71,74],[66,62,59],[59,62,66],[64,66,64],
	[62,66,69],[69,64,61],[62,59,55],[57,61,64]]
var rng = RandomNumberGenerator.new()
var mixdown = PackedFloat32Array()
var errors = 0

func blank(seconds):
	mixdown.clear()
	mixdown.resize(roundi(RATE*seconds))

func tone(at,midi,duration,level,timbre):
	var offset = roundi(at*RATE)
	var f = 440*pow(2.0,(midi-69.0)/12)
	var count = roundi(duration*RATE)
	var omega = f*TAU
	var breath = 0.0
	for k in count:
		var t = float(k)/RATE
		var p = omega*t
		var u = t/duration
		var fade = smoothstep(0,.012,t)*(1.0-smoothstep(.86,1.0,u))
		var val = 0.0
		match timbre:
			"vessel":
				val = sin(p)+.38*sin(p*2.71+.21)*exp(-4.9*t)+.142*sin(p*4.078+.41)*exp(-9*t)
				val *= exp(-4.6*u)
			"reed":
				var drift = .23*sin(30*t+.78)*smoothstep(.06,.26,t)
				p += drift+.042*sin(t*5.6)
				breath = .77*breath+.23*rng.randf_range(-1,1)
				val = (sin(p)+.26*sin(2*p)+.11*sin(3*p)+.064*breath)*pow(sin(u*PI),.65)
			"string":
				val = sin(p+.07*sin(t*29.0))+.48*sin(p*1.997)*exp(-t*6.5)+.18*sin(p*3.01)
				val *= exp(-3.5*u)*(.85+.15*cos(t*18))
			"bow":
				val = (.67*sin(p+.07*sin(t*29.0))+.35*sin(p*.997)+.16*sin(p*2.01))*pow(sin(u*PI),1.24)
			"glass":
				val = (sin(p)+.33*sin(p*2.005)+.16*sin(p*4.43))*exp(-5.3*u)
			"drum":
				var knock = sin(p+4.48*(1-exp(-t*49)))+.18*sin(p*1.74)
				val = knock*exp(-6.7*u)
			"brass":
				val = (sin(p)+.68*sin(p*2.43)*exp(-t*8.2)+.28*sin(p*3.194))*exp(-4.3*u)
		mixdown[(offset+k)%mixdown.size()] += val*fade*level

func brush(at,seconds,level,cut,fall):
	var offset = roundi(RATE*at)
	var sample = 0.0
	var bass = 0.0
	for k in roundi(RATE*seconds):
		var t = float(k)/RATE
		sample += cut*(rng.randf_range(-1,1)-sample)
		bass += .06*cut*(sample-bass)
		var env = smoothstep(0,.004,t)*(1-smoothstep(.72,1.0,t/seconds))*exp(-fall*t/seconds)
		mixdown[(offset+k)%mixdown.size()] += (sample-bass)*level*env

func save_track(id:String,loop=false):
	var peak = .00001
	var energy = 0.0
	for s in mixdown:
		peak = maxf(absf(s),peak)
		energy += s*s
	var rms = sqrt(energy/mixdown.size())
	if rms<.000001:
		errors += 1
		printerr("Silent track ",id)
		return
	var pcm = PackedByteArray()
	pcm.resize(mixdown.size()*2)
	for j in mixdown.size():
		var fade = 1.0 if loop else 1-smoothstep(mixdown.size()-112,mixdown.size(),j)
		pcm.encode_s16(j*2,roundi(mixdown[j]*fade*26900/peak))
	var track = AudioStreamWAV.new()
	track.mix_rate = RATE
	track.format = AudioStreamWAV.FORMAT_16_BITS
	track.stereo = false
	track.data = pcm
	if loop:
		track.loop_mode = AudioStreamWAV.LOOP_FORWARD
		track.loop_end = mixdown.size()
	var path = "res://audio/"+id+".wav"
	if track.save_to_wav(path)!=OK:
		printerr("Could not write ",path)
		errors += 1
	print(id,"  frames ",mixdown.size(),"  RMS dB ",snappedf(linear_to_db(.821*rms/peak),.1))

func instruments():
	for id in ["bronze","blossom","kites","returning"]:
		blank(32*BEAT)
		for bar in 8:
			var chord = CHORDS[bar]
			var b = 4*bar
			var line = ANSWER[bar]
			match id:
				"bronze":
					# Suspended copper over a resonant water jar.
					tone(b*BEAT,chord[0]+12,1.85,.58,"vessel")
					for j in 3:
						if bar%2 and j==1: continue
						var start = (b+[.5,1.75,3.48][j])*BEAT
						tone(start,line[j]+(12 if j==1 else 0),1.22,[.81,.49,.35][j],"vessel")
						tone(start+.31,line[j]+12,1.13,.18,"glass")
				"blossom":
					tone(b*BEAT,chord[0]+12,3.23,.42,"bow")
					for j in 4:
						tone((b+.5+.83*j)*BEAT,chord[[2,1,3,1][j]]+12,1.33,.41,"string")
					if bar%2==0:
						tone((b+1.5)*BEAT,line[0]+12,.91,.32,"string")
						tone((b+2.5)*BEAT,line[2]+12,1.14,.28,"string")
				"kites":
					tone(b*BEAT,chord[1]+12,2.6,.32,"bow")
					for j in 3:
						if (bar+j)%4==2: continue
						tone((b+[.41,1.88,2.55][j])*BEAT,line[j],BEAT*[1.37,.61,1.94][j],.54,"reed")
					if bar%2==0: tone((b+3.5)*BEAT,chord[2]+36,.64,.087,"vessel")
				"returning":
					for j in 3:
						tone((b+j*.19)*BEAT,chord[j]+12,3.75,.32,"bow")
					if bar%2==1:
						for j in 3:
							tone((b+.5+j)*BEAT,line[j]+12,1.43,.27,"glass")
		save_track(id,true)
	blank(BEAT*16)
	for bar in 4:
		var b = bar*4
		for j in [0,1.5,2,3.25]:
			tone((b+j)*BEAT,34 if j==0 else 41,.49,1 if j==0 else .59,"drum")
		for j in [1,3]:
			brush((b+j)*BEAT,.26,.81,.42,5.3)
			tone((b+j)*BEAT,50,.21,.47,"drum")
		for j in 8: brush((b+.5*j)*BEAT,.17,.31 if j%2==1 else .15,.92,4.9)
		if bar%2: tone((b+3.75)*BEAT,48,.17,.42,"drum")
	save_track("procession",true)

func ambience():
	blank(6.8)
	for k in 46:
		brush(rng.randf_range(0.0,6.8),rng.randf_range(.59,1.58),.34,.22,1.3)
		if k%3==0: tone(k*.14,rng.randf_range(73,88),.22,.079,"vessel")
	for k in 9: brush(k*.74,1.59,1,.032,1.2)
	save_track("rill",true)
	blank(8.16)
	for k in 8: brush(k*1.02,2.27,.92 if k%2==1 else .43,.031,.73)
	for k in 17: brush(k*.48,.86,.093,.26,1.87)
	for k in [0,1,7,12]: tone(k*.55,[74,81,78,86][k%4],2.18,.063,"glass")
	save_track("breeze",true)

func foley():
	for id in ["soil","timber","cobble","wading","tinkle"]:
		blank(.34)
		match id:
			"soil":
				brush(0,.16,.7,.22,4.91)
				for i in 6: brush(rng.randf()*.07,.074,.46,.71,5.6)
				tone(.01,39,.14,.76,"drum")
			"timber":
				tone(0,45,.19,.82,"drum")
				tone(.019,54,.18,.42,"string")
				brush(0,.099,.83,.52,5.9)
			"cobble":
				tone(0,47,.12,.7,"drum")
				brush(.007,.106,.93,.52,5.9)
				brush(.053,.095,.44,.46,5.3)
				tone(.01,63,.09,.19,"brass")
			"wading":
				brush(0,.28,.93,.29,4.7)
				for j in 8:
					tone(.014*j,70.0+rng.randf_range(-4,13),.081,.16,"vessel")
				brush(.051,.25,.42,.76,3.9)
			"tinkle":
				tone(0,41,.148,.8,"drum")
				tone(0,86,.31,.22,"glass")
				brush(0,.1,.77,.38,5.9)
		save_track(id)
	blank(.81)
	tone(0,42,.68,.76,"drum")
	tone(0,54,.53,.32,"brass")
	tone(.061,66,.7,.31,"brass")
	brush(0,.28,.83,.23,5)
	save_track("plate")
	blank(.91)
	for j in 3: tone(.046*j,[69,81,86][j],.74,.59,"glass")
	brush(.013,.37,.74,.18,4.8)
	save_track("answer")
	blank(1.0)
	tone(0,34,.7,.75,"drum")
	tone(.09,46,.78,.42,"drum")
	tone(.16,57,.69,.24,"brass")
	brush(0,.64,.76,.23,3.35)
	save_track("downbeat")
	blank(.96)
	tone(.015,73,.62,.49,"reed")
	tone(.198,85,.21,.26,"vessel")
	tone(.3,83,.31,.24,"reed")
	save_track("warble")

func bubbles(at,pitch,size,volume):
	var start=roundi(at*RATE)
	var count=roundi(size*RATE)
	for i in count:
		var t=float(i)/RATE
		var f=pitch*TAU*t
		var progress=t/size
		var p=f*(.81+.125*progress)+.56*sin(26.*t)
		var envelope=smoothstep(0.,.012,t)*exp(-6.5*progress)*(1.-smoothstep(.79,1.,progress))
		mixdown[(start+i)%mixdown.size()]+=(sin(p)+.21*sin(p*2.03))*envelope*volume

func archive_score():
	# Glass pickups from the previous bar answer a slow viola line. Both
	# delayed copies wrap into the head of the loop, like the reverberant hall.
	rng.seed=76134
	blank(32*BEAT)
	for bar in 8:
		var chord=CHORDS[bar]
		var start=bar*BEAT*4.
		tone(start,chord[0],3.78,.49,"bow")
		tone(start+.31,chord[2],3.27,.24,"bow")
		var phrase=ANSWER[bar]
		for j in range(2 if bar%2 else 3):
			var delay=[.17,1.75,2.96][j]*BEAT
			var note=phrase[2-j]+(12 if j==1 else 0)
			for k in 3:
				tone(start+delay+BEAT*.75*k,note,1.86,[.69,.183,.086][k],"glass")
		if bar in [2,6]: tone(start+1.82,chord[1]+12,2.75,.36,"reed")
	save_track("tideglass",true)
	blank(10.88)
	for i in 21:
		brush(i*.52,2.6,.69,.0092,.97)
		brush(i*.52+.17,1.76,.087,.062,1.37)
	for i in 6:
		var at=rng.randf()*10.88
		for j in 4:
			bubbles(at+.061*j,rng.randf_range(365.,835.)+44*j,.29,.026)
	save_track("undercurrent",true)
	blank(.53)
	tone(0,55,.46,.6,"string")
	tone(.051,74,.45,.46,"glass")
	tone(.12,81,.32,.23,"vessel")
	brush(0,.19,.18,.21,6.)
	save_track("facet")
	blank(1.68)
	for i in 7:
		bubbles(i*.099,522.-48.*i,.62,.53)
		brush(.063*i,.88,.65,.044,1.41)
	tone(.25,38,1.42,.29,"bow")
	tone(.31,57,1.19,.41,"glass")
	save_track("dive")

func _initialize():
	rng.seed=909721
	instruments()
	ambience()
	foley()
	archive_score()
	quit(1 if errors else 0)
