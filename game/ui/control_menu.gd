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
const PAD_KEYS = {JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
	JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
	JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_BACK:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE}
var visible := false
var row := 0
var capturing := false
var message := ""
var save_error := false

func open():
	visible = true
	row = 0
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

func input(bindings,event):
	var key:int
	if event is InputEventKey: key = event.keycode
	elif event is InputEventJoypadButton: key = PAD_KEYS.get(event.button_index,0)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and (not capturing or row==RESET):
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
	hud.label(190,76,"ĐIỀU KHIỂN",28,hud.GOLD)
	hud.label(890,73,"Chưa lưu được" if save_error else "Tự lưu khi thay đổi",16,hud.RED if save_error else hud.CYAN,true)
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
