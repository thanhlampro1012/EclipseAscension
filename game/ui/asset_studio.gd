extends RefCounted

# Interactive Lobby Overlay: 3D Anime Asset Studio (Direction-1 VRM / GLB / Mixamo / Real Audio).
# Lets the player inspect, configure, open custom_assets/, and hot-reload external assets live.

const AnimeAssets = preload("res://game/art/anime_assets.gd")

const PANEL := Rect2(140,64,1000,592)
const BTN_OPEN := Rect2(174,174,230,36)
const BTN_RELOAD := Rect2(416,174,210,36)
const BTN_CLOSE := Rect2(1018,80,96,30)

const BTN_PRESET := Rect2(174,244,452,32)
const BTN_OUTLINE := Rect2(174,284,452,32)
const BTN_SPRING := Rect2(174,324,452,32)
const BTN_CLEAN := Rect2(174,364,452,32)
const BTN_DEMO := Rect2(174,404,452,32)

const OUTLINE_STEPS := [0.0,0.7,1.0,1.4]

var open := false
var status_msg := ""

func toggle(arena):
	open = not open
	if open:
		arena.assets.scan(true,false)
		status_msg = "Đã quét thư mục custom_assets/ — sẵn sàng nạp .vrm / .glb / .wav!"
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif arena.mode == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func handle_input(arena,event) -> bool:
	if not open: return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE,KEY_U]:
			toggle(arena)
			arena.hud.queue_redraw()
			return true
		if event.keycode == KEY_F11:
			_do_reload(arena)
			return true
		if event.keycode == KEY_1:
			_cycle_preset(arena)
			return true
		if event.keycode == KEY_2:
			_cycle_outline(arena)
			return true
		if event.keycode == KEY_3:
			arena.assets.spring_physics = not arena.assets.spring_physics
			status_msg = "Vật lý tóc & váy SpringBone: " + ("BẬT" if arena.assets.spring_physics else "TẮT")
			arena.refresh(0,true)
			return true
		if event.keycode == KEY_4:
			arena.assets.clean_robot_gear = not arena.assets.clean_robot_gear
			arena.hero.star.applied_hero = -1
			status_msg = "Gỡ phụ kiện ghép khối kiểu robot: " + ("BẬT" if arena.assets.clean_robot_gear else "TẮT")
			arena.refresh(0,true)
			return true
		if event.keycode == KEY_5:
			_toggle_demo(arena)
			return true
		return true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pt:Vector2 = event.position
		if BTN_CLOSE.has_point(pt) or not PANEL.has_point(pt):
			toggle(arena)
			arena.hud.queue_redraw()
			return true
		if BTN_OPEN.has_point(pt):
			var root := AnimeAssets.ensure_folders(true)
			OS.shell_open(root)
			status_msg = "Đã mở thư mục: " + root
			arena.hud.queue_redraw()
			return true
		if BTN_RELOAD.has_point(pt):
			_do_reload(arena)
			return true
		if BTN_PRESET.has_point(pt):
			_cycle_preset(arena)
			return true
		if BTN_OUTLINE.has_point(pt):
			_cycle_outline(arena)
			return true
		if BTN_SPRING.has_point(pt):
			arena.assets.spring_physics = not arena.assets.spring_physics
			status_msg = "Vật lý tóc & váy SpringBone: " + ("BẬT" if arena.assets.spring_physics else "TẮT")
			arena.refresh(0,true)
			return true
		if BTN_CLEAN.has_point(pt):
			arena.assets.clean_robot_gear = not arena.assets.clean_robot_gear
			arena.hero.star.applied_hero = -1
			status_msg = "Gỡ phụ kiện robot trên model cũ: " + ("BẬT" if arena.assets.clean_robot_gear else "TẮT")
			arena.refresh(0,true)
			return true
		if BTN_DEMO.has_point(pt):
			_toggle_demo(arena)
			return true
		return true
	return false

func _do_reload(arena):
	var counts:Dictionary = arena.reload_custom_assets()
	status_msg = "Đã nạp lại: %d Hero VRM/GLB · %d Boss · %d Anim · %d Âm thanh thật!" % [
		int(counts.heroes),int(counts.bosses),int(counts.animations),int(counts.audio)]

func _cycle_preset(arena):
	arena.assets.shader_preset = (arena.assets.shader_preset + 1) % AnimeAssets.PRESET_NAMES.size()
	status_msg = "Đã đổi Shader Anime: " + AnimeAssets.PRESET_NAMES[arena.assets.shader_preset]
	arena.refresh(0,true)

func _cycle_outline(arena):
	var idx := OUTLINE_STEPS.find(arena.assets.outline_width)
	arena.assets.outline_width = OUTLINE_STEPS[(idx + 1) % OUTLINE_STEPS.size()]
	status_msg = "Độ dày viền nét Anime: %.1f×" % arena.assets.outline_width
	arena.refresh(0,true)

func _toggle_demo(arena):
	arena.assets.use_demo_humanoid = not arena.assets.use_demo_humanoid
	arena.assets.revision += 1
	status_msg = "Khung xương Humanoid mượt Demo (GLB): " + ("ĐANG DÙNG" if arena.assets.use_demo_humanoid else "TẮT")
	arena.refresh(0,true)

func draw(hud,arena):
	if not open: return
	var reg = arena.assets
	hud.draw_rect(Rect2(0,0,1280,720),Color(0.015,0.022,0.048,0.82))
	hud.glass_plate(PANEL,hud.CYAN,12.0,0.95)
	hud.label(174,104,"KHO MODEL 3D ANIME (VRM / GLB) · ANIMATION MIXAMO · ÂM THANH THẬT",18,hud.CYAN)
	hud.label(174,126,"Thư mục nạp trực tiếp (không cần mở Godot): " + String(reg.catalog.get("root","custom_assets/")),11,hud.GOLD)
	hud.draw_line(Vector2(174,142),Vector2(1106,142),Color(hud.GOLD,0.35),1.2)

	# Close button
	hud.draw_rect(BTN_CLOSE,Color(0.28,0.09,0.14,0.86))
	hud.draw_rect(BTN_CLOSE,hud.RED,false,1.2)
	hud.label(BTN_CLOSE.position.x + 48,BTN_CLOSE.position.y + 20,"Đóng [U]",12,hud.WHITE,true)

	# Top action buttons
	hud.glass_plate(BTN_OPEN,hud.GOLD,6.0,0.82)
	hud.label(BTN_OPEN.position.x + 115,BTN_OPEN.position.y + 23,"Mở thư mục custom_assets",12,hud.GOLD,true)
	hud.glass_plate(BTN_RELOAD,hud.CYAN,6.0,0.82)
	hud.label(BTN_RELOAD.position.x + 105,BTN_RELOAD.position.y + 23,"Tải lại ngay [F11]",12,hud.CYAN,true)

	# Left column: Live Anime Render & Rig Controls
	hud.label(174,232,"CẤU HÌNH ĐỒ HỌA 3D ANIME & KHUNG XƯƠNG",12,hud.GOLD)
	var rows := [
		[BTN_PRESET,"[1] Shader Anime: " + AnimeAssets.PRESET_NAMES[reg.shader_preset],hud.CYAN],
		[BTN_OUTLINE,"[2] Viền nét mực Anime (Tinted Ink): %.1f×" % reg.outline_width,hud.WHITE],
		[BTN_SPRING,"[3] Vật lý tóc & váy SpringBone (Verlet): " + ("BẬT" if reg.spring_physics else "TẮT"),hud.CYAN if reg.spring_physics else hud.RED],
		[BTN_CLEAN,"[4] Ẩn phụ kiện ghép khối robot (bản cũ): " + ("BẬT" if reg.clean_robot_gear else "TẮT"),hud.CYAN if reg.clean_robot_gear else hud.WHITE],
		[BTN_DEMO,"[5] Khung xương Anime mượt A-Pose + 14 Anim GLB: " + ("ĐANG BẬT" if reg.use_demo_humanoid else "TẮT (Model cũ)"),hud.GOLD if reg.use_demo_humanoid else Color("a8b8d4")]
	]
	for r in rows:
		var rect:Rect2 = r[0]
		var col:Color = r[2]
		hud.draw_rect(rect,Color(0.07,0.12,0.24,0.82))
		hud.draw_rect(rect,Color(col.r,col.g,col.b,0.55),false,1.1)
		hud.label(rect.position.x + 12,rect.position.y + 21,String(r[1]),12,col)
		hud.label(rect.end.x - 16,rect.position.y + 21,"›",14,hud.GOLD,true)

	# Right column: Live Discovered Asset Telemetry
	var rx := 654.0
	hud.draw_rect(Rect2(rx,174,452,262),Color(0.05,0.08,0.16,0.84))
	hud.draw_rect(Rect2(rx,174,452,262),Color(hud.GOLD,0.42),false,1.0)
	hud.label(rx + 14,198,"TRẠNG THÁI ASSET ĐANG NẠP TRỰC TIẾP",12,hud.GOLD)

	var counts:Dictionary = reg.summary_counts()
	var av = arena.hero.star.active_avatar if (arena.hero and arena.hero.star) else null
	var rig_txt := "Đang dùng model dựng sẵn (thả file .vrm vào heroes/ để thay)"
	var rig_col := Color("b8c6e0")
	if av != null:
		rig_txt = "ĐANG CHẠY AVATAR 3D THẬT: %s" % av.source_path.get_file()
		rig_col = hud.CYAN
	hud.label(rx + 14,224,rig_txt,11,rig_col)
	if av != null:
		hud.label(rx + 14,244,"• Khớp Humanoid nhận diện: %d/20  ·  Xương tóc/váy SpringBone: %d" % [av.bones.size(),av.spring_chains.size()],11,hud.WHITE)
		hud.label(rx + 14,264,"• Animation xương thực (Mixamo/GLB): %d clip  ·  Trạng thái: %s" % [av.loaded_anim_count,av.active_state],11,hud.GOLD)
	else:
		hud.label(rx + 14,244,"• Gợi ý: Bấm [5] bên trái để xem thử khung xương Humanoid mượt ngay!",11,Color("98b2d6"))
		hud.label(rx + 14,264,"• Hoặc thả file .vrm từ VRoid Studio vào custom_assets/heroes/.",11,Color("98b2d6"))

	hud.draw_line(Vector2(rx + 14,280),Vector2(rx + 438,280),Color(hud.GOLD,0.22),1.0)
	hud.label(rx + 14,300,"• Nhân vật Anime (heroes/*.vrm, *.glb): %d tệp" % int(counts.heroes),12,hud.CYAN if int(counts.heroes) > 0 else hud.WHITE)
	hud.label(rx + 14,322,"• Boss 3D ngoài (bosses/*.glb, *.vrm): %d tệp" % int(counts.bosses),12,hud.CYAN if int(counts.bosses) > 0 else hud.WHITE)
	hud.label(rx + 14,344,"• Bản đồ Đấu trường 3D (maps/*.glb): %d tệp" % int(counts.get("maps",0)),12,hud.CYAN if int(counts.get("maps",0)) > 0 else hud.WHITE)
	hud.label(rx + 14,366,"• Animation xương (animations/*.glb): %d tệp" % int(counts.animations),12,hud.CYAN if int(counts.animations) > 0 else hud.WHITE)
	hud.label(rx + 14,388,"• Âm thanh thật (audio/*.wav, *.ogg, *.mp3): %d tệp" % int(counts.audio),12,hud.CYAN if int(counts.audio) > 0 else hud.WHITE)
	var a_loaded:Array = arena.sound.custom_audio_loaded if arena.sound else []
	var a_sample := ", ".join(a_loaded.slice(0,4)) if not a_loaded.is_empty() else "chưa có (đang dùng bộ tổng hợp 44.1 kHz)"
	hud.label(rx + 14,412,"Âm đang ghi đè: " + a_sample,10,Color("a8c0dd"))

	# Bottom 3-step quick guide
	hud.draw_rect(Rect2(174,454,932,140),Color(0.05,0.09,0.18,0.86))
	hud.draw_rect(Rect2(174,454,932,140),Color(hud.CYAN,0.32),false,1.0)
	hud.label(190,478,"HƯỚNG DẪN 3 BƯỚC ĐỂ HẾT HẲN CHẤT ROBOT (MIỄN PHÍ 100%, KHÔNG CẦN CODE)",12,hud.CYAN)
	hud.label(190,502,"1. Nhân vật 3D Anime chuẩn: Tải VRoid Studio (free) -> Xuất file .vrm -> thả vào custom_assets/heroes/ (tên bất kỳ hoặc hero_0.vrm).",11,hud.WHITE)
	hud.label(190,524,"2. Chuyển động mượt như người thật: Tải animation kiếm từ Mixamo (.fbx) -> chạy python tools/prepare_anime_assets.py -> thả .glb vào animations/.",11,hud.WHITE)
	hud.label(190,546,"3. Âm thanh thật: Thả slash.wav, parry.wav, elem_fire.wav, bgm_knight.ogg vào custom_assets/audio/ -> nhấn [F11] là game tự đổi ngay!",11,hud.WHITE)
	hud.label(190,574,"Chi tiết đầy đủ xem file HUONG_DAN_NHAP_ANIME_3D.md trong thư mục dự án.",11,hud.GOLD)

	if status_msg != "":
		hud.label(640,628,status_msg,13,hud.CYAN,true)
