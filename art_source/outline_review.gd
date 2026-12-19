extends SceneTree

# A04 late Q over Lance. Keep all three exposures for the suspect case and any empty mask.
const TICKS := [27,10,17,22,34,42]
var arena
var path:String
var faults := 0
var rejected := 0
var probe := false

func _initialize():
	var args := OS.get_cmdline_user_args()
	probe = args.size()==2 and args[1]=="probe"
	if (args.size()!=1 and not probe) or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK or DisplayServer.get_name()=="headless":
		quit(2)
		return
	path = args[0]+"/"
	call_deferred("run")

func capture() -> Image:
	for i in 2: await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func run():
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.profile.fields.sound = false
	arena.focused = false
	for i in 14: await RenderingServer.frame_post_draw
	for tick in TICKS:
		var folder := path+"mask-"+str(tick)+"/"
		if DirAccess.make_dir_recursive_absolute(folder)!=OK:
			quit(2)
			return
		var ledger := FileAccess.open(folder+"overlap.csv",FileAccess.WRITE)
		if not ledger:
			quit(2)
			return
		ledger.store_line("mode,action,face,visible,retained,missing")
		for mode in ["normal","reduced","low"]:
			arena.profile.fields.reduced = mode=="reduced"
			arena.profile.fields.low = mode=="low"
			arena.settings()
			for face in 8:
				for attempt in 3:
					if await sample(tick,mode,face,folder,ledger,attempt): break
					if attempt==2:
						printerr("Invalid sample after three pauses ",tick," ",mode," ",face)
						faults += 1
		ledger.close()
	print("OUTLINE faults=",faults," rejected=",rejected)
	arena.queue_free()
	await process_frame
	quit(1 if faults else 0)

func save_exposures(prefix:String,lit:Image,clean:Image,unlit:Image):
	if lit.save_png(prefix+".png")!=OK: faults += 1
	if clean.save_png(prefix+"-rail.png")!=OK: faults += 1
	if unlit.save_png(prefix+"-off.png")!=OK: faults += 1

# Retry only if a pause overlay invalidated the exposures. Never retry an empty gameplay mask.
func sample(tick:int,mode:String,face:int,folder:String,ledger:FileAccess,attempt:int) -> bool:
	arena.launch(true,2578540292)
	arena.time = 0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d = arena.duel
	d.hero = Vector3.BACK.rotated(Vector3.UP,face*PI/4.0)*2.05
	d.boss = -d.hero
	d.facing = d.toward()
	d.hp = 55
	d.phase = 2
	d.bhp = 420
	d.energy = 100
	d.echoes.append("fall")
	d.telegraph("lance")
	arena.refresh(0,true)
	arena.handle(KEY_Q)
	for i in tick: arena._physics_process(1.0/60)
	var tag := mode+"-totality-"+str(face)
	if not arena.fx.warning.visible or arena.mode!="play" or d.ticks!=tick:
		printerr("Invalid warning ",tick," ",tag)
		faults += 1
		return true
	var lit := await capture()
	if probe and tick==17 and mode=="normal" and face==0 and attempt==0 and arena.mode=="play":
		print("PROBE pause after lit")
		arena.handle(KEY_ESCAPE)
	for item in arena.fx.pool: item.root.hide()
	arena.fx.gathering.hide()
	var clean := await capture()
	arena.fx.warning.hide()
	var unlit := await capture()
	if arena.mode=="pause":
		rejected += 1
		print("REJECT pause ",tick," ",tag," attempt=",attempt+1)
		save_exposures(folder+"pause-"+str(attempt+1)+"-"+tag,lit,clean,unlit)
		return false
	var total := 0
	var kept := 0
	for y in range(290,640):
		for x in range(230,1050):
			var c := clean.get_pixel(x,y)
			if c.r<0.8 or c.r-c.b<0.42 or c.r-unlit.get_pixel(x,y).r<0.27: continue
			total += 1
			var v := lit.get_pixel(x,y)
			if v.r>=0.8 and v.r-v.b>=0.42: kept += 1
	ledger.store_line("%s,totality,%d,%d,%d,%d"%[mode,face,total,kept,total-kept])
	if total==0 or kept==0 or arena.mode!="play":
		printerr("Invalid mask ",tick," ",tag," kept=",kept,"/",total," mode=",arena.mode)
		faults += 1
	if face in [0,3] or total==0 or kept==0 or arena.mode!="play":
		save_exposures(folder+tag,lit,clean,unlit)
	return true
