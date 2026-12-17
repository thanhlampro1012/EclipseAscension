extends RefCounted

const SLOTS = ["Vũ khí","Chủ động I","Chủ động II","Nội tại I","Nội tại II"]
const SkillSpec = preload("res://game/core/skill_spec.gd")
const WEAPONS = preload("res://game/core/weapon_spec.gd").NAMES
const NAMES = SkillSpec.NAMES
const DETAILS = [
	["Để trống ô này để giữ nhịp đấu","cơ bản của vũ khí."],
	["Về điểm bật nhảy trong 2 giây.","Cần chỗ đáp trống trên sàn."],
	["Đổi chỗ hai ấn mới nhất.","Bạn mất một nhịp tấn công."],
	["Treo trên không 0,35 giây mỗi","lần nhảy. Vẫn trúng đòn cao."],
	["Tiêu một ấn để lướt sang sườn.","Không cấp miễn thương."],
	["Mở lối nguội trên dung nham","đang cháy dưới chân."],
	["Bổ xuống gần trụ để phá gương.","Không làm choáng Nữ Hoàng."],
	["Thêm thời gian để phản kích.","Túi ấn chỉ còn hai chỗ."],
	["Khi túi đầy, ấn tràn nạp thêm","năng lượng một lần mỗi chuỗi."],
	["Bổ trúng sau hai nhát trên không","rút hồi né, vẫn còn ít nhất 12 tick."],
	["Tận nhật phá thêm thế khi đứng","sát boss lúc đòn chạm."],
	["Vào Điện Gương với một ấn lửa.","Trả khi Dấu băng đang báo","để lùi vụ nổ 0,4 giây."],
	["Tránh cả hai nhát của Kỵ Sĩ.","Lần trả ấn kế hồi máu một lần mỗi pha."]
]
const PAD_KEYS = {JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
	JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
	JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_ESCAPE}
var visible := false
var row := 0
var equipped := [0,0,0,0,0]
var draft := []

func classic() -> bool:
	return equipped==[0,0,0,0,0]

func open():
	draft = equipped.duplicate()
	row = 0
	visible = true

func cycle(step:int):
	if row==0:
		draft[0] = 1-draft[0]
		return
	var offset := 0 if row<=2 else 6
	var other := row+1 if row%2 else row-1
	var index:int = draft[row]-offset if draft[row]!=0 else 0
	for i in 7:
		index = posmod(index+step,7)
		var id := index+offset if index else 0
		if id==0 or id!=draft[other]:
			draft[row] = id
			return

func input(event):
	var key := 0
	if event is InputEventKey: key = event.keycode
	elif event is InputEventJoypadButton: key = PAD_KEYS.get(event.button_index,0)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var point:Vector2 = event.position
		if Rect2(64,166,414,290).has_point(point):
			row = floori((point.y-166)/58)
			key = KEY_LEFT if point.x<225 else KEY_RIGHT
		elif Rect2(64,494,414,52).has_point(point): key = KEY_ENTER
	match key:
		KEY_UP,KEY_DOWN: row = posmod(row+(-1 if key==KEY_UP else 1),SLOTS.size())
		KEY_LEFT,KEY_RIGHT: cycle(-1 if key==KEY_LEFT else 1)
		KEY_ENTER,KEY_KP_ENTER:
			equipped = draft.duplicate()
			visible = false
		KEY_ESCAPE: visible = false

func draw(hud,d):
	var pad:bool = hud.pad_hints
	hud.draw_rect(Rect2(0,0,1280,720),Color("05091948"))
	for rect in [Rect2(40,76,462,509),Rect2(842,76,398,509)]:
		hud.draw_rect(rect,Color("081324f2"))
		hud.draw_line(rect.position,rect.position+Vector2(rect.size.x,0),hud.GOLD,2)
	hud.label(68,127,"TRANG BỊ",28,hud.GOLD)
	hud.label(425,125,"Trong phiên",16,hud.CYAN,true)
	for i in SLOTS.size():
		var y := 166+58*i
		var selected:bool = row==i
		var id:int = draft[i]
		var color:Color = hud.CYAN if selected else hud.WHITE
		if selected: hud.draw_rect(Rect2(64,y,414,54),Color("174155"))
		hud.label(79,y+33,SLOTS[i],17,color)
		hud.label(331,y+33,WEAPONS[id] if i==0 else NAMES[id],19,color,true)
		if selected:
			hud.label(216,y+34,"‹",24,color,true)
			hud.label(454,y+34,"›",24,color,true)
		if i>0 and SkillSpec.unavailable(id,d.encounter.id)!="": hud.diamond(199,y+26,5,hud.GOLD)
	hud.draw_rect(Rect2(64,494,414,52),Color("19414d"))
	hud.label(271,527,("A" if pad else "Enter")+"    Áp dụng",19,hud.CYAN,true)
	hud.label(867,121,d.encounter.arena.to_upper(),16,hud.GOLD)
	var choice:int = draft[row]
	var title:String = WEAPONS[choice] if row==0 else NAMES[choice]
	hud.label(867,176,title,26)
	var lines:Array = DETAILS[choice]
	if row==0:
		lines = ["Nhịp kiếm quen thuộc, tầm xa hơn.","Phản, giữ ấn và chờ sơ hở."] if choice==0 else ["Đổi tay khi chém trên không.","Giữ hướng ngang ở nhát thứ hai","để đổi sườn một lần mỗi chuỗi."]
	for i in lines.size(): hud.label(867,218+i*28,lines[i],16)
	var warning := SkillSpec.unavailable(choice,d.encounter.id) if row else ""
	if warning!="": hud.label(867,317,warning,16,hud.GOLD)
	hud.draw_line(Vector2(867,343),Vector2(1215,343),hud.BOSS_RAIL)
	hud.label(867,383,"BỘ KỸ NĂNG",15,hud.GOLD)
	for i in range(1,5):
		var id:int = draft[i]
		var name:String = NAMES[id] if id else "—"
		var tint:Color = hud.GOLD if SkillSpec.unavailable(id,d.encounter.id)!="" else hud.WHITE
		var slot:String = SLOTS[i]
		if i<=2: slot = hud.host.controls.bindings.skill_label(pad,i-1)+"   "+slot
		hud.label(867,387+36*i,slot,16,hud.CYAN)
		hud.label(1028,387+36*i,name,17,tint)
	hud.draw_rect(Rect2(0,608,1280,112),hud.INK)
	hud.label(640,650,"↑ ↓   Chọn ô      ← →   Đổi trang bị      "+("A   Áp dụng      B   Hủy" if pad else "Enter   Áp dụng      Esc   Hủy"),18,hud.WHITE,true)
	hud.label(640,688,"Dấu vàng báo kỹ năng không dùng được trong trận này.",16,hud.GOLD,true)
