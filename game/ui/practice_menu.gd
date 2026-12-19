extends RefCounted

const PAD_KEYS = {JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
	JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_ESCAPE}
const LIST := Rect2(176,177,409,51)
const START := Rect2(643,475,461,56)
const BACK := Rect2(947,560,157,58)
const SHAPES = {"line":"Đường thẳng","circle":"Sóng sát đất","seal":"Dấu chân","cone":"Hình nón"}
const TIPS = {
	"cleave":["Bước sang bên khi kiếm giơ cao.","Có thể phản khi thanh báo gần đầy."],
	"lance":["Rời đường lao sau khi hướng đã khóa.","Đứng sau lưng vẫn có thể trúng đòn."],
	"fall":["Rời vòng sáng dưới chân hoặc phản","để lấy ấn hồi máu."],
	"ring":["Nhảy khi thanh báo đầy một nửa.","Không thể phản sóng sát đất."],
	"twin":["Phản nhát đầu để cắt Hồi kiếm.","Nếu né, chờ nhát thứ hai đổi hướng."],
	"return":["Tập riêng nhát thứ hai của Song trảm.","Hướng kiếm khóa lại lúc bắt đầu báo."],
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
	hud.draw_rect(Rect2(0,0,1280,720),Color("05091975"))
	hud.draw_rect(Rect2(138,83,1004,554),hud.INK)
	hud.draw_line(Vector2(138,83),Vector2(1142,83),hud.GOLD,2)
	hud.label(179,141,"LUYỆN TẬP",30,hud.GOLD)
	hud.label(644,137,d.encounter.title+"    /    "+("TRỢ LỰC" if assist else "TIÊU CHUẨN"),17,hud.GOLD)
	hud.draw_line(Vector2(613,168),Vector2(613,536),hud.BOSS_RAIL)
	for i in choices.size():
		var rect := bounds(i)
		var y := rect.position.y
		var selected:bool = row==i
		var color:Color = hud.CYAN if selected else hud.WHITE
		if selected:
			hud.draw_rect(rect,Color("174155"))
			hud.diamond(198,y+25,6,hud.CYAN)
		var title:String = "Cả trận" if i==0 else d.moves[choices[i]].title
		hud.label(220,y+32,title,20,color)
		if choices[i]=="return": hud.label(460,y+31,"Nhát nối",15,hud.GOLD)
	var id:String = choices[row]
	var details := ["Tập trọn trận với các chiêu thay đổi","theo tình huống và từng pha."]
	var timing := "Nhịp đấu bình thường"
	var name := "Cả trận"
	if id!="":
		var spec = d.moves[id]
		name = spec.title
		details = TIPS[id]
		var shape:String = "Tia phản" if id=="prism" else SHAPES[spec.kind]
		timing = "%s    /    Báo trước %.2f s"%[shape,spec.warning_ticks(assist)/60.0]
	hud.label(644,217,name,28)
	hud.label(644,254,timing,18,hud.CYAN)
	for i in details.size(): hud.label(644,305+i*30,details[i],18)
	hud.draw_line(Vector2(644,366),Vector2(1104,366),hud.BOSS_RAIL)
	hud.label(644,403,"Lặp lại chiêu đã chọn." if id!="" else "Giữ nguyên bộ trang bị đang dùng.",17,hud.GOLD)
	hud.label(644,434,"Giữ tối thiểu 1 HP. Không tính kỷ lục hay mở thưởng.",16)
	hud.draw_rect(START,Color("19414d"))
	var action := "Tập lại từ đầu" if hud.host.mode=="pause" else "Bắt đầu tập"
	hud.label(873,510,("A" if pad else "Enter")+"    "+action,21,hud.CYAN,true)
	hud.label(179,598,"↑ ↓    Chọn chiêu",17)
	hud.label(1025,598,("B" if pad else "Esc")+"    Quay lại",17,hud.GOLD,true)
