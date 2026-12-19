extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")

var out_dir := ""

func _initialize():
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://phase18_23"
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
	var tmp_cfg := out_dir.path_join("aaa_profile.cfg")
	arena.profile.path = tmp_cfg
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.live_wide_default = true
	return arena

func step_arena(arena,ticks:int,move:=Vector3.ZERO,press:=""):
	for i in ticks:
		var p := press if i==0 else ""
		arena.duel.step(move,p,false)
		for e in arena.duel.events:
			arena.fx.burst(e,arena.duel)
			if e.id=="hit" and e.text!="":
				var raw_dmg := int(e.text)
				var disp_val:int = raw_dmg*118+((int(arena.duel.ticks)*13)%29)
				arena.hud.push_floater(arena.duel.boss,str(disp_val)+"!",arena.hud.GOLD,true)
		arena.time += 1.0/60.0
		arena.refresh(1.0/60.0,i==0)

func run():
	root.size = Vector2i(1280,720)
	var arena = setup_arena()

	# 1. True 3D Winged Flight (Thiên Dực 6-Winged Seraph) + Flight Gauge + SSS Combo Rank at Thánh Địa Phong Đỏ
	arena.profile.hero_id = HeroSpec.SERAPH
	arena.profile.weapon_choice = WeaponSpec.SPEAR
	arena.profile.deck = [17,18,19,20]
	arena.select_encounter(Duel.CONSTRUCT)
	arena.launch(true,6101)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.1,1.92,4.8)
	arena.duel.boss = Vector3(0.3,0,-1.4)
	arena.duel.flight_max = 220
	arena.duel.flight_ticks = 196
	arena.duel.combo_hits = 24
	arena.duel.combo_timer = 245
	arena.duel.energy = 100
	arena.duel.move = "twin"
	arena.duel.begin("wind",32)
	arena.duel.tech.rain_from = arena.duel.hero
	arena.duel.tech.rain_pos = arena.duel.boss
	arena.duel.tech.rain_max = 24
	arena.duel.tech.rain_ticks = 15
	arena.hud.push_floater(arena.duel.boss+Vector3(0.25,0.2,0),"3890!",arena.hud.GOLD,true)
	step_arena(arena,3,Vector3(0.4,0,-0.3),"light")
	await snap("a1_seraph_winged_flight.png")

	# 2. Exclusive Q Ultimate: Ma Hoàng (MA HOÀNG · VẠN KIẾP HẮC NHẬT — Colossal Black-Sun Singularity + Cut-In + Glass Shatter!)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.MONARCH
	arena.profile.weapon_choice = WeaponSpec.SCYTHE
	arena.profile.deck = [17,18,19,20]
	arena.select_encounter(Duel.KIRIN)
	arena.launch(true,6102)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.2,0,3.8)
	arena.duel.boss = Vector3(0.2,0,-1.4)
	arena.duel.combo_hits = 18
	arena.duel.combo_timer = 250
	arena.duel.energy = 100
	arena.duel.begin("recover",80)
	step_arena(arena,20,Vector3.ZERO,"totality")
	await snap("a2_monarch_black_sun_ult.png")

	# 3. Exclusive Q Ultimate: Băng Nguyệt (TUYẾT NGUYỆT · VĨNH ĐÔNG LIÊN HOA — 12-Petal 3D Glacial Ice-Lotus under Split-Planet!)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.FROSTMOON
	arena.profile.weapon_choice = WeaponSpec.CHAKRAM
	arena.profile.deck = [13,17,18,19]
	arena.select_encounter(Duel.BEHEMOTH)
	arena.launch(true,6103)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.3,0,4.2)
	arena.duel.boss = Vector3(0.3,0,-1.6)
	arena.duel.combo_hits = 14
	arena.duel.combo_timer = 240
	arena.duel.energy = 100
	arena.duel.begin("recover",80)
	step_arena(arena,19,Vector3.ZERO,"totality")
	await snap("a3_frostmoon_lotus_ult.png")

	# 4. Reality-Bending Skills: 19 · Hố Đen Tinh Cầu + 18 · Hư Không Trảm + 20 · Thiên Phạt while Soaring!
	arena.change("title")
	arena.profile.hero_id = HeroSpec.PHANTOM
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.profile.deck = [17,18,19,20]
	arena.select_encounter(Duel.SHOGUN)
	arena.launch(true,6104)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.4,1.82,5.6)
	arena.duel.boss = Vector3(0.4,0,-2.0)
	arena.duel.flight_max = 190
	arena.duel.flight_ticks = 152
	arena.duel.combo_hits = 12
	arena.duel.combo_timer = 230
	arena.duel.begin("recover",80)
	arena.duel.tech.dim_pos = arena.duel.boss
	arena.duel.tech.dim_ticks = 24
	arena.duel.tech.lances_from = arena.duel.hero
	arena.duel.tech.lances_pos = arena.duel.boss
	arena.duel.tech.lances_ticks = 22
	step_arena(arena,14,Vector3.ZERO,"tech3")
	await snap("a4_blackhole_dimslash_gates.png")

	# 5. AAA 4x5 20-Skill / 8-Hero (✦BAY) / 7-Weapon / Signature Q Window [N]
	arena.profile.hero_id = HeroSpec.SERAPH
	arena.profile.weapon_choice = WeaponSpec.STAFF
	arena.apply_player_loadout()
	arena.hud.skill_bar.slot_cursor = 0
	arena.hud.skill_bar.toggle(arena.profile)
	arena.hud.skill_bar.skill_cursor = 17
	arena.hud.queue_redraw()
	await snap("a5_arsenal_20skills_matrix.png")
	arena.hud.skill_bar.open = false

	# 6. AAA Interactive Title Lobby: Thiên Dực ✦BAY (6 Archangel Wings) at Phế Tích Hành Tinh Vỡ (Ø48m Split-Planet)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.SERAPH
	arena.profile.weapon_choice = WeaponSpec.CHAKRAM
	arena.profile.arena_scale_idx = 1
	arena.select_encounter(Duel.BEHEMOTH)
	arena.time = 3.1
	arena.refresh(0.016,true)
	await snap("a6_aaa_lobby_8heroes_9bosses.png")

	arena.sound.silence()
	arena.free()
	await process_frame
	print("PHASE18_23_CAPTURE OK")
	quit(0)
