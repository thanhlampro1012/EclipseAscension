extends SceneTree

# Wave-12 Visual Verification Capture (Vulkan RTX 4050)
# Produces 2 crisp 1920x1080 2x2 contact sheets:
#   - art_source/report_shots/step_22_12abc_fire_ice_lightning_hydro.png
#   - art_source/report_shots/step_23_12cd_parry_weapon_slash_impact.png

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
	var tiles22:Array = []

	# Tile 1: Fire Vortex (3 nested UV-scrolling flame shells + stretched embers, ZERO cotton balls!)
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.post_fx.reset_fx()
	arena.fx.spectacle.spawn_fire_vortex(Vector3(0.0,0.0,-1.8),Color("ffb838"),Color("e82406"),1.15)
	arena.cam.position = Vector3(4.6,2.8,6.6)
	arena.cam.fov = 54.0
	arena.cam.look_at(Vector3(0.0,2.2,-1.8),Vector3.UP)
	for i in 14:
		arena.mode = "play"; arena.focused = true
		arena.fx.spectacle.advance(0.020)
		await process_frame
	tiles22.append(_snap_tile(vp))

	# Tile 2: Directional Translucent Ice Glacier Fan + Low Frost Mist + Organic Ice Aftermath
	arena.select_encounter(arena.Duel.KIRIN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.2)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.fx.spectacle.on_event({"id":"tech_frost","pos":Vector3(0.0,0.0,-1.8),"dir":Vector3.FORWARD},arena.duel)
	arena.cam.position = Vector3(4.4,2.5,5.2)
	arena.cam.fov = 52.0
	arena.cam.look_at(Vector3(0.0,1.2,-1.8),Vector3.UP)
	for i in 16:
		arena.mode = "play"; arena.focused = true
		arena.fx.spectacle.advance(0.020)
		await process_frame
	tiles22.append(_snap_tile(vp))

	# Tile 3: 3D Crossed Lightning Curtain + Boss-Wrapping Arcs + Ground Arcs
	arena.select_encounter(arena.Duel.STORM)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.4)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.fx.spectacle.spawn_bolt_curtain(Vector3(0.0,0.0,-1.8),Color("f4fbff"),Color("4ea8ff"),2,10.5,0.75)
	arena.fx.spectacle.spawn_ground_arcs(Vector3(0.0,0.0,-1.8),Color("4eaaff"),Color("f8fdff"),0.95)
	arena.cam.position = Vector3(3.6,2.8,6.2)
	arena.cam.fov = 54.0
	arena.cam.look_at(Vector3(0.0,2.0,-1.8),Vector3.UP)
	for i in 10:
		arena.mode = "play"; arena.focused = true
		arena.fx.spectacle.advance(0.018)
		await process_frame
	tiles22.append(_snap_tile(vp))

	# Tile 4: Translucent Fresnel Hydro-Vortex Dome + Swirling Foam Wave Skirts
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,5.4)
	arena.duel.boss = Vector3(0.0,0.0,-1.6)
	arena.fx.spectacle.clear()
	arena.fx.destruction.clear()
	arena.fx.spectacle.on_event({"id":"tech_water","pos":Vector3(0.0,0.0,-1.6),"dir":Vector3.FORWARD},arena.duel)
	arena.cam.position = Vector3(4.2,2.8,5.8)
	arena.cam.fov = 54.0
	arena.cam.look_at(Vector3(0.0,1.4,-1.6),Vector3.UP)
	for i in 14:
		arena.mode = "play"; arena.focused = true
		arena.fx.spectacle.advance(0.020)
		await process_frame
	tiles22.append(_snap_tile(vp))

	_compose_sheet(tiles22,"res://art_source/report_shots/step_22_12abc_fire_ice_lightning_hydro.png")

	var tiles23:Array = []

	# Tile 1: Close-Up Astral-Chain Parry Clash (compact cross-glint + 64 stretched sparks, faces 100% clear!)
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
	arena.post_fx.reset_fx()
	arena.fx.spectacle.on_event({"id":"sword_clash","pos":pm,"dir":arena.duel.toward()},arena.duel)
	arena.hud.push_floater(pm + Vector3.UP * 0.65,"LIÊN PHẢN ×3 · PHÁ THẾ!",arena.hud.GOLD,true)
	for i in 9:
		arena.mode = "play"
		arena.fx.spectacle.advance(0.018)
		arena.cam.follow_parry_chain_break(arena.duel,0.04,0.44 + float(i) * 0.02)
		arena.hud.advance_floaters(0.016)
		arena.hud.queue_redraw()
		await process_frame
	tiles23.append(_snap_tile(vp))

	# Tile 2: 3-Beat Weapon Charge Aura on Hero Sword + Travel Streak connecting to Boss!
	arena.select_encounter(arena.Duel.SHOGUN)
	arena.launch(false,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,3.2)
	arena.duel.boss = Vector3(0.0,0.0,-2.0)
	arena.duel.action = "tech_burst"; arena.duel.age = 6; arena.duel.tech.active_id = 1
	arena.fx.spectacle.clear()
	arena.post_fx.reset_fx()
	arena.fx.spectacle.sync_weapon_charge(arena.duel,Vector3(0.38,0.95,2.95),Vector3(0.55,1.95,1.75))
	arena.fx.spectacle.spawn_travel_streak(Vector3(0.55,1.95,1.75),Vector3(0.0,1.25,-2.0),Color("b8f8ff"),Color("149eff"),0.42)
	arena.cam.position = Vector3(3.6,2.1,4.8)
	arena.cam.fov = 52.0
	arena.cam.look_at(Vector3(0.2,1.3,0.4),Vector3.UP)
	for i in 6:
		arena.mode = "play"; arena.focused = true
		arena.fx.spectacle.advance(0.016)
		await process_frame
	tiles23.append(_snap_tile(vp))

	# Tile 3: Calligraphic Curved Anime Slash Arcs (clean ink silhouette, zero clutter!)
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,4.8)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.fx.spectacle.clear()
	arena.post_fx.reset_fx()
	arena.fx.spectacle.spawn_slash_cross(Vector3(0.0,0.0,-1.8),Color("ffe8cc"),Color("e82068"),Color("120218"),4,7.2,0.52)
	arena.fx.spectacle.spawn_aftermath(Vector3(0.0,0.0,-1.8),6.0,Color("e82068"),Color("c46bff"),4)
	arena.cam.position = Vector3(3.8,2.5,5.8)
	arena.cam.fov = 52.0
	arena.cam.look_at(Vector3(0.0,1.4,-1.8),Vector3.UP)
	for i in 8:
		arena.mode = "play"; arena.focused = true
		arena.fx.spectacle.advance(0.018)
		await process_frame
	tiles23.append(_snap_tile(vp))

	# Tile 4: PBR-Blended Organic Ground Aftermath + Subtle Anime Impact Frame Contrast Beat!
	arena.select_encounter(arena.Duel.TITAN)
	arena.launch(true,2088)
	_prep_combat(arena)
	arena.duel.hero = Vector3(0.0,0.0,4.4)
	arena.duel.boss = Vector3(0.0,0.0,-1.8)
	arena.fx.spectacle.clear()
	arena.post_fx.reset_fx()
	arena.fx.spectacle.spawn_aftermath(Vector3(0.0,0.0,-1.8),7.6,Color("ff5810"),Color("ffd647"),2)
	arena.fx.spectacle.spawn_fire_vortex(Vector3(0.0,0.0,-1.8),Color("ffb838"),Color("e82406"),1.1)
	arena.post_fx.enabled = true
	arena.post_fx.pulse_impact_frame(0.72,Color("ffb866"))
	arena.post_fx.pulse_speedlines(0.68,Color("ff7c24"))
	arena.post_fx.advance(0.012,true)
	arena.cam.position = Vector3(4.8,3.6,6.8)
	arena.cam.fov = 54.0
	arena.cam.look_at(Vector3(0.0,1.2,-1.8),Vector3.UP)
	for i in 8:
		arena.mode = "play"; arena.focused = true
		arena.fx.spectacle.advance(0.018)
		await process_frame
	tiles23.append(_snap_tile(vp))

	_compose_sheet(tiles23,"res://art_source/report_shots/step_23_12cd_parry_weapon_slash_impact.png")

	arena.sound.silence()
	arena.queue_free()
	await process_frame
	await process_frame
	quit(0)
