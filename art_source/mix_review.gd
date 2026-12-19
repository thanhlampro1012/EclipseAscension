extends "res://art_source/furnace_review.gd"

# Run in two independent processes. Only the first creates a save.
func run(_fight:bool):
	var args := OS.get_cmdline_user_args()
	var reload := args.size()==2
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = (args[1]+"/" if reload else path)+"test.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for i in 6: await RenderingServer.frame_post_draw
	arena.handle(KEY_C)
	key(KEY_TAB)
	var s = arena.sound
	verify(arena.menu.audio_page,"audio tab")
	if not reload:
		for group in 4:
			for i in group+1: key(KEY_LEFT)
			if group<3: key(KEY_DOWN)
		verify(not s.mix.save_error,"write")
		await snap("mix")
		key(KEY_ESCAPE)
		arena.handle(KEY_F3)
		verify(not s.enabled,"F3 off")
		arena.handle(KEY_C)
		key(KEY_TAB)
	else:
		verify(not s.enabled,"F3 persisted")
		await snap("muted")
		key(KEY_ESCAPE)
		arena.handle(KEY_F3)
		arena.launch(true,SEED)
		arena.handle(KEY_ESCAPE)
		arena.handle(KEY_C)
		arena.hud.pad_hints = true
		var pad := InputEventJoypadButton.new()
		pad.button_index = JOY_BUTTON_RIGHT_SHOULDER
		pad.pressed = true
		arena.focused = true
		arena._input(pad)
		verify(arena.mode=="pause" and arena.menu.audio_page,"pad tab")
		await snap("pause")
	verify(s.mix.levels==[90,80,70,60],"four levels")
	print("MIX reload=",reload," window=",root.size," levels=",s.mix.levels," faults=",faults)
	s.silence()
	# Give the dummy audio driver a few mix buffers to retire paused streams.
	await create_timer(0.35).timeout
	arena.queue_free()
	await process_frame
	await process_frame
	quit(1 if faults else 0)

func key(code:int):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	arena.focused = true
	arena._input(event)

func snap(label:String):
	for i in 3: await RenderingServer.frame_post_draw
	shot(label)
