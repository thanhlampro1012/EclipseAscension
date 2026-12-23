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
		status_msg = ""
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
			status_msg = "Tóc và váy bay: " + ("bật" if arena.assets.spring_physics else "tắt")
			arena.refresh(0,true)
			return true
		if event.keycode == KEY_4:
			arena.assets.clean_robot_gear = not arena.assets.clean_robot_gear
			arena.hero.star.applied_hero = -1
			status_msg = "Giấu phụ kiện thừa: " + ("bật" if arena.assets.clean_robot_gear else "tắt")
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
			status_msg = "Tóc và váy bay: " + ("bật" if arena.assets.spring_physics else "tắt")
			arena.refresh(0,true)
			return true
		if BTN_CLEAN.has_point(pt):
			arena.assets.clean_robot_gear = not arena.assets.clean_robot_gear
			arena.hero.star.applied_hero = -1
			status_msg = "Giấu phụ kiện thừa: " + ("bật" if arena.assets.clean_robot_gear else "tắt")
			arena.refresh(0,true)
			return true
		if BTN_DEMO.has_point(pt):
			_toggle_demo(arena)
			return true
		return true
	return false

func _do_reload(arena):
	var counts:Dictionary = arena.reload_custom_assets()
	status_msg = "Đã nạp lại %d nhân vật, %d đối thủ, %d chuyển động, %d âm thanh." % [
		int(counts.heroes),int(counts.bosses),int(counts.animations),int(counts.audio)]

func _cycle_preset(arena):
	arena.assets.shader_preset = (arena.assets.shader_preset + 1) % AnimeAssets.PRESET_NAMES.size()
	status_msg = "Nét vẽ: " + AnimeAssets.PRESET_NAMES[arena.assets.shader_preset]
	arena.refresh(0,true)

func _cycle_outline(arena):
	var idx := OUTLINE_STEPS.find(arena.assets.outline_width)
	arena.assets.outline_width = OUTLINE_STEPS[(idx + 1) % OUTLINE_STEPS.size()]
	status_msg = "Viền mực: %.1f" % arena.assets.outline_width
	arena.refresh(0,true)

func _toggle_demo(arena):
	arena.assets.use_demo_humanoid = not arena.assets.use_demo_humanoid
	arena.assets.revision += 1
	status_msg = "Khung xương mẫu: " + ("bật" if arena.assets.use_demo_humanoid else "tắt")
	arena.refresh(0,true)

func draw(hud,arena):
	if not open: return
	var reg = arena.assets
	hud.veil(0.92)
	hud.ink(Vector2(174,104),"Mô hình của bạn",46,hud.WHITE,0,hud.gothic)
	var hc:float = hud.ui_hover("as_close",BTN_CLOSE)
	hud.ink(Vector2(BTN_CLOSE.end.x,BTN_CLOSE.position.y+22),"Esc  Đóng",19,hud.WHITE.lerp(hud.GOLD,hc),2)
	hud.ink(Vector2(174,140),"Thả tệp vào custom_assets rồi bấm nạp lại, game đổi ngay.",19,hud.DIM,0,hud.soft)
	hud.plain_button("as_open",BTN_OPEN,"Mở thư mục")
	hud.plain_button("as_load",BTN_RELOAD,"Nạp lại","F11")
	var rows := [
		[BTN_PRESET,"Nét vẽ",AnimeAssets.PRESET_NAMES[reg.shader_preset]],
		[BTN_OUTLINE,"Viền mực",("%.1f"%reg.outline_width).replace(".",",")],
		[BTN_SPRING,"Tóc và váy bay",hud.onoff(reg.spring_physics)],
		[BTN_CLEAN,"Giấu phụ kiện thừa",hud.onoff(reg.clean_robot_gear)],
		[BTN_DEMO,"Dùng khung xương mẫu",hud.onoff(reg.use_demo_humanoid)]
	]
	for i in rows.size():
		var r:Rect2 = rows[i][0]
		var h:float = hud.slab("as_%d"%i,r)
		hud.ink(r.position+Vector2(14,22),"%d  %s"%[i+1,rows[i][1]],18,hud.WHITE.lerp(hud.GOLD,h))
		hud.ink(Vector2(r.end.x-14,r.position.y+22),rows[i][2],18,hud.GOLD,2)
	var counts:Dictionary = reg.summary_counts()
	var x := 680.0
	hud.ink(Vector2(x,196),"Đang có",26,hud.WHITE,0,hud.gothic)
	var have := [["heroes","nhân vật","heroes, đuôi .vrm hoặc .glb"],["bosses","đối thủ","bosses, đuôi .glb hoặc .vrm"],["maps","sân đấu","maps, đuôi .glb"],
		["animations","chuyển động","animations, đuôi .glb"],["audio","âm thanh","audio, đuôi .wav .ogg .mp3"]]
	for i in have.size():
		var y := 232.0+i*34.0
		hud.ink(Vector2(x+34,y),str(int(counts.get(have[i][0],0))),22,hud.GOLD,2,hud.gothic)
		hud.ink(Vector2(x+48,y),have[i][1],19,hud.WHITE)
		hud.ink(Vector2(x+180,y),"thư mục "+have[i][2],16,hud.DIM)
	var av = arena.hero.star.active_avatar if (arena.hero and arena.hero.star) else null
	if av!=null: hud.ink(Vector2(x,414),"Đang dùng "+av.source_path.get_file(),17,hud.CYAN)
	hud.ink(Vector2(174,492),"Muốn tự làm một nhân vật?",26,hud.WHITE,0,hud.gothic)
	hud.ink(Vector2(174,524),"1.  Vẽ trong VRoid Studio (miễn phí), xuất ra .vrm, thả vào heroes.",18,hud.WHITE)
	hud.ink(Vector2(174,550),"2.  Muốn dáng đánh khác thì lấy ở Mixamo, chạy tools/prepare_anime_assets.py rồi thả vào animations.",18,hud.WHITE)
	hud.ink(Vector2(174,576),"3.  Tiếng riêng thì đặt tên slash.wav, parry.wav, bgm_knight.ogg rồi thả vào audio.",18,hud.WHITE)
	hud.ink(Vector2(174,602),"Hướng dẫn dài hơn nằm trong HUONG_DAN_NHAP_ANIME_3D.md.",16,hud.DIM)
	if status_msg!="": hud.ink(Vector2(640,644),status_msg,18,hud.GOLD,1)
