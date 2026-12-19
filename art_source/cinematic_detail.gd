extends "res://art_source/furnace_review.gd"

# Inspection angles only. Do not use these for gameplay composition or timing.
func run(_fight:bool):
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.normal = 4266
	arena.profile.record("dragon",false,4462)
	arena.hud.hide()
	arena.stage.air.glow_enabled = false
	for spec in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
		preset = spec.id
		arena.select_encounter(spec)
		arena.time = 0
		arena.launch(true,SEED)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var d:Duel = arena.duel
		d.hero = Vector3.FORWARD
		d.boss = Vector3.FORWARD*7.0
		d.telegraph({"knight":"cleave","dragon":"landing","empress":"prism"}[spec.id])
		for i in 22: d.step()
		arena.refresh(0,true)
		verify(d.state=="wind" and not arena.stage.air.glow_enabled,"inspection pose")
		var head:Vector3 = arena.hero.star.joints.head.global_position
		await inspect("face",head,Vector3.FORWARD*2,25)
		await inspect("grip",arena.hero.star.joints.grip_R.global_position,Vector3(0.8,0.1,-0.6).normalized()*2,26)
		for gap in [5,12]:
			await inspect("back"+str(gap),d.hero+Vector3.UP*1.12,Vector3(0.12,0.18,1).normalized()*gap,43)
		if spec==Duel.EMPRESS:
			await inspect("wrist",arena.empress.head.global_position-Vector3.UP*0.4,arena.empress.basis*Vector3(1.2,0,-2.2),44)
		if spec==Duel.DRAGON:
			for i in 2:
				for tick in 120:
					if d.state=="recover" and d.duration-d.left==6+7*i: break
					d.step()
				verify(d.state=="recover" and d.duration-d.left==6+7*i,"landing recovery")
				arena.refresh(0,true)
				await inspect("tail"+str(i),d.boss+Vector3.UP*1.4,Vector3(6,1.6,-2),50)
	print("DETAIL ",root.size," faults=",faults)
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	quit(1 if faults else 0)

func inspect(label:String,target:Vector3,offset:Vector3,fov:float):
	arena.cam.fov = fov
	arena.cam.position = target+offset
	arena.cam.look_at(target)
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	verify(frame.get_size()==Vector2i(1920,1080),"1080p")
	verify(frame.save_png(path+preset+"-"+label+".png")==OK,label)
