extends "res://art_source/furnace_review.gd"

# Replay the same three contacts on either project version. Keep render costs
# separate from the deterministic trace so differences are easy to inspect.
const SHOTS_BY_CASE := {
	"break":[4,5,8,12,17,23,34],
	"charge":[1,5,10,14,17,18,23],
	"shift":[4,5,13,25,43,54,65,74,83,96]
}

func run(_fight:bool):
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.sound = false
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	var cost := FileAccess.open(path+"draw.csv",FileAccess.WRITE)
	if not trace or not cost:
		quit(2)
		return
	trace.store_line("preset,case,tick,hero,boss,phase,state,left,hp,bhp,action,age,freeze,events,warning,camera")
	cost.store_line("preset,case,tick,draws,primitives")
	for mode in ["normal","reduced","low"]:
		preset = mode
		arena.profile.fields.reduced = mode=="reduced"
		arena.profile.fields.low = mode=="low"
		arena.settings()
		for kind in SHOTS_BY_CASE:
			arena.launch(true,SEED)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			arena.time = 0
			var d:Duel = arena.duel
			d.hero = Vector3.BACK*(2.05 if kind=="charge" else 1.5)
			d.boss = -d.hero
			if kind=="break": d.stagger = 98
			if kind=="shift": d.bhp = d.MAX_BOSS/2+1
			if kind=="charge":
				d.phase = 2
				d.energy = 100
				d.bhp = 420
			d.telegraph("lance" if kind=="charge" else "cleave")
			arena.refresh(0,true)
			for tick in range(1,SHOTS_BY_CASE[kind].back()+1):
				if arena.mode=="pause":
					resumes += 1
					arena.handle(KEY_ESCAPE)
				if tick==1: arena.controls.press("totality" if kind=="charge" else "light")
				arena._physics_process(1.0/60)
				verify(d.ticks==tick,kind+" clock")
				if kind=="charge":
					verify(arena.fx.warning.visible and arena.fx.gathering.visible==(tick<18),"windup")
				elif tick==5: verify(d.state==kind,kind+" contact")
				var events := "+".join(d.events.map(func(e): return e.id))
				trace.store_csv_line(PackedStringArray([mode,kind,tick,d.hero,d.boss,d.phase,d.state,d.left,d.hp,d.bhp,
					d.action,d.age,d.freeze,events,arena.fx.warning.visible,arena.cam.transform]))
				await RenderingServer.frame_post_draw
				if tick not in SHOTS_BY_CASE[kind]: continue
				verify(arena.mode=="play",kind+" capture interrupted")
				shot(kind+"-"+str(tick))
				cost.store_csv_line(PackedStringArray([mode,kind,tick,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
					Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)]))
	trace.close()
	cost.close()
	print("ECLIPSE resumes=",resumes," faults=",faults)
	arena.queue_free()
	await process_frame
	quit(1 if faults else 0)
