extends "res://art_source/cinematic_compare.gd"

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or DirAccess.dir_exists_absolute(args[1]) or DirAccess.make_dir_recursive_absolute(args[1])!=OK:
		quit(2)
		return
	folder = args[1]+"/"
	var root_path := args[0]+"/"
	var old := FileAccess.get_sha256(root_path+"before/trace.csv")
	if old.is_empty() or old!=FileAccess.get_sha256(root_path+"flow/trace.csv") or old!=FileAccess.get_sha256(root_path+"slow/trace.csv"):
		printerr("Input or simulation changed during the takes")
		quit(1)
		return
	# Compare the last approach, the end of hit stop and the first follow-through.
	var paths := []
	for diff in [-4,-1,0,3]:
		for run in ["before","flow"]:
			paths.append(root_path+run+"/dual-totality"+str(diff)+".png")
	pairs("M06_Flow",paths,Rect2i(225,79,690,454))
	paths.clear()
	for action in ["single-heavy","dual-echo","single-plunge"]:
		for diff in [-2,-1,0,3]:
			paths.append(root_path+"flow/"+action+str(diff)+".png")
	sheet("M06_Combos",paths,4,480)
	print("FLOW_BOARD trace=",old," faults=",faults)
	quit(1 if faults else 0)
