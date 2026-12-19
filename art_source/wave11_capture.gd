extends SceneTree

# Wave-11 Visual Verification Capture (Vulkan RTX 4050)
# Produces 2 crisp 1920x1080 2x2 contact sheets:
#   - art_source/report_shots/step_20_11abde_pbr_lighting_camera.png
#   - art_source/report_shots/step_21_11c_gpu_vfx_distortion.png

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
	arena.profile.hero_id = 5 # Viêm Vương — inspect charcoal-indigo cloth + fabric/metal detail normals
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
	var tiles20:Array = []

	# Tile 1: 11B+11D+11E Blood-Moon Shrine (Shogun) — dark wet PBR japanese stone floor, 3-point rim, tight melee camera!
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(false,2088)
	_prep_combat(arena)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.duel.hero = Vector3(0.0,0.0,2.8)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.duel.locked = true
	arena.duel.state = "approach"; arena.duel.left = 40; arena.duel.duration = 40
	arena.cam.calm = false; arena.cam.reduced = false
	arena.cam.follow(arena.duel,0.016,false,true)
	await _step_fx(arena,10,0.016)
	tiles20.append(_snap_tile(vp))

	# Tile 2: 11B 3D Crater with real Poly Haven dark_rock PBR albedo/normal/roughness/AO + rim light
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(false,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(1.8,0.0,4.6)
	arena.duel.boss = Vector3(-0.6,0.0,-3.2)
	arena.fx.destruction.clear()
	arena.fx.destruction.add_crater(Vector3(0.0,0.0,0.4),3.2,"fire",arena.duel.radius)
	arena.fx.destruction.add_crater(Vector3(-2.6,0.0,-1.8),2.6,"void",arena.duel.radius)
	arena.cam.position = Vector3(3.1,2.3,5.4)
	arena.cam.fov = 50.0
	arena.cam.look_at(Vector3(-0.4,0.35,0.2),Vector3.UP)
	for i in 12:
		arena.mode = "play"
		arena.fx.destruction.advance(0.025)
		arena.stage.animate(1.2 + float(i) * 0.04,arena.duel)
		await process_frame
	tiles20.append(_snap_tile(vp))

	# Tile 3: 11B+11D Snow Summit (Kirin) — real snow_02 PBR + high-contrast 3-point rim lights
	arena.select_encounter(arena.Duel.KIRIN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.duel.hero = Vector3(0.0,0.0,3.2)
	arena.duel.boss = Vector3(0.0,0.0,-2.6)
	arena.duel.locked = true
	arena.cam.follow(arena.duel,0.016,false,true)
	await _step_fx(arena,10,0.016)
	tiles20.append(_snap_tile(vp))

	# Tile 4: 11B Viêm Vương VRM Close-Up — rich charcoal-indigo cloth + fabric/metal detail normals + rim highlight!
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.mode = "title"
	arena.handle(KEY_I)
	arena.inspect_yaw = 2.75
	arena.inspect_pitch = 0.16
	arena.inspect_dist = 2.05
	arena.refresh(0.0,true)
	await _wait_frames(8)
	tiles20.append(_snap_tile(vp))
	arena.handle(KEY_I)

	_compose_sheet(tiles20,"res://art_source/report_shots/step_20_11abde_pbr_lighting_camera.png")

	var tiles21:Array = []

	# Tile 1: 11C Ice Cluster + Blender Volumetric Frost-Mist Flipbook + GPU Frost Shards + Cryo Distortion
	arena.select_encounter(arena.Duel.KIRIN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,4.8)
	arena.duel.boss = Vector3(0.0,0.0,-2.0)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.fx.spectacle.spawn_ice_cluster(Vector3(0.0,0.0,-1.8),1.25,1.25)
	arena.cam.position = Vector3(4.2,2.4,5.4)
	arena.cam.fov = 52.0
	arena.cam.look_at(Vector3(0.0,1.2,-1.8),Vector3.UP)
	for i in 16:
		arena.fx.spectacle.advance(0.020)
		await process_frame
	tiles21.append(_snap_tile(vp))

	# Tile 2: 11C Fire Helix Vortex + Blender Volumetric Fire/Smoke Flipbook + GPU Embers + Heat Haze
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.6)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_fire_vortex(Vector3(0.0,0.0,-1.6),Color("fff4b0"),Color("ff4410"),1.2)
	arena.cam.position = Vector3(3.8,2.6,5.8)
	arena.cam.fov = 54.0
	arena.cam.look_at(Vector3(0.0,1.8,-1.6),Vector3.UP)
	for i in 14:
		arena.fx.spectacle.advance(0.020)
		await process_frame
	tiles21.append(_snap_tile(vp))

	# Tile 3: 11C Razor Ground Arcs + Blender Fractal Lightning Curtain + GPU Plasma Sparks + Shockwave
	arena.select_encounter(arena.Duel.STORM)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.6)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.spawn_ground_arcs(Vector3(0.0,0.0,-1.6),Color("4eaaff"),Color("f8fdff"),0.95)
	arena.cam.position = Vector3(3.4,2.8,6.2)
	arena.cam.fov = 54.0
	arena.cam.look_at(Vector3(0.0,1.6,-1.6),Vector3.UP)
	for i in 10:
		arena.fx.spectacle.advance(0.018)
		await process_frame
	tiles21.append(_snap_tile(vp))

	# Tile 4: 11C Close-Up Parry Clash with Velocity-Aligned GPU Sparks + Distortion Lens + Slash Cross
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(false,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,1.4)
	arena.duel.boss = Vector3(0.0,0.0,-1.1)
	arena.duel.action = "parry"; arena.duel.parry_open = true; arena.duel.age = 4
	arena.parry_chain_cam_t = arena.parry_chain_cam_max * 0.50
	arena.cam.calm = false; arena.cam.reduced = false
	var pm := Vector3(0.0,1.25,0.15)
	arena.fx.spectacle.clear()
	arena.fx.spectacle.on_event({"id":"sword_clash","pos":pm,"dir":arena.duel.toward()},arena.duel)
	arena.hud.push_floater(pm + Vector3.UP * 0.65,"LIÊN PHẢN ×3 · PHÁ THẾ!",arena.hud.GOLD,true)
	for i in 9:
		arena.mode = "play"
		arena.fx.spectacle.advance(0.018)
		arena.cam.follow_parry_chain_break(arena.duel,0.04,0.44 + float(i) * 0.02)
		arena.hud.advance_floaters(0.016)
		arena.hud.queue_redraw()
		await process_frame
	tiles21.append(_snap_tile(vp))

	_compose_sheet(tiles21,"res://art_source/report_shots/step_21_11c_gpu_vfx_distortion.png")

	arena.sound.silence()
	arena.queue_free()
	await _wait_frames(3)
	print("WAVE_11_CAPTURE_DONE")
	quit(0)
