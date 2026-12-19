extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")

var out_dir := ""

func _initialize():
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://phase7_11"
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
	var tmp_cfg := out_dir.path_join("cap_profile.cfg")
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
		arena.time += 1.0/60.0
		arena.refresh(1.0/60.0,i==0)

func run():
	root.size = Vector2i(1280,720)
	var arena = setup_arena()

	# 1. Boss 4: Kiếm Thánh Huyết Nguyệt at Đình Huyết Anh Đào (Ø40m) + Huyết Kiếm + Đại Kiếm + 9 · Vạn Kiếm
	arena.profile.hero_id = HeroSpec.RONIN
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.profile.deck = [9,10,11,12]
	arena.select_encounter(Duel.SHOGUN)
	arena.launch(true,4101)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.4,0,6.2)
	arena.duel.boss = Vector3(0.4,0,-2.6)
	arena.duel.move = "cleave"
	arena.duel.begin("wind",46)
	step_arena(arena,10,Vector3.ZERO,"tech1")
	await snap("p1_shogun_sakura_rain.png")

	# 2. Boss 5: Cự Tượng Tinh Cầu at Tháp Tinh Cầu Vô Cực (Ø42m) + Thiên Vũ + Trường Thương + 12 · Long Hồn
	arena.change("title")
	arena.profile.hero_id = HeroSpec.VALKYRIE
	arena.profile.weapon_choice = WeaponSpec.SPEAR
	arena.profile.deck = [9,10,11,12]
	arena.select_encounter(Duel.ARCHON)
	arena.launch(true,4102)
	arena.show_intro = false
	arena.duel.hero = Vector3(1.2,0,7.2)
	arena.duel.boss = Vector3(-0.6,0,-3.2)
	arena.duel.move = "prism"
	arena.duel.begin("wind",60)
	step_arena(arena,15,Vector3.ZERO,"tech4")
	await snap("p2_archon_spire_dragon.png")

	# 3. Boss 6: Lôi Đế Hắc Long at Vực Hắc Lôi Cổ Thành (Ø46m) + Ảnh Sát + Liềm Trăng + 11 · Thời Không
	arena.change("title")
	arena.profile.hero_id = HeroSpec.PHANTOM
	arena.profile.weapon_choice = WeaponSpec.SCYTHE
	arena.profile.deck = [9,10,11,12]
	arena.select_encounter(Duel.STORM)
	arena.launch(true,4103)
	arena.show_intro = false
	arena.duel.phase = 2
	arena.duel.bhp = 480
	arena.duel.hero = Vector3(-2.8,0,6.4)
	arena.duel.boss = Vector3(0.0,0,-2.8)
	arena.duel.move = "breath"
	arena.duel.furnace.plan(arena.duel)
	arena.duel.furnace.burning = 56
	arena.duel.begin("wind",22)
	step_arena(arena,9,Vector3.ZERO,"tech3")
	await snap("p3_storm_citadel_chrono.png")

	# 4. Grand Colosseum Ø38m (Đài Nhật Thực) + 10 · Thiên Thạch (3D Eclipse Meteor + 3D Stone Crater)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.WARDEN
	arena.profile.weapon_choice = WeaponSpec.GREATSWORD
	arena.profile.arena_scale_idx = 1
	arena.profile.deck = [9,10,11,12]
	arena.select_encounter(Duel.KNIGHT)
	arena.launch(true,4104)
	arena.show_intro = false
	arena.duel.energy = 100
	arena.duel.echoes.assign(["cleave","ring"])
	arena.duel.hero = Vector3(-1.5,0,5.6)
	arena.duel.boss = Vector3(0.5,0,-1.8)
	arena.duel.begin("recover",60)
	step_arena(arena,16,Vector3.ZERO,"tech2")
	await snap("p4_meteor_colosseum.png")

	# 5. Open Unified 12-Skill / 4-Hero / 5-Weapon / Arena-Scale LoL Picker [N]
	arena.hud.skill_bar.slot_cursor = 1
	arena.hud.skill_bar.toggle(arena.profile)
	arena.hud.skill_bar.skill_cursor = 10
	arena.hud.queue_redraw()
	await snap("p5_picker_12skills.png")
	arena.hud.skill_bar.open = false

	# 6. 6-Boss Title Lobby at Đình Huyết Anh Đào (Sàn Ø40m · 6 Bosses Unlocked)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.RONIN
	arena.profile.weapon_choice = WeaponSpec.SCYTHE
	arena.profile.arena_scale_idx = 1
	arena.select_encounter(Duel.SHOGUN)
	arena.time = 2.4
	arena.refresh(0.016,true)
	await snap("p6_lobby_6bosses.png")

	arena.sound.silence()
	arena.free()
	await process_frame
	print("PHASE7_11_CAPTURE OK")
	quit(0)
