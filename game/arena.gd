extends Node

const Duel = preload("res://game/core/duel.gd")
const Profile = preload("res://game/core/profile.gd")
const Vessel = preload("res://game/art/vessel.gd")
const Drake = preload("res://game/art/drake.gd")
const Empress = preload("res://game/art/empress.gd")
const Monstrosities = preload("res://game/art/monstrosities.gd")
const COURT = preload("res://game/art/sanctum.gd")
const Omens = preload("res://game/art/omens.gd")
const BossEntrance = preload("res://game/art/boss_entrance.gd")
const Orbit = preload("res://game/art/orbit.gd")
const Chime = preload("res://game/sound/chime.gd")
const HUD = preload("res://game/ui/hud.gd")
const Commands = preload("res://game/input/commands.gd")
const ControlMenu = preload("res://game/ui/control_menu.gd")
const GearMenu = preload("res://game/ui/gear_menu.gd")
const PracticeMenu = preload("res://game/ui/practice_menu.gd")
const AssetStudio = preload("res://game/ui/asset_studio.gd")
const AnimeAssets = preload("res://game/art/anime_assets.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")
const SquadSystem = preload("res://game/art/squad_system.gd")
const StyleRank = preload("res://game/art/style_rank.gd")
const EclipseTower = preload("res://game/art/eclipse_tower.gd")
const TowerMeta = preload("res://game/art/tower_meta.gd")
const UltDirector = preload("res://game/art/ult_director.gd")
const PostFX = preload("res://game/art/post_fx.gd")
const TeamSynergy = preload("res://game/art/team_synergy.gd")
const TrainingLab = preload("res://game/art/training_lab.gd")
@export var character_outlines := true
var controls := Commands.new()
var menu := ControlMenu.new()
var gear := GearMenu.new()
var practice := PracticeMenu.new()
var studio := AssetStudio.new()
var assets := AnimeAssets.new()
var squad := SquadSystem.new()
var style_rank := StyleRank.new()
var tower := EclipseTower.new()
var tower_meta := TowerMeta.new()
var ult_director := UltDirector.new()
var post_fx := PostFX.new()
var synergy := TeamSynergy.new()
var training_lab := TrainingLab.new()
var hyper_tick_ctr := 0
var afterimages:Array[Node3D] = []
var swap_flash_t := 0.0
var dialogue_cd := 0.0
var photo_capture_pending := 0
var photo_notice := ""
var photo_notice_t := 0.0
# Phase 6D-2: Live Frozen-Time Battle Photo Mode ([F11])!
var battle_photo_mode := false
var photo_focus_idx := 0
var photo_pan := Vector3.ZERO
var photo_yaw := 0.52
var photo_pitch := 0.20
var photo_dist := 4.8
var photo_fov := 48.0
var photo_roll := 0.0
var photo_filter := 0
var photo_dof_on := true
var photo_hide_hud := false
var photo_drag_l := false
var photo_drag_r := false
var photo_saved_env := {}
var last_hero_action := "idle"
var prev_hero_y := 0.0
var duel := Duel.new()
var profile := Profile.new()
var hero := Vessel.new()
var knight := Vessel.new(true)
var dragon:Drake
var empress:Empress
var monstrosities:Monstrosities
var stage := COURT.new()
var fx := Omens.new()
var entrance := BossEntrance.new()
var cam := Orbit.new()
var sound := Chime.new()
var hud := HUD.new()
var mode := "title"
var press:String:
	get: return controls.latest()
var time := 0.0
var stats := false
var save_error := false
var reward := ""
var last_boss_medals := {}
const END_SECONDS := 0.85
const ARENA_RADII := [12.0,24.0,35.0]
var live_wide_default := false
var finish_delay := 0.0
var finish_duration := END_SECONDS
var victory:float:
	get:
		if duel.outcome!="won" or mode not in ["ending","result"]: return 0.0
		return clampf(1.0-finish_delay/maxf(0.1,finish_duration),0.0,1.0)
var show_intro := false
var intro_timer := 0.0
var inspect_mode := false
var inspect_yaw := 0.36
var inspect_pitch := 0.14
var inspect_dist := 2.45
var inspect_drag := false
var inspect_pose := 0
var inspect_hide_hud := false
var inspect_expr := 0       # 0=Auto, 1=Joy, 2=Smirk, 3=CalmClose, 4=Intense
var inspect_light := 0      # 0=Default, 1=Moon, 2=Crimson, 3=Cyan, 4=Gold, 5=Void
var inspect_backdrop := 0   # 0=Arena, 1=FullMoon, 2=BloodMoon, 3=BlackEclipse, 4=PhoenixSun
var inspect_weather := false
var parry_cam_t := 0.0
var parry_cam_max := 0.36
var parry_chain_cam_t := 0.0
var parry_chain_cam_max := 0.68
var parry_glint_tick := -100
var ult_cam_t := 0.0
var ult_cam_max := 1.55
var clash_timer := 0.0
var clash_max := 1.15
var clash_power := 0.50
var clash_cooldown := 0.0
var clash_mid := Vector3.ZERO
var clash_dir := Vector3.FORWARD
var boss_evade_cd := 0.0
var boss_rush_cd := 0.0
var hitstop_t := 0.0
var phase_cam_t := 0.0
var phase_cam_max := 0.90
var finisher_timer := 0.0
var finisher_max := 1.05
var finisher_stage := 0
var finisher_mid := Vector3.ZERO
var finisher_dir := Vector3.FORWARD
var match_max_combo := 0
var match_reactions := 0
var match_peak_hit := 0
var foley_step_t := 0.0
var foley_wing_t := 0.0
var last_hero_pos_foley := Vector3.ZERO
var pad_id:int:
	get: return controls.pad_id
var focused := true
var held_guard:bool:
	get: return controls.held_guard
var held_keys:Dictionary:
	get: return controls.held_keys

func _ready():
	if "--release-bench" in OS.get_cmdline_user_args():
		var bench = load("res://game/release_bench.gd").new()
		if not bench.prepare(self):
			bench.free()
			get_tree().quit(2)
			return
		add_child(bench)
	Input.joy_connection_changed.connect(joy_changed)
	live_wide_default = (get_tree().current_scene==self and not ("--release-bench" in OS.get_cmdline_user_args()))
	if live_wide_default:
		assets.scan(true)
	sound.assets = assets
	profile.load_profile()
	if live_wide_default and profile.deck==Duel.TechniqueSpec.DEFAULT_DECK:
		profile.deck = Duel.TechniqueSpec.SHONEN_DECK.duplicate()
	if live_wide_default and not profile.fierce_mode:
		profile.fierce_mode = true
	gear.profile = profile
	controls.bindings.load_for(profile.controls_path())
	sound.mix.load_for(profile.path)
	for obj in [stage,hero,knight,fx,entrance,cam,sound,post_fx,hud]: add_child(obj)
	stage.add_child(ult_director)
	synergy.assets = assets
	stage.add_child(synergy)
	var r0 := active_arena_radius(duel.encounter)
	if absf(r0-duel.radius)>0.01:
		duel.set_arena_radius(r0)
		stage.set_floor_radius(r0)
	stage.sync_custom_map(assets,duel.encounter.map_theme,duel.encounter.id)
	fx.destruction.setup_pillars(duel.radius,live_wide_default and duel.radius > 13.0,duel.encounter.map_theme)
	if live_wide_default:
		if tower_meta.load_meta():
			squad.set_custom_squad(tower_meta.custom_squad)
			profile.hero_id = squad.squad_ids[0]
		else:
			squad.setup_for_lead(profile.hero_id)
			tower_meta.custom_squad = squad.squad_ids.duplicate()
		hero.weapon_aura_id = tower_meta.equipped_aura
		if not tower_meta.onboarding_seen and DisplayServer.get_name() != "headless" and not ("--release-bench" in OS.get_cmdline_user_args()):
			hud.show_onboarding = true
	else:
		squad.setup_for_lead(profile.hero_id)
		hero.weapon_aura_id = 0
	apply_player_loadout()
	cam.current = true
	hud.host = self
	hud.pad_hints = not Input.get_connected_joypads().is_empty()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings()
	refresh(0,true)

func settings():
	var f := profile.fields
	cam.calm = f.calm
	cam.reduced = f.reduced
	fx.reduced = f.reduced or f.low
	entrance.reduced = fx.reduced
	hero.reduced = fx.reduced
	knight.reduced = fx.reduced
	if dragon: dragon.reduced = fx.reduced
	if empress: empress.reduced = fx.reduced
	if monstrosities: monstrosities.reduced = fx.reduced
	stage.quality(f.low,f.reduced)
	stage.grove.visible = not f.low
	# Stopping emission alone leaves live motes over the warning for up to 4 s.
	stage.dust.visible = not fx.reduced
	stage.dust.emitting = stage.dust.visible
	sound.enabled = f.sound
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if f.low else Viewport.MSAA_4X
	get_viewport().scaling_3d_scale = 0.78 if f.low else 1.0

func change(s:String,restart:=false):
	var winner := s=="result" and duel.outcome=="won" and not duel.training
	sound.transition(s,restart,duel.encounter.id if winner else "",duel.encounter.id)
	mode = s
	if mode=="title":
		hud.lesson = false
		clear_afterimages()
		synergy.reset_combat()
	elif mode=="result" and tower.active and duel.outcome=="won":
		var cleared_f := tower.current_floor_num()
		var conquered_5f := tower.on_floor_cleared(duel.ticks,squad.total_reactions,style_rank.peak_rank_idx)
		if live_wide_default:
			tower.new_aura_unlocks = tower_meta.record_floor(cleared_f,tower.total_ticks,tower.best_style_idx,conquered_5f)
		sound.play("rank_up")
	hud.skill_bar.open = false
	menu.visible = false
	practice.visible = false
	studio.open = false
	inspect_mode = false
	inspect_drag = false
	parry_cam_t = 0.0
	parry_chain_cam_t = 0.0
	ult_cam_t = 0.0
	ult_director.stop_ult()
	post_fx.reset_fx()
	clash_timer = 0.0
	controls.clear(s=="play")
	duel.queued = ""
	duel.expiry = 0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if s=="play" else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func effective_scale_idx() -> int:
	if profile.arena_scale_idx>=0: return clampi(profile.arena_scale_idx,0,2)
	return 2 if live_wide_default else 0

func active_arena_radius(spec:Duel.EncounterSpec) -> float:
	var idx := effective_scale_idx()
	if spec.arena_radius>12.5:
		return 15.0 if idx==0 else (maxf(24.0,spec.arena_radius) if idx==1 else 35.0)
	return ARENA_RADII[idx]

func active_weapon_id() -> int:
	return profile.weapon_choice if profile.weapon_choice>=0 else int(gear.equipped[0])

func apply_player_loadout():
	duel.hero_id = clampi(profile.hero_id,0,Duel.HeroSpec.COUNT-1)
	if profile.fierce_mode:
		duel.fierce_ai = true
	duel.agile_combat = live_wide_default or duel.fierce_ai or duel.hero_id>0
	var w := active_weapon_id()
	duel.set_weapon(w)
	hero.equip_twins(w==Duel.WeaponSpec.DUAL)

func is_fullscreen() -> bool:
	if DisplayServer.get_name() == "headless": return false
	var m := DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func toggle_display_mode():
	if DisplayServer.get_name() == "headless":
		return
	var next_m := DisplayServer.WINDOW_MODE_WINDOWED if is_fullscreen() else DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(next_m)
	sound.play("ui")
	if hud: hud.queue_redraw()

func toggle_fierce_mode():
	profile.fierce_mode = not profile.fierce_mode
	duel.fierce_ai = profile.fierce_mode or (duel.encounter.id not in ["knight","dragon","empress"])
	save_error = not profile.store()
	refresh(0,true)

func cycle_encounter(step:int):
	var cur_i := Duel.ALL_ENCOUNTERS.find(duel.encounter)
	var next_i := posmod((0 if cur_i<0 else cur_i)+step,Duel.ALL_ENCOUNTERS.size())
	select_encounter(Duel.ALL_ENCOUNTERS[next_i])

func select_hero(idx:int):
	var next_h := posmod(idx,Duel.HeroSpec.COUNT)
	profile.hero_id = next_h
	if live_wide_default:
		var saved_w := tower_meta.get_hero_weapon(next_h)
		if saved_w >= 0 and saved_w < Duel.WeaponSpec.COUNT:
			profile.weapon_choice = saved_w
	apply_player_loadout()
	if live_wide_default and squad.squad_ids.size() == 3:
		var prev_lead := squad.squad_ids[0]
		var found_at := squad.squad_ids.find(next_h)
		if found_at > 0:
			squad.squad_ids[found_at] = prev_lead
		squad.squad_ids[0] = next_h
		squad.active_slot = 0
		tower_meta.set_squad_slots(squad.squad_ids)
	else:
		squad.setup_for_lead(profile.hero_id)
	save_error = not profile.store()
	if mode == "title":
		if hero.star and hero.star.active_avatar:
			hero.star.active_avatar.trigger_lobby_flourish(next_h)
		sound.play_voice(false,"",next_h,"lobby")
		var h_st_fx:Array = Duel.HeroSpec.STYLES[next_h]
		if fx and fx.spectacle and not fx.reduced:
			fx.spectacle.spawn_hero_elem_light(duel.ground(duel.hero),Color(String(h_st_fx[4])),2.2,0.55)
		if hud != null:
			hud.show_lobby_toast("CHIẾN BINH  ·  " + Duel.HeroSpec.NAMES[next_h].to_upper(),Duel.HeroSpec.ULT_TITLES[next_h],Color(String(h_st_fx[4])),1.85)
	refresh(0,true)

func cycle_squad_slot(slot_idx:int,step:=1):
	if slot_idx < 0 or slot_idx >= 3: return
	squad.cycle_slot(slot_idx,step)
	if live_wide_default:
		tower_meta.set_squad_slots(squad.squad_ids)
	if slot_idx == 0:
		profile.hero_id = squad.squad_ids[0]
		apply_player_loadout()
		save_error = not profile.store()
	sound.play("ui")
	refresh(0,true)

func cycle_weapon_aura(step:=1):
	var unlocked := tower_meta.unlocked_aura_ids()
	if unlocked.size() <= 1:
		hud.note = "Vượt Tầng 3 Tháp Nhật Thực để mở Aura Vũ Khí Huyền Thoại đầu tiên!"
		hud.timer = 2.0
		hud.queue_redraw()
		return
	var aid := tower_meta.cycle_aura(step)
	hero.weapon_aura_id = aid
	if hero.star and hero.star.active_avatar:
		hero.star.active_avatar.set_weapon_aura(aid)
	var a_info:Dictionary = tower_meta.aura_info(aid)
	hud.note = "AURA VŨ KHÍ: %s" % String(a_info.name).to_upper()
	hud.timer = 1.6
	sound.play("card_pick")
	refresh(0,true)

func continue_endless_tower() -> bool:
	if mode != "result" or not tower.active or not tower.completed:
		return false
	if not tower.enter_endless_mode():
		return false
	sound.play("rank_up")
	hud.queue_redraw()
	return true

func cycle_relic_slot(slot_i:int,step:=1):
	var rid := tower_meta.cycle_relic_slot(slot_i,step)
	var ri:Dictionary = tower_meta.relic_info(rid)
	hud.note = "NHẬT ẤN Ô %d: %s — %s" % [slot_i + 1,String(ri.name).to_upper(),String(ri.desc)]
	hud.timer = 2.0
	sound.play("relic_equip")
	hud.queue_redraw()

func toggle_boss_modifier(mod_key:String):
	if not tower_meta.toggle_modifier(mod_key): return
	hud.note = "BIẾN THỂ THỬ THÁCH  ·  HỆ SỐ PHONG CÁCH ×%.2f" % tower_meta.modifier_style_mult()
	hud.timer = 1.8
	sound.play("ui")
	hud.queue_redraw()

func cycle_hero(step:int):
	select_hero(profile.hero_id+step)

func cycle_weapon(step:int):
	var cur := active_weapon_id()
	profile.weapon_choice = posmod(cur+step,Duel.WeaponSpec.COUNT)
	if live_wide_default:
		tower_meta.set_hero_weapon(profile.hero_id,profile.weapon_choice)
	apply_player_loadout()
	save_error = not profile.store()
	sound.play("sheathe_click")
	if mode == "title" and hud != null:
		hud.show_lobby_toast("VŨ KHÍ  ·  " + Duel.WeaponSpec.NAMES[active_weapon_id()].to_upper(),"Đã trang bị cho " + Duel.HeroSpec.NAMES[profile.hero_id],hud.CYAN,1.65)
	refresh(0,true)

func reload_custom_assets() -> Dictionary:
	assets.scan(true)
	if sound: sound.reload_custom_audio()
	stage.sync_custom_map(assets,duel.encounter.map_theme,duel.encounter.id)
	refresh(0,true)
	return assets.summary_counts()

func _exit_tree():
	clear_afterimages()
	if sound: sound.silence()

func clear_afterimages():
	for g in afterimages:
		if g and is_instance_valid(g):
			g.queue_free()
	afterimages.clear()

func spawn_hero_afterimage(tint:=Color("5ef4ff"),lifetime:=0.38) -> bool:
	if not live_wide_default or fx.reduced or not hero.star or not hero.star.active_avatar:
		return false
	while afterimages.size() >= 6:
		var old_g:Node3D = afterimages.pop_front()
		if old_g and is_instance_valid(old_g):
			old_g.queue_free()
	var g:Node3D = hero.star.active_avatar.spawn_afterimage(stage,tint,lifetime)
	if g != null:
		afterimages.append(g)
		return true
	return false

func step_afterimages(dt:float):
	var i := afterimages.size() - 1
	while i >= 0:
		var g:Node3D = afterimages[i]
		if not g or not is_instance_valid(g):
			afterimages.remove_at(i)
			i -= 1
			continue
		var life := float(g.get_meta("life",0.0)) - dt
		var max_l := maxf(0.05,float(g.get_meta("max_life",0.38)))
		if life <= 0.0:
			g.queue_free()
			afterimages.remove_at(i)
		else:
			g.set_meta("life",life)
			var mat = g.get_meta("fade_mat",null)
			if mat is ShaderMaterial:
				(mat as ShaderMaterial).set_shader_parameter("fade",0.86 * clampf(life / max_l,0.0,1.0))
		i -= 1

func _apply_boss_element(elem:String):
	if not live_wide_default or duel.outcome != "": return
	var rx:Dictionary = squad.apply_element(elem,tower.reaction_bonus_mult() * tower_meta.relic_reaction_mult())
	if not bool(rx.get("triggered",false)): return
	var r_dmg := int(rx.dmg)
	duel.bhp = maxi(1,duel.bhp - r_dmg)
	duel.stagger = mini(100,duel.stagger + int(rx.stagger) + tower.stagger_bonus() + tower_meta.relic_reaction_stagger())
	duel.energy = mini(100,duel.energy + int(round(float(int(rx.energy) + tower_meta.relic_reaction_energy()) * tower.energy_bonus_mult())))
	duel.boss_flash = 6
	training_lab.record_hit(r_dmg,String(rx.label))
	var hit_dir:Vector3 = duel.toward()
	var kb := duel.boss + hit_dir * float(rx.knockback)
	if kb.length() <= duel.radius - 1.2:
		duel.boss = kb
	fx.spectacle.on_event({"id":String(rx.vfx),"pos":duel.boss,"dir":hit_dir},duel)
	fx.destruction.add_crater(duel.boss,2.9,"void" if String(rx.id) == "eclipse_burst" else "fire",duel.radius)
	fx.destruction.spawn_debris(duel.boss,10,1.1)
	sound.play("reaction")
	sound.play(String(rx.sfx))
	knight.apply_impact_recoil(hit_dir,1.05,0.08)
	if bool(rx.impact) and not cam.reduced:
		hud.trigger_impact_frame(0.064)
		post_fx.pulse_chromatic(0.85,Color(rx.color),0.36)
		hitstop_t = maxf(hitstop_t,0.068)
		cam.punch(hit_dir,0.26)
	cam.shake = maxf(cam.shake,0.145)
	hud.push_floater(duel.boss + Vector3.UP * 1.15,"%s -%d" % [String(rx.label),r_dmg],Color(rx.color),true)
	if style_rank.add_action("reaction_" + String(rx.id),135.0 * tower_meta.modifier_style_mult(),String(rx.label)):
		sound.play("rank_up")
	synergy.add_gauge((34.0 + tower_meta.relic_reaction_synergy()) * tower_meta.relic_synergy_gain_mult())

func perform_squad_swap(target_slot:int) -> bool:
	if mode != "play" or not live_wide_default or duel.outcome != "" or clash_timer > 0.0 or finisher_timer > 0.0:
		return false
	var prev_col:Color = squad.element_color(squad.active_element())
	var res:Dictionary = squad.swap_to(target_slot,tower.swap_cd_mult() * tower_meta.relic_swap_cd_mult())
	if not bool(res.get("ok",false)):
		return false
	training_lab.record_input("ĐỔI",Color(res.color))
	# Leave a true 3D VRM ghost afterimage of the outgoing hero!
	spawn_hero_afterimage(prev_col,0.44)
	duel.hero_id = int(res.hero_id)
	hero.star.sync_custom_avatar(duel)
	# Tag-In Intro Assist Slash: warp to Boss flank & deal elemental strike!
	var fwd:Vector3 = duel.toward()
	var side := Vector3(-fwd.z,0.0,fwd.x) * (1.0 if target_slot % 2 == 1 else -1.0)
	var dest := duel.boss - fwd * 2.15 + side * 0.85
	if dest.length() > duel.radius - 1.2:
		dest = dest.normalized() * (duel.radius - 1.2)
	duel.hero = Vector3(dest.x,0.0,dest.z)
	duel.facing = duel.toward()
	duel.action = "light3"
	duel.age = 4
	var base_swap_dmg := 24.0 * tower.swap_dmg_mult() * tower.damage_bonus_mult() * tower_meta.relic_swap_dmg_mult()
	if squad.is_shredded(): base_swap_dmg *= 1.25
	var s_dmg := int(round(base_swap_dmg))
	duel.bhp = maxi(1,duel.bhp - s_dmg)
	training_lab.record_hit(s_dmg,"NHẬP TRẬN")
	duel.stagger = mini(100,duel.stagger + 12 + (14 if tower.count_card("tag_thunder") > 0 else 0) + tower.stagger_bonus())
	duel.energy = mini(100,duel.energy + int(round(10.0 * tower.energy_bonus_mult())))
	duel.boss_flash = 5
	swap_flash_t = 0.22
	fx.spectacle.on_event({"id":"sword_clash","pos":duel.boss + Vector3.UP * 1.15,"dir":duel.toward()},duel)
	sound.play("swap")
	sound.play("sword_heavy")
	knight.apply_impact_recoil(duel.toward(),0.88,0.065)
	if not cam.reduced:
		hitstop_t = maxf(hitstop_t,0.052)
		post_fx.pulse_speedlines(0.95,Color(res.color))
		post_fx.pulse_chromatic(0.52,Color(res.color),0.22)
		cam.punch(duel.toward(),0.20)
	cam.shake = maxf(cam.shake,0.115)
	var s_col:Color = Color(res.color)
	hud.push_floater(duel.boss + Vector3.UP * 0.65,"NHẬP TRẬN %s! -%d" % [String(res.name).to_upper(),s_dmg],s_col,true)
	hud.trigger_dialogue(String(res.name).to_upper(),"XUẤT TRẬN TỔ ĐỘI","Đến lượt ta tiếp chiêu — phá vỡ phòng tuyến!",false,1.35)
	if style_rank.add_action("squad_swap_" + str(duel.hero_id),95.0 * tower_meta.modifier_style_mult(),"NHẬP TRẬN · " + String(res.name).to_upper()):
		sound.play("rank_up")
	synergy.add_gauge(18.0 * tower_meta.relic_synergy_gain_mult())
	_apply_boss_element(String(res.elem))
	return true

func trigger_joint_burst() -> bool:
	if mode != "play" or not live_wide_default or duel.outcome != "" or clash_timer > 0.0 or finisher_timer > 0.0:
		return false
	synergy.assets = assets
	var res:Dictionary = synergy.start_joint_burst(duel,squad,duel.boss,duel.toward(),duel.radius)
	if not bool(res.get("ok",false)):
		return false
	sound.play("team_burst")
	sound.play("haki_clash")
	training_lab.record_input("G:HỢP KÍCH",hud.GOLD)
	var b_heal := tower_meta.relic_burst_heal()
	if b_heal > 0:
		duel.hp = mini(duel.MAX_HP,duel.hp + b_heal)
	if not cam.reduced:
		hud.trigger_impact_frame(0.072)
		post_fx.pulse_chromatic(0.95,hud.GOLD,0.40)
		post_fx.pulse_speedlines(0.95,Color("d67cff"))
		if not cam.calm:
			post_fx.pulse_impact_frame(0.84,hud.GOLD)
		hitstop_t = maxf(hitstop_t,0.055)
		cam.punch(duel.toward(),0.28)
	cam.shake = maxf(cam.shake,0.16)
	hud.push_floater(duel.boss + Vector3.UP * 1.45,"✦ HỢP KÍCH 3 VRM! ✦",hud.GOLD,true)
	hud.trigger_dialogue("TỔ ĐỘI NHẬT THỰC","LIÊN HOÀN HỢP KÍCH","Cả ba cùng xuất chiêu — phá tan mọi phòng tuyến!",false,1.8)
	if style_rank.add_action("joint_burst",210.0,"HỢP KÍCH 3 VRM!"):
		sound.play("rank_up")
	_handle_core_break(true)
	return true

func _handle_core_break(is_burst:=false):
	if not live_wide_default or not synergy.try_break_core(duel,is_burst):
		return
	var b_dmg := int(round(36.0 * tower.damage_bonus_mult()))
	duel.bhp = maxi(1,duel.bhp - b_dmg)
	duel.stagger = mini(100,duel.stagger + 28 + tower.stagger_bonus())
	duel.energy = mini(100,duel.energy + 15)
	duel.boss_flash = 6
	if duel.state == "wind":
		duel.state = "recover"
		duel.left = 34
		duel.duration = 34
	fx.spectacle.on_event({"id":"haki_clash","pos":synergy.core_world_pos,"dir":duel.toward()},duel)
	fx.destruction.spawn_debris(duel.boss,12,1.2)
	sound.play("core_break")
	knight.apply_impact_recoil(duel.toward(),1.1,0.08)
	if not cam.reduced:
		hud.trigger_impact_frame(0.068,hud.GOLD,"core_break")
		post_fx.pulse_chromatic(0.90,hud.GOLD,0.36)
		if not cam.calm:
			post_fx.pulse_impact_frame(0.84,hud.GOLD)
		hitstop_t = maxf(hitstop_t,0.072)
	cam.shake = maxf(cam.shake,0.15)
	hud.push_floater(synergy.core_world_pos,"PHÁ LÕI YẾU ĐIỂM! -%d" % b_dmg,hud.GOLD,true)
	if style_rank.add_action("core_break",180.0,"PHÁ LÕI PHA II!"):
		sound.play("rank_up")

func start_eclipse_tower():
	tower.start_run()
	var b_id := tower.current_boss_id()
	for spec in Duel.ALL_ENCOUNTERS:
		if spec.id == b_id:
			select_encounter(spec)
			break
	launch(false)

func pick_tower_card(choice_idx:int) -> bool:
	if not tower.active or not tower.picking_card: return false
	var chosen := tower.pick_card(choice_idx)
	if chosen.is_empty(): return false
	sound.play("card_pick")
	var next_id := tower.current_boss_id()
	for spec in Duel.ALL_ENCOUNTERS:
		if spec.id == next_id:
			select_encounter(spec)
			break
	launch(false)
	hud.note = "CHÚC PHÚC TẦNG %d: %s!" % [int(tower.current_floor_info().floor),String(chosen.title)]
	hud.timer = 2.0
	return true

func request_photo_capture():
	if not ((mode == "title" and inspect_mode) or battle_photo_mode): return
	photo_capture_pending = 2
	if battle_photo_mode:
		photo_hide_hud = true
	else:
		inspect_hide_hud = true
	hud.queue_redraw()

func _complete_photo_capture() -> String:
	var img:Image = get_viewport().get_texture().get_image()
	inspect_hide_hud = false
	photo_hide_hud = false
	if img == null:
		photo_notice = "Không thể chụp khung hình!"
		photo_notice_t = 2.2
		hud.queue_redraw()
		return ""
	var is_exported := OS.has_feature("template") or OS.has_feature("standalone") or not OS.has_feature("editor")
	var proj_root := ProjectSettings.globalize_path("res://").simplify_path()
	var base_dir := OS.get_executable_path().get_base_dir() if (is_exported or proj_root == "" or proj_root.begins_with("res:")) else proj_root
	var shot_dir := base_dir.path_join("screenshots")
	DirAccess.make_dir_recursive_absolute(shot_dir)
	var dt_s := Time.get_datetime_string_from_system(false,false).replace(":","-").replace("T","_")
	var out_path := shot_dir.path_join("eclipse_photo_%s.png" % dt_s)
	var err := img.save_png(out_path)
	if err == OK:
		sound.play("shutter")
		photo_notice = "ĐÃ LƯU ẢNH PNG: screenshots/" + out_path.get_file()
	else:
		photo_notice = "Lỗi lưu ảnh PNG (mã %d)" % err
	photo_notice_t = 3.2
	hud.queue_redraw()
	return out_path if err == OK else ""

func _photo_focus_point() -> Vector3:
	var hp := duel.hero + Vector3.UP * 1.18
	var bp := duel.boss + Vector3.UP * 1.45
	var base := hp if photo_focus_idx == 0 else (hp.lerp(bp,0.5) if photo_focus_idx == 1 else bp)
	return base + photo_pan

func _apply_photo_filter(idx:int):
	photo_filter = posmod(idx,5)
	if not stage or not stage.air: return
	var b0:float = float(photo_saved_env.get("brightness",1.0))
	var c0:float = float(photo_saved_env.get("contrast",1.06))
	var s0:float = float(photo_saved_env.get("saturation",1.12))
	match photo_filter:
		0:
			stage.air.adjustment_brightness = b0
			stage.air.adjustment_contrast = c0
			stage.air.adjustment_saturation = s0
		1:
			stage.air.adjustment_brightness = b0 * 1.04
			stage.air.adjustment_contrast = c0 + 0.14
			stage.air.adjustment_saturation = s0 + 0.24
		2:
			stage.air.adjustment_brightness = b0 * 0.96
			stage.air.adjustment_contrast = c0 + 0.12
			stage.air.adjustment_saturation = s0 * 0.78
		3:
			stage.air.adjustment_brightness = b0 * 1.06
			stage.air.adjustment_contrast = c0 + 0.20
			stage.air.adjustment_saturation = s0 + 0.36
		4:
			stage.air.adjustment_brightness = b0 * 0.98
			stage.air.adjustment_contrast = c0 + 0.28
			stage.air.adjustment_saturation = 0.14

func _restore_photo_filter():
	if stage and stage.air and not photo_saved_env.is_empty():
		stage.air.adjustment_brightness = float(photo_saved_env.get("brightness",1.0))
		stage.air.adjustment_contrast = float(photo_saved_env.get("contrast",1.06))
		stage.air.adjustment_saturation = float(photo_saved_env.get("saturation",1.12))
	photo_saved_env.clear()
	photo_filter = 0

func _reset_battle_photo_cam():
	photo_pan = Vector3.ZERO
	photo_fov = 48.0
	photo_roll = 0.0
	var focus := _photo_focus_point()
	var off := cam.position - focus
	var dist := clampf(off.length(),2.2,12.0)
	photo_dist = dist
	photo_yaw = atan2(off.x,off.z)
	photo_pitch = clampf(asin(clampf(off.y / maxf(0.1,dist),-0.9,0.9)),-0.25,0.75)

func toggle_battle_photo_mode():
	if mode == "title":
		toggle_inspect_mode()
		return
	if mode not in ["play","ending","pause"]: return
	battle_photo_mode = not battle_photo_mode
	photo_drag_l = false
	photo_drag_r = false
	photo_hide_hud = false
	if battle_photo_mode:
		photo_focus_idx = 0
		photo_dof_on = true
		if stage and stage.air:
			photo_saved_env = {
				"brightness":stage.air.adjustment_brightness,
				"contrast":stage.air.adjustment_contrast,
				"saturation":stage.air.adjustment_saturation
			}
		_reset_battle_photo_cam()
		_apply_photo_filter(0)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		sound.play("ui")
	else:
		_restore_photo_filter()
		sound.play("ui")
		refresh(0,true)
	hud.queue_redraw()

func toggle_inspect_mode():
	if mode != "title": return
	inspect_mode = not inspect_mode
	inspect_drag = false
	if inspect_mode:
		inspect_yaw = PI + 0.34
		inspect_pitch = 0.10
		inspect_dist = 2.35
		inspect_pose = 0
		inspect_hide_hud = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		duel.action = "idle"
		duel.outcome = ""
		duel.age = 0
	refresh(0,true)

func start_sword_clash():
	clash_timer = clash_max
	clash_power = 0.48
	clash_cooldown = 7.5
	parry_cam_t = 0.0
	var h_g:Vector3 = duel.ground(duel.hero)
	var b_g:Vector3 = duel.boss
	var fwd := b_g - h_g
	fwd.y = 0.0
	clash_dir = fwd.normalized() if fwd.length_squared() > 0.001 else Vector3.FORWARD
	clash_mid = h_g.lerp(b_g,0.5) + Vector3.UP * 1.25
	# Pull both combatants into dramatic blade-lock spacing (1.65m apart)
	var center := h_g.lerp(b_g,0.5)
	duel.hero = Vector3(center.x - clash_dir.x * 0.82,0.0,center.z - clash_dir.z * 0.82)
	duel.boss = Vector3(center.x + clash_dir.x * 0.82,0.0,center.z + clash_dir.z * 0.82)
	duel.action = "parry"
	duel.age = 4
	if hero.star and hero.star.active_avatar:
		hero.star.active_avatar.override_state = "clash"
	fx.spectacle.on_event({"id":"sword_clash","pos":clash_mid,"dir":clash_dir},duel)
	post_fx.pulse_speedlines(0.92,Color("ff9e38"))
	post_fx.pulse_chromatic(0.76,Color("d85eff"))
	if not cam.reduced and not cam.calm:
		post_fx.pulse_impact_frame(0.78,hud.GOLD)
	sound.play("haki_clash")
	sound.duck_bgm(-7.5,0.90)
	hud.trigger_impact_frame(0.055)
	hud.trigger_dialogue("ĐẤU LỰC KIẾM!","SHONEN CLASH","Nhấn liên tục [J] / [F] / [Chuột trái] để phá thế Boss!",false,1.2)
	cam.shake = maxf(cam.shake,0.15)
	cam.punch(-clash_dir,0.28)

func step_sword_clash(dt:float):
	clash_timer -= dt
	clash_power = clampf(clash_power - dt * 0.44,0.0,1.0)
	if int(clash_timer * 24.0) != int((clash_timer + dt) * 24.0):
		fx.spectacle.on_event({"id":"sword_clash","pos":clash_mid,"dir":clash_dir},duel)
	if clash_power >= 0.96 or clash_timer <= 0.0:
		var won := clash_power >= 0.50
		clash_timer = 0.0
		if hero.star and hero.star.active_avatar and hero.star.active_avatar.override_state == "clash":
			hero.star.active_avatar.override_state = ""
		if won:
			# Blazing Shonen Clash Victory: blast Boss back, shatter posture, boost Q energy!
			var push_b := duel.boss + clash_dir * 3.4
			if push_b.length() > duel.radius - 1.2:
				push_b = push_b.normalized() * (duel.radius - 1.2)
			duel.boss = push_b
			duel.bhp = maxi(1,duel.bhp - 42)
			duel.stagger = mini(100,duel.stagger + 36)
			duel.energy = mini(100,duel.energy + 25)
			duel.boss_flash = 5
			duel.state = "recover"
			duel.left = 34
			duel.duration = 34
			duel.action = "idle"
			fx.spectacle.on_event({"id":"haki_clash","pos":clash_mid,"dir":clash_dir},duel)
			fx.destruction.add_crater(duel.boss,3.4,"void",duel.radius)
			fx.destruction.spawn_debris(clash_mid,14,1.25)
			sound.play("haki_clash")
			sound.trigger_bgm_intensity(1.4)
			hud.trigger_impact_frame(0.080)
			hud.push_floater(clash_mid + Vector3.UP * 0.5,"THẮNG ĐẤU LỰC! -42",hud.CYAN,true)
			if style_rank.add_action("clash_win",165.0,"THẮNG ĐẤU LỰC!"): sound.play("rank_up")
			cam.shake = 0.165
		else:
			var push_h := duel.ground(duel.hero) - clash_dir * 2.5
			if push_h.length() > duel.radius - 1.2:
				push_h = push_h.normalized() * (duel.radius - 1.2)
			duel.hero = push_h
			duel.action = "idle"
			fx.spectacle.on_event({"id":"soru_burst","pos":clash_mid,"dir":-clash_dir},duel)
			sound.play("block")
			hud.push_floater(clash_mid + Vector3.UP * 0.4,"BỊ ĐẨY LÙI!",hud.RED,false)
			cam.shake = 0.11

func can_execute_finisher() -> bool:
	if mode != "play" or not live_wide_default or finisher_timer > 0.0 or clash_timer > 0.0 or duel.outcome != "":
		return false
	var dist := duel.ground(duel.hero).distance_to(duel.boss)
	if dist > 6.4:
		return false
	var low_hp:bool = duel.bhp <= maxi(1,int(float(duel.encounter.max_hp) * 0.16))
	return (duel.state in ["break","stun"]) or duel.stagger >= 95 or (low_hp and duel.state == "recover")

func start_finisher():
	finisher_timer = finisher_max
	finisher_stage = 0
	parry_cam_t = 0.0
	parry_chain_cam_t = 0.0
	ult_cam_t = 0.0
	phase_cam_t = 0.0
	var h_g:Vector3 = duel.ground(duel.hero)
	var b_g:Vector3 = duel.boss
	var fwd := b_g - h_g
	fwd.y = 0.0
	finisher_dir = fwd.normalized() if fwd.length_squared() > 0.001 else Vector3.FORWARD
	finisher_mid = h_g.lerp(b_g,0.5)
	duel.hero = b_g - finisher_dir * 2.1
	duel.facing = finisher_dir
	duel.action = "totality"
	duel.age = 4
	if hero.star and hero.star.active_avatar:
		hero.star.active_avatar.override_state = "finisher"
	fx.spectacle.on_event({"id":"soru_warp","pos":h_g,"dir":finisher_dir},duel)
	sound.play("dash")
	hud.trigger_dialogue(duel.HeroSpec.NAMES[clampi(duel.hero_id,0,duel.HeroSpec.COUNT-1)].to_upper(),"TRẢM KẾT LIỄU · EXECUTION","Khoảnh khắc sơ hở — dứt điểm không khoan nhượng!",false,1.35)

func step_finisher(dt:float):
	finisher_timer = maxf(0.0,finisher_timer - dt)
	var u := 1.0 - finisher_timer / finisher_max
	if finisher_stage == 0 and u >= 0.32:
		finisher_stage = 1
		# Stage 1: Blazing X-slash tear right through the Boss + Anime Black/White Impact Frame!
		var dest := duel.boss + finisher_dir * 2.65
		if dest.length() > duel.radius - 1.2:
			dest = dest.normalized() * (duel.radius - 1.2)
		duel.hero = dest
		duel.facing = finisher_dir
		fx.spectacle.on_event({"id":"tech_dimslash","pos":duel.boss,"dir":finisher_dir},duel)
		fx.spectacle.on_event({"id":"sword_clash","pos":duel.boss + Vector3.UP * 1.25,"dir":finisher_dir},duel)
		knight.apply_impact_recoil(finisher_dir,1.2,0.10)
		sound.play("haki_clash")
		sound.play("finisher_cut")
		hud.trigger_impact_frame(0.088,hud.GOLD,"finisher")
		post_fx.pulse_chromatic(1.05,hud.GOLD,0.44)
		post_fx.pulse_speedlines(0.92,hud.CYAN)
		cam.punch(finisher_dir,0.34)
		cam.shake = 0.165
	elif finisher_stage == 1 and u >= 0.68:
		finisher_stage = 2
		# Stage 2: Delayed Anime Sheathing Detonation — colossal damage + crater!
		var dmg := 115
		duel.bhp = maxi(0,duel.bhp - dmg)
		duel.stagger = 0
		duel.energy = mini(100,duel.energy + 30)
		duel.boss_flash = 6
		fx.spectacle.on_event({"id":"haki_clash","pos":duel.boss,"dir":finisher_dir},duel)
		fx.destruction.add_crater(duel.boss,3.6,"void",duel.radius)
		fx.destruction.spawn_debris(duel.boss,18,1.4)
		var p_hit:Dictionary = fx.destruction.hit_pillar_near(duel.boss,4.2,finisher_dir,true)
		if bool(p_hit.broken): sound.play("pillar_break")
		sound.play("break")
		hud.trigger_impact_frame(0.072,hud.GOLD,"finisher")
		hud.push_floater(duel.boss + Vector3.UP * 0.85,"TRẢM KẾT LIỄU! -%d" % dmg,hud.GOLD,true)
		if style_rank.add_action("finisher",220.0,"TRẢM KẾT LIỄU!"): sound.play("rank_up")
		cam.shake = 0.18
		if duel.bhp <= 0:
			duel.outcome = "won"
		else:
			duel.state = "recover"
			duel.left = 26
			duel.duration = 26
	if finisher_timer <= 0.0:
		if hero.star and hero.star.active_avatar and hero.star.active_avatar.override_state == "finisher":
			hero.star.active_avatar.override_state = ""
		duel.action = "idle"
		if duel.outcome == "won":
			if not duel.training:
				var previous := profile.cleared()
				if profile.record(duel.encounter.id,duel.assist,duel.ticks):
					if profile.cleared()>previous: reward = Profile.REWARDS[previous]
					save_error = not profile.store()
				if live_wide_default:
					last_boss_medals = tower_meta.record_boss_victory(duel.encounter.id,duel.ticks,style_rank.peak_rank_idx,duel.hits,duel.parries)
			_begin_ending_cinematic()

func _begin_ending_cinematic():
	change("ending")
	if duel.outcome == "won" and live_wide_default:
		finish_duration = 2.15
		finish_delay = finish_duration
		if not fx.reduced:
			var el_c:Color = squad.element_color(squad.active_element())
			fx.spectacle.trigger_victory_shatter(duel.boss,duel.ground(duel.hero),el_c)
			fx.spectacle.spawn_hero_elem_light(duel.ground(duel.hero),el_c,2.6,0.75)
			hud.trigger_impact_frame(0.078,el_c,"finisher")
			if not cam.calm and not cam.reduced:
				post_fx.pulse_chromatic(0.85,hud.GOLD,0.34)
				post_fx.pulse_speedlines(0.86,hud.GOLD)
				cam.shake = maxf(cam.shake,0.16)
			sound.play("finisher_cut")
			sound.play("finisher_impact")
			sound.play("sheathe_click")
			sound.play_voice(false,"",duel.hero_id,"victory")
			sound.duck_bgm(-9.0,1.15)
		hud.push_floater(duel.boss + Vector3.UP * 1.15,"TRẢM DIỆT · %s!" % duel.encounter.title.to_upper(),hud.GOLD,true)
	else:
		finish_duration = END_SECONDS
		finish_delay = END_SECONDS

func cycle_arena_scale():
	profile.arena_scale_idx = posmod(effective_scale_idx()+1,3)
	if duel.ticks==0 or mode=="title":
		select_encounter(duel.encounter)
	else:
		var r := active_arena_radius(duel.encounter)
		duel.set_arena_radius(r)
		stage.set_floor_radius(r)
		if duel.mirrors and stage.hall: stage.hall.relocate(duel.mirrors.sites)
	save_error = not profile.store()
	refresh(0,true)

func select_encounter(spec:Duel.EncounterSpec):
	if spec!=duel.encounter: reward = ""
	duel = Duel.new(randi(),spec)
	var r := active_arena_radius(spec)
	duel.set_arena_radius(r)
	duel.tech.equip(profile.deck)
	apply_player_loadout()
	var is_monster:bool = spec.id in ["sky_wyvern","arachnid","eldritch"]
	if is_monster and not monstrosities:
		monstrosities = Monstrosities.new()
		monstrosities.assets = assets
		monstrosities.use_custom_models = live_wide_default
		add_child(monstrosities)
	if monstrosities:
		monstrosities.assets = assets
		monstrosities.use_custom_models = live_wide_default
		monstrosities.set_creature(spec.id if is_monster else "")
		monstrosities.reduced = fx.reduced
	var use_humanoid_kirin:bool = live_wide_default and spec.id == "kirin"
	if duel.furnace and not is_monster and not use_humanoid_kirin and not dragon:
		dragon = Drake.new()
		dragon.assets = assets
		dragon.use_custom_models = live_wide_default
		add_child(dragon)
	if dragon:
		dragon.assets = assets
		dragon.use_custom_models = live_wide_default
		dragon.visible = duel.furnace!=null and not is_monster and not use_humanoid_kirin
		dragon.reduced = fx.reduced
	var use_humanoid_mirror:bool = live_wide_default and spec.id in ["behemoth","archon"] and assets.boss_path_for(spec.id) != ""
	if duel.mirrors and not is_monster and not use_humanoid_mirror and not empress:
		empress = Empress.new()
		empress.assets = assets
		empress.use_custom_models = live_wide_default
		add_child(empress)
	if empress:
		empress.assets = assets
		empress.use_custom_models = live_wide_default
		empress.visible = duel.mirrors!=null and not is_monster and not use_humanoid_mirror
		empress.reduced = fx.reduced
	knight.visible = not is_monster and (use_humanoid_kirin or use_humanoid_mirror or (duel.furnace==null and duel.mirrors==null))
	stage.select_arena(duel.furnace!=null,duel.mirrors,spec.map_theme,duel.radius)
	sound.configure_reverb_for_theme(spec.map_theme,duel.furnace!=null,duel.mirrors!=null)
	stage.sync_custom_map(assets,spec.map_theme,spec.id)
	fx.clear_fx()
	clear_afterimages()
	if hud != null:
		hud.voice_timer = 0.0
		hud.voice_line = ""
		hud.voice_speaker = ""
	fx.destruction.setup_pillars(duel.radius,live_wide_default and duel.radius > 13.0,duel.encounter.map_theme)
	intro_timer = 0.0
	if mode=="title" and live_wide_default and not fx.reduced:
		var g_pos:Vector3 = stage.perimeter.get_gate_position() if stage.perimeter else duel.boss+Vector3(0,0,-8.0)
		entrance.trigger(spec.id,duel.boss,1.8,g_pos)
	else:
		entrance.clear()
	if mode == "title" and hud != null:
		hud.show_lobby_toast(spec.title.to_upper(),spec.arena + "  ·  Ø%dm" % int(round(duel.radius * 2.0)),hud.BOSS_ACCENTS.get(spec.id,hud.GOLD),1.85)
	refresh(0,true)

func launch(training:bool, pattern_seed:int = randi(),drill:String="",lesson:=false):
	if not profile.unlocked(duel.encounter.id) or not Profile.allowed(gear.equipped,profile.cleared()): return
	var next := Duel.new(pattern_seed,duel.encounter)
	if not next.configure_training(training,drill): return
	reward = ""
	show_intro = mode=="title" and not training
	duel = next
	var r := active_arena_radius(duel.encounter)
	duel.set_arena_radius(r)
	stage.set_floor_radius(r)
	sound.configure_reverb_for_theme(duel.encounter.map_theme,duel.furnace!=null,duel.mirrors!=null)
	match_max_combo = 0
	match_reactions = 0
	match_peak_hit = 0
	foley_step_t = 0.0
	foley_wing_t = 0.0
	last_hero_pos_foley = duel.hero
	if duel.mirrors and stage.hall: stage.hall.relocate(duel.mirrors.sites)
	if stage.phase2_fx:
		stage.phase2_fx.reset()
		stage.dial.set_shader_parameter("phase2_crack",0.0)
	duel.equip(gear.equipped)
	duel.tech.equip(profile.deck)
	apply_player_loadout()
	duel.oldest_first = profile.oldest[profile.selected]
	controls.history.clear()
	duel.assist = profile.fields.assist
	hud.show_onboarding = false
	hud.begin_duel(lesson and training and drill=="cleave" and duel.encounter==Duel.KNIGHT)
	fx.clear_fx()
	clear_afterimages()
	if hud != null:
		hud.voice_timer = 0.0
		hud.voice_line = ""
		hud.voice_speaker = ""
	if live_wide_default:
		squad.set_custom_squad(tower_meta.custom_squad)
		if squad.squad_ids[0] != profile.hero_id:
			var prev_l := squad.squad_ids[0]
			var idx_f := squad.squad_ids.find(profile.hero_id)
			if idx_f > 0: squad.squad_ids[idx_f] = prev_l
			squad.squad_ids[0] = profile.hero_id
		hero.weapon_aura_id = tower_meta.equipped_aura
	else:
		squad.setup_for_lead(profile.hero_id)
		hero.weapon_aura_id = 0
	style_rank.reset()
	synergy.reset_combat()
	training_lab.reset()
	hyper_tick_ctr = 0
	swap_flash_t = 0.0
	dialogue_cd = 0.0
	last_hero_action = "idle"
	if live_wide_default and hero.star:
		hero.star.prewarm_hero_avatars(squad.squad_ids)
	if tower.active:
		if tower.heal_bonus_on_start() > 0:
			duel.hp = mini(duel.MAX_HP,duel.hp + tower.heal_bonus_on_start())
		var hp_sc := tower.boss_hp_scale()
		if hp_sc > 1.01:
			duel.max_bhp = int(round(float(duel.max_bhp) * hp_sc))
			duel.bhp = duel.max_bhp
	if live_wide_default and not training and tower_meta.mod_phase2:
		duel.phase = 2
	fx.destruction.setup_pillars(duel.radius,live_wide_default and duel.radius > 13.0,duel.encounter.map_theme)
	intro_timer = 0.0
	if live_wide_default and not fx.reduced:
		var g_pos:Vector3 = stage.perimeter.get_gate_position() if stage.perimeter else duel.boss+Vector3(0,0,-10.0)
		entrance.trigger(duel.encounter.id,duel.boss,2.2,g_pos)
		intro_timer = 2.2
		sound.play(BossEntrance.sfx_for(duel.encounter.id))
		cam.shake = maxf(cam.shake,0.12)
	else:
		entrance.clear()
	hero.trail.history.clear()
	knight.trail.history.clear()
	cam.yaw = 0
	cam.pitch = 0.26
	cam.shake = 0
	parry_cam_t = 0.0
	parry_chain_cam_t = 0.0
	ult_cam_t = 0.0
	ult_director.stop_ult()
	post_fx.reset_fx()
	clash_timer = 0.0
	clash_cooldown = 0.0
	boss_evade_cd = 0.0
	boss_rush_cd = 0.0
	hitstop_t = 0.0
	phase_cam_t = 0.0
	finisher_timer = 0.0
	finisher_stage = 0
	last_boss_medals = {}
	hud.lobby_panel = "none"
	hud.lobby_toast_t = 0.0
	if hero.star and hero.star.active_avatar:
		hero.star.active_avatar.override_state = ""
	finish_delay = 0
	change("play",true)
	if duel.fierce_ai and BattleLines.BOSS_INTRO_LINES.has(duel.encounter.id):
		var b_intro:Array = BattleLines.BOSS_INTRO_LINES[duel.encounter.id]
		hud.trigger_dialogue(String(b_intro[0]),"UY ÁP KHAI TRẬN",String(b_intro[1]),true,2.4)
		sound.play_voice(true,duel.encounter.id,duel.hero_id,"ult")
		if hero.star and hero.star.active_avatar:
			hero.star.active_avatar.trigger_surprise(0.55)
			hero.star.active_avatar.trigger_cloth_impulse(-duel.toward(),1.55)
	refresh(0,true)

func handle(key:int):
	var lost := mode=="result" and duel.outcome=="lost"
	if key==KEY_V and (mode=="title" or lost or (duel.training and mode in ["pause","result"])):
		if profile.unlocked(duel.encounter.id):
			var drill := duel.drill
			if lost: drill = "breath" if hud.damage_source=="lava" else duel.last_hit
			practice.open(duel,drill)
			hud.queue_redraw()
		return
	if key==KEY_F5:
		stats = not stats
		if not stats: controls.history.clear()
		hud.queue_redraw()
		return
	if key==KEY_N and mode in ["title","play","pause"]:
		hud.skill_bar.toggle(profile)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if (hud.skill_bar.open or mode!="play") else Input.MOUSE_MODE_CAPTURED
		hud.queue_redraw()
		return
	if key==KEY_F11 and mode in ["title","pause"]:
		var cnt := reload_custom_assets()
		hud.note = "Nạp lại Asset: %d Hero · %d Boss · %d Anim · %d Âm thanh" % [int(cnt.heroes),int(cnt.bosses),int(cnt.animations),int(cnt.audio)]
		hud.timer = 1.6
		hud.queue_redraw()
		return
	if key==KEY_U and mode in ["title","pause"]:
		if inspect_mode: toggle_inspect_mode()
		studio.toggle(self)
		hud.queue_redraw()
		return
	if key==KEY_I and mode=="title":
		if studio.open: studio.toggle(self)
		toggle_inspect_mode()
		hud.queue_redraw()
		return
	if key==KEY_F7 and mode in ["title","play","pause"]:
		cycle_arena_scale()
		return
	if key==KEY_P and mode in ["title","pause"]:
		cycle_hero(1)
		return
	if key==KEY_O and mode in ["title","pause"]:
		cycle_weapon(1)
		return
	if mode in ["title","pause"]:
		if key==KEY_C:
			menu.open()
			hud.queue_redraw()
			return
		var toggle:String = {KEY_F1:"reduced",KEY_F2:"calm",KEY_F3:"sound",KEY_F4:"low"}.get(key,"")
		if mode=="title" and key==KEY_G: toggle = "assist"
		if toggle!="":
			profile.fields[toggle] = not profile.fields[toggle]
			settings()
			save_error = not profile.store()
			return
	if mode=="title":
		if hud.show_onboarding:
			if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_ESCAPE]:
				hud.show_onboarding = false
				if live_wide_default: tower_meta.mark_onboarding_seen()
				hud.queue_redraw()
			return
		if key == KEY_ESCAPE:
			hud.lobby_panel = "none" if hud.lobby_panel != "none" else "menu"
			hud.queue_redraw()
			return
		if key==KEY_L and live_wide_default:
			start_eclipse_tower()
			return
		if key==KEY_K and live_wide_default:
			cycle_weapon_aura(1)
			return
		if key==KEY_TAB and live_wide_default:
			if hud.lobby_panel != "loadout":
				hud.lobby_panel = "loadout"
			else:
				hud.lobby_tab = (hud.lobby_tab + 1) % 3
			hud.queue_redraw()
			return
		if key==KEY_H and duel.encounter==Duel.KNIGHT:
			launch(true,randi(),"cleave",true)
			return
		if key==KEY_B:
			gear.open()
			hud.queue_redraw()
			return
		if key==KEY_Y:
			toggle_fierce_mode()
			return
		if key in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:
			cycle_encounter(-1 if key==KEY_BRACKETLEFT else 1)
			return
		if key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_MINUS,KEY_EQUAL,KEY_F8,KEY_F9,KEY_F10]:
			var boss_map := {
				KEY_1:Duel.KNIGHT,KEY_2:Duel.DRAGON,KEY_3:Duel.EMPRESS,
				KEY_4:Duel.SHOGUN,KEY_5:Duel.ARCHON,KEY_6:Duel.STORM,
				KEY_7:Duel.CONSTRUCT,KEY_8:Duel.BEHEMOTH,KEY_9:Duel.KIRIN,
				KEY_0:Duel.FOX,KEY_MINUS:Duel.DUELIST,KEY_EQUAL:Duel.TITAN,
				KEY_F8:Duel.SKY_WYVERN,KEY_F9:Duel.ARACHNID,KEY_F10:Duel.ELDRITCH
			}
			select_encounter(boss_map[key])
			return
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_T]: launch(key==KEY_T)
		return
	if mode=="result" and tower.active and tower.completed and key == KEY_E:
		continue_endless_tower()
		return
	if mode=="result" and duel.outcome=="won" and live_wide_default and not tower.active and not duel.training and key in [KEY_ENTER,KEY_KP_ENTER]:
		cycle_encounter(1)
		launch(false,randi())
		return
	if mode=="result" and tower.active and tower.picking_card and key in [KEY_1,KEY_2,KEY_3]:
		pick_tower_card(key - KEY_1)
		return
	if mode=="result" and duel.outcome=="won" and not duel.training and key in [KEY_LEFT,KEY_RIGHT]:
		var oldest := key==KEY_RIGHT
		if profile.oldest[profile.selected]!=oldest:
			profile.oldest[profile.selected] = oldest
			save_error = not profile.store()
			hud.queue_redraw()
		return
	if key==KEY_R and mode!="ending":
		if tower.active and duel.outcome=="lost":
			start_eclipse_tower()
		else:
			launch(duel.training,randi(),duel.drill,hud.lesson)
	elif key==KEY_M and mode in ["pause","result"]:
		tower.stop_run()
		change("title")
		select_encounter(duel.encounter)
	elif key==KEY_ESCAPE and mode in ["play","pause"]: change("pause" if mode=="play" else "play")
	elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and intro_timer>0.0:
		intro_timer = 0.0
		entrance.clear()
		show_intro = false
	elif key in [KEY_ENTER,KEY_KP_ENTER] and show_intro: show_intro = false
	elif mode=="play":
		# Wave-2 Direction F: Quick-Swap 3-VRM Squad ([C]/[V] always, plus [Z]/[X] when gear skills are unused!)
		if live_wide_default and key == KEY_C:
			perform_squad_swap(squad.next_partner_slot(1))
			return
		if live_wide_default and key == KEY_V:
			perform_squad_swap(squad.next_partner_slot(2))
			return
		if live_wide_default and key == KEY_G:
			trigger_joint_burst()
			return
		var action := controls.bindings.combat_action(Commands.Bindings.KEYBOARD,key,duel.skills.active)
		if action == "" and live_wide_default and key in [KEY_Z,KEY_X]:
			perform_squad_swap(squad.next_partner_slot(1 if key == KEY_Z else 2))
			return
		if action=="lock": duel.locked = not duel.locked
		elif action!="": controls.press(action)
		elif key in [KEY_1,KEY_2,KEY_3,KEY_4]: controls.press("tech"+str(key-KEY_0))

func select_pad(device:int):
	hud.pad_hints = device>=0
	controls.select_pad(device)

func joy_changed(device:int,connected:bool):
	if mode=="title": hud.pad_hints = not Input.get_connected_joypads().is_empty()
	controls.connection(device,connected)
	if connected or device!=pad_id: return
	if menu.visible:
		menu.cancel()
		hud.queue_redraw()
	select_pad(-1)
	if mode=="play": change("pause")

func _input(event):
	if not focused or (event is InputEventKey and event.echo): return
	# Phase 6D-2: Live Frozen-Time Battle Photo Mode Toggle ([F11] anywhere!)
	if event is InputEventKey and event.pressed and event.keycode == KEY_F11 and not (menu.visible or gear.visible or practice.visible or studio.open):
		toggle_battle_photo_mode()
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ENTER and event.alt_pressed:
		toggle_display_mode()
		return
	if battle_photo_mode:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT:
				photo_drag_l = event.pressed
				return
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				photo_drag_r = event.pressed
				return
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
				photo_dist = clampf(photo_dist - 0.42,1.2,24.0)
				return
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				photo_dist = clampf(photo_dist + 0.42,1.2,24.0)
				return
		elif event is InputEventMouseMotion:
			if photo_drag_l:
				photo_yaw = wrapf(photo_yaw - event.relative.x * 0.0075,-PI,PI)
				photo_pitch = clampf(photo_pitch + event.relative.y * 0.0065,-0.32,1.18)
				return
			elif photo_drag_r:
				var right_v := cam.global_transform.basis.x
				var up_v := cam.global_transform.basis.y
				photo_pan += (-right_v * event.relative.x + up_v * event.relative.y) * (0.0028 * photo_dist)
				photo_pan = photo_pan.limit_length(14.0)
				return
		elif event is InputEventKey and event.pressed:
			match event.keycode:
				KEY_ESCAPE: toggle_battle_photo_mode()
				KEY_H: photo_hide_hud = not photo_hide_hud
				KEY_F12, KEY_SPACE:
					request_photo_capture()
					return
				KEY_T:
					photo_focus_idx = (photo_focus_idx + 1) % 3
					photo_pan = Vector3.ZERO
				KEY_F: photo_dof_on = not photo_dof_on
				KEY_R: _reset_battle_photo_cam()
				KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
					_apply_photo_filter(event.keycode - KEY_1)
			hud.queue_redraw()
		return
	# 360-degree Lobby Character Inspection & Photo Mode controls
	if mode=="title" and inspect_mode and not (menu.visible or gear.visible or practice.visible or studio.open):
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT:
				inspect_drag = event.pressed
				return
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
				inspect_dist = clampf(inspect_dist - 0.22,1.15,4.4)
				return
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				inspect_dist = clampf(inspect_dist + 0.22,1.15,4.4)
				return
			elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
				inspect_yaw = 0.36; inspect_pitch = 0.14; inspect_dist = 2.45
				return
		elif event is InputEventMouseMotion and inspect_drag:
			inspect_yaw = wrapf(inspect_yaw - event.relative.x * 0.0085,-PI,PI)
			inspect_pitch = clampf(inspect_pitch + event.relative.y * 0.0065,-0.32,0.72)
			return
		elif event is InputEventKey and event.pressed:
			if event.keycode in [KEY_I,KEY_ESCAPE]:
				toggle_inspect_mode()
			elif event.keycode == KEY_H:
				inspect_hide_hud = not inspect_hide_hud
			elif event.keycode in [KEY_F12,KEY_SPACE]:
				request_photo_capture()
				return
			elif event.keycode == KEY_R:
				inspect_yaw = PI + 0.34; inspect_pitch = 0.10; inspect_dist = 2.35
			elif event.keycode == KEY_P:
				cycle_hero(1)
			elif event.keycode == KEY_O:
				cycle_weapon(1)
			elif event.keycode == KEY_S:
				assets.shader_preset = (assets.shader_preset + 1) % AnimeAssets.PRESET_NAMES.size()
			elif event.keycode == KEY_E:
				inspect_expr = (inspect_expr + 1) % 5
			elif event.keycode == KEY_L:
				inspect_light = (inspect_light + 1) % 6
			elif event.keycode == KEY_B:
				inspect_backdrop = (inspect_backdrop + 1) % 5
			elif event.keycode == KEY_W:
				inspect_weather = not inspect_weather
			elif event.keycode == KEY_A:
				cycle_weapon_aura(1)
			elif event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
				inspect_pose = event.keycode - KEY_1
			hud.queue_redraw()
			return
		return
	# Direction-D Interactive Execution Finisher [E] when Boss is Staggered / Near Death!
	if mode == "play" and can_execute_finisher():
		var exec_press := false
		if event is InputEventKey and event.pressed and event.keycode == KEY_E:
			exec_press = true
		elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_Y:
			exec_press = true
		if exec_press:
			start_finisher()
			hud.queue_redraw()
			return
	# Interactive Shonen Sword Clash Mash Input!
	if mode=="play" and clash_timer > 0.0:
		var is_mash := false
		if event is InputEventKey and event.pressed and event.keycode in [KEY_J,KEY_F,KEY_K,KEY_SPACE,KEY_E]:
			is_mash = true
		elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			is_mash = true
		elif event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_RIGHT_SHOULDER]:
			is_mash = true
		if is_mash:
			clash_power = clampf(clash_power + 0.135,0.0,1.0)
			sound.play("parry")
			cam.shake = maxf(cam.shake,0.11)
			hud.queue_redraw()
			return
	if not (menu.visible or gear.visible or practice.visible or hud.skill_bar.open or studio.open) and mode=="title" and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var pt_m:Vector2 = event.position
		if hud.show_onboarding:
			if hud.ONBOARDING_CLOSE.has_point(pt_m):
				hud.show_onboarding = false
				if live_wide_default: tower_meta.mark_onboarding_seen()
				hud.queue_redraw()
			return
		if hud.lobby_panel == "menu":
			var mix_hit:Dictionary = hud.click_lobby_audio_mixer(pt_m)
			if not mix_hit.is_empty():
				sound.mix.set_level(int(mix_hit.group),int(mix_hit.value))
				sound.mix_layers()
				sound.play("ui")
				hud.queue_redraw()
				return
			if hud.LOBBY_MENU_DISPLAY.has_point(pt_m):
				toggle_display_mode()
				return
			var m_act:String = hud.click_lobby_menu_item(pt_m)
			match m_act:
				"fierce": toggle_fierce_mode()
				"assist": handle(KEY_G)
				"drill": hud.lobby_panel = "none"; handle(KEY_V)
				"lesson": hud.lobby_panel = "none"; handle(KEY_H)
				"skills": hud.lobby_panel = "none"; handle(KEY_N)
				"studio": hud.lobby_panel = "none"; studio.toggle(self)
				"inspect": hud.lobby_panel = "none"; toggle_inspect_mode()
				"help": hud.lobby_panel = "none"; hud.show_onboarding = true
				"fx": handle(KEY_F1)
				"calm": handle(KEY_F2)
				"sound": handle(KEY_F3)
				"low": handle(KEY_F4)
				"controls": hud.lobby_panel = "none"; menu.open()
				"close": hud.lobby_panel = "none"
				"quit": get_tree().quit(); return
				"":
					if not hud.LOBBY_MENU_RECT.has_point(pt_m):
						hud.lobby_panel = "none"
			hud.queue_redraw()
			return
		if hud.lobby_panel == "bosses":
			if hud.LOBBY_PANEL_CLOSE.has_point(pt_m) or not hud.LOBBY_PANEL_RECT.has_point(pt_m):
				hud.lobby_panel = "none"
				hud.queue_redraw()
				return
			var b_pill:int = hud.click_boss_pill(pt_m)
			if b_pill >= 0 and b_pill < Duel.ALL_ENCOUNTERS.size():
				select_encounter(Duel.ALL_ENCOUNTERS[b_pill])
				return
			if hud.LOBBY_BOSSES_SCALE.has_point(pt_m):
				cycle_arena_scale()
				return
			if hud.LOBBY_BOSSES_PLAY.has_point(pt_m):
				handle(KEY_ENTER)
				return
			return
		if hud.lobby_panel == "loadout":
			if hud.LOBBY_PANEL_CLOSE.has_point(pt_m) or not hud.LOBBY_PANEL_RECT.has_point(pt_m):
				hud.lobby_panel = "none"
				hud.queue_redraw()
				return
			if hud.LOBBY_HERO.has_point(pt_m):
				cycle_hero(1)
				return
			var h_pick:int = hud.click_hero_portrait(pt_m)
			if h_pick >= 0:
				select_hero(h_pick)
				return
			if hud.LOBBY_WEAPON.has_point(pt_m):
				cycle_weapon(1)
				return
			if hud.LOBBY_SKILLS.has_point(pt_m):
				hud.lobby_panel = "none"
				handle(KEY_N)
				return
			if hud.LOBBY_SCALE.has_point(pt_m):
				cycle_arena_scale()
				return
			if hud.LOBBY_STUDIO.has_point(pt_m):
				hud.lobby_panel = "none"
				studio.toggle(self)
				hud.queue_redraw()
				return
			if hud.LOBBY_INSPECT.has_point(pt_m):
				hud.lobby_panel = "none"
				toggle_inspect_mode()
				hud.queue_redraw()
				return
			if live_wide_default:
				var t_hit:int = hud.click_lobby_tab(pt_m)
				if t_hit >= 0:
					hud.lobby_tab = t_hit
					hud.queue_redraw()
					return
				if hud.lobby_tab == 0:
					if hud.LOBBY_TOWER.has_point(pt_m):
						start_eclipse_tower()
						return
					if hud.LOBBY_SUMMARY_BOX.has_point(pt_m):
						hud.lobby_tab = 1
						hud.queue_redraw()
						return
				elif hud.lobby_tab == 1:
					var sq_slot:int = hud.click_lobby_squad_slot(pt_m)
					if sq_slot >= 0:
						cycle_squad_slot(sq_slot,1)
						return
					if hud.LOBBY_AURA.has_point(pt_m):
						cycle_weapon_aura(1)
						return
				else:
					var r_slot:int = hud.click_lobby_relic_slot(pt_m)
					if r_slot >= 0:
						cycle_relic_slot(r_slot,1)
						return
					var m_key:String = hud.click_lobby_modifier(pt_m)
					if m_key != "":
						toggle_boss_modifier(m_key)
						return
			return
		# Default Clean Sảnh Chờ (lobby_panel == "none")
		if hud.LOBBY_HELP.has_point(pt_m):
			hud.show_onboarding = true
			hud.queue_redraw()
			return
		if hud.LOBBY_MENU_PILL.has_point(pt_m) or hud.LOBBY_NAV_MENU.has_point(pt_m):
			hud.lobby_panel = "menu"
			hud.queue_redraw()
			return
		if hud.LOBBY_PLAY.has_point(pt_m):
			handle(KEY_ENTER)
			return
		if hud.LOBBY_NAV_BOSSES.has_point(pt_m) or hud.LOBBY_BOSS_CURRENT.has_point(pt_m):
			hud.lobby_panel = "bosses"
			hud.queue_redraw()
			return
		if hud.LOBBY_NAV_LOADOUT.has_point(pt_m):
			hud.lobby_panel = "loadout"
			hud.queue_redraw()
			return
		if hud.LOBBY_NAV_TOWER.has_point(pt_m):
			if live_wide_default: start_eclipse_tower()
			return
		if hud.LOBBY_NAV_TRAIN.has_point(pt_m):
			handle(KEY_T)
			return
		if hud.LOBBY_BOSS_PREV.has_point(pt_m):
			cycle_encounter(-1)
			return
		if hud.LOBBY_BOSS_NEXT.has_point(pt_m):
			cycle_encounter(1)
			return
		return
	if mode=="result" and tower.active and tower.completed and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if hud.TOWER_ENDLESS_BTN.has_point(event.position):
			continue_endless_tower()
			return
	if mode=="result" and tower.active and tower.picking_card and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var c_idx:int = hud.click_tower_card(event.position)
		if c_idx >= 0:
			pick_tower_card(c_idx)
			return
	if mode=="result" and duel.outcome=="won" and not duel.training and not (tower.active and (tower.completed or tower.picking_card)) and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var r_act:String = hud.click_result_action(event.position)
		match r_act:
			"retry": handle(KEY_R); return
			"next": handle(KEY_ENTER); return
			"lobby": handle(KEY_M); return
	if mode=="play" and live_wide_default and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_MIDDLE:
		perform_squad_swap(squad.next_partner_slot(1))
		return
	if not (menu.visible or gear.visible or practice.visible or hud.skill_bar.open) and studio.handle_input(self,event):
		return
	if not (menu.visible or gear.visible or practice.visible) and hud.skill_bar.handle_input(self,event):
		return
	if menu.visible or gear.visible or practice.visible:
		if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton): return
		if not event.pressed: return
		if event is InputEventJoypadButton: select_pad(event.device)
		else: hud.pad_hints = false
		if practice.visible:
			if practice.input(event): launch(true,randi(),practice.choices[practice.row])
		elif gear.visible:
			if event is InputEventKey and event.pressed and event.keycode==KEY_N:
				gear.visible = false
				hud.skill_bar.open = true
				hud.queue_redraw()
				return
			if gear.input(event):
				profile.weapon_choice = -1
				save_error = not profile.store()
			var choice:Array = gear.draft if gear.visible else gear.equipped
			var w_vis := int(choice[0]) if gear.visible or profile.weapon_choice<0 else profile.weapon_choice
			hero.equip_twins(w_vis==1)
		else: menu.input(self,event)
		hud.queue_redraw()
		return
	if event is InputEventJoypadMotion:
		if controls.moved(event): select_pad(event.device)
		return
	if event is InputEventMouseMotion:
		if mode=="play": cam.rotate_view(Vector2(0 if duel.locked else event.relative.x,event.relative.y)*0.003)
		return
	if mode=="play":
		var action := controls.action_for(event,duel.skills.active)
		if action!="":
			controls.button(event,action)
			if event.pressed:
				hud.pad_hints = event is InputEventJoypadButton
				if action=="lock": duel.locked = not duel.locked
			return
	if event is InputEventKey and event.pressed:
		hud.pad_hints = false
		handle(event.keycode)
	elif event is InputEventJoypadButton and event.pressed:
		var b:int = event.button_index
		var key:int
		if b==JOY_BUTTON_START and mode in ["title","play","pause"]: key = KEY_ENTER if mode=="title" else KEY_ESCAPE
		elif b==JOY_BUTTON_X and mode in ["title","pause"]: key = KEY_C
		elif b==JOY_BUTTON_BACK and mode in ["pause","result"]: key = KEY_M
		elif b==JOY_BUTTON_A and mode in ["pause","result"]: key = KEY_R
		elif b==JOY_BUTTON_LEFT_SHOULDER and mode in ["title","pause","result"]: key = KEY_V
		elif mode=="result" and b in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
			key = KEY_LEFT if b==JOY_BUTTON_DPAD_LEFT else KEY_RIGHT
		elif b==JOY_BUTTON_Y and mode=="title": key = KEY_T
		elif b==JOY_BUTTON_RIGHT_SHOULDER and mode=="title": key = KEY_H
		elif b==JOY_BUTTON_B and mode=="title": key = KEY_B
		elif mode=="title" and b in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
			key = KEY_1 if b==JOY_BUTTON_DPAD_LEFT else KEY_2
		elif mode=="title" and b==JOY_BUTTON_DPAD_UP: key = KEY_3
		elif mode=="play" and b==JOY_BUTTON_DPAD_DOWN:
			controls.press("tech1")
			return
		else: return
		select_pad(event.device)
		handle(key)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
		if menu.visible:
			menu.cancel()
			hud.queue_redraw()
		if mode=="play": change("pause")
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN: focused = true

func drive():
	var frame := controls.input_frame(duel.ticks+1,cam,duel.locked,stats)
	if show_intro and (frame.press!="" or frame.held or frame.move_world!=Vector3.ZERO): show_intro = false
	if duel.training and frame.press=="echo" and duel.echoes.is_empty():
		hud.empty_echo_until = duel.ticks+90
	var prior_lane:Vector3 = duel.furnace.cool if duel.furnace else Vector3.ZERO
	var pre_hp:int = duel.hp
	if frame.press != "":
		var k_col := hud.GOLD if frame.press in ["parry","totality","echo"] else (hud.CYAN if frame.press in ["dash","jump"] else hud.WHITE)
		training_lab.record_input(frame.press.to_upper(),k_col)
	duel.step(frame.move_world,frame.press,frame.held)
	if live_wide_default and not duel.training and tower_meta.mod_no_heal and duel.hp > pre_hp:
		duel.hp = pre_hp
	if duel.ticks>=42 or duel.state!="approach": show_intro = false
	if not duel.echoes.is_empty() or duel.action=="echo": hud.empty_echo_until = 0
	var echo := ""
	var healing := ""
	var notice := ""
	var contact := false
	for e in duel.events:
		fx.burst(e,duel)
		var blocked:bool = e.id=="hurt" and duel.guard and duel.action!="hurt"
		# Q and a lethal Q each have a single attack transient.
		var covered:bool = (e.id=="hit" and e.action=="totality") or (e.id=="totality" and duel.outcome=="won")
		if not covered:
			var cue:String = "block" if blocked else e.id
			var w_sfx := "1" if duel.weapon in [1,4] else "0"
			if e.id=="haki_clash":
				cue = "haki_clash"
			elif e.id in ["soru_warp","soru_burst"]:
				cue = "dash" if e.id=="soru_warp" else "sword_heavy"
			elif e.id=="slash" and (duel.weapon>0 or duel.hero_id>0 or live_wide_default):
				if duel.weapon==duel.WeaponSpec.DUAL: cue = "sword_twin"
				elif duel.weapon==duel.WeaponSpec.GREATSWORD: cue = "weapon_greatsword"
				elif duel.weapon==duel.WeaponSpec.SCYTHE or e.action in ["heavy","plunge","counter","shatter"]: cue = "sword_heavy"
				elif duel.weapon in [duel.WeaponSpec.SPEAR,duel.WeaponSpec.STAFF]: cue = "weapon_pole"
				elif duel.weapon==duel.WeaponSpec.CHAKRAM: cue = "weapon_chakram"
				else: cue = "sword_light"
			elif e.id=="skill" and e.action in duel.WeaponSpec.ARTS: cue = e.action+"_"+w_sfx
			elif e.id=="tech_cast":
				var sid:int = clampi(duel.tech.active_id,1,duel.TechniqueSpec.COUNT)
				match sid:
					21: cue = "elem_water"
					7,10,15,22: cue = "elem_fire"
					12,14: cue = "elem_lightning"
					1,6,9,13,28: cue = "elem_ice"
					8,17,26,31: cue = "elem_wind"
					25,32: cue = "elem_earth"
					3,4,16,20,23: cue = "elem_light"
					2,11,18,19,24: cue = "elem_void"
					5,27: cue = "elem_nature"
					29: cue = "sword_twin"
					30: cue = "haki_clash"
					_: cue = "comet_"+w_sfx
			elif e.id=="tech_water": cue = "elem_water"
			elif e.id in ["tech_meteor","tech_inferno","tech_nova","tech_pierce","tech_dual"]: cue = "elem_fire"
			elif e.id in ["tech_thunder","tech_dragon_hit"]: cue = "elem_lightning"
			elif e.id in ["tech_frost","tech_burst","tech_upper","tech_rain"]: cue = "elem_ice"
			elif e.id in ["tech_wind","tech_soar","flight","tech_slip","tech_strings"]: cue = "elem_wind"
			elif e.id in ["tech_earth","tech_kingslam"]: cue = "elem_earth"
			elif e.id in ["tech_star","tech_aegis","tech_smite","tech_gatelances","tech_constellation"]: cue = "elem_light"
			elif e.id in ["tech_blackhole","tech_dimslash","tech_scissors","tech_chrono","tech_blossom"]: cue = "elem_void"
			elif e.id in ["tech_nature","tech_flurry"]: cue = "elem_nature"
			elif e.id=="tech_gatling": cue = "sword_twin"
			elif e.id=="tech_haki": cue = "haki_clash"
			elif e.id.begins_with("tech_"): cue = "sword_heavy"
			if e.id=="break" and duel.mirrors and e.pos!=duel.boss: cue = "glass"
			if e.id=="echo" and duel.furnace and duel.furnace.cool!=Vector3.ZERO and duel.furnace.cool!=prior_lane:
				cue = "quench"
			if live_wide_default and e.id in ["warn","strike","quake"] and cam != null:
				sound.play_spatial(cue,e.pos,cam.global_position,cam.global_transform.basis.x,duel.move)
			else:
				sound.play(cue,duel.move)
		if e.id in ["haki_clash","tech_haki","tech_kingslam"] or (e.id=="totality" and duel.hero_id>0):
			hud.trigger_impact_frame(0.072 if e.id in ["totality","tech_kingslam"] else 0.058)
		if live_wide_default and not cam.calm and not cam.reduced:
			if e.id == "parry":
				var p_mid:Vector3 = duel.ground(duel.hero).lerp(duel.boss,0.5) + Vector3.UP * 1.2
				parry_cam_t = parry_cam_max
				var pc_sign := 1.0 if (duel.ticks % 2 == 0) else -1.0
				var pc_txt := String(e.get("text",""))
				if hero.star and hero.star.active_avatar:
					hero.star.active_avatar.trigger_parry_smirk(0.85)
					hero.star.active_avatar.trigger_cloth_impulse(-duel.toward(),1.35)
				hud.trigger_impact_frame(0.078,hud.GOLD,"parry")
				fx.spectacle.spawn_hero_elem_light(duel.ground(duel.hero),hud.GOLD,2.8,0.40)
				if "×3" in pc_txt:
					parry_chain_cam_t = parry_chain_cam_max
					hitstop_t = maxf(hitstop_t,0.098)
					cam.trigger_parry_snap(p_mid,pc_sign)
					cam.shake = maxf(cam.shake,0.16)
					sound.trigger_bgm_intensity(1.6)
					fx.spectacle.spawn_ground_arcs(p_mid,Color("ffd052"),Color("fff8e0"),0.52)
					if not cam.reduced and not cam.calm:
						post_fx.pulse_impact_frame(0.78,hud.GOLD)
					hud.push_floater(p_mid + Vector3.UP * 0.55,"LIÊN PHẢN ×3 · PHÁ THẾ!",hud.GOLD,true)
				elif "×2" in pc_txt:
					cam.trigger_parry_snap(p_mid,pc_sign)
					hud.push_floater(p_mid + Vector3.UP * 0.48,"LIÊN PHẢN ×2!",hud.CYAN,true)
				else:
					cam.trigger_parry_snap(p_mid,pc_sign)
				sound.duck_bgm(-5.5,0.45)
				post_fx.pulse_chromatic(0.72,hud.GOLD,0.28)
				post_fx.pulse_speedlines(0.82,Color("ff9e38"))
				fx.spectacle.on_event({"id":"parry_spark","pos":p_mid,"dir":duel.toward()},duel)
			elif e.id == "totality":
				ult_cam_t = ult_cam_max
				ult_director.start_ult(duel.hero_id,ult_cam_max)
				sound.duck_bgm(-7.5,1.35)
				sound.play("ult_charge")
				sound.play("ult_slash")
				var el_ult_col := Color(String(duel.HeroSpec.STYLES[clampi(duel.hero_id,0,duel.HeroSpec.COUNT - 1)][4]))
				post_fx.pulse_chromatic(1.0,el_ult_col,0.42)
				post_fx.pulse_speedlines(0.88,el_ult_col)
				fx.spectacle.spawn_hero_elem_light(duel.ground(duel.hero),el_ult_col,3.2,0.72)
				if not cam.reduced and not cam.calm:
					post_fx.pulse_impact_frame(0.92,el_ult_col)
		if not cam.calm and not cam.reduced:
			match e.id:
				"hit": cam.shake = maxf(cam.shake,0.059)
				"parry": cam.shake = 0.086
				"haki_clash": cam.shake = 0.165
				"soru_burst": cam.shake = maxf(cam.shake,0.095)
				"break": cam.shake = 0.115
				"hurt": cam.shake = 0.046 if blocked else 0.127
				"totality","finish": cam.shake = 0.127
				"tech_burst","tech_scissors","tech_star","tech_pierce","tech_rain","tech_meteor","tech_dragon_hit","tech_frost","tech_thunder","tech_inferno","tech_constellation","tech_soar","tech_dimslash","tech_blackhole","tech_gatelances","tech_water","tech_nova","tech_smite","tech_blossom","tech_earth","tech_wind","tech_nature","tech_dual","tech_gatling","tech_haki","tech_strings","tech_kingslam":
					cam.shake = maxf(cam.shake,0.145 if e.id in ["tech_meteor","tech_inferno","tech_dimslash","tech_blackhole","tech_nova","tech_smite","tech_earth","tech_dual","tech_haki","tech_kingslam"] else 0.088)
		if e.id in ["strike","quake"]:
			contact = true
			if live_wide_default and duel.radius > 13.5 and duel.move in ["fall","ring","landing","snow","cataclysm","sky_dive","thunder_chain"]:
				var b_cr_k := "ice" if duel.encounter.id in ["empress","kirin"] else ("void" if duel.encounter.id in ["eldritch","arachnid","behemoth"] else ("thunder" if duel.encounter.id in ["storm","construct"] else "fire"))
				fx.destruction.add_crater(duel.boss,3.0,b_cr_k,duel.radius)
		if e.id=="hit" and e.text!="":
			var raw_dmg := int(e.text)
			if raw_dmg > match_peak_hit: match_peak_hit = raw_dmg
			if hero.star and hero.star.active_avatar:
				hero.star.active_avatar.trigger_hit_recoil(1.15 if raw_dmg >= 14 else 0.72)
			var big_hit:bool = raw_dmg>=14 or duel.action in ["counter","heavy","plunge","totality","echo"] or duel.TechniqueSpec.is_tech_action(duel.action)
			var disp_val := raw_dmg*118+((duel.ticks*13)%29)
			var num_col := hud.CYAN if duel.action=="echo" else (hud.GOLD if big_hit else hud.WHITE)
			hud.push_floater(duel.boss,str(disp_val)+("!" if raw_dmg>=24 else ""),num_col,big_hit)
			if duel.action=="counter":
				hud.push_floater(duel.boss+Vector3.UP*0.48,"RIPOSTE",hud.GOLD,true)
			if live_wide_default:
				var hit_dir:Vector3 = duel.toward()
				# Wave-2/3 Bonus Damage: Superconduct Armor Shred + Air/Tower Blessing Multipliers + Style Rank Q Energy!
				var extra_mult := 1.0
				if squad.is_shredded(): extra_mult *= 1.25
				if duel.action in ["air1","air2"]: extra_mult *= tower.air_bonus_mult() * tower_meta.relic_air_mult()
				elif duel.action == "plunge": extra_mult *= tower.air_bonus_mult() * tower_meta.relic_plunge_mult()
				elif duel.action in ["counter","echo"]: extra_mult *= tower_meta.relic_counter_mult()
				if synergy.is_matrix_active(): extra_mult *= tower_meta.relic_matrix_dmg_mult()
				extra_mult *= tower.damage_bonus_mult()
				if duel.TechniqueSpec.is_tech_action(duel.action) or duel.action == "echo":
					extra_mult *= tower.skill_bonus_mult()
					var cs_h := tower.crimson_siphon_heal()
					if cs_h > 0 and not tower_meta.mod_no_heal:
						duel.hp = mini(duel.MAX_HP,duel.hp + cs_h)
				elif duel.action == "totality":
					extra_mult *= tower.ult_bonus_mult()
				var total_hit_d := raw_dmg
				if extra_mult > 1.01 and duel.bhp > 1:
					var bonus_d := maxi(1,int(round(float(raw_dmg) * (extra_mult - 1.0))))
					duel.bhp = maxi(1,duel.bhp - bonus_d)
					total_hit_d += bonus_d
				# Phase 6D-1 Roguelike Blessing: Thiên Lôi Kết Liễu (Combo Finisher / Plunge calls down Sky Lightning!)
				if tower.active and duel.action in ["light3","heavy","plunge"] and duel.bhp > 1:
					var sb_d := tower.sky_bolt_damage()
					if sb_d > 0:
						duel.bhp = maxi(1,duel.bhp - sb_d)
						total_hit_d += sb_d
						fx.spectacle.on_event({"id":"tech_thunder","pos":duel.boss,"dir":hit_dir},duel)
						sound.play("elem_lightning")
						hud.push_floater(duel.boss + Vector3.UP * 1.15,"⚡ THIÊN LÔI -%d" % sb_d,Color("ffe95c"),true)
				training_lab.record_hit(total_hit_d,duel.action.to_upper())
				var style_e := style_rank.energy_bonus_on_hit()
				if style_e > 0:
					duel.energy = mini(100,duel.energy + style_e)
				var s_tag := "air_" + duel.action if duel.action in ["air1","air2","plunge"] else ("tech_" + str(duel.tech.active_id) if duel.TechniqueSpec.is_tech_action(duel.action) else duel.action)
				var s_pts := (115.0 if duel.action == "plunge" else (78.0 if duel.action in ["air1","air2"] else (85.0 if big_hit else 42.0))) * tower_meta.modifier_style_mult()
				if style_rank.add_action(s_tag,s_pts,"KHÔNG KÍCH!" if duel.action in ["air1","air2","plunge"] else ""):
					sound.play("rank_up")
				match_max_combo = maxi(match_max_combo,style_rank.combo)
				match_reactions = maxi(match_reactions,squad.total_reactions)
				# Apply elemental aura / trigger 4 Elemental Reactions on Boss!
				var hit_elem := squad.element_for_tech(duel.tech.active_id) if duel.TechniqueSpec.is_tech_action(duel.action) else squad.active_element()
				_apply_boss_element(hit_elem)
				_handle_core_break(false)
				if duel.action == "plunge":
					var p_heal := tower_meta.relic_plunge_heal()
					if p_heal > 0: duel.hp = mini(duel.MAX_HP,duel.hp + p_heal)
					var p_syn := tower_meta.relic_plunge_synergy()
					if p_syn > 0.0: synergy.add_gauge(p_syn * tower_meta.relic_synergy_gain_mult())
					if tower_meta.has_relic(6): duel.stagger = mini(100,duel.stagger + 15)
					fx.destruction.add_crater(duel.boss,3.2,"earth",duel.radius)
					fx.destruction.spawn_debris(duel.boss,12,1.25)
					spawn_hero_afterimage(squad.element_color(squad.active_element()),0.40)
				var is_tech_act:bool = duel.TechniqueSpec.is_tech_action(duel.action)
				var mega_hit:bool = duel.action in ["totality","plunge"] or (is_tech_act and int(duel.tech.active_id) in [3,10,13,15,18,19,22,23,25,28,30,32])
				var el_col_hit:Color = squad.element_color(hit_elem)
				knight.apply_impact_recoil(hit_dir,1.25 if mega_hit else (1.05 if big_hit else 0.50),0.095 if mega_hit else (0.072 if big_hit else 0.04))
				if not cam.reduced:
					hitstop_t = maxf(hitstop_t,0.112 if mega_hit else (0.080 if big_hit else 0.036))
					cam.punch(hit_dir,0.35 if mega_hit else (0.25 if big_hit else 0.12))
					cam.fov_pulse(7.4 if mega_hit else (4.4 if big_hit else 1.5))
					if mega_hit:
						cam.shake = maxf(cam.shake,0.155)
						hud.trigger_impact_frame(0.080,el_col_hit)
						post_fx.pulse_chromatic(0.72,el_col_hit,0.24)
						post_fx.pulse_speedlines(0.86,el_col_hit)
						sound.duck_bgm(-5.0,0.60)
						sound.play("finisher_impact")
					elif big_hit:
						cam.shake = maxf(cam.shake,0.092)
						hud.trigger_impact_frame(0.052,el_col_hit)
						post_fx.pulse_chromatic(0.40,el_col_hit,0.15)
				if mega_hit or big_hit:
					var kb := duel.boss + hit_dir * (1.12 if mega_hit else 0.72)
					if kb.length() <= duel.radius - 1.2:
						duel.boss = kb
					var cr_kind := "ice" if hit_elem == "ice" else ("void" if hit_elem == "void" else ("thunder" if hit_elem == "thunder" else "fire"))
					fx.destruction.add_crater(duel.boss,3.5 if mega_hit else 2.2,cr_kind,duel.radius)
					fx.destruction.add_slash_scar(duel.boss,hit_dir,4.6 if mega_hit else 3.2,cr_kind,duel.radius)
					fx.spectacle.spawn_hero_elem_light(duel.ground(duel.hero),el_col_hit,2.6 if mega_hit else 1.8,0.36)
					fx.destruction.spawn_debris(duel.boss,11 if mega_hit else 5,1.25 if mega_hit else 0.78)
					var ph:Dictionary = fx.destruction.hit_pillar_near(duel.boss,2.95,hit_dir,mega_hit)
					if bool(ph.hit):
						sound.play("pillar_break" if bool(ph.broken) else "pillar_crack")
						if bool(ph.broken):
							duel.stagger = mini(100,duel.stagger + 22)
							hud.push_floater(Vector3(ph.pos) + Vector3.UP * 1.4,"SẬP TRỤ ĐÁ!",hud.GOLD,true)
		elif e.id=="parry":
			hud.push_floater(duel.hero.lerp(duel.boss,0.45)+Vector3.UP*0.35,"PARRY",hud.GOLD,true)
			if live_wide_default:
				synergy.add_gauge(14.0 * tower_meta.relic_synergy_gain_mult())
				var pe := tower_meta.relic_parry_energy()
				if pe > 0: duel.energy = mini(100,duel.energy + pe)
				var ps := tower_meta.relic_parry_stagger()
				if ps > 0: duel.stagger = mini(100,duel.stagger + ps)
				if style_rank.add_action("parry",125.0 * tower_meta.modifier_style_mult(),"ĐOẠT ẤN HOÀN HẢO!"): sound.play("rank_up")
				knight.apply_impact_recoil(duel.toward(),0.85,0.07)
				if not cam.reduced:
					hitstop_t = maxf(hitstop_t,0.082)
					cam.punch(-duel.toward(),0.22)
			if (duel.hero_id>0 or duel.fierce_ai) and dialogue_cd <= 0.0:
				hud.trigger_dialogue(duel.HeroSpec.NAMES[duel.hero_id].to_upper(),"ĐOẠT ẤN PHẢN ĐÒN",BattleLines.ART_LINES["parry"],false,1.35)
				dialogue_cd = 5.0
		elif e.id=="perfect":
			if live_wide_default:
				spawn_hero_afterimage(squad.element_color(squad.active_element()),0.45)
				if style_rank.add_action("perfect_dodge",115.0 * tower_meta.modifier_style_mult(),"NÉ TÀN ẢNH!"): sound.play("rank_up")
				if synergy.trigger_matrix(tower_meta.relic_matrix_bonus_s()):
					sound.play("matrix_slow")
					post_fx.pulse_chromatic(0.75,Color("9a6bff"),0.28)
					hud.push_floater(duel.hero + Vector3.UP * 1.45,"✦ SIÊU THỜI KHÔNG! ✦",Color("b280ff"),true)
				# Phase 6D-1 Roguelike Blessing: Băng Ảnh Né Đòn (Perfect Dodge triggers Frost Shatter Burst!)
				if tower.active and duel.bhp > 1:
					var fp_d := tower.frost_phantom_damage()
					if fp_d > 0:
						duel.bhp = maxi(1,duel.bhp - fp_d)
						duel.stagger = mini(100,duel.stagger + 14)
						fx.spectacle.on_event({"id":"tech_frost","pos":duel.boss,"dir":duel.toward()},duel)
						sound.play("elem_ice")
						hud.push_floater(duel.boss + Vector3.UP * 1.05,"❄ BĂNG ẢNH -%d" % fp_d,hud.CYAN,true)
			if (duel.hero_id>0 or duel.fierce_ai) and dialogue_cd <= 0.0:
				hud.trigger_dialogue(duel.HeroSpec.NAMES[duel.hero_id].to_upper(),"TÀN ẢNH NÉ CHUẨN",BattleLines.ART_LINES["perfect"],false,1.35)
				dialogue_cd = 5.0
		elif e.id=="boss_step":
			hud.push_floater(e.pos+Vector3.UP*0.4,"ẢO ẢNH!",hud.RED,false)
		elif e.id=="break" and e.pos==duel.boss:
			hud.push_floater(duel.boss+Vector3.UP*0.55,"VỠ GIÁP ×1.4",hud.CYAN,true)
			if live_wide_default:
				synergy.add_gauge(35.0)
				knight.apply_impact_recoil(duel.toward(),1.18,0.095)
				if not cam.reduced:
					hitstop_t = maxf(hitstop_t,0.105)
					cam.punch(duel.toward(),0.30)
		elif e.id=="hurt" and live_wide_default:
			style_rank.on_hurt(blocked)
			if tower.active and not blocked and tower.count_card("aegis_flow") > 0:
				duel.hp = mini(duel.MAX_HP,duel.hp + 4)
			hero.apply_impact_recoil(-duel.toward(),0.42 if blocked else 0.94,0.055)
			if not cam.reduced:
				hitstop_t = maxf(hitstop_t,0.036 if blocked else 0.062)
				cam.punch(-duel.toward(),0.14 if blocked else 0.26)
		elif e.id=="shift" and live_wide_default:
			if hero.star and hero.star.active_avatar:
				hero.star.active_avatar.trigger_surprise(0.65)
				hero.star.active_avatar.trigger_cloth_impulse(-duel.toward(),1.85)
			# Direction-D Boss Phase II Awakening Set-Piece!
			if not cam.calm and not cam.reduced:
				phase_cam_t = phase_cam_max
				hitstop_t = maxf(hitstop_t,0.065)
				post_fx.pulse_chromatic(0.95,hud.RED,0.38)
				post_fx.pulse_speedlines(0.82,hud.RED)
			sound.play("phase2_shatter")
			sound.duck_bgm(-8.0,1.25)
			sound.trigger_bgm_intensity(2.0)
			fx.spectacle.on_event({"id":"haki_clash","pos":duel.boss,"dir":-duel.toward()},duel)
			fx.destruction.add_crater(duel.boss,3.8,"void",duel.radius)
			fx.destruction.spawn_debris(duel.boss,16,1.35)
			var p_sh:Dictionary = fx.destruction.hit_pillar_near(duel.boss,5.5,-duel.toward(),true)
			if bool(p_sh.broken): sound.play("pillar_break")
			var away := duel.ground(duel.hero) - duel.boss
			away.y = 0.0
			if away.length() < 4.8:
				var a_dir := away.normalized() if away.length_squared() > 0.01 else Vector3.BACK
				var pushed := duel.boss + a_dir * 4.85
				if pushed.length() > duel.radius - 1.2:
					pushed = pushed.normalized() * (duel.radius - 1.2)
				duel.hero = pushed
				hero.apply_impact_recoil(a_dir,0.85,0.06)
			cam.shake = maxf(cam.shake,0.17)
		elif live_wide_default and e.id == "tech_cast":
			# Wave-7D-2: Beat 1 Anticipation Pull (tight FOV dip + speedlines coil before strike releases!)
			if not cam.reduced:
				cam.fov_pulse(-4.0)
				post_fx.pulse_speedlines(0.54,squad.element_color(squad.element_for_tech(int(duel.tech.active_id))))
		elif live_wide_default and (e.id in ["totality","tech_meteor","tech_inferno","tech_earth","tech_kingslam","tech_blackhole","tech_haki"]):
			var p_sk:Dictionary = fx.destruction.hit_pillar_near(e.pos,3.4,duel.toward(),false)
			if bool(p_sk.hit):
				sound.play("pillar_break" if bool(p_sk.broken) else "pillar_crack")
		if e.id=="totality":
			var h_u:int = clampi(duel.hero_id,0,duel.HeroSpec.COUNT-1)
			hud.trigger_dialogue(duel.HeroSpec.NAMES[h_u].to_upper(),duel.HeroSpec.ULT_TITLES[h_u],BattleLines.HERO_ULT_LINES[h_u],false,2.5)
			if duel.hero_id>0 or duel.fierce_ai: sound.play_voice(false,"",h_u,"ult")
			if live_wide_default and tower.active:
				var ref_e := tower.ult_refund_energy()
				if ref_e > 0:
					duel.energy = mini(100,duel.energy + ref_e)
					hud.push_floater(duel.hero + Vector3.UP * 1.45,"✦ HOÀN +%d%% Q" % ref_e,hud.GOLD,false)
		elif e.id=="skill" and e.action in duel.WeaponSpec.ARTS and (duel.hero_id>0 or duel.fierce_ai) and dialogue_cd <= 0.0:
			hud.trigger_dialogue(duel.HeroSpec.NAMES[duel.hero_id].to_upper(),duel.art_name(e.action),BattleLines.ART_LINES.get(e.action,""),false,1.65)
			dialogue_cd = 5.0
			sound.play_voice(false,"",duel.hero_id,"attack")
		elif e.id=="shift" and BattleLines.BOSS_SHIFT_LINES.has(duel.encounter.id):
			hud.trigger_dialogue(duel.encounter.title,"THỨC TỈNH PHA II",BattleLines.BOSS_SHIFT_LINES[duel.encounter.id],true,2.4)
			if duel.hero_id>0 or duel.fierce_ai: sound.play_voice(true,duel.encounter.id,duel.hero_id,"ult")
		elif duel.TechniqueSpec.is_tech_action(duel.action) and duel.age<=1 and e.id not in ["hit","hint","hurt","boss_step"] and dialogue_cd <= 0.0:
			var sk_i:int = clampi(duel.tech.active_id,1,duel.TechniqueSpec.COUNT)
			hud.trigger_dialogue(duel.HeroSpec.NAMES[duel.hero_id].to_upper(),duel.TechniqueSpec.NAMES[sk_i],BattleLines.TECH_LINES.get(sk_i,""),false,1.75)
			dialogue_cd = 5.0
		if e.id=="hurt": hud.record_damage(duel,e.text,contact)
		elif e.id=="echo":
			echo = "Dư Ảnh · "+e.text
			if hud.lesson: hud.returned = true
		elif e.id=="heal": healing = e.text+" HP"
		elif e.text!="" and e.id not in ["warn","hit"]: notice = e.text
	if echo!="" or notice!="":
		hud.note = echo
		if notice!="": hud.note += ("  •  " if echo!="" else "")+notice
		if healing!="": hud.note += "  •  "+healing
		hud.timer = 0.81
	if duel.outcome!="":
		if duel.outcome=="won" and not duel.training:
			var previous := profile.cleared()
			if profile.record(duel.encounter.id,duel.assist,duel.ticks):
				if profile.cleared()>previous: reward = Profile.REWARDS[previous]
				save_error = not profile.store()
			if live_wide_default:
				last_boss_medals = tower_meta.record_boss_victory(duel.encounter.id,duel.ticks,style_rank.peak_rank_idx,duel.hits,duel.parries)
		_begin_ending_cinematic()
	elif live_wide_default and duel.fierce_ai:
		# Wave-2 Direction H: Air-Combo Hang Suspension + Dash/Air VRM Ghost Afterimages!
		if duel.action != last_hero_action:
			if duel.action in ["dash","air1","air2","plunge","totality"] or duel.TechniqueSpec.is_tech_action(duel.action):
				var el_c:Color = squad.element_color(squad.active_element())
				spawn_hero_afterimage(el_c,0.36)
				if duel.action in ["dash","plunge"]:
					post_fx.pulse_speedlines(0.72 if duel.action == "dash" else 0.92,el_c)
				if live_wide_default and duel.action in ["light3","heavy","plunge","counter"]:
					cam.punch(duel.toward(),0.22 if duel.action in ["heavy","plunge"] else 0.14)
					if duel.action in ["heavy","plunge","counter"]:
						post_fx.pulse_chromatic(0.38,el_c)
			last_hero_action = duel.action
		# Phase 6 Step 5: Biome-matched Ground Landing Shockwave Ring (Snow / Mirror Ripple / Sakura / Dust)!
		if live_wide_default and prev_hero_y > 0.28 and duel.hero.y <= 0.02:
			var land_pos:Vector3 = duel.ground(duel.hero)
			var heavy_land:bool = duel.action == "plunge" or prev_hero_y > 1.35
			var l_sz := 6.4 if heavy_land else 3.8
			var m_th:int = duel.encounter.map_theme
			if m_th == 6 or duel.mirrors != null:
				fx.spectacle.spawn_dust_ring(land_pos,Color("dff8ff"),Color("52c8ff"),Color("102238"),l_sz,0.44)
			elif m_th == 1:
				fx.spectacle.spawn_dust_ring(land_pos,Color("ffd0dc"),Color("c83462"),Color("1a0a16"),l_sz,0.44)
			else:
				fx.spectacle.spawn_dust_ring(land_pos,Color("ffe0a8"),Color("766250"),Color("16121a"),l_sz,0.42)
			if heavy_land:
				fx.destruction.spawn_debris(land_pos,6,0.68)
				cam.shake = maxf(cam.shake,0.068)
		prev_hero_y = duel.hero.y
		if duel.action in ["air1","air2"] and duel.hero.y > 0.25 and duel.age <= 9:
			duel.vy = maxf(duel.vy,1.2)
		var dist_hb := duel.ground(duel.hero).distance_to(duel.boss)
		# Direction-D Root-Motion Lunge Forward on Sword Attacks (closes gap cleanly without clipping!)
		if duel.age == 2 and duel.action in ["light1","light2","light3","heavy","counter"] and dist_hb > 2.05 and dist_hb < 5.2:
			var step_m := minf(dist_hb - 1.78,0.86 if duel.action in ["heavy","light3","counter"] else 0.52)
			var l_dest := duel.ground(duel.hero) + duel.toward() * step_m
			if l_dest.length() <= duel.radius - 1.1:
				duel.hero = Vector3(l_dest.x,duel.hero.y,l_dest.z)
				fx.destruction.spawn_debris(duel.ground(duel.hero),3,0.42)
		# Direction-D Tactical Boss Charge vs Destructible Ancient Pillar -> Pillar Shatters & Stuns Boss!
		if duel.radius > 13.0 and duel.state in ["wind","recover"] and duel.move in ["rush","lance","fall","cleave","slam"]:
			var pb:Dictionary = fx.destruction.hit_pillar_near(duel.boss,2.45,-duel.toward(),true)
			if bool(pb.broken):
				sound.play("pillar_break")
				duel.bhp = maxi(1,duel.bhp - 35)
				duel.stagger = mini(100,duel.stagger + 30)
				duel.state = "recover"
				duel.left = 42
				duel.duration = 42
				duel.boss_flash = 5
				knight.apply_impact_recoil(-duel.toward(),1.15,0.09)
				if not cam.reduced: hitstop_t = maxf(hitstop_t,0.088)
				cam.shake = maxf(cam.shake,0.165)
				hud.trigger_impact_frame(0.065)
				hud.push_floater(Vector3(pb.pos) + Vector3.UP * 1.45,"SẬP TRỤ ĐÁ! BOSS CHOÁNG -35",hud.GOLD,true)
		# Trigger Interactive Shonen Sword Clash when Hero & Boss blades collide in active wind-up!
		if clash_cooldown <= 0.0 and clash_timer <= 0.0 and knight.visible and dist_hb <= 4.6 and duel.state == "wind" and duel.left <= 10 and duel.action in ["light1","light2","light3","heavy","counter"] and duel.age <= 5:
			start_sword_clash()
		# Agile Boss Counter-Sidestep: Boss evades laterally when spammed on recover!
		elif boss_evade_cd <= 0.0 and duel.state == "recover" and duel.combo >= 3 and duel.age == 2 and dist_hb < 3.6:
			var to_b := (duel.boss - duel.ground(duel.hero))
			to_b.y = 0.0
			var fwd_b := to_b.normalized() if to_b.length_squared() > 0.01 else Vector3.BACK
			var lat := Vector3(-fwd_b.z,0.0,fwd_b.x) * (1.0 if duel.ticks % 2 == 0 else -1.0)
			var dest := duel.boss + (lat * 1.65 + fwd_b * 0.95)
			if dest.length() > duel.radius - 1.5:
				dest = dest.normalized() * (duel.radius - 1.5)
			fx.spectacle.on_event({"id":"soru_warp","pos":duel.boss,"dir":lat},duel)
			duel.boss = dest
			sound.play("dash")
			boss_evade_cd = 3.2
		# Direction-D Phase II Aggressive Gap-Closer Dash when Hero retreats too far!
		elif boss_rush_cd <= 0.0 and duel.phase >= 2 and duel.state == "approach" and dist_hb > 11.5:
			var to_h := duel.ground(duel.hero) - duel.boss
			to_h.y = 0.0
			var r_dir := to_h.normalized() if to_h.length_squared() > 0.01 else Vector3.FORWARD
			var r_dest := duel.ground(duel.hero) - r_dir * 4.2
			if r_dest.length() > duel.radius - 1.5:
				r_dest = r_dest.normalized() * (duel.radius - 1.5)
			fx.spectacle.on_event({"id":"soru_warp","pos":duel.boss,"dir":r_dir},duel)
			duel.boss = r_dest
			sound.play("dash")
			hud.push_floater(duel.boss + Vector3.UP * 1.2,"ÁP SÁT PHA II!",hud.RED,false)
			boss_rush_cd = 4.5

func refresh(dt:float,snap:=false):
	var end := victory
	var dawn := smoothstep(0.12,0.92,end) if not duel.training else 0.0
	var boss_idx := Profile.BOSSES.find(duel.encounter.id)
	if mode=="title" and ((boss_idx>=0 and profile.cleared()>boss_idx) or (boss_idx<0 and (profile.best(duel.encounter.id,false)>0 or profile.best(duel.encounter.id,true)>0))):
		dawn = 1.0
	sound.advance(duel.phase,dt,duel.age if duel.action=="totality" else 0,end)
	var gate_boost := (1.0-absf(entrance.progress()*2.0-1.0)) if entrance.active else 0.0
	stage.animate(time,duel,dawn,gate_boost)
	if monstrosities and monstrosities.visible: monstrosities.pose(duel,time,end)
	elif empress and empress.visible: empress.pose(duel,time,end)
	elif dragon and dragon.visible: dragon.pose(duel,time,end)
	else: knight.pose(duel,time,null,end)
	var active_boss:Node3D = monstrosities if (monstrosities and monstrosities.visible) else (empress if (empress and empress.visible) else (dragon if (dragon and dragon.visible) else knight))
	entrance.advance(dt,active_boss,false)
	if entrance.just_touched_down and live_wide_default and mode == "play" and not fx.reduced:
		# Wave-7C: Physical touchdown crater, debris blast & screen jolt for all 15 bespoke Boss entrances!
		var cr_k := "ice" if duel.encounter.id in ["empress","kirin"] else ("void" if duel.encounter.id in ["eldritch","arachnid","behemoth"] else ("thunder" if duel.encounter.id in ["storm","construct"] else "fire"))
		fx.destruction.add_crater(duel.boss,3.4,cr_k,duel.radius)
		fx.destruction.spawn_debris(duel.boss,10,1.15)
		cam.shake = maxf(cam.shake,0.16)
		cam.fov_pulse(6.5)
		sound.play(entrance.sfx_for(duel.encounter.id))
		sound.duck_bgm(-6.0,0.75)
		hud.trigger_impact_frame(0.065,entrance.portal_light.light_color)
	if mode == "title" and inspect_mode:
		match inspect_pose:
			0: duel.action = "idle"; duel.outcome = ""; duel.age = 0
			1: duel.action = "light"; duel.combo = 1; duel.outcome = ""; duel.age = 8
			2: duel.action = "heavy"; duel.outcome = ""; duel.age = 12
			3: duel.action = "parry"; duel.outcome = ""; duel.age = 6
			4: duel.action = "idle"; duel.outcome = "won"; duel.age = 0
	if hero.star and hero.star.active_avatar:
		if ult_cam_t > 0.0:
			hero.star.active_avatar.ult_face_mode = ult_director.current_face_expression()
		elif mode == "title" and inspect_mode:
			var expr_modes := ["","smirk","intense","calm_close","shout"]
			hero.star.active_avatar.ult_face_mode = expr_modes[clampi(inspect_expr,0,4)]
		else:
			hero.star.active_avatar.ult_face_mode = ""
	hero.pose(duel,time,knight if knight.visible else null,end)
	hero.star.outline_enabled = character_outlines
	if knight.visible: knight.star.outline_enabled = character_outlines
	fx.sync_pose(duel,hero,knight)
	if ult_cam_t > 0.0 and ult_director.active and fx.streams:
		fx.streams.visible = false
	if mode == "title" and inspect_mode:
		cam.follow_inspect(hero.global_position,dt,inspect_yaw,inspect_pitch,inspect_dist,snap)
		# Studio 360 Pro: Optional Celestial Backdrop & 3-Point Rim Light + Weather Preview!
		if inspect_backdrop > 0:
			var b_heroes := [0,4,1,7,5]
			ult_director.start_ult(b_heroes[clampi(inspect_backdrop,1,4)],1.55)
			ult_director.update_stage(0.50,hero.global_position,Vector3.FORWARD,cam.global_position,time,live_wide_default and not cam.reduced)
		elif ult_director.active:
			ult_director.stop_ult()
		if inspect_light > 0 and ult_director.key_light and ult_director.rim_light:
			var light_cols := [Color.WHITE,Color("8cd4ff"),Color("ff445a"),Color("42f5ff"),Color("ffd66b"),Color("c96bff")]
			var lc:Color = light_cols[clampi(inspect_light,0,5)]
			var to_c := (cam.global_position - hero.global_position)
			to_c.y = 0.0
			var f_l := to_c.normalized() if to_c.length_squared() > 0.01 else Vector3.BACK
			ult_director.stage_root.visible = true
			if inspect_backdrop == 0:
				ult_director.backdrop_pivot.visible = false
				ult_director.ground_sigil.visible = false
				ult_director.ground_ring_outer.visible = false
				if ult_director.mirror_pool: ult_director.mirror_pool.visible = false
			else:
				ult_director.backdrop_pivot.visible = true
				ult_director.ground_sigil.visible = true
				ult_director.ground_ring_outer.visible = true
				if ult_director.mirror_pool: ult_director.mirror_pool.visible = true
			ult_director.key_light.global_position = hero.global_position + f_l * 2.2 + Vector3.UP * 1.9
			ult_director.key_light.light_color = Color.WHITE.lerp(lc,0.45)
			ult_director.key_light.light_energy = 1.15
			ult_director.rim_light.global_position = hero.global_position - f_l * 2.3 + Vector3.UP * 2.1
			ult_director.rim_light.light_color = lc
			ult_director.rim_light.light_energy = 2.10
		elif inspect_backdrop > 0:
			ult_director.backdrop_pivot.visible = true
			ult_director.ground_sigil.visible = true
			ult_director.ground_ring_outer.visible = true
		if inspect_weather and stage.weather:
			stage.weather.advance(dt,2,live_wide_default and not stage.is_low and not stage.is_reduced)
	elif mode=="play" and intro_timer>0.0 and entrance.active:
		cam.follow_entrance(duel,dt,entrance.focus_point(),entrance.progress(),entrance.style)
	elif mode=="play" and finisher_timer>0.0:
		cam.follow_finisher(duel,dt,finisher_mid,finisher_dir,1.0 - finisher_timer / finisher_max)
	elif mode=="play" and phase_cam_t>0.0:
		cam.follow_phase_shift(duel,dt,duel.boss,1.0 - phase_cam_t / phase_cam_max)
	elif mode=="play" and clash_timer>0.0:
		cam.follow_sword_clash(duel,dt,clash_mid,clash_dir,1.0 - clash_timer / clash_max,clash_power)
	elif mode=="play" and ult_cam_t>0.0:
		var u_ult := 1.0 - ult_cam_t / ult_cam_max
		cam.follow_ult_cutin(duel,dt,u_ult,duel.hero_id)
		ult_director.backdrop_pivot.visible = true
		ult_director.ground_sigil.visible = true
		ult_director.ground_ring_outer.visible = true
		if ult_director.mirror_pool: ult_director.mirror_pool.visible = true
		ult_director.update_stage(u_ult,duel.ground(duel.hero),duel.toward(),cam.global_position,time,live_wide_default and not cam.calm and not cam.reduced)
	elif mode=="ending" and duel.outcome=="won" and live_wide_default:
		if ult_director.active: ult_director.stop_ult()
		cam.follow_victory_finisher(duel,dt,duel.boss,victory)
	elif mode=="play" and parry_chain_cam_t>0.0:
		cam.follow_parry_chain_break(duel,dt,1.0 - parry_chain_cam_t / parry_chain_cam_max)
	elif mode=="play" and parry_cam_t>0.0:
		cam.follow_parry_zoom(duel,dt,1.0 - parry_cam_t / parry_cam_max)
	else:
		if ult_director.active: ult_director.stop_ult()
		cam.follow(duel,dt,mode=="title",snap)
	# Only ask for the depth overlay when the Knight is between camera and dash.
	var crossing := false
	if knight.visible and duel.action=="dash" and duel.outcome=="":
		var chest := duel.hero+Vector3.UP
		var foe := duel.boss+Vector3.UP
		var ray := chest.direction_to(cam.global_position)
		var depth := ray.dot(foe-chest)
		crossing = depth>0 and depth<chest.distance_to(cam.global_position) and foe.distance_to(chest+ray*depth)<1.8
	hero.star.show_dash(crossing)
	if duel.mirrors: stage.hall.animate(duel,cam.position,fx.reduced)
	var show_relics := knight.visible and duel.encounter.map_theme == 0
	for obj in stage.relics:
		if not show_relics:
			if obj.visible: obj.visible = false
			continue
		var pos:Vector3 = obj.global_position
		var chest := Geometry3D.get_closest_point_to_segment(pos,cam.position,duel.hero+Vector3.UP)
		var feet := Geometry3D.get_closest_point_to_segment(pos,cam.position,duel.hero)
		obj.visible = minf(pos.distance_to(chest),pos.distance_to(feet))>1.5
	fx.warn(duel)
	fx.update_fx(dt,duel.freeze>0)
	hud.advance_floaters(dt)
	hud.timer -= dt
	hud.queue_redraw()

func _physics_process(dt):
	if photo_capture_pending > 0:
		photo_capture_pending -= 1
		if photo_capture_pending == 0:
			_complete_photo_capture()
	if photo_notice_t > 0.0:
		photo_notice_t = maxf(0.0,photo_notice_t - dt)
	if battle_photo_mode:
		var orb_x := float(Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_LEFT))
		var orb_y := float(Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_DOWN))
		if absf(orb_x) > 0.01 or absf(orb_y) > 0.01:
			photo_yaw = wrapf(photo_yaw - orb_x * dt * 1.45,-PI,PI)
			photo_pitch = clampf(photo_pitch + orb_y * dt * 1.05,-0.32,1.18)
		var pan_f := float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S))
		var pan_r := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
		if absf(pan_f) > 0.01 or absf(pan_r) > 0.01:
			var fwd_p := -cam.global_transform.basis.z
			fwd_p.y = 0.0
			fwd_p = fwd_p.normalized() if fwd_p.length_squared() > 0.01 else Vector3.FORWARD
			var rgt_p := cam.global_transform.basis.x
			rgt_p.y = 0.0
			rgt_p = rgt_p.normalized() if rgt_p.length_squared() > 0.01 else Vector3.RIGHT
			photo_pan = (photo_pan + (fwd_p * pan_f + rgt_p * pan_r) * dt * 5.2).limit_length(14.0)
		var zm := float(Input.is_key_pressed(KEY_E)) - float(Input.is_key_pressed(KEY_Q))
		if absf(zm) > 0.01: photo_dist = clampf(photo_dist + zm * dt * 6.0,1.2,24.0)
		var fv := float(Input.is_key_pressed(KEY_X)) - float(Input.is_key_pressed(KEY_Z))
		if absf(fv) > 0.01: photo_fov = clampf(photo_fov + fv * dt * 26.0,22.0,78.0)
		var rl := float(Input.is_key_pressed(KEY_BRACKETRIGHT)) - float(Input.is_key_pressed(KEY_BRACKETLEFT))
		if absf(rl) > 0.01: photo_roll = clampf(photo_roll + rl * dt * 0.72,-0.45,0.45)
		var allow_p:bool = live_wide_default and not cam.calm and not cam.reduced and not bool(profile.fields.low)
		post_fx.set_dof_target(0.62 if photo_dof_on else 0.0)
		post_fx.advance(dt,allow_p)
		cam.follow_photo_mode(dt,_photo_focus_point(),photo_yaw,photo_pitch,photo_dist,photo_fov,photo_roll)
		hud.queue_redraw()
		return
	if swap_flash_t > 0.0:
		swap_flash_t = maxf(0.0,swap_flash_t - dt)
	var allow_post:bool = live_wide_default and not cam.calm and not cam.reduced and not bool(profile.fields.low)
	var want_dof := 0.78 if (mode == "title" and inspect_mode) else (0.48 if (mode == "play" and ult_cam_t > ult_cam_max * 0.58) else (0.42 if (mode == "ending" and duel.outcome == "won" and live_wide_default and victory > 0.36) else 0.0))
	post_fx.set_dof_target(want_dof)
	post_fx.set_matrix_target(1.0 if (mode == "play" and synergy.is_matrix_active()) else 0.0)
	post_fx.advance(dt,allow_post)
	step_afterimages(dt)
	if menu.visible or practice.visible or hud.skill_bar.open or studio.open or mode in ["pause","result"]: return
	# Duel.step consumes the final held tick even when it decrements freeze to zero.
	var held := duel.freeze>0
	if mode=="play":
		# Wave-15A lightweight footstep & wing-flap Foley tracker
		var h_moved := Vector2(duel.hero.x - last_hero_pos_foley.x,duel.hero.z - last_hero_pos_foley.z).length() / maxf(0.008,dt)
		last_hero_pos_foley = duel.hero
		if foley_step_t > 0.0: foley_step_t = maxf(0.0,foley_step_t - dt)
		if foley_wing_t > 0.0: foley_wing_t = maxf(0.0,foley_wing_t - dt)
		if duel.flight_ticks > 0 and duel.HeroSpec.can_fly(duel.hero_id):
			if foley_wing_t <= 0.0:
				sound.play("wing_flap")
				foley_wing_t = 0.58
		elif duel.hero.y <= 0.14 and h_moved > 2.2 and duel.action == "idle" and foley_step_t <= 0.0:
			var step_s := "step_snow" if duel.encounter.map_theme == 6 else ("step_water" if duel.encounter.map_theme in [2,5] else "step_stone")
			sound.play(step_s)
			foley_step_t = 0.34
		squad.advance(dt)
		style_rank.advance(dt)
		training_lab.advance(dt)
		var syn_evt:Dictionary = synergy.advance(dt,duel,time,live_wide_default and not fx.reduced)
		if int(syn_evt.wave) > 0 and duel.outcome == "":
			var w_dmg := int(round(38.0 * tower.damage_bonus_mult() * tower.swap_dmg_mult() * tower_meta.relic_burst_dmg_mult()))
			if squad.is_shredded(): w_dmg = int(round(float(w_dmg) * 1.25))
			duel.bhp = maxi(1,duel.bhp - w_dmg)
			training_lab.record_hit(w_dmg,"HỢP KÍCH 3 VRM")
			duel.stagger = mini(100,duel.stagger + 16 + tower.stagger_bonus())
			duel.boss_flash = 5
			var pid_w:int = clampi(int(syn_evt.partner_id),0,duel.HeroSpec.COUNT - 1)
			var w_col:Color = squad.element_color(String(syn_evt.elem))
			fx.spectacle.on_event({"id":"sword_clash","pos":duel.boss + Vector3.UP * 1.25,"dir":duel.toward()},duel)
			sound.play("sword_heavy")
			knight.apply_impact_recoil(duel.toward(),0.95,0.07)
			cam.shake = maxf(cam.shake,0.12)
			hud.push_floater(duel.boss + Vector3.UP * (0.75 + 0.35 * float(syn_evt.wave)),"HỢP KÍCH %s! -%d" % [duel.HeroSpec.NAMES[pid_w].to_upper(),w_dmg],w_col,true)
			_apply_boss_element(String(syn_evt.elem))
		if live_wide_default and synergy.should_slow_boss_tick() and duel.state in ["wind","recover","approach"] and duel.left > 1:
			duel.left += 1
		elif live_wide_default and not duel.training and tower_meta.mod_hyper and duel.state in ["approach","recover"] and duel.left > 2:
			hyper_tick_ctr += 1
			if hyper_tick_ctr % 4 == 0:
				duel.left -= 1
		if clash_cooldown > 0.0: clash_cooldown = maxf(0.0,clash_cooldown - dt)
		if boss_evade_cd > 0.0: boss_evade_cd = maxf(0.0,boss_evade_cd - dt)
		if boss_rush_cd > 0.0: boss_rush_cd = maxf(0.0,boss_rush_cd - dt)
		if dialogue_cd > 0.0: dialogue_cd = maxf(0.0,dialogue_cd - dt)
		if parry_chain_cam_t > 0.0: parry_chain_cam_t = maxf(0.0,parry_chain_cam_t - dt)
		if parry_cam_t > 0.0: parry_cam_t = maxf(0.0,parry_cam_t - dt)
		if ult_cam_t > 0.0:
			ult_cam_t = maxf(0.0,ult_cam_t - dt)
			if ult_cam_t <= 0.0:
				ult_director.stop_ult()
		if phase_cam_t > 0.0: phase_cam_t = maxf(0.0,phase_cam_t - dt)
		if hitstop_t > 0.0:
			hitstop_t = maxf(0.0,hitstop_t - dt)
			refresh(dt * 0.12)
			return
		if intro_timer>0.0:
			intro_timer = maxf(0.0,intro_timer-dt)
			if intro_timer<=0.0:
				entrance.clear()
				cam.follow(duel,0.0,false,true)
		elif finisher_timer > 0.0:
			step_finisher(dt)
		elif clash_timer > 0.0:
			step_sword_clash(dt)
		else:
			drive()
			# Wave-16D: Exact Perfect-Parry Glint Spark on boss chest/weapon as the parry window opens!
			if live_wide_default and duel.outcome == "" and duel.state == "wind":
				var p_win := 13 if duel.assist else 9
				var can_p:bool = duel.moves.has(duel.move) and duel.moves[duel.move].kind != "circle"
				if can_p and duel.left == p_win and parry_glint_tick != duel.ticks:
					parry_glint_tick = duel.ticks
					if not fx.reduced and fx.spectacle:
						var g_h := 2.45 if duel.encounter.id in ["sky_wyvern","eldritch","dragon","storm"] else 1.55
						var g_pos := duel.boss + Vector3.UP * g_h + duel.face * 0.45
						fx.spectacle.spawn_flash(g_pos,Color("ffd84a"),4.2,0.24)
					sound.play("slash_draw","",0.0,-5.5)
	if mode=="ending":
		finish_delay -= dt
		if finish_delay<=0: change("result")
	if not held or mode=="ending": time += dt
	refresh(dt)
