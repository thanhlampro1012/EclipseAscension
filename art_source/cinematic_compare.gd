extends "res://art_source/sundial_compare.gd"

# Pair ungraded, unscaled crops. Rows in the preset sheet retain the entire HUD.
func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or DirAccess.dir_exists_absolute(args[1]) or DirAccess.make_dir_recursive_absolute(args[1])!=OK:
		quit(2)
		return
	folder = args[1]+"/"
	var base := args[0]+"/"
	var battle := []
	for id in ["knight/normal-114","knight/normal-929","dragon/normal-163"]:
		var prior := "paired" if id.begins_with("dragon/") and DirAccess.dir_exists_absolute(base+"paired-dragon") else "base"
		for run in [prior,"candidate"]: battle.append(base+run+"-"+id+".png")
	pairs("M06_Cinematic",battle,Rect2i(282,72,700,436))
	var close := []
	for id in ["knight-face","knight-grip","empress-wrist","dragon-tail1"]:
		for run in ["base","candidate"]: close.append(base+run+"-hd/"+id+".png")
	pairs("M06_Detail",close,Rect2i(600,312,720,456),[Vector2i(600,312),Vector2i(600,312),
		Vector2i(1120,548),Vector2i(1190,368)])
	var phase := []
	for id in ["knight/normal-2541","empress/normal-2693","empress/normal-2728"]:
		for run in ["base","candidate"]: phase.append(base+run+"-"+id+".png")
	pairs("M06_Phase",phase,Rect2i(278,55,724,432))
	var presets := []
	for id in ["knight","dragon","empress"]:
		var before := "paired" if id=="dragon" and DirAccess.dir_exists_absolute(base+"paired-dragon") else "base"
		var old := FileAccess.get_sha256(base+before+"-"+id+"/trace.csv")
		var current := FileAccess.get_sha256(base+"candidate-"+id+"/trace.csv")
		if old.is_empty() or current!=old:
			printerr("FAIL gameplay trace ",id)
			faults += 1
		print("TRACE ",id," ",current)
		var tick:String = {"knight":"109","dragon":"163","empress":"144"}[id]
		for mode in PRESETS:
			var group:String = "candidate" if mode=="normal" else mode
			if mode=="low" and id=="dragon" and DirAccess.dir_exists_absolute(base+"retry-low-dragon"):
				group = "retry-low"
			presets.append(base+group+"-"+id+"/"+mode+"-"+tick+".png")
	sheet("M06_Signals",presets,3,592)
	# A fixed patch on the brow and eyes where Q coincides with the phase change.
	for group in ["base","take","candidate"]:
		var file:String = base+group+"-empress/normal-2693.png"
		if FileAccess.file_exists(file): measure(file,Image.load_from_file(file),Rect2i(639,195,40,36))
	for file in battle.slice(4):
		var frame := Image.load_from_file(file)
		if not frame: continue
		var hot := 0
		for y in range(307,445):
			for x in range(562,618):
				var c := frame.get_pixel(x,y)
				if c.r>0.75 and c.r>c.g*1.11 and c.r>1.7*c.b: hot += 1
		print("FIRE ",file," ",hot," / 7728")
	print("CINEMATIC sheets faults=",faults)
	quit(1 if faults else 0)

func pairs(label:String,paths:Array,area:Rect2i,origins:=[]):
	var size := area.size+Vector2i(6,6)
	var board := Image.create_empty(2*size.x+6,paths.size()/2*size.y+6,false,Image.FORMAT_RGB8)
	board.fill(Color("0d1220"))
	for i in paths.size():
		if not origins.is_empty(): area.position = origins[i/2]
		var frame := Image.load_from_file(paths[i])
		if not frame or not Rect2i(Vector2i.ZERO,frame.get_size()).encloses(area):
			faults += 1
			continue
		frame.convert(Image.FORMAT_RGB8)
		board.blit_rect(frame,area,Vector2i(6+i%2*size.x,6+i/2*size.y))
	if board.save_png(folder+label+".png")!=OK: faults += 1
