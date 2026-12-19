extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")

var out_dir := ""

func _initialize():
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://phase24_29"
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("run")

func wait_frames(n:int):
	for i in n:
		await process_frame

func snap(path:String):
	await wait_frames(4)
	RenderingServer.force_draw(true,0.016)
	await wait_frames(2)
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(path))

func setup_arena():
	var arena = load("res://game/arena.tscn").instantiate()
	var tmp_cfg := out_dir.path_join("cinematic_profile.cfg")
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

	# 1. Petite 0.86x Boss 10 (Ảnh Vũ Linh Hồ — 9 Glowing Spirit Tails) vs Lithe 3D Anime Băng Nguyệt + Dutch-Tilt Skill Action-Cam & Voice Line!
	arena.profile.hero_id = HeroSpec.FROSTMOON
	arena.profile.weapon_choice = WeaponSpec.CHAKRAM
	arena.profile.deck = [18,19,20,17]
	arena.select_encounter(Duel.FOX)
	arena.launch(true,7101)
	arena.show_intro = false
	arena.duel.hero = Vector3(-0.9,0,2.8)
	arena.duel.boss = Vector3(0.35,0,-0.9)
	arena.duel.combo_hits = 25
	arena.duel.combo_timer = 255
	arena.duel.phase = 2
	arena.duel.begin("recover",75)
	step_arena(arena,12,Vector3.ZERO,"tech1")
	await snap("c1_petite_fox_086x_dimslash_voice.png")

	# 2. Towering 2.22x Boss 12 (Thái Cổ Thần Vương — 4.5m Cosmic God-Titan) vs Soaring 6-Winged Thiên Dực + Skyward Action-Cam & Voice Line!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.SERAPH
	arena.profile.weapon_choice = WeaponSpec.SPEAR
	arena.profile.deck = [17,18,19,20]
	arena.select_encounter(Duel.TITAN)
	arena.launch(true,7102)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.3,1.88,4.6)
	arena.duel.boss = Vector3(0.4,0,-1.8)
	arena.duel.flight_max = 220
	arena.duel.flight_ticks = 185
	arena.duel.combo_hits = 19
	arena.duel.combo_timer = 248
	arena.duel.begin("recover",80)
	step_arena(arena,13,Vector3.ZERO,"tech4")
	await snap("c2_colossal_titan_222x_gatelances_voice.png")

	# 3. Lithe 0.94x Boss 11 (Song Tuyệt Kiếm Cơ — Twin-Blade Valkyrie Rival) + Heavy 2H Magma Staff Viêm Quyển & Boss Phase-II Awaken Quote!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.SOVEREIGN
	arena.profile.weapon_choice = WeaponSpec.STAFF
	arena.profile.deck = [15,18,19,20]
	arena.select_encounter(Duel.DUELIST)
	arena.launch(true,7103)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.0,0,2.9)
	arena.duel.boss = Vector3(0.3,0,-1.0)
	arena.duel.combo_hits = 15
	arena.duel.combo_timer = 240
	arena.duel.phase = 2
	arena.duel.begin("recover",80)
	step_arena(arena,11,Vector3.ZERO,"tech1")
	arena.hud.trigger_dialogue(Duel.DUELIST.title,"THỨC TỈNH PHA II",BattleLines.BOSS_SHIFT_LINES["duelist"],true,2.4)
	arena.hud.queue_redraw()
	await snap("c3_lithe_duelist_094x_staff_boss_voice.png")

	# 4. Calibrated Golden-Dusk Maple Sanctuary (Zero White Washout!) + Cinematic Stage Dimming + Hố Đen Tinh Cầu & Voice Line!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.MONARCH
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.profile.deck = [17,18,19,20]
	arena.select_encounter(Duel.CONSTRUCT)
	arena.launch(true,7104)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.2,0,3.4)
	arena.duel.boss = Vector3(0.35,0,-1.4)
	arena.duel.combo_hits = 23
	arena.duel.combo_timer = 250
	arena.duel.begin("recover",80)
	step_arena(arena,11,Vector3.ZERO,"tech3")
	await snap("c4_maple_cinematic_blackhole_voice.png")

	# 5. Calibrated High-Contrast Alpine Storm Snow Summit (Zero Snow Washout!) + Huyết Kiếm Exclusive Q Ultimate & Heavy Voice Line!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.RONIN
	arena.profile.weapon_choice = WeaponSpec.SCYTHE
	arena.profile.deck = [13,14,18,20]
	arena.select_encounter(Duel.KIRIN)
	arena.launch(true,7105)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.1,0,3.8)
	arena.duel.boss = Vector3(0.3,0,-1.5)
	arena.duel.combo_hits = 27
	arena.duel.combo_timer = 260
	arena.duel.energy = 100
	arena.duel.begin("recover",85)
	step_arena(arena,19,Vector3.ZERO,"totality")
	await snap("c5_snow_cinematic_ronin_ult_voice.png")

	# 6. 12-Boss Size-Spectrum Interactive Lobby (Showing Towering 2.22x Titan & Lithe Flowing-Hair Thiên Dực + AI KHỐC LIỆT!)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.SERAPH
	arena.profile.weapon_choice = WeaponSpec.CHAKRAM
	arena.profile.fierce_mode = true
	arena.profile.arena_scale_idx = 2
	arena.select_encounter(Duel.TITAN)
	arena.time = 3.2
	arena.refresh(0.016,true)
	await snap("c6_lobby_12bosses_titan_spectrum.png")

	arena.sound.silence()
	arena.free()
	await process_frame
	print("PHASE24_29_CAPTURE OK")
	quit(0)
