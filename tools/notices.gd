extends SceneTree
## Reproduce the engine and third-party credits from the exact Godot binary.
func _initialize():
	var path = OS.get_cmdline_user_args()[0]
	var f = FileAccess.open(path,FileAccess.WRITE)
	if f==null:
		printerr("Cannot write notices to ",path)
		quit(1)
		return
	f.store_line("ELEMENTA  /  The Bellwake Isles\n")
	f.store_line("Built with Godot Engine "+Engine.get_version_info().string)
	f.store_line(Engine.get_license_text())
	var fonts = {"Cormorant":"cormorant/OFL","Alegreya Sans":"alegreya_sans/OFL","Homemade Apple":"hands/HomemadeApple-LICENSE","Nothing You Could Do":"hands/NothingYouCouldDo-OFL"}
	for font in fonts:
		f.store_line("\n"+font.to_upper()+"\n")
		f.store_line(FileAccess.get_file_as_string("res://art/fonts/"+fonts[font]+".txt"))
	f.store_line("\nDEBUG MENU\n")
	f.store_line(FileAccess.get_file_as_string("res://addons/debug_menu/LICENSE.md"))
	for record in Engine.get_copyright_info():
		f.store_line("\n"+record.name)
		for part in record.parts:
			for credit in part.copyright: f.store_line(credit)
			f.store_line("License: "+part.license)
	var licenses = Engine.get_license_info()
	for label in licenses:
		f.store_line("\n"+label+"\n")
		f.store_line(licenses[label])
	f.close()
	quit()
