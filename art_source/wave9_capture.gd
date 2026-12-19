extends SceneTree

# Wave-9 Visual Verification Capture (Vulkan RTX 4050)
# Produces 2 crisp 1920x1080 2x2 contact sheets:
#   - art_source/report_shots/step_16_9ac_dark_hero_boss_floor.png
#   - art_source/report_shots/step_17_9bd_ribbon_vfx_parrychain.png

func _initialize():
	call_deferred("run")

func _wait_frames(n:=4):
	for i in n:
		await process_frame

func _prep_combat(arena):
	arena.mode = "play"
	arena.focused = true
	if arena.entrance:
		arena.entrance.clear()

func _step_fx(arena,frames:=10,dt:=0.016):
	for i in frames:
		if arena.entrance and arena.entrance.active:
			arena.entrance.clear()
		arena.fx.spectacle.advance(dt)
		arena.refresh(dt,false)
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

func run():
	var arena = load("res://game/arena.tscn").instantiate()
	arena.profile.deck = [29,30,31,32]
	arena.profile.fierce_mode = true
	arena.profile.hero_id = 5 # Viêm Vương — formerly white school shirt! Now Dark-Fantasy mantle & graded cloth!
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
	var tiles16:Array = []

	# Tile 1: Placeholder (overwritten by real exported .exe Lobby screenshot via Python PIL!)
	arena.mode = "title"
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.refresh(0,true)
	await _wait_frames(4)
	tiles16.append(_snap_tile(vp))

	# Tile 2: 9C Storm Dragon with clean organic dark scales (ZERO glowing cyan wireframe grid!)
	arena.select_encounter(arena.Duel.STORM)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,6.2)
	arena.duel.boss = Vector3(0.0,0.0,-3.2)
	arena.duel.state = "approach"; arena.duel.left = 40; arena.duel.duration = 40
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	await _step_fx(arena,8,0.018)
	tiles16.append(_snap_tile(vp))

	# Tile 3: 9A Close-up Hero Dark-Fantasy Mantle, Pauldrons & Graded Cloth
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.mode = "title"
	arena.handle(KEY_I) # 360 Showcase Inspect camera
	arena.inspect_yaw = 2.65
	arena.inspect_pitch = 0.20
	arena.inspect_dist = 2.25
	arena.refresh(0.0,true)
	await _wait_frames(8)
	tiles16.append(_snap_tile(vp))
	arena.handle(KEY_I)

	# Tile 4: 9C Clean Titan PBR (zero noisy dots) & matte non-blownout center floor
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.2)
	arena.duel.boss = Vector3(0.0,0.0,-3.4)
	arena.duel.state = "approach"; arena.duel.left = 40; arena.duel.duration = 40
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	await _step_fx(arena,8,0.018)
	tiles16.append(_snap_tile(vp))

	_compose_sheet(tiles16,"res://art_source/report_shots/step_16_9ac_dark_hero_boss_floor.png")

	var tiles17:Array = []

	# Tile 1: 9B Curved Tapered Ink-Edge Omni-Cut Ribbons (Gatling Rush)
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,3.4)
	arena.duel.boss = Vector3(0.0,0.0,-2.0)
	arena.duel.state = "recover"; arena.duel.left = 80; arena.duel.duration = 80
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_omni_cuts(arena.duel.boss,Color("ff2e56"),0.62)
	await _step_fx(arena,10,0.018)
	tiles17.append(_snap_tile(vp))

	# Tile 2: 9B Jagged Ground Shock Rings + 8 Real Zig-Zag Lightning Bolts
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,4.2)
	arena.duel.boss = Vector3(0.0,0.0,-2.8)
	arena.duel.state = "recover"; arena.duel.left = 80; arena.duel.duration = 80
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_ground_shock(arena.duel.boss,Color("df1030"),Color("ffd068"),0.82)
	await _step_fx(arena,12,0.018)
	tiles17.append(_snap_tile(vp))

	# Tile 3: 9B Ink-Edge Victory Finisher Curved X-Slash (zero white blowout!)
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,3.4)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.duel.outcome = "won"; arena.duel.bhp = 0
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.trigger_victory_shatter(arena.duel.boss,arena.duel.hero,Color("ff2e56"))
	await _step_fx(arena,10,0.018)
	tiles17.append(_snap_tile(vp))

	# Tile 4: 9D Rhythmic Parry Chain x2 Close-Up on Shogun
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,1.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.0)
	arena.duel.move = "return"
	arena.duel.action = "parry"; arena.duel.parry_open = true; arena.duel.age = 4; arena.duel.parry_chain = 2
	arena.duel.state = "wind"; arena.duel.left = 8; arena.duel.duration = 20
	arena.refresh(0.0,true)
	var mp := Vector3(0.0,1.2,0.1)
	arena.cam.trigger_parry_snap(mp,1.0)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.on_event({"id":"parry_spark","pos":mp,"dir":Vector3.FORWARD},arena.duel)
	arena.hud.push_floater(mp + Vector3.UP * 0.45,"LIÊN PHẢN ×2!",arena.hud.CYAN,true)
	await _step_fx(arena,8,0.018)
	tiles17.append(_snap_tile(vp))

	_compose_sheet(tiles17,"res://art_source/report_shots/step_17_9bd_ribbon_vfx_parrychain.png")

	arena.sound.silence()
	arena.queue_free()
	await _wait_frames(3)
	print("WAVE_9_CAPTURE_DONE")
	quit(0)
