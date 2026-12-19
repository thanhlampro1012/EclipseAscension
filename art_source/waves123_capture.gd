extends SceneTree

# Vulkan 6-Tile Visual Audit for Waves 1 + 2 + 3 (Directions E + G + F + H + I)
# Captures 6 real rendered 1280x720 scenes into art_source/Waves123_Visual_Audit.png:
#  1. Lobby Showcase: Vita VRoid + Sculpted Katana + Ref #4 Ruined Temple & Shattered Planet + Tower Dock
#  2. Live Combat: Dark Fantasy Armored Boss vs Vita + 3-VRM Squad HUD + Elemental Aura + DMC Style Rank SSS
#  3. Volcanic Crater (Ref #1): Quick-Swap Tag-In + VRM Ghost Afterimage + Melt Reaction + Sculpted Greatsword
#  4. Snow Lightning Summit (Ref #6): Phase-II Blizzard & Horizon Lightning + Duelist VRoid Rival Boss
#  5. Eclipse Tower: 3 Roguelite Blessing Cards Selection Screen
#  6. 360 Photo Mode: Close-up Sculpted Ruyi Fiery Staff (Wukong) + PNG Capture Bar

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
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.stage.sync_custom_map(arena.assets,0,"knight")
	arena.refresh(0.016,true)
	await process_frame
	await process_frame

	var tiles:Array[Image] = []

	# Tile 1: Lobby Showcase (Ruined Temple + Shattered Planet + Vita VRoid + Katana + Eclipse Tower Dock)
	arena.mode = "title"
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 2: Live Combat (Dark Fantasy Armored Boss vs Vita + 3-VRM Squad + Elemental Aura + Style Rank SSS)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(0,0,2.8)
	arena.duel.boss = Vector3(0,0,-2.6)
	arena.duel.facing = Vector3(0,0,-1)
	arena.duel.action = "light3"
	arena.duel.age = 8
	arena.duel.combo_hits = 18
	arena.squad.boss_aura = "ICE"
	arena.squad.boss_aura_t = 6.5
	arena.squad.shred_t = 4.2
	arena.style_rank.reset()
	for tg in ["light1","heavy","air_air1","plunge","parry","perfect_dodge","squad_swap_1","reaction_melt","clash_win"]:
		arena.style_rank.add_action(tg,120.0,"TAN CHẢY ×1.8!")
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 3: DMC5 Volcanic Crater (map_3) + Quick-Swap + VRM Ghost Afterimage + Greatsword
	arena.profile.weapon_choice = 2 # Sculpted Greatsword
	arena.select_encounter(arena.Duel.STORM)
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.hero = Vector3(-1.4,0,2.6)
	arena.duel.boss = Vector3(1.2,0,-2.4)
	arena.duel.facing = Vector3(0.4,0,-0.9).normalized()
	arena.duel.action = "attack_2"
	arena.refresh(0.016,true)
	arena.squad.apply_element("FIRE")
	arena.perform_squad_swap(1)
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 4: Wukong Snow Lightning Summit (map_6) + Phase-II Blizzard & Horizon Lightning + Duelist VRoid Boss
	arena.profile.weapon_choice = 4 # Sculpted Scythe
	arena.select_encounter(arena.Duel.DUELIST)
	arena.stage.sync_custom_map(arena.assets,6,"kirin")
	arena.launch(false)
	arena.intro_timer = 0.0
	arena.entrance.clear()
	arena.duel.phase = 2
	arena.duel.hero = Vector3(-1.2,0,2.4)
	arena.duel.boss = Vector3(1.4,0,-2.2)
	arena.stage.weather.configure(6,false,true,24.0)
	arena.stage.weather.advance(0.05,2,true)
	arena.stage.weather.trigger_lightning_burst(Color("b8f0ff"))
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Tile 5: Eclipse Tower Roguelite Blessing Card Selection Screen
	arena.tower.start_run(2026)
	arena.tower.on_floor_cleared(1650,4,6)
	arena.duel.outcome = "won"
	arena.mode = "result"
	arena.hud.queue_redraw()
	tiles.append(await _grab_tile(root))

	# Tile 6: 360 Photo Mode Close-up with Sculpted Ruyi Fiery Staff (Wukong Ref #6)
	arena.tower.stop_run()
	arena.mode = "title"
	arena.profile.hero_id = 5 # Sakurada Fumiriya VRoid
	arena.profile.weapon_choice = 5 # Ruyi Fiery Staff
	arena.select_encounter(arena.Duel.KNIGHT)
	arena.toggle_inspect_mode()
	arena.inspect_pose = 1
	arena.inspect_yaw = PI + 0.42
	arena.inspect_dist = 2.25
	arena.photo_notice = "ĐÃ LƯU ẢNH 360°: screenshots/eclipse_photo_preview.png"
	arena.photo_notice_t = 3.0
	arena.refresh(0.016,true)
	tiles.append(await _grab_tile(root))

	# Compose crisp 3x2 sheet (1920x720)
	var sheet := Image.create(1920,720,false,Image.FORMAT_RGBA8)
	for idx in tiles.size():
		var col := idx % 3
		var row := idx / 3
		sheet.blit_rect(tiles[idx],Rect2i(0,0,640,360),Vector2i(col * 640,row * 360))
	var out_p := ProjectSettings.globalize_path("res://art_source/Waves123_Visual_Audit.png")
	sheet.save_png(out_p)
	print("SAVED WAVES123 AUDIT: " + out_p)

	arena.queue_free()
	await process_frame
	await process_frame
	quit(0)
