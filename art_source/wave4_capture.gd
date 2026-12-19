extends SceneTree

# Vulkan 6-Tile Visual Audit for Phase 4 (Waves 4A + 4B + 4C)
# Captures 6 real rendered 1280x720 scenes into art_source/Wave4_Visual_Audit.png:
#  1. Lobby Wave 4C: Custom 3-VRM Squad Selector + Tower Records + Prismatic Legendary Weapon Aura
#  2. Wave 4A Ult Ref #5: Băng Nguyệt [Q] Ultimate Cut 2 before Colossal Silver-Blue Full Moon + PostFX
#  3. Wave 4B Sculpted Sky Wyvern 3D: 13.5m Rigged Storm Dragon in Volcanic Crater
#  4. Wave 4B Sculpted Arachnid 3D: Rigged 8-Leg Crystal Spider with 8 Glowing Eyes
#  5. Wave 4B Sculpted Eldritch 3D + Phase-II Arena Rupture: Ophanim Boss + Cracked Magma/Crystal Floor + Levitating Shards
#  6. Wave 4C Endless Tower Victory Screen: 5/5 Victory + Newly Unlocked Aura + [E] Endless Floor 6+ Button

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
	arena.profile.hero_id = 4 # Băng Nguyệt
	arena.profile.weapon_choice = 0
	arena.profile.arena_scale_idx = 1 # 24m wide arena
	# In-memory preview of Wave 4C progression (does not overwrite user's tower_meta.cfg!)
	arena.tower_meta.best_floor = 7
	arena.tower_meta.best_5f_ticks = 9840
	arena.tower_meta.best_style_idx = 6
	arena.tower_meta.equipped_aura = 4 # Chí Tôn Nhật Thực (Prismatic)
	arena.squad.set_custom_squad([4,5,2])
	arena.hero.weapon_aura_id = 4
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.stage.sync_custom_map(arena.assets,0,"knight")
	arena.refresh(0.016,true)
	await process_frame
	await process_frame

	var tiles:Array[Image] = []

	# Tile 1: Wave 4C Lobby (Custom 3-VRM Squad + Tower Records + Prismatic Weapon Aura)
	arena.mode = "title"
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 2: Wave 4A Hero 4 (Băng Nguyệt) [Q] Ultimate Cut 2 before Colossal Full Moon (Ref #5!)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.show_intro = false
	arena.entrance.clear()
	arena.duel.hero_id = 4
	arena.duel.hero = Vector3(0,0,2.0)
	arena.duel.boss = Vector3(0,0,-5.5)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.action = "totality"
	arena.duel.age = 14
	arena.ult_cam_t = arena.ult_cam_max * 0.46 # u = 0.54 -> Cut 2 heroic full-body + Colossal Moon!
	arena.ult_director.start_ult(4,arena.ult_cam_max)
	arena.post_fx.enabled = true
	arena.post_fx.pulse_speedlines(0.42,Color("5ef4ff"))
	arena.post_fx.pulse_chromatic(0.26,Color("5ef4ff"),0.10)
	arena.post_fx.set_dof_target(0.28)
	arena.post_fx.advance(0.016,true)
	for _k in 16:
		arena.refresh(0.032,false)
	tiles.append(await _grab_tile(root))
	arena.ult_cam_t = 0.0
	arena.ult_director.stop_ult()
	arena.post_fx.reset_fx()

	# Tile 3: Wave 4B Sculpted Sky Wyvern 3D (sky_wyvern.glb, 15 bones)
	arena.select_encounter(arena.Duel.SKY_WYVERN)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,7.2)
	arena.duel.boss = Vector3(0,0,-2.0)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.face = Vector3(0.32,0,0.95).normalized()
	arena.time = 1.6
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 4: Wave 4B Sculpted Arachnid 3D (arachnid.glb, 29 bones incl. 8 articulated legs)
	arena.select_encounter(arena.Duel.ARACHNID)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,5.2)
	arena.duel.boss = Vector3(0,0,-1.8)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.face = Vector3(-0.24,0,0.97).normalized()
	arena.duel.phase = 2
	arena.time = 2.2
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 5: Wave 4B Sculpted Eldritch 3D (30 bones) + Phase-II Arena Transformation (Cracked Floor + Levitating Shards!)
	arena.select_encounter(arena.Duel.ELDRITCH)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,6.5)
	arena.duel.boss = Vector3(0,0,-2.2)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.face = Vector3(0.18,0,0.98).normalized()
	arena.duel.phase = 2
	arena.tower.active = true
	arena.tower.endless = true
	arena.tower.floor_idx = 6 # Endless Floor 7!
	arena.stage.phase2_fx.intensity = 1.0
	arena.time = 3.5
	arena.refresh(0.05,true)
	tiles.append(await _grab_tile(root))

	# Tile 6: Wave 4C Endless Tower Victory Screen (5/5 Clear + Unlocked Aura + [E] Endless Floor 6+)
	arena.tower.start_run(999)
	for _fl in 4:
		arena.tower.on_floor_cleared(1800,3,6)
		arena.tower.pick_card(0)
	arena.tower.on_floor_cleared(2100,4,6)
	arena.tower.new_aura_unlocks.assign(["Băng Nguyệt Tinh Vân"])
	arena.duel.outcome = "won"
	arena.mode = "result"
	arena.hud.queue_redraw()
	tiles.append(await _grab_tile(root))

	# Stitch 3x2 grid (1920x720)
	var sheet := Image.create(1920,720,false,Image.FORMAT_RGBA8)
	for i in tiles.size():
		var col := i % 3
		var row := i / 3
		sheet.blit_rect(tiles[i],Rect2i(0,0,640,360),Vector2i(col * 640,row * 360))
	var out_p := ProjectSettings.globalize_path("res://art_source/Wave4_Visual_Audit.png")
	sheet.save_png(out_p)
	print("WAVE4_CAPTURE_OK path=%s size=%dx%d" % [out_p,sheet.get_width(),sheet.get_height()])

	arena.queue_free()
	await process_frame
	await process_frame
	quit(0)
