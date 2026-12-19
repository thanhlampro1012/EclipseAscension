extends "res://art_source/sundial_compare.gd"

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=4 or DirAccess.dir_exists_absolute(args[3]) or DirAccess.make_dir_recursive_absolute(args[3])!=OK:
		printerr("Expected before after turns new_directory")
		quit(2)
		return
	folder = args[3]+"/"
	var comparison := []
	for label in ["open-2-84","break-1-56","mist-1-52"]:
		for dir in [args[0],args[1]]:
			comparison.append(dir+"/normal-"+label+".png")
	sheet("M06_5_Mirror",comparison,2,800)
	var change := []
	for mode in ["open","seal","break"]:
		for tick in [56,89]:
			change.append(args[1]+"/low-"+mode+"-2-"+str(tick)+".png")
	sheet("M06_5_Glass",change,2,704,true)
	var turn := []
	for mode in ["open","seal","break"]:
		for i in 8:
			turn.append(args[2]+"/low-"+mode+"-angle-"+str(i)+".png")
	sheet("orbit",turn,4,416,true)
	for preset in PRESETS:
		var marks := []
		var prism := []
		for phase in ["1","2"]:
			for move in ["frost","mist"]:
				for tick in ([12,52,65,66,76] if move=="frost" else [12,52,94,95,105]):
					marks.append(args[1]+"/"+preset+"-"+move+"-"+phase+"-"+str(tick)+".png")
			for move in ["open","seal","break"]:
				for tick in [16,23,33,56,89]:
					prism.append(args[1]+"/"+preset+"-"+move+"-"+phase+"-"+str(tick)+".png")
		for dir in [args[0],args[1]]:
			var name:String = dir+"/"+preset+"-mist-1-52.png"
			# A fixed window around the feet, above the HUD, for this exact camera only.
			var original := Image.load_from_file(name)
			if original: measure(name,original,Rect2i(461,458,236,60))
			else: faults += 1
		sheet(preset+"-ash",marks,5,368,true)
		sheet(preset+"-rays",prism,5,368,true)
	quit(1 if faults else 0)
