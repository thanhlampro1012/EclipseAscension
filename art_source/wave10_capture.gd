extends SceneTree

# Wave-10 Visual Verification Capture (Vulkan RTX 4050)
# Produces 2 crisp 1920x1080 2x2 contact sheets:
#   - art_source/report_shots/step_18_10ab_clean_hud_3d_crater_depth.png
#   - art_source/report_shots/step_19_10cde_elem_vfx_cam_sleeves.png

func _initialize():
	call_deferred("run")

func _wait_frames(n:=4):
	for i in n:
		await process_frame

func _prep_combat(arena):
	arena.mode = "play"
	arena.focused = true
	arena.hud.show_onboarding = false
	if arena.entrance:
		arena.entrance.clear()

func _step_fx(arena,frames:=10,dt:=0.016):
	for i in frames:
		arena.mode = "play"
		arena.focused = true
		if arena.entrance and arena.entrance.active:
			arena.entrance.clear()
		arena.fx.spectacle.advance(dt)
		arena.fx.destruction.advance(dt)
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
	arena.profile.deck = [13,14,15,22]
	arena.profile.fierce_mode = true
	arena.profile.hero_id = 5 # Viêm Vương — test sleeves & dark-fantasy mantle!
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
	var tiles18:Array = []

	# Tile 1: 10A Clean Normal Combat HUD (no Live DPS even with stats=true, 1-line translucent subtitle)
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(false,2088)
	arena.stats = true
	arena.hud.trigger_dialogue("HUYẾT TƯỚNG QUÂN","KHAI TRẬN","Hãy xem ngươi chịu được bao nhiêu nhịp đao.",true,2.2)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.duel.hero = Vector3(0.0,0.0,4.6)
	arena.duel.boss = Vector3(0.0,0.0,-2.4)
	arena.duel.state = "approach"; arena.duel.left = 40; arena.duel.duration = 40
	await _step_fx(arena,8,0.018)
	arena.mode = "play"
	arena.stats = false
	tiles18.append(_snap_tile(vp))

	# Tile 2: 10B Raised 3D Shattered Stone Crater + Glowing 3D Magma/Void Veins
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(false,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(1.8,0.0,4.6)
	arena.duel.boss = Vector3(-0.6,0.0,-3.2)
	arena.fx.destruction.clear()
	arena.fx.destruction.add_crater(Vector3(0.0,0.0,0.4),3.2,"fire",arena.duel.radius)
	arena.fx.destruction.add_crater(Vector3(-2.6,0.0,-1.8),2.6,"void",arena.duel.radius)
	arena.cam.position = Vector3(3.4,2.8,6.2)
	arena.cam.fov = 52.0
	arena.cam.look_at(Vector3(-0.4,0.35,0.0),Vector3.UP)
	for i in 12:
		arena.mode = "play"
		arena.fx.destruction.advance(0.025)
		await process_frame
	tiles18.append(_snap_tile(vp))

	# Tile 3: 10B Wet Reflective Stone Puddles + Atmospheric Mist Layers + Outer Ruin Silhouettes
	arena.select_encounter(arena.Duel.EMPRESS)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.stage.set_floor_radius(28.0)
	arena.stage.is_low = false; arena.stage.is_reduced = false
	arena.duel.hero = Vector3(0.0,0.0,8.0)
	arena.duel.boss = Vector3(0.0,0.0,-6.0)
	arena.fx.destruction.clear()
	arena.cam.position = Vector3(12.5,3.2,16.0)
	arena.cam.fov = 58.0
	arena.cam.look_at(Vector3(-2.0,1.6,-8.0),Vector3.UP)
	for i in 8:
		arena.stage.animate(1.5 + float(i) * 0.05,arena.duel)
		await process_frame
	tiles18.append(_snap_tile(vp))

	# Tile 4: 10E Quick Onboarding 3-Card Overlay & Lobby Shards Counter
	arena.mode = "title"
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.tower_meta.eclipse_shards = 620
	arena.hud.show_onboarding = true
	arena.refresh(0.0,true)
	await _wait_frames(6)
	tiles18.append(_snap_tile(vp))
	arena.hud.show_onboarding = false

	_compose_sheet(tiles18,"res://art_source/report_shots/step_18_10ab_clean_hud_3d_crater_depth.png")

	var tiles19:Array = []

	# Tile 1: 10C 3-Ring Concentric Hexagonal Ice Crystal Cluster Emerging from Floor
	arena.select_encounter(arena.Duel.KIRIN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,4.8)
	arena.duel.boss = Vector3(0.0,0.0,-2.0)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.fx.spectacle.spawn_ice_cluster(Vector3(0.0,0.0,-1.8),1.25,1.2)
	arena.cam.position = Vector3(4.2,2.4,5.4)
	arena.cam.fov = 52.0
	arena.cam.look_at(Vector3(0.0,1.2,-1.8),Vector3.UP)
	for i in 18:
		arena.fx.spectacle.advance(0.022)
		await process_frame
	tiles19.append(_snap_tile(vp))

	# Tile 2: 10C Swirling 3D Fire Helix Vortex + Crawling Ground Lightning Arcs
	arena.select_encounter(arena.Duel.STORM)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.6)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_fire_vortex(Vector3(-2.6,0.0,-1.6),Color("fff4b0"),Color("ff4410"),1.2)
	arena.fx.spectacle.spawn_ground_arcs(Vector3(2.4,0.0,-1.6),Color("4eaaff"),Color("f2fbff"),0.9)
	arena.cam.position = Vector3(0.0,3.2,8.4)
	arena.cam.fov = 56.0
	arena.cam.look_at(Vector3(0.0,1.6,-1.6),Vector3.UP)
	for i in 14:
		arena.fx.spectacle.advance(0.022)
		await process_frame
	tiles19.append(_snap_tile(vp))

	# Tile 3: 10D Dynamic Parry-Chain x3 Camera (Beat 2 Whip Sweep framing BOTH fighters + Ground Arcs)
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(false,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,1.4)
	arena.duel.boss = Vector3(0.0,0.0,-1.1)
	arena.duel.action = "parry"; arena.duel.parry_open = true; arena.duel.age = 4
	arena.parry_chain_cam_t = arena.parry_chain_cam_max * 0.52
	arena.cam.calm = false; arena.cam.reduced = false
	var pm := Vector3(0.0,1.25,0.15)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_ground_arcs(pm,Color("ffd052"),Color("fff8e0"),0.65)
	arena.hud.push_floater(pm + Vector3.UP * 0.65,"LIÊN PHẢN ×3 · PHÁ THẾ!",arena.hud.GOLD,true)
	for i in 10:
		arena.mode = "play"
		arena.fx.spectacle.advance(0.018)
		arena.cam.follow_parry_chain_break(arena.duel,0.04,0.44 + float(i) * 0.02)
		arena.hud.advance_floaters(0.016)
		arena.hud.queue_redraw()
		await process_frame
	tiles19.append(_snap_tile(vp))

	# Tile 4: 10D Viêm Vương VRM Close-Up — Dark-Fantasy Sleeves & Mantle Graded, Warm Face Preserved!
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.mode = "title"
	arena.handle(KEY_I)
	arena.inspect_yaw = 2.75
	arena.inspect_pitch = 0.18
	arena.inspect_dist = 2.15
	arena.refresh(0.0,true)
	await _wait_frames(8)
	tiles19.append(_snap_tile(vp))
	arena.handle(KEY_I)

	_compose_sheet(tiles19,"res://art_source/report_shots/step_19_10cde_elem_vfx_cam_sleeves.png")

	arena.sound.silence()
	arena.queue_free()
	await _wait_frames(3)
	print("WAVE_10_CAPTURE_DONE")
	quit(0)
