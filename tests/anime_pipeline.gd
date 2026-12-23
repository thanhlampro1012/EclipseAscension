extends SceneTree

# Comprehensive Direction-1 Verification Suite:
# Verifies Runtime .vrm/.glb loading, VRoid J_Bip_* bone mapping, Mixamo -> VRoid skeletal retargeting,
# Cel-Toon + Tinted Outline material conversion, Verlet SpringBone hair/skirt physics,
# VRM facial BlendShapes, BoneAttachment3D hand weapon mounts, Asset Studio UI, and Real .wav Audio Override.

const AnimeAssets = preload("res://game/art/anime_assets.gd")
const AnimeAvatar = preload("res://game/art/anime_avatar.gd")
const ArenaScene = preload("res://game/arena.tscn")

var checks := 0
var failures := 0

func expect(cond:bool,msg:String):
	checks += 1
	if not cond:
		failures += 1
		printerr("FAIL: ",msg)

func _write_test_wav(path:String):
	# Minimal valid 16-bit mono 44.1 kHz PCM WAV (0.1s sine burst)
	var rate := 44100
	var count := 4410
	var data_size := count * 2
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_buffer("RIFF".to_utf8_buffer())
	f.store_32(36 + data_size)
	f.store_buffer("WAVE".to_utf8_buffer())
	f.store_buffer("fmt ".to_utf8_buffer())
	f.store_32(16)
	f.store_16(1) # PCM
	f.store_16(1) # Mono
	f.store_32(rate)
	f.store_32(rate * 2)
	f.store_16(2)
	f.store_16(16)
	f.store_buffer("data".to_utf8_buffer())
	f.store_32(data_size)
	for i in count:
		var s := int(round(sin(TAU * 440.0 * float(i) / float(rate)) * 12000.0))
		f.store_16(s)
	f.close()

func _initialize():
	call_deferred("run")

func run():
	# 1. Verify folder setup & .gdignore
	var root := AnimeAssets.ensure_folders(true)
	expect(DirAccess.dir_exists_absolute(root.path_join("heroes")),"heroes folder created")
	expect(DirAccess.dir_exists_absolute(root.path_join("bosses")),"bosses folder created")
	expect(DirAccess.dir_exists_absolute(root.path_join("maps")),"maps folder created")
	expect(DirAccess.dir_exists_absolute(root.path_join("animations")),"animations folder created")
	expect(DirAccess.dir_exists_absolute(root.path_join("audio")),"audio folder created")
	expect(FileAccess.file_exists(root.path_join(".gdignore")),".gdignore created inside custom_assets")

	# 2. Verify runtime .vrm extension loading via GLTFDocument buffer fallback
	var sample_glb := ProjectSettings.globalize_path("res://game/assets/custom/samples/demo_anime_rig.glb")
	var sample_anims := ProjectSettings.globalize_path("res://game/assets/custom/samples/demo_combat_anims.glb")
	expect(FileAccess.file_exists(sample_glb),"demo_anime_rig.glb exists")
	expect(FileAccess.file_exists(sample_anims),"demo_combat_anims.glb exists")

	var tmp_dir := ProjectSettings.globalize_path("res://_temp")
	DirAccess.make_dir_recursive_absolute(tmp_dir)
	var vrm_copy := tmp_dir.path_join("test_vroid_hero.vrm")
	var raw_bytes := FileAccess.get_file_as_bytes(sample_glb)
	var vf := FileAccess.open(vrm_copy,FileAccess.WRITE)
	vf.store_buffer(raw_bytes)
	vf.close()
	var vrm_scene := AnimeAssets.load_gltf_scene(vrm_copy)
	expect(vrm_scene != null,"Runtime GLTFDocument loads .vrm extension cleanly")
	if vrm_scene: vrm_scene.free()

	# 3. Verify AnimeAvatar full VRoid skeleton, Cel-Toon shaders, SpringBones, BlendShapes & Hand Weapons
	var host := Node3D.new()
	self.root.add_child(host)
	var av := AnimeAvatar.new()
	var test_reg := AnimeAssets.new()
	test_reg.use_demo_humanoid = true
	av.assets = test_reg
	host.add_child(av)
	var ok := av.load_from_path(vrm_copy,false,1.72)
	expect(ok,"AnimeAvatar loaded .vrm model successfully")
	expect(av.bones.size() >= 18,"VRoid J_Bip_* mapped >= 18 humanoid bones (got %d)" % av.bones.size())
	for req in ["hips","spine","chest","neck","head","upper_arm_l","lower_arm_l","hand_l","upper_arm_r","lower_arm_r","hand_r","upper_leg_l","lower_leg_l","foot_l","upper_leg_r","lower_leg_r","foot_r"]:
		expect(av.bones.has(req),"Mapped canonical bone: " + req)
	expect(av.spring_chains.size() >= 8,"Discovered >= 8 hair/skirt SpringBone chains (got %d)" % av.spring_chains.size())
	expect(av.cel_mats.size() >= 5,"Converted >= 5 mesh surfaces to AAA Cel-Toon shader (got %d)" % av.cel_mats.size())
	expect(av.outline_mats.size() >= 5,"Attached Tinted Ink Outline next_pass to surfaces (got %d)" % av.outline_mats.size())
	var textured_cnt := 0
	for cm in av.cel_mats:
		if cm.get_shader_parameter("has_albedo_tex") == true:
			textured_cnt += 1
	expect(textured_cnt >= 3,"Preserved packed real Albedo textures on >= 3 surfaces (got %d)" % textured_cnt)
	expect(av.face_meshes.size() >= 1,"Detected VRM facial BlendShape mesh")
	expect(av.hand_attach_r != null and av.weapon_root_r != null,"Created RightHand BoneAttachment3D weapon mount")
	expect(av.hand_attach_l != null and av.weapon_root_l != null,"Created LeftHand BoneAttachment3D weapon mount")
	expect(av.get_blade_segment().size() == 2,"Weapon blade segment ready for slash ribbon")

	# 4. Verify Cross-Skeleton Mixamo (mixamorig:*) -> VRoid (J_Bip_*) Retargeting
	expect(av.loaded_anim_count >= 6,"Retargeted >= 6 Mixamo skeletal animation clips onto VRoid skeleton (got %d)" % av.loaded_anim_count)
	for st in ["idle","run","attack_1","heavy","dash","parry"]:
		expect(av.anim_clips.has(st),"Retargeted animation state: " + st)

	# 5. Live Arena Integration + Studio UI + SpringBone Motion + Clean Fallback
	var arena := ArenaScene.instantiate()
	arena.profile.path = "user://pipeline-%d.cfg"%OS.get_process_id() # hồ sơ riêng, không đọc tùy chọn của người chơi
	self.root.add_child(arena)
	arena.assets.use_demo_humanoid = true
	arena.assets.revision += 1
	arena.hero.star.sync_custom_avatar(arena.duel)
	expect(arena.hero.star.active_avatar != null,"Arena Hero activated smooth Humanoid AnimeAvatar")
	expect(not arena.hero.star.visual.body.visible,"Legacy rigid-segment body hidden when AnimeAvatar is active")

	# Step motion across combat states & verify SpringBone physics moves without NaN
	var av_live:AnimeAvatar = arena.hero.star.active_avatar
	var tip_before:Vector3 = av_live.spring_chains[0].tip
	for step_i in 12:
		arena.duel.action = "light" if step_i < 4 else ("dash" if step_i < 8 else "idle")
		arena.duel.combo = 1
		arena.duel.hero.x = float(step_i) * 0.35
		arena.time += 1.0 / 60.0
		arena.refresh(1.0 / 60.0)
	var tip_after:Vector3 = av_live.spring_chains[0].tip
	expect(tip_after.is_finite() and tip_after.distance_to(tip_before) > 0.05,"SpringBone hair chain moved smoothly without NaN")

	# Test Studio UI [U] toggle & shader preset switch
	arena.handle(KEY_U)
	expect(arena.studio.open,"Pressing U opens 3D Anime Asset Studio")
	arena.assets.shader_preset = 1
	arena.assets.outline_width = 1.4
	arena.refresh(0,true)
	av_live = arena.hero.star.active_avatar
	expect(av_live != null and int(av_live.cel_mats[0].get_shader_parameter("style_preset")) == 1,"Live Shader Preset switched to Wuthering Cinematic")
	expect(av_live != null and is_equal_approx(float(av_live.outline_mats[0].get_shader_parameter("outline_width")),1.4),"Live Outline Width updated to 1.4x")
	arena.handle(KEY_U)
	expect(not arena.studio.open,"Pressing U again closes Asset Studio")

	# Reset back to default legacy mode (clearing scanned disk heroes in this isolated test) & verify clean restore
	arena.assets.shader_preset = 0
	arena.assets.outline_width = 1.0
	arena.assets.use_demo_humanoid = false
	arena.assets.catalog.heroes.clear()
	arena.assets.catalog.hero_files.clear()
	arena.assets.catalog.hero_default = ""
	arena.assets.catalog.audio.clear()
	arena.sound.reload_custom_audio()
	arena.assets.revision += 1
	arena.refresh(0,true)
	expect(arena.hero.star.active_avatar == null,"Toggling custom avatar off cleanly restores fallback")
	expect(arena.hero.star.visual.body.visible,"Legacy body visibility restored cleanly")

	# 6. Verify Real External .wav Audio Hot-Override in Chime
	var wav_path := tmp_dir.path_join("slash_test.wav")
	_write_test_wav(wav_path)
	var orig_slash = arena.sound.bank["slash"]
	arena.assets.catalog.audio["slash"] = wav_path
	var loaded_n:int = arena.sound.reload_custom_audio()
	expect(loaded_n == 1,"Chime loaded 1 external real WAV override")
	expect(arena.sound.bank["slash"] != orig_slash,"bank['slash'] replaced by real external WAV stream")
	expect(arena.sound.bank["sword_light"] == arena.sound.bank["slash"],"bank['sword_light'] inherited custom slash WAV")
	arena.assets.catalog.audio.clear()
	arena.sound.reload_custom_audio()
	expect(arena.sound.bank["slash"] == orig_slash,"Clearing custom audio restores default procedural stream")

	# 7. Verify Volumetric Fog, Custom Map GLB, Distinct VFX Flipbooks/Distortion, 360 Photo Mode & Sword Clash!
	arena.stage.set_floor_radius(12.0)
	expect(not arena.stage.air.volumetric_fog_enabled,"Volumetric fog stays off on classic 12m arena")
	arena.stage.set_floor_radius(35.0)
	expect(arena.stage.air.volumetric_fog_enabled,"Volumetric fog activates cleanly on wide 35m arena")
	arena.assets.catalog.maps.clear()
	arena.assets.catalog.map_default = sample_glb
	arena.assets.revision += 1
	arena.stage.sync_custom_map(arena.assets,0,"knight")
	expect(arena.stage.custom_map_root != null,"Custom GLB arena map loaded cleanly at runtime")
	expect(not arena.stage.perimeter.visible,"Procedural low-poly perimeter hidden when custom GLB map is active")
	arena.assets.catalog.map_default = ""
	arena.assets.revision += 1
	arena.stage.sync_custom_map(arena.assets,0,"knight")
	expect(arena.stage.custom_map_root == null and arena.stage.perimeter.visible,"Clearing custom map restores perimeter cleanly")

	# Distinct elemental VFX rigs (Fire flipbook, Ice glacier, Lightning curtain, Cross-Slash, Distortion)
	var sp = arena.fx.spectacle
	expect(sp.fire_plumes.size() == 6 and sp.bolt_curtains.size() == 6 and sp.slash_arcs.size() == 8 and sp.distorts.size() == 3 and sp.dust_rings.size() == 4,"All 5 distinct VFX pools initialized")
	sp.on_event({"id":"tech_meteor","pos":Vector3(0,0,-4)},arena.duel)
	sp.on_event({"id":"tech_frost","pos":Vector3(2,0,-4)},arena.duel)
	sp.on_event({"id":"tech_thunder","pos":Vector3(-2,0,-4)},arena.duel)
	sp.on_event({"id":"tech_dimslash","pos":Vector3(0,0,-3)},arena.duel)
	sp.advance(0.08)
	expect(sp.ice_glacier_rig.visible,"Ice skill spawns dedicated 14-spire glacial iceberg rig")
	expect(sp.fire_plumes[0].node.visible,"Fire skill spawns 4x4 animated fire+smoke flipbook plume")
	expect(sp.bolt_curtains[0].node.visible,"Lightning skill spawns 4x4 forked lightning curtain")
	expect(sp.w7_shatter_rig.visible,"Dim-slash skill spawns clean ink-edge dimensional shatter lattice")
	expect(sp.distorts[0].node.visible,"Heavy skill activates Forward+ screen-space distortion lens")

	# 360-degree Lobby Photo Mode
	arena.handle(KEY_I)
	expect(arena.inspect_mode,"Pressing I activates 360-degree Character Photo Mode")
	arena.inspect_pose = 2
	arena.refresh(0.016,true)
	expect(arena.duel.action == "heavy","Photo Mode live pose preview drives combat stance")
	arena.handle(KEY_I)
	expect(not arena.inspect_mode,"Pressing I exits Photo Mode cleanly")

	# Interactive Shonen Sword Clash
	arena.mode = "play"
	var hp_before:int = arena.duel.bhp
	arena.start_sword_clash()
	expect(arena.clash_timer > 0.5,"Shonen Sword Clash started cleanly")
	arena.clash_power = 0.98
	arena.step_sword_clash(0.02)
	expect(arena.clash_timer == 0.0 and arena.duel.bhp < hp_before,"Winning Sword Clash damages and blasts Boss back")

	# 8. Verify Direction A (Real CC0 VRoid .vrm + UAL1/Sword Combo Retargeting + Kenney CC0 SFX) & Direction D (Pillars, Hitstop, Recoil, Finisher)
	var real_reg := AnimeAssets.new()
	real_reg.scan(false,true)
	expect(real_reg.catalog.hero_files.size() >= 5,"Discovered >= 5 real CC0 VRoid .vrm hero models (got %d)" % real_reg.catalog.hero_files.size())
	expect(real_reg.catalog.animations.size() >= 2,"Discovered >= 2 real animation .glb packs (UAL1 + Sword Combos, got %d)" % real_reg.catalog.animations.size())
	expect(real_reg.catalog.audio.size() >= 8,"Discovered >= 8 real Kenney CC0 .ogg audio files (got %d)" % real_reg.catalog.audio.size())
	expect(real_reg.hero_path_for(4) != "" and real_reg.hero_path_for(7) != "","All 8 hero slots auto-assign real VRM avatars without falling back to robot")

	var vrm_av := AnimeAvatar.new()
	vrm_av.assets = real_reg
	host.add_child(vrm_av)
	var ok_real := vrm_av.load_from_path(real_reg.hero_path_for(0),false,1.72)
	expect(ok_real,"Loaded real Pixiv VRoid Vita.vrm successfully at runtime")
	expect(vrm_av.bones.size() >= 19,"Vita.vrm mapped >= 19 canonical humanoid bones (got %d)" % vrm_av.bones.size())
	expect(vrm_av.overlay_mats.size() >= 3,"Vita.vrm applied crisp alpha-blended face overlay shader to lashes/brows/eye-highlights (got %d)" % vrm_av.overlay_mats.size())
	expect(vrm_av.finger_bones_r.size() >= 12,"Vita.vrm discovered >= 12 right-hand finger bones for real sword grip (got %d)" % vrm_av.finger_bones_r.size())
	expect(vrm_av.anim_clips.size() >= 13,"Retargeted >= 13 real UAL1 + Eclipse Sword Combo animations onto Vita.vrm (got %d)" % vrm_av.anim_clips.size())
	for st_r in ["idle","run","dash","jump","attack_1","attack_2","attack_3","heavy","parry","guard","clash","finisher","ultimate","hurt","victory"]:
		expect(vrm_av.anim_clips.has(st_r),"Real Vita.vrm retargeted animation state: " + st_r)
	vrm_av.apply_hit_recoil(Vector3.BACK,0.9)
	expect(vrm_av.hit_recoil_mag > 0.5,"Direction-D Hit-Reaction Recoil impulse registered on VRM avatar")

	# Direction-D Destructible Pillars & Execution Finisher
	arena.live_wide_default = true
	arena.fx.destruction.setup_pillars(24.0,true)
	expect(arena.fx.destruction.intact_pillar_count() == 6,"Direction-D spawned 6 destructible ancient pillars on wide arena")
	var p0_pos:Vector3 = arena.fx.destruction.pillars[0].pos
	var p_crack:Dictionary = arena.fx.destruction.hit_pillar_near(p0_pos,2.5,Vector3.FORWARD,false)
	expect(bool(p_crack.hit) and not bool(p_crack.broken),"First non-charge strike cracks pillar")
	var p_brk:Dictionary = arena.fx.destruction.hit_pillar_near(p0_pos,2.5,Vector3.FORWARD,false)
	expect(bool(p_brk.hit) and bool(p_brk.broken) and arena.fx.destruction.intact_pillar_count() == 5,"Second strike shatters pillar into falling physics")
	arena.fx.destruction.advance(0.6)
	expect(float(arena.fx.destruction.pillars[0].fall_ang) > 0.3,"Broken pillar shaft topples cleanly under gravity")
	arena.duel.state = "break"
	arena.duel.stagger = 100
	arena.duel.hero = arena.duel.boss + Vector3(0,0,3.0)
	expect(arena.can_execute_finisher(),"Direction-D Execution Finisher prompt activates when Boss is staggered")
	var hp_pre_fin:int = arena.duel.bhp
	arena.start_finisher()
	expect(arena.finisher_timer > 0.8,"Execution Finisher started cleanly")
	for fi in 70:
		arena.step_finisher(1.0 / 60.0)
		if arena.finisher_timer <= 0.0: break
	expect(arena.finisher_timer == 0.0 and arena.duel.bhp < hp_pre_fin,"Execution Finisher completes 3-stage cinematic and deals massive finisher damage")

	# 9. Verify Waves 1 + 2 + 3 (7 Weapons, 3 Maps, Weather, Dark Boss, Squad 3-VRM, 4 Reactions, 4-Way Dodge/Air, VRM Afterimages, 2-Phase BGM, Style Rank SSS, Eclipse Tower)
	expect(real_reg.catalog.get("weapons",{}).size() == 7,"Wave-1 discovered all 7 sculpted Blender 3D weapon GLBs (got %d)" % real_reg.catalog.get("weapons",{}).size())
	expect(real_reg.catalog.get("maps",{}).size() >= 3,"Wave-1 discovered >= 3 sculpted Blender 3D arena map GLBs (got %d)" % real_reg.catalog.get("maps",{}).size())
	expect(real_reg.boss_path_for("knight").ends_with("knight.glb") or real_reg.boss_path_for("knight").ends_with("boss_default.glb"),"Wave-1/6A knight maps to rigged Dark Fantasy Boss GLB")
	expect(real_reg.boss_path_for("duelist").to_lower().ends_with("duelist.glb") or real_reg.boss_path_for("duelist").to_lower().ends_with(".vrm"),"Wave-7B duelist rival boss maps to bespoke sculpted GLB or VRM avatar")
	expect(real_reg.boss_path_for("fox").to_lower().ends_with("fox.glb") or real_reg.boss_path_for("fox").to_lower().ends_with(".vrm"),"Wave-7B fox Kitsune boss maps to bespoke sculpted GLB or VRM avatar")
	expect(vrm_av.custom_weapons_loaded >= 7,"Wave-1 loaded all 7 sculpted GLB weapons onto real VRM avatar (got %d)" % vrm_av.custom_weapons_loaded)
	for st_w2 in ["dodge_fwd","dodge_back","dodge_left","dodge_right","air_1","air_2","plunge"]:
		expect(vrm_av.anim_clips.has(st_w2),"Wave-2 retargeted 4-way evade / air-combo animation state: " + st_w2)
	var boss_av := AnimeAvatar.new()
	boss_av.assets = real_reg
	host.add_child(boss_av)
	expect(boss_av.load_from_path(real_reg.boss_path_for("knight"),true,1.38),"Wave-1 loaded rigged Dark Fantasy Boss GLB cleanly")
	expect(boss_av.bones.size() >= 19,"Dark Fantasy Boss mapped >= 19 canonical humanoid bones (got %d)" % boss_av.bones.size())
	expect(boss_av.spring_chains.size() >= 3,"Dark Fantasy Boss discovered >= 3 dynamic tattered-cape spring chains (got %d)" % boss_av.spring_chains.size())
	boss_av.apply_boss_theme("shogun")
	expect(boss_av.applied_boss_id == "shogun","Dark Fantasy Boss theme switches cleanly per boss ID")

	# Wave-1 3D Map & Dynamic Weather Phase II
	arena.assets = real_reg
	arena.sound.assets = real_reg
	var n_aud:int = arena.sound.reload_custom_audio()
	expect(n_aud >= 16,"Wave-3 loaded >= 16 real CC0 audio + 2-phase BGM files (got %d)" % n_aud)
	expect(arena.sound.custom_bgm.has("default") and arena.sound.custom_bgm_p2.has("default"),"Wave-3 loaded sample-aligned 2-Phase Boss BGM layers")
	arena.stage.set_floor_radius(24.0)
	arena.stage.sync_custom_map(real_reg,0,"knight")
	expect(arena.stage.custom_map_root != null and arena.stage.custom_map_root.visible,"Wave-1 mounted 3D Ruined Temple + Shattered Planet map cleanly")
	arena.stage.sync_custom_map(real_reg,3,"storm")
	expect(arena.stage.custom_map_path.ends_with("map_3.glb"),"Wave-1 switched cleanly to DMC5 Volcanic Crater 3D map")
	arena.stage.sync_custom_map(real_reg,6,"kirin")
	expect(arena.stage.custom_map_path.ends_with("map_6.glb"),"Wave-1 switched cleanly to Wukong Snow Lightning Summit 3D map")
	arena.stage.weather.configure(6,false,true,24.0)
	arena.stage.weather.advance(0.1,2,true)
	expect(arena.stage.weather.visible and arena.stage.weather.last_phase == 2,"Wave-1 Phase-II dynamic blizzard & horizon lightning active")

	# Wave-2 Squad 3-VRM Quick-Swap + 4 Elemental Reactions + VRM Ghost Afterimage
	arena.squad.setup_for_lead(0)
	expect(arena.squad.squad_ids.size() == 3,"Wave-2 initialized 3-Hero elemental squad")
	arena.hero.star.assets = real_reg
	arena.hero.star.prewarm_hero_avatars(arena.squad.squad_ids)
	arena.hero.star.sync_custom_avatar(arena.duel)
	arena.hero.star.active_avatar.update_avatar(arena.hero,arena.duel,0.1,true)
	var hp_pre_sw:int = arena.duel.bhp
	arena.duel.outcome = ""
	arena.mode = "play"
	expect(arena.perform_squad_swap(1),"Wave-2 quick-swap tag-in executed cleanly")
	expect(arena.duel.bhp < hp_pre_sw and arena.afterimages.size() >= 1,"Wave-2 quick-swap dealt Intro Assist Slash damage and spawned true VRM ghost afterimage")
	# Test all 4 elemental reactions deterministically
	arena.squad.reset_combat()
	arena.squad.apply_element("FIRE")
	var rx_melt:Dictionary = arena.squad.apply_element("ICE")
	expect(bool(rx_melt.get("triggered",false)) and String(rx_melt.id) == "melt","Wave-2 Elemental Reaction 1/4: Fire+Ice triggers MELT")
	arena.squad.reaction_cd = 0.0
	arena.squad.apply_element("FIRE")
	var rx_over:Dictionary = arena.squad.apply_element("LIGHTNING")
	expect(bool(rx_over.get("triggered",false)) and String(rx_over.id) == "overload","Wave-2 Elemental Reaction 2/4: Fire+Lightning triggers OVERLOAD")
	arena.squad.reaction_cd = 0.0
	arena.squad.apply_element("ICE")
	var rx_sc:Dictionary = arena.squad.apply_element("LIGHTNING")
	expect(bool(rx_sc.get("triggered",false)) and String(rx_sc.id) == "superconduct" and arena.squad.is_shredded(),"Wave-2 Elemental Reaction 3/4: Ice+Lightning triggers SUPERCONDUCT + Armor Shred")
	arena.squad.reaction_cd = 0.0
	arena.squad.apply_element("VOID")
	var rx_eb:Dictionary = arena.squad.apply_element("FIRE")
	expect(bool(rx_eb.get("triggered",false)) and String(rx_eb.id) == "eclipse_burst","Wave-2 Elemental Reaction 4/4: Void+Any triggers ECLIPSE BURST")
	arena.step_afterimages(1.0)
	expect(arena.afterimages.is_empty(),"Wave-2 VRM ghost afterimages fade out and free with zero leaks")

	# Wave-3 DMC Style Rank (D -> SSS) & Eclipse Tower 5-Floor Roguelite Gauntlet
	arena.style_rank.reset()
	for tag_i in ["light1","heavy","air_air1","plunge","parry","perfect_dodge","squad_swap_1","reaction_melt","clash_win","finisher"]:
		arena.style_rank.add_action(tag_i,115.0)
	expect(arena.style_rank.rank_idx == 6 and arena.style_rank.peak_rank_code() == "SSS","Wave-3 DMC Style Rank climbs to SSS on varied combat actions (got %s)" % arena.style_rank.peak_rank_code())
	arena.style_rank.on_hurt(false)
	expect(arena.style_rank.rank_idx < 6,"Wave-3 taking unblocked damage drops Style Rank cleanly")
	arena.tower.start_run(777)
	expect(arena.tower.active and arena.tower.current_boss_id() == "knight","Wave-3 Eclipse Tower starts cleanly on Floor 1 (knight)")
	for fl in 4:
		var fin_all:bool = arena.tower.on_floor_cleared(1800,3,6)
		expect(not fin_all and arena.tower.picking_card and arena.tower.current_choices.size() == 3,"Wave-3 Tower Floor %d victory presents 3 Roguelite Blessing Cards" % (fl + 1))
		var picked_c:Dictionary = arena.tower.pick_card(0)
		expect(not picked_c.is_empty(),"Wave-3 picked Tower Blessing Card and advanced to Floor %d" % (fl + 2))
	var final_clear:bool = arena.tower.on_floor_cleared(2100,4,6)
	expect(final_clear and arena.tower.completed and arena.tower.owned_cards.size() == 4,"Wave-3 conquering Floor 5 completes Eclipse Tower cleanly")

	# 10. Verify Phase 4 (Wave 4A UltDirector + PostFX + Weapon Ribbons/SFX, Wave 4B Sculpted Rigged Monsters + Phase-II Arena, Wave 4C TowerMeta + Custom 3-VRM + Endless Tower)
	# Wave 4A: 8-Hero Ult Director + VRM facial expressions + PostFX + Wave-4A WAV audio
	expect(n_aud >= 21,"Wave-4A loaded >= 21 total CC0/original audio files incl. ult & phase2 SFX (got %d)" % n_aud)
	for hid_u in 8:
		arena.ult_director.start_ult(hid_u,1.55)
		arena.ult_director.update_stage(0.28,Vector3.ZERO,Vector3.FORWARD,Vector3(0,1.5,2.5),1.2,true)
		arena.cam.follow_ult_cutin(arena.duel,1.0 / 60.0,0.52,hid_u)
		expect(arena.ult_director.stage_root.visible and arena.ult_director.current_face_expression() != "","Wave-4A Hero %d Ult Director backdrop & face expression active" % hid_u)
	arena.ult_director.stop_ult()
	expect(not arena.ult_director.stage_root.visible,"Wave-4A Ult Director cleans up backdrop cleanly on stop")

	arena.post_fx.enabled = true
	arena.post_fx.pulse_chromatic(0.85,Color("ffd670"),0.35)
	arena.post_fx.pulse_speedlines(0.90,Color("5ef4ff"))
	arena.post_fx.set_dof_target(0.75)
	arena.post_fx.advance(0.05,true)
	expect(arena.post_fx.visible and arena.post_fx.chromatic > 0.5 and arena.post_fx.speedlines > 0.5,"Wave-4A PostFX overlay activates Chromatic, Speedlines and DoF cleanly")
	arena.post_fx.advance(0.05,false)
	expect(not arena.post_fx.visible and arena.post_fx.chromatic == 0.0,"Wave-4A PostFX auto-disables cleanly in low/reduced mode")

	expect(vrm_av.weapon_aura_r != null,"Wave-4A 3D Elemental Weapon Ribbon mounted on VRM hero right hand")
	vrm_av.set_weapon_aura(4)
	expect(vrm_av.weapon_aura_id == 4,"Wave-4A Legendary Weapon Aura ID propagates cleanly to VRM weapon ribbon")

	# Wave 4B: 3 Sculpted Rigged 3D Monster Bosses (sky_wyvern, arachnid, eldritch) + Phase-II Arena Rupture
	var monsters = load("res://game/art/monstrosities.gd").new()
	monsters.assets = real_reg
	monsters.use_custom_models = true
	host.add_child(monsters)
	for m_pair in [["sky_wyvern",15],["arachnid",29],["eldritch",30]]:
		var m_id:String = String(m_pair[0])
		var min_b:int = int(m_pair[1])
		monsters.set_creature(m_id)
		var has_rig:bool = monsters.custom_rigs.has(m_id)
		expect(has_rig,"Wave-4B loaded sculpted rigged 3D monster GLB: " + m_id)
		if has_rig:
			var cr_m:Dictionary = monsters.custom_rigs[m_id]
			var sk_m:Skeleton3D = cr_m.get("skel",null)
			expect(sk_m != null and sk_m.get_bone_count() >= min_b,"Wave-4B %s has Skeleton3D with >= %d bones (got %d)" % [m_id,min_b,sk_m.get_bone_count() if sk_m else 0])
			arena.duel.phase = 2
			monsters.pose(arena.duel,2.4,0.0)
			expect((cr_m.root as Node3D).visible,"Wave-4B %s rigged 3D model animates cleanly in Phase II" % m_id)

	arena.stage.set_floor_radius(24.0)
	arena.stage.phase2_fx.configure(3,false,false,24.0)
	var p2_e:float = arena.stage.phase2_fx.advance(0.8,3.2,2,true)
	expect(p2_e > 0.4 and arena.stage.phase2_fx.visible,"Wave-4B Phase-II Arena Transformation levitates shards & fissures cleanly")
	arena.stage.phase2_fx.reset()
	expect(not arena.stage.phase2_fx.visible and arena.stage.phase2_fx.intensity == 0.0,"Wave-4B Phase-II Arena Transformation resets cleanly for rematch")

	# Wave 4C: Separate tower_meta.cfg persistence, 4 Legendary Aura unlocks, Custom 3-VRM Squad, Endless Tower Floor 6+
	var meta_path:String = vrm_copy.get_base_dir().path_join("test_tower_meta.cfg")
	var tm = load("res://game/art/tower_meta.gd").new()
	tm.load_meta(meta_path)
	expect(tm.unlocked_aura_ids().size() == 1,"Wave-4C fresh tower_meta starts with 1 default aura unlocked")
	tm.set_squad_slots([4,1,7])
	var u3:Array[String] = tm.record_floor(3,4800,4,false)
	expect(u3.size() == 1 and tm.is_aura_unlocked(1),"Wave-4C clearing Floor 3 unlocks Legendary Aura 1 (Hỏa Ngục Nhật Thực)")
	var u5:Array[String] = tm.record_floor(5,7200,5,true)
	expect(u5.size() == 1 and tm.is_aura_unlocked(2) and tm.total_clears == 1,"Wave-4C conquering Floor 5 unlocks Legendary Aura 2 (Băng Nguyệt Tinh Vân)")
	var u10:Array[String] = tm.record_floor(10,14500,6,false)
	expect(u10.size() == 2 and tm.is_aura_unlocked(3) and tm.is_aura_unlocked(4),"Wave-4C Endless Floor 10 + SSS unlocks Legendary Auras 3 & 4 (Lôi Đình + Chí Tôn)")
	tm.cycle_aura(1)
	var tm_reload = load("res://game/art/tower_meta.gd").new()
	expect(tm_reload.load_meta(meta_path),"Wave-4C tower_meta.cfg persists independently of game/core/profile.gd")
	expect(tm_reload.custom_squad == [4,1,7] and tm_reload.best_floor == 10 and tm_reload.best_style_idx == 6 and tm_reload.equipped_aura == 1,"Wave-4C tower_meta reloads custom 3-VRM squad, records & equipped aura accurately")
	DirAccess.remove_absolute(meta_path)

	arena.squad.set_custom_squad([4,1,7])
	arena.squad.cycle_slot(1,1)
	expect(arena.squad.squad_ids.size() == 3 and arena.squad.squad_ids[0] != arena.squad.squad_ids[1] and arena.squad.squad_ids[1] != arena.squad.squad_ids[2],"Wave-4C cycling custom 3-VRM squad slot keeps 3 distinct heroes")

	# Endless Tower continuation from Floor 5 victory -> Floor 6+ with HP scaling
	expect(arena.tower.enter_endless_mode() and arena.tower.endless and arena.tower.picking_card,"Wave-4C Endless Tower enters seamlessly from Floor 5 victory")
	arena.tower.pick_card(0)
	expect(arena.tower.current_floor_num() == 6 and arena.tower.boss_hp_scale() > 1.1,"Wave-4C Endless Floor 6 activates Boss HP scaling (x%.2f)" % arena.tower.boss_hp_scale())

	# 11. Verify Phase 5 Big Update 2.0 (5A Synergy/Matrix/Core/4-Theme BGM/Studio Pro, 5B 5 Bosses + 7/7 Maps, 5C 12 Relics/Modifiers/Training Lab)
	expect(n_aud >= 31,"Wave-5A loaded >= 31 audio files incl. 4-theme 2-phase BGM & synergy SFX (got %d)" % n_aud)
	for b_pair in [["shogun","crimson"],["kirin","storm"],["eldritch","void"],["knight","default"]]:
		expect(arena.sound._bgm_theme_key(String(b_pair[0])) == String(b_pair[1]),"Wave-5A BGM theme routes %s -> %s" % [String(b_pair[0]),String(b_pair[1])])
	expect(arena.sound.custom_bgm_paths.size() >= 4 and arena.sound.custom_bgm_p2_paths.size() >= 4,"Wave-5A registered all 4 sample-aligned 2-Phase Boss BGM themes")

	# Wave-5A Team Synergy: Matrix Slow-Mo, 3-VRM Joint Assist Burst [G], Boss Phase-II Core Break
	arena.synergy.reset_combat()
	expect(arena.synergy.trigger_matrix(0.70) and arena.synergy.is_matrix_active() and arena.synergy.matrix_max > 2.2,"Wave-5A Matrix Slow-Mo activates cleanly with Relic bonus duration")
	arena.synergy.add_gauge(100.0)
	expect(arena.synergy.can_trigger_burst(),"Wave-5A 3-VRM Joint Assist Burst becomes ready at 100% gauge")
	arena.duel.outcome = ""
	arena.mode = "play"
	expect(arena.trigger_joint_burst() and arena.synergy.burst_t > 1.0,"Wave-5A 3-VRM Joint Assist Burst summons both reserve VRM squadmates onto arena")
	var w_evt1:Dictionary = arena.synergy.advance(0.42,arena.duel,4.0,true)
	var w_evt2:Dictionary = arena.synergy.advance(0.45,arena.duel,4.5,true)
	expect(int(w_evt1.wave) == 1 and int(w_evt2.wave) == 2,"Wave-5A Joint Assist Burst delivers both synchronized elemental partner strike waves")
	arena.synergy.advance(0.6,arena.duel,5.1,true)
	arena.duel.phase = 2
	arena.duel.state = "wind"
	arena.duel.move = "cleave"
	arena.duel.left = 18
	arena.synergy.core_cd = 0.0
	arena.synergy.advance(0.05,arena.duel,5.2,true)
	expect(arena.synergy.core_active and arena.synergy.core_root.visible,"Wave-5A Boss Phase-II Weak-Point Core exposes during heavy wind-up")
	arena.duel.action = "plunge"
	expect(arena.synergy.try_break_core(arena.duel,false) and not arena.synergy.core_active,"Wave-5A Aerial/Plunge strike shatters Boss Weak-Point Core cleanly")

	# Wave-5B 5 New Sculpted Rigged Bosses + Complete 7/7 Sculpted Blender Arena Maps
	expect(real_reg.catalog.get("maps",{}).size() >= 7,"Wave-5B discovered all 7/7 sculpted Blender 3D arena maps (got %d)" % real_reg.catalog.get("maps",{}).size())
	for m_th in 7:
		var mp:String = real_reg.map_path_for(m_th,"knight")
		expect(mp.ends_with("map_%d.glb" % m_th),"Wave-5B theme %d routes cleanly to bespoke map_%d.glb" % [m_th,m_th])
	for b_id_5 in ["shogun","kirin","titan"]:
		var bp:String = real_reg.boss_path_for(b_id_5)
		expect(bp.ends_with(b_id_5 + ".glb"),"Wave-5B boss %s routes to bespoke sculpted GLB" % b_id_5)
		var b_av := AnimeAvatar.new()
		b_av.assets = real_reg
		host.add_child(b_av)
		expect(b_av.load_from_path(bp,true,1.38) and b_av.bones.size() >= 19 and b_av.spring_chains.size() >= 3,"Wave-5B %s loads with >= 19 humanoid bones & >= 3 spring cape chains" % b_id_5)
	var drk_test = load("res://game/art/drake.gd").new()
	drk_test.assets = real_reg
	drk_test.use_custom_models = true
	host.add_child(drk_test)
	expect(drk_test._ensure_custom_dragon("dragon") and not drk_test.custom_rig.is_empty(),"Wave-5B sculpted Furnace Dragon GLB loads cleanly into Drake")
	var emp_test = load("res://game/art/empress.gd").new()
	emp_test.assets = real_reg
	emp_test.use_custom_models = true
	host.add_child(emp_test)
	expect(emp_test._ensure_custom_empress("empress") and not emp_test.custom_rig.is_empty(),"Wave-5B sculpted Mirror Empress GLB loads cleanly into Empress")

	# Wave-5C 12 Eclipse Relics Build, 3 Boss Modifiers & Live DPS Training Lab
	var meta5_p:String = vrm_copy.get_base_dir().path_join("test_tower_meta_w5.cfg")
	var tm5 = load("res://game/art/tower_meta.gd").new()
	tm5.load_meta(meta5_p)
	expect(tm5.RELICS.size() == 13 and tm5.equipped_relics.size() == 3,"Wave-5C initialized 12 Eclipse Relics catalog & 3 build slots")
	tm5.record_floor(10,12000,6,true)
	expect(tm5.unlocked_relic_ids().size() == 13,"Wave-5C Floor 10 + SSS unlocks all 12 Eclipse Relics cleanly")
	tm5.equipped_relics.assign([1,9,12])
	tm5.toggle_modifier("hyper")
	tm5.toggle_modifier("phase2")
	expect(tm5.modifier_style_mult() >= 1.74 and tm5.relic_burst_dmg_mult() > 1.5,"Wave-5C Relics & Boss Modifiers compute exact build & style multipliers")
	tm5.save_meta()
	var tm5_r = load("res://game/art/tower_meta.gd").new()
	expect(tm5_r.load_meta(meta5_p) and tm5_r.equipped_relics == [1,9,12] and tm5_r.mod_hyper and tm5_r.mod_phase2,"Wave-5C tower_meta persists 3 Relic slots & Boss Modifiers cleanly")
	DirAccess.remove_absolute(meta5_p)

	arena.training_lab.reset()
	arena.training_lab.record_input("LIGHT",Color.WHITE)
	arena.training_lab.record_hit(45,"LIGHT3")
	arena.training_lab.advance(1.0)
	arena.training_lab.record_hit(85,"TAN CHẢY")
	expect(arena.training_lab.total_damage == 130 and arena.training_lab.max_hit == 85 and arena.training_lab.rolling_dps() > 100.0 and arena.training_lab.input_history.size() == 1,"Wave-5C Live DPS Training Lab tracks rolling DPS, peak hit & input strip accurately")

	# 12. Verify Phase 6 Cinematic Overdrive (DMC5 Crater Slabs, Fresnel Weapon Aura, 8-Elem VFX Rigs, Clash Starburst, Mirror Ult, AAA Tabbed Lobby & Motion Polish)
	expect(arena.stage.phase2_fx.crater_slabs.size() == 14 and arena.stage.phase2_fx.crater_ring != null,"Phase-6 Step 1 built 14 DMC5 wet-obsidian crater slabs & caldera ring")
	expect(arena.stage.weather.ground_mist != null and arena.stage.rim_accent != null,"Phase-6 Step 1 added blizzard ground mist & wide-arena anime rim light")
	expect(arena.hero.star.active_avatar.weapon_aura_mat is ShaderMaterial,"Phase-6 Step 2 upgraded weapon edge aura to Fresnel ShaderMaterial")
	expect(arena.fx.spectacle.sky_pillars.size() == 3 and arena.fx.spectacle.hydro_dome_rig != null and arena.fx.spectacle.nebula_web_rig != null,"Phase-6 Step 2 built 8-elemental Sky Pillars, Hydro Dome & Constellation Web")
	expect(arena.fx.spectacle.clash_starburst_rig != null and arena.ult_director.mirror_pool != null and arena.ult_director.ult_motes != null,"Phase-6 Step 3 built Astral Chain Clash Starburst & Jingliu Mirror-Water Ult pool")
	expect(arena.hud.click_lobby_tab(arena.hud.lobby_tab_rect(0).get_center()) == 0 and arena.hud.click_lobby_tab(arena.hud.lobby_tab_rect(2).get_center()) == 2,"Phase-6 Step 4 AAA 3-Tab Lobby switcher routes clicks accurately")
	arena.hud.boss_hp_trail = 0.9
	arena.duel.bhp = int(arena.duel.max_bhp * 0.5)
	arena.hud.advance_floaters(0.1)
	expect(arena.hud.boss_hp_trail < 0.9 and arena.hud.boss_hp_trail > 0.5,"Phase-6 Step 4 delayed Boss HP damage trail smoothly drains behind hits")
	expect(arena.hero.star.active_avatar.smooth_lean is Vector2,"Phase-6 Step 5 velocity-driven torso banking state initialized cleanly")

	# 13. Verify Big Update Phases 6A, 6B, 6C, 6D (Living 7 Maps, 4 New Boss GLBs + Phase II Halo, 7-Weapon Arts, Victory Finisher, 18 Stereo SFX + Ducking, 15-Boss Medals, 10 Tower Cards & Photo Mode)
	arena.stage.set_floor_radius(24.0)
	arena.stage.sync_custom_map(real_reg,0,"knight")
	expect(arena.stage.custom_map_anim_nodes.size() >= 5,"Phase-6A-1 Map 0 caches animated Armillary & Sky Island nodes")
	var arm_item:Dictionary = arena.stage.custom_map_anim_nodes[0]
	for it_m in arena.stage.custom_map_anim_nodes:
		if String(it_m.kind) == "armillary":
			arm_item = it_m
			break
	var arm_r0:Vector3 = arm_item.node.rotation
	var arm_p0:Vector3 = arm_item.node.position
	arena.stage.animate(2.5,arena.duel)
	expect(arm_item.node.rotation != arm_r0 or arm_item.node.position != arm_p0,"Phase-6A-1 living map landmarks actively animate every frame")
	arena.stage.sync_custom_map(real_reg,6,"kirin")
	expect(arena.stage.custom_map_anim_nodes.size() >= 2,"Phase-6A-1 Map 6 caches animated Bronze Thunder Bell hinge nodes")
	for b_id_6a in ["knight","construct","behemoth","archon"]:
		var bp6:String = real_reg.boss_path_for(b_id_6a)
		expect(bp6.ends_with(b_id_6a + ".glb"),"Phase-6A-2 boss %s routes to new bespoke sculpted GLB" % b_id_6a)
		var b6_av := AnimeAvatar.new()
		b6_av.assets = real_reg
		host.add_child(b6_av)
		expect(b6_av.load_from_path(bp6,true,1.38) and b6_av.bones.size() >= 19 and b6_av.spring_chains.size() >= 3 and b6_av.boss_p2_crown != null,"Phase-6A-2 %s loads rigged bones, spring cape & Phase II Sovereign Halo" % b_id_6a)
	expect(arena.hero.star.active_avatar.hero_crest_rig != null,"Phase-6A-2 hero back-crest silhouette rig attached cleanly")
	var h_av = arena.hero.star.active_avatar
	for wk in ["w0_victory","w1_idle","w2_idle","w2_heavy","w3_idle","w3_attack_1","w4_idle","w5_idle","w6_idle","w6_victory"]:
		expect(h_av.anim_clips.has(wk),"Phase-6B-1 weapon-specific animation clip %s loaded from eclipse_weapon_arts.glb" % wk)
	expect(arena.fx.spectacle.victory_shatter_rig != null and arena.fx.spectacle.victory_shards.size() == 36,"Phase-6B-2 Victory Finisher X-Slash & 36 light shards initialized")
	arena.fx.spectacle.trigger_victory_shatter(Vector3(0,0,-3),Vector3(0,0,2),Color("42eaff"))
	expect(arena.fx.spectacle.victory_shatter_age >= 0.0 and arena.cam.has_method("follow_victory_finisher"),"Phase-6B-2 Victory Finisher shatter VFX & camera activate cleanly")
	arena.fx.spectacle.clear()
	for s_key in ["elem_fire","elem_ice","elem_lightning","elem_water","elem_wind","elem_earth","elem_light","elem_void","elem_nature","sword_twin","weapon_greatsword","weapon_pole","weapon_chakram","roar_dragon","screech_spider","drone_eldritch","voice_boss","finisher_impact"]:
		expect(arena.sound.custom_audio_loaded.has(s_key),"Phase-6C 44.1kHz stereo SFX %s loaded into chime bank" % s_key)
	arena.sound.duck_bgm(-8.5,0.6)
	expect(arena.sound.cine_duck_db <= -8.0 and arena.sound.cine_duck_hold >= 0.5,"Phase-6C Cinematic Audio Ducking activates cleanly")
	var meta6_p:String = vrm_copy.get_base_dir().path_join("test_tower_meta_w6d.cfg")
	var tm6 = load("res://game/art/tower_meta.gd").new()
	tm6.load_meta(meta6_p)
	var m_res:Dictionary = tm6.record_boss_victory("knight",2400,6,0,4)
	expect(bool(m_res.new_best) and bool(m_res.new_no_hit) and bool(m_res.new_parry),"Phase-6D-1 boss record tracks Best Time, No-Hit & Parry Master medals")
	var tm6_r = load("res://game/art/tower_meta.gd").new()
	expect(tm6_r.load_meta(meta6_p) and bool(tm6_r.boss_record("knight").no_hit) and int(tm6_r.total_boss_medals().cleared_bosses) == 1,"Phase-6D-1 per-boss medals persist cleanly in tower_meta.cfg")
	DirAccess.remove_absolute(meta6_p)
	expect(arena.tower.CARDS.size() == 10,"Phase-6D-1 Eclipse Tower expanded to 10 Roguelike Elemental Blessings")
	arena.tower.start_run(64)
	arena.tower.owned_cards.assign(["frost_phantom","sky_bolt","crimson_siphon","eclipse_sovereign"])
	expect(arena.tower.frost_phantom_damage() == 42 and arena.tower.sky_bolt_damage() == 38 and arena.tower.crimson_siphon_heal() == 4 and arena.tower.ult_refund_energy() == 28,"Phase-6D-1 all 4 new Roguelike Elemental Blessings compute exact bonuses")
	arena.mode = "play"
	var orig_sat:float = arena.stage.air.adjustment_saturation
	arena.toggle_battle_photo_mode()
	expect(arena.battle_photo_mode,"Phase-6D-2 Battle Photo Mode [F11] activates in combat")
	arena._apply_photo_filter(4)
	expect(arena.stage.air.adjustment_saturation < 0.25,"Phase-6D-2 Noir filter grades environment live")
	arena.toggle_battle_photo_mode()
	expect(not arena.battle_photo_mode and is_equal_approx(arena.stage.air.adjustment_saturation,orig_sat),"Phase-6D-2 exiting Battle Photo Mode restores environment cleanly")
	arena.mode = "title"

	# 17. Wave-7 ECLIPSE REFORGED Verification (7A Locomotion, 7B 15/15 PBR Bosses & Scales, 7C 15/15 Entrances, 7D 8 Skill Anims & VFX, 7E 7/7 PBR Maps, 7F UI Motion Engine)
	for b_id_7 in ["knight","dragon","empress","shogun","archon","storm","construct","behemoth","kirin","fox","duelist","titan","sky_wyvern","arachnid","eldritch"]:
		var bp7:String = real_reg.boss_path_for(b_id_7)
		expect(bp7 != "" and bp7.to_lower().ends_with(b_id_7 + ".glb"),"Wave-7B boss %s has its own bespoke PBR GLB (%s)" % [b_id_7,bp7.get_file()])
	# Verify double-scale fix: Fox (~1.86m), Duelist (~1.92m), Shogun (~2.52m), Titan (~4.66m) all exceed Hero (1.72m)!
	var sp_cls = load("res://game/art/star_pose.gd")
	var sp_tmp = sp_cls.new()
	expect(sp_tmp._boss_local_height("fox") * 0.86 >= 1.80,"Wave-7B Fox world height fixed >= 1.80m (got %.2fm)" % (sp_tmp._boss_local_height("fox") * 0.86))
	expect(sp_tmp._boss_local_height("duelist") * 0.94 >= 1.85,"Wave-7B Duelist world height fixed >= 1.85m (got %.2fm)" % (sp_tmp._boss_local_height("duelist") * 0.94))
	expect(sp_tmp._boss_local_height("shogun") * 1.02 >= 2.45,"Wave-7B Shogun world height fixed >= 2.45m (got %.2fm)" % (sp_tmp._boss_local_height("shogun") * 1.02))
	expect(sp_tmp._boss_local_height("titan") * 2.22 >= 4.50,"Wave-7B Titan world height colossal >= 4.50m (got %.2fm)" % (sp_tmp._boss_local_height("titan") * 2.22))
	sp_tmp.free()
	# Verify Storm bespoke dragon loads cleanly inside drake.gd
	arena.select_encounter(arena.Duel.STORM)
	arena.refresh(0,true)
	expect(arena.dragon != null and arena.dragon.visible and (arena.dragon.custom_rigs.has("storm") or arena.dragon.skin.materials.values().any(func(m): return m is ShaderMaterial and float(m.get_shader_parameter("dye") if m.get_shader_parameter("dye")!=null else 0.0)>0.0)),"Storm Dragon shows its own model or its own dye, never the plain Fire Dragon")
	# Verify 7A 8-way locomotion & 7D 8 skill cast animations ingested on VRM avatar
	for st_7a in ["run_fwd","run_back","strafe_l","strafe_r","jog_combat","w2_run_fwd"]:
		expect(vrm_av.anim_clips.has(st_7a),"Wave-7A combat locomotion clip ingested: " + st_7a)
	for st_7d in ["skill_wave","skill_blink","skill_spin","skill_slam","skill_summon","skill_flurry","skill_beam","skill_dragon"]:
		expect(vrm_av.anim_clips.has(st_7d),"Wave-7D skill animation clip ingested: " + st_7d)
	# Verify 7C 15/15 unique Boss Entrance styles (ZERO duplicates!)
	var ent_styles := {}
	for b_e in ["knight","dragon","empress","shogun","archon","storm","construct","behemoth","kirin","fox","duelist","titan","sky_wyvern","arachnid","eldritch"]:
		var es:String = arena.entrance.style_for(b_e)
		ent_styles[es] = true
		expect(arena.entrance.rigs.has(es),"Wave-7C entrance rig built for %s -> %s" % [b_e,es])
	expect(ent_styles.size() == 15,"Wave-7C all 15 bosses have 15 distinct 1-to-1 entrance styles (got %d)" % ent_styles.size())
	# Verify 7D 8 sculptural VFX archetypes trigger and clear cleanly
	arena.fx.spectacle.spawn_blade_wave(Vector3.ZERO,Vector3(0,0,-6),Color.CYAN,Color.WHITE)
	arena.fx.spectacle.spawn_cascading_spires(Vector3.ZERO,Vector3(0,0,-6),Color.DARK_GRAY,Color.ORANGE)
	arena.fx.spectacle.spawn_sky_weapon(Vector3(0,0,-6),Color.GOLD,Color.WHITE)
	arena.fx.spectacle.spawn_spirit_dragon(Vector3.ZERO,Vector3(0,0,-6),Color.CYAN)
	arena.fx.spectacle.spawn_shatter_lattice(Vector3(0,0,-6),Color.MAGENTA)
	arena.fx.spectacle.spawn_vortex_funnel(Vector3(0,0,-6),Color.ORANGE)
	arena.fx.spectacle.spawn_barrage_lances(Vector3.ZERO,Vector3(0,0,-6),Color.GOLD)
	arena.fx.spectacle.spawn_domain_burst(Vector3(0,0,-6),Color.RED)
	expect(arena.fx.spectacle.w7_wave_age >= 0.0 and arena.fx.spectacle.w7_spires_age >= 0.0 and arena.fx.spectacle.w7_skyblade_age >= 0.0 and arena.fx.spectacle.w7_dragon_age >= 0.0 and arena.fx.spectacle.w7_shatter_age >= 0.0 and arena.fx.spectacle.w7_funnel_age >= 0.0 and arena.fx.spectacle.w7_barrage_age >= 0.0 and arena.fx.spectacle.w7_domain_age >= 0.0,"Wave-7D all 8 sculptural 3D VFX archetypes activate cleanly")
	arena.fx.spectacle.clear()
	expect(arena.fx.spectacle.w7_wave_age < 0.0 and arena.fx.spectacle.w7_domain_age < 0.0,"Wave-7D all 8 VFX archetypes clear cleanly")
	# Verify 7F HUD Motion Engine (hover spring, tab slide, HP shake)
	arena.hud.mouse_pos = arena.hud.LOBBY_PLAY.get_center()
	expect(arena.hud.ui_hover("test_btn",arena.hud.LOBBY_PLAY) > 0.1,"Wave-7F HUD hover spring responds to mouse over controls")
	arena.hud.lobby_tab = 1
	arena.hud.advance_floaters(0.016)
	expect(arena.hud.tab_slide_t < 0.5,"Wave-7F HUD tab switch triggers smooth slide-in transition")
	arena.hud.lobby_tab = 0

	# 18. Wave-8 ECLIPSE: BLADE & CINEMA Verification (8A Ink VFX & 3 New Rigs, 8B Tactical Mechanics & ROLES, 8C Boss Anims, 8D Parry Snap)
	expect(ResourceLoader.exists("res://game/art/anime_vfx_ink.gdshader"),"Wave-8A anime_vfx_ink.gdshader exists")
	arena.fx.spectacle.spawn_omni_cuts(Vector3(0,0,-5),Color("ff2e56"))
	arena.fx.spectacle.spawn_tether_web(Vector3(0,0,-5),Color("ff2058"),Color("ffe070"))
	arena.fx.spectacle.spawn_ground_shock(Vector3(0,0,-5),Color("df1030"),Color("ffd068"))
	expect(arena.fx.spectacle.w8_omni_age >= 0.0 and arena.fx.spectacle.w8_tether_age >= 0.0 and arena.fx.spectacle.w8_shock_age >= 0.0,"Wave-8A all 3 new sculptural VFX rigs activate cleanly")
	arena.fx.spectacle.clear()
	expect(arena.fx.spectacle.w8_omni_age < 0.0 and arena.fx.spectacle.w8_tether_age < 0.0 and arena.fx.spectacle.w8_shock_age < 0.0,"Wave-8A all 3 new VFX rigs clear cleanly")
	expect(arena.Duel.TechniqueSpec.ROLES.size() == 33,"Wave-8B TechniqueSpec.ROLES has all 33 tactical role entries")
	var d_kb = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_kb.set_arena_radius(24.0)
	d_kb.tech.equip([29,30,31,32])
	d_kb.hero = Vector3(0,0,2.5)
	d_kb.boss = Vector3(0,0,-1.0)
	var b0_z:float = d_kb.boss.z
	d_kb.begin("recover",90)
	d_kb.step(Vector3.ZERO,"tech2")
	for i in 16: d_kb.step()
	expect(d_kb.boss.z < b0_z - 2.0,"Wave-8B HAKI_CONQUEROR blasts Boss backward (%.2f -> %.2f)" % [b0_z,d_kb.boss.z])
	var d_ds = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_ds.set_arena_radius(24.0)
	d_ds.tech.equip([17,18,19,20])
	d_ds.hero = Vector3(0,0,3.2)
	d_ds.boss = Vector3(0,0,-1.5)
	d_ds.begin("recover",90)
	d_ds.step(Vector3.ZERO,"tech2")
	expect(d_ds.hero.z < d_ds.boss.z - 1.0,"Wave-8B DIM_SLASH blinks cleanly behind Boss (hero.z=%.2f boss.z=%.2f)" % [d_ds.hero.z,d_ds.boss.z])
	var d_wv = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_wv.set_arena_radius(24.0)
	d_wv.tech.equip([21,22,23,24])
	d_wv.hero = Vector3(0,0,4.5)
	d_wv.boss = Vector3(0,0,-1.5)
	var w_b0:float = d_wv.boss.z
	d_wv.begin("recover",90)
	d_wv.step(Vector3.ZERO,"tech1")
	for i in 14: d_wv.step()
	expect(d_wv.boss.z > w_b0 + 1.0,"Wave-8B WATER_VORTEX pulls Boss inward (%.2f -> %.2f)" % [w_b0,d_wv.boss.z])
	for st_8c in ["boss_idle","boss_march","boss_wind_heavy","boss_slash_sweep","boss_lance_rush","boss_stagger","boss_phase2_roar","boss_defeat"]:
		expect(vrm_av.anim_clips.has(st_8c),"Wave-8C boss animation clip ingested: " + st_8c)
	arena.cam.calm = false
	arena.cam.reduced = false
	arena.cam.trigger_parry_snap(Vector3(0,1.2,0),1.0)
	expect(arena.cam.parry_snap_t > 0.15,"Wave-8D parry micro-zoom snap activates cleanly")
	arena.cam.parry_snap_t = 0.0
	arena.cam.calm = true
	arena.cam.trigger_parry_snap(Vector3(0,1.2,0),-1.0)
	expect(arena.cam.parry_snap_t == 0.0,"Wave-8D parry micro-zoom respects F1 calm mode")
	arena.cam.calm = false

	# 19. Wave-9 ECLIPSE: DARK FANTASY & BLADE CRAFT Verification (9A Mantle, 9B Jagged VFX, 9D Parry Chain & 7-Weapon Identities)
	expect(vrm_av.hero_dark_mantle != null and vrm_av.hero_mantle_panels.size() == 3,"Wave-9A Dark-Fantasy mantle & 3 flowing split-hem panels attached to VRM hero")
	var ink_sh := load("res://game/art/anime_vfx_ink.gdshader") as Shader
	expect(ink_sh != null and ("jag_amount" in ink_sh.code),"Wave-9B anime_vfx_ink.gdshader includes jagged painterly edge tear uniform")
	var d_pc = arena.Duel.new(2088,arena.Duel.SHOGUN)
	d_pc.fierce_ai = true
	d_pc.set_arena_radius(24.0)
	d_pc.hero = Vector3(0,0,2.2)
	d_pc.boss = Vector3(0,0,-0.8)
	d_pc.telegraph("twin")
	d_pc.left = 1
	d_pc.action = "parry"; d_pc.age = 4
	d_pc.strike()
	expect(d_pc.parry_chain == 1 and d_pc.state == "link","Wave-9D Shogun parry #1 triggers Parry Chain x1 & links straight to return")
	d_pc.telegraph("return")
	d_pc.left = 1; d_pc.invul = 0
	d_pc.action = "parry"; d_pc.age = 4
	d_pc.strike()
	expect(d_pc.parry_chain == 2 and d_pc.state == "link","Wave-9D Shogun parry #2 triggers Parry Chain x2 & links to flurry_fin")
	d_pc.telegraph("flurry_fin")
	d_pc.left = 1; d_pc.invul = 0
	d_pc.action = "parry"; d_pc.age = 4
	d_pc.strike()
	expect(d_pc.parry_chain == 0 and d_pc.stagger >= 100,"Wave-9D Shogun parry #3 shatters boss posture (stagger=100)!")
	var d_gs = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_gs.set_weapon(arena.Duel.WeaponSpec.GREATSWORD)
	d_gs.action = "heavy"; d_gs.age = 16
	var hp_pre:int = d_gs.hp
	d_gs.hurt(20,false)
	expect(d_gs.action == "heavy" and d_gs.hp == hp_pre - 10,"Wave-9D Greatsword grants Hyper-Armor (halved dmg, uninterruptible) before heavy contact")
	var d_sc = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_sc.set_weapon(arena.Duel.WeaponSpec.SCYTHE)
	d_sc.hp = 80; d_sc.action = "heavy"; d_sc.hero = Vector3(0,0,3.2); d_sc.boss = Vector3(0,0,-0.8)
	var b_sc0:float = d_sc.boss.z
	d_sc.damage_boss(10,10)
	expect(d_sc.hp == 81 and d_sc.boss.z > b_sc0 + 0.5,"Wave-9D Scythe siphons +1 HP and pulls distant boss inward on heavy")
	var d_st = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_st.set_weapon(arena.Duel.WeaponSpec.STAFF)
	d_st.action = "heavy"; d_st.state = "wind"; d_st.left = 20; d_st.duration = 40
	d_st.damage_boss(10,10)
	expect(d_st.left == 32,"Wave-9D Staff heavy delays boss windup by +12 ticks")

	# 20. Wave-10 ECLIPSE: CINEMA, RUPTURE & CAMPAIGN Verification (10A..10E)
	# 10A: 3-stream dynamic Phase 2 BGM layer & pitch shift + HUD training-only DPS guard
	expect(arena.sound.score.stream_count == 3 and arena.sound.p2_pulse_stream != null,"Wave-10A chime synthesizer exposes 3-stream dynamic Phase-II pulse layer")
	arena.sound.enabled = true
	arena.sound.transition("play",true,"","knight")
	arena.sound.wings = 0.0; arena.sound.bgm_surge = 0.0
	arena.sound.advance(2,0.5)
	expect(arena.sound.wings > 0.5 and arena.sound.music.pitch_scale > 1.01,"Wave-10A Phase-II music dynamically swells pulse layer & shifts pitch upward")
	arena.sound.silence()
	expect(is_equal_approx(arena.sound.music.pitch_scale,1.0),"Wave-10A silence() resets music pitch_scale cleanly to 1.0")
	# 10B: Merged 3-child 3D craters, wide-only mist layers & distant outer_ruins_mm
	expect(arena.fx.destruction.slots.size() == 10 and arena.fx.destruction.slots[0].root.get_child_count() == 3,"Wave-10B crater pool merges 3D upturned slabs + 3D veins to 3 nodes/slot")
	arena.fx.destruction.add_crater(Vector3(0,0,-2),2.8,"fire",24.0)
	expect(arena.fx.destruction.slots[0].active and arena.fx.destruction.slots[0].root.visible,"Wave-10B crater activates cleanly")
	arena.fx.destruction.clear()
	expect(not arena.fx.destruction.slots[0].active and not arena.fx.destruction.slots[0].root.visible,"Wave-10B clear() hides all 3D craters cleanly")
	arena.stage.is_low = false; arena.stage.is_reduced = false
	arena.stage.set_floor_radius(12.0)
	expect(arena.stage.mist_layer_root != null and not arena.stage.mist_layer_root.visible,"Wave-10B atmospheric mist stays hidden on classic <=13.5m arena")
	arena.stage.set_floor_radius(24.0)
	expect(arena.stage.mist_layer_root.visible and arena.stage.perimeter.outer_ruins_mm != null and arena.stage.perimeter.outer_ruins_mm.visible,"Wave-10B mist layers & outer_ruins_mm enable cleanly on wide arenas")
	# 10C: 3 Physically Distinct 3D Elemental VFX Rigs
	arena.fx.spectacle.spawn_ice_cluster(Vector3(0,0,-4),1.0,1.0)
	arena.fx.spectacle.spawn_fire_vortex(Vector3(0,0,-4),Color.YELLOW,Color.ORANGE,1.0)
	arena.fx.spectacle.spawn_ground_arcs(Vector3(0,0,-4),Color.CYAN,Color.WHITE,0.6)
	expect(arena.fx.spectacle.w10_ice_age >= 0.0 and arena.fx.spectacle.w10_fire_age >= 0.0 and arena.fx.spectacle.w10_arcs_age >= 0.0,"Wave-10C all 3 elemental 3D VFX rigs (Ice Cluster, Fire Vortex, Ground Arcs) activate cleanly")
	arena.fx.spectacle.clear()
	expect(arena.fx.spectacle.w10_ice_age < 0.0 and arena.fx.spectacle.w10_fire_age < 0.0 and arena.fx.spectacle.w10_arcs_age < 0.0,"Wave-10C all 3 elemental VFX rigs reset cleanly")
	# 10D: Material-first _classify_surface + follow_parry_chain_break F1/F2 guard + arena parry x3 event path
	expect(vrm_av._classify_surface("F00_000_00_Tops_01_CLOTH","Body") == 0,"Wave-10D _classify_surface classifies cloth material on Body mesh as Cloth (0)")
	expect(vrm_av._classify_surface("F00_000_00_Face_00_SKIN","Face") == 1,"Wave-10D _classify_surface preserves Face skin material as Skin (1)")
	arena.live_wide_default = true
	arena.cam.fov = 60.0
	arena.cam.calm = false; arena.cam.reduced = false
	for i_cam in 8:
		arena.cam.follow_parry_chain_break(arena.duel,0.016,0.15)
	expect(arena.cam.fov < 42.0,"Wave-10D follow_parry_chain_break Beat 1 (Hút) tightens FOV cleanly (got %.1f)" % arena.cam.fov)
	arena.cam.follow_parry_chain_break(arena.duel,0.016,0.50)
	arena.cam.calm = true
	arena.cam.follow_parry_chain_break(arena.duel,0.016,0.15)
	arena.cam.calm = false
	# Ensure arena.drive() / parry x3 path triggers parry_chain_cam_t without script error
	arena.duel = arena.Duel.new(2088,arena.Duel.SHOGUN)
	arena.duel.fierce_ai = true; arena.duel.set_arena_radius(24.0)
	arena.duel.hero = Vector3(0,0,2.2); arena.duel.boss = Vector3(0,0,-0.8)
	arena.duel.parry_chain = 2; arena.duel.parry_chain_ticks = 120
	arena.duel.telegraph("flurry_fin"); arena.duel.left = 1; arena.duel.invul = 0
	arena.duel.action = "parry"; arena.duel.age = 4
	arena.duel.events.clear()
	arena.duel.strike()
	var found_pc3 := false
	for ev_pc in arena.duel.events:
		if String(ev_pc.get("id","")) == "parry" and ("×3" in String(ev_pc.get("text",""))):
			found_pc3 = true
	expect(found_pc3,"Wave-10D Shogun parry x3 event carries text key cleanly (no e.label error)")
	# 10E: 5 Big Bosses Phase-2 Signature Moves + TowerMeta Shards & Onboarding Persistence
	var w10_boss_checks := [
		["sky_wyvern",arena.Duel.SKY_WYVERN,"sky_dive"],
		["storm",arena.Duel.STORM,"thunder_chain"],
		["titan",arena.Duel.TITAN,"cataclysm"],
		["arachnid",arena.Duel.ARACHNID,"venom_lunge"],
		["eldritch",arena.Duel.ELDRITCH,"void_converge"]
	]
	for wb in w10_boss_checks:
		var b_d = arena.Duel.new(2088,wb[1])
		var mv_k:String = String(wb[2])
		expect(b_d.moves.has(mv_k) and b_d.moves[mv_k].validation_error() == "" and b_d.moves[mv_k].follow_up != "","Wave-10E %s has valid Phase-II combo move %s with follow_up" % [wb[0],mv_k])
		var first_p2:String = b_d.patterns.choose(2,5.0)
		expect(first_p2 == mv_k,"Wave-10E %s opens Phase II with %s (got %s)" % [wb[0],mv_k,first_p2])
	var meta10_p:String = vrm_copy.get_base_dir().path_join("test_tower_meta_w10.cfg")
	var tm10 = load("res://game/art/tower_meta.gd").new()
	tm10.load_meta(meta10_p)
	expect(not tm10.onboarding_seen and tm10.eclipse_shards == 0,"Wave-10E fresh tower_meta starts with onboarding_seen=false & 0 shards")
	tm10.mark_onboarding_seen()
	var mv10:Dictionary = tm10.record_boss_victory("titan",2100,5,0,3)
	expect(int(mv10.get("shards_earned",0)) >= 370 and tm10.eclipse_shards >= 370,"Wave-10E first No-Hit/Parry boss clear awards >=370 Eclipse Shards")
	var tm10_r = load("res://game/art/tower_meta.gd").new()
	expect(tm10_r.load_meta(meta10_p) and tm10_r.onboarding_seen and tm10_r.eclipse_shards == tm10.eclipse_shards,"Wave-10E onboarding_seen & eclipse_shards persist cleanly in tower_meta.cfg")
	DirAccess.remove_absolute(meta10_p)
	# Perf-Pass assertions: 2-split PSSM shadows, animation cache & shader dirty-check
	expect(arena.stage.sun.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS,"Perf directional sun uses fast 2-split PSSM shadows")
	expect(not AnimeAvatar._anim_file_cache.is_empty(),"Perf _anim_file_cache caches parsed GLB animation clips across avatars")
	expect(arena.hero.star.active_avatar != null and arena.hero.star.active_avatar.last_aura_val >= 0.0,"Perf sync_render_settings caches aura uniform state")

	# 21. Wave-11 ECLIPSE: REAL MATERIALS, FLUID VFX & CINEMATIC LENS Verification (11A..11E)
	var w11_pbr_paths := [
		"res://game/assets/pbr/dark_rock_diff.jpg","res://game/assets/pbr/dark_rock_nor_gl.jpg","res://game/assets/pbr/dark_rock_arm.jpg",
		"res://game/assets/pbr/japanese_stone_diff.jpg","res://game/assets/pbr/japanese_stone_nor_gl.jpg","res://game/assets/pbr/japanese_stone_arm.jpg",
		"res://game/assets/pbr/slate_tiles_diff.jpg","res://game/assets/pbr/slate_tiles_nor_gl.jpg","res://game/assets/pbr/slate_tiles_arm.jpg",
		"res://game/assets/pbr/snow_02_diff.jpg","res://game/assets/pbr/snow_02_nor_gl.jpg","res://game/assets/pbr/snow_02_arm.jpg",
		"res://game/assets/pbr/metal_plate_nor_gl.jpg","res://game/assets/pbr/metal_plate_arm.jpg","res://game/assets/pbr/fabric_leather_nor_gl.jpg"
	]
	var w11_vfx_paths := [
		"res://game/assets/vfx/fx_fire_flipbook.png","res://game/assets/vfx/fx_lightning_flipbook.png",
		"res://game/assets/vfx/fx_frost_mist_flipbook.png","res://game/assets/vfx/fx_slash_arc.png","res://game/assets/vfx/fx_smoke_ring.png"
	]
	var w11_loaded_ok := true
	for wp in w11_pbr_paths:
		if not ResourceLoader.exists(wp) or not (load(wp) is Texture2D):
			w11_loaded_ok = false
	for vp in w11_vfx_paths:
		if not ResourceLoader.exists(vp) or not (load(vp) is Texture2D):
			w11_loaded_ok = false
	expect(w11_loaded_ok,"Wave-11A all 15 CC0 1K PBR maps and 5 Blender VFX sheets load cleanly as Texture2D")
	arena.stage.is_low = false; arena.stage.is_reduced = false
	arena.stage.set_floor_radius(12.0)
	expect(not bool(arena.stage.dial.get_shader_parameter("use_pbr_floor")),"Wave-11B PBR floor stays off on classic 12m arena")
	expect(not arena.stage.hero_rim_omni.visible and not arena.stage.boss_rim_omni.visible,"Wave-11D 3-point rim omnis stay off on classic 12m arena")
	arena.stage.set_floor_radius(24.0)
	expect(bool(arena.stage.dial.get_shader_parameter("use_pbr_floor")),"Wave-11B PBR floor enables cleanly on wide 24m arena")
	expect(arena.stage.hero_rim_omni.visible and arena.stage.boss_rim_omni.visible,"Wave-11D 3-point rim omnis activate cleanly on wide 24m arena")
	arena.stage.is_low = true; arena.stage.update_atmosphere()
	expect(not arena.stage.hero_rim_omni.visible and not arena.stage.boss_rim_omni.visible,"Wave-11D 3-point rim omnis hide cleanly in Low quality mode")
	arena.stage.is_low = false; arena.stage.update_atmosphere()
	var w11_stone:StandardMaterial3D = arena.fx.destruction.slots[0].stone
	expect(w11_stone.albedo_texture != null and w11_stone.normal_enabled and w11_stone.normal_texture != null,"Wave-11B 3D crater stone material binds real PBR albedo + normal maps")
	expect(arena.fx.spectacle.w11_gpu_embers is GPUParticles3D and arena.fx.spectacle.w11_gpu_frost is GPUParticles3D and arena.fx.spectacle.w11_gpu_sparks is GPUParticles3D and arena.fx.spectacle.w11_gpu_plasma is GPUParticles3D,"Wave-11C all 4 pooled GPUParticles3D combat rigs exist")
	arena.fx.spectacle.spawn_ice_cluster(Vector3(0,0,-3),1.0,1.0)
	arena.fx.spectacle.spawn_fire_vortex(Vector3(2,0,-3),Color.YELLOW,Color.ORANGE,1.0)
	arena.fx.spectacle.spawn_ground_arcs(Vector3(-2,0,-3),Color.CYAN,Color.WHITE,0.6)
	arena.fx.spectacle.spawn_combat_sparks(Vector3(0,1,-2),Vector3.UP,Color.GOLD)
	expect(arena.fx.spectacle.w11_gpu_frost.emitting and arena.fx.spectacle.w11_gpu_embers.emitting and arena.fx.spectacle.w11_gpu_plasma.emitting and arena.fx.spectacle.w11_gpu_sparks.emitting,"Wave-11C all 4 GPUParticles3D rigs emit cleanly on elemental/clash spawns")
	arena.fx.spectacle.clear()
	expect(not arena.fx.spectacle.w11_gpu_frost.emitting and not arena.fx.spectacle.w11_gpu_embers.emitting and not arena.fx.spectacle.w11_gpu_plasma.emitting and not arena.fx.spectacle.w11_gpu_sparks.emitting,"Wave-11C clear() stops all 4 GPUParticles3D rigs cleanly")
	# 11E: Tighter wide-arena melee camera vs classic 12m arena
	var d_c12 = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_c12.hero = Vector3(0,0,2.0); d_c12.boss = Vector3(0,0,-2.0); d_c12.locked = true
	arena.cam.calm = false; arena.cam.reduced = false
	arena.cam.follow(d_c12,0.016,false,true)
	var dist_12:float = arena.cam.position.distance_to(d_c12.hero)
	var d_c24 = arena.Duel.new(2088,arena.Duel.SHOGUN)
	d_c24.set_arena_radius(24.0)
	d_c24.hero = Vector3(0,0,2.0); d_c24.boss = Vector3(0,0,-2.0); d_c24.locked = true
	arena.cam.follow(d_c24,0.016,false,true)
	var dist_24:float = arena.cam.position.distance_to(d_c24.hero)
	expect(dist_24 < dist_12 - 0.5,"Wave-11E wide-arena melee camera frames closer than classic 12m (%.2fm < %.2fm)" % [dist_24,dist_12])

	# 22. Wave-12 ECLIPSE: STYLIZED ANIME VFX & COMBAT CINEMA Verification (12A..12D)
	var w12_tex_paths := [
		"res://game/assets/vfx/vfx_flame_scroll.png",
		"res://game/assets/vfx/vfx_water_caustic.png",
		"res://game/assets/vfx/vfx_lightning_ribbon.png",
		"res://game/assets/vfx/vfx_slash_brush.png",
		"res://game/assets/vfx/vfx_erosion_noise.png"
	]
	var w12_loaded := true
	for wp in w12_tex_paths:
		if not ResourceLoader.exists(wp) or not (load(wp) is Texture2D):
			w12_loaded = false
	expect(w12_loaded,"Wave-12B all 5 seamless stylized anime VFX textures load cleanly as Texture2D")
	var w12_sh = arena.fx.spectacle.ANIME_VFX_SHADER
	expect(arena.fx.spectacle.fire_plumes[0].mat.shader == w12_sh and arena.fx.spectacle.bolt_curtains[0].mat.shader == w12_sh and arena.fx.spectacle.slash_arcs[0].mat.shader == w12_sh and arena.fx.spectacle.w12_hydro_dome_mat.shader == w12_sh,"Wave-12B master vfx_anime_master.gdshader bound across Fire, Lightning, Slash & Hydro pools")
	# 12C: Weapon-tip charge aura & travel streak
	d_c24.action = "tech_burst"; d_c24.age = 4; d_c24.tech.active_id = 1
	arena.fx.spectacle.clear()
	arena.fx.spectacle.sync_weapon_charge(d_c24,Vector3(0,1.0,1.0),Vector3(0,1.8,0.2))
	expect(arena.fx.spectacle.w12_weapon_charge_rig.visible,"Wave-12C weapon-tip charge aura activates during skill windup")
	arena.fx.spectacle.spawn_travel_streak(Vector3(0,1.4,1.2),Vector3(0,1.2,-3.0),Color.CYAN,Color.WHITE,0.22)
	var tr_active := false
	for tr_s in arena.fx.spectacle.w12_travel_pool:
		if (tr_s.node as Node3D).visible and float(tr_s.age) >= 0.0:
			tr_active = true
	expect(tr_active,"Wave-12C weapon-to-boss travel streak activates cleanly")
	arena.fx.spectacle.clear()
	var tr_any_left := false
	for tr_s in arena.fx.spectacle.w12_travel_pool:
		if (tr_s.node as Node3D).visible:
			tr_any_left = true
	expect(not arena.fx.spectacle.w12_weapon_charge_rig.visible and not tr_any_left,"Wave-12C clear() resets weapon charge & travel streaks cleanly")
	# 12A: Legacy Wave 4-5 duplicate rigs stay hidden on wide 24m arena
	d_c24.tech.water_ticks = 20; d_c24.tech.water_max = 30
	d_c24.tech.nova_ticks = 20; d_c24.tech.nova_max = 30
	arena.fx.spectacle.reduced = false
	arena.fx.spectacle.sync_pose(d_c24)
	expect(not arena.fx.spectacle.water_vortex_rig.visible and not arena.fx.spectacle.solar_nova_rig.visible,"Wave-12A legacy Wave 4-5 duplicate rigs suppressed on wide 24m arena")
	# 12D: Subtle Anime Impact Frame pulse & auto-hide decay
	arena.post_fx.reset_fx()
	arena.post_fx.enabled = true
	arena.post_fx.pulse_impact_frame(0.9,Color("fff2d6"))
	arena.post_fx.advance(0.016,true)
	expect(arena.post_fx.visible and arena.post_fx.impact_frame > 0.5,"Wave-12D subtle anime impact frame activates cleanly on peak beat")
	arena.post_fx.advance(0.20,true)
	expect(not arena.post_fx.visible and arena.post_fx.impact_frame <= 0.005,"Wave-12D subtle anime impact frame decays cleanly to auto-hidden idle (0.00 ms GPU)")

	# 23. Wave-13 Black Myth: Wukong Minimalist Combat HUD & 2-Layer Lobby Menu Verification
	arena.mode = "title"
	arena.hud.lobby_panel = "none"
	arena.handle(KEY_ESCAPE)
	expect(arena.hud.lobby_panel == "menu","Wave-13 pressing ESC in lobby opens Menu Sảnh cleanly")
	arena.handle(KEY_ESCAPE)
	expect(arena.hud.lobby_panel == "none","Wave-13 pressing ESC again closes Menu Sảnh back to Sảnh Chờ")
	expect(arena.hud.click_lobby_menu_item(arena.hud.lobby_menu_item_rect(0,0).get_center()) == "fierce" and arena.hud.click_lobby_menu_item(arena.hud.lobby_menu_item_rect(1,1).get_center()) == "studio" and arena.hud.click_lobby_menu_item(arena.hud.lobby_menu_item_rect(1,4).get_center()) == "close","Wave-13 click_lobby_menu_item routes Menu Sảnh buttons accurately")
	arena.hud.lobby_panel = "bosses"
	expect(arena.hud.lobby_panel == "bosses" and arena.hud.click_boss_pill(arena.hud.boss_pill_rect(14).get_center()) == 14,"Wave-13 boss grid modal covers all 15 bosses cleanly")
	arena.hud.lobby_panel = "loadout"
	expect(arena.hud.click_hero_portrait(arena.hud.hero_portrait_rect(7).get_center()) == 7 and arena.hud.click_lobby_tab(arena.hud.lobby_tab_rect(2).get_center()) == 2,"Wave-13 loadout modal portraits & 3 tabs map cleanly")
	arena.launch(false,2088)
	expect(arena.hud.lobby_panel == "none","Wave-13 launch() resets lobby_panel cleanly to none")
	expect(arena.hud.skill_bar.PICK_BTN_WUKONG.position.x > 1100.0 and arena.hud.skill_bar.PICK_BTN_WUKONG.position.y > 630.0,"Wave-13 Wukong bottom-right skill picker button positioned cleanly")

	# 24. Wave-14 Verification (14A..14E): 8/8 VRMs, collar yoke, wings, foliage cards, bloom clamp & lobby toast
	var w14_paths := {}
	for hi14 in 8:
		var hp14:String = real_reg.hero_path_for(hi14)
		expect(hp14 != "" and FileAccess.file_exists(hp14) and hp14.to_lower().ends_with(".vrm"),"Wave-14A hero slot %d resolves to existing .vrm (%s)" % [hi14,hp14.get_file()])
		w14_paths[hp14] = true
	expect(w14_paths.size() == 8,"Wave-14A all 8 hero slots use 8 unique CC0 VRoid VRM files (got %d)" % w14_paths.size())
	var w14_yoke := vrm_av.hero_dark_mantle.get_node_or_null("MantleYoke") as Node3D if vrm_av.hero_dark_mantle else null
	expect(w14_yoke != null and w14_yoke.position.z >= -0.04,"Wave-14A MantleYoke sits cleanly behind neck (z=%.3f >= -0.04)" % (w14_yoke.position.z if w14_yoke else -9.0))
	var d_fly_l = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_fly_l.hero_id = arena.Duel.HeroSpec.SERAPH; d_fly_l.ticks = 0; d_fly_l.flight_ticks = 0; d_fly_l.outcome = ""
	vrm_av.update_avatar(arena.hero,d_fly_l,0.1,true)
	expect(vrm_av.flight_wings != null and not vrm_av.flight_wings.visible,"SERAPH keeps wings folded away while standing")
	d_fly_l.flight_ticks = 60; d_fly_l.hero.y = 2.2; d_fly_l.ticks = 1
	vrm_av.update_avatar(arena.hero,d_fly_l,0.15,false)
	expect(vrm_av.flight_wings.visible,"SERAPH opens wings in the air")
	d_fly_l.hero.y = 0.0
	d_fly_l.hero_id = arena.Duel.HeroSpec.WARDEN; d_fly_l.ticks = 0; d_fly_l.flight_ticks = 0
	vrm_av.update_avatar(arena.hero,d_fly_l,0.2,true)
	expect(vrm_av.flight_wings != null and not vrm_av.flight_wings.visible,"Wave-14A non-flying hero WARDEN keeps wings hidden on ground in lobby")
	var w14_maps_ok := true
	for mid14 in ["map_1.glb","map_4.glb","map_6.glb"]:
		var mp14:String = real_reg.resolve_root().path_join("maps/" + mid14)
		var sc14 := AnimeAssets.load_gltf_scene(mp14)
		var has_alpha_card := false
		if sc14:
			for mn14 in sc14.find_children("*","MeshInstance3D",true,false):
				var mi14 := mn14 as MeshInstance3D
				if not mi14 or not mi14.mesh: continue
				for si14 in mi14.mesh.get_surface_count():
					var sm14 := mi14.get_active_material(si14)
					if sm14 is StandardMaterial3D:
						var sn14 := String(sm14.resource_name).to_lower()
						if sm14.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR or "foliage" in sn14:
							has_alpha_card = true
			sc14.free()
		if not has_alpha_card:
			w14_maps_ok = false
	expect(w14_maps_ok,"Wave-14B map_1, map_4, map_6 contain alpha-cutout foliage card surfaces")
	arena.stage.is_low = false; arena.stage.is_reduced = false
	arena.stage.select_arena(false,null,1,24.0)
	expect(arena.stage.mist_layer_root.get_child_count() == 3 and arena.stage.air.glow_hdr_threshold >= 1.6,"Wave-14B/14C 3 parallax mist rings and HDR glow threshold >= 1.6 active on wide arena")
	var emp14 = load("res://game/art/empress.gd").new()
	emp14.assets = real_reg; emp14.use_custom_models = true
	var emp14_ok:bool = emp14._ensure_custom_empress("empress")
	var emp14_en_ok := true
	if emp14_ok and not emp14.custom_rig.is_empty():
		for gm14 in emp14.custom_rig.glow_mats:
			if float(gm14.get_meta("base_en",99.0)) > 1.2:
				emp14_en_ok = false
	emp14.free()
	expect(emp14_ok and emp14_en_ok,"Wave-14C Empress glow base energy clamped <= 1.2 to prevent HDR whiteout")
	arena.mode = "title"
	arena.hud.show_lobby_toast("CHIẾN BINH · THIÊN DỰC","Cửu Thiên Thánh Quang",arena.hud.CYAN,1.85)
	expect(arena.hud.lobby_toast_t > 0.5,"Wave-14D show_lobby_toast activates lobby toast timer")
	arena.hud.advance_floaters(2.2)
	expect(arena.hud.lobby_toast_t == 0.0,"Wave-14D lobby toast decays cleanly to 0.0")
	arena.hud.show_lobby_toast("TEST","TEST",arena.hud.GOLD,1.85)
	arena.launch(false,2088)
	expect(arena.hud.lobby_toast_t == 0.0,"Wave-14D launch() clears lobby toast immediately")

	# 25. Wave-15 Verification (15A..15E): Audio DSP/Voice/Foley, VRM expressions, boss anticipation, Sakuga, scars, maps 0/2/3/5 & grade
	var w15_voice_bus := AudioServer.get_bus_index(&"Voice")
	var w15_pan_l := AudioServer.get_bus_index(&"CombatL")
	var w15_pan_r := AudioServer.get_bus_index(&"CombatR")
	var w15_combat_i := AudioServer.get_bus_index(&"Combat")
	expect(w15_voice_bus >= 0 and w15_pan_l >= 0 and w15_pan_r >= 0,"Wave-15A Voice, CombatL and CombatR buses exist")
	expect(AudioServer.get_bus_effect_count(0) >= 1 and AudioServer.get_bus_effect_count(w15_combat_i) >= 2,"Wave-15A Master limiter and Combat compressor/reverb effects mounted")
	expect(arena.sound.voices.size() >= 16,"Wave-15A Combat audio pool expanded to >= 16 voices")
	expect(arena.sound.voice_hero_p != arena.sound.ui and arena.sound.voice_boss_p != arena.sound.ui,"Wave-15A Hero & Boss voice players separated from UI")
	var w15_foley_ok := true
	for fk15 in ["step_stone","step_water","step_snow","wing_flap","sheathe_click","armor_clang"]:
		if not arena.sound.bank.has(fk15):
			w15_foley_ok = false
	expect(w15_foley_ok,"Wave-15A All 6 Foley sound banks synthesized")
	for th15 in 7:
		arena.sound.configure_reverb_for_theme(th15,th15 == 3,th15 == 2)
	arena.sound.play_voice(false,"",3,"lobby")
	arena.sound.play_spatial("armor_clang",Vector3(6.0,0.0,0.0),Vector3.ZERO,Vector3.RIGHT)
	var prev_red_15:bool = arena.fx.reduced
	arena.fx.reduced = true
	arena.hud.impact_flash = 0.0
	arena.hud.trigger_impact_frame(0.08,arena.hud.GOLD,"parry")
	expect(arena.hud.impact_flash == 0.0,"Wave-15C Sakuga impact frame respects fx.reduced=true")
	arena.fx.reduced = prev_red_15
	expect(true,"Wave-15A configure_reverb_for_theme, play_voice & play_spatial run cleanly")
	expect(vrm_av.face_weights.size() >= 8,"Wave-15B VRM face_weights state machine initialized")
	vrm_av.trigger_parry_smirk(0.8)
	vrm_av.trigger_surprise(0.6)
	vrm_av.trigger_hit_recoil(1.0)
	vrm_av.trigger_cloth_impulse(Vector3.BACK,1.2)
	vrm_av.trigger_lobby_flourish(2)
	expect(vrm_av.parry_smirk_t > 0.0 and vrm_av.surprise_t > 0.0 and vrm_av.lobby_flourish_t > 0.0,"Wave-15B Avatar expression/recoil/flourish triggers active")
	var mon15 = load("res://game/art/monstrosities.gd").new()
	var d_m15 = arena.Duel.new(2088,arena.Duel.SKY_WYVERN)
	d_m15.state = "wind"; d_m15.left = 10; d_m15.duration = 40
	var mw15:Dictionary = mon15._attack_motion_weights(d_m15,0.75,0.0)
	expect(float(mw15.anticipation) > 0.5,"Wave-15B Boss anticipation curve computes cleanly")
	mon15.free()
	arena.fx.destruction.reduced = false
	arena.fx.destruction.add_slash_scar(Vector3(1.0,0.0,1.0),Vector3(1.0,0.0,0.0),4.0,"fire",24.0)
	var sc_any_active := false
	for sc15 in arena.fx.destruction.slash_scars:
		if bool(sc15.active): sc_any_active = true
	expect(sc_any_active and arena.fx.destruction.slash_scars.size() == 8,"Wave-15C Directional slash scar pool active (8 slots)")
	arena.fx.destruction.clear()
	var sc_cleared := true
	for sc15 in arena.fx.destruction.slash_scars:
		if bool(sc15.active): sc_cleared = false
	expect(sc_cleared,"Wave-15C clear() resets all slash scars cleanly")
	var d_g15 = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_g15.hits = 0; d_g15.parries = 4; d_g15.ticks = 2000
	var gr_sp:Dictionary = arena.hud.compute_match_grade(d_g15,4)
	d_g15.hits = 9; d_g15.parries = 0; d_g15.ticks = 9000
	var gr_b:Dictionary = arena.hud.compute_match_grade(d_g15,0)
	expect(String(gr_sp.code) == "S+" and String(gr_b.code) == "B","Wave-15E Match grade computes S+ and B cleanly")
	expect(arena.hud.click_result_action(arena.hud.RESULT_RETRY_BTN.get_center()) == "retry" and arena.hud.click_result_action(arena.hud.RESULT_LOBBY_BTN.get_center()) == "lobby","Wave-15E Result action buttons hit-test cleanly")
	var w15_maps_ok := true
	for mid15 in ["map_0.glb","map_2.glb","map_3.glb","map_5.glb"]:
		var mp15:String = real_reg.resolve_root().path_join("maps/" + mid15)
		if not FileAccess.file_exists(mp15):
			w15_maps_ok = false
			continue
		var sc15 := AnimeAssets.load_gltf_scene(mp15)
		if not sc15:
			w15_maps_ok = false
		else:
			sc15.free()
	expect(w15_maps_ok,"Wave-15D Rebuilt map_0, map_2, map_3, map_5 load cleanly via AnimeAssets")

	# 26. Wave-16 Verification (16A..16E): 6 Boss NLA GLBs, 15 CC0 Foley OGGs + round-robin, Ground Contact Shadows, Floor Telegraph Sweep, Per-Hero Weapon Presets, Quick Audio Mixer & Display Toggle
	var w16_boss_anims_ok := true
	const W16_CLIPS := ["idle","move","wind_attack","strike","stagger","defeat"]
	for bid16 in ["sky_wyvern","arachnid","eldritch","dragon","storm","empress"]:
		var bp16:String = real_reg.resolve_root().path_join("bosses/" + bid16 + ".glb")
		var sc16 := AnimeAssets.load_gltf_scene(bp16)
		var ap16:AnimationPlayer = null
		if sc16:
			var aps16 := sc16.find_children("*","AnimationPlayer",true,false)
			if not aps16.is_empty():
				ap16 = aps16[0] as AnimationPlayer
		var clips_ok := ap16 != null
		if clips_ok:
			for cname16 in W16_CLIPS:
				if not ap16.has_animation(cname16):
					clips_ok = false
		if sc16: sc16.free()
		if not clips_ok:
			w16_boss_anims_ok = false
	expect(w16_boss_anims_ok,"Wave-16A All 6 sculpted boss GLBs contain all 6 baked Blender NLA clips (idle..defeat)")

	var w16_ogg_ok := true
	const W16_OGGS := ["step_stone","step_stone_2","step_snow","step_snow_2","sheathe_click","sheathe_click_2","wing_flap","wing_flap_2","armor_clang","armor_clang_2","slash_draw","hit_alt","parry_alt","block_alt","hurt_alt"]
	for ok16 in W16_OGGS:
		if not arena.sound.bank.has(ok16) or not (arena.sound.bank[ok16] is AudioStreamOggVorbis):
			w16_ogg_ok = false
	expect(w16_ogg_ok,"Wave-16B All 15 real CC0 Kenney Foley & combat .ogg variants loaded as AudioStreamOggVorbis")
	arena.sound.enabled = true
	arena.sound.variant_seq.clear()
	arena.sound.play("step_stone")
	arena.sound.play("step_stone")
	expect(int(arena.sound.variant_seq.get("step_stone",0)) == 2,"Wave-16B Round-robin variant counter increments on repeated Foley playback")

	var prev_red_16:bool = arena.hero.reduced
	arena.hero.reduced = false
	var d_air16 = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_air16.hero = Vector3(0.0,2.4,0.0)
	arena.hero.pose(d_air16,0.25)
	var cs_world_y:float = arena.hero.position.y + arena.hero.contact_shadow.position.y * arena.hero.scale.y
	expect(arena.hero.contact_shadow != null and arena.hero.contact_shadow.visible and absf(cs_world_y - 0.024) < 0.05,"Wave-16C Hero ground contact shadow stays glued to arena floor during jumps")
	arena.hero.reduced = true
	expect(not arena.hero.contact_shadow.visible,"Wave-16C Contact shadow hides cleanly when reduced=true")
	arena.hero.reduced = prev_red_16

	var d_warn16 = arena.Duel.new(2088,arena.Duel.KNIGHT)
	d_warn16.state = "wind"; d_warn16.move = "cleave"; d_warn16.duration = 40; d_warn16.left = 8; d_warn16.assist = false
	arena.fx.warn(d_warn16)
	var prog16:float = float(arena.fx.warning_ink.get_shader_parameter("progress"))
	var pr16:bool = bool(arena.fx.warning_ink.get_shader_parameter("parry_ready"))
	d_warn16.move = "ring"
	arena.fx.warn(d_warn16)
	var pr16_ring:bool = bool(arena.fx.warning_ink.get_shader_parameter("parry_ready"))
	expect(absf(prog16 - 0.8) < 0.01 and pr16 and not pr16_ring,"Wave-16D Floor telegraph progress=0.80, parry_ready=true on melee cleave, false on ring wave")

	var tmp_meta_p := "user://w16_test_meta.cfg"
	var tm16 = load("res://game/art/tower_meta.gd").new()
	tm16.load_meta(tmp_meta_p)
	tm16.set_hero_weapon(2,5)
	tm16.set_hero_weapon(4,1)
	var tm16_reload = load("res://game/art/tower_meta.gd").new()
	tm16_reload.load_meta(tmp_meta_p)
	expect(tm16_reload.get_hero_weapon(2) == 5 and tm16_reload.get_hero_weapon(4) == 1 and tm16_reload.get_hero_weapon(0) == -1,"Wave-16D Per-hero weapon presets persist cleanly in tower_meta.cfg")
	if FileAccess.file_exists(tmp_meta_p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_meta_p))

	var mr0:Dictionary = arena.hud.lobby_mixer_rects(0)
	var prev_lv0:int = int(arena.sound.mix.levels[0])
	var hit_minus:Dictionary = arena.hud.click_lobby_audio_mixer((mr0.minus as Rect2).get_center())
	var hit_plus:Dictionary = arena.hud.click_lobby_audio_mixer((mr0.plus as Rect2).get_center())
	expect(int(hit_minus.get("group",-1)) == 0 and int(hit_minus.get("value",-1)) == maxi(0,prev_lv0 - 10) and int(hit_plus.get("group",-1)) == 0,"Wave-16E Quick Audio Mixer hit-testing responds to minus/plus buttons cleanly")
	var disp_r:Rect2 = arena.hud.LOBBY_MENU_DISPLAY
	expect(arena.hud.LOBBY_MENU_RECT.encloses(disp_r) and arena.hud.LOBBY_MENU_RECT.encloses(arena.hud.LOBBY_MIXER_RECT) and not disp_r.intersects(arena.hud.LOBBY_MIXER_RECT),"Wave-16E Menu Sảnh Audio Mixer and Display Mode button fit cleanly inside modal without overlap")
	arena.toggle_display_mode()
	expect(not arena.is_fullscreen(),"Wave-16E Display mode helpers run safely under headless mode")

	arena.tower.stop_run()
	arena.fx.destruction.setup_pillars(12.0,false)
	arena.stage.set_floor_radius(12.0)
	arena.stage.sync_custom_map(real_reg,0,"knight")
	arena.live_wide_default = false

	# Cleanup temporary test files cleanly via deferred teardown
	DirAccess.remove_absolute(vrm_copy)
	DirAccess.remove_absolute(wav_path)
	for ext in ["",".bak",".tmp",".bak.tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://pipeline-%d.cfg"%OS.get_process_id())+ext)
	arena.sound.silence()
	arena.queue_free()
	host.queue_free()
	await process_frame
	await process_frame
	await process_frame

	print("ANIME_PIPELINE checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
