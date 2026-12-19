extends SceneTree
# Compare two M06.1 "match" capture folders at 1280x720. The regions are
# anchored to the seed 2088 parry and dash, not to a hand-picked bright pixel.
const PARRY := Rect2i(432,237,160,160)
const DASH := Rect2i(490,255,185,240)

func count_pixels(image:Image,area:Rect2i,glare:bool) -> int:
	var count := 0
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var c := image.get_pixel(x,y)
			if glare:
				if minf(c.r,minf(c.g,c.b))>=0.95: count += 1
			elif c.b>=0.45 and c.b-c.r>=0.26 and c.g-c.r>=0.16:
				count += 1
	return count

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or FileAccess.file_exists(args[2]):
		printerr("Expected previous_dir current_dir new_sheet.png")
		quit(2)
		return
	var board := Image.create_empty(1938,1098,false,Image.FORMAT_RGB8)
	board.fill(Color("0d1220"))
	for row in 2:
		var tick := 104 if row==0 else 145
		var counts := []
		for column in 2:
			var file := args[column].path_join(str(tick)+".png")
			var shot := Image.load_from_file(file)
			if not shot or shot.get_size()!=Vector2i(1280,720):
				printerr("Expected 1280x720 ",file)
				quit(2)
				return
			counts.append(count_pixels(shot,PARRY if row==0 else DASH,row==0))
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(960,540,Image.INTERPOLATE_LANCZOS)
			board.blit_rect(shot,Rect2i(0,0,960,540),Vector2i(6+966*column,6+546*row))
		print("tick=",tick," pixels_before=",counts[0]," pixels_after=",counts[1])
	quit(0 if board.save_png(args[2])==OK else 1)
