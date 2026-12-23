extends RefCounted

const Bindings = preload("res://game/input/bindings.gd")
const LABELS = ["Chém","Đánh mạnh","Nhảy","Né","Phản, giữ để đỡ","Trả ấn","Chiêu cuối","Khóa mục tiêu",
	"Tiến","Sang trái","Lùi","Sang phải","Cần trái, để đi","Cần phải, để nhìn","Trả về như ban đầu"]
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
const SETTING_NAMES := ["Trợ lực","Giảm hiệu ứng","Rung màn hình","Âm thanh","Nhẹ máy"]
const SETTING_HELP := [
	"Trúng đòn đỡ đau, có thêm thời gian để phản. Vẫn lấy lại được các giờ.",
	"Không rung, không đổi góc máy, bớt lóe sáng.",
	"Rung khi va chạm, lia máy khi tung chiêu cuối.",
	"Tắt hết tiếng. Âm lượng từng loại vẫn được nhớ.",
	"Hình kém nét hơn một chút, chạy mượt hơn trên máy yếu."
]
const AUDIO_LABELS := ["Nhạc nền","Đánh nhau","Xung quanh","Nút bấm"]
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
			apply_change(bindings,"Đã trả về như ban đầu.")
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
	var notice:String = LABELS[row]+": "+bindings.name_for(action,device)
	if previous!="":
		var other:String = LABELS[Bindings.ACTIONS.find(previous)]
		notice += ", "+other.to_lower()+": "+bindings.name_for(previous,device)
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
			apply_change(bindings,"Đã chỉnh. Thả cần về giữa rồi chơi tiếp.")
	elif confirm:
		capturing = true
		message = ""
	elif key==KEY_DELETE and row<8:
		bindings.maps[Bindings.MOUSE].erase(Bindings.ACTIONS[row])
		apply_change(bindings,"Đã bỏ nút chuột cho thao tác này.")

func head(hud,title:String,failed:bool):
	hud.veil(0.92)
	hud.ink(Vector2(180,76),title,42,hud.WHITE,0,hud.gothic)
	if failed: hud.ink(Vector2(180,102),"Chưa lưu được. Thay đổi chỉ giữ tới khi bạn thoát.",16,hud.RED)
	if not capturing:
		hud.plain_button("cm_audio",AUDIO_TAB,"Phím" if audio_page else "Âm lượng","RB" if hud.pad_hints else "Tab")
		hud.plain_button("cm_set",SETTINGS_TAB,"Phím" if page==Page.SETTINGS else "Tùy chọn","LB" if hud.pad_hints else "F6")

func draw(hud,bindings):
	if page==Page.SETTINGS:
		draw_settings(hud)
		return
	if audio_page:
		draw_audio(hud,hud.host.sound)
		return
	head(hud,"Phím",save_error)
	for col in 3: hud.ink(Vector2(570+200*col,112),["bàn phím","chuột","tay cầm"][col],16,hud.DIM,1)
	for i in LABELS.size():
		var r := Rect2(180,TOP+i*ROW,920,ROW)
		var on:bool = i==row
		var h:float = hud.slab("cm_%d"%i,r,on) if on or hud.ui_hover("cmh_%d"%i,r)>0.05 else 0.0
		var color:Color = hud.GOLD if on else hud.WHITE.lerp(hud.GOLD,h)
		var y := r.position.y+23
		hud.ink(Vector2(200,y),LABELS[i],18,color)
		if i<FIRST_ZONE:
			for col in 3:
				if i>=8 and col!=Bindings.KEYBOARD: continue
				hud.ink(Vector2(570+200*col,y),bindings.name_for(Bindings.ACTIONS[i],col),18,color,1,hud.bold)
		elif i<RESET:
			var zone:int = bindings.zones[i-FIRST_ZONE]
			hud.ink(Vector2(570,y),"bỏ qua rung nhẹ",16,hud.DIM,1)
			hud.bar(Rect2(686,r.position.y+14,198,5),zone/50.0,color)
			hud.ink(Vector2(ZONE_CENTER,y),"‹   %d%%   ›"%zone,18,color,1)
	var help := "↑ ↓  chọn      Enter  đổi phím      ← →  chỉnh cần      Delete  bỏ nút chuột      Esc  trở về"
	var detail := "Phím trùng thì hai bên đổi chỗ cho nhau."
	if capturing:
		help = "Bấm phím mới cho “%s”.  Esc để thôi."%LABELS[row]
		detail = "Dùng chữ cái trừ R, số, mũi tên, Space, Shift, Ctrl, Tab, nút chuột hoặc tay cầm."
		if row==RESET:
			help = "Trả tất cả về như ban đầu?  Enter để đồng ý, Esc để thôi."
			detail = ""
	if message!="": detail = message
	hud.ink(Vector2(640,652),help,18,hud.GOLD if capturing else hud.DIM,1)
	hud.ink(Vector2(640,680),detail,17,hud.RED if capturing and message!="" else hud.WHITE,1)

func draw_settings(hud):
	var host = hud.host
	var f = host.profile.fields
	var values := [f.assist,f.reduced,not f.calm and not f.reduced,f.sound,f.low]
	head(hud,"Tùy chọn",host.save_error or host.profile.read_only)
	for i in SETTING_KEYS.size():
		var r := Rect2(200,SETTING_ROWS.position.y+88*i,880,80)
		var on:bool = setting_row==i
		var h:float = hud.slab("st_%d"%i,r,on)
		var locked := setting_locked(host,i)
		hud.ink(r.position+Vector2(20,34),SETTING_NAMES[i],23,hud.GOLD if on else hud.WHITE.lerp(hud.GOLD,h))
		var help:String = SETTING_HELP[i]
		if locked: help = "Chỉ đổi được ở sảnh." if i==0 else "Đang giảm hiệu ứng nên rung cũng tắt."
		hud.ink(r.position+Vector2(20,61),help,17,hud.DIM)
		hud.ink(Vector2(r.end.x-24,r.position.y+48),hud.onoff(values[i]),24,hud.DIM if locked else hud.GOLD,2,hud.bold)
	hud.ink(Vector2(640,640),"↑ ↓  chọn      Enter  bật hoặc tắt      Esc  trở về",18,hud.DIM,1)

func draw_audio(hud,sound):
	var mix = sound.mix
	head(hud,"Âm lượng",mix.save_error)
	if not sound.enabled: hud.ink(Vector2(200,142),"Đang tắt hết tiếng. Nhấn F3 ở sảnh hoặc lúc tạm dừng để bật.",19,hud.RED)
	for i in AUDIO_LABELS.size():
		var y := 172+i*84
		var on:bool = i==audio_row
		hud.slab("au_%d"%i,Rect2(200,y,880,76),on)
		hud.ink(Vector2(220,y+47),AUDIO_LABELS[i],23,hud.GOLD if on else hud.WHITE)
		var k:float = mix.levels[i]*0.01
		hud.bar(Rect2(SLIDER.position.x,y+36,SLIDER.size.x,SLIDER.size.y),k,hud.GOLD if on else hud.WHITE)
		hud.draw_circle(Vector2(SLIDER.position.x+k*SLIDER.size.x,y+40),10,hud.WHITE,true,-1.0,true)
		hud.ink(Vector2(1050,y+47),str(mix.levels[i]),22,hud.WHITE,2)
	hud.ink(Vector2(640,640),"↑ ↓  chọn      ← →  chỉnh      Esc  trở về",18,hud.DIM,1)
