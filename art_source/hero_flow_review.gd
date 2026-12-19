extends "res://art_source/furnace_review.gd"

# Controlled training take. Keep the Knight standing within reach so the
# replay includes impact, hit stop and buffered links on the normal input path.
const INPUTS := {5:"light",21:"light",39:"light",80:"heavy",130:"echo",169:"totality",
	236:"jump",244:"light",258:"light",274:"heavy"}

func run(_fight:bool):
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("weapon,tick,press,action,age,freeze,events,position,bhp,camera")
	var slow := OS.get_cmdline_user_args().has("slow")
	for dual in [false,true]:
		preset = "dual" if dual else "single"
		arena.time = 0
		arena.launch(true,SEED)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var d:Duel = arena.duel
		d.weapon = Duel.WeaponSpec.DUAL if dual else Duel.WeaponSpec.SINGLE
		arena.hero.equip_twins(dual)
		d.hero = Vector3.BACK*1.7
		d.boss = Vector3.ZERO
		d.energy = 100
		d.echoes.append("cleave")
		d.begin("approach",400)
		arena.refresh(0,true)
		for tick in range(1,319):
			await advance(INPUTS.get(tick,""))
			if not slow and d.action in ["totality","echo","heavy","light2","plunge"] and d.freeze==0:
				var diff:int = d.age-d.attack_data(d.action)[0]
				if diff in [-4,-2,-1,0,1,3,6,9] and arena.mode=="play": shot(d.action+str(diff))
			if slow:
				for i in 3: await RenderingServer.frame_post_draw
	trace.close()
	print("FLOW resumes=",resumes," faults=",faults)
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	await create_timer(0.4).timeout
	quit(1 if faults else 0)

func log_tick(d:Duel,t:int,press:String):
	trace.store_csv_line(PackedStringArray([preset,t,press,d.action,d.age,d.freeze,
		"+".join(d.events.map(func(e):return e.id)),d.hero,d.bhp,arena.cam.transform]))
