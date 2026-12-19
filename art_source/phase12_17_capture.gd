extends SceneTree

const Duel = preload("res://game/core/duel.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")

var out_dir := ""

func _initialize():
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://phase12_17"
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
	var tmp_cfg := out_dir.path_join("surpass_profile.cfg")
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

	# 1. Surpassing Reference Video: Boss 7 Kim Giáp Thần Cơ at Thánh Địa Phong Đỏ (Ø44m Daylight) + Golden Parry Rings + Floating Numbers
	arena.profile.hero_id = HeroSpec.RONIN
	arena.profile.weapon_choice = WeaponSpec.SINGLE
	arena.profile.deck = [13,14,15,16]
	arena.select_encounter(Duel.CONSTRUCT)
	arena.launch(true,5101)
	arena.show_intro = false
	arena.duel.hero = Vector3(-0.6,0,2.2)
	arena.duel.boss = Vector3(0.2,0,-0.4)
	arena.duel.move = "twin"
	arena.duel.begin("wind",11)
	arena.fx.parry_shock_age = 0.22
	arena.fx.parry_shock_pos = arena.duel.hero.lerp(arena.duel.boss,0.42)+Vector3.UP*1.32
	arena.fx.riposte_scar_age = 0.15
	arena.fx.riposte_scar.position = arena.duel.hero+Vector3(0,0,-1.2)
	arena.fx.riposte_scar.show()
	arena.hud.push_floater(arena.duel.boss+Vector3(-0.3,0.45,0),"PARRY",arena.hud.GOLD,true)
	arena.hud.push_floater(arena.duel.boss+Vector3(0.35,0.1,0),"3553!",arena.hud.GOLD,true)
	arena.hud.push_floater(arena.duel.boss+Vector3(-0.2,-0.25,0),"1112",arena.hud.WHITE,false)
	step_arena(arena,2,Vector3.ZERO,"light")
	await snap("s1_maple_construct_parry.png")

	# 2. Surpassing Ảnh 4, Ảnh 5 & Ảnh 3b: Boss 8 Tinh Không Cổ Thần at Phế Tích Hành Tinh Vỡ (Ø48m Split-Planet!) + Băng Nguyệt + 13 · Băng Hà
	arena.change("title")
	arena.profile.hero_id = HeroSpec.FROSTMOON
	arena.profile.weapon_choice = WeaponSpec.CHAKRAM
	arena.profile.deck = [13,14,15,16]
	arena.select_encounter(Duel.BEHEMOTH)
	arena.launch(true,5102)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.2,0,6.4)
	arena.duel.boss = Vector3(0.4,0,-2.6)
	arena.duel.move = "prism"
	arena.duel.begin("wind",54)
	step_arena(arena,10,Vector3.ZERO,"tech1")
	await snap("s2_split_planet_behemoth_frost.png")

	# 3. Surpassing Ảnh 6 & Ảnh 3c: Boss 9 Lôi Lộc Tuyết Vương (Antlered Beast) at Đỉnh Tuyết Lôi Cổ Thần (Ø50m Snow) + Thiết Bổng + 15 · Viêm Quyển
	arena.change("title")
	arena.profile.hero_id = HeroSpec.SOVEREIGN
	arena.profile.weapon_choice = WeaponSpec.STAFF
	arena.profile.deck = [13,14,15,16]
	arena.select_encounter(Duel.KIRIN)
	arena.launch(true,5103)
	arena.show_intro = false
	arena.duel.phase = 2
	arena.duel.bhp = 760
	arena.duel.hero = Vector3(-2.1,0,5.8)
	arena.duel.boss = Vector3(0.2,0,-2.2)
	arena.duel.move = "breath"
	arena.duel.furnace.plan(arena.duel)
	arena.duel.furnace.burning = 54
	arena.duel.begin("wind",28)
	step_arena(arena,11,Vector3.ZERO,"tech3")
	await snap("s3_snow_kirin_staff_inferno.png")

	# 4. Surpassing Ảnh 1, Ảnh 2 & Ảnh 3: Ảnh Sát + 16 · Tinh Đồ (3D Constellation Wings) + 14 · Lôi Ngục (Thunder Cage)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.PHANTOM
	arena.profile.weapon_choice = WeaponSpec.SCYTHE
	arena.profile.deck = [13,14,15,16]
	arena.select_encounter(Duel.SHOGUN)
	arena.launch(true,5104)
	arena.show_intro = false
	arena.duel.hero = Vector3(-1.0,0,5.2)
	arena.duel.boss = Vector3(0.4,0,-1.8)
	arena.duel.begin("recover",70)
	arena.duel.tech.thunder_pos = arena.duel.boss
	arena.duel.tech.thunder_ticks = 32
	arena.duel.tech.ghost_from = arena.duel.hero+Vector3(-1.6,0,0.9)
	arena.duel.tech.ghost_ticks = 15
	step_arena(arena,12,Vector3.ZERO,"tech4")
	await snap("s4_thunder_constellation_clash.png")

	# 5. Complete 16-Skill / 6-Hero / 7-Weapon LoL Arsenal Window [N]
	arena.hud.skill_bar.slot_cursor = 0
	arena.hud.skill_bar.toggle(arena.profile)
	arena.hud.skill_bar.skill_cursor = 13
	arena.hud.queue_redraw()
	await snap("s5_arsenal_16skills_drawer.png")
	arena.hud.skill_bar.open = false

	# 6. Complete 9-Boss Interactive Title Lobby at Đỉnh Tuyết Lôi Cổ Thần (Sàn Ø50m · Lôi Lộc Tuyết Vương)
	arena.change("title")
	arena.profile.hero_id = HeroSpec.SOVEREIGN
	arena.profile.weapon_choice = WeaponSpec.STAFF
	arena.profile.arena_scale_idx = 1
	arena.select_encounter(Duel.KIRIN)
	arena.time = 2.6
	arena.refresh(0.016,true)
	await snap("s6_lobby_9boss_carousel.png")

	arena.sound.silence()
	arena.free()
	await process_frame
	print("PHASE12_17_CAPTURE OK")
	quit(0)
