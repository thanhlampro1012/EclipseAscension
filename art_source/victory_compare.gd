extends "res://art_source/sundial_compare.gd"

# Pair the last playable shot, the results screen and the restored lobby.
func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size() not in [2,3] or DirAccess.dir_exists_absolute(args[1]) or DirAccess.make_dir_recursive_absolute(args[1])!=OK:
		quit(2)
		return
	var base := args[0]+"/"
	folder = args[1]+"/"
	var finished := []
	for boss in ["Ky-Si","Rong-Lua",args[2] if args.size()==3 else "Nu-Hoang"]:
		for t in [100,231]:
			finished.append(base+boss+"/normal-outro-"+str(t)+".png")
	sheet("M06_5_Victory",finished,2,800)
	for mode in PRESETS:
		var sequence := []
		var pair := []
		for boss in ["knight","dragon","empress"]:
			for t in ["18","34","47","67","result","lobby"]:
				sequence.append(base+"after/"+mode+"-"+boss+"-"+t+".png")
		for moment in ["knight-60","dragon-result","empress-lobby"]:
			for source in ["before","after"]:
				pair.append(base+source+"/"+mode+"-"+moment+".png")
		sheet(mode+"-sequence",sequence,6,352,true)
		sheet(mode+"-compare",pair,2,720,true)
	quit(1 if faults else 0)
