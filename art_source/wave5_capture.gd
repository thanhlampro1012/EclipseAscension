extends SceneTree

# Vulkan 6-Tile Visual Audit for Big Update ECLIPSE 2.0 (Phase 5: Waves 5A + 5B + 5C)
# Captures 6 real rendered 1280x720 scenes into art_source/Wave5_Visual_Audit.png:
#  1. Lobby ECLIPSE 2.0: Tower + 3-VRM Squad + Weapon Aura + 3-Slot Eclipse Relics + Boss Modifiers
#  2. Wave 5A + 5C Live Combat: 3-VRM Joint Assist Burst (all 3 VRM heroes fighting simultaneously!) + Matrix Slow-Mo + Live DPS Meter
#  3. Wave 5B Bespoke Boss & Map: Crimson Shogun (shogun.glb) in Blood-Moon Sakura Shrine (map_1.glb)
#  4. Wave 5B Ref #6 Boss: Antler-Storm Warlord Kirin (kirin.glb) on Snow Lightning Summit (map_6.glb)
#  5. Wave 5B Empress & Core Break: Sculpted Mirror Empress (empress.glb) in Astral Mirror Tower (map_2.glb) + Boss Phase-II Weak Core
#  6. Wave 5A Studio 360 Pro ([I]): Close-up VRM Portrait with Colossal Full Moon Backdrop, Rim Light & Pro Studio HUD

const ArenaScene = preload("res://game/arena.tscn")

func _grab_tile(vp:Viewport) -> Image:
	await process_frame
	await process_frame
	await process_frame
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(640,360,Image.INTERPOLATE_LANCZOS)
	return img

func _init():
	call_deferred("_run")

func _run():
	var arena := ArenaScene.instantiate()
	root.add_child(arena)
	arena.live_wide_default = true
	arena.assets.scan(true,true)
	arena.sound.assets = arena.assets
	arena.sound.reload_custom_audio()
	arena.profile.hero_id = 0
	arena.profile.weapon_choice = 0
	arena.profile.arena_scale_idx = 1 # 24m wide arena
	# In-memory Wave-5C preview state (never overwrites user's tower_meta.cfg!)
	arena.tower_meta.best_floor = 10
	arena.tower_meta.best_5f_ticks = 9240
	arena.tower_meta.best_style_idx = 6
	arena.tower_meta.equipped_aura = 4
	arena.tower_meta.equipped_relics.assign([1,9,12])
	arena.tower_meta.mod_hyper = true
	arena.tower_meta.mod_phase2 = true
	arena.tower_meta.mod_no_heal = false
	arena.squad.set_custom_squad([0,5,2])
	arena.hero.weapon_aura_id = 4
	arena.select_encounter(arena.Duel.CONSTRUCT) # Shows Daytime Maple Courtyard (map_4.glb!) right in Lobby!
	arena.stage.sync_custom_map(arena.assets,4,"construct")
	arena.refresh(0.016,true)
	await process_frame
	await process_frame

	var tiles:Array[Image] = []

	# Tile 1: Wave 5C Lobby (Daytime Scarlet Maple Courtyard map_4.glb + Relics + Modifiers + Squad + Aura!)
	arena.mode = "title"
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 2: Wave 5A 3-VRM Joint Assist Burst + Matrix Slow-Mo + Wave 5C Live DPS Training Lab!
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true) # Training mode shows Live DPS Meter & Input History Strip!
	arena.intro_timer = 0.0
	arena.show_intro = false
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,3.2)
	arena.duel.boss = Vector3(0,0,-2.0)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.action = "light3"
	arena.duel.age = 8
	arena.synergy.add_gauge(100.0)
	arena.trigger_joint_burst()
	arena.synergy.trigger_matrix(0.7)
	arena.synergy.advance(0.32,arena.duel,2.5,true)
	arena.post_fx.enabled = true
	arena.post_fx.set_matrix_target(1.0)
	arena.post_fx.advance(0.25,true)
	arena.training_lab.record_input("J",Color.WHITE)
	arena.training_lab.record_input("SPACE",Color("79f4f5"))
	arena.training_lab.record_input("C:ĐỔI",Color("ff7a42"))
	arena.training_lab.record_input("G:HỢP",Color("f6ca85"))
	arena.training_lab.record_hit(54,"LIGHT3")
	arena.training_lab.record_hit(98,"TAN CHẢY")
	arena.training_lab.record_hit(112,"HỢP KÍCH 3 VRM")
	arena.training_lab.advance(1.2)
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))
	arena.synergy.reset_combat()
	arena.post_fx.reset_fx()

	# Tile 3: Wave 5B Crimson Shogun (shogun.glb) in Blood-Moon Sakura Shrine (map_1.glb)!
	arena.tower_meta.mod_phase2 = false
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.show_intro = false
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,4.2)
	arena.duel.boss = Vector3(0,0,-1.8)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.face = Vector3(0.18,0,0.98).normalized()
	arena.time = 1.8
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 4: Wave 5B Ref #6 Kirin Antler-Storm Warlord (kirin.glb) on Snow Lightning Summit (map_6.glb)!
	arena.select_encounter(arena.Duel.KIRIN)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.show_intro = false
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,4.4)
	arena.duel.boss = Vector3(0,0,-1.6)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.face = Vector3(-0.20,0,0.98).normalized()
	arena.duel.phase = 2
	arena.time = 2.4
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 5: Wave 5B Sculpted Mirror Empress (empress.glb) in Astral Mirror Tower (map_2.glb) + Boss Core Break!
	arena.select_encounter(arena.Duel.EMPRESS)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.show_intro = false
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,4.8)
	arena.duel.boss = Vector3(0,0,-1.8)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.face = Vector3(0.12,0,0.99).normalized()
	arena.duel.phase = 2
	arena.duel.state = "wind"
	arena.duel.move = "prism"
	arena.duel.left = 18
	arena.synergy.core_cd = 0.0
	arena.synergy.advance(0.05,arena.duel,3.2,true)
	arena.time = 3.2
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))
	arena.synergy.reset_combat()

	# Tile 6: Wave 5A Studio 360 Pro ([I]) — Close-up VRM with Colossal Full Moon Backdrop & Cyan Rim Light!
	arena.mode = "title"
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.profile.hero_id = 4
	arena.apply_player_loadout()
	arena.inspect_mode = true
	arena.inspect_yaw = PI + 0.25
	arena.inspect_pitch = 0.08
	arena.inspect_dist = 2.05
	arena.inspect_pose = 0
	arena.inspect_expr = 1 # Smirk
	arena.inspect_light = 3 # Cyber Cyan Rim
	arena.inspect_backdrop = 1 # Full Moon Ref #5
	arena.inspect_weather = true
	arena.post_fx.enabled = true
	arena.post_fx.set_dof_target(0.65)
	arena.post_fx.advance(0.3,true)
	for _k in 8:
		arena.refresh(0.032,false)
	tiles.append(await _grab_tile(root))

	# Stitch 3x2 grid (1920x720)
	var sheet := Image.create(1920,720,false,Image.FORMAT_RGBA8)
	for i in tiles.size():
		var col := i % 3
		var row := i / 3
		sheet.blit_rect(tiles[i],Rect2i(0,0,640,360),Vector2i(col * 640,row * 360))
	var out_p := ProjectSettings.globalize_path("res://art_source/Wave5_Visual_Audit.png")
	sheet.save_png(out_p)
	print("WAVE5_CAPTURE_OK path=%s size=%dx%d" % [out_p,sheet.get_width(),sheet.get_height()])

	arena.queue_free()
	await process_frame
	await process_frame
	quit(0)
