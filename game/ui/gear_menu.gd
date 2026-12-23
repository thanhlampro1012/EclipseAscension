extends RefCounted

const SLOTS = ["Vũ khí","Kỹ năng bấm 1","Kỹ năng bấm 2","Luôn có 1","Luôn có 2"]
const SkillSpec = preload("res://game/core/skill_spec.gd")
const Profile = preload("res://game/core/profile.gd")
const WEAPONS = preload("res://game/core/weapon_spec.gd").NAMES
const NAMES = SkillSpec.NAMES
const DETAILS = [
	["Để trống ô này để giữ nhịp đấu","cơ bản của vũ khí."],
	["Về điểm bật nhảy trong 2 giây.","Cần chỗ đáp trống trên sàn."],
	["Đổi chỗ hai ấn sắp trả.","Bạn mất một nhịp tấn công."],
	["Treo trên không 0,35 giây mỗi","lần nhảy. Vẫn trúng đòn cao."],
	["Tiêu một ấn để lướt sang sườn.","Không cấp miễn thương."],
	["Mở lối nguội trên dung nham","đang cháy dưới chân."],
	["Bổ xuống gần trụ để phá gương.","Không làm choáng Nữ Hoàng."],
	["Thêm thời gian để phản kích.","Túi ấn chỉ còn hai chỗ."],
	["Khi túi đầy, ấn tràn nạp thêm","năng lượng một lần mỗi chuỗi."],
	["Bổ trúng sau hai nhát trên không","thì né lại được sớm hơn."],
	["Chiêu cuối làm lung lay thêm khi đứng","sát đối thủ lúc đòn chạm."],
	["Vào Điện Gương với một ấn lửa.","Trả khi Dấu băng đang báo","để lùi vụ nổ 0,4 giây."],
	["Tránh cả hai nhát của Kỵ Sĩ.","Lần trả ấn kế sẽ hồi máu."]
]
const PAD_KEYS = {JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
	JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
	JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_ESCAPE,
	JOY_BUTTON_RIGHT_SHOULDER:KEY_TAB,JOY_BUTTON_Y:KEY_F}
var visible := false
var row := 0
var profile:Profile
var equipped:Array:
	get: return profile.kits[profile.selected]
var editing := 0
var builds := []
var orders := []
var draft:Array:
	get: return builds[editing]

func open():
	builds = profile.kits.duplicate(true)
	orders = profile.oldest.duplicate()
	editing = profile.selected
	row = 0
	visible = true

func cycle(step:int):
	if row==0:
		if profile.cleared()>=2: draft[0] = 1-draft[0]
		return
	var offset := 0 if row<=2 else 6
	var other := row+1 if row%2 else row-1
	var index:int = draft[row]-offset if draft[row]!=0 else 0
	for i in 7:
		index = posmod(index+step,7)
		var id := index+offset if index else 0
		if id==0 or (id!=draft[other] and Profile.REQUIRED[id]<=profile.cleared()):
			draft[row] = id
			return

func input(event) -> bool:
	var key := 0
	if event is InputEventKey: key = event.keycode
	elif event is InputEventJoypadButton: key = PAD_KEYS.get(event.button_index,0)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var point:Vector2 = event.position
		if Rect2(64,166,414,290).has_point(point):
			row = floori((point.y-166)/58)
			key = KEY_LEFT if point.x<225 else KEY_RIGHT
		elif Rect2(64,494,414,52).has_point(point): key = KEY_ENTER
		elif Rect2(315,91,163,58).has_point(point): key = KEY_TAB
		elif Rect2(64,456,414,38).has_point(point): key = KEY_F
	match key:
		KEY_TAB: editing = 1-editing
		KEY_F:
			if profile.cleared()>0: orders[editing] = not orders[editing]
		KEY_UP,KEY_DOWN: row = posmod(row+(-1 if key==KEY_UP else 1),SLOTS.size())
		KEY_LEFT,KEY_RIGHT: cycle(-1 if key==KEY_LEFT else 1)
		KEY_ENTER,KEY_KP_ENTER:
			profile.kits = builds.duplicate(true)
			profile.oldest = orders.duplicate()
			profile.selected = editing
			visible = false
			return true
		KEY_ESCAPE: visible = false
	return false

func draw(hud,d):
	var pad:bool = hud.pad_hints
	var progress := profile.cleared()
	hud.veil(0.9)
	hud.ink(Vector2(64,72),"Trang bị",48,hud.WHITE,0,hud.gothic)
	hud.plain_button("gm_set",Rect2(315,91,163,50),"Bộ %d"%(editing+1),"RB" if pad else "Tab",true)
	for i in SLOTS.size():
		var r := Rect2(64,166+58*i,414,54)
		var on:bool = row==i
		var h:float = hud.slab("gm_%d"%i,r,on)
		var id:int = draft[i]
		var y := r.position.y+34
		var off:bool = i>0 and SkillSpec.unavailable(id,d.encounter.id)!=""
		hud.ink(Vector2(80,y),SLOTS[i],17,hud.DIM)
		hud.ink(Vector2(331,y),WEAPONS[id] if i==0 else NAMES[id],21,hud.RED if off else (hud.GOLD if on else hud.WHITE.lerp(hud.GOLD,h)),1)
		if on and (i>0 or progress>=2):
			hud.ink(Vector2(216,y),"‹",26,hud.GOLD,1)
			hud.ink(Vector2(454,y),"›",26,hud.GOLD,1)
	if progress==0: hud.ink(Vector2(68,480),"Thắng Kỵ Sĩ rồi mới đổi được thứ tự trả ấn.",17,hud.DIM)
	else: hud.ink(Vector2(68,480),("Y" if pad else "F")+"  Trả ấn %s trước"%("cũ nhất" if orders[editing] else "mới nhất"),18,hud.WHITE)
	hud.main_button("gm_ok",Rect2(64,502,414,52),"Dùng bộ này","A" if pad else "Enter")
	var choice:int = draft[row]
	hud.ink(Vector2(600,206),WEAPONS[choice] if row==0 else NAMES[choice],44,hud.WHITE,0,hud.gothic)
	var lines:Array = DETAILS[choice]
	if row==0: lines = ["Nhịp quen thuộc, tầm xa hơn. Phản, giữ ấn và chờ sơ hở."] if choice==0 else ["Đổi tay khi chém trên không. Giữ hướng ngang ở nhát thứ hai để đổi sườn."]
	var y:float = hud.para(Vector2(600,246)," ".join(lines),21,hud.WHITE,560)
	var warning := SkillSpec.unavailable(choice,d.encounter.id) if row else ""
	if row==0 and progress<2: warning = "Thắng Rồng Lửa để có song kiếm"
	if warning!="": hud.ink(Vector2(600,y+12),warning+".",19,hud.RED)
	hud.ink(Vector2(600,430),"Đã có %d trên 12 kỹ năng."%[4,7,10,12][progress],18,hud.DIM)
	hud.ink(Vector2(600,458),"Hai kỹ năng đầu bấm %s và %s giữa trận. Hai ô sau tự có tác dụng."%[hud.host.controls.bindings.skill_label(pad,0),hud.host.controls.bindings.skill_label(pad,1)],18,hud.DIM)
	hud.ink(Vector2(64,640),"↑ ↓  chọn ô      ← →  đổi      N  bốn chiêu lớn      %s  bỏ qua"%("B" if pad else "Esc"),17,hud.DIM)
	hud.ink(Vector2(64,670),"Hồ sơ này chỉ đọc, thay đổi mất khi thoát." if profile.read_only else "Chữ đỏ là kỹ năng không dùng được với đối thủ này.",16,hud.DIM)
