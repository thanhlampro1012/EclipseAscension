extends SceneTree

# Wave-13 Visual Verification Capture (Vulkan RTX 4050)
# Produces 2 crisp 1920x1080 2x2 contact sheets:
#   - art_source/report_shots/step_24_w13_wukong_combat_hud.png
#   - art_source/report_shots/step_25_w13_lobby_and_menus.png

func _initialize():
	call_deferred("run")

func _wait_frames(n:=4):
	for i in n:
		await process_frame

func _snap_tile(vp:Viewport) -> Image:
	var img := vp.get_texture().get_image()
	img.resize(960,540,Image.INTERPOLATE_LANCZOS)
	return img

func _compose_sheet(tiles:Array,out_path:String):
	var sheet := Image.create(1920,1080,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("050814"))
	var coords := [Vector2i(0,0),Vector2i(960,0),Vector2i(0,540),Vector2i(960,540)]
	for i in mini(4,tiles.size()):
		var t:Image = tiles[i]
		if t.get_format() != Image.FORMAT_RGBA8:
			t.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(t,Rect2i(0,0,960,540),coords[i])
	sheet.save_png(out_path)
	print("SAVED_SHEET ",out_path," size=",FileAccess.get_file_as_bytes(out_path).size())

func _step_play(arena,frames:=6,dt:=0.016):
	for i in frames:
		arena.mode = "play"; arena.focused = true
		if arena.entrance and arena.entrance.active: arena.entrance.clear()
		arena.fx.spectacle.advance(dt)
		arena.hud.advance_floaters(dt)
		arena.hud.queue_redraw()
		await process_frame

func _step_title(arena,panel:String,frames:=6):
	arena.mode = "title"; arena.focused = true
	arena.hud.show_onboarding = false
	arena.hud.lobby_panel = panel
	arena.hud.lobby_panel_t = 1.0
	arena.hud.boss_slide_t = 1.0
	arena.hud.tab_slide_t = 1.0
	for i in frames:
		arena.mode = "title"; arena.focused = true
		arena.hud.lobby_panel = panel
		arena.hud.advance_floaters(0.016)
		arena.hud.queue_redraw()
		await process_frame

func run():
	var arena = load("res://game/arena.tscn").instantiate()
	arena.profile.deck = [13,14,15,21]
	arena.profile.fierce_mode = true
	arena.profile.hero_id = 5
	root.add_child(arena)
	arena.live_wide_default = true
	arena.focused = true
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.assets.scan(true)
	arena.apply_player_loadout()
	arena.stage.set_floor_radius(arena.active_arena_radius(arena.duel.encounter))
	await _wait_frames(6)

	var vp := root
	var tiles24:Array = []

	# Tile 1: Wukong Minimalist Combat HUD — Active Duel on Blood-Moon Shrine (clean open center!)
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(false,2088)
	arena.hud.show_onboarding = false
	arena.duel.hero = Vector3(0.0,0.0,2.8)
	arena.duel.boss = Vector3(0.0,0.0,-2.0)
	arena.duel.hp = 82; arena.duel.energy = 64; arena.duel.bhp = 780; arena.duel.stagger = 42
	arena.duel.locked = true
	arena.duel.state = "approach"; arena.duel.left = 30; arena.duel.duration = 30
	arena.cam.calm = false; arena.cam.reduced = false
	arena.cam.follow(arena.duel,0.016,false,true)
	await _step_play(arena,8)
	tiles24.append(_snap_tile(vp))

	# Tile 2: Boss Attack Telegraph + Stagger + Floating Damage Numbers + Style Rank (SS)
	arena.duel.bhp = 540; arena.duel.stagger = 68; arena.duel.state = "wind"; arena.duel.left = 14; arena.duel.duration = 28
	arena.duel.move = "cleave"; arena.duel.combo_hits = 17; arena.style_rank.score = 180.0
	arena.hud.boss_hp_trail = 0.65; arena.hud.push_floater(Vector3(0.0,1.6,-2.0),"1840!",arena.hud.GOLD,true)
	arena.hud.trigger_dialogue("VIÊM VƯƠNG","HUYẾT NGUYỆT","Phản chuẩn nhịp — cắt đứt đường kiếm!",false,2.0)
	await _step_play(arena,8)
	tiles24.append(_snap_tile(vp))

	# Tile 3: Full 100% Ultimate [Q] Ready + Borrowed Echo Seal [E] Active + Joint Burst [G] Ready
	arena.duel.energy = 100; arena.duel.echoes.clear(); arena.duel.echoes.append("cleave")
	arena.synergy.gauge = 100.0; arena.duel.state = "recover"; arena.duel.hp = 26; arena.hud.hero_hp_trail = 0.54
	await _step_play(arena,8)
	tiles24.append(_snap_tile(vp))

	# Tile 4: Active Fire Vortex VFX + Phase II Boss Bar + Clean Unobstructed Viewport
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(false,2088)
	arena.hud.show_onboarding = false
	arena.duel.hero = Vector3(0.0,0.0,4.8); arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.duel.phase = 2; arena.duel.bhp = 890; arena.duel.stagger = 55; arena.duel.energy = 45
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_fire_vortex(Vector3(0.0,0.0,-1.8),Color("ffb838"),Color("e82406"),1.15)
	arena.cam.position = Vector3(4.2,2.6,6.4); arena.cam.fov = 54.0; arena.cam.look_at(Vector3(0.0,2.0,-1.8),Vector3.UP)
	await _step_play(arena,12,0.020)
	tiles24.append(_snap_tile(vp))

	_compose_sheet(tiles24,"res://art_source/report_shots/step_24_w13_wukong_combat_hud.png")

	var tiles25:Array = []

	# Tile 1: Default Cinematic 3D Sảnh Chờ (>85% clear 3D Hero + Boss + PBR Arena!)
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.fx.spectacle.clear()
	arena.post_fx.reset_fx()
	arena.cam.follow(arena.duel,0.016,true,true)
	await _step_title(arena,"none",8)
	tiles25.append(_snap_tile(vp))

	# Tile 2: Menu Chọn 15 Boss & Đấu Trường ("bosses")
	await _step_title(arena,"bosses",6)
	tiles25.append(_snap_tile(vp))

	# Tile 3: Menu Nhân Vật, Vũ Khí, Tổ Đội & Di Vật ("loadout")
	arena.hud.lobby_tab = 1
	await _step_title(arena,"loadout",6)
	tiles25.append(_snap_tile(vp))

	# Tile 4: Menu Sảnh Toàn Diện ("menu")
	await _step_title(arena,"menu",6)
	tiles25.append(_snap_tile(vp))

	_compose_sheet(tiles25,"res://art_source/report_shots/step_25_w13_lobby_and_menus.png")

	arena.sound.silence()
	arena.queue_free()
	await process_frame
	await process_frame
	quit(0)
