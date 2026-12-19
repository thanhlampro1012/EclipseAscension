extends SceneTree
# Captures all 8 T15 reference comparison scenes (-1 / 0 / +1 ticks where applicable)
# plus Phase 6 Anime HUD showcase states across Normal, F1 Reduced, and Low presets
# using the unmodified gameplay camera and live HUD.
const Duel = preload("res://game/core/duel.gd")

var arena
var folder:String
var ledger:FileAccess
var faults := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	folder = args[0]+"/"
	call_deferred("run")

func run():
	ledger = FileAccess.open(folder+"metrics.csv",FileAccess.WRITE)
	if not ledger:
		quit(2)
		return
	ledger.store_line("scene,preset,offset,draws,primitives,gpu_ms,tick")
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.sound = false
	arena.profile.fields.normal = 4266
	arena.profile.record("dragon",false,4462)
	arena.profile.record("empress",false,5507)
	for preset in ["normal","reduced","low"]:
		arena.profile.fields.low = preset=="low"
		arena.profile.fields.reduced = preset=="reduced"
		arena.settings()
		await shot_hud_lobby(preset)
		await shot_hud_seals(preset)
		await shot_hud_picker(preset)
		await shot_tech_moon_aegis(preset)
		await shot_tech_star_pillar(preset)
		await shot_tech_blink_flurry(preset)
		await shot_t15_1_fracture(preset)
		await shot_t15_2_clash(preset)
		await shot_t15_3a_slash(preset)
		await shot_t15_3b_frost(preset)
		await shot_t15_3c_breath(preset)
		await shot_t15_4_scale(preset)
		await shot_t15_5_poster(preset)
		await shot_t15_6_swoop(preset)
	ledger.close()
	arena.sound.silence()
	print("PHASE6_T15_CAPTURE size=",root.size," faults=",faults)
	arena.queue_free()
	arena = null
	await process_frame
	quit(1 if faults else 0)

func ensure_play():
	if arena.mode=="pause": arena.change("play")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func snap(tag:String,preset:String,offset_lbl:="0",allow_title:=false):
	for attempt in 3:
		if not allow_title: ensure_play()
		arena.hud.queue_redraw()
		for i in 8: await RenderingServer.frame_post_draw
		if allow_title or arena.mode=="play":
			var rid := root.get_viewport_rid()
			var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			var prims := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			var gpu := RenderingServer.viewport_get_measured_render_time_gpu(rid)
			var fn := "%s-%s_%s.png" % [preset,tag,offset_lbl]
			if root.get_texture().get_image().save_png(folder+fn)!=OK:
				faults += 1
			ledger.store_csv_line(PackedStringArray([tag,preset,offset_lbl,str(draws),str(prims),"%.4f"%gpu,str(arena.duel.ticks)]))
			return
	faults += 1

func shot_hud_lobby(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.reward = arena.profile.REWARDS[1]
	arena.change("title")
	arena.refresh(0,true)
	await snap("hud_lobby",preset,"0",true)
	arena.reward = ""

func shot_hud_seals(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [1,1,4,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 410
	d.hp = 86
	d.energy = 100
	d.stagger = 62
	d.echoes.assign(["fall","breath","ring"])
	d.hero = Vector3(0,0,2.2)
	d.boss = Vector3(0,0,-1.8)
	d.begin("recover",60)
	arena.hud.note = "Dư Ảnh · Vỡ vành nhật  •  Vỡ giáp"
	arena.hud.timer = 0.72
	arena.refresh(0,true)
	arena._physics_process(1.0/60.0)
	await snap("hud_seals",preset,"0")
	arena.profile.kits[0] = [0,0,0,0,0]

func shot_hud_picker(preset:String):
	# Live on-screen 8-Skill League-of-Legends square picker grid + active cooldown sweep on slot 1 & 3.
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.deck = [1,2,3,4]
	arena.time = 0.0
	arena.launch(true,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.energy = 64
	d.tech.cd = [210,0,340,0]
	d.echoes.assign(["lance","ring"])
	arena.hud.skill_bar.open = true
	arena.hud.skill_bar.slot_cursor = 1
	arena.hud.skill_bar.skill_cursor = 5
	arena.refresh(0,true)
	await snap("hud_picker",preset,"0")
	arena.hud.skill_bar.open = false

func shot_tech_moon_aegis(preset:String):
	# Skill 4 Nhật Giáp orbiting 3D crystal shields + Skill 1 Nguyệt Trảm 3D flying crescent moon wave.
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.deck = [1,2,3,4]
	arena.time = 0.0
	arena.launch(true,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.hero = Vector3(0,0,4.2)
	d.boss = Vector3(0,0,-2.0)
	d.begin("recover",120)
	arena.refresh(0,true)
	d.step(Vector3.ZERO,"tech4")
	for i in 18: arena._physics_process(1.0/60.0)
	d.step(Vector3.ZERO,"tech1")
	for i in 11: arena._physics_process(1.0/60.0)
	await snap("tech_moon_aegis",preset,"0")

func shot_tech_star_pillar(preset:String):
	# Skill 3 Thiên Ấn towering 3D celestial astrolabe pillar & starburst impact on Boss.
	arena.select_encounter(Duel.EMPRESS)
	arena.profile.deck = [1,2,3,4]
	arena.time = 0.0
	arena.launch(true,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.hero = Vector3(0,0,3.2)
	d.boss = Vector3(0,0,-1.8)
	d.begin("recover",120)
	arena.refresh(0,true)
	d.step(Vector3.ZERO,"tech3")
	for i in 11: arena._physics_process(1.0/60.0)
	await snap("tech_star_pillar",preset,"0")

func shot_tech_blink_flurry(preset:String):
	# Skill 2 Ảnh Kích phantom flash-step twin scissor rift with Dual Blades.
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [1,0,0,0,0]
	arena.profile.deck = [5,2,7,8]
	arena.time = 0.0
	arena.launch(true,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.hero = Vector3(0,0,3.4)
	d.boss = Vector3(0,0,-1.2)
	d.begin("recover",120)
	arena.refresh(0,true)
	d.step(Vector3.ZERO,"tech2")
	for i in 8: arena._physics_process(1.0/60.0)
	await snap("tech_blink_scissor",preset,"0")
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.profile.deck = [1,2,3,4]

func shot_t15_1_fracture(preset:String):
	# Ảnh 1: Dragon landing (Chấn địa) 3D fractured obsidian crater & magma bounce glow (-1, 0, +1 around contact).
	arena.select_encounter(Duel.DRAGON)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 460
	d.hero = Vector3(0,0,4.1)
	d.boss = Vector3(0,0,0.4)
	d.telegraph("landing")
	arena.refresh(0,true)
	var contact_t:int = d.left
	for t in range(1,contact_t+6):
		ensure_play()
		if t==contact_t-16: arena.controls.press("jump")
		arena._physics_process(1.0/60.0)
		if t==contact_t-1: await snap("t15_1_fracture",preset,"m1")
		elif t==contact_t: await snap("t15_1_fracture",preset,"0")
		elif t==contact_t+4: await snap("t15_1_fracture",preset,"p1")

func shot_t15_2_clash(preset:String):
	# Ảnh 2: Close-quarters cleave parry clash, crossed blades & 32 deg shoulder brace (-1, 0, +1).
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.hero = Vector3.BACK*1.38
	d.boss = -d.hero
	d.telegraph("cleave")
	arena.refresh(0,true)
	var contact_t:int = d.left
	for t in range(1,contact_t+2):
		ensure_play()
		if t==contact_t-4: arena.controls.press("parry")
		arena._physics_process(1.0/60.0)
		if t==contact_t-1: await snap("t15_2_clash",preset,"m1")
		elif t==contact_t: await snap("t15_2_clash",preset,"0")
		elif t==contact_t+1: await snap("t15_2_clash",preset,"p1")

func shot_t15_3a_slash(preset:String):
	# Ảnh 3a: Ink-Core + Neon Rim wide weapon slash arc (-1, 0, +1 around peak swing).
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [1,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.hero = Vector3(0,0,1.15)
	d.boss = Vector3(0,0,-1.15)
	d.energy = 80
	d.begin("recover",90)
	arena.refresh(0,true)
	for t in range(1,15):
		ensure_play()
		if t==1: arena.handle(KEY_K)
		arena._physics_process(1.0/60.0)
		if t==12: await snap("t15_3a_slash",preset,"m1")
		elif t==13: await snap("t15_3a_slash",preset,"0")
		elif t==14: await snap("t15_3a_slash",preset,"p1")
	arena.profile.kits[0] = [0,0,0,0,0]

func shot_t15_3b_frost(preset:String):
	# Ảnh 3b: Empress frost 3D faceted ice crystal spires growing (-1) & 24-spike radial detonation (0, +1).
	arena.select_encounter(Duel.EMPRESS)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.boss = Vector3(-1.5,0,-2.0)
	d.hero = Vector3(0.4,0,3.8)
	d.telegraph("frost")
	arena.refresh(0,true)
	var det_t:int = d.left
	for t in range(1,det_t+3):
		ensure_play()
		if t==det_t-14: arena.controls.held_keys[KEY_D] = true
		if t==det_t-2: arena.controls.held_keys[KEY_D] = false
		arena._physics_process(1.0/60.0)
		if t==det_t-1: await snap("t15_3b_frost",preset,"m1")
		elif t==det_t: await snap("t15_3b_frost",preset,"0")
		elif t==det_t+1: await snap("t15_3b_frost",preset,"p1")

func shot_t15_3c_breath(preset:String):
	# Ảnh 3c: Dragon Phase II breath 4-layer 3D dragonfire & volcanic smoke mantle (-1, 0, +1).
	arena.select_encounter(Duel.DRAGON)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 495
	d.hero = Vector3.BACK*5.6
	d.boss = Vector3.ZERO
	d.telegraph("breath")
	arena.refresh(0,true)
	var contact_t:int = d.left
	for t in range(1,contact_t+2):
		ensure_play()
		if t==contact_t-4: arena.controls.press("parry")
		arena._physics_process(1.0/60.0)
		if t==contact_t-1: await snap("t15_3c_breath",preset,"m1")
		elif t==contact_t: await snap("t15_3c_breath",preset,"0")
		elif t==contact_t+1: await snap("t15_3c_breath",preset,"p1")

func shot_t15_4_scale(preset:String):
	# Ảnh 4: Đài Tàn Nhật first controllable frame (4 depth layers, broken arches framing colossal shattered eclipse).
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	ensure_play()
	arena._physics_process(1.0/60.0)
	await snap("t15_4_scale",preset,"0")

func shot_t15_5_poster(preset:String):
	# Ảnh 5: Ultimate Q Poster Frame (tick 17 = -1, tick 18 spatial rift cut = 0, tick 19 = +1).
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 420
	d.energy = 100
	d.hero = Vector3(0,0,1.55)
	d.boss = Vector3(0,0,-1.45)
	d.begin("recover",90)
	arena.refresh(0,true)
	arena.handle(KEY_Q)
	for t in range(1,20):
		ensure_play()
		arena._physics_process(1.0/60.0)
		if t==17: await snap("t15_5_poster",preset,"m1")
		elif t==18: await snap("t15_5_poster",preset,"0")
		elif t==19: await snap("t15_5_poster",preset,"p1")

func shot_t15_6_swoop(preset:String):
	# Ảnh 6: Overwhelming Dragon Phase II swoop rush with clear directional escape & peripheral speedlines (-1, 0, +1).
	arena.select_encounter(Duel.DRAGON)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 460
	d.hero = Vector3.BACK*5.2
	d.boss = -d.hero
	d.telegraph("swoop")
	arena.refresh(0,true)
	var contact_t:int = d.left
	for t in range(1,contact_t+2):
		ensure_play()
		if t==contact_t-3:
			arena.controls.held_keys[KEY_D] = true
			arena.controls.press("dash")
		if t==contact_t: arena.controls.held_keys[KEY_D] = false
		arena._physics_process(1.0/60.0)
		if t==contact_t-1: await snap("t15_6_swoop",preset,"m1")
		elif t==contact_t: await snap("t15_6_swoop",preset,"0")
		elif t==contact_t+1: await snap("t15_6_swoop",preset,"p1")
