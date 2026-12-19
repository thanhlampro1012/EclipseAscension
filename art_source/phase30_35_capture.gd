extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")

var out_dir := ""

func _initialize():
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://phase30_35"
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("run")

func wait_frames(n:int):
	for i in n:
		await process_frame

func snap(arena,path:String,keep_mode:=""):
	await wait_frames(4)
	if keep_mode!="" and arena.mode!=keep_mode:
		arena.mode = keep_mode
		arena.hud.queue_redraw()
	RenderingServer.force_draw(true,0.016)
	await wait_frames(2)
	if keep_mode!="" and arena.mode!=keep_mode:
		arena.mode = keep_mode
		arena.hud.queue_redraw()
		RenderingServer.force_draw(true,0.016)
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(path))

func setup_arena():
	var arena = load("res://game/arena.tscn").instantiate()
	var tmp_cfg := out_dir.path_join("p30_profile.cfg")
	arena.profile.path = tmp_cfg
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.live_wide_default = true
	return arena

func step_arena(arena,ticks:int,move:=Vector3.ZERO,press:=""):
	for i in ticks:
		var p := press if i==0 else ""
		arena.controls.clear(true)
		if p!="": arena.controls.press(p)
		arena.duel.step(move,p,false)
		for e in arena.duel.events:
			arena.fx.burst(e,arena.duel)
			if e.id=="hit" and e.text!="":
				var raw_dmg := int(e.text)
				var disp_val:int = raw_dmg*118+((int(arena.duel.ticks)*13)%29)
				arena.hud.push_floater(arena.duel.boss,str(disp_val)+"!",arena.hud.GOLD,true)
			elif e.id=="totality":
				var h_u:int = arena.duel.hero_id
				arena.hud.trigger_dialogue(HeroSpec.NAMES[h_u].to_upper(),HeroSpec.ULT_TITLES[h_u],BattleLines.HERO_ULT_LINES[h_u],false,2.5)
			elif arena.duel.TechniqueSpec.is_tech_action(arena.duel.action) and arena.duel.age<=1 and e.id not in ["hit","hint","hurt","boss_step"]:
				var sk_i:int = clampi(arena.duel.tech.active_id,1,arena.duel.TechniqueSpec.COUNT)
				arena.hud.trigger_dialogue(HeroSpec.NAMES[arena.duel.hero_id].to_upper(),arena.duel.TechniqueSpec.NAMES[sk_i],BattleLines.TECH_LINES.get(sk_i,""),false,2.2)
		arena.time += 1.0/60.0
		arena.refresh(1.0/60.0,i==0)

func run():
	root.size = Vector2i(1280,720)
	var arena = setup_arena()

	# 1. Brand-New Sculpted Blender 3D Anime Heroine Showcase Portrait (Băng Nguyệt front-3/4 cinematic hero frame!)
	arena.profile.hero_id = HeroSpec.FROSTMOON
	arena.profile.weapon_choice = WeaponSpec.SINGLE
	arena.select_encounter(Duel.KNIGHT)
	arena.hud.visible = false
	arena.knight.visible = false
	arena.duel.hero = Vector3.ZERO
	arena.duel.facing = Vector3.BACK
	arena.hero.pose(arena.duel,0.6)
	arena.cam.global_position = Vector3(0.52,1.38,2.15)
	arena.cam.look_at(Vector3(0.0,1.18,0.0),Vector3.UP)
	arena.cam.fov = 44.0
	await snap(arena,"m1_blender_anime_heroine_closeup.png","title")
	arena.hud.visible = true

	# 2. Boss 13: THIÊN LONG BÃO TỐ (Colossal 14m Airborne Flying Dragon!) vs Soaring 6-Winged Anime Heroine!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.SERAPH
	arena.profile.weapon_choice = WeaponSpec.SPEAR
	arena.profile.deck = [17,18,19,20]
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.launch(true,8101)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.4,1.95,5.8)
	arena.duel.boss = Vector3(0.4,0,-2.6)
	arena.duel.flight_max = 220
	arena.duel.flight_ticks = 192
	arena.duel.combo_hits = 26
	arena.duel.combo_timer = 255
	arena.duel.begin("recover",80)
	step_arena(arena,12,Vector3.ZERO,"tech4")
	arena.hud.trigger_dialogue("THIÊN LONG BÃO TỐ","UY ÁP RỒNG BAY",BattleLines.BOSS_INTRO_LINES["sky_wyvern"][1],true,2.4)
	arena.hud.queue_redraw()
	await snap(arena,"m2_flying_sky_wyvern_14m_aerial.png","play")

	# 3. Boss 14: HẮC NHỆN VỰC THẲM (Colossal 8-Legged Abyssal Spider!) rearing front claws vs Huyết Kiếm Hư Không Trảm!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.RONIN
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.profile.deck = [18,19,20,17]
	arena.select_encounter(Duel.ARACHNID)
	arena.launch(true,8102)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.2,0,4.2)
	arena.duel.boss = Vector3(0.3,0,-1.4)
	arena.duel.combo_hits = 21
	arena.duel.combo_timer = 248
	arena.duel.move = "cleave"
	arena.duel.begin("wind",28)
	arena.duel.left = 10
	step_arena(arena,10,Vector3.ZERO,"tech1")
	arena.hud.trigger_dialogue("HẮC NHỆN VỰC THẲM","BÁT TRẢO CUỒNG ĐỘC",BattleLines.BOSS_INTRO_LINES["arachnid"][1],true,2.4)
	arena.hud.queue_redraw()
	await snap(arena,"m3_abyssal_arachnid_8legs_duel.png","play")

	# 4. Boss 15: HƯ KHÔNG ĐA NHÃN QUÁI (Towering 8-Tentacle 3-Ring Cosmic Eye Horror!) under Split-Planet!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.MONARCH
	arena.profile.weapon_choice = WeaponSpec.SCYTHE
	arena.profile.deck = [17,18,19,20]
	arena.select_encounter(Duel.ELDRITCH)
	arena.launch(true,8103)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.4,0,4.8)
	arena.duel.boss = Vector3(0.4,0,-2.0)
	arena.duel.combo_hits = 18
	arena.duel.combo_timer = 242
	arena.duel.begin("recover",80)
	step_arena(arena,11,Vector3.ZERO,"tech3")
	arena.hud.trigger_dialogue("HƯ KHÔNG ĐA NHÃN QUÁI","VẠN NHÃN KHAI MỞ",BattleLines.BOSS_SHIFT_LINES["eldritch"],true,2.4)
	arena.hud.queue_redraw()
	await snap(arena,"m4_eldritch_eye_tentacles_horror.png","play")

	# 5. Băng Nguyệt (Blender AnimeHeroine.glb) Exclusive Q Ultimate: Vĩnh Đông Liên Hoa vs Flying Sky-Dragon!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.FROSTMOON
	arena.profile.weapon_choice = WeaponSpec.CHAKRAM
	arena.profile.deck = [13,17,18,20]
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.launch(true,8104)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.1,0,4.4)
	arena.duel.boss = Vector3(0.3,0,-2.1)
	arena.duel.combo_hits = 31
	arena.duel.combo_timer = 260
	arena.duel.energy = 100
	arena.duel.begin("recover",85)
	step_arena(arena,19,Vector3.ZERO,"totality")
	await snap(arena,"m5_heroine_ice_lotus_ult_dragon.png","play")

	# 6. Upgraded 2-Row 15-Boss Interactive Lobby (Featuring 14m Flying Dragon + New Blender AnimeHeroine!)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.FROSTMOON
	arena.profile.weapon_choice = WeaponSpec.SINGLE
	arena.profile.fierce_mode = true
	arena.profile.arena_scale_idx = 2
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.time = 2.4
	arena.refresh(0.016,true)
	await snap(arena,"m6_lobby_15bosses_2row_monsters.png","title")

	arena.sound.silence()
	arena.free()
	await process_frame
	print("PHASE30_35_CAPTURE OK")
	quit(0)
