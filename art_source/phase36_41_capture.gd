extends SceneTree

# Pha 36..41 Visual Capture Sheet (6-panel 2608x2224 PNG):
# 1. Compact AAA Lobby Showcase (Graceful Anime Heroine + Cel-Anime Flying Wyvern)
# 2. Heroine Close-Up + Catmull-Rom Extended Slash Ribbon & 2H Weapon Grip
# 3. Skill Spectacle A: 23 · Cửu Thiên Thần Lôi + 22 · Nhật Thực Bạo Phá + Compact In-Game HUD
# 4. Skill Spectacle B: 21 · Thủy Long Toàn vs Cel-Anime Hắc Nhện Vực Thẳm
# 5. Skill Spectacle C: 24 · Ảnh Nguyệt Liên Trảm + 19 · Hố Đen vs Cel-Anime Hư Không Đa Nhãn Quái
# 6. Compact 24-Skill Picker Overlay ([N]) over Frostmoon Ultimate Domain

const Duel = preload("res://game/core/duel.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")

func _initialize():
	call_deferred("run")

func snap(arena,path:String,keep_mode:="play"):
	arena.focused = true
	if arena.mode!=keep_mode:
		arena.mode = keep_mode
	arena.hud.queue_redraw()
	for i in 4:
		await RenderingServer.frame_post_draw
		if arena.mode!=keep_mode:
			arena.mode = keep_mode
			arena.hud.queue_redraw()
	var img := root.get_texture().get_image()
	img.save_png(path)

func run():
	var out_dir := ProjectSettings.globalize_path("res://_temp/p36_41_cap")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = out_dir+"/cap.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.profile.fields.sound = false
	arena.profile.fields.reduced = false
	arena.profile.fields.low = false
	arena.profile.fields.calm = false
	arena.settings()
	for i in 8: await RenderingServer.frame_post_draw

	# Panel 1: New Compact AAA Lobby (Băng Nguyệt + Cel-Anime Sky Wyvern 14m!)
	arena.profile.hero_id = 4
	arena.profile.weapon_choice = 0
	arena.profile.arena_scale_idx = 2
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.time = 1.65
	arena.refresh(1.0/60.0,true)
	await snap(arena,out_dir+"/p1.png","title")

	# Panel 2: Heroine Front-3/4 Close-Up + Greatsword 2H Grip & Extended Catmull-Rom Slash Ribbon!
	arena.profile.hero_id = 4
	arena.profile.weapon_choice = 2 # Greatsword 2H Grip!
	arena.select_encounter(Duel.DUELIST)
	arena.launch(true,4010)
	arena.show_intro = false
	var d = arena.duel
	d.hero = Vector3(0,0,2.2)
	d.boss = Vector3(0,0,-2.0)
	d.facing = d.toward()
	d.begin("recover",90)
	d.step(Vector3.ZERO,"light1")
	for i in 10:
		d.step()
		arena.time += 1.0/60.0
		for e in d.events: arena.fx.burst(e,d)
		arena.fx.update_fx(1.0/60.0,false)
		arena.refresh(1.0/60.0,false)
	arena.cam.position = d.hero+Vector3(2.25,1.48,-2.15)
	arena.cam.look_at(d.hero+Vector3(0.0,1.12,-0.15),Vector3.UP)
	arena.cam.fov = 46.0
	await snap(arena,out_dir+"/p2.png","play")

	# Panel 3: Skill Spectacle A — 23 · Cửu Thiên Thần Lôi + 22 · Nhật Thực Bạo Phá vs Sky Wyvern!
	arena.profile.hero_id = 6 # Thiên Dực
	arena.profile.weapon_choice = 0
	arena.profile.deck = [21,22,23,24]
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.launch(true,4020)
	arena.show_intro = false
	d = arena.duel
	d.tech.equip([21,22,23,24])
	d.hero = Vector3(0,0,5.2)
	d.boss = Vector3(0,0,-1.5)
	d.facing = d.toward()
	d.combo_hits = 24
	d.combo_timer = 240
	d.begin("recover",120)
	d.step(Vector3.ZERO,"tech3") # Cửu Thiên Thần Lôi
	for i in 14:
		d.step()
		arena.time += 1.0/60.0
		for e in d.events: arena.fx.burst(e,d)
		arena.fx.update_fx(1.0/60.0,false)
		arena.refresh(1.0/60.0,false)
	# Also trigger Solar Nova shock right beside it to showcase overlapping elemental magic circles & beams!
	d.tech.nova_pos = d.boss+Vector3(1.8,0,0.4)
	d.tech.nova_max = 40
	d.tech.nova_ticks = 28
	arena.fx.spectacle.on_event({"id":"tech_nova","pos":d.tech.nova_pos},d)
	arena.hud.push_floater(d.boss+Vector3.UP*1.2,"3790!",arena.hud.GOLD,true)
	arena.hud.trigger_dialogue("THIÊN DỰC","CỬU THIÊN THẦN LÔI",BattleLines.TECH_LINES[23],false,2.2)
	arena.refresh(1.0/60.0,false)
	await snap(arena,out_dir+"/p3.png","play")

	# Panel 4: Skill Spectacle B — 21 · Thủy Long Toàn vs Cel-Anime Hắc Nhện Vực Thẳm!
	arena.profile.hero_id = 4 # Băng Nguyệt
	arena.profile.weapon_choice = 0
	arena.profile.deck = [21,13,23,24]
	arena.select_encounter(Duel.ARACHNID)
	arena.launch(true,4030)
	arena.show_intro = false
	d = arena.duel
	d.tech.equip([21,13,23,24])
	d.hero = Vector3(0,0,4.8)
	d.boss = Vector3(0,0,-1.6)
	d.facing = d.toward()
	d.combo_hits = 16
	d.combo_timer = 240
	d.begin("recover",120)
	d.step(Vector3.ZERO,"tech1") # Thủy Long Toàn
	for i in 14:
		d.step()
		arena.time += 1.0/60.0
		for e in d.events: arena.fx.burst(e,d)
		arena.fx.update_fx(1.0/60.0,false)
		arena.refresh(1.0/60.0,false)
	arena.hud.push_floater(d.boss+Vector3.UP*0.8,"2950!",arena.hud.CYAN,true)
	arena.hud.trigger_dialogue("HẮC NHỆN VỰC THẲM","BÁT TRẢO CUỒNG ĐỘC",BattleLines.BOSS_INTRO_LINES["arachnid"][1],true,2.2)
	arena.refresh(1.0/60.0,false)
	await snap(arena,out_dir+"/p4.png","play")

	# Panel 5: Skill Spectacle C — 24 · Ảnh Nguyệt Liên Trảm vs Cel-Anime Hư Không Đa Nhãn Quái!
	arena.profile.hero_id = 3 # Ảnh Sát
	arena.profile.weapon_choice = 1 # Dual Blades
	arena.profile.deck = [21,22,23,24]
	arena.select_encounter(Duel.ELDRITCH)
	arena.launch(true,4040)
	arena.show_intro = false
	d = arena.duel
	d.tech.equip([21,22,23,24])
	d.hero = Vector3(0,0,4.8)
	d.boss = Vector3(0,0,-1.5)
	d.facing = d.toward()
	d.combo_hits = 28
	d.combo_timer = 240
	d.begin("recover",120)
	d.step(Vector3.ZERO,"tech4") # Ảnh Nguyệt Liên Trảm
	for i in 14:
		d.step()
		arena.time += 1.0/60.0
		for e in d.events: arena.fx.burst(e,d)
		arena.fx.update_fx(1.0/60.0,false)
		arena.refresh(1.0/60.0,false)
	arena.hud.push_floater(d.boss+Vector3.UP*1.5,"4120!",arena.hud.GOLD,true)
	arena.hud.trigger_dialogue("ẢNH SÁT","ẢNH NGUYỆT LIÊN TRẢM",BattleLines.TECH_LINES[24],false,2.2)
	arena.refresh(1.0/60.0,false)
	await snap(arena,out_dir+"/p5.png","play")

	# Panel 6: Compact 24-Skill Picker Overlay ([N]) over Frostmoon Q Ultimate Domain!
	arena.profile.hero_id = 4
	arena.profile.weapon_choice = 0
	arena.select_encounter(Duel.SKY_WYVERN)
	arena.launch(true,4050)
	arena.show_intro = false
	d = arena.duel
	d.hero = Vector3(0,0,4.2)
	d.boss = Vector3(0,0,-1.2)
	d.facing = d.toward()
	d.energy = 100
	d.begin("recover",120)
	d.step(Vector3.ZERO,"totality")
	for i in 19:
		d.step()
		arena.time += 1.0/60.0
		for e in d.events: arena.fx.burst(e,d)
		arena.fx.update_fx(1.0/60.0,false)
		arena.refresh(1.0/60.0,false)
	arena.hud.skill_bar.open = true
	arena.hud.skill_bar.skill_cursor = 22
	arena.refresh(1.0/60.0,false)
	await snap(arena,out_dir+"/p6.png","play")

	# Stitch 3x2 contact sheet (2608x2224)
	var sheet := Image.create(2608,2224,false,Image.FORMAT_RGB8)
	sheet.fill(Color("0a0e18"))
	var files := ["p1.png","p2.png","p3.png","p4.png","p5.png","p6.png"]
	for idx in 6:
		var im := Image.load_from_file(out_dir+"/"+files[idx])
		var cx := (idx%2)*1296+16
		var cy := (idx/2)*736+16
		sheet.blit_rect(im,Rect2i(0,0,im.get_width(),im.get_height()),Vector2i(cx,cy))
	var out_png := ProjectSettings.globalize_path("res://art_source/Phase36_41_Ultimate_Anime_VFX_UI.png")
	sheet.save_png(out_png)
	print("STITCHED_P41 OK ",sheet.get_width(),"x",sheet.get_height())
	arena.sound.silence()
	arena.free()
	await process_frame
	quit(0)
