extends SceneTree

func _initialize():
	var output := FileAccess.open("res://build/windows/GODOT-NOTICES.txt",FileAccess.WRITE)
	if not output:
		quit(1)
		return
	output.store_line(Engine.get_license_text())
	for item in Engine.get_copyright_info():
		output.store_line("\n"+item.name)
		for part in item.parts:
			output.store_line("  License: "+part.license)
			for line in part.copyright: output.store_line("  "+line)
	var terms := Engine.get_license_info()
	for k in terms: output.store_line("\n"+k+"\n"+terms[k])
	output.close()
	quit(0)
