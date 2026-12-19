extends SceneTree

# Reusable Vulkan Visual Proof Harness for Big Update Phase 6 ("ECLIPSE: Cinematic Overdrive")
# Usage: Godot_console.exe --path . --script res://art_source/overdrive_capture.gd -- step1|step2|step3|step4|step5|step6

const ArenaScene = preload("res://game/arena.tscn")

func _grab(vp:Viewport,w:=960,h:=540) -> Image:
	for _i in 4:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(w,h,Image.INTERPOLATE_LANCZOS)
	return img

func _save_grid(tiles:Array[Image],cols:int,rows:int,tw:int,th:int,rel_path:String):
	var sheet := Image.create(cols * tw,rows * th,false,Image.FORMAT_RGBA8)
	for i in tiles.size():
		var c := i % cols
		var r := i / cols
		sheet.blit_rect(tiles[i],Rect2i(0,0,tw,th),Vector2i(c * tw,r * th))
	var out_p := ProjectSettings.globalize_path(rel_path)
	DirAccess.make_dir_recursive_absolute(out_p.get_base_dir())
	sheet.save_png(out_p)
	print("OVERDRIVE_CAPTURE_OK path=%s size=%dx%d" % [out_p,sheet.get_width(),sheet.get_height()])

func _init():
	call_deferred("_run")

func _prep_arena() -> Node:
	var arena := ArenaScene.instantiate()
	root.add_child(arena)
	arena.live_wide_default = true
	arena.assets.scan(true,true)
	arena.sound.assets = arena.assets
	arena.sound.reload_custom_audio()
	arena.profile.fields.low = false
	arena.profile.fields.reduced = false
	arena.profile.fields.sound = false
	arena.profile.hero_id = 0
	arena.profile.weapon_choice = 0
	arena.profile.arena_scale_idx = 1
	arena.tower_meta.best_floor = 10
	arena.tower_meta.best_5f_ticks = 9240
	arena.tower_meta.best_style_idx = 6
	arena.tower_meta.equipped_aura = 4
	arena.tower_meta.equipped_relics.assign([1,9,12])
	arena.tower_meta.mod_hyper = true
	arena.tower_meta.mod_phase2 = false
	arena.squad.set_custom_squad([0,5,2])
	arena.hero.weapon_aura_id = 4
	arena.settings()
	await process_frame
	await process_frame
	return arena

func _start_clean(arena,spec,training:=false):
	arena.select_encounter(spec)
	arena.launch(training)
	arena.intro_timer = 0.0
	arena.show_intro = false
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,3.8)
	arena.duel.boss = Vector3(0,0,-1.8)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.face = Vector3(0.14,0,0.99).normalized()

func _run():
	var args := OS.get_cmdline_user_args()
	var step := String(args[0]) if args.size() > 0 else "step1"
	var arena := await _prep_arena()
	var tiles:Array[Image] = []

	if step == "step1":
		# 1. Lobby Daytime Maple Courtyard (Zero white floor glare!)
		arena.select_encounter(arena.Duel.CONSTRUCT)
		arena.stage.sync_custom_map(arena.assets,4,"construct")
		arena.mode = "title"
		for _i in 6: arena.refresh(0.02,false)
		tiles.append(await _grab(root))

		# 2. Ref #1 DMC5 Phase-II Glowing Fractured Caldera + Tilted Obsidian Slabs (Abyssal Theme 3 / Shogun Theme 1)
		_start_clean(arena,arena.Duel.SHOGUN,false)
		arena.duel.phase = 2
		arena.duel.bhp = 320
		arena.time = 3.0
		for _i in 35:
			arena.time += 0.04
			arena.refresh(0.04,false)
		tiles.append(await _grab(root))

		# 3. Ref #4 Colossal Split-Planet Megalith Arena + Forked Sky Lightning (Behemoth Theme 5)
		_start_clean(arena,arena.Duel.BEHEMOTH,false)
		arena.duel.hero = Vector3(0,0,4.8)
		arena.duel.boss = Vector3(0,0,-2.6)
		arena.time = 2.6
		for _i in 12:
			arena.time += 0.03
			arena.refresh(0.03,false)
		tiles.append(await _grab(root))

		# 4. Ref #6 Black Myth: Wukong Snowstorm Thunder Summit + Sastrugi Snow + Ground Blizzard Mist (Kirin Theme 6)
		_start_clean(arena,arena.Duel.KIRIN,false)
		arena.duel.phase = 2
		arena.stage.weather.trigger_lightning_burst(Color("c4eeff"))
		arena.time = 2.8
		for _i in 16:
			arena.time += 0.03
			arena.refresh(0.03,false)
		tiles.append(await _grab(root))
		_save_grid(tiles,2,2,960,540,"res://art_source/report_shots/step_01_lighting_arenas.png")

	elif step == "step2":
		# Step 2: 6-Tile Weapon Close-up + 8-Elemental VFX Showcase (Ref #3 + Ref #5)
		# 1. Close-up Sculpted Crystal/Runic Sword in Studio 360°
		arena.mode = "title"
		arena.select_encounter(arena.Duel.KNIGHT)
		arena.profile.hero_id = 4
		arena.profile.weapon_choice = 0
		arena.apply_player_loadout()
		arena.inspect_mode = true
		arena.inspect_yaw = PI + 0.42
		arena.inspect_pitch = 0.06
		arena.inspect_dist = 1.95
		arena.inspect_pose = 0
		arena.inspect_light = 3
		arena.inspect_backdrop = 1
		for _i in 8: arena.refresh(0.03,false)
		tiles.append(await _grab(root,640,360))
		arena.inspect_mode = false

		# 2..6. 5 Elemental VFX Showcase Shots: Fire Pillar/Blossom, Glacial Ice, Plasma Lightning, Hydro Sphere, Cosmic Constellation!
		var vfx_cases := [
			{"hero":5,"evt":"tech_nova","boss":arena.Duel.SHOGUN,"pos":Vector3(0,0,3.8)},
			{"hero":4,"evt":"tech_frost","boss":arena.Duel.EMPRESS,"pos":Vector3(0,0,3.8)},
			{"hero":2,"evt":"tech_thunder","boss":arena.Duel.KIRIN,"pos":Vector3(0,0,3.8)},
			{"hero":0,"evt":"tech_water","boss":arena.Duel.BEHEMOTH,"pos":Vector3(0,0,3.8)},
			{"hero":6,"evt":"tech_constellation","boss":arena.Duel.ARCHON,"pos":Vector3(0,0,3.8)},
		]
		for vc in vfx_cases:
			arena.profile.hero_id = int(vc.hero)
			arena.apply_player_loadout()
			_start_clean(arena,vc.boss,false)
			arena.duel.hero = vc.pos
			arena.duel.boss = Vector3(0,0,-1.4)
			arena.duel.facing = Vector3(0,0,-1)
			arena.fx.spectacle.on_event({"id":String(vc.evt),"pos":arena.duel.boss},arena.duel)
			for _k in 9:
				arena.time += 0.025
				arena.fx.spectacle.advance(0.025)
				arena.refresh(0.025,false)
			tiles.append(await _grab(root,640,360))
		_save_grid(tiles,3,2,640,360,"res://art_source/report_shots/step_02_weapons_vfx8.png")

	elif step == "step3":
		# Step 3: Combat Camera + Ref #2 Parry Clash + Ref #5 Jingliu Moon Ult + 3-VRM Synergy
		# 1. Dynamic Hero-Shoulder Combat Framing (mid-combo sparks)
		arena.profile.hero_id = 0
		arena.apply_player_loadout()
		_start_clean(arena,arena.Duel.SHOGUN,false)
		arena.duel.hero = Vector3(0.2,0,1.9)
		arena.duel.boss = Vector3(0,0,-0.8)
		arena.duel.action = "light3"
		arena.duel.age = 7
		for _i in 8:
			arena.time += 0.02
			arena.refresh(0.02,false)
		tiles.append(await _grab(root))

		# 2. Ref #2 Astral Chain Close-Up Parry / Sword Clash Burst!
		_start_clean(arena,arena.Duel.KNIGHT,false)
		arena.duel.hero = Vector3(0,0,1.15)
		arena.duel.boss = Vector3(0,0,-0.95)
		arena.start_sword_clash()
		arena.post_fx.enabled = true
		arena.post_fx.pulse_speedlines(0.92,Color("ff9e38"))
		arena.post_fx.pulse_chromatic(0.76,Color("d85eff"))
		arena.post_fx.advance(0.02,true)
		for _i in 6:
			arena.time += 0.02
			arena.fx.spectacle.advance(0.02)
			arena.refresh(0.02,false)
		tiles.append(await _grab(root,960 if step == "step3" else 640,540 if step == "step3" else 360))
		arena.clash_timer = 0.0
		arena.parry_cam_t = 0.0
		arena.post_fx.reset_fx()

		# 3. Ref #5 Honkai Jingliu Full-Moon Mirror Water Ultimate Cut 2!
		arena.profile.hero_id = 4
		arena.apply_player_loadout()
		_start_clean(arena,arena.Duel.EMPRESS,false)
		arena.duel.hero = Vector3(0,0,2.4)
		arena.duel.boss = Vector3(0,0,-2.6)
		arena.duel.action = "totality"
		arena.duel.age = 18
		arena.ult_cam_t = 0.52
		arena.ult_director.start_ult(4,1.55)
		for _i in 10:
			arena.time += 0.02
			arena.refresh(0.02,false)
		tiles.append(await _grab(root))
		arena.ult_cam_t = 0.0
		arena.ult_director.stop_ult()

		# 4. 3-VRM Joint Assist Burst + Matrix Slow-Mo!
		arena.profile.hero_id = 0
		arena.apply_player_loadout()
		_start_clean(arena,arena.Duel.KIRIN,false)
		arena.synergy.add_gauge(100.0)
		arena.trigger_joint_burst()
		arena.synergy.trigger_matrix(0.6)
		arena.synergy.advance(0.32,arena.duel,2.5,true)
		arena.post_fx.set_matrix_target(1.0)
		arena.post_fx.advance(0.25,true)
		for _i in 6:
			arena.time += 0.02
			arena.refresh(0.02,false)
		tiles.append(await _grab(root))
		arena.synergy.reset_combat()
		arena.post_fx.reset_fx()
		_save_grid(tiles,2,2,960,540,"res://art_source/report_shots/step_03_combat_clash_ult.png")

	elif step == "step4":
		# Step 4: AAA UI/UX Overhaul (Clean Tabbed Lobby, Combat HUD + Delayed HP + Floaters, Skill Picker, Studio/Training Lab)
		# 1. Clean Tabbed Lobby (Tab 0: Chiến Trường — spacious 3D hero view!)
		arena.select_encounter(arena.Duel.CONSTRUCT)
		arena.stage.sync_custom_map(arena.assets,4,"construct")
		arena.mode = "title"
		if arena.hud.get("lobby_tab") != null: arena.hud.lobby_tab = 0
		for _i in 8: arena.refresh(0.02,false)
		tiles.append(await _grab(root))

		# 2. Clean Tabbed Lobby (Tab 1: Tổ Đội & Vũ Khí or Tab 2: Di Vật & Tháp)
		if arena.hud.get("lobby_tab") != null: arena.hud.lobby_tab = 2
		for _i in 4: arena.refresh(0.02,false)
		tiles.append(await _grab(root))

		# 3. Combat HUD Overhaul (Obsidian Glass Boss Header + Delayed HP Trail + Crisp Floaters + Clean Subtitle + Skill Bar)
		_start_clean(arena,arena.Duel.SHOGUN,false)
		arena.duel.phase = 2
		arena.duel.bhp = 410
		arena.duel.state = "wind"
		arena.duel.move = "cleave"
		arena.duel.left = 14
		arena.duel.hp = 78
		arena.duel.energy = 82
		arena.style_rank.add_action("parry",180.0,"ĐOẠT ẤN HOÀN HẢO!")
		arena.style_rank.add_action("ult",420.0,"TẬN NHẬT!")
		arena.hud.boss_hp_trail = 0.84
		arena.hud.hero_hp_trail = 0.94
		arena.hud.push_floater(arena.duel.boss + Vector3(0.3,1.8,0),"1,482!",Color("ff9e42"),true)
		arena.hud.push_floater(arena.duel.boss + Vector3(-0.5,1.3,0),"BẠO KÍCH",Color("64f4ff"),false)
		arena.hud.trigger_dialogue("KIẾM THÁNH HUYẾT NGUYỆT","HUYẾT NGUYỆT TRẢM","Dưới mưa anh đào máu, chỉ một kẻ được sống!",false,2.5)
		for _i in 10:
			arena.time += 0.02
			arena.refresh(0.02,false)
		tiles.append(await _grab(root))

		# 4. Training Lab Live DPS + Input Strip + LoL Skill Bar
		_start_clean(arena,arena.Duel.KNIGHT,true)
		arena.training_lab.record_input("J",Color.WHITE)
		arena.training_lab.record_input("F:PHẢN",Color("ffcf64"))
		arena.training_lab.record_input("SPACE",Color("79f4f5"))
		arena.training_lab.record_input("1:CHIÊU",Color("ff7842"))
		arena.training_lab.record_input("G:HỢP",Color("f6ca85"))
		arena.training_lab.record_hit(82,"LIGHT3")
		arena.training_lab.record_hit(146,"BĂNG LÔI")
		arena.training_lab.record_hit(215,"TẬN NHẬT")
		arena.training_lab.advance(1.1)
		for _i in 6:
			arena.time += 0.02
			arena.refresh(0.02,false)
		tiles.append(await _grab(root))
		_save_grid(tiles,2,2,960,540,"res://art_source/report_shots/step_04_ui_ux_overhaul.png")

	elif step in ["step5","step6"]:
		# Step 5 / Step 6: 6-Tile Full Master Showcase (Lobby + DMC5 Phase II + Parry Clash + Jingliu Ult + Split Planet + Wukong Blizzard)
		# 1. Clean Lobby
		arena.select_encounter(arena.Duel.CONSTRUCT)
		arena.stage.sync_custom_map(arena.assets,4,"construct")
		arena.mode = "title"
		if arena.hud.get("lobby_tab") != null: arena.hud.lobby_tab = 0
		for _i in 8: arena.refresh(0.02,false)
		tiles.append(await _grab(root,640,360))

		# 2. Ref #1 DMC5 Phase-II Fractured Caldera + Mid-Air Action
		_start_clean(arena,arena.Duel.SHOGUN,false)
		arena.duel.phase = 2
		arena.duel.hero = Vector3(0.4,1.35,2.2)
		arena.duel.action = "air2"
		arena.duel.age = 7
		arena.style_rank.add_action("air",240.0,"KHÔNG KÍCH!")
		arena.style_rank.add_action("parry",320.0,"ĐOẠT ẤN HOÀN HẢO!")
		arena.hud.push_floater(arena.duel.boss + Vector3(0.2,1.9,0),"2,140!",Color("ff6288"),true)
		for _i in 32:
			arena.time += 0.035
			arena.refresh(0.035,false)
		tiles.append(await _grab(root,640,360))

		# 3. Ref #2 Astral Chain Close-Up Parry Clash
		_start_clean(arena,arena.Duel.KNIGHT,false)
		arena.duel.hero = Vector3(0,0,1.15)
		arena.duel.boss = Vector3(0,0,-0.95)
		arena.start_sword_clash()
		arena.post_fx.enabled = true
		arena.post_fx.pulse_speedlines(0.92,Color("ff9e38"))
		arena.post_fx.pulse_chromatic(0.76,Color("d85eff"))
		arena.post_fx.advance(0.02,true)
		for _i in 6:
			arena.time += 0.02
			arena.fx.spectacle.advance(0.02)
			arena.refresh(0.02,false)
		tiles.append(await _grab(root,640,360))
		arena.clash_timer = 0.0
		arena.parry_cam_t = 0.0
		arena.post_fx.reset_fx()

		# 4. Ref #5 Honkai Jingliu Moon Mirror Ultimate
		arena.profile.hero_id = 4
		arena.apply_player_loadout()
		_start_clean(arena,arena.Duel.EMPRESS,false)
		arena.duel.hero = Vector3(0,0,2.4)
		arena.duel.boss = Vector3(0,0,-2.6)
		arena.duel.action = "totality"
		arena.duel.age = 18
		arena.ult_cam_t = 0.52
		arena.ult_director.start_ult(4,1.55)
		for _i in 10:
			arena.time += 0.02
			arena.refresh(0.02,false)
		tiles.append(await _grab(root,640,360))
		arena.ult_cam_t = 0.0
		arena.ult_director.stop_ult()

		# 5. Ref #4 Colossal Split-Planet Megalith Arena + Elemental Skill
		arena.profile.hero_id = 0
		arena.apply_player_loadout()
		_start_clean(arena,arena.Duel.BEHEMOTH,false)
		arena.duel.hero = Vector3(0,0,4.2)
		arena.duel.boss = Vector3(0,0,-2.0)
		arena.fx.spectacle.on_event({"id":"tech_constellation","pos":arena.duel.boss},arena.duel)
		for _i in 10:
			arena.time += 0.025
			arena.fx.spectacle.advance(0.025)
			arena.refresh(0.025,false)
		tiles.append(await _grab(root,640,360))

		# 6. Ref #6 Wukong Kirin Blizzard + 3-VRM Joint Assist Burst
		_start_clean(arena,arena.Duel.KIRIN,false)
		arena.duel.phase = 2
		arena.stage.weather.trigger_lightning_burst(Color("c4eeff"))
		arena.synergy.add_gauge(100.0)
		arena.trigger_joint_burst()
		arena.synergy.advance(0.32,arena.duel,2.5,true)
		for _i in 12:
			arena.time += 0.025
			arena.refresh(0.025,false)
		tiles.append(await _grab(root,640,360))
		arena.synergy.reset_combat()

		var out_rel := "res://art_source/report_shots/step_05_motion_polish.png" if step == "step5" else "res://art_source/report_shots/step_06_final_showcase.png"
		_save_grid(tiles,3,2,640,360,out_rel)

	elif step == "maps7":
		# Complete 7/7 Sculpted 3D Arena Maps Showcase (4x2 crisp 2560x810 sheet: All 7 Maps + Lobby Map 4!)
		var map_cases := [
			{"spec":arena.Duel.KNIGHT,"title":false,"phase":1},    # Map 0: Eclipse Sky Observatory
			{"spec":arena.Duel.SHOGUN,"title":false,"phase":1},    # Map 1: Blood-Moon Senbon Torii & Sakura Pagodas
			{"spec":arena.Duel.EMPRESS,"title":false,"phase":1},   # Map 2: Astral Mirror Cathedral (Ref #5)
			{"spec":arena.Duel.STORM,"title":false,"phase":2},     # Map 3: DMC5 Wet-Obsidian Volcanic Caldera (Ref #1)
			{"spec":arena.Duel.CONSTRUCT,"title":false,"phase":1}, # Map 4: Daytime Scarlet-Maple Palace Courtyard
			{"spec":arena.Duel.BEHEMOTH,"title":false,"phase":1},  # Map 5: Split-Planet Megalith Ruins (Ref #4)
			{"spec":arena.Duel.KIRIN,"title":false,"phase":2},     # Map 6: Wukong Snowstorm Peak & Bronze Bell (Ref #6)
			{"spec":arena.Duel.CONSTRUCT,"title":true,"phase":1},  # Bonus Tile 8: Lobby View (Map 4 Palace & Tabbed UI)
		]
		for mc in map_cases:
			if bool(mc.title):
				arena.select_encounter(mc.spec)
				arena.mode = "title"
				arena.hud.lobby_tab = 0
				for _i in 6: arena.refresh(0.02,false)
			else:
				_start_clean(arena,mc.spec,false)
				arena.duel.hero = Vector3(0.0,0.0,7.5)
				arena.duel.boss = Vector3(0.0,0.0,-3.5)
				arena.duel.facing = Vector3(0,0,-1)
				arena.duel.phase = int(mc.phase)
				arena.time = 2.4
				for _i in 18:
					arena.time += 0.03
					arena.refresh(0.03,false)
			tiles.append(await _grab(root,640,360))
		_save_grid(tiles,4,2,640,360,"res://art_source/report_shots/step_07_maps_showcase.png")

	elif step == "wave6abcd":
		# Sheet 8 (6A): 4 New Sculpted Boss GLBs + Living Maps + Phase II Transformation Halo!
		var tiles_a:Array[Image] = []
		for bc in [
			{"spec":arena.Duel.KNIGHT,"phase":2,"t":3.2},
			{"spec":arena.Duel.CONSTRUCT,"phase":2,"t":2.6},
			{"spec":arena.Duel.BEHEMOTH,"phase":2,"t":2.8},
			{"spec":arena.Duel.ARCHON,"phase":2,"t":3.0},
		]:
			_start_clean(arena,bc.spec,false)
			arena.duel.hero = Vector3(0.0,0.0,5.2)
			arena.duel.boss = Vector3(0.0,0.0,-1.2)
			arena.duel.facing = Vector3(0,0,-1)
			arena.duel.face = Vector3(0.08,0,0.99).normalized()
			arena.duel.phase = int(bc.phase)
			arena.time = float(bc.t)
			for _i in 22:
				arena.time += 0.03
				arena.refresh(0.03,false)
			tiles_a.append(await _grab(root,960,540))
		_save_grid(tiles_a,2,2,960,540,"res://art_source/report_shots/step_08_6a_living_bosses.png")

		# Sheet 9 (6B): Distinct 7-Weapon Stances (Greatsword, Spear, Scythe, Chakram) + Victory Finisher Beats 1 & 2!
		var tiles_b:Array[Image] = []
		arena.select_encounter(arena.Duel.CONSTRUCT)
		arena.mode = "title"
		arena.inspect_mode = true
		arena.inspect_hide_hud = true
		arena.inspect_light = 3
		arena.inspect_backdrop = 0
		for wc in [
			{"wid":2,"hid":1,"yaw":PI + 0.55,"dist":2.45}, # Greatsword over-shoulder stance
			{"wid":3,"hid":2,"yaw":PI - 0.48,"dist":2.55}, # Spear low martial guard
			{"wid":4,"hid":3,"yaw":PI + 0.45,"dist":2.50}, # Scythe diagonal reaper stance
			{"wid":6,"hid":6,"yaw":PI + 0.35,"dist":2.40}, # Chakram dancer-monk stance + Hero 6 Crest
		]:
			arena.profile.hero_id = int(wc.hid)
			arena.profile.weapon_choice = int(wc.wid)
			arena.apply_player_loadout()
			arena.inspect_yaw = float(wc.yaw)
			arena.inspect_pitch = 0.08
			arena.inspect_dist = float(wc.dist)
			arena.inspect_pose = 0
			for _i in 12:
				arena.time += 0.03
				arena.refresh(0.03,false)
			tiles_b.append(await _grab(root,640,360))
		arena.inspect_mode = false
		arena.inspect_hide_hud = false
		# Tile 5: Victory Finisher Beat 1 (Cross-Screen X-Slash + 36 Light Shards)
		arena.profile.hero_id = 0
		arena.profile.weapon_choice = 0
		arena.apply_player_loadout()
		_start_clean(arena,arena.Duel.SHOGUN,false)
		arena.duel.outcome = "won"
		arena._begin_ending_cinematic()
		arena.finish_delay = arena.finish_duration * 0.80
		for _i in 8:
			arena.time += 0.03
			arena.fx.spectacle.advance(0.03)
			arena.refresh(0.03,false)
		tiles_b.append(await _grab(root,640,360))
		# Tile 6: Victory Finisher Beat 2 (Heroic Weapon Victory Pose Front-3/4 Showcase)
		arena.finish_delay = arena.finish_duration * 0.16
		for _i in 16:
			arena.time += 0.03
			arena.fx.spectacle.advance(0.03)
			arena.refresh(0.03,false)
		tiles_b.append(await _grab(root,640,360))
		_save_grid(tiles_b,3,2,640,360,"res://art_source/report_shots/step_09_6b_weapons_finisher.png")

		# Sheet 10 (6D): Boss Medals on Lobby + 10-Card Roguelike Picker + Live Battle Photo Mode [F11] + Noir Filter!
		var tiles_d:Array[Image] = []
		arena.tower_meta.boss_records["knight"] = {"clears":3,"best_ticks":2160,"best_rank":6,"no_hit":true,"parry_master":true}
		arena.tower_meta.boss_records["shogun"] = {"clears":2,"best_ticks":2640,"best_rank":5,"no_hit":true,"parry_master":false}
		arena.tower_meta.boss_records["dragon"] = {"clears":1,"best_ticks":3120,"best_rank":4,"no_hit":false,"parry_master":true}
		arena.select_encounter(arena.Duel.KNIGHT)
		arena.mode = "title"
		arena.hud.lobby_tab = 0
		for _i in 8: arena.refresh(0.02,false)
		tiles_d.append(await _grab(root,960,540))
		# Tile 2: 10-Card Roguelike Tower Blessing Screen (showing new Elemental Blessings!)
		arena.tower.start_run(604)
		arena.tower.picking_card = true
		arena.tower.current_choices.assign([arena.tower.CARDS[6],arena.tower.CARDS[7],arena.tower.CARDS[9]])
		arena.duel.outcome = "won"
		arena.mode = "result"
		for _i in 4: arena.refresh(0.02,false)
		tiles_d.append(await _grab(root,960,540))
		arena.tower.stop_run()
		# Tile 3: Live Battle Photo Mode [F11] (Frozen Mid-Skill + Dutch Angle + Cinema HUD Bar)
		_start_clean(arena,arena.Duel.ARCHON,false)
		arena.duel.phase = 2
		arena.fx.spectacle.on_event({"id":"tech_smite","pos":arena.duel.boss,"dir":Vector3(0,0,-1)},arena.duel)
		for _i in 8:
			arena.time += 0.025
			arena.fx.spectacle.advance(0.025)
			arena.refresh(0.025,false)
		arena.toggle_battle_photo_mode()
		arena.photo_focus_idx = 1
		arena.photo_yaw = 0.72
		arena.photo_pitch = 0.14
		arena.photo_dist = 6.2
		arena.photo_fov = 42.0
		arena.photo_roll = -0.14
		arena._apply_photo_filter(3) # Anime Pop
		arena.cam.follow_photo_mode(0.0,arena._photo_focus_point(),arena.photo_yaw,arena.photo_pitch,arena.photo_dist,arena.photo_fov,arena.photo_roll,true)
		arena.hud.queue_redraw()
		tiles_d.append(await _grab(root,960,540))
		# Tile 4: Live Battle Photo Mode — Noir Nhật Thực Filter (HUD hidden for clean shot!)
		arena._apply_photo_filter(4)
		arena.photo_yaw = -0.64
		arena.photo_pitch = 0.08
		arena.photo_dist = 5.4
		arena.photo_roll = 0.12
		arena.photo_hide_hud = true
		arena.cam.follow_photo_mode(0.0,arena._photo_focus_point(),arena.photo_yaw,arena.photo_pitch,arena.photo_dist,arena.photo_fov,arena.photo_roll,true)
		arena.hud.queue_redraw()
		tiles_d.append(await _grab(root,960,540))
		arena.toggle_battle_photo_mode()
		_save_grid(tiles_d,2,2,960,540,"res://art_source/report_shots/step_10_6d_records_photo.png")

	arena.sound.silence()
	arena.queue_free()
	await process_frame
	await process_frame
	await process_frame
	quit(0)
