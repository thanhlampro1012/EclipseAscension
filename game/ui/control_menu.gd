extends RefCounted

const Bindings = preload("res://game/input/bindings.gd")
const LABELS = ["Chém","Đánh mạnh","Nhảy","Né","Phản / giữ đỡ","Trả ấn","Tận nhật","Đổi khóa",
	"Tiến","Sang trái","Lùi","Sang phải","Cần trái · Di chuyển","Cần phải · Nhìn","Khôi phục mặc định"]
const FIRST_ZONE = 12
const RESET = 14
const TOP = 121
const ROW = 33
const ZONE_CENTER = 970
const ROWS = Rect2(180,TOP,920,ROW*(RESET+1))
const AUDIO_TAB := Rect2(405,43,214,48)
const SETTINGS_TAB := Rect2(628,43,214,48)
const SETTING_ROWS := Rect2(200,126,880,440)
const SETTING_KEYS := [KEY_G,KEY_F1,KEY_F2,KEY_F3,KEY_F4]
const SETTING_NAMES := ["Trợ lực","Giảm hiệu ứng","Rung màn hình","Âm thanh","Cấu hình thấp"]
const SETTING_HELP := [
	"Giảm sát thương nhận, kéo dài thời gian báo đòn và phản. Tách kỷ lục.",
	"Bỏ rung, góc máy chiêu đặc biệt và hiệu ứng phụ.",
	"Rung khi va chạm và lia máy khi dùng chiêu đặc biệt.",
	"Bật hoặc tắt toàn bộ âm thanh. Các mức riêng vẫn được giữ.",
	"Giảm độ phân giải 3D, bóng và hiệu ứng phụ. Giữ dấu báo đòn."
]
const AUDIO_LABELS := ["Nhạc nền","Giao chiến","Môi trường","Giao diện"]
const AUDIO_ROWS := Rect2(200,172,880,336)
const SLIDER := Rect2(442,0,496,8)
const PAD_KEYS = {JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
	JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
	JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_BACK:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE}
var visible := false
var row := 0
var capturing := false
var message := ""
var save_error := false
enum Page { CONTROLS, AUDIO, SETTINGS }
var page := Page.CONTROLS
var audio_page:bool:
	get: return page==Page.AUDIO
var audio_row := 0
var setting_row := 0

func open():
	visible = true
	row = 0
	page = Page.CONTROLS
	audio_row = 0
	setting_row = 0
	cancel()

func cancel():
	capturing = false
	message = ""

func apply_change(bindings,notice:String):
	capturing = false
	message = notice
	save_error = not bindings.store()

func capture(bindings,event,back:bool,confirm:bool):
	if back:
		cancel()
		return
	if row==RESET:
		if confirm:
			bindings.reset()
			apply_change(bindings,"Đã khôi phục các nút và hai vùng chết.")
		return
	var device := Bindings.KEYBOARD
	var code:int
	if event is InputEventKey: code = event.keycode
	elif event is InputEventJoypadButton:
		device = Bindings.PAD
		code = event.button_index
	else:
		device = Bindings.MOUSE
		code = event.button_index
	if row>=8 and device!=Bindings.KEYBOARD:
		message = "Chọn một phím di chuyển. Cần trái luôn dùng để đi."
		return
	if not bindings.allowed(device,code):
		message = "Nút này không dùng được. Thử nút khác hoặc nhấn Esc / Back để hủy."
		return
	var action:String = Bindings.ACTIONS[row]
	var previous:String = bindings.bind(device,action,code)
	var notice:String = LABELS[row]+"   ·   "+bindings.name_for(action,device)
	if previous!="":
		var other:String = LABELS[Bindings.ACTIONS.find(previous)]
		notice += "   /   "+other+"   ·   "+bindings.name_for(previous,device)
	apply_change(bindings,notice)

func adjust(sound,key:int,click:bool,point:Vector2):
	var mix = sound.mix
	if click:
		if not AUDIO_ROWS.has_point(point): return
		audio_row = floori((point.y-AUDIO_ROWS.position.y)/84.0)
		if point.x<SLIDER.position.x-12 or point.x>SLIDER.end.x+12: return
		mix.set_level(audio_row,roundi(100.0*(point.x-SLIDER.position.x)/SLIDER.size.x))
	elif key==KEY_ESCAPE:
		visible = false
		return
	elif key in [KEY_UP,KEY_DOWN]:
		audio_row = posmod(audio_row+(-1 if key==KEY_UP else 1),AUDIO_LABELS.size())
		return
	elif key in [KEY_LEFT,KEY_RIGHT]:
		mix.set_level(audio_row,mix.levels[audio_row]+(-mix.STEP if key==KEY_LEFT else mix.STEP))
	else: return
	sound.mix_layers()

func setting_locked(host,i:int) -> bool:
	return (i==0 and host.mode!="title") or (i==2 and host.profile.fields.reduced)

func settings_input(host,key:int,click:bool,point:Vector2):
	if click:
		if not SETTING_ROWS.has_point(point): return
		setting_row = floori((point.y-SETTING_ROWS.position.y)/88)
	elif key==KEY_ESCAPE:
		visible = false
		return
	elif key in [KEY_UP,KEY_DOWN]:
		setting_row = posmod(setting_row+(-1 if key==KEY_UP else 1),SETTING_KEYS.size())
		return
	elif key in SETTING_KEYS: setting_row = SETTING_KEYS.find(key)
	elif key not in [KEY_ENTER,KEY_KP_ENTER,KEY_LEFT,KEY_RIGHT]: return
	if not setting_locked(host,setting_row): host.handle(SETTING_KEYS[setting_row])

func input(host,event):
	var bindings = host.controls.bindings
	var key:int
	if event is InputEventKey: key = event.keycode
	elif event is InputEventJoypadButton: key = PAD_KEYS.get(event.button_index,0)
	var click:bool = event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT
	var tab:bool = key==KEY_TAB or (event is InputEventJoypadButton and event.button_index==JOY_BUTTON_RIGHT_SHOULDER)
	var settings:bool = key==KEY_F6 or (event is InputEventJoypadButton and event.button_index==JOY_BUTTON_LEFT_SHOULDER)
	if not capturing and (settings or (click and SETTINGS_TAB.has_point(event.position))):
		page = Page.CONTROLS if page==Page.SETTINGS else Page.SETTINGS
		return
	if not capturing and (tab or (click and AUDIO_TAB.has_point(event.position))):
		page = Page.CONTROLS if audio_page else Page.AUDIO
		return
	if page==Page.SETTINGS:
		settings_input(host,key,click,event.position if click else Vector2.ZERO)
		return
	if audio_page:
		adjust(host.sound,key,click,event.position if click else Vector2.ZERO)
		return
	if click and (not capturing or row==RESET):
		var point:Vector2 = event.position
		if not ROWS.has_point(point): return
		var target := floori((point.y-TOP)/ROW)
		if capturing and target!=row:
			cancel()
			return
		row = target
		key = KEY_ENTER
		if row in [FIRST_ZONE,FIRST_ZONE+1]: key = KEY_LEFT if point.x<ZONE_CENTER else KEY_RIGHT
	var confirm := key in [KEY_ENTER,KEY_KP_ENTER]
	if capturing:
		capture(bindings,event,key==KEY_ESCAPE,confirm)
	elif key==KEY_ESCAPE:
		visible = false
	elif key in [KEY_UP,KEY_DOWN]:
		row = posmod(row+(-1 if key==KEY_UP else 1),LABELS.size())
		message = ""
	elif row in [FIRST_ZONE,FIRST_ZONE+1]:
		if key not in [KEY_LEFT,KEY_RIGHT]: return
		var index := row-FIRST_ZONE
		var delta := Bindings.STEP if key==KEY_RIGHT else -Bindings.STEP
		var value := clampi(bindings.zones[index]+delta,Bindings.MIN_ZONE,Bindings.MAX_ZONE)
		if bindings.zones[index]!=value:
			bindings.zones[index] = value
			apply_change(bindings,"Đã chỉnh vùng chết. Thả cần về giữa trước khi tiếp tục.")
	elif confirm:
		capturing = true
		message = ""
	elif key==KEY_DELETE and row<8:
		bindings.maps[Bindings.MOUSE].erase(Bindings.ACTIONS[row])
		apply_change(bindings,"Đã bỏ nút chuột cho thao tác này.")

func draw(hud,bindings):
	hud.draw_rect(Rect2(0,0,1280,720),Color("080c19d9"))
	hud.draw_rect(Rect2(150,29,980,662),hud.INK)
	hud.draw_line(Vector2(150,29),Vector2(1130,29),hud.GOLD,2)
	hud.diamond(640,29,7,hud.GOLD)
	if not capturing:
		hud.draw_rect(AUDIO_TAB,Color("183846"))
		hud.label(512,73,"Tab / RB    "+("Điều khiển" if audio_page else "Âm thanh"),16,hud.CYAN,true)
		hud.draw_rect(SETTINGS_TAB,Color("183846"))
		hud.label(735,73,"F6 / LB    "+("Điều khiển" if page==Page.SETTINGS else "Tùy chọn"),16,hud.CYAN,true)
	if page==Page.SETTINGS:
		draw_settings(hud)
		return
	if audio_page:
		draw_audio(hud,hud.host.sound)
		return
	hud.label(190,76,"ĐIỀU KHIỂN",28,hud.GOLD)
	hud.label(980,73,"Chưa lưu được" if save_error else "Tự lưu khi thay đổi",16,hud.RED if save_error else hud.CYAN,true)
	hud.label(220,109,"THAO TÁC",15,hud.GOLD)
	for col in 3: hud.label(570+200*col,109,["BÀN PHÍM","CHUỘT","TAY CẦM"][col],15,hud.GOLD,true)
	for i in LABELS.size():
		var y := TOP+i*ROW
		var color:Color = hud.CYAN if i==row else hud.WHITE
		if i==row:
			hud.draw_rect(Rect2(180,y,920,ROW),Color("183846"))
			hud.diamond(199,y+16,5,hud.CYAN)
		elif i in [8,FIRST_ZONE,RESET]:
			hud.draw_line(Vector2(180,y),Vector2(1100,y),hud.BOSS_RAIL)
		hud.label(220,y+23,LABELS[i],17,color)
		if i<FIRST_ZONE:
			for col in 3:
				if i>=8 and col!=Bindings.KEYBOARD: continue
				var name:String = bindings.name_for(Bindings.ACTIONS[i],col)
				hud.label(570+200*col,y+23,name,17,color,true)
		elif i<RESET:
			var zone:int = bindings.zones[i-FIRST_ZONE]
			hud.label(570,y+23,"Vùng chết",16,color,true)
			hud.meter(686,y+14,198,6,zone/50.0,color,hud.BOSS_RAIL)
			hud.label(ZONE_CENTER,y+23,"‹    %d%%    ›"%zone,17,color,true)
	var help := "↑ ↓   Chọn      Enter / A   Đổi nút      ← →   Vùng chết      Esc / Back   Trở về"
	var detail := "Nút trùng sẽ đổi chỗ. Nhấn Delete để bỏ nút chuột. R3 là nút nhấn cần phải."
	if capturing:
		help = "Bấm nút mới cho “%s”      Esc / Back   Hủy"%LABELS[row]
		detail = "Dùng chữ cái trừ R, số, phím mũi tên, Space, Shift, Ctrl, Tab, nút chuột hoặc tay cầm."
		if row==RESET:
			help = "Khôi phục toàn bộ điều khiển?      Enter / A   Xác nhận      Esc / Back   Hủy"
			detail = "Có thể nhấp lại vào dòng khôi phục. Cả hai vùng chết sẽ trở về 20%."
	if message!="": detail = message
	if save_error and not capturing: detail = "Không lưu được. Thay đổi chỉ áp dụng cho lần chơi này."
	hud.label(640,642,help,18,hud.CYAN if capturing else hud.GOLD,true)
	hud.label(640,673,detail,16,hud.RED if save_error or (capturing and message!="") else hud.WHITE,true)

func draw_settings(hud):
	var host = hud.host
	var f = host.profile.fields
	var values := [f.assist,f.reduced,not f.calm and not f.reduced,f.sound,f.low]
	var failed:bool = host.save_error or host.profile.read_only
	hud.label(190,76,"TÙY CHỌN",28,hud.GOLD)
	hud.label(980,73,"Chỉ lưu trong phiên" if failed else "Tự lưu khi thay đổi",16,hud.RED if failed else hud.CYAN,true)
	for i in SETTING_KEYS.size():
		var y := SETTING_ROWS.position.y+88*i
		var color:Color = hud.CYAN if setting_row==i else hud.WHITE
		if setting_row==i:
			hud.draw_rect(Rect2(200,y,880,88),Color("183846"))
			hud.diamond(222,y+30,6,hud.CYAN)
		else: hud.draw_line(Vector2(200,y),Vector2(1080,y),hud.BOSS_RAIL)
		hud.label(246,y+36,SETTING_NAMES[i],20,color)
		var help:String = SETTING_HELP[i]
		if setting_locked(host,i):
			help = "Chỉ đổi độ khó tại sảnh." if i==0 else "Đã tắt rung vì đang giảm hiệu ứng."
		hud.label(246,y+65,help,16,hud.WHITE)
		var state:String = hud.onoff(values[i])
		if not setting_locked(host,i): state = "‹     "+state+"     ›"
		hud.label(988,y+50,state,20,hud.GOLD if setting_locked(host,i) else color,true)
	hud.label(640,627,"↑ ↓    Chọn      Enter / A    Bật hoặc tắt      Esc / Back    Trở về",18,hud.GOLD,true)
	if failed: hud.label(640,666,"Các thay đổi chỉ có hiệu lực trong lần chơi này.",16,hud.RED,true)

func draw_audio(hud,sound):
	var mix = sound.mix
	hud.label(190,76,"ÂM THANH",28,hud.GOLD)
	hud.label(980,73,"Chưa lưu được" if mix.save_error else "Tự lưu khi thay đổi",16,hud.RED if mix.save_error else hud.CYAN,true)
	hud.label(640,137,"Âm thanh đang bật" if sound.enabled else "Đang tắt toàn bộ âm thanh",20,hud.WHITE,true)
	for i in AUDIO_LABELS.size():
		var y := 172+i*84
		var color:Color = hud.CYAN if i==audio_row else hud.WHITE
		if i==audio_row: hud.draw_rect(Rect2(200,y,880,84),Color("183846"))
		hud.label(236,y+49,AUDIO_LABELS[i],21,color)
		var fraction:float = mix.levels[i]*0.01
		hud.meter(SLIDER.position.x,y+38,SLIDER.size.x,SLIDER.size.y,fraction,color,hud.BOSS_RAIL)
		hud.diamond(SLIDER.position.x+fraction*SLIDER.size.x,y+42,8,color)
		hud.label(1016,y+49,"%d%%"%mix.levels[i],21,color,true)
	hud.label(640,558,"Bật hoặc tắt âm trong Tùy chọn, hoặc nhấn F3 ở sảnh hay lúc tạm dừng.",17,hud.WHITE,true)
	hud.label(640,633,"↑ ↓    Chọn nhóm      ← →    Chỉnh 10%      Esc / Back    Trở về",18,hud.GOLD,true)
	if mix.save_error: hud.label(640,669,"Các mức mới chỉ áp dụng trong lần chơi này.",16,hud.RED,true)
