extends "res://art_source/sundial_compare.gd"

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or DirAccess.dir_exists_absolute(args[1]) or DirAccess.make_dir_recursive_absolute(args[1])!=OK:
		quit(2)
		return
	folder = args[1]+"/"
	for weapon in 2:
		for guide in 2:
			for phase in [1,2]:
				var moves := ["cleave","lance","fall","ring","twin","return","breath","swoop","landing","prism","frost","snow"]
				if phase==1:
					moves.erase("twin")
					moves.erase("return")
				var paths := []
				var label := "p%d-w%d-a%d"%[phase,weapon,guide]
				for move in moves:
					for moment in ["warn","hit"]:
						paths.append(args[0]+"/low-"+label+"-"+move+"-"+moment+".png")
				sheet(label,paths,6 if phase==2 else 4,336,true)
	quit(1 if faults else 0)
