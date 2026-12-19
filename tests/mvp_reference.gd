extends SceneTree
# M06.1. Reuse the same input tape across headless checks, movies and live runs.
# Pass an empty output directory, mode, preset and scene after -- (art_source/M06_1.md).
const SEED := 2088
const LENGTH := {"match":1440,"miss":144,"lance":143,"overlap":880}
const ReleaseBench = preload("res://game/release_bench.gd")
const ACTIONS := ReleaseBench.ACTIONS
const SHOTS := {
	"match":[16,17,18,33,34,57,92,104,113,145,155,172,196,448,691,750,1177],
	"miss":[88,103,104,115],
	"lance":[50,84,92,96,99,100],
	"overlap":[790,802,815,819,824,836,845]
}

var arena
var folder:String
var mode:String
var preset:String
var scene:String
var limit:int
var faults := 0
var samples := []
var last := 0
var run := -1
var before_dash:Vector3
var resumes := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=4 or args[0].is_empty() or args[1] not in ["check","movie","bench"] or args[2] not in ["normal","low","reduced"] or not LENGTH.has(args[3]):
		printerr("Expected: output_dir check|movie|bench normal|low|reduced match|miss|lance|overlap")
		quit(2)
		return
	folder = args[0]+"/"
	mode = args[1]
	preset = args[2]
	scene = args[3]
	limit = LENGTH[scene]
	if (mode!="check" and DisplayServer.get_name()=="headless") or (mode=="bench" and scene!="match"):
		printerr("Movies and benchmarks need a display. Only match is timed.")
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		printerr("Cannot create output directory.")
		quit(2)
		return
	for name in ["trace.csv","frames.csv","turns.csv"]:
		if FileAccess.file_exists(folder+name):
			printerr("Use a fresh output directory for each run.")
			quit(2)
			return
	call_deferred("start")

func verify(ok:bool,label:String):
	if ok: return
	faults += 1
	if faults<6: printerr("FAIL ",label," at tick ",arena.duel.ticks)

func reset():
	arena.time = 0.0
	var drill := scene in ["lance","overlap"]
	arena.launch(drill,SEED,"lance" if drill else "")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	arena.select_pad(-1)

func start():
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"isolated-"+str(Time.get_ticks_usec())+".cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.profile.fields.low = preset=="low"
	arena.profile.fields.reduced = preset=="reduced"
	arena.settings()
	reset()
	print("REFERENCE ",scene," ",mode," ",preset," seed=",SEED," size=",root.size,
		" scale=",root.scaling_3d_scale," CPU=",OS.get_processor_name()," GPU=",RenderingServer.get_video_adapter_name())
	if mode=="bench":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		run = 0
		return
	var trace := FileAccess.open(folder+"trace.csv",FileAccess.WRITE)
	if not trace:
		quit(3)
		return
	trace.store_line("tick,key,press,locked,hero,boss,move,state,left,action,age,freeze,hp,bhp,energy,parries,events,warning,yaw,visible,left_ankle,right_ankle")
	for t in range(1,limit+1):
		var input := advance(t)
		var d = arena.duel
		if d.ticks!=t: break
		var events := PackedStringArray()
		for event in d.events: events.append(event.id)
		var chest:Vector3 = d.boss+Vector3.UP*2
		var cam:Camera3D = arena.cam
		var uv := cam.unproject_position(chest)/root.get_visible_rect().size
		var visible := not cam.is_position_behind(chest) and uv.x>=0.05 and uv.x<=0.95 and uv.y>=0.1 and uv.y<=0.81
		# Only sample the procedural ankles when they drive the visible mesh.
		var feet = arena.hero.ankles
		var rig:bool = arena.hero.pair.model.visible
		trace.store_csv_line(PackedStringArray([t,input[0],input[1],d.locked,d.hero,d.boss,d.move,d.state,d.left,
			d.action,d.age,d.freeze,d.hp,d.bhp,d.energy,d.parries,"+".join(events),arena.fx.warning.visible,
			cam.yaw,visible,"" if rig else feet[0].global_position,"" if rig else feet[1].global_position]))
		if mode=="movie":
			await RenderingServer.frame_post_draw
			if t in SHOTS[scene]:
				verify(root.get_texture().get_image().save_png(folder+str(t)+".png")==OK,"capture")
	trace.close()
	verify(arena.duel.ticks==limit,"uninterrupted replay")
	print("TRACE ticks=",arena.duel.ticks)
	if scene=="match" and mode=="check": measure_turns()
	finish()

# Keep the first run intact. Sweep one change of direction through the stride on
# fresh duels. Height alone is a proxy for contact, not a verdict on the animation.
func measure_turns():
	var out := FileAccess.open(folder+"turns.csv",FileAccess.WRITE)
	if not out:
		verify(false,"turn log")
		return
	out.store_line("key,tick,side,x1,y1,z1,x2,y2,z2,delta_m,plant,ground_drift_m")
	var planted := 0
	var over_limit := 0
	var worst := 0.0
	for direction in ["D","A","W","stop"]:
		for tick in range(8,32):
			reset()
			var held:Dictionary = arena.controls.held_keys
			held[KEY_D] = true
			for i in tick-1: arena._physics_process(1.0/60)
			var feet = arena.hero.ankles
			var before := [feet[0].global_position,feet[1].global_position]
			held[KEY_D] = direction=="D"
			held[KEY_A] = direction=="A"
			held[KEY_W] = direction=="W"
			arena._physics_process(1.0/60)
			verify(arena.duel.ticks==tick and arena.mode=="play","turn input")
			for i in 2:
				var a:Vector3 = before[i]
				var b:Vector3 = feet[i].global_position
				var on_floor := absf(a.y-0.078)<0.0001 and absf(b.y-0.078)<0.0001
				var drift := Vector2(a.x,a.z).distance_to(Vector2(b.x,b.z))
				if on_floor:
					planted += 1
					if drift>0.05: over_limit += 1
					worst = maxf(worst,drift)
				out.store_csv_line(PackedStringArray([direction,tick,i,a.x,a.y,a.z,b.x,b.y,b.z,b.distance_to(a),on_floor,drift]))
	out.close()
	print("TURN planted=",planted," over_5cm=",over_limit," max_m=",worst)

func advance(t:int) -> Array:
	var d = arena.duel
	# The test owns the inputs. Record focus-related pauses, resume through the
	# normal menu path, and keep the affected frame in the raw timing data.
	if arena.mode=="pause":
		resumes += 1
		print("RESUME pass=",run," tick=",t," focused=",arena.focused)
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var key := ""
	var press := ""
	if scene=="match" or scene=="miss":
		key = "D" if t<=16 else ("A" if t<34 else ("W" if t<=57 else ""))
		if scene=="match":
			if t in [139,155]: arena.handle(KEY_TAB)
			if t==139: before_dash = d.hero-d.boss
			press = ACTIONS.get(t,"")
		elif t==88: press = "parry"
	elif scene=="lance":
		if t<=50: key = "S"
	else:
		# Earn the ultimate with five successful parries in the lance drill.
		if t in [96,244,392,540,688]: press = "parry"
		if t==802: press = "totality"
	var held:Dictionary = arena.controls.held_keys
	held[KEY_D] = key=="D"
	held[KEY_A] = key=="A"
	held[KEY_W] = key=="W"
	held[KEY_S] = key=="S"
	if press!="": arena.controls.press(press)
	arena._physics_process(1.0/60)
	verify(arena.mode=="play" and d.ticks==t,"fixed tick "+str(t)+" mode="+arena.mode)
	if scene=="match":
		if t==104: verify(d.move=="cleave" and d.parries==1,"cleave parry")
		if t==113: verify(d.action=="counter" and d.landed==1,"counter")
		if t in [139,145,157]:
			verify((arena.hero.star.visual.body.material_overlay!=null)==(t==145),"dash overlap "+str(t))
		if t==150: verify(not d.locked and before_dash.dot(d.hero-d.boss)<0,"dash across")
		if t==155: verify(d.locked,"relock")
		if t==limit: verify(d.parries==5 and d.landed==35 and d.hp==77,"match result")
	elif scene=="miss" and t==104:
		verify(d.parries==0 and d.hp<100 and d.action=="hurt","early parry punished")
	elif scene=="lance" and t==100:
		verify(d.move=="lance" and d.hp<100 and d.state=="recover","lance contact")
	elif scene=="overlap":
		if t==801: verify(d.energy==100 and d.parries==5,"earned Q")
		if t==819: verify(d.move=="lance" and d.action=="totality" and d.age==18 and arena.fx.warning.visible,"Q over warning")
	return [key,press]

# Real time only. One initial pass, then three passes of the same 24-second tape.
# Skip the reset interval. Keep disk I/O and viewport reads out of sampled frames.
func _physics_process(_delta):
	if run<0: return false
	if arena.duel.ticks==limit or faults>0:
		print("PASS_INDEX ",run," ticks=",arena.duel.ticks," samples=",samples.size())
		if run==3 or faults>0:
			run = -1
			call_deferred("save_frames")
			return false
		run += 1
		reset()
		last = 0
	advance(arena.duel.ticks+1)
	return false

func _process(_delta):
	if run<0: return false
	var now := Time.get_ticks_usec()
	if last>0:
		samples.append([run,arena.duel.ticks,now-last,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	last = now
	return false

func save_frames():
	var file := FileAccess.open(folder+"frames.csv",FileAccess.WRITE)
	if not file:
		quit(3)
		return
	file.store_line("pass,tick,frame_us,draw_calls,primitives")
	var counts := [0,0,0,0]
	for sample in samples:
		file.store_csv_line(PackedStringArray(sample))
		counts[sample[0]] += 1
	file.close()
	verify(counts.min()>0,"four measured passes")
	finish()

func finish():
	print("END ",scene," ",mode," ",preset," resumes=",resumes," faults=",faults)
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	quit(0 if faults==0 else 1)
