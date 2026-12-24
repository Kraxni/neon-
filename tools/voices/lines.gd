extends SceneTree
## Lists every line somebody says aloud, in each language, for perform.py:
##   godot --headless --path . -s tools/voices/lines.gd -- out.json
const Tongue = preload("res://game/tongue.gd")
const Speech = preload("res://game/speech.gd")

func _initialize():
	var out = []
	var seen = {}
	for item in Speech.script():
		var key = Speech.key(item[0],Speech.filled(item,item[1]))
		if seen.has(key): continue
		seen[key] = true
		var row = {"key":key,"who":item[0],"mood":item[2]}
		var plain = Speech.ALOUD.get(item[1],item[1])
		for lang in Tongue.LANGUAGES:
			Tongue.choose(lang)
			row[lang] = Speech.filled(item,Tongue.of(plain))
		out.append(row)
	Tongue.choose("en")
	var f = FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"\t"))
	f.close()
	print(out.size()," lines")
	quit()
