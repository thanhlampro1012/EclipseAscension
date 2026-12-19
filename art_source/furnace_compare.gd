extends "res://art_source/sundial_compare.gd"

# Each pair of columns uses the same inputs and the in-game camera.
func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=5 or DirAccess.dir_exists_absolute(args[4]) or DirAccess.make_dir_recursive_absolute(args[4])!=OK:
		printerr("Expected before after close_before close_after new_directory")
		quit(2)
		return
	folder = args[4]+"/"
	var main := []
	var close := []
	for label in ["1-84","2-102","2-135"]:
		for dir in [args[0],args[1]]: main.append(dir+"/normal-"+label+".png")
	for tick in [162,337]:
		for dir in [args[2],args[3]]: close.append(dir+"/normal-fight-"+str(tick)+".png")
	sheet("M06_5_Furnace",main,2,800)
	sheet("M06_5_Dragon",close,2,800)
	for preset in PRESETS:
		var flow := []
		var dive := []
		for dir in [args[0],args[1]]:
			for phase in ["1","2"]:
				for tick in [97,98,127,173,178]:
					flow.append(dir+"/"+preset+"-"+phase+"-"+str(tick)+".png")
			for tick in [51,61,62,69]:
				dive.append(dir+"/"+preset+"-swoop-"+str(tick)+".png")
		sheet(preset+"-flow",flow,5,384,true)
		sheet(preset+"-dive",dive,4,384,true)
	quit(1 if faults else 0)
