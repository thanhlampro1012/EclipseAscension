extends SceneTree

# Vulkan Visual Audit for Direction A (Real CC0 VRoid VRM + Quaternius/Blender Animations)
# & Direction D (Destructible Pillars, Boss Phase II Set-Piece, Execution Finisher)

const ArenaScene = preload("res://game/arena.tscn")
const OUT_PATH = "res://art_source/Direction_AD_Visual_Audit.png"

func _initialize():
	call_deferred("run")

func _snap() -> Image:
	for i in 4:
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _blit_tile(sheet:Image, src:Image, col:int, row:int):
	var tile := src.duplicate() as Image
	tile.convert(Image.FORMAT_RGBA8)
	tile.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(tile, Rect2i(0, 0, 640, 360), Vector2i(col * 640, row * 360))

func run():
	var arena = ArenaScene.instantiate()
	arena.profile.path = ProjectSettings.globalize_path("res://_temp/audit_ad.cfg")
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.profile.fields.sound = false
	arena.profile.fields.low = false
	arena.profile.fields.reduced = false
	arena.profile.fields.calm = false
	arena.profile.arena_scale_idx = 1 # 24m wide arena
	arena.live_wide_default = true
	arena.assets.scan(false, true)
	arena.sound.reload_custom_audio()
	arena.settings()
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.select_hero(0)
	arena.time = 1.2
	arena.refresh(0.016, true)
	for i in 12:
		arena.time += 1.0 / 60.0
		arena.refresh(1.0 / 60.0)
	await RenderingServer.frame_post_draw

	var sheet := Image.create(1920, 720, false, Image.FORMAT_RGBA8)

	# Tile 1 (0,0): Live Lobby with real VRoid Vita.vrm + Quaternius Sword_Idle + Destructible Pillars
	var img1 := await _snap()
	_blit_tile(sheet, img1, 0, 0)

	# Tile 2 (1,0): Close-Up 360 Photo Mode [I] on Vita.vrm face, eyes, hair & sword grip!
	arena.toggle_inspect_mode()
	arena.inspect_yaw = PI + 0.24
	arena.inspect_pitch = 0.08
	arena.inspect_dist = 1.65
	arena.inspect_pose = 0
	arena.inspect_hide_hud = true
	for i in 18:
		arena.time += 1.0 / 60.0
		arena.refresh(1.0 / 60.0)
	var img2 := await _snap()
	_blit_tile(sheet, img2, 1, 0)

	# Tile 3 (2,0): Close-Up 360 Photo Mode on Hero 1 (Darkness_Shibu.vrm) + combat sword stance!
	arena.select_hero(1)
	arena.inspect_yaw = PI - 0.36
	arena.inspect_pitch = 0.09
	arena.inspect_dist = 2.05
	arena.inspect_pose = 1
	for i in 18:
		arena.time += 1.0 / 60.0
		arena.refresh(1.0 / 60.0)
	var img3 := await _snap()
	_blit_tile(sheet, img3, 2, 0)

	# Exit inspect mode & launch live combat for Direction D visual shots
	arena.toggle_inspect_mode()
	arena.select_hero(2) # Victoria_Rubin.vrm
	arena.launch(false, 4242)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.fx.destruction.setup_pillars(arena.duel.radius, true)

	# Tile 4 (0,1): Victoria_Rubin.vrm mid-slash (attack_1) next to a shattering/toppling ancient pillar!
	var p0_pos:Vector3 = arena.fx.destruction.pillars[0].pos
	arena.duel.boss = p0_pos + Vector3(-1.4, 0.0, 0.8)
	arena.duel.hero = p0_pos + Vector3(-3.6, 0.0, 2.2)
	arena.duel.facing = (arena.duel.boss - arena.duel.hero).normalized()
	arena.duel.action = "light1"
	arena.duel.age = 6
	arena.fx.destruction.hit_pillar_near(p0_pos, 2.5, Vector3(1.0, 0.0, -0.5), true)
	arena.fx.spectacle.on_event({"id":"tech_dimslash","pos":arena.duel.boss,"dir":arena.duel.facing}, arena.duel)
	for i in 24:
		arena.time += 1.0 / 60.0
		arena.fx.destruction.advance(1.0 / 60.0)
		arena.fx.spectacle.advance(1.0 / 60.0)
		arena.refresh(1.0 / 60.0)
	var img4 := await _snap()
	_blit_tile(sheet, img4, 0, 1)

	# Tile 5 (1,1): Direction-D Boss Phase II Awakening Set-Piece Camera + Crater + Burst!
	arena.select_hero(0)
	arena.duel.boss = Vector3(0.0, 0.0, -3.5)
	arena.duel.hero = Vector3(0.0, 0.0, 2.5)
	arena.duel.phase = 2
	arena.phase_cam_t = arena.phase_cam_max * 0.52
	arena.fx.destruction.add_crater(arena.duel.boss, 3.8, "void", arena.duel.radius)
	arena.fx.spectacle.on_event({"id":"haki_clash","pos":arena.duel.boss,"dir":Vector3.BACK}, arena.duel)
	for i in 12:
		arena.time += 1.0 / 60.0
		arena.phase_cam_t = maxf(0.01, arena.phase_cam_t - 1.0 / 60.0)
		arena.fx.destruction.advance(1.0 / 60.0)
		arena.fx.spectacle.advance(1.0 / 60.0)
		arena.refresh(1.0 / 60.0)
	var img5 := await _snap()
	_blit_tile(sheet, img5, 1, 1)

	# Tile 6 (2,1): Direction-D Execution Finisher [E] 3-Cut Cinematic with Letterbox & X-Slash!
	arena.phase_cam_t = 0.0
	arena.duel.boss = Vector3(0.0, 0.0, -2.2)
	arena.duel.hero = Vector3(0.0, 0.0, 1.4)
	arena.duel.stagger = 100
	arena.duel.state = "break"
	arena.start_finisher()
	for i in 24:
		arena.time += 1.0 / 60.0
		arena.step_finisher(1.0 / 60.0)
		arena.fx.destruction.advance(1.0 / 60.0)
		arena.fx.spectacle.advance(1.0 / 60.0)
		arena.refresh(1.0 / 60.0)
	var img6 := await _snap()
	_blit_tile(sheet, img6, 2, 1)

	var abs_out := ProjectSettings.globalize_path(OUT_PATH)
	sheet.save_png(abs_out)
	print("SAVED_AUDIT:", abs_out)
	arena.queue_free()
	await process_frame
	quit(0)
