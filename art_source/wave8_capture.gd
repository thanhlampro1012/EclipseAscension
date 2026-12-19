extends SceneTree

# Wave-8 Visual Verification Capture (Vulkan RTX 4050)
# Captures 2 crisp 2x2 1920x1080 contact sheets:
#   - art_source/report_shots/step_14_8ab_clean_skills.png  (8A/8B Ink VFX & 4 SHONEN_DECK Skills)
#   - art_source/report_shots/step_15_8cde_boss_cinema.png  (8C/8D/8E Boss Anims, Dark Cinematic, Parry Clash & Finisher)

func _initialize():
	call_deferred("run")

func _wait_frames(n:=4):
	for i in n:
		await process_frame

func _snap_tile(vp:Viewport,label_txt:String,sub_txt:String) -> Image:
	var img := vp.get_texture().get_image()
	img.resize(960,540,Image.INTERPOLATE_LANCZOS)
	return img

func _compose_sheet(tiles:Array,labels:Array,out_path:String):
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

func _prep_combat(arena):
	arena.mode = "play"
	arena.focused = true
	if arena.entrance:
		arena.entrance.clear()
	arena.hud.banner_t = 0.0

func _step_fx(arena,frames:=10,dt:=0.016):
	for i in frames:
		if arena.entrance and arena.entrance.active:
			arena.entrance.clear()
		arena.fx.spectacle.advance(dt)
		arena.refresh(dt,false)
		await process_frame

func run():
	var arena = load("res://game/arena.tscn").instantiate()
	arena.profile.deck = [29,30,31,32]
	arena.profile.fierce_mode = true
	arena.profile.hero_id = 0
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
	var tiles14:Array = []

	# Tile 1: 8A+8B Gatling Rush -> 7-Angle Ink-Edge Omni-Cut Barrage (zero blinding white-out!)
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.tech.equip([29,30,31,32])
	arena.duel.hero = Vector3(0.0,0.0,3.2)
	arena.duel.boss = Vector3(0.0,0.0,-2.0)
	arena.duel.state = "recover"; arena.duel.left = 80; arena.duel.duration = 80
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_omni_cuts(arena.duel.boss,Color("ff2e56"),0.62)
	arena.fx.spectacle.spawn_flash(arena.duel.boss,Color("ff3e58"),2.4,0.28)
	await _step_fx(arena,10,0.018)
	tiles14.append(_snap_tile(vp,"8A: Omni-Cut",""))

	# Tile 2: 8A+8B Haki Conqueror -> Crisp Low Ground Shock Ring + Black-Red Lightning (Boss clearly visible!)
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,3.6)
	arena.duel.boss = Vector3(0.0,0.0,-3.2)
	arena.duel.state = "recover"; arena.duel.left = 80; arena.duel.duration = 80
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_ground_shock(arena.duel.boss,Color("df1030"),Color("ffd068"),0.82)
	arena.fx.spectacle.spawn_flash(arena.duel.boss,Color("e81838"),3.0,0.34)
	await _step_fx(arena,14,0.018)
	tiles14.append(_snap_tile(vp,"8A: Ground Shock",""))

	# Tile 3: 8A+8B String Tempest -> 8-Anchor Converging Razor Tether Web
	arena.select_encounter(arena.Duel.DUELIST)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,4.6)
	arena.duel.boss = Vector3(0.0,0.0,-2.4)
	arena.duel.state = "recover"; arena.duel.left = 80; arena.duel.duration = 80
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_tether_web(arena.duel.boss,Color("ff2058"),Color("ffe070"),0.78)
	arena.fx.spectacle.spawn_flash(arena.duel.boss,Color("ff285c"),2.3,0.28)
	await _step_fx(arena,10,0.018)
	tiles14.append(_snap_tile(vp,"8A: Tether Web",""))

	# Tile 4: 8A+8B King Slam -> Ground Shock + Cascading Obsidian Spires
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,4.4)
	arena.duel.boss = Vector3(0.0,0.0,-3.2)
	arena.duel.state = "recover"; arena.duel.left = 80; arena.duel.duration = 80
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_ground_shock(arena.duel.boss,Color("ff2238"),Color("ffd448"),0.82)
	arena.fx.spectacle.spawn_cascading_spires(arena.duel.hero,arena.duel.boss,Color("1e0d12"),Color("ff2838"),1.02)
	await _step_fx(arena,14,0.018)
	tiles14.append(_snap_tile(vp,"8A: King Slam",""))

	_compose_sheet(tiles14,[],"res://art_source/report_shots/step_14_8ab_clean_skills.png")

	var tiles15:Array = []

	# Tile 1: Placeholder (replaced with real exported .exe Lobby screenshot via Python PIL!)
	arena.mode = "title"
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.refresh(0,true)
	await _wait_frames(4)
	tiles15.append(_snap_tile(vp,"8E: Lobby",""))

	# Tile 2: 8E Storm Dragon with bespoke storm.glb + clamped emissive scales + Dark Cinematic lighting
	arena.select_encounter(arena.Duel.STORM)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,6.2)
	arena.duel.boss = Vector3(0.0,0.0,-3.6)
	arena.duel.state = "approach"; arena.duel.left = 40; arena.duel.duration = 40
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	await _step_fx(arena,8,0.018)
	tiles15.append(_snap_tile(vp,"8E: Storm Dragon",""))

	# Tile 3: 8D Parry Micro-Zoom Snap + Crisp Astral Chain Spark Starburst
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,1.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.0)
	arena.duel.move = "cleave"
	arena.duel.action = "parry"; arena.duel.parry_open = true; arena.duel.age = 4
	arena.duel.state = "wind"; arena.duel.left = 8; arena.duel.duration = 20
	arena.refresh(0.0,true)
	var mid_p := Vector3(0.0,1.2,0.1)
	arena.cam.trigger_parry_snap(mid_p,1.0)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.on_event({"id":"parry_spark","pos":mid_p,"dir":Vector3.FORWARD},arena.duel)
	await _step_fx(arena,8,0.018)
	tiles15.append(_snap_tile(vp,"8D: Parry Snap",""))

	# Tile 4: 8C+8D Victory Finisher Shatter + boss_defeat kneel
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,3.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.duel.outcome = "won"
	arena.duel.bhp = 0
	arena.refresh(0.0,true)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.trigger_victory_shatter(arena.duel.boss,arena.duel.hero,Color("ff2e56"))
	await _step_fx(arena,12,0.018)
	tiles15.append(_snap_tile(vp,"8D: Victory Finisher",""))

	_compose_sheet(tiles15,[],"res://art_source/report_shots/step_15_8cde_boss_cinema.png")

	arena.sound.silence()
	arena.queue_free()
	await _wait_frames(3)
	print("WAVE_8_CAPTURE_DONE")
	quit(0)
