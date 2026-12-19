extends "res://art_source/cinematic_compare.gd"

# Rows are always Knight, Dragon, Empress for details. Full boards use
# three rows per arena (Normal, F1, Low). No resizing, recolouring or labels over pixels.
func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	folder = args[0]+"/"
	var bosses := ["knight","dragon","empress"]
	var base := args[1]+"/"
	var tag:String = args[2]
	var faces := []
	var battle := []
	var coats := []
	for id in bosses:
		for prefix in ["before1080",tag if tag!="after" else "after1080"]:
			var path:String = base+prefix+"/"+str(id)+"-normal-"
			faces.append(path+"2m.png")
			battle.append(path+"play.png")
			coats.append(path+"5m.png")
	pairs("faces",faces,Rect2i(630,206,664,604))
	pairs("scene",battle,Rect2i(425,195,982,648))
	pairs("coat",coats,Rect2i(692,192,528,708))
	if tag=="after":
		for id in bosses:
			for view in ["play","2m","5m","12m"]:
				var full := []
				var size := "720" if view=="play" else "1080"
				for mode in ["normal","reduced","low"]:
					for variant in ["before","after"]:
						full.append(base+variant+size+"/"+id+"-"+mode+"-"+view+".png")
				pairs(id+"-"+view,full,Rect2i(0,0,1280,720) if view=="play" else Rect2i(0,0,1920,1080))
	print("BOARD ",tag," faults=",faults)
	quit(1 if faults else 0)
