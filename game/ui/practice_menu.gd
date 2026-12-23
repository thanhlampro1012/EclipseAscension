extends RefCounted

const PAD_KEYS = {JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
	JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_ESCAPE}
const LIST := Rect2(176,177,409,51)
const START := Rect2(643,475,461,56)
const BACK := Rect2(947,560,157,58)
const SHAPES = {"line":"Đường thẳng","circle":"Sóng sát đất","seal":"Vòng dưới chân","cone":"Hình nón"}
const TIPS_BY_SHAPE = {
	"line":["Bước sang ngang khi đường chém đã khóa,","hoặc phản khi thanh báo gần đầy."],
	"circle":["Nhảy khi thanh báo đầy một nửa,","hoặc né xuyên qua sóng."],
	"seal":["Rời vòng sáng dưới chân,","hoặc phản khi thanh báo gần đầy."],
	"cone":["Chạy vòng ra sau lưng nó","trước khi hơi thở tràn tới."]
}
const TIPS = {
	"cleave":["Bước sang bên khi kiếm giơ cao.","Có thể phản khi thanh báo gần đầy."],
	"lance":["Rời đường lao sau khi hướng đã khóa.","Đứng sau lưng vẫn có thể trúng đòn."],
	"fall":["Rời vòng sáng dưới chân hoặc phản","để lấy ấn hồi máu."],
	"ring":["Nhảy khi thanh báo đầy một nửa.","Không thể phản sóng sát đất."],
	"twin":["Phản nhát đầu là chặn được cả hai.","Nếu né, chờ nhát thứ hai đổi hướng."],
	"return":["Tập riêng nhát thứ hai.","Hướng kiếm khóa lại lúc bắt đầu báo."],
	"breath":["Rời múi kẻ vạch trước khi lửa tràn.","Trả ấn lửa để mở lối nguội."],
	"swoop":["Chạy ngang ra khỏi đường lao","hoặc phản khi thanh báo gần đầy."],
	"landing":["Nhảy qua sóng khi thanh báo đầy","một nửa hoặc né qua vành sáng."],
	"prism":["Rời cả hai vạch sáng. Trả ấn băng","để chặn đường tia phản từ gương."],
	"frost":["Rời dấu chân trước khi băng nổ.","Có Tro lạnh, trả ấn lửa để làm chậm vụ nổ."],
	"snow":["Nhảy qua sóng khi thanh báo đầy","một nửa. Trả ấn sóng để phá giáp."]
}
var visible := false
var choices := []
var row := 0

func open(d,selected:String):
	choices = [""]
	choices.append_array(d.moves.keys())
	row = maxi(0,choices.find(selected))
	visible = true

func input(event) -> bool:
	var key := 0
	if event is InputEventKey: key = event.keycode
	elif event is InputEventJoypadButton: key = PAD_KEYS.get(event.button_index,0)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var point:Vector2 = event.position
		if START.has_point(point): key = KEY_ENTER
		elif BACK.has_point(point): key = KEY_ESCAPE
		else:
			for i in choices.size():
				if bounds(i).has_point(point): row = i
	match key:
		KEY_UP,KEY_DOWN: row = posmod(row+(-1 if key==KEY_UP else 1),choices.size())
		KEY_ENTER,KEY_KP_ENTER: return true
		KEY_ESCAPE: visible = false
	return false

func bounds(i:int) -> Rect2:
	return Rect2(LIST.position+Vector2(0,LIST.size.y*i),LIST.size)

func draw(hud,d):
	var pad:bool = hud.pad_hints
	var assist:bool = hud.host.profile.fields.assist
	hud.veil(0.88)
	hud.ink(Vector2(176,128),"Tập một đòn",48,hud.WHITE,0,hud.gothic)
	hud.ink(Vector2(176+hud.wide("Tập một đòn",48,hud.gothic)+20,126),d.encounter.title+(", có trợ lực" if assist else ""),20,hud.DIM,0,hud.soft)
	for i in choices.size():
		var rect := bounds(i)
		var on:bool = row==i
		var h:float = hud.ui_hover("pm_%d"%i,rect)
		var y := rect.position.y+33.0
		if on: hud.sun_mark(Vector2(rect.position.x+14,rect.get_center().y),7,1.0)
		var title:String = "Cả trận" if i==0 else d.moves[choices[i]].title
		hud.ink(Vector2(rect.position.x+34+h*6,y),title,24,hud.GOLD if on else hud.WHITE.lerp(hud.GOLD,h))
	var id:String = choices[row]
	var details := ["Tập trọn trận, đòn thay đổi theo tình huống."]
	var timing := "Nhịp bình thường"
	var name := "Cả trận"
	if id!="":
		var spec = d.moves[id]
		name = spec.title
		details = TIPS.get(id,TIPS_BY_SHAPE[spec.kind])
		timing = "%s, báo trước %.2f giây"%["Tia phản" if id=="prism" else SHAPES[spec.kind],spec.warning_ticks(assist)/60.0]
	hud.ink(Vector2(643,220),name,40,hud.WHITE,0,hud.gothic)
	hud.ink(Vector2(643,252),timing,18,hud.CYAN)
	var y:float = hud.para(Vector2(643,304)," ".join(details),21,hud.WHITE,470)
	hud.para(Vector2(643,y+16),("Nó sẽ lặp lại đúng đòn này. " if id!="" else "")+"Bạn không gục được, và trận tập không tính vào các giờ.",18,hud.DIM,470)
	hud.main_button("pm_go",START,"Tập lại từ đầu" if hud.host.mode=="pause" else "Bắt đầu tập","A" if pad else "Enter")
	hud.plain_button("pm_back",BACK,"Quay lại","B" if pad else "Esc")
	hud.ink(Vector2(176,662),"↑ ↓  chọn đòn",16,hud.DIM)
