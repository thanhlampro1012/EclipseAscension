extends "res://art_source/sundial_compare.gd"

# Use a fixed 1:1 crop for detail. Retain the full HUD and all presets on separate sheets.
const AREA := Rect2i(320,48,640,432)
const MOMENTS := ["break-12","charge-14","shift-43"]

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size() not in [3,4] or DirAccess.dir_exists_absolute(args[2]) or DirAccess.make_dir_recursive_absolute(args[2])!=OK:
		quit(2)
		return
	folder = args[2]+"/"
	var board := Image.create_empty(AREA.size.x*2+18,AREA.size.y*3+24,false,Image.FORMAT_RGB8)
	board.fill(Color("0d1220"))
	for mode in PRESETS:
		var frames := []
		for row in MOMENTS.size():
			for column in 2:
				var file:String = args[column]+"/"+mode+"-"+MOMENTS[row]+".png"
				frames.append(file)
				if mode!="normal": continue
				var frame := Image.load_from_file(file)
				if not frame or frame.get_size()!=Vector2i(1280,720):
					quit(1)
					return
				frame.convert(Image.FORMAT_RGB8)
				board.blit_rect(frame,AREA,Vector2i(6+column*(AREA.size.x+6),6+row*(AREA.size.y+6)))
		sheet(mode,frames,2,768,true)
	if board.save_png(folder+"M06_5_Eclipse.png")!=OK: faults += 1
	if args.size()==4:
		# Same phase clock (45 ticks left) in all three seed 2088 movies.
		var base := args[3]+"/"
		var knight := "Ky-Si-2" if DirAccess.dir_exists_absolute(base+"Ky-Si-2") else "Ky-Si"
		sheet("M06_5_Phase",[base+knight+"/normal-fight-2247.png",
			base+"Rong-Lua/normal-fight-2326.png",base+"Nu-Hoang/normal-fight-2740.png"],1,896)
	quit(1 if faults else 0)
