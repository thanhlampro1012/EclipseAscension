extends SceneTree
# Live renderer test. Run from the editor executable with --script tests/bench.gd
var arena
var ticks := 0
var last := 0
var elapsed := 0.0
var data := []
var folder := ""
var smoke := false
var duration := 70.0

func _initialize():
	smoke = "--smoke" in OS.get_cmdline_user_args()
	if DisplayServer.get_name()=="headless" and not smoke:
		printerr("Benchmark requires a real display. No results created.")
		quit(2)
		return
	if smoke: duration = 1.2
	call_deferred("start")

func start():
	arena = load("res://game/arena.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.launch(true,9971)
	arena.profile.fields.low = "--low" in OS.get_cmdline_user_args()
	arena.settings()
	arena.sound.enabled = false
	if not smoke:
		folder = ProjectSettings.globalize_path("user://bench-"+str(int(Time.get_unix_time_from_system()))+"/")
		if DirAccess.make_dir_recursive_absolute(folder)!=OK:
			quit(3)
			return
		print("Output ",folder)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		last = Time.get_ticks_usec()

func _physics_process(dt):
	if not arena: return false
	var d = arena.duel
	ticks += 1
	if d.outcome!="":
		arena.launch(true,9971)
		return false
	var command := ""
	if d.state=="wind" and d.left==5: command = "dash" if d.move=="ring" else "parry"
	elif d.action=="idle" and d.state!="shift" and (d.state!="wind" or d.left>30):
		if d.energy==100: command="totality"
		elif d.echoes.size(): command="echo"
		elif d.hero.distance_to(d.boss)<2.65: command="light"
	d.step(d.toward(),command)
	for e in d.events: arena.fx.burst(e,d)
	arena.time += dt
	arena.refresh(dt)
	return false

func _process(dt):
	if not arena: return false
	elapsed += dt
	if not smoke:
		var now := Time.get_ticks_usec()
		if elapsed>=10:
			data.append([ticks,(now-last)/1000.0,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),Performance.get_monitor(Performance.MEMORY_STATIC)])
		last = now
	if elapsed>=duration:
		if smoke:
			print("Bench harness smoke only. No samples exported.")
			quit(0)
			return false
		var f := FileAccess.open(folder+"frames.csv",FileAccess.WRITE)
		if not f or data.size()<2:
			quit(4)
			return false
		f.store_line("tick,frame_ms,draw_calls,primitives,video_bytes,engine_static_bytes")
		var samples := []
		for row in data:
			f.store_csv_line(PackedStringArray(row))
			samples.append(row[1])
		f.close()
		samples.sort()
		var result := {"p50_ms":samples[int(samples.size()*0.5)],"p95_ms":samples[int(samples.size()*0.95)],"p99_ms":samples[int(samples.size()*0.99)],"max_ms":samples.back(),"frames":samples.size(),"gpu":RenderingServer.get_video_adapter_name(),"os":OS.get_name(),"cpu":OS.get_processor_name(),"size":str(root.size),"low":arena.profile.fields.low,"godot":Engine.get_version_info().string}
		var out := FileAccess.open(folder+"results.json",FileAccess.WRITE)
		if not out:
			quit(5)
			return false
		out.store_string(JSON.stringify(result,"  "))
		out.close()
		print(result)
		quit(0)
	return false
