extends Node
# Opt-in Windows release measurement. Never read or write the player's profile.
const Duel = preload("res://game/core/duel.gd")
const SEED := 2088
const WINS := {"knight":4266,"dragon":4462,"empress":5507}
const ACTIONS := {
	100:"parry",111:"light",139:"dash",177:"echo",210:"light",229:"light",
	281:"parry",306:"light",331:"echo",364:"light",383:"light",404:"light",
	445:"parry",470:"light",495:"echo",528:"light",547:"light",568:"light",
	601:"light",620:"light",641:"light",670:"jump",692:"light",717:"light",
	733:"totality",790:"echo",823:"heavy",867:"heavy",911:"heavy",955:"heavy",
	995:"parry",1020:"light",1045:"echo",1078:"heavy",1122:"heavy",1156:"jump",
	1196:"heavy",1240:"heavy",1284:"heavy",1326:"parry",1351:"light",1376:"echo",1409:"heavy"
}

static func command(d:Duel) -> String:
	if d.freeze>0 or d.state=="shift": return ""
	if d.state=="wind":
		var wave:bool = d.moves[d.move].kind=="circle"
		if wave and d.left==23: return "jump"
		if not wave and d.left==4: return "parry"
		if d.left<44: return ""
	if d.action!="idle": return ""
	if not d.echoes.is_empty(): return "echo"
	if d.energy>=100: return "totality"
	if d.counter>0: return "light"
	return "heavy" if d.ground(d.hero).distance_to(d.boss)<3.1 else ""

var arena
var folder:String
var frames:FileAccess
var mode:String
var low:bool
var segment := "start"
var lap := 0
var last := 0
var started := 0
var ready_at := 0
var update_us := 0
var events := ""
var resumes := 0
var turning := 0
var next := false

func prepare(host) -> bool:
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or args[0]!="--release-bench" or args[1] not in ["match","tour","soak"] or args[2] not in ["normal","low"] or DisplayServer.get_name()=="headless":
		printerr("Expected display and -- --release-bench match|tour|soak normal|low")
		return false
	mode = args[1]
	low = args[2]=="low"
	folder = "user://release-%d-%d/" % [int(Time.get_unix_time_from_system()),OS.get_process_id()]
	if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK: return false
	frames = FileAccess.open(folder+"frames.csv",FileAccess.WRITE)
	if not frames: return false
	frames.store_line("us,pass,scene,tick,frame_us,update_us,focus,resumes,draws,primitives,video_bytes,objects,nodes,orphans,resources,texture_bytes,voices,move,state,action,events,radius")
	arena = host
	arena.profile.path = folder+"isolated.cfg"
	set_physics_process(false)
	call_deferred("start")
	return true

func start():
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.low = low
	arena.profile.fields.sound = true
	arena.settings()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var root := get_tree().root
	print("BENCH ",mode," low=",low," window=",DisplayServer.window_get_size()," viewport=",root.size,
		" scale=",root.scaling_3d_scale," vsync=",DisplayServer.window_get_vsync_mode(),
		" audio=",AudioServer.get_mix_rate()," gpu=",RenderingServer.get_video_adapter_name(),
		" release=",OS.has_feature("release")," directory=",folder)
	RenderingServer.frame_post_draw.connect(sample)
	started = Time.get_ticks_usec()
	set_physics_process(true)

func finish(ok:bool):
	set_physics_process(false)
	RenderingServer.frame_post_draw.disconnect(sample)
	frames.close()
	print("BENCH_END ok=",ok," pass=",lap," scene=",segment," tick=",arena.duel.ticks," resumes=",resumes)
	arena.sound.silence()
	get_tree().quit(0 if ok else 3)

func begin(scene:String):
	segment = scene
	started = Time.get_ticks_usec()
	ready_at = 0
	last = 0
	next = false
	if scene in ["before","after"]:
		arena.handle(KEY_ESCAPE)
		arena.handle(KEY_M)
		return
	if scene=="retry":
		arena.handle(KEY_R)
	else:
		if arena.mode!="title":
			if arena.mode=="play": arena.handle(KEY_ESCAPE)
			arena.handle(KEY_M)
		var spec = {"dragon":Duel.DRAGON,"empress":Duel.EMPRESS}.get(scene,Duel.KNIGHT)
		if arena.duel.encounter!=spec: arena.select_encounter(spec)
		arena.launch(false,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if arena.mode!="play" or arena.duel.ticks!=0: finish(false)

func advance():
	var d = arena.duel
	frames.flush()
	print("DONE ",segment," ",lap," tick=",d.ticks," t=",Time.get_ticks_usec())
	if segment=="start":
		begin({"match":"match","tour":"knight","soak":"warmup"}[mode])
	elif segment=="match":
		if d.parries!=5 or d.landed!=35 or d.hp!=77: finish(false)
		else: begin("edge")
	elif segment=="edge":
		if turning!=120: finish(false)
		elif lap==3: finish(true)
		else:
			lap += 1
			turning = 0
			begin("match")
	elif mode=="tour":
		if d.outcome!="won" or d.ticks!=WINS[segment] or arena.save_error: finish(false)
		elif segment=="knight": begin("dragon")
		elif segment=="dragon": begin("empress")
		elif lap==3: finish(true)
		else:
			lap += 1
			begin("knight")
	elif segment=="warmup": begin("before")
	elif segment=="before": begin("launch")
	elif segment=="after": finish(arena.mode=="title" and lap==30)
	elif lap==30: begin("after")
	else:
		lap += 1
		begin("retry")

func _physics_process(dt):
	if next:
		advance()
		return
	var d = arena.duel
	if arena.mode=="pause":
		resumes += 1
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if arena.mode=="play":
		var t:int = d.ticks+1
		var held:Dictionary = arena.controls.held_keys
		if segment=="match":
			held[KEY_D] = t<=16
			held[KEY_A] = t>16 and t<34
			held[KEY_W] = t>=34 and t<=57
			if t in [139,155]: arena.handle(KEY_TAB)
			arena.controls.press(ACTIONS.get(t,""))
		elif segment=="edge":
			held[KEY_S] = t<=100
			if t==101: arena.handle(KEY_TAB)
			if t>100:
				arena.cam.rotate_view(Vector2(TAU/120.0,0))
				if not d.locked and d.hero.length()>=10.0: turning += 1
		else:
			held[KEY_W] = d.ground(d.hero).distance_to(d.boss)>1.75
			arena.controls.press(command(d))
	var playing:bool = arena.mode=="play"
	var start_us := Time.get_ticks_usec()
	arena._physics_process(dt)
	update_us += Time.get_ticks_usec()-start_us
	if playing:
		for e in d.events: events += e.id+" "
	if segment=="match": next = d.ticks==1440
	elif segment=="edge": next = d.ticks==220
	elif segment in WINS: next = arena.mode=="result"
	elif segment in ["warmup","launch","retry"]: next = d.ticks==180
	if (arena.mode=="result" and not next) or d.ticks>5600: finish(false)

func sample():
	var now := Time.get_ticks_usec()
	var d = arena.duel
	if segment=="start" and last==0: print("TITLE_US ",now)
	if segment in ["start","before","after"]:
		next = now-started >= (2000000 if segment=="start" else 60000000)
	elif not ready_at and d.ticks>0:
		ready_at = now
		print("CONTROL ",segment," ",lap," us=",ready_at-started)
	if last:
		var voices := 0
		for voice in arena.sound.voices:
			if voice.playing: voices += 1
		frames.store_csv_line(PackedStringArray([now,lap,segment,d.ticks,now-last,update_us,
			int(DisplayServer.window_is_focused()),resumes,
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
			Performance.get_monitor(Performance.OBJECT_COUNT),Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
			Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),voices,d.move,d.state,d.action,events.strip_edges(),d.hero.length()]))
		if frames.get_error()!=OK: finish(false)
	last = now
	update_us = 0
	events = ""
