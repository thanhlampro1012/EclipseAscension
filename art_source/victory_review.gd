extends "res://art_source/furnace_review.gd"

# Start each preset with a new save. Only the final Q is staged.
var frame := 0

func run(_fight:bool):
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("frame,preset,arena,mode,tick,phase,hero,boss,action,hp,bhp,freeze,progress,award,camera")
	var args := OS.get_cmdline_user_args()
	if args.size() in [3,4] and args[1]=="reload":
		await reload_awards(args[2],args[3] if args.size()==4 else "Nu-Hoang")
		trace.close()
		print("RELOAD frames=",frame," resumes=",resumes," faults=",faults)
		quit(1 if faults else 0)
		return
	for quality in ["normal","reduced","low"]:
		preset = quality
		await open_profile()
		for key in [KEY_1,KEY_2,KEY_3]:
			arena.handle(key)
			await finish()
		await close_profile()
		await open_profile()
		verify(arena.profile.cleared()==3 and arena.reward=="","reload")
		await draw_frames("reload",4)
		await close_profile()
	trace.close()
	print("VICTORY frames=",frame," resumes=",resumes," faults=",faults)
	quit(1 if faults else 0)

# The three full movies use separate saves. Work on copies so a faster
# second win cannot overwrite the recorded time or the original award.
func reload_awards(review:String,empress:String):
	for i in 3:
		preset = ["Ky-Si","Rong-Lua",empress][i]
		var config := ConfigFile.new()
		if config.load(review+"/"+preset+"/isolated.cfg")!=OK or config.save(path+preset+".cfg")!=OK:
			verify(false,"missing replay save "+preset)
			return
		await open_profile()
		await draw_frames("start",2)
		verify(arena.profile.cleared()==i+1 and arena.reward=="" and arena.stage.daylight==1.0,preset+" reload progress")
		if i<2:
			arena.handle(KEY_2 if i==0 else KEY_3)
			await draw_frames("next",2)
			verify(arena.hud.next_step().begins_with("ENTER") and arena.stage.daylight==0.0,preset+" next encounter")
		arena.handle([KEY_1,KEY_2,KEY_3][i])
		arena.handle(KEY_ENTER)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		arena.duel.bhp = 1
		arena.duel.energy = 100
		arena.handle(KEY_Q)
		await draw_frames("repeat",75)
		verify(arena.mode=="result" and arena.duel.outcome=="won" and arena.reward=="" and arena.profile.cleared()==i+1,preset+" no duplicate grant")
		arena.handle(KEY_R)
		await draw_frames("retry",2)
		verify(arena.mode=="play" and arena.stage.daylight==0.0 and arena.victory==0.0 and arena.sound.fade==0.0,preset+" rematch reset")
		await close_profile()

func open_profile():
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+preset+".cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.hud.pad_hints = preset=="reduced"
	arena.profile.fields.low = preset=="low"
	arena.profile.fields.reduced = preset=="reduced"
	arena.profile.fields.sound = preset!="low"
	arena.settings()
	await draw_frames("",5)

func close_profile():
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	await create_timer(0.12).timeout

func draw_frames(label:String,count:int):
	for i in count: await render()
	if label!="": shot(label)

func render():
	if arena.mode=="pause":
		resumes += 1
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	arena._physics_process(1.0/60)
	var d:Duel = arena.duel
	frame += 1
	trace.store_csv_line(PackedStringArray([frame,preset,d.encounter.id,arena.mode,d.ticks,d.phase,
		d.hero,d.boss,d.action,d.hp,d.bhp,d.freeze,arena.profile.cleared(),arena.reward,arena.cam.transform]))
	await RenderingServer.frame_post_draw

func finish():
	var level:int = arena.profile.cleared()
	arena.launch(false,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	var tag:String = d.encounter.id+"-"
	d.phase = 2
	d.bhp = 1
	d.energy = 100
	d.hero = Vector3(0,0,2.2)
	d.boss = -d.hero
	d.telegraph("prism" if d.mirrors else ("breath" if d.furnace else "lance"))
	arena.refresh(0,true)
	arena.handle(KEY_Q)
	for t in range(1,73):
		await render()
		if t in [17,18,24,34,47,60,67]: shot(tag+str(t))
		if t==18: verify(d.outcome=="won" and arena.mode=="ending",tag+"lethal Q")
	verify(arena.mode=="result" and d.ticks==18 and arena.profile.cleared()==level+1,tag+"result")
	print("AWARD ",preset," ",tag," ",arena.reward)
	await draw_frames(tag+"result",25)
	arena.handle(KEY_M)
	await draw_frames(tag+"lobby",35)
	verify(arena.mode=="title" and arena.duel.encounter==d.encounter,tag+"lobby")
	arena.launch(false,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await draw_frames(tag+"retry",5)
	verify(arena.mode=="play" and arena.reward=="",tag+"replay")
	arena.handle(KEY_ESCAPE)
	arena.handle(KEY_M)
	await draw_frames("",3)
