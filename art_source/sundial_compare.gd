extends SceneTree

# Original pixels for measurements, reduced images only for visual inspection.
const PATCH := Rect2i(300,324,132,100)
const SHOULDER_PATCH := Rect2i(700,324,132,100)
const PRESETS := ["normal","reduced","low"]
var sources:PackedStringArray
var folder:String
var faults := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or DirAccess.dir_exists_absolute(args[2]) or DirAccess.make_dir_recursive_absolute(args[2])!=OK:
		quit(2)
		return
	sources = args.slice(0,2)
	folder = args[2]+"/"
	var compare := []
	var impact := []
	for preset in PRESETS:
		for source in sources:
			var file:String = source+"/"+preset+"-104.png"
			var shot := Image.load_from_file(file)
			if not shot or shot.get_size()!=Vector2i(1280,720):
				quit(2)
				return
			measure(file,shot,PATCH)
			# F1 uses the over-shoulder camera even on the ground.
			if preset=="reduced": measure(file,shot,SHOULDER_PATCH)
			compare.append(file)
		for tick in [60,71,78,110]:
			impact.append(sources[1]+"/"+preset+"-impact-"+str(tick)+".png")
		for move in ["cleave","ring"]:
			var paths := []
			for source in sources:
				for i in 8:
					paths.append(source+"/"+preset+"-"+move+"-"+str(i)+".png")
			sheet(preset+"-"+move,paths,4,368,true)
	sheet("M06_5_Light",compare,2,800)
	sheet("M06_5_Wave",impact,4,480)
	quit(1 if faults else 0)

func measure(file:String,shot:Image,area:Rect2i):
	var light := 0.0
	var bright := 0
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var c := shot.get_pixel(x,y)
			var luma := c.r*0.2126+c.g*0.7152+c.b*0.0722
			light += luma
			if luma>=0.85: bright += 1
	print(file," x=",area.position.x," mean=",snappedf(light/area.get_area(),0.0001)," bright=",bright)

func sheet(label:String,paths:Array,columns:int,width:int,gray:=false):
	var size := Vector2i(width,width*9/16)
	var board := Image.create_empty((size.x+5)*columns+5,(size.y+5)*(paths.size()/columns)+5,false,Image.FORMAT_RGB8)
	board.fill(Color("0d1220"))
	for i in paths.size():
		var original := Image.load_from_file(paths[i])
		if not original or original.get_size()!=Vector2i(1280,720):
			faults += 1
			continue
		original.convert(Image.FORMAT_RGB8)
		original.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
		board.blit_rect(original,Rect2i(Vector2i.ZERO,size),Vector2i(5+(i%columns)*(size.x+5),5+(i/columns)*(size.y+5)))
	if board.save_png(folder+label+".png")!=OK: faults += 1
	if gray:
		board.convert(Image.FORMAT_L8)
		if board.save_png(folder+label+"-gray.png")!=OK: faults += 1
