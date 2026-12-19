extends "res://tests/mvp_reference.gd"
# Compare the same frames of the match on two project roots, with the same renderer.
# Fixed-step capture measures draw and memory counters only.
func start():
	if mode!="movie" or DisplayServer.get_name()=="headless":
		quit(2)
		return
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.profile.fields.low = preset=="low"
	arena.profile.fields.reduced = preset=="reduced"
	arena.settings()
	reset()
	print("DISPLAY ",root.size," ",RenderingServer.get_video_adapter_name()," ",preset)
	for t in 1178:
		if t>0: advance(t)
		if t not in [0,16,57,104,145,691,750,1177]: continue
		for i in 4: await RenderingServer.frame_post_draw
		print("COST ",t," ",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			" ",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			" ",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)))
	finish()
