extends Control

const Bindings = preload("res://game/input/bindings.gd")
const SkillBar = preload("res://game/ui/skill_bar.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")
const GOLD = Color("f6ca85")
const INK = Color("0a0e1ad8")
const WHITE = Color("fff4e4")
const CYAN = Color("79f4f5")
const RED = Color("ff9573")
# Leave the top center clear for the knight's helm during the close Q sweep.
const BOSS_HEADER = Rect2(18,14,412,34)
const BOSS_CUE = Rect2(18,52,412,32)
const BOSS_TRACK = Rect2(194,75,224,5)
const BOSS_RAIL = Color("343d55")
const CUE_SIZE = 14
# Interactive Lobby & Modal Dock Rects (1280x720) — Wave-13 Black Myth: Wukong Sảnh Chờ + Menu Sảnh
const LOBBY_PLAY = Rect2(42,218,270,44)
const LOBBY_NAV_BOSSES = Rect2(42,272,270,34)
const LOBBY_NAV_LOADOUT = Rect2(42,312,270,34)
const LOBBY_NAV_TOWER = Rect2(42,352,270,34)
const LOBBY_NAV_TRAIN = Rect2(42,392,270,34)
const LOBBY_NAV_MENU = Rect2(42,432,270,34)
const LOBBY_BOSS_PREV = Rect2(42,648,32,30)
const LOBBY_BOSS_CURRENT = Rect2(80,648,256,30)
const LOBBY_BOSS_NEXT = Rect2(342,648,32,30)
const LOBBY_MENU_PILL = Rect2(1078,16,142,26)
const LOBBY_PANEL_RECT = Rect2(110,92,1060,536)
const LOBBY_PANEL_CLOSE = Rect2(1072,104,82,28)
const LOBBY_BOSSES_PLAY = Rect2(465,552,350,42)
const LOBBY_BOSSES_SCALE = Rect2(160,556,260,34)
const LOBBY_MENU_RECT = Rect2(210,86,860,566)
const LOBBY_MIXER_RECT = Rect2(248,434,784,130)
const LOBBY_MENU_DISPLAY = Rect2(440,578,400,38)
# Compatibility constants & Loadout modal interior layout
const LOBBY_TRAIN = Rect2(32,246,145,26)
const LOBBY_DRILL = Rect2(183,246,145,26)
const LOBBY_ASSIST = Rect2(32,278,145,26)
const LOBBY_FIERCE = Rect2(183,278,145,26)
const LOBBY_LESSON = Rect2(32,310,296,24)
const LOBBY_HERO = Rect2(154,194,352,30)
const LOBBY_WEAPON = Rect2(154,284,352,30)
const LOBBY_SKILLS = Rect2(154,322,352,30)
const LOBBY_SCALE = Rect2(154,360,352,30)
const LOBBY_STUDIO = Rect2(154,462,216,36)
const LOBBY_INSPECT = Rect2(380,462,126,36)
const LOBBY_TOWER = Rect2(600,224,520,76)
const LOBBY_SUMMARY_BOX = Rect2(600,316,520,126)
const LOBBY_SQUAD_BOX = Rect2(600,224,520,126)
const LOBBY_AURA = Rect2(600,366,520,76)
const LOBBY_RELICS_BOX = Rect2(600,224,520,138)
const LOBBY_MODS_BOX = Rect2(600,378,520,84)
const RESULT_RETRY_BTN = Rect2(60,644,176,34)
const RESULT_NEXT_BTN = Rect2(246,644,196,34)
const RESULT_LOBBY_BTN = Rect2(452,644,176,34)
const BOSS_PREVIEW_STRIPS := {
	"knight":["SÁT THƯƠNG CẬN CHIẾN","Chém quét 3 nhịp & hất tung"],
	"dragon":["HỎA LONG LÒ RÈN","Phun lửa quét múi & đáp đất"],
	"empress":["BĂNG GƯƠNG THIÊN THỂ","Tia phản chiếu & trụ băng"],
	"shogun":["KIẾM ĐẾ HUYẾT NGUYỆT","Liên trảm nhanh & lôi điện"],
	"archon":["THÁNH GIẢ THIÊN PHẠT","Mưa thương ánh sáng đa tầng"],
	"storm":["LÔI ĐẾ HẮC LONG","Chuỗi sét & trống sấm vây"],
	"construct":["KIM GIÁP THẦN CƠ","Bộc phá áp lực & giáp thép"],
	"behemoth":["TINH KHÔNG CỔ THẦN","Chấn động trọng lực diện rộng"],
	"kirin":["TUYẾT VƯƠNG LÔI ĐIỆN","Xung kích tốc độ & sóng băng"],
	"fox":["CỬU VĨ YÊU CƠ","Ảo ảnh phân thân & hồ hỏa"],
	"duelist":["SONG TUYỆT KIẾM CƠ","Kiếm pháp phản công liên hoàn"],
	"titan":["THÁI CỔ THẦN VƯƠNG","Đại chấn địa & trụ nhật thực"],
	"sky_wyvern":["THIÊN LONG BÃO TỐ","Bổ nhào không trung & gió bão"],
	"arachnid":["HẮC NHỆN VỰC THẲM","Tơ độc & càn quét 8 chân"],
	"eldritch":["HƯ KHÔNG ĐA NHÃN","Tia mắt không gian & xúc tu"]
}
const TOWER_ENDLESS_BTN = Rect2(410,444,460,44)
const LOBBY_HELP = Rect2(1228,16,34,26)
const ONBOARDING_CLOSE = Rect2(470,506,340,42)
const LOBBY_MENU_ITEMS := [
	["fierce","Chế độ AI",0,0],
	["assist","Trợ Lực",0,1],
	["drill","Chọn chiêu tập [V]",0,2],
	["lesson","Học đoạt ấn [H]",0,3],
	["skills","Kho 32 Chiêu [N]",1,0],
	["studio","Kho VRM/GLB [U]",1,1],
	["inspect","Soi 360° [I]",1,2],
	["help","Nhập môn nhanh [?]",1,3],
	["fx","Hiệu ứng FX [F1]",2,0],
	["calm","Rung camera [F2]",2,1],
	["sound","Âm thanh [F3]",2,2],
	["low","Chất lượng [F4]",2,3],
	["controls","Phím & Tay cầm [C]",0,4],
	["close","Đóng Menu [ESC]",1,4],
	["quit","Thoát Game",2,4]
]
var host
var lobby_tab := 0
var lobby_panel := "none"
var prev_lobby_panel := "none"
var lobby_panel_t := 1.0
var show_onboarding := false
var lobby_toast_title := ""
var lobby_toast_sub := ""
var lobby_toast_col := GOLD
var lobby_toast_t := 0.0
var lobby_toast_max := 1.85
var boss_hp_trail := 1.0
var hero_hp_trail := 1.0
# Wave-7F: Real-Time UI Motion Engine (hover springs, slide transitions & HP hit-shake!)
var mouse_pos := Vector2(-999,-999)
var hover_weights:Dictionary = {}
var prev_lobby_tab := 0
var tab_slide_t := 1.0
var prev_boss_id := ""
var boss_slide_t := 1.0
var prev_boss_hp := -1
var prev_hero_hp := -1
var boss_bar_shake := 0.0
var hero_bar_shake := 0.0
var note := ""
var timer := 0.0
var empty_echo_until := 0
var lesson := false
var returned := false
var damage_until := 0
var damage_text := ""
var damage_source := ""
var rescue_source := ""
var font := ThemeDB.fallback_font
var skill_bar := SkillBar.new()
var floaters:Array[Dictionary] = []
var voice_speaker := ""
var voice_tag := ""
var voice_line := ""
var voice_timer := 0.0
var voice_max := 2.1
var voice_is_boss := false
var impact_flash := 0.0
var impact_flash_max := 0.075
var impact_flash_col := Color("ff2442")
var impact_flash_style := "standard"
const BOSS_PILLS := [
	["knight","1 Kỵ Sĩ",96.0],
	["dragon","2 Rồng Lửa",102.0],
	["empress","3 Nữ Hoàng",102.0],
	["shogun","4 Huyết Tướng",108.0],
	["archon","5 Thánh Giả",104.0],
	["storm","6 Lôi Long",92.0],
	["construct","7 Thần Cơ",98.0],
	["behemoth","8 Cổ Thần",98.0],
	["kirin","9 Tuyết Vương",114.0],
	["fox","0 Cửu Vĩ Hồ",128.0],
	["duelist","- Bạch Kiếm Cơ",128.0],
	["titan","= Thái Cổ Vương",140.0],
	["sky_wyvern","F8 Thiên Long",146.0],
	["arachnid","F9 Hắc Nhện",152.0],
	["eldritch","F10 Đa Nhãn",146.0]
]
const BOSS_CLASS_BADGES := {
	"knight":"CHIẾN TƯỚNG 2.7m  ·  CỔ ĐIỂN NHẬT THỰC",
	"dragon":"HỎA LONG 12m  ·  ĐỊA HỎA LÒ RÈN",
	"empress":"NỮ HOÀNG 3.7m  ·  TRỤ GƯƠNG THIÊN VĂN",
	"shogun":"ĐẠI TƯỚNG 2.5m  ·  HUYẾT NGUYỆT THÁI ĐAO",
	"archon":"THÁNH GIẢ 3.1m  ·  LỤC DỰC THIÊN PHẠT",
	"storm":"LÔI LONG 13m  ·  CỬU THIÊN LÔI CỔ",
	"construct":"THẦN CƠ 3.3m  ·  KIM GIÁP QUỸ ĐẠO",
	"behemoth":"CỔ THẦN 4.0m  ·  HÀNH TINH NỨT ĐÔI",
	"kirin":"THẦN THÚ 3.6m  ·  BÃO TUYẾT CUỒNG LÔI",
	"fox":"YÊU CƠ 1.9m  ·  CỬU VĨ HUYỄN HỎA",
	"duelist":"KIẾM CƠ 1.9m  ·  NGŨ ẢNH SONG KIẾM",
	"titan":"CỰ THẦN 4.7m  ·  THÁI CỔ ĐẠI ĐẾ",
	"sky_wyvern":"THIÊN LONG 14m  ·  KHÔNG CHIẾN BÃO TỐ",
	"arachnid":"HẮC NHỆN 7m  ·  TỬ VÕNG VỰC THẲM",
	"eldritch":"CỔ QUÁI 6.5m  ·  ĐA NHÃN HƯ KHÔNG"
}
const BOSS_ACCENTS := {
	"knight":Color("ffb84d"),"dragon":Color("ff5a1c"),"empress":Color("68f0ff"),
	"shogun":Color("ff6282"),"archon":Color("ffe066"),"storm":Color("926eff"),
	"construct":Color("24f5df"),"behemoth":Color("2ee8ff"),"kirin":Color("78d8ff"),
	"fox":Color("ff52a8"),"duelist":Color("c868ff"),"titan":Color("ffaa24"),
	"sky_wyvern":Color("48e6ff"),"arachnid":Color("d84eff"),"eldritch":Color("ff3070")
}
var pad_hints := false:
	set(value):
		if pad_hints==value: return
		pad_hints = value
		queue_redraw()

func begin_duel(guided:bool):
	lesson = guided
	skill_bar.open = false
	floaters.clear()
	voice_timer = 0.0
	voice_line = ""
	lobby_toast_t = 0.0
	impact_flash = 0.0
	returned = false
	empty_echo_until = 0
	note = ""
	timer = 0
	damage_until = 0
	damage_text = ""
	damage_source = ""
	rescue_source = ""
	boss_hp_trail = 1.0
	hero_hp_trail = 1.0
	prev_boss_hp = -1
	prev_hero_hp = -1
	boss_bar_shake = 0.0
	hero_bar_shake = 0.0
	skill_bar.reset_fx()

func record_damage(d,text:String,contact:bool):
	# Lava ticks precede the boss attack and can land while a different move is queued.
	damage_source = "lava" if d.furnace and not contact else d.last_hit
	if d.rescue_tick==d.ticks: rescue_source = damage_source
	damage_text = text
	damage_until = d.ticks+90

func source_title(d,id:String) -> String:
	return "Dung nham" if id=="lava" else d.moves[id].title

func label(x:float,y:float,words:String,size:=18,color:=WHITE,center:=false):
	var p := Vector2(x,y)
	if center: p.x -= font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5
	draw_string_outline(font,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color(0.02,0.035,0.085,0.84*color.a))
	draw_string(font,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func diamond(x:float,y:float,r:float,c:Color):
	var p := Vector2(x,y)
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func ui_hover(key:String,rect:Rect2) -> float:
	var inside:bool = rect.has_point(mouse_pos)
	var cur := float(hover_weights.get(key,0.0))
	var tgt := 1.0 if inside else 0.0
	hover_weights[key] = lerpf(cur,tgt,0.24)
	return float(hover_weights[key])

func sleek_button(key:String,rect:Rect2,accent:Color,alpha:=0.72,active:=false) -> float:
	var hw := ui_hover(key,rect)
	var dr := rect.grow(hw * 1.4)
	var eff_a := clampf(alpha + hw * 0.18 + (0.12 if active else 0.0),0.35,0.95)
	glass_plate(dr,accent.lightened(hw * 0.25),6.5,eff_a)
	if hw > 0.03 or active:
		var sw := maxf(hw,0.65 if active else 0.0)
		draw_rect(Rect2(dr.position.x + 2.0,dr.position.y + 2.0,3.5,dr.size.y - 4.0),Color(accent,0.92 * sw))
		draw_line(Vector2(dr.position.x + 8.0,dr.end.y - 1.5),Vector2(dr.position.x + 8.0 + (dr.size.x - 16.0) * sw,dr.end.y - 1.5),Color(accent,0.85 * sw),1.6)
	return hw

func glass_plate(rect:Rect2,accent:Color,cut:=9.0,alpha:=0.68):
	var x0 := rect.position.x
	var y0 := rect.position.y
	var x1 := rect.end.x
	var y1 := rect.end.y
	var c := minf(cut,minf(rect.size.x,rect.size.y)*0.32)
	var m := minf(3.0,c*0.35)
	var pts := PackedVector2Array([
		Vector2(x0+m,y0),Vector2(x1-c,y0),Vector2(x1,y0+c),Vector2(x1,y1-m),
		Vector2(x1-m,y1),Vector2(x0+c,y1),Vector2(x0,y1-c),Vector2(x0,y0+m)
	])
	# AAA Obsidian Drop Shadow for crisp depth separation over bright VFX
	var sh_pts := PackedVector2Array()
	for pt in pts: sh_pts.append(pt + Vector2(0.0,3.5))
	draw_colored_polygon(sh_pts,Color(0.008,0.014,0.036,0.42 * clampf(alpha / 0.68,0.0,1.0)))
	var top_col := Color(0.042,0.068,0.145,minf(0.95,alpha * 1.06))
	var bot_col := Color(0.012,0.020,0.056,minf(0.94,alpha * 0.94))
	draw_polygon(pts,PackedColorArray([top_col,top_col,top_col,bot_col,bot_col,bot_col,bot_col,top_col]))
	# Top hairline inner glass specular sheen
	draw_line(Vector2(x0+m+4.0,y0+1.2),Vector2(x1-c-4.0,y0+1.2),Color(1.0,1.0,1.0,0.14 * clampf(alpha / 0.68,0.0,1.0)),1.0,true)
	var k := clampf(alpha/0.68,0.0,1.15)
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed,Color(accent.r,accent.g,accent.b,0.36*k),1.2,true)
	draw_polyline(PackedVector2Array([
		Vector2(x0,minf(y1-c,y0+m+18.0)),pts[7],pts[0],Vector2(minf(x1-c,x0+m+52.0),y0)
	]),Color(accent.r,accent.g,accent.b,0.92*k),1.9,true)
	draw_line(pts[1],pts[2],Color(accent.r,accent.g,accent.b,0.82*k),1.6,true)
	draw_line(pts[5],pts[6],Color(accent.r,accent.g,accent.b,0.52*k),1.4,true)

func key_badge(x:float,y:float,w:float,h:float,words:String,fill:Color,ink:=Color("081320")):
	var r := Rect2(x,y,w,h)
	var c := minf(4.5,h*0.26)
	var pts := PackedVector2Array([
		Vector2(r.position.x+c,r.position.y),Vector2(r.end.x-2,r.position.y),
		Vector2(r.end.x,r.position.y+2),Vector2(r.end.x,r.end.y-c),
		Vector2(r.end.x-c,r.end.y),Vector2(r.position.x+2,r.end.y),
		Vector2(r.position.x,r.end.y-2),Vector2(r.position.x,r.position.y+c)
	])
	draw_colored_polygon(pts,fill)
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed,WHITE*Color(1,1,1,0.45),1.1,true)
	draw_string(font,Vector2(x,y+h-5.0),words,HORIZONTAL_ALIGNMENT_CENTER,w,15,ink)

func meter(x:float,y:float,w:float,h:float,t:float,c:Color,track:=INK,notches:=0,trail:=-1.0):
	var ft := clampf(t,0.0,1.0)
	var sk := minf(4.0,h*0.45)
	var bg := PackedVector2Array([Vector2(x+sk,y),Vector2(x+w+sk,y),Vector2(x+w,y+h),Vector2(x,y+h)])
	var tr := Color(0.05,0.08,0.16,0.82) if track==INK else Color(track.r,track.g,track.b,0.82)
	draw_colored_polygon(bg,tr)
	var rim := bg.duplicate()
	rim.append(bg[0])
	draw_polyline(rim,Color(0.42,0.52,0.72,0.48),1.0,true)
	# AAA Delayed White-Gold Damage Trail behind rapid HP chunks!
	if trail > ft + 0.005:
		var tw := maxf(2.0,w * clampf(trail,0.0,1.0))
		var tg := PackedVector2Array([Vector2(x+sk,y),Vector2(x+tw+sk,y),Vector2(x+tw,y+h),Vector2(x,y+h)])
		draw_colored_polygon(tg,Color(1.0,0.92,0.68,0.86))
	if ft>0.0:
		var fw := maxf(2.0,w*ft)
		var fg := PackedVector2Array([Vector2(x+sk,y),Vector2(x+fw+sk,y),Vector2(x+fw,y+h),Vector2(x,y+h)])
		var hi := c.lightened(0.24)
		var lo := c.darkened(0.16)
		draw_polygon(fg,PackedColorArray([hi,hi,lo,lo]))
		draw_line(Vector2(x+sk,y+0.6),Vector2(x+fw+sk,y+0.6),Color(1,1,1,0.74),1.1,true)
		if ft<0.995 and h>=6.0:
			draw_line(Vector2(x+fw+sk,y-0.6),Vector2(x+fw,y+h+0.6),WHITE,1.8,true)
	if notches>1:
		for n in range(1,notches):
			var nx := x+w*float(n)/float(notches)
			draw_line(Vector2(nx+sk,y),Vector2(nx,y+h),Color(0.02,0.04,0.10,0.74),1.3,true)

func seal_glyph(p:Vector2,kind:String,r:float,c:Color):
	match kind:
		"Sóng":
			draw_arc(p+Vector2(0,r*0.26),r*0.92,PI*1.12,PI*1.88,14,c,1.7,true)
			draw_arc(p+Vector2(0,r*0.30),r*0.54,PI*1.16,PI*1.84,10,c,1.4,true)
			diamond(p.x,p.y+r*0.30,r*0.26,WHITE)
		"Hồi máu":
			var pts := PackedVector2Array()
			for i in 8:
				var a := -PI*0.5+TAU*float(i)/8.0
				var rad := r*(1.05 if i%2==0 else 0.32)
				pts.append(p+Vector2(cos(a),sin(a))*rad)
			draw_colored_polygon(pts,c)
			diamond(p.x,p.y,r*0.24,WHITE)
		"Lửa":
			draw_colored_polygon(PackedVector2Array([
				p+Vector2(0,-r*1.08),p+Vector2(r*0.30,-r*0.26),p+Vector2(r*0.76,-r*0.58),
				p+Vector2(r*0.66,r*0.44),p+Vector2(0,r*0.94),p+Vector2(-r*0.66,r*0.44),
				p+Vector2(-r*0.76,-r*0.58),p+Vector2(-r*0.30,-r*0.26)
			]),c)
			diamond(p.x,p.y+r*0.24,r*0.26,WHITE)
		"Băng":
			for i in 3:
				var a := PI*float(i)/3.0
				var v := Vector2(cos(a),sin(a))*r*0.98
				draw_line(p-v,p+v,c,1.6,true)
			diamond(p.x,p.y,r*0.36,WHITE)
		"Lao":
			draw_colored_polygon(PackedVector2Array([
				p+Vector2(0,-r*1.08),p+Vector2(r*0.80,r*0.56),
				p+Vector2(0,r*0.14),p+Vector2(-r*0.80,r*0.56)
			]),c)
			draw_line(p+Vector2(0,-r*0.92),p+Vector2(0,r*0.86),WHITE,1.3,true)
		_:
			draw_colored_polygon(PackedVector2Array([
				p+Vector2(0,-r*1.12),p+Vector2(r*0.34,r*0.18),
				p+Vector2(0,r*0.52),p+Vector2(-r*0.34,r*0.18)
			]),c)
			draw_line(p+Vector2(-r*0.66,r*0.24),p+Vector2(r*0.66,r*0.24),c,1.6,true)
			draw_line(p+Vector2(0,r*0.50),p+Vector2(0,r*0.98),WHITE,1.5,true)

func onoff(enabled:bool) -> String:
	return "Bật" if enabled else "Tắt"

func options():
	var o:Dictionary = host.profile.fields
	var settings := "F1   Giảm hiệu ứng  "+onoff(o.reduced)+"      F2   Rung  "+onoff(not o.calm and not o.reduced)+"      F3   Âm  "+onoff(o.sound)+"      F4   "+("Thấp" if o.low else "Tiêu chuẩn")
	var menu_key := "X" if pad_hints else "C"
	label(640,625,settings+"      "+menu_key+"   Cài đặt",16,WHITE,true)

func button(action:String,with_mouse:=false) -> String:
	var bindings = host.controls.bindings
	if pad_hints: return bindings.name_for(action,Bindings.PAD)
	var key:String = bindings.name_for(action,Bindings.KEYBOARD)
	if with_mouse and bindings.maps[Bindings.MOUSE].has(action):
		key += " / Chuột "+bindings.name_for(action,Bindings.MOUSE).to_lower()
	return key

func movement() -> String:
	if pad_hints: return "Cần trái"
	return "%s %s %s %s"%[button("forward"),button("left"),button("back"),button("right")]

func echo_key(d) -> String:
	if d.echoes.is_empty() or d.state=="shift" or d.action!="idle" or d.outcome!="": return ""
	return button("echo")

func empty_echo_label(d) -> String:
	if d.training and d.ticks<empty_echo_until:
		return "Chưa có ấn để dùng "+button("echo")
	return "Chưa có ấn"

func echo_tip(d) -> String:
	if d.outcome!="": return ""
	if d.state=="shift": return "Chờ chuyển pha xong để trả ấn." if d.training and not d.echoes.is_empty() else ""
	# The next simulation step decrements counter before consuming the input.
	if d.counter>1 and d.action in ["idle","parry"]:
		var prompt := button("light")+"   Phản kích ngay"
		return prompt if d.echoes.is_empty() else prompt+", không tốn ấn."
	if not d.training: return ""
	if d.action=="echo": return "Đang trả ấn  •  "+d.echo_spec(d.held_echo).title
	if d.echoes.is_empty():
		if d.state=="wind":
			if not d.caught(): return "Đang ở ngoài vùng trúng đòn."
			if d.move in ["ring","landing","snow"]:
				if d.hero.y>0: return "Ở trên cao khi sóng tới để đoạt ấn."
				return button("jump")+"   Nhảy khi thanh đầy một nửa."
			return button("parry")+" khi thanh gần đầy để đoạt ấn."
		return "Phản hoặc né đúng lúc để đoạt ấn."
	if d.parry_open and d.action=="idle" and d.left>=d.ATTACKS.echo[0]: return "Trả ấn ngay để gây thêm 16 sát thương."
	if d.mirrors:
		if d.next_echo()=="breath": return "Trả ấn lửa khi Dấu băng đang báo."
		if d.next_echo()=="snow": return "Trả ấn sóng để phá giáp Nữ Hoàng."
		if d.mirrors.next_mirror()<0: return "Đã vỡ hết trụ. Tia sẽ đi thẳng."
		return "Trả ấn băng để chặn tia phản."
	if d.furnace:
		match d.next_echo():
			"breath": return "Trả ấn lửa để mở lối nguội."
			"landing": return "Trả ấn sóng để phá giáp rồng."
			_: return "Trả ấn khi rồng lấy đà."
	match d.moves[d.next_echo()].kind:
		"circle": return "Giáp đã vỡ. Để dành ấn sóng." if d.state=="break" else "Trả ấn sóng để phá giáp kỵ sĩ."
		"seal": return "Trả ấn để hồi tối đa 14 HP."
		_: return "Trả ấn mạnh hơn khi kỵ sĩ lấy đà."

func seal_age(d) -> int:
	return host.fx.seal_age(d)

func seal_center(i:int) -> Vector2:
	return Vector2(990+90*i,656)

func seal_type(d,id:String) -> String:
	if id in ["prism","frost"]: return "Băng"
	if id=="swoop": return "Lao"
	match d.echo_spec(id).kind:
		"circle": return "Sóng"
		"seal": return "Hồi máu"
		"cone": return "Lửa"
	return "Kiếm"

func seal_role(d,i:int) -> String:
	if i>=d.echoes.size(): return ""
	var next:bool = i==d.echo_index()
	if i==0 and d.echoes.size()==d.echo_cap():
		return "Kế · Sắp mất" if next else "Sắp mất"
	return "Kế tiếp" if next else ""

func seal_flight(d):
	var age := seal_age(d)
	if age<0 or age>22 or host.fx.reduced: return
	var fx = host.fx
	if host.cam.is_position_behind(fx.seal_hand) or host.cam.is_position_behind(fx.seal_mark.global_position): return
	var start:Vector2 = host.cam.unproject_position(fx.seal_hand)
	var end := seal_center(d.echoes.size()-1)
	var bend := Vector2(end.x+28,minf(start.y,end.y)-42)
	var previous := start
	for i in 7:
		var sample := maxi(0,age+i-6)
		var t := clampf((sample-fx.CATCH_TICK)/15.0,0.0,1.0)
		var p := start.lerp(bend,t).lerp(bend.lerp(end,t),t)
		if sample<fx.CATCH_TICK: p = host.cam.unproject_position(fx.seal_point(sample))
		if i>0 and p!=previous:
			draw_line(previous,p,Color(0.03,0.05,0.12,0.12*i),2.8+0.5*i,true)
			draw_line(previous,p,Color(CYAN if age>=fx.CATCH_TICK else GOLD,0.16*i),0.8+0.5*i,true)
		previous = p
	diamond(previous.x,previous.y,10,INK)
	diamond(previous.x,previous.y,7.5,CYAN if age>=fx.CATCH_TICK else GOLD)
	diamond(previous.x,previous.y,3.2,WHITE)

func choice(y:float,key:String,text:String,tint:Color):
	if key!="":
		key_badge(982,y-14,48,18,key,tint)
	label(1038,y,text,12,tint)

func seal_row(d):
	var cap:int = d.echo_cap()
	if d.echoes.is_empty():
		label(1090,687,"DƯ ẢNH",11,GOLD)
		for i in cap:
			var cx := 1158.0+i*22.0
			draw_arc(Vector2(cx,683),5.5,0,TAU,14,Color("5a6b86"),1.1,true)
			diamond(cx,683,3.0,Color("3f4e68"))
		return
	var age := seal_age(d)
	for i in cap:
		var center := seal_center(i)
		var filled:bool = i<d.echoes.size()
		var next:bool = filled and i==d.echo_index()
		var slot := Rect2(center.x-13,642,84,28)
		glass_plate(slot,CYAN if next else (GOLD if filled else BOSS_RAIL),5.0,0.72 if next else 0.46)
		var sock := center+Vector2(0,0)
		draw_arc(sock,8.0,0,TAU,16,Color(CYAN if next else GOLD,0.55 if filled else 0.24),1.1,true)
		if filled:
			var kind := seal_type(d,d.echoes[i])
			var glyph_col := CYAN if next else GOLD
			if kind=="Lửa": glyph_col = RED if not next else CYAN
			elif kind=="Hồi máu": glyph_col = Color("8ef7c8") if not next else CYAN
			seal_glyph(sock,kind,5.8,glyph_col)
			var tint := CYAN if next else WHITE
			var role := seal_role(d,i)
			label(center.x+12,660 if role=="" else 654,kind,11,tint)
			if role!="":
				label(center.x+12,666,role,9,GOLD if i==0 and d.echoes.size()==cap else CYAN)
		else:
			diamond(sock.x,sock.y,3.0,Color("536078"))
			label(center.x+12,660,"Trống",10,Color("9aa5bc"))
		# Brackets follow the incoming seal even when the oldest is queued.
		if filled and i==d.echoes.size()-1 and age>=0 and (host.fx.reduced or age>=21):
			for side in [-1,1]:
				var apex := sock+Vector2(0,side*11)
				for dx in [-4,4]:
					draw_line(apex,apex+Vector2(dx,-side*4),GOLD,1.8,true)

func echo_panel(d):
	var key := echo_key(d)
	var active:bool = not d.echoes.is_empty()
	var counter_on:bool = d.counter>1 and d.action in ["idle","parry"] and d.state!="shift" and d.outcome==""
	if host.live_wide_default:
		# Wave-13 Black Myth: Wukong — hide completely when empty!
		if not active and not counter_on and not (d.training and d.ticks < empty_echo_until):
			return
		var bar_e := Rect2(944,610,308,24)
		draw_rect(bar_e,Color(0.02,0.03,0.07,0.72))
		var e_acc := CYAN if (key!="" or counter_on) else GOLD
		draw_rect(Rect2(bar_e.position.x,bar_e.position.y + 3.0,2.5,bar_e.size.y - 6.0),e_acc)
		if counter_on and active:
			label(bar_e.position.x + 12.0,bar_e.position.y + 16.0,"%s Phản kích · Giữ ấn  |  %s Trả ấn"%[button("light"),key if key!="" else "Chờ"],10,CYAN if key!="" else GOLD)
		elif not active:
			label(bar_e.position.x + 12.0,bar_e.position.y + 16.0,empty_echo_label(d),10,Color("e5decf"))
		else:
			var nid:String = d.next_echo()
			seal_glyph(Vector2(bar_e.position.x + 16.0,bar_e.position.y + 12.0),seal_type(d,nid),5.0,CYAN)
			var tail_e := ("  [%s] Trả ấn" % key) if key != "" else ""
			label(bar_e.position.x + 28.0,bar_e.position.y + 16.0,d.echo_spec(nid).title + tail_e,10,CYAN if key!="" else WHITE)
		return
	if not active and not counter_on and not (d.training and d.ticks<empty_echo_until):
		# Ultra-compact minimal status pill when empty (frees bottom-right 3D viewport!)
		glass_plate(Rect2(1078,668,184,36),BOSS_RAIL,6.0,0.56)
		seal_row(d)
		return
	glass_plate(Rect2(970,636,292,68),CYAN if (key!="" or counter_on) else (GOLD if active else BOSS_RAIL),8.0,0.68)
	seal_row(d)
	if counter_on and active:
		var title:String = d.echo_spec(d.next_echo()).title
		choice(684,button("light"),"Phản kích · Giữ ấn",GOLD)
		if key!="":
			choice(699,key,"Trả ấn · "+title,CYAN)
		else:
			label(982,699,"Chờ hạ kiếm · "+title,11,Color("c2c8da"))
		return
	if not active:
		label(982,688,empty_echo_label(d),12,Color("e5decfe6"))
	else:
		var next_id:String = d.next_echo()
		seal_glyph(Vector2(988,684),seal_type(d,next_id),5.2,CYAN)
		label(999,688,d.echo_spec(next_id).title,12,CYAN)
		if key!="":
			key_badge(1162,674,38,18,key,CYAN,Color("071724"))
			label(1206,688,"Trả ấn",12,WHITE)
	var tip := echo_tip(d)
	if tip=="" and d.echoes.size()==d.echo_cap(): tip = "Đầy ấn (mất ấn đầu nếu đoạt thêm)."
	if tip!="": label(982,701,tip.substr(0,44),10,CYAN)

func boss_hint(d) -> String:
	if d.outcome!="": return ""
	if d.furnace and d.furnace.hot(d.ground(d.hero),d.HERO_RADIUS):
		var is_storm:bool = d.encounter.map_theme in [3,6]
		if d.furnace.burning>0: return ("RỜI BÃO TUYẾT LÔI" if d.encounter.map_theme==6 else "RỜI VÙNG LÔI") if is_storm else "RỜI DUNG NHAM"
		if not d.caught(): return "RỜI MÚI KẺ VẠCH"
	if d.state!="wind": return ""
	if not d.caught(): return "NGOÀI TẦM"
	if d.move in ["ring","landing","snow"]: return "SÓNG SÁT ĐẤT" if d.hero.y>0 else "NHẢY HOẶC NÉ"
	return "CÓ THỂ TRÚNG TRÊN KHÔNG" if d.hero.y>0 else "PHẢN HOẶC NÉ"

func boss_panel(d):
	var phase2:bool = d.phase>1
	var crest_col := RED if phase2 else GOLD
	var sh_o := Vector2(sin(host.time * 58.0) * boss_bar_shake * 3.8,cos(host.time * 47.0) * boss_bar_shake * 2.2) if boss_bar_shake > 0.01 else Vector2.ZERO
	if host.live_wide_default:
		# Wave-13 Black Myth: Wukong Frameless Top-Center Ink Boss Vitality Bar
		var bw := 500.0
		var bx := 640.0 - bw * 0.5 + sh_o.x
		var by := 38.0 + sh_o.y
		var hp_r:float = clampf(float(d.bhp) / float(maxi(1,d.max_bhp)),0.0,1.0)
		var st_r:float = clampf(float(d.stagger) / 100.0,0.0,1.0)
		# Crisp drop-shadow title & phase Roman emblem directly above bar (no box!)
		var ph_s := "II" if phase2 else "I"
		var ttl := "%s  ·  %s" % [ph_s,d.encounter.title.to_upper()]
		draw_rect(Rect2(bx - 2.0,by - 22.0,bw + 4.0,20.0),Color(0.015,0.02,0.05,0.34))
		label(bx + 1.0,by - 7.0,ttl,13,Color(0.0,0.0,0.0,0.88))
		label(bx,by - 8.0,ttl,13,Color("ffe7be") if not phase2 else Color("ffb0a6"))
		var hp_num := "%d / %d" % [d.bhp,d.max_bhp]
		label(bx + bw - 36.0 + 1.0,by - 7.0,hp_num,9,Color(0.0,0.0,0.0,0.88),true)
		label(bx + bw - 36.0,by - 8.0,hp_num,9,Color("f0f4fc"),true)
		# Tapered ink track + subtle gold rim + delayed white-gold damage trail
		draw_rect(Rect2(bx - 1.0,by - 1.0,bw + 2.0,9.5),Color(0.03,0.03,0.06,0.78))
		if boss_hp_trail > hp_r + 0.002:
			draw_rect(Rect2(bx,by,bw * boss_hp_trail,7.5),Color(0.98,0.88,0.68,0.78))
		draw_rect(Rect2(bx,by,bw * hp_r,7.5),Color("c4282e") if not phase2 else Color("e62242"))
		draw_rect(Rect2(bx,by,bw * hp_r,2.0),Color(1.0,0.72,0.58,0.38))
		draw_rect(Rect2(bx - 1.0,by - 1.0,bw + 2.0,9.5),Color(GOLD,0.36 if not phase2 else 0.56),false,1.0)
		diamond(bx - 4.0,by + 3.75,3.2,crest_col)
		diamond(bx + bw + 4.0,by + 3.75,3.2,crest_col)
		if not phase2:
			diamond(bx + bw * 0.5,by + 3.75,2.6,GOLD)
		# Ultra-thin golden Posture/Stagger bar directly beneath
		draw_rect(Rect2(bx,by + 10.5,bw,3.0),Color(0.05,0.05,0.09,0.72))
		draw_rect(Rect2(bx,by + 10.5,bw * st_r,3.0),Color(GOLD,0.92))
		# Compact frameless status tags tucked cleanly to the right of the Boss bar
		var sx_tag := bx + bw + 16.0
		if host.tower.active:
			var fi_w:Dictionary = host.tower.current_floor_info()
			var t_col_w := Color("d67cff") if host.tower.endless else GOLD
			var t_lbl := "T%d/VT" % int(fi_w.floor) if host.tower.endless else "THÁP %d/%d" % [int(fi_w.floor),host.tower.FLOORS.size()]
			draw_rect(Rect2(sx_tag,by - 4.0,78.0,18.0),Color(0.04,0.05,0.10,0.58))
			draw_rect(Rect2(sx_tag,by - 4.0,2.2,18.0),t_col_w)
			label(sx_tag + 41.0,by + 9.0,t_lbl,9,t_col_w,true)
			sx_tag += 84.0
		if host.squad.boss_aura != "" and host.squad.ELEM_META.has(host.squad.boss_aura):
			var em_w:Dictionary = host.squad.ELEM_META[host.squad.boss_aura]
			var ec_w := Color(em_w.color)
			draw_rect(Rect2(sx_tag,by - 4.0,74.0,18.0),Color(0.04,0.05,0.10,0.58))
			draw_rect(Rect2(sx_tag,by - 4.0,2.2,18.0),ec_w)
			label(sx_tag + 38.0,by + 9.0,"ẤN " + String(em_w.name),9,ec_w,true)
			sx_tag += 80.0
		if host.squad.is_shredded():
			draw_rect(Rect2(sx_tag,by - 4.0,76.0,18.0),Color(0.04,0.05,0.10,0.58))
			draw_rect(Rect2(sx_tag,by - 4.0,2.2,18.0),CYAN)
			label(sx_tag + 39.0,by + 9.0,"GIÁP -25%",9,CYAN,true)
		# Sleek frameless telegraph ribbon centered right below posture bar (Wave-16E: Gold Parry Window + ⚡ PHẢN NGAY!)
		var hint_w := boss_hint(d)
		if hint_w != "":
			var wave_w:bool = d.move in ["ring","landing","snow"]
			var burning_w:bool = d.furnace != null and d.furnace.burning > 0
			var can_parry_w:bool = (not burning_w) and d.state == "wind" and d.moves.has(d.move) and d.moves[d.move].kind != "circle"
			var p_win_w := 13 if d.assist else 9
			var parry_now_w:bool = can_parry_w and d.left <= p_win_w
			var col_w := GOLD if (wave_w or parry_now_w) else RED
			var burn_lbl_w := "Bão tuyết lôi" if d.encounter.map_theme==6 else ("Trường lôi" if d.encounter.map_theme==3 else "Dung nham")
			var mv_w = d.moves.get(d.move,null)
			var m_ttl_w:String = burn_lbl_w if burning_w else (String(mv_w.title) if mv_w != null else "CÔNG KÍCH")
			var prog_w:float = float(d.furnace.burning) / float(d.furnace.BURN_TICKS) if burning_w else 1.0 - float(d.left) / float(maxi(1,d.duration))
			var rib_r := Rect2(450,by + 19.0,380,27)
			draw_rect(rib_r,Color(0.14,0.10,0.02,0.82) if parry_now_w else Color(0.02,0.02,0.05,0.66))
			if parry_now_w:
				draw_rect(rib_r,Color(GOLD,0.92),false,1.5)
			# Crisp 6px bottom timing track with unmistakable Gold Perfect-Parry Target Zone
			var trk_y := by + 40.0
			draw_rect(Rect2(450,trk_y,380.0,6.0),Color(0.05,0.06,0.10,0.92))
			if can_parry_w:
				var p_zone_w := clampf(float(p_win_w) / float(maxi(1,d.duration)),0.14,0.42) * 380.0
				var pz_x := 830.0 - p_zone_w
				draw_rect(Rect2(pz_x,trk_y,p_zone_w,6.0),Color(1.0,0.84,0.26,0.95 if parry_now_w else 0.58))
				draw_rect(Rect2(pz_x - 1.0,trk_y - 1.5,2.0,9.0),Color("fff4cc"))
			draw_rect(Rect2(450,trk_y + 1.0,380.0 * clampf(prog_w,0.0,1.0),4.0),Color("fff4cc") if parry_now_w else col_w)
			var msg_w := ("%s  ·  ⚡ PHẢN NGAY! [%s]" % [m_ttl_w.to_upper(),"LB" if pad_hints else "K/RMB"]) if parry_now_w else ("%s  ·  %s" % [m_ttl_w.to_upper(),hint_w])
			label(640,by + 34.0,msg_w,11,Color("fff4cc") if parry_now_w else col_w,true)
		elif d.state in ["break","shift"]:
			var acc_w := CYAN if d.state=="break" else GOLD
			var st_w := "VỠ GIÁP  ×1.4" if d.state=="break" else "CHUYỂN PHA  ·  MIỄN SÁT THƯƠNG"
			if d.furnace and d.state=="shift": st_w = "GIÓ ĐẢO CHIỀU  ·  MIỄN SÁT THƯƠNG"
			if d.mirrors and d.state=="shift": st_w = "GƯƠNG XOAY  ·  MIỄN SÁT THƯƠNG"
			draw_rect(Rect2(470,by + 19.0,340,21),Color(0.02,0.03,0.06,0.56))
			label(640,by + 34.0,st_w,11,acc_w,true)
		return
	var hdr_r := Rect2(BOSS_HEADER.position + sh_o,BOSS_HEADER.size)
	glass_plate(hdr_r,RED if boss_bar_shake > 0.25 else crest_col,7.0,0.72)
	var cp := Vector2(36,31) + sh_o
	draw_arc(cp,12.5,0,TAU,22,Color(crest_col,0.52),1.2,true)
	diamond(cp.x,cp.y,10.2,crest_col)
	diamond(cp.x,cp.y,8.2,Color("0b1224"))
	label(cp.x,cp.y+5.0,"I" if d.phase==1 else "II",12,crest_col,true)
	var t_sz:int = 13
	while t_sz>9 and font.get_string_size(d.encounter.title,HORIZONTAL_ALIGNMENT_LEFT,-1,t_sz).x>132.0:
		t_sz -= 1
	label(122+sh_o.x,36+sh_o.y,d.encounter.title,t_sz,GOLD,true)
	var x := BOSS_TRACK.position.x + sh_o.x
	var w := BOSS_TRACK.size.x
	var hp_ratio:float = float(d.bhp)/float(maxi(1,d.max_bhp))
	meter(x,21+sh_o.y,w,8.5,hp_ratio,Color("f45d4c") if not phase2 else Color("ff3b52"),BOSS_RAIL,4,boss_hp_trail)
	# Crisp Phase-II threshold gold marker at 50% HP
	if not phase2:
		diamond(x + w * 0.5 + 2.0,21.0 + sh_o.y,2.8,GOLD)
	meter(x,34+sh_o.y,w,3.8,float(d.stagger)/100.0,GOLD,BOSS_RAIL)
	label(x + w - 2.0,45+sh_o.y,"%d / %d" % [d.bhp,d.max_bhp],8,Color("d4e2f8"),true)
	# Wave-2 Elemental Aura & Armor Shred badge + Wave-3 Eclipse Tower Floor tag!
	if host.live_wide_default:
		var bx_extra := 438.0
		if host.tower.active:
			var fi:Dictionary = host.tower.current_floor_info()
			var is_endless:bool = host.tower.endless
			var t_col := Color("d67cff") if is_endless else GOLD
			glass_plate(Rect2(bx_extra,14,146,34),t_col,6.0,0.78)
			label(bx_extra + 73.0,28,"THÁP VÔ TẬN" if is_endless else "THÁP NHẬT THỰC",9,t_col,true)
			var f_txt := "TẦNG %d · ×%.1f HP" % [int(fi.floor),host.tower.boss_hp_scale()] if is_endless else "TẦNG %d / %d" % [int(fi.floor),host.tower.FLOORS.size()]
			label(bx_extra + 73.0,42,f_txt,10,WHITE,true)
			bx_extra += 154.0
		if host.squad.boss_aura != "" and host.squad.ELEM_META.has(host.squad.boss_aura):
			var em:Dictionary = host.squad.ELEM_META[host.squad.boss_aura]
			var ecol:Color = Color(em.color)
			glass_plate(Rect2(bx_extra,14,126,34),ecol,6.0,0.78)
			label(bx_extra + 63.0,30,"ẤN " + String(em.name),11,ecol,true)
			meter(bx_extra + 10.0,38,106.0,4.0,clampf(host.squad.boss_aura_t / host.squad.boss_aura_max,0.0,1.0),ecol,BOSS_RAIL)
			bx_extra += 134.0
		if host.squad.is_shredded():
			glass_plate(Rect2(bx_extra,14,122,34),CYAN,6.0,0.78)
			label(bx_extra + 61.0,30,"PHÁ GIÁP -25%",10,CYAN,true)
			meter(bx_extra + 10.0,38,102.0,4.0,clampf(host.squad.shred_t / 6.5,0.0,1.0),CYAN,BOSS_RAIL)
	var hint := boss_hint(d)
	if hint!="":
		var wave:bool = d.move in ["ring","landing","snow"]
		var color := GOLD if wave else RED
		glass_plate(BOSS_CUE,color,6.0,0.74)
		var burning:bool = d.furnace!=null and d.furnace.burning>0
		var burn_lbl := "Bão tuyết lôi" if d.encounter.map_theme==6 else ("Trường lôi" if d.encounter.map_theme==3 else "Dung nham")
		var mv_obj = d.moves.get(d.move,null)
		var m_title:String = burn_lbl if burning else (String(mv_obj.title) if mv_obj != null else "CÔNG KÍCH")
		var m_sz:int = 13
		while m_sz>10 and font.get_string_size(m_title,HORIZONTAL_ALIGNMENT_LEFT,-1,m_sz).x>142.0:
			m_sz -= 1
		label(100,72,m_title,m_sz,WHITE,true)
		diamond(180,68,3.6,color)
		label(x+w*0.5,69,hint,12,color,true)
		var progress:float = float(d.furnace.burning)/float(d.furnace.BURN_TICKS) if burning else 1.0-float(d.left)/float(d.duration)
		meter(x,BOSS_TRACK.position.y,w,BOSS_TRACK.size.y,progress,color,Color("3c465f"))
		if lesson and not returned and d.echoes.is_empty() and d.caught():
			var window:float = w*float(13 if d.assist else 9)/float(d.duration)
			draw_rect(Rect2(x+w-window,73,window,9),CYAN,false,1.8)
		if wave: diamond(x+w*0.5,BOSS_TRACK.end.y+3,2.6,WHITE)
	elif d.state in ["break","shift"]:
		var accent := CYAN if d.state=="break" else GOLD
		glass_plate(BOSS_CUE,accent,6.0,0.72)
		var status := "VỠ GIÁP   ×1.4" if d.state=="break" else "NHẬT THỰC  /  Miễn sát thương"
		if d.furnace and d.state=="shift": status = "GIÓ ĐẢO CHIỀU  /  Miễn sát thương"
		if d.mirrors and d.state=="shift": status = "GƯƠNG XOAY  /  Miễn sát thương"
		diamond(48,68,3.5,accent)
		diamond(402,68,3.5,accent)
		label(224,73,status,14,accent,true)

func lesson_lines(d) -> Array:
	var exit_keys := "Start rồi Back" if pad_hints else "Esc rồi M"
	if returned:
		return ["ĐÃ TRẢ ẤN","Thử phản kích rồi trả ấn lần nữa.",exit_keys+"   Về sảnh để khiêu chiến."]
	if d.action=="echo":
		return ["TRẢ ẤN","Đang trả "+d.echo_spec(d.held_echo).title+".","Nếu bị ngắt, hãy đoạt ấn mới."]
	if not d.echoes.is_empty():
		var use := button("echo")+"   Trả ấn khi nút sáng."
		if d.state=="shift": use = "Chờ chuyển pha xong để trả ấn."
		var follow := "Giữ ấn đến lúc đối thủ lấy đà."
		if d.counter>1 and d.action in ["idle","parry"]:
			follow = button("light")+"   Phản kích vẫn giữ ấn."
		return ["02    TRẢ ẤN",use,follow]
	var parry := button("parry")
	if d.state=="wind":
		if not d.caught():
			return ["01    ĐOẠT ẤN","Bạn đã ra ngoài đường kiếm.","Đón nhát kế tiếp ở gần Kỵ Sĩ."]
		if d.action=="parry":
			return ["01    ĐOẠT ẤN","Đã vào thế phản.","Nếu trượt, thử lại ở nhát kế."]
		if d.action=="idle" and d.parry_cd<=1 and d.left<=(13 if d.assist else 9):
			return ["01    ĐOẠT ẤN",parry+"   Phản ngay!","Bấm một lần, không cần giữ."]
	if d.state=="recover" and d.hits>0:
		return ["01    ĐOẠT ẤN","Chờ nhát sau rồi thử lại.","Bạn luôn còn ít nhất 1 HP."]
	return ["01    ĐOẠT ẤN","Nhìn thanh báo dưới tên Kỵ Sĩ.",parry+"   Phản khi thanh vào ô cuối."]

func lesson_panel(d):
	var lines := lesson_lines(d)
	var color := CYAN if returned else GOLD
	glass_plate(Rect2(898,49,362,114),color,9.0,0.72)
	diamond(920,74,6,color)
	label(938,80,lines[0],17,color)
	label(918,113,lines[1],18,WHITE)
	label(918,141,lines[2],17,CYAN)

func art_hint(d) -> String:
	var light:String = "Phản kích" if d.counter>0 else d.art_name("comet")+"  %d"%d.WeaponSpec.COST.comet
	return "%s   %s        •        %s   %s  %d"%[button("light"),light,button("heavy"),d.art_name("tide"),d.WeaponSpec.COST.tide]

func player_panel(d):
	if host.live_wide_default:
		# Wave-13 Black Myth: Wukong Bottom-Left Eclipse Gourd + Triple Frameless Ink Bars!
		var h_sh_w := Vector2(sin(host.time * 62.0) * hero_bar_shake * 3.2,cos(host.time * 48.0) * hero_bar_shake * 1.8) if hero_bar_shake > 0.01 else Vector2.ZERO
		if d.ticks < damage_until and damage_source != "":
			var rem_w:int = damage_until - d.ticks
			var fade_w:float = 1.0 if host.fx.reduced else clampf(float(rem_w) / 18.0,0.0,1.0)
			draw_rect(Rect2(24,620,248,22),Color(0.06,0.01,0.02,0.58 * fade_w))
			draw_rect(Rect2(24,620,2.5,22),Color(RED,fade_w))
			label(34,635,"%s · %s" % [source_title(d,damage_source),damage_text],10,Color(RED,fade_w))
		# Soft tapered dark ink vignette behind bottom-left vitality cluster
		for gi in 10:
			var t_l := 1.0 - float(gi) / 9.0
			draw_rect(Rect2(float(gi) * 32.0,634.0,32.0,86.0),Color(0.012,0.018,0.04,0.58 * t_l))
		# Refined Eclipse Gourd / Crest Medallion
		var gc := Vector2(42.0,670.0) + h_sh_w
		var ult_rdy_p:bool = d.energy >= 100
		var hp_rat:float = clampf(float(d.hp) / 100.0,0.0,1.0)
		draw_circle(gc,18.0,Color(0.03,0.04,0.09,0.88))
		draw_arc(gc,18.5,0.0,TAU,24,Color(GOLD,0.85 if ult_rdy_p else 0.42),1.5,true)
		draw_arc(gc,15.0,-PI * 0.5,-PI * 0.5 + TAU * hp_rat,22,Color("e6eef8") if d.hp > 30 else RED,2.4,true)
		label(gc.x,gc.y + 4.0,str(d.hp),11,WHITE if d.hp > 30 else RED,true)
		# Stacked Frameless Triple Bars (HP, Q Energy, Dash Stamina)
		var bx_p := 70.0 + h_sh_w.x
		var hp_w := 210.0
		var hp_y := 656.0 + h_sh_w.y
		draw_rect(Rect2(bx_p - 1.0,hp_y - 1.0,hp_w + 2.0,9.0),Color(0.03,0.04,0.08,0.78))
		if hero_hp_trail > hp_rat + 0.002:
			draw_rect(Rect2(bx_p,hp_y,hp_w * hero_hp_trail,7.0),Color(0.95,0.36,0.32,0.78))
		draw_rect(Rect2(bx_p,hp_y,hp_w * hp_rat,7.0),Color("ece8de") if d.hp > 30 else Color("ff3b4a"))
		draw_rect(Rect2(bx_p - 1.0,hp_y - 1.0,hp_w + 2.0,9.0),Color(GOLD,0.28),false,0.9)
		var h_lbl := String(d.HeroSpec.NAMES[clampi(d.hero_id,0,d.HeroSpec.COUNT - 1)]).to_upper()
		if d.training: h_lbl = "LUYỆN TẬP"
		label(bx_p,hp_y - 5.0,h_lbl,9,Color(GOLD,0.88))
		label(bx_p + hp_w - 22.0,hp_y - 5.0,"%.1fs" % (float(d.ticks) / 60.0),8,Color("b8c4da"),true)
		# Q Energy / Mana Bar (168x4.5px)
		var en_w := 168.0
		var en_y := 669.0 + h_sh_w.y
		var en_r := clampf(float(d.energy) / 100.0,0.0,1.0)
		draw_rect(Rect2(bx_p - 1.0,en_y - 1.0,en_w + 2.0,6.5),Color(0.03,0.04,0.08,0.76))
		draw_rect(Rect2(bx_p,en_y,en_w * en_r,4.5),Color("fff0a0") if ult_rdy_p else Color("49d6e8"))
		for cost_w in d.WeaponSpec.COST.values():
			var tx_w := bx_p + en_w * (float(cost_w) / 100.0)
			draw_line(Vector2(tx_w,en_y - 1.0),Vector2(tx_w,en_y + 5.5),Color(WHITE,0.55 if cost_w <= d.energy else 0.18),1.0)
		# Dash / Stamina 2-Segment Gold Bar (128x3.5px)
		var st_y := 679.0 + h_sh_w.y
		var max_chg:int = 2 if d.agile_combat else 1
		var d_chg_w:int = d.dash_charges if d.agile_combat else (1 if d.dash_cd <= 0 else 0)
		var seg_w := (128.0 - float(max_chg - 1) * 4.0) / float(max_chg)
		for sc_i in max_chg:
			var sx_i := bx_p + float(sc_i) * (seg_w + 4.0)
			draw_rect(Rect2(sx_i,st_y,seg_w,3.5),Color(0.05,0.06,0.10,0.72))
			if sc_i < d_chg_w:
				draw_rect(Rect2(sx_i,st_y,seg_w,3.5),Color(GOLD,0.92))
		diamond(bx_p + 140.0,st_y + 1.8,2.6,CYAN if d.locked else Color("56627c"))
		label(bx_p + 162.0,st_y + 5.0,"Khóa" if d.locked else "Tự do",8,CYAN if d.locked else Color("98a8c0"),true)
		if d.drill != "" and not lesson and not d.guard and d.state != "wind":
			draw_rect(Rect2(470,612,340,22),Color(0.02,0.03,0.06,0.58))
			label(640,627,"Tập %s  ·  %s Đổi chiêu" % [d.moves[d.drill].title,"Start" if pad_hints else "Esc"],10,GOLD,true)
		return
	if d.ticks<damage_until and damage_source!="":
		var rem:int = damage_until-d.ticks
		var fade:float = 1.0 if host.fx.reduced else clampf(float(rem)/18.0,0.0,1.0)
		var top := 574 if d.skills.active!=[0,0] else 598
		glass_plate(Rect2(18,top,236,42),RED,6.0,0.72*fade)
		label(30,top+17,source_title(d,damage_source),13,Color(RED,fade))
		label(30,top+34,damage_text,12,Color(WHITE,fade))
	for i in 2:
		var id:int = d.skills.active[i]
		if id==0: continue
		var key:String = host.controls.bindings.skill_label(pad_hints,i)
		var ready:bool = d.action=="idle" and d.skills.reason(d,id)==""
		var x := 18+i*120
		glass_plate(Rect2(x,618,116,24),CYAN if ready else BOSS_RAIL,5.0,0.68 if ready else 0.46)
		label(x+58,634,key+" "+d.SkillSpec.NAMES[id],11,CYAN if ready else Color("adb7cc"),true)
	var ult_ready:bool = d.energy>=100
	var h_sh := Vector2(sin(host.time * 62.0) * hero_bar_shake * 3.5,cos(host.time * 48.0) * hero_bar_shake * 2.0) if hero_bar_shake > 0.01 else Vector2.ZERO
	glass_plate(Rect2(Vector2(18,646) + h_sh,Vector2(236,58)),RED if hero_bar_shake > 0.25 else (GOLD if ult_ready else CYAN),8.0,0.74)
	var mode:String = "LUYỆN TẬP" if d.training else ("TRỢ LỰC" if d.assist else String(d.HeroSpec.NAMES[clampi(d.hero_id,0,d.HeroSpec.COUNT-1)]).to_upper())
	label(28+h_sh.x,663+h_sh.y,mode,11,GOLD if not d.training else CYAN)
	label(138+h_sh.x,663+h_sh.y,str(d.hp)+"/100",13,WHITE if d.hp>30 else RED)
	label(224+h_sh.x,663+h_sh.y,"%.1fs" % (float(d.ticks)/60.0),11,GOLD,true)
	meter(28+h_sh.x,670+h_sh.y,216,7.5,float(d.hp)/100.0,CYAN if d.hp>30 else RED,BOSS_RAIL,4,hero_hp_trail)
	meter(28+h_sh.x,682+h_sh.y,216,4.0,float(d.energy)/100.0,GOLD if not ult_ready else Color("fff2a8"),BOSS_RAIL)
	if ult_ready:
		var u_pls := 0.55 + 0.45 * sin(host.time * 10.0)
		draw_rect(Rect2(27,681,218,6),Color(GOLD,0.58 * u_pls),false,1.5)
	for cost in d.WeaponSpec.COST.values():
		var cx:float = 28.0+2.16*float(cost)
		draw_line(Vector2(cx,679),Vector2(cx-1.2,686),WHITE if cost<=d.energy else Color("77839c"),1.3,true)
	# Compact bottom micro-bar: 2 Flash-Step Dash pips + Q Status + Lock status
	label(28,698,"NÉ",9,Color("9aa8c4"))
	var d_chg:int = d.dash_charges if d.agile_combat else (1 if d.dash_cd<=0 else 0)
	for dc_i in (2 if d.agile_combat else 1):
		diamond(52.0+float(dc_i)*12.0,694,3.8,CYAN if dc_i<d_chg else Color("3c4760"))
	if ult_ready:
		label(116,698,"[Q] 100%",10,GOLD,true)
	else:
		label(116,698,"Q "+str(d.energy)+"%",10,Color("d8d0c4"),true)
	diamond(180,694,3.0,CYAN if d.locked else BOSS_RAIL)
	label(218,698,"Khóa" if d.locked else "Tự do",10,CYAN if d.locked else GOLD,true)
	if d.drill!="" and not lesson and not d.guard and d.state!="wind":
		glass_plate(Rect2(468,610,344,24),GOLD,5.0,0.58)
		label(640,626,"Tập "+d.moves[d.drill].title+"  •  "+("Start" if pad_hints else "Esc")+" Đổi chiêu",11,GOLD,true)

func lock_reticle(d,p:Vector2):
	var spin:float = 0.0 if host.fx.reduced else float(d.ticks)*0.022
	var winding:bool = d.state=="wind" and d.outcome==""
	var p_win_r := 13 if d.assist else 9
	var can_p_r:bool = winding and d.moves.has(d.move) and d.moves[d.move].kind != "circle"
	var parry_now_r:bool = can_p_r and d.left <= p_win_r
	var col := GOLD if parry_now_r else (RED if winding else CYAN)
	for i in 4:
		var a := spin+PI*0.5*float(i)+0.22
		draw_arc(p,12.5,a,a+PI*0.5-0.44,10,Color(GOLD if parry_now_r else WHITE,0.88 if parry_now_r else 0.78),1.6 if parry_now_r else 1.4,true)
		var dir := Vector2(cos(spin+PI*0.5*float(i)),sin(spin+PI*0.5*float(i)))
		draw_line(p+dir*8.5,p+dir*15.5,Color(col,0.92),1.5 if parry_now_r else 1.3,true)
	if winding and not host.fx.reduced:
		var prog_r := clampf(1.0 - float(d.left) / float(maxi(1,d.duration)),0.0,1.0)
		draw_arc(p,18.5,-PI * 0.5,-PI * 0.5 + TAU * prog_r,24,Color(GOLD if parry_now_r else RED,0.92),2.4 if parry_now_r else 1.8,true)
		if parry_now_r:
			# Wave-16E: Iconic Sekiro/WuWa Golden 4-Point Cross-Star Parry Glint right on boss center!
			draw_arc(p,22.5,0.0,TAU,24,Color(GOLD,0.72),1.6,true)
			var gl_h := 46.0
			var gl_v := 28.0
			draw_colored_polygon(PackedVector2Array([p + Vector2(-gl_h,0.0),p + Vector2(0.0,-4.5),p + Vector2(gl_h,0.0),p + Vector2(0.0,4.5)]),Color(1.0,0.86,0.28,0.92))
			draw_colored_polygon(PackedVector2Array([p + Vector2(0.0,-gl_v),p + Vector2(3.8,0.0),p + Vector2(0.0,gl_v),p + Vector2(-3.8,0.0)]),Color(1.0,0.90,0.42,0.92))
			draw_circle(p,6.5,Color(1.0,0.98,0.82,0.96))
	diamond(p.x,p.y,4.2,INK)
	diamond(p.x,p.y,2.8,GOLD if d.state!="break" else CYAN)

func callout_banner():
	var life := clampf(timer/0.81,0.0,1.0)
	var alpha := 1.0 if host.fx.reduced else clampf(sin(minf(1.0,life*1.35)*PI*0.5),0.0,1.0)
	var lift:float = 0.0 if host.fx.reduced else (1.0-smoothstep(0.55,1.0,life))*3.0-(1.0-alpha)*5.0
	var width := font.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+34.0
	var y := (548.0 if voice_timer>0.05 else 586.0)+lift
	var accent := GOLD if note.contains("Vỡ giáp") or note.contains("Tận nhật") else CYAN
	glass_plate(Rect2(640.0-width*0.5,y,width,28.0),accent,6.0,0.72*alpha)
	var wing := 24.0*alpha
	draw_line(Vector2(640.0-width*0.5-wing,y+14.0),Vector2(640.0-width*0.5-3.0,y+14.0),Color(accent,0.60*alpha),1.2,true)
	draw_line(Vector2(640.0+width*0.5+3.0,y+14.0),Vector2(640.0+width*0.5+wing,y+14.0),Color(accent,0.60*alpha),1.2,true)
	diamond(640.0-width*0.5-3.0,y+14.0,2.6,Color(accent,0.85*alpha))
	diamond(640.0+width*0.5+3.0,y+14.0,2.6,Color(accent,0.85*alpha))
	label(640.0,y+20.0,note,16,Color(accent if accent==GOLD else WHITE,alpha),true)

func anime_screen_fx(d):
	if host.fx.reduced or host.profile.fields.low: return
	var power := 0.0
	var tint := WHITE
	if d.action=="dash":
		power = 0.82
		tint = CYAN
	elif d.action=="totality":
		var qt:int = d.ATTACKS.totality[0]-d.left
		power = 1.0 if (qt>=15 and qt<=23) else 0.58
		tint = CYAN if qt<18 else Color("c5f8ff")
	elif d.action in ["comet","tide","echo"] or d.TechniqueSpec.is_tech_action(d.action):
		power = 0.68 if d.TechniqueSpec.is_tech_action(d.action) else 0.56
		tint = GOLD if d.action in ["echo","tech_star","tech_aegis"] else (RED if d.action=="tech_pierce" else CYAN)
	elif d.state=="wind" and d.move in ["swoop","lance"] and d.left<=12:
		power = (1.0-float(d.left)/12.0)*0.72
		tint = GOLD if d.furnace else RED
	if power>0.02:
		var c := Vector2(640.0,360.0)
		var spin:float = float(int(d.ticks/2))*0.618
		for i in 32:
			var ang:float = TAU*(float(i)/32.0)+sin(float(i)*3.7+spin)*0.042
			var el := Vector2(cos(ang),sin(ang))
			var reach:float = 0.81+0.10*absf(sin(float(i)*2.3+spin))
			var p_in := c+Vector2(el.x*640.0*reach,el.y*360.0*reach)
			var p_out := c+Vector2(el.x*760.0,el.y*440.0)
			var nrm := Vector2(-el.y,el.x)*3.4
			draw_colored_polygon(PackedVector2Array([p_in,p_out+nrm*1.35,p_out-nrm*1.35]),Color(0.03,0.05,0.12,0.22*power))
			draw_colored_polygon(PackedVector2Array([p_in,p_out+nrm*0.65,p_out-nrm*0.65]),Color(tint.r,tint.g,tint.b,0.27*power))
	var qt_cut:bool = d.action=="totality" and (d.ATTACKS.totality[0]-d.left) in [18,19,20]
	if d.freeze>0 or qt_cut:
		var ca := Color(0.30,0.96,1.0,0.32)
		var cb := Color(1.0,0.34,0.62,0.28)
		for sx in [-1.0,1.0]:
			for sy in [-1.0,1.0]:
				var corner := Vector2(640.0+sx*624.0,360.0+sy*344.0)
				var h_end := corner+Vector2(-sx*44.0,0.0)
				var v_end := corner+Vector2(0.0,-sy*34.0)
				draw_line(corner+Vector2(-2.2,0),h_end+Vector2(-2.2,0),ca,1.6,true)
				draw_line(corner+Vector2(2.2,0),h_end+Vector2(2.2,0),cb,1.6,true)
				draw_line(corner+Vector2(0,-2.0),v_end+Vector2(0,-2.0),ca,1.6,true)
				draw_line(corner+Vector2(0,2.0),v_end+Vector2(0,2.0),cb,1.6,true)

func next_step() -> String:
	var progress:int = host.profile.cleared()
	if progress==0: return ""
	var selected:String = host.duel.encounter.id
	if progress==3: return "B    Trang bị Phá kính để phá trụ gương"
	var ready:bool = host.profile.BOSSES[progress]==selected
	var key := "START" if pad_hints else "ENTER"
	if not ready:
		key = ("D-pad →" if pad_hints else "2") if progress==1 else ("D-pad ↑" if pad_hints else "3")
	if progress==1: return key+"    Thắng Rồng Lửa để mở Song Nhận"
	return key+"    Thắng Nữ Hoàng Băng để mở Phá kính"

# The first two awards unlock an encounter and a set of equipment.
func award_lines(count:int) -> Array:
	var parts:PackedStringArray = host.profile.REWARDS[count-1].split("•")
	if parts.size()==1: return [parts[0],"Đã chinh phục cả ba đấu trường"]
	return [parts[0].strip_edges(),parts[1].strip_edges()]

func seal_badge(x:float,y:float,r:float,count:int):
	var p := Vector2(x,y)
	draw_circle(p,r,Color("111d31"))
	draw_arc(p,r,0,TAU,64,Color("9c8159"),1.4,true)
	for i in 3:
		var angle := -PI/2.0+TAU*i/3.0
		draw_arc(p,r*0.82,angle+0.10,angle+TAU/3.0-0.10,24,GOLD if i<count else Color("48536a"),2.6,true)
	draw_circle(p,r*0.47,GOLD)
	draw_circle(p+Vector2(r*0.14,-r*0.08),r*0.39,Color("111d31"))
	diamond(x+r*0.29,y-r*0.23,r*0.105,CYAN)

func unlock_panel():
	var count:int = host.profile.cleared()
	if count<=0: return
	if host.live_wide_default:
		if host.reward=="": return
		var lines_w := award_lines(count)
		glass_plate(Rect2(916,240,346,56),GOLD,8.0,0.86)
		seal_badge(942,268,18,count)
		label(968,258,"VỪA MỞ  ·  %d/3  ·  %s"%[count,lines_w[0]],11,GOLD)
		label(968,278,lines_w[1],10,WHITE)
		return
	var lines := award_lines(count)
	glass_plate(Rect2(728,30,517,137),GOLD,11.0,0.72)
	seal_badge(776,97,31,count)
	var header := "VỪA MỞ" if host.reward!="" else "ĐÃ MỞ"
	label(822,58,header+"     /     %d TRÊN 3"%count,14,GOLD)
	label(822,88,lines[0],21,WHITE)
	label(822,114,lines[1],16,WHITE)
	label(822,148,next_step(),16,CYAN)

func shade(y:float,edge:float,opacity:float):
	var dark := Color(0.02,0.04,0.09,opacity)
	var clear := Color(0.02,0.04,0.09,0.0)
	draw_polygon(PackedVector2Array([Vector2(0,y),Vector2(1280,y),Vector2(1280,edge),Vector2(0,edge)]),
		PackedColorArray([dark,dark,clear,clear]))

func compute_match_grade(d,style_idx:int) -> Dictionary:
	var hits_i := int(d.hits)
	var par_i := int(d.parries)
	var secs := float(d.ticks) / 60.0
	var score := 0
	if hits_i == 0: score += 45
	elif hits_i <= 2: score += 30
	elif hits_i <= 5: score += 16
	score += mini(25,par_i * 7)
	score += mini(20,style_idx * 4)
	if secs <= 45.0: score += 18
	elif secs <= 85.0: score += 10
	if score >= 82:
		return {"code":"S+","color":GOLD,"title":"CHÍ TÔN"}
	elif score >= 62:
		return {"code":"S","color":CYAN,"title":"TUYỆT HẢO"}
	elif score >= 38:
		return {"code":"A","color":Color("a6e68a"),"title":"XUẤT SẮC"}
	return {"code":"B","color":Color("c8d2e6"),"title":"ĐẠT CHUẨN"}

func click_result_action(pt:Vector2) -> String:
	if RESULT_RETRY_BTN.has_point(pt): return "retry"
	if RESULT_NEXT_BTN.has_point(pt): return "next"
	if RESULT_LOBBY_BTN.has_point(pt): return "lobby"
	return ""

func win_panel(d,mode:String):
	# Keep the finishing pose visible between the title and the action strip.
	shade(0,181,0.92)
	shade(544,400,0.94)
	draw_rect(Rect2(0,544,1280,176),Color("080f20eb"))
	seal_badge(87,76,38,host.profile.cleared())
	label(150,65,d.encounter.title+"    /    "+mode,16,GOLD)
	label(147,110,"ĐOẠT NHẬT",41,WHITE)
	var gr := compute_match_grade(d,host.style_rank.peak_rank_idx if host.style_rank else 0)
	var gr_col:Color = gr.color
	var badge_r := Rect2(950,42,88,82)
	glass_plate(badge_r,gr_col,10.0,0.88)
	label(badge_r.get_center().x,badge_r.position.y + 49.0,String(gr.code),38,gr_col,true)
	label(badge_r.get_center().x,badge_r.position.y + 70.0,String(gr.title),10,WHITE,true)
	label(1140,68,"THỜI GIAN",15,GOLD,true)
	label(1140,107,"%.2f s"%(float(d.ticks)/60.0),30,WHITE,true)
	var earned:bool = host.reward!=""
	var lines := award_lines(host.profile.cleared()) if earned else [d.encounter.arena,"Đã hoàn thành trận đấu"]
	if not earned and host.live_wide_default and host.last_boss_medals is Dictionary and not host.last_boss_medals.is_empty():
		var mb:Array[String] = []
		if bool(host.last_boss_medals.get("new_best",false)): mb.append("KỶ LỤC")
		if bool(host.last_boss_medals.get("no_hit",false)): mb.append("★ VÔ THƯƠNG")
		if bool(host.last_boss_medals.get("parry_master",false)): mb.append("⚔ PHẢN ĐÒN")
		var sh_e := int(host.last_boss_medals.get("shards_earned",0))
		if sh_e > 0: mb.append("+%d ✦" % sh_e)
		if not mb.is_empty():
			lines = ["CHIẾN TÍCH  ·  %d ✦ MẢNH" % host.tower_meta.eclipse_shards, "  ·  ".join(mb)]
	label(62,521,"VỪA MỞ" if earned else "HÀNH TRÌNH",16,GOLD)
	label(61,561,lines[0],19,WHITE)
	label(62,595,lines[1],13,CYAN)
	var stats := [
		["Đánh trúng",d.landed],
		["Max Combo",maxi(host.match_max_combo,d.landed)],
		["Phản đòn",d.parries],
		["Né / P.Ứng",d.dodges + host.match_reactions],
		["Nhận đòn",d.hits]
	]
	for i in stats.size():
		var x := 622 + i * 132
		draw_line(Vector2(x - 62,536),Vector2(x - 62,598),Color("495369"))
		label(x,559,str(stats[i][1]),27,RED if (i == 4 and int(stats[i][1]) > 0) else CYAN,true)
		label(x,593,stats[i][0],13,WHITE,true)
	draw_line(Vector2(62,623),Vector2(1218,623),Color("8f795e"))
	diamond(640,623,5,GOLD)
	var show_next:bool = host.live_wide_default and not host.tower.active
	sleek_button("res_retry",RESULT_RETRY_BTN,CYAN,0.82)
	label(RESULT_RETRY_BTN.get_center().x,RESULT_RETRY_BTN.position.y + 22.0,"[A] ĐẤU LẠI" if pad_hints else "[R]  ĐẤU LẠI",12,WHITE,true)
	if show_next:
		sleek_button("res_next",RESULT_NEXT_BTN,GOLD,0.84)
		label(RESULT_NEXT_BTN.get_center().x,RESULT_NEXT_BTN.position.y + 22.0,"[ENTER]  BOSS KẾ",12,GOLD,true)
	sleek_button("res_lobby",RESULT_LOBBY_BTN,Color("b4c2dc"),0.78)
	label(RESULT_LOBBY_BTN.get_center().x,RESULT_LOBBY_BTN.position.y + 22.0,"[BACK] VỀ SẢNH" if pad_hints else "[M]  VỀ SẢNH",12,WHITE,true)
	var oldest:bool = host.profile.oldest[host.profile.selected]
	label(660,666,"Ưu tiên trả ấn",15,WHITE)
	label(820,666,"←   Mới nhất",16,CYAN if not oldest else WHITE)
	label(1080,666,"Cũ nhất   →",16,CYAN if oldest else WHITE)
	diamond(1060 if oldest else 948,660,5,CYAN)

func tower_card_rect(i:int) -> Rect2:
	return Rect2(160.0 + float(i) * 330.0,210.0,300.0,310.0)

func click_tower_card(pt:Vector2) -> int:
	if not host or not host.tower.active or not host.tower.picking_card:
		return -1
	for i in host.tower.current_choices.size():
		if tower_card_rect(i).has_point(pt):
			return i
	return -1

func draw_tower_cards(d):
	draw_rect(Rect2(0,0,1280,720),Color("070b18dc"))
	var fi:Dictionary = host.tower.current_floor_info()
	label(640,86,"CHINH PHỤC %s!" % String(fi.subtitle),18,GOLD,true)
	label(640,134,"CHỌN 1 THẺ CHÚC PHÚC NHẬT THỰC",32,WHITE,true)
	var peak_c:String = String(host.style_rank.RANKS[clampi(host.tower.best_style_idx,0,host.style_rank.RANKS.size() - 1)].code)
	var next_lbl := "Tầng Vô Tận kế: %d (×%.1f HP)" % [int(fi.floor) + 1,minf(2.40,1.0 + 0.14 * float(maxi(1,int(fi.floor) + 1 - host.tower.FLOORS.size())))] if host.tower.endless else "Tầng kế tiếp: %d / %d" % [int(fi.floor) + 1,host.tower.FLOORS.size()]
	label(640,168,"%s   ·   Tổng phản ứng: %d   ·   Phong cách đỉnh: %s" % [next_lbl,host.tower.total_reactions,peak_c],14,CYAN,true)
	if not host.tower.new_aura_unlocks.is_empty():
		label(640,196,"✦ MỞ KHÓA AURA VŨ KHÍ MỚI: %s! ✦" % ", ".join(host.tower.new_aura_unlocks).to_upper(),14,GOLD,true)
	for i in host.tower.current_choices.size():
		var card:Dictionary = host.tower.current_choices[i]
		var r := tower_card_rect(i)
		var col:Color = Color(card.color)
		glass_plate(r,col,12.0,0.88)
		diamond(r.position.x + r.size.x * 0.5,r.position.y + 42.0,14.0,col)
		diamond(r.position.x + r.size.x * 0.5,r.position.y + 42.0,8.0,Color("0a0e1a"))
		label(r.position.x + r.size.x * 0.5,r.position.y + 47.0,str(i + 1),14,col,true)
		label(r.position.x + r.size.x * 0.5,r.position.y + 84.0,String(card.tag),12,GOLD,true)
		label(r.position.x + r.size.x * 0.5,r.position.y + 124.0,String(card.title),18,WHITE,true)
		draw_line(Vector2(r.position.x + 28.0,r.position.y + 148.0),Vector2(r.end.x - 28.0,r.position.y + 148.0),Color(col,0.45),1.5)
		label(r.position.x + r.size.x * 0.5,r.position.y + 196.0,String(card.desc),14,Color("e6efff"),true)
		glass_plate(Rect2(r.position.x + 42.0,r.end.y - 54.0,r.size.x - 84.0,34.0),col,6.0,0.72)
		label(r.position.x + r.size.x * 0.5,r.end.y - 32.0,"[%d]  CHỌN THẺ NÀY" % (i + 1),13,col,true)
	label(640,590,"Nhấn phím [1] [2] [3] hoặc Click chuột vào thẻ để tiến lên tầng tiếp theo   ·   [M] Về sảnh",15,GOLD,true)

func draw_tower_victory():
	draw_rect(Rect2(0,0,1280,720),Color("070b18e4"))
	glass_plate(Rect2(200,96,880,516),GOLD,16.0,0.88)
	diamond(640,96,9.0,GOLD)
	label(640,148,"THÁP NHẬT THỰC  ·  TOÀN THẮNG 5 / 5 TẦNG",16,GOLD,true)
	label(640,206,"CHÍ TÔN ĐOẠT NHẬT!",44,WHITE,true)
	var rank_best:String = String(host.style_rank.RANKS[clampi(host.tower.best_style_idx,0,host.style_rank.RANKS.size() - 1)].code)
	var summary := [
		["Tổng thời gian","%.1f s" % (float(host.tower.total_ticks) / 60.0)],
		["Hạng đỉnh cao",rank_best],
		["Phản ứng Nguyên tố",str(host.tower.total_reactions)],
		["Kỷ lục Tầng cao nhất","Tầng %d" % maxi(5,host.tower_meta.best_floor)]
	]
	for i in summary.size():
		var cx := 310.0 + float(i) * 220.0
		label(cx,284,String(summary[i][1]),30,CYAN if i != 1 else GOLD,true)
		label(cx,316,String(summary[i][0]),14,WHITE,true)
	draw_line(Vector2(260,348),Vector2(1020,348),Color(GOLD,0.35),1.2)
	if not host.tower.new_aura_unlocks.is_empty():
		label(640,384,"✦ MỞ KHÓA AURA VŨ KHÍ HUYỀN THOẠI: %s! ✦" % ", ".join(host.tower.new_aura_unlocks).to_upper(),16,GOLD,true)
	else:
		label(640,384,"Bạn đã hạ gục cả 5 đại Boss  ·  Kho Mảnh Nhật Thực: %d ✦" % host.tower_meta.eclipse_shards,16,Color("d8e6ff"),true)
	if host.tower_meta.last_reward_note != "":
		label(640,414,host.tower_meta.last_reward_note,13,GOLD,true)
	# Endless Tower Continuation Button!
	glass_plate(TOWER_ENDLESS_BTN,Color("d67cff"),9.0,0.86)
	label(640,TOWER_ENDLESS_BTN.position.y + 28.0,"[E]  TIẾP TỤC THÁP VÔ TẬN (TẦNG 6+ · MỞ AURA TẦNG 7 & 10)",14,Color("f4d4ff"),true)
	label(640,546,"[R]  Leo lại từ Tầng 1          ·          [M]  Trở về Sảnh chính",19,CYAN,true)

func results(d):
	if host.tower.active and d.outcome == "won":
		if host.tower.completed:
			draw_tower_victory()
			return
		if host.tower.picking_card:
			draw_tower_cards(d)
			return
	var mode := "LUYỆN TẬP" if d.training else ("TRỢ LỰC" if d.assist else "TIÊU CHUẨN")
	if d.outcome=="won" and not d.training:
		win_panel(d,mode)
		return
	draw_rect(Rect2(0,0,1280,720),Color("080c19bf"))
	glass_plate(Rect2(220,144,840,392),GOLD if d.outcome=="won" else RED,14.0,0.82)
	diamond(640,144,7,GOLD)
	if d.drill!="": mode = "TẬP   "+d.moves[d.drill].title.to_upper()
	label(640,190,d.encounter.title+"    /    "+mode+"    /    %.2f s" % (float(d.ticks)/60.0),17,GOLD,true)
	label(640,249,"ĐOẠT NHẬT" if d.outcome=="won" else "TÀN QUANG",44,WHITE,true)
	var stats := [["Đánh trúng",d.landed],["Nhận đòn",d.hits],["Phản",d.parries],["Né chuẩn / vượt sóng",d.dodges]]
	for i in stats.size():
		var x := 340+i*200
		label(x,310,str(stats[i][1]),29,CYAN,true)
		label(x,339,stats[i][0],16,WHITE,true)
	draw_line(Vector2(278,364),Vector2(1002,364),Color("475165"))
	var move:String = damage_source if d.outcome=="lost" else rescue_source
	if move=="": move = d.last_hit if d.outcome=="lost" else d.rescue_move
	if move!="":
		var cause := "Lần đầu được giữ ở 1 HP  •  %.2f s" % (float(d.rescue_tick)/60.0) if d.training else "Đòn kết thúc"
		label(640,398,cause+"  •  "+source_title(d,move),18,RED,true)
		var advice := "Đợi thanh báo gần đầy rồi nhấn "+button("parry")+"."
		if move in ["breath","lava"]: advice = "Rời vùng kẻ vạch hoặc trả ấn lửa để mở lối nguội."
		if move=="prism": advice = "Rời cả hai vạch hoặc trả ấn băng để chặn tia phản."
		if move in ["ring","landing","snow"]:
			advice = "Khi thanh báo đầy một nửa, nhấn "+button("jump")+" để nhảy qua sóng vàng."
		label(640,431,advice,17,WHITE,true)
	elif d.training:
		label(640,415,"Bạn đã hoàn thành trận tập mà không cần giữ mạng.",18,GOLD,true)
	var actions := "A    Đấu lại" if pad_hints else "R    Đấu lại"
	if d.training: actions += "          "+("LB" if pad_hints else "V")+"    Chọn chiêu"
	elif d.outcome=="lost": actions += "          "+("LB" if pad_hints else "V")+"    Tập đòn vừa trúng"
	actions += "          "+("Back" if pad_hints else "M")+"    Về sảnh"
	label(640,492,actions,21,CYAN,true)

func _draw():
	if not host: return
	if host.practice.visible:
		host.practice.draw(self,host.duel)
		return
	if host.gear.visible:
		host.gear.draw(self,host.duel)
		return
	if host.menu.visible:
		host.menu.draw(self,host.controls.bindings)
		return
	if host.studio.open:
		host.studio.draw(self,host)
		return
	var d = host.duel
	if host.battle_photo_mode:
		if host.photo_hide_hud: return
		var focus_names := ["Nhân vật","Giữa trận","Boss"]
		var filter_names := ["Mặc định","Hoàng Hôn","Ánh Trăng","Anime Pop","Noir Nhật Thực"]
		glass_plate(Rect2(22,16,490,62),GOLD,8.0,0.82)
		label(36,36,"✦ PHOTO MODE ĐIỆN ẢNH  ·  ĐÓNG BĂNG THỜI GIAN  ✦",12,GOLD)
		label(36,53,"Tâm ngắm [T]: %s   ·   FOV [Z/X]: %d°   ·   Nghiêng [[ / ]]: %+d°" % [focus_names[clampi(host.photo_focus_idx,0,2)],int(round(host.photo_fov)),int(round(rad_to_deg(host.photo_roll)))],10,WHITE)
		label(36,68,"Bộ lọc [1–5]: %s   ·   Xóa phông DoF [F]: %s" % [filter_names[clampi(host.photo_filter,0,4)],onoff(host.photo_dof_on)],10,CYAN)
		glass_plate(Rect2(60,646,1160,54),CYAN,8.0,0.82)
		label(640,667,"Kéo trái / Mũi tên: Xoay 360°   ·   Kéo phải / WASD: Dời tâm   ·   Cuộn / Q-E: Zoom   ·   [Z/X] FOV   ·   [[ / ]] Nghiêng góc máy",11,WHITE,true)
		label(640,687,"[Space / F12] Chụp ảnh PNG   ·   [1–5] Bộ lọc màu   ·   [T] Đổi mục tiêu   ·   [F] Bật/Tắt DoF   ·   [H] Ẩn thanh   ·   [R] Đặt lại   ·   [F11 / ESC] Tiếp tục",11,GOLD,true)
		if host.photo_notice_t > 0.0:
			glass_plate(Rect2(536,16,520,48),GOLD,8.0,0.90)
			label(796,45,host.photo_notice,13,GOLD,true)
		return
	if host.mode=="title" and host.inspect_mode:
		if host.inspect_hide_hud: return
		# Sleek Transparent 360-Degree Character Showcase / Photo Mode Studio Pro Bar
		glass_plate(Rect2(22,16,496,62),CYAN,8.0,0.76)
		var h_idx_i:int = clampi(host.profile.hero_id,0,d.HeroSpec.COUNT-1)
		var pose_names := ["Đứng chiến đấu","Chém 1","Trọng kích","Phản đòn","Chiến thắng"]
		var expr_names := ["Tự nhiên","Cười lạnh","Nghiêm nghị","Nhắm mắt","Quyết chiến"]
		var light_names := ["Mặc định","Ánh Trăng","Hoàng Hôn","Cyber Cyan","Thánh Quang","Hư Không"]
		var bg_names := ["Sân đấu","Siêu Trăng","Huyết Nguyệt","Hắc Nhật","Phượng Hoàng"]
		label(36,36,"STUDIO 360° PRO  ·  " + d.HeroSpec.NAMES[h_idx_i].to_upper(),13,CYAN)
		label(36,53,"Tư thế: %s  ·  Mặt: %s  ·  Shader: %s" % [pose_names[clampi(host.inspect_pose,0,4)],expr_names[clampi(host.inspect_expr,0,4)],host.AnimeAssets.PRESET_NAMES[host.assets.shader_preset]],10,GOLD)
		label(36,68,"Đèn: %s  ·  Phông nền: %s  ·  Thời tiết: %s" % [light_names[clampi(host.inspect_light,0,5)],bg_names[clampi(host.inspect_backdrop,0,4)],onoff(host.inspect_weather)],10,Color("d8ecff"))
		glass_plate(Rect2(60,646,1160,54),GOLD,8.0,0.80)
		label(640,667,"Kéo trái: Xoay 360°  ·  Cuộn: Phóng cận  ·  [1–5] Tư thế  ·  [E] Mặt VRM  ·  [L] Đèn Rim  ·  [B] Phông Siêu Trăng  ·  [W] Thời tiết",11,WHITE,true)
		label(640,687,"[F12 / Space] Chụp ảnh PNG  ·  [P] Nhân vật  ·  [O] Vũ khí  ·  [A] Aura Huyền Thoại  ·  [S] Shader  ·  [H] Ẩn UI  ·  [I / ESC] Về Sảnh",11,CYAN,true)
		if host.photo_notice_t > 0.0:
			glass_plate(Rect2(536,16,520,48),GOLD,8.0,0.88)
			label(796,45,host.photo_notice,13,GOLD,true)
		return
	if host.mode=="title":
		# Wave-13 Black Myth: Wukong Cinematic 3D Sảnh Chờ (>85% Open 3D Viewport!) + Clean Menu Sảnh
		var b_slide_x := (1.0 - smoothstep(0.0,1.0,boss_slide_t)) * -18.0
		var b_slide_a := smoothstep(0.0,1.0,boss_slide_t)
		var b_acc:Color = BOSS_ACCENTS.get(d.encounter.id,CYAN)
		var roman_map := {
			"knight":"I","dragon":"II","empress":"III",
			"shogun":"IV","archon":"V","storm":"VI",
			"construct":"VII","behemoth":"VIII","kirin":"IX",
			"fox":"X","duelist":"XI","titan":"XII",
			"sky_wyvern":"XIII","arachnid":"XIV","eldritch":"XV"
		}
		var number:String = roman_map.get(d.encounter.id,"I")
		var diam_m := int(round(d.radius*2.0))
		var cls_tag:String = BOSS_CLASS_BADGES.get(d.encounter.id,"ĐỐI KHÁNG")
		var b_idx_cur := maxi(0,Duel_index_of(d.encounter.id))
		var h_idx:int = clampi(host.profile.hero_id,0,d.HeroSpec.COUNT-1)
		var h_name:String = d.HeroSpec.NAMES[h_idx]
		var w_idx:int = host.active_weapon_id()
		var w_name:String = d.WeaponSpec.NAMES[w_idx]
		var unlocked:bool = host.profile.unlocked(d.encounter.id)
		var tm = host.tower_meta
		var m_tot:Dictionary = tm.total_boss_medals() if host.live_wide_default else {"cleared_bosses":0,"no_hit_count":0,"parry_master_count":0}

		# Soft left-side atmospheric ink fade & minimal bottom vignette (leaves >85% scene unobstructed!)
		for i in 32:
			draw_rect(Rect2(i*12,0,12,720),Color(0.010,0.016,0.038,0.84*(1.0-float(i)/32.0)))
		shade(720,624,0.78)

		# Top-Left Floating Title Emblem
		label(42,76,"E C L I P S E",44,WHITE)
		label(44,100,"A  S  C  E  N  S  I  O  N",13,GOLD)
		draw_line(Vector2(42,114),Vector2(308,114),Color(GOLD,0.82),1.2)
		diamond(308,114,3.8,b_acc)
		label(42 + b_slide_x,138,"%s  ·  %s  (Ø%dm)"%[number,d.encounter.arena.to_upper(),diam_m],12,Color(GOLD,b_slide_a))
		label(42 + b_slide_x,158,cls_tag,10,Color(b_acc,b_slide_a))
		if host.live_wide_default:
			label(42 + b_slide_x,178,"Đội trưởng: %s  ·  %s" % [h_name,w_name],10,Color("c8d6ee",0.88 * b_slide_a))

		# Top-Right Ultra-Minimal Status Strip + [ESC] Menu Sảnh + [?]
		var st_bar_x := 864.0
		draw_rect(Rect2(st_bar_x,16,206,26),Color(0.03,0.05,0.10,0.60))
		draw_rect(Rect2(st_bar_x,16,2.2,26),GOLD)
		label(st_bar_x + 104.0,33,"Boss %d/15  ·  %d ✦ Mảnh" % [int(m_tot.cleared_bosses),tm.eclipse_shards if host.live_wide_default else 0],10,GOLD,true)
		sleek_button("menu_pill",LOBBY_MENU_PILL,GOLD if lobby_panel == "menu" else Color("8a98b2"),0.74,lobby_panel == "menu")
		label(LOBBY_MENU_PILL.position.x + 71.0,LOBBY_MENU_PILL.position.y + 17.0,"[ESC] MENU SẢNH",10,WHITE,true)
		sleek_button("help",LOBBY_HELP,CYAN,0.72)
		label(LOBBY_HELP.position.x + 17.0,LOBBY_HELP.position.y + 17.0,"?",12,CYAN,true)

		# Sleek Black Myth: Wukong Left Vertical Typographic Menu (no heavy boxes!)
		var nav_items := [
			["nav_play",LOBBY_PLAY,"KHIÊU CHIẾN" if unlocked else "ĐÃ KHÓA (THẮNG BOSS TRƯỚC)","ENTER",CYAN if unlocked else GOLD,true],
			["nav_boss",LOBBY_NAV_BOSSES,"CHỌN BOSS & ĐẤU TRƯỜNG","%d/15"%(b_idx_cur+1),b_acc,lobby_panel=="bosses"],
			["nav_load",LOBBY_NAV_LOADOUT,"NHÂN VẬT & TRANG BỊ","TAB",GOLD,lobby_panel=="loadout"],
			["nav_tower",LOBBY_NAV_TOWER,"THÁP NHẬT THỰC","L",Color("d67cff"),false],
			["nav_train",LOBBY_NAV_TRAIN,"LUYỆN TẬP","T",WHITE,false],
			["nav_menu",LOBBY_NAV_MENU,"MENU SẢNH","ESC",GOLD,lobby_panel=="menu"]
		]
		var cta_pls := 0.58 + 0.42 * sin(host.time * 4.0)
		for ni in nav_items.size():
			var item_n:Array = nav_items[ni]
			var nr:Rect2 = item_n[1]
			var hw_n := ui_hover(String(item_n[0]),nr)
			var act_n:bool = bool(item_n[5])
			var acc_n:Color = item_n[4]
			var is_play := ni == 0
			if is_play:
				draw_rect(nr,Color(acc_n.r * 0.14,acc_n.g * 0.16,acc_n.b * 0.22,(0.66 + 0.24 * hw_n)))
				draw_line(Vector2(nr.position.x,nr.end.y),Vector2(nr.end.x,nr.end.y),Color(acc_n,0.68 + 0.30 * cta_pls),2.0)
				diamond(nr.position.x + 14.0,nr.position.y + nr.size.y * 0.5,5.0 + hw_n * 1.4,acc_n)
				label(nr.position.x + 30.0,nr.position.y + 27.0,String(item_n[2]),16 if unlocked else 12,WHITE if unlocked else GOLD)
				var kp_p := Rect2(nr.end.x - 56.0,nr.position.y + 10.0,48.0,20.0)
				draw_rect(kp_p,Color(acc_n.r * 0.22,acc_n.g * 0.26,acc_n.b * 0.34,0.84))
				draw_rect(kp_p,Color(acc_n,0.88),false,1.1)
				label(kp_p.get_center().x,kp_p.position.y + 14.0,String(item_n[3]),9,WHITE,true)
			else:
				if hw_n > 0.02 or act_n:
					draw_rect(nr,Color(acc_n.r * 0.18,acc_n.g * 0.20,acc_n.b * 0.26,0.46 * maxf(hw_n,0.75 if act_n else 0.0)))
					draw_rect(Rect2(nr.position.x,nr.position.y + 5.0,3.0,nr.size.y - 10.0),Color(acc_n,maxf(hw_n,1.0 if act_n else 0.0)))
				draw_line(Vector2(nr.position.x,nr.end.y),Vector2(nr.end.x - 10.0,nr.end.y),Color(1.0,1.0,1.0,0.10 + 0.18 * hw_n),1.0)
				var shift_x := 6.0 * hw_n + (6.0 if act_n else 0.0)
				if act_n:
					diamond(nr.position.x + 11.0,nr.position.y + nr.size.y * 0.5,3.2,acc_n)
				label(nr.position.x + 16.0 + shift_x,nr.position.y + 22.0,String(item_n[2]),12,WHITE if (hw_n > 0.2 or act_n) else Color("edf2fa"))
				var kp := Rect2(nr.end.x - 46.0,nr.position.y + 7.0,40.0,18.0)
				draw_rect(kp,Color(0.08,0.11,0.19,0.76 + 0.18 * hw_n))
				draw_rect(kp,Color(acc_n,0.58 + 0.42 * hw_n),false,1.0)
				label(kp.get_center().x,kp.position.y + 13.0,String(item_n[3]),9,Color(WHITE.lerp(acc_n,0.22),0.95 + 0.05 * hw_n),true)

		# Subtle Bottom Quick Boss Switcher & Loadout Summary (keeps center 3D arena 100% open!)
		sleek_button("b_prev",LOBBY_BOSS_PREV,b_acc,0.62)
		label(LOBBY_BOSS_PREV.position.x + 16.0,LOBBY_BOSS_PREV.position.y + 20.0,"‹",18,WHITE,true)
		sleek_button("b_cur",LOBBY_BOSS_CURRENT,b_acc,0.66)
		label(LOBBY_BOSS_CURRENT.position.x + 128.0,LOBBY_BOSS_CURRENT.position.y + 19.0,"%d/15  ·  %s" % [b_idx_cur + 1,d.encounter.title.to_upper()],11,WHITE,true)
		sleek_button("b_next",LOBBY_BOSS_NEXT,b_acc,0.62)
		label(LOBBY_BOSS_NEXT.position.x + 16.0,LOBBY_BOSS_NEXT.position.y + 20.0,"›",18,WHITE,true)
		# Wave-15E / 16E Compact Boss Preview Strip (bottom-right, right-aligned status badge with rank & best time!)
		if lobby_panel == "none":
			var pv:Array = BOSS_PREVIEW_STRIPS.get(d.encounter.id,["ĐỐI KHÁNG","Chuyển động linh hoạt"])
			var brec_pv:Dictionary = host.tower_meta.boss_record(d.encounter.id) if host.live_wide_default else {}
			var cleared_b:bool = (int(brec_pv.get("clears",0)) > 0) if host.live_wide_default else (host.profile.best(d.encounter.id,false) > 0 or host.profile.best(d.encounter.id,true) > 0)
			var no_hit_b:bool = bool(brec_pv.get("no_hit",false))
			var rank_lbl := ""
			if cleared_b and host.live_wide_default:
				var r_idx_pv := clampi(int(brec_pv.get("best_rank",0)),0,host.style_rank.RANKS.size() - 1)
				var bt_pv := float(int(brec_pv.get("best_ticks",0))) / 60.0
				rank_lbl = "HẠNG %s · %.1fs" % [String(host.style_rank.RANKS[r_idx_pv].code),bt_pv]
			var status_txt := ("★ VÔ THƯƠNG · " + rank_lbl) if (no_hit_b and rank_lbl != "") else (("✓ " + rank_lbl) if rank_lbl != "" else ("✓ ĐÃ HẠ" if cleared_b else ("● MỞ KHÓA" if unlocked else "🔒 KHÓA")))
			var status_col := GOLD if no_hit_b else (Color("78eb9a") if cleared_b else (CYAN if unlocked else Color("a8b2c4")))
			var pvr := Rect2(876,612,366,56)
			draw_rect(pvr,Color(0.02,0.03,0.07,0.74))
			draw_rect(Rect2(pvr.position.x,pvr.position.y,3.0,pvr.size.y),Color(b_acc,0.92))
			draw_rect(pvr,Color(b_acc,0.34),false,1.0)
			label(pvr.position.x + 14.0,pvr.position.y + 20.0,String(pv[0]),10,b_acc)
			var st_w := font.get_string_size(status_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x
			label(pvr.end.x - 12.0 - st_w,pvr.position.y + 20.0,status_txt,9,status_col,false)
			label(pvr.position.x + 14.0,pvr.position.y + 41.0,String(pv[1]),11,Color("e8eef8"))
		label(42,698,"Q: %s   ·   [N] Kho 32 Chiêu   ·   [U] Kho VRM/GLB   ·   [I] Soi 360°   ·   [ESC] Menu Sảnh" % d.HeroSpec.ULT_TITLES[h_idx],10,Color(GOLD,0.86))

		# Subtle Top-Center Wukong Swap Toast on hero/weapon/boss change
		if lobby_toast_t > 0.04 and lobby_toast_title != "":
			var tu := 1.0 - clampf(lobby_toast_t / maxf(0.2,lobby_toast_max),0.0,1.0)
			var ta := clampf(smoothstep(0.0,0.10,tu) * (1.0 - smoothstep(0.76,1.0,tu)),0.0,1.0)
			if ta > 0.04:
				var ty := 16.0 - (1.0 - smoothstep(0.0,0.12,tu)) * 12.0
				var tr := Rect2(470,ty,340,38)
				draw_rect(tr,Color(0.02,0.03,0.07,0.82 * ta))
				draw_rect(Rect2(tr.position.x,tr.position.y,3.0,tr.size.y),Color(lobby_toast_col,ta))
				draw_rect(tr,Color(lobby_toast_col,0.42 * ta),false,1.0)
				diamond(tr.position.x + 16.0,tr.position.y + 19.0,3.6,Color(lobby_toast_col,ta))
				label(tr.position.x + 30.0,tr.position.y + 16.0,lobby_toast_title,11,Color(WHITE,ta))
				label(tr.position.x + 30.0,tr.position.y + 31.0,lobby_toast_sub,9,Color(lobby_toast_col.lightened(0.24),ta))

		# Modal Overlay Layer: "bosses" | "loadout" | "menu"
		if lobby_panel == "bosses":
			draw_lobby_bosses_modal(d,b_acc)
		elif lobby_panel == "loadout":
			draw_lobby_loadout_modal(d,h_idx,w_idx,diam_m)
		elif lobby_panel == "menu":
			draw_lobby_menu_modal()

		skill_bar.draw_picker(self,host.profile)
		if show_onboarding:
			draw_onboarding_overlay()
	elif host.mode=="pause":
		draw_rect(Rect2(0,0,1280,720),Color("070b18dc"))
		glass_plate(Rect2(130,56,1020,540),GOLD,14.0,0.76)
		label(640,102,"TẠM DỪNG",34,GOLD,true)
		if lesson:
			label(640,141,("Back" if pad_hints else "M")+"    Rời bài học và về sảnh",18,CYAN,true)
		elif d.training: label(640,141,"Luyện tập    /    "+("Cả trận" if d.drill=="" else d.moves[d.drill].title),18,CYAN,true)
		var lines := [
			"%s   Di chuyển    •    %s   Bật / tắt khóa    •    %s   Xoay khi mở khóa"%[movement(),button("lock",true),"Cần phải" if pad_hints else "Chuột"],
			"%s   Chém   ×3    •    %s   Đánh mạnh    •    %s   Né"%[button("light",true),button("heavy",true),button("dash",true)],
			"%s   Nhảy    →    %s    →    %s    →    %s   Bổ xuống"%[button("jump",true),button("light"),button("light"),button("heavy")],
			"%s   Phản đúng nhịp    →    %s   Phản kích    •    Giữ %s để đỡ sau thế phản"%[button("parry",true),button("light"),button("parry")],
			"Vòng vàng   Nhảy qua hoặc né    •    Vạch đỏ   Phản hoặc né",
			button("echo",true)+"   Trả ấn "+("cũ" if d.oldest_first else "mới")+" nhất    •    Kiếm tăng sát thương lúc lấy đà, ấn trời hồi máu, sóng phá giáp",
			button("totality",true)+"   Tận nhật khi đầy năng lượng    •    "+("A   Đấu lại    •    Back   Về sảnh" if pad_hints else "R   Đấu lại    •    M   Về sảnh")]
		if d.furnace: lines[5] = button("echo",true)+"   Trả ấn lửa để mở lối nguội    •    Chạy khỏi múi kẻ vạch trước khi lửa tràn"
		if d.mirrors: lines[5] = button("echo",true)+"   Trả ấn tia hoặc dấu băng để đóng gương    •    Đánh mạnh gần trụ để phá gương"
		lines.append("1–4   Tung 4 tuyệt kỹ    •    Space×2   Bay lượn (5 Hệ Bay)    •    N   Kho 32 chiêu / 8 Nhân vật / 7 Vũ khí")
		for i in lines.size(): label(640,182+i*42,lines[i],17,WHITE,true)
		if not host.profile.classic():
			var gear = host.gear
			var list:String = gear.WEAPONS[d.weapon]
			for i in range(1,5):
				var id:int = gear.equipped[i]
				if id==0: continue
				var key:String = host.controls.bindings.skill_label(pad_hints,i-1)+"  " if i<=2 else ""
				list += "    •    "+key+gear.NAMES[id]
			label(640,517,list,17,CYAN,true)
		var resume := ("START" if pad_hints else "ESC")+"    Tiếp tục          F11    Chụp ảnh Photo Mode"
		if d.training: resume += "          "+("LB" if pad_hints else "V")+"    Chọn chiêu"
		label(640,559,resume,23,CYAN,true)
		options()
		skill_bar.draw_picker(self,host.profile)
	elif host.mode=="result":
		results(d)
	elif host.mode=="ending" and d.outcome=="won":
		if host.victory>0.47:
			var span := 154.0*(1.0 if host.fx.reduced else smoothstep(0.47,0.87,host.victory))
			draw_line(Vector2(640-span,582),Vector2(640+span,582),GOLD,1.6)
			diamond(640,582,6,GOLD)
			label(640,563,"HOÀN THÀNH BÀI TẬP" if d.training else "ĐOẠT NHẬT",25,WHITE,true)
	else:
		anime_screen_fx(d)
		draw_impact_frame()
		seal_flight(d)
		boss_panel(d)
		if host.intro_timer>0.0 and host.entrance.active:
			# Dramatic Widescreen Cinema Letterbox & Boss Gate Awakening Banner during 2.2s Entrance!
			var u_in:float = host.entrance.progress()
			var bw_in := smoothstep(0.0,0.14,u_in)*(1.0-smoothstep(0.84,1.0,u_in))
			draw_rect(Rect2(0,0,1280,46.0*bw_in),Color(0.02,0.03,0.08,0.88*bw_in))
			draw_rect(Rect2(0,720.0-46.0*bw_in,1280,46.0*bw_in),Color(0.02,0.03,0.08,0.88*bw_in))
			glass_plate(Rect2(340,104,600,66),RED if d.fierce_ai else GOLD,10.0,0.82*bw_in)
			label(640,129,host.entrance.epithet_for(d.encounter.id),12,Color(GOLD,bw_in),true)
			label(640,157,d.encounter.title.to_upper(),24,Color(WHITE,bw_in),true)
			label(640,702,"Nhấn Space / Enter để bỏ qua đoạn mở màn",11,Color(CYAN,0.85*bw_in),true)
		elif host.show_intro and d.state=="approach":
			var reveal:float = 1.0 if host.fx.reduced else smoothstep(0.0,12.0,float(d.ticks))
			glass_plate(Rect2(434,123,412,42),GOLD,9.0,0.66*reveal)
			label(640,151,d.encounter.arena.to_upper(),20,Color(GOLD,reveal),true)
			draw_line(Vector2(640-180*reveal,165),Vector2(640+180*reveal,165),GOLD,1.5)
			diamond(640,165,4,GOLD)
		var focus_h:float = host.monstrosities.focus_height if (host.monstrosities and host.monstrosities.visible) else (host.dragon.focus_height if (d.furnace and host.dragon and host.dragon.visible) else 2.0)
		var anchor:Vector3 = d.boss+Vector3.UP*focus_h
		if d.locked and not host.cam.is_position_behind(anchor):
			lock_reticle(d,host.cam.unproject_position(anchor))
		draw_world_combat_ui(d)
		draw_combo_rank(d)
		draw_squad_panel(d)
		if host.live_wide_default and d.training:
			draw_training_lab(d)
		if host.clash_timer > 0.0:
			# Blazing Interactive Shonen Sword Clash Tug-of-War Gauge!
			var pw:float = clampf(host.clash_power,0.0,1.0)
			var bar_r := Rect2(370,118,540,24)
			glass_plate(Rect2(354,88,572,82),RED if pw < 0.45 else CYAN,10.0,0.88)
			label(640,108,"⚔  ĐẤU LỰC GIAO KIẾM!  ·  NHẤN LIÊN TỤC [J] / [F] / CHUỘT TRÁI  ⚔",13,GOLD,true)
			draw_rect(bar_r,Color("260a14e8"))
			draw_rect(Rect2(bar_r.position.x,bar_r.position.y,bar_r.size.x * pw,bar_r.size.y),CYAN)
			draw_rect(Rect2(bar_r.position.x + bar_r.size.x * pw,bar_r.position.y,bar_r.size.x * (1.0 - pw),bar_r.size.y),RED)
			var cx := bar_r.position.x + bar_r.size.x * pw
			draw_line(Vector2(cx,bar_r.position.y - 5.0),Vector2(cx,bar_r.end.y + 5.0),WHITE,3.0)
			diamond(cx,bar_r.position.y + bar_r.size.y * 0.5,8.0,GOLD)
			label(640,160,"ÁP ĐẢO: %d%%   ·   CÒN %.2fs" % [int(round(pw * 100.0)),host.clash_timer],12,CYAN if pw >= 0.5 else RED,true)
		elif host.finisher_timer > 0.0:
			var u_f:float = 1.0 - host.finisher_timer / host.finisher_max
			var bf := smoothstep(0.0,0.12,u_f) * (1.0 - smoothstep(0.86,1.0,u_f))
			draw_rect(Rect2(0,0,1280,44.0 * bf),Color(0.02,0.02,0.06,0.90 * bf))
			draw_rect(Rect2(0,720.0 - 44.0 * bf,1280,44.0 * bf),Color(0.02,0.02,0.06,0.90 * bf))
			glass_plate(Rect2(400,56,480,42),GOLD,8.0,0.84 * bf)
			label(640,83,"⚡  TRẢM KẾT LIỄU · EXECUTION FINISHER  ⚡",16,Color(GOLD,bf),true)
		elif host.phase_cam_t > 0.0:
			var u_p:float = 1.0 - host.phase_cam_t / host.phase_cam_max
			var bp := smoothstep(0.0,0.14,u_p) * (1.0 - smoothstep(0.82,1.0,u_p))
			draw_rect(Rect2(0,0,1280,40.0 * bp),Color(0.04,0.01,0.04,0.88 * bp))
			draw_rect(Rect2(0,720.0 - 40.0 * bp,1280,40.0 * bp),Color(0.04,0.01,0.04,0.88 * bp))
			glass_plate(Rect2(390,56,500,42),RED,8.0,0.84 * bp)
			label(640,83,"✦  THỨC TỈNH PHA II · ECLIPSE AWAKENING  ✦",15,Color(RED,bp),true)
		elif host.can_execute_finisher():
			# Flashing Golden Execution Prompt locked right onto Boss in 3D space!
			var pulse_e := 0.72 + 0.28 * sin(host.time * 14.0)
			if not host.cam.is_position_behind(anchor):
				var sp_e:Vector2 = host.cam.unproject_position(anchor)
				draw_arc(sp_e,28.0 + 6.0 * pulse_e,0.0,TAU,24,Color(GOLD,pulse_e),2.8)
				diamond(sp_e.x,sp_e.y,9.0,Color(RED,pulse_e))
			glass_plate(Rect2(430,118,420,44),GOLD,8.0,0.88 * pulse_e)
			label(640,145,"⚡  NHẤN [%s] KẾT LIỄU! (EXECUTION)  ⚡" % ("Y" if pad_hints else "E"),15,Color(GOLD,pulse_e),true)
		draw_ult_cutin(d)
		draw_battle_dialogue(d)
		if timer>0:
			callout_banner()
		player_panel(d)
		skill_bar.draw_dock(self,d)
		echo_panel(d)
		if lesson: lesson_panel(d)
		skill_bar.draw_picker(self,host.profile)
	if host.profile.read_only: label(640,707,host.profile.notice,14,RED,true)
	elif host.save_error: label(640,707,"Không lưu được dữ liệu. Vẫn chơi được trong phiên này.",14,RED,true)
	elif host.profile.notice!="" and host.mode in ["title","result","pause"]:
		label(640,707,host.profile.notice,14,GOLD,true)
	if host.stats: label(1060,30,"%d FPS   •   %d draws" % [Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],15)

func Duel_index_of(b_id:String) -> int:
	for i in BOSS_PILLS.size():
		if String(BOSS_PILLS[i][0]) == b_id:
			return i
	return 0

func lobby_menu_item_rect(col_i:int,row_i:int) -> Rect2:
	return Rect2(248.0 + float(col_i) * 268.0,160.0 + float(row_i) * 52.0,248.0,42.0)

func lobby_mixer_rects(ch_i:int) -> Dictionary:
	var col_i := ch_i % 2
	var row_i := ch_i / 2
	var bx := 264.0 + float(col_i) * 384.0
	var by := 468.0 + float(row_i) * 44.0
	return {
		"cell":Rect2(bx,by,368.0,34.0),
		"minus":Rect2(bx + 96.0,by + 4.0,28.0,26.0),
		"bar":Rect2(bx + 130.0,by + 9.0,158.0,16.0),
		"plus":Rect2(bx + 294.0,by + 4.0,28.0,26.0)
	}

func click_lobby_audio_mixer(pt:Vector2) -> Dictionary:
	if not LOBBY_MIXER_RECT.has_point(pt):
		return {}
	for ch_i in 4:
		var mr := lobby_mixer_rects(ch_i)
		var cur_v := int(host.sound.mix.levels[ch_i]) if (host and host.sound and host.sound.mix) else 100
		if (mr.minus as Rect2).has_point(pt):
			return {"group":ch_i,"value":maxi(0,cur_v - 10)}
		if (mr.plus as Rect2).has_point(pt):
			return {"group":ch_i,"value":mini(100,cur_v + 10)}
		var bar_r:Rect2 = mr.bar
		if bar_r.grow(3.0).has_point(pt):
			var frac := clampf((pt.x - bar_r.position.x) / maxf(1.0,bar_r.size.x),0.0,1.0)
			return {"group":ch_i,"value":clampi(roundi(frac * 10.0) * 10,0,100)}
	return {}

func click_lobby_menu_item(pt:Vector2) -> String:
	for it in LOBBY_MENU_ITEMS:
		if lobby_menu_item_rect(int(it[2]),int(it[3])).has_point(pt):
			return String(it[0])
	return ""

func draw_lobby_bosses_modal(d,b_acc:Color):
	draw_rect(Rect2(0,0,1280,720),Color(0.015,0.02,0.05,0.68))
	glass_plate(LOBBY_PANEL_RECT,b_acc,12.0,0.90)
	label(148,128,"CHỌN BOSS & ĐẤU TRƯỜNG  ·  15 ĐẠI TƯỚNG",18,GOLD)
	label(148,148,"Chọn đối thủ và quy mô đấu trường trước khi bước vào trận",11,Color("b8c8e2"))
	sleek_button("lp_close",LOBBY_PANEL_CLOSE,GOLD,0.72)
	label(LOBBY_PANEL_CLOSE.get_center().x,LOBBY_PANEL_CLOSE.position.y + 18.0,"ĐÓNG [ESC]",10,GOLD,true)
	draw_line(Vector2(148,164),Vector2(1132,164),Color(b_acc,0.34),1.0)
	draw_boss_carousel(d)
	# Selected Boss Preview Footer inside Modal
	var brec:Dictionary = host.tower_meta.boss_record(d.encounter.id) if host.live_wide_default else {}
	var b_cl:int = int(brec.get("clears",0))
	var sub_rec := "Chưa hạ gục  ·  Nhấn Khiêu Chiến để mở trận!"
	if b_cl > 0:
		var bt_s := float(int(brec.get("best_ticks",0))) / 60.0
		var br_c:String = String(host.style_rank.RANKS[clampi(int(brec.get("best_rank",0)),0,host.style_rank.RANKS.size() - 1)].code)
		sub_rec = "Đã hạ %d lần  ·  Kỷ lục %.1fs  ·  Hạng %s" % [b_cl,bt_s,br_c]
	label(640,518,"%s  —  %s  ·  %s" % [d.encounter.title.to_upper(),d.encounter.arena,sub_rec],12,WHITE,true)
	var scale_txt:String = SkillBar.SCALE_LABELS[host.effective_scale_idx()]
	sleek_button("lb_scale",LOBBY_BOSSES_SCALE,GOLD,0.72)
	label(LOBBY_BOSSES_SCALE.get_center().x,LOBBY_BOSSES_SCALE.position.y + 22.0,"[F7] Quy mô sân: %s" % scale_txt,11,GOLD,true)
	var unl:bool = host.profile.unlocked(d.encounter.id)
	sleek_button("lb_play",LOBBY_BOSSES_PLAY,CYAN if unl else GOLD,0.88,unl)
	label(LOBBY_BOSSES_PLAY.get_center().x,LOBBY_BOSSES_PLAY.position.y + 26.0,"ENTER  ·  KHIÊU CHIẾN NGAY" if unl else "CHƯA MỞ KHÓA",14,WHITE if unl else GOLD,true)

func draw_lobby_loadout_modal(d,h_idx:int,w_idx:int,diam_m:int):
	draw_rect(Rect2(0,0,1280,720),Color(0.015,0.02,0.05,0.68))
	glass_plate(LOBBY_PANEL_RECT,CYAN,12.0,0.90)
	label(148,128,"NHÂN VẬT, VŨ KHÍ, TỔ ĐỘI & DI VẬT",18,GOLD)
	label(148,148,"Tùy biến chiến binh 3D, vũ khí, 32 chiêu và đội hình 3 VRM",11,Color("b8c8e2"))
	sleek_button("lp_close",LOBBY_PANEL_CLOSE,GOLD,0.72)
	label(LOBBY_PANEL_CLOSE.get_center().x,LOBBY_PANEL_CLOSE.position.y + 18.0,"ĐÓNG [ESC]",10,GOLD,true)
	draw_line(Vector2(148,164),Vector2(1132,164),Color(CYAN,0.34),1.0)
	# Left Column: Hero, 8 Portraits, Weapon, 32 Skills, Arena Scale, VRM Studio, 360 Inspect
	var h_name:String = d.HeroSpec.NAMES[h_idx]
	var w_name:String = d.WeaponSpec.NAMES[w_idx]
	var f_badge := " ✦BAY" if d.HeroSpec.can_fly(h_idx) else ""
	var scale_txt:String = SkillBar.SCALE_LABELS[host.effective_scale_idx()]
	var rows_l := [
		["l_hero",LOBBY_HERO,"[P] Nhân vật (%d/8): %s%s"%[h_idx+1,h_name,f_badge],CYAN],
		["l_weap",LOBBY_WEAPON,"[O] Vũ khí (%d/7): %s"%[w_idx+1,w_name],WHITE],
		["l_skil",LOBBY_SKILLS,"[N] Kho Tuyệt Kỹ: 4 ô · 32 Chiêu",GOLD],
		["l_scal",LOBBY_SCALE,"[F7] Sân đấu: %s (Ø%dm)"%[scale_txt,diam_m],Color("c8d8f0")]
	]
	for rd in rows_l:
		var rr:Rect2 = rd[1]
		var hw := ui_hover(String(rd[0]),rr)
		sleek_button(String(rd[0]) + "_b",rr,rd[3],0.56 + 0.16 * hw)
		label(rr.position.x + 12.0,rr.position.y + 20.0,String(rd[2]),12,rd[3])
		label(rr.end.x - 14.0,rr.position.y + 20.0,"›",14,GOLD,true)
	for hi in d.HeroSpec.COUNT:
		var pr := hero_portrait_rect(hi)
		var hp_w := ui_hover("hp_" + str(hi),pr)
		var h_sel:bool = hi == h_idx
		var pr_draw := Rect2(pr.position + Vector2(0.0,-hp_w * 2.5),pr.size).grow(hp_w * 1.2)
		SkillBar.draw_portrait(self,pr_draw,hi,w_idx,false)
		draw_rect(pr_draw,CYAN if h_sel else Color(GOLD,0.34 + 0.52 * hp_w),false,2.0 if h_sel else 1.1)
	label(154,418,"Q Độc quyền: " + d.HeroSpec.ULT_TITLES[h_idx],11,GOLD)
	label(154,438,"Click chân dung để đổi chiến binh 3D  ·  [TAB] chuyển thẻ phải",10,Color("a8b8d6"))
	var st_counts:Dictionary = host.assets.summary_counts()
	var total_c:int = int(st_counts.heroes) + int(st_counts.bosses) + int(st_counts.get("maps",0)) + int(st_counts.get("weapons",0)) + int(st_counts.animations) + int(st_counts.audio)
	sleek_button("studio",LOBBY_STUDIO,CYAN if total_c > 0 else GOLD,0.74)
	label(LOBBY_STUDIO.get_center().x,LOBBY_STUDIO.position.y + 22.0,"[U] Kho VRM/GLB (%d)" % total_c if total_c > 0 else "[U] Nhập VRM / Mixamo",11,CYAN if total_c > 0 else GOLD,true)
	sleek_button("inspect",LOBBY_INSPECT,CYAN,0.74)
	label(LOBBY_INSPECT.get_center().x,LOBBY_INSPECT.position.y + 22.0,"[I] Soi 360°",11,CYAN,true)
	# Right Column: 3-Tab Switcher (Tổng Quan / Đội Hình / Di Vật)
	if host.live_wide_default:
		var tm = host.tower_meta
		var sq_l = host.squad
		var cur_a:Dictionary = tm.aura_info()
		var ac:Color = Color(cur_a.color)
		var unl_cnt:int = tm.unlocked_aura_ids().size()
		var rel_unl:int = tm.unlocked_relic_ids().size() - 1
		var m_mult:float = tm.modifier_style_mult()
		var t_off := (1.0 - smoothstep(0.0,1.0,tab_slide_t)) * 18.0
		var t_al := smoothstep(0.0,1.0,tab_slide_t)
		var tab_titles := ["✦ TỔNG QUAN","⚔ ĐỘI HÌNH","◈ DI VẬT"]
		for ti in 3:
			var tr_r := lobby_tab_rect(ti)
			var t_act:bool = (ti == lobby_tab)
			sleek_button("tab_" + str(ti),tr_r,CYAN if t_act else Color("7888a6"),0.82 if t_act else 0.48,t_act)
			label(tr_r.get_center().x,tr_r.position.y + 19.0,tab_titles[ti],11,WHITE if t_act else Color("a8b8d4"),true)
		if lobby_tab == 0:
			var r_tw := Rect2(LOBBY_TOWER.position + Vector2(t_off,0.0),LOBBY_TOWER.size)
			sleek_button("tower",r_tw,GOLD,0.82 * t_al,true)
			label(r_tw.position.x + 22.0,r_tw.position.y + 30.0,"[L]  THÁP NHẬT THỰC  ·  5 TẦNG + VÔ TẬN",13,Color(GOLD,t_al))
			label(r_tw.position.x + 22.0,r_tw.position.y + 54.0,"Kỷ lục: Tầng %d  ·  Boss Rush Roguelite + Mở Aura" % tm.best_floor if tm.best_floor > 0 else "Leo tháp mở khóa Aura Huyền Thoại & gom Mảnh Nhật Thực",11,Color(CYAN,t_al))
			var r_sm := Rect2(LOBBY_SUMMARY_BOX.position + Vector2(t_off,0.0),LOBBY_SUMMARY_BOX.size)
			glass_plate(r_sm,CYAN,8.0,0.74 * t_al)
			label(r_sm.position.x + 18.0,r_sm.position.y + 24.0,"TÓM TẮT ĐỘI HÌNH & BUILD",10,Color(GOLD,t_al))
			for si in 3:
				var shid:int = sq_l.squad_ids[si] if si < sq_l.squad_ids.size() else 0
				var pm := Rect2(r_sm.position.x + 18.0 + float(si) * 44.0,r_sm.position.y + 38.0,36.0,36.0)
				SkillBar.draw_portrait(self,pm,shid,w_idx,false)
				draw_rect(pm,CYAN if si == 0 else Color(GOLD,0.45),false,1.5 if si == 0 else 1.0)
			var m_tot2:Dictionary = tm.total_boss_medals()
			label(r_sm.position.x + 162.0,r_sm.position.y + 54.0,"Aura: %s" % String(cur_a.name),11,Color(ac,t_al))
			label(r_sm.position.x + 162.0,r_sm.position.y + 74.0,"Thử thách ×%.2f  ·  Mảnh: %d ✦" % [m_mult,tm.eclipse_shards],10,Color(GOLD,t_al))
			label(r_sm.position.x + 18.0,r_sm.end.y - 18.0,"Boss: %d/15  ·  %d★ Vô Thương  ·  %d⚔ Bậc Thầy Phản" % [int(m_tot2.cleared_bosses),int(m_tot2.no_hit_count),int(m_tot2.parry_master_count)],10,Color(CYAN,t_al))
		elif lobby_tab == 1:
			var r_sq := Rect2(LOBBY_SQUAD_BOX.position + Vector2(t_off,0.0),LOBBY_SQUAD_BOX.size)
			glass_plate(r_sq,CYAN,8.0,0.82 * t_al)
			label(r_sq.position.x + 16.0,r_sq.position.y + 22.0,"TỔ ĐỘI 3 VRM  ·  CLICK Ô ĐỂ ĐỔI",10,Color(GOLD,t_al))
			for si in 3:
				var sr_raw := lobby_squad_slot_rect(si)
				var sr := Rect2(sr_raw.position + Vector2(t_off,0.0),sr_raw.size)
				var shw := ui_hover("sq_" + str(si),sr_raw)
				var shid:int = sq_l.squad_ids[si] if si < sq_l.squad_ids.size() else 0
				var el_k:String = sq_l.element_for_hero(shid)
				var em:Dictionary = sq_l.ELEM_META.get(el_k,{"short":"Tinh","color":CYAN})
				var ec := Color(em.color)
				draw_rect(sr,Color(0.06 + 0.06 * shw,0.11 + 0.06 * shw,0.22 + 0.08 * shw,0.86 * t_al))
				draw_rect(sr,ec,false,1.8 if (si == 0 or shw > 0.25) else 1.1)
				SkillBar.draw_portrait(self,Rect2(sr.position.x + 10.0,sr.position.y + 14.0,36.0,36.0),shid,w_idx,false)
				label(sr.position.x + 54.0,sr.position.y + 28.0,d.HeroSpec.NAMES[shid],10,Color(WHITE,t_al))
				label(sr.position.x + 54.0,sr.position.y + 44.0,String(em.short),9,Color(ec,t_al))
				label(sr.get_center().x,sr.end.y - 10.0,"ĐỘI TRƯỞNG" if si == 0 else ("ĐỔI [C]" if si == 1 else "ĐỔI [V]"),8,Color(GOLD if si == 0 else Color("a8bdd8"),t_al),true)
			var r_au := Rect2(LOBBY_AURA.position + Vector2(t_off,0.0),LOBBY_AURA.size)
			sleek_button("aura",r_au,ac,0.82 * t_al,true)
			label(r_au.position.x + 18.0,r_au.position.y + 28.0,"[K] AURA VŨ KHÍ: %s" % String(cur_a.name).to_upper(),12,Color(ac,t_al))
			label(r_au.position.x + 18.0,r_au.position.y + 52.0,"Đã mở %d / %d  ·  Click đổi hiệu ứng lưỡi kiếm" % [unl_cnt,tm.AURAS.size()],10,Color("d8e6ff",t_al))
		else:
			var r_rl := Rect2(LOBBY_RELICS_BOX.position + Vector2(t_off,0.0),LOBBY_RELICS_BOX.size)
			glass_plate(r_rl,GOLD,8.0,0.82 * t_al)
			label(r_rl.position.x + 16.0,r_rl.position.y + 22.0,"NHẬT ẤN BUILD (%d/12)  ·  CLICK Ô ĐỔI" % rel_unl,10,Color(GOLD,t_al))
			for ri in 3:
				var rr_raw := lobby_relic_slot_rect(ri)
				var rr_r := Rect2(rr_raw.position + Vector2(t_off,0.0),rr_raw.size)
				var rhw := ui_hover("rel_" + str(ri),rr_raw)
				var rid:int = tm.equipped_relics[ri] if ri < tm.equipped_relics.size() else 0
				var r_inf:Dictionary = tm.relic_info(rid)
				var rc := Color(r_inf.color)
				draw_rect(rr_r,Color(0.06 + 0.05 * rhw,0.10 + 0.05 * rhw,0.20 + 0.06 * rhw,0.88 * t_al))
				draw_rect(rr_r,rc,false,1.7 if (rid > 0 or rhw > 0.25) else 0.9)
				diamond(rr_r.position.x + 16.0,rr_r.position.y + 20.0,5.2,Color(rc,t_al))
				label(rr_r.position.x + 28.0,rr_r.position.y + 24.0,String(r_inf.short),10,Color(WHITE if rid > 0 else Color("8a9ab5"),t_al))
				label(rr_r.get_center().x,rr_r.position.y + 50.0,String(r_inf.group),9,Color(rc,t_al),true)
				label(rr_r.get_center().x,rr_r.end.y - 10.0,"Ô %d" % (ri + 1),8,Color("9fb4d2",t_al),true)
			var r_md := Rect2(LOBBY_MODS_BOX.position + Vector2(t_off,0.0),LOBBY_MODS_BOX.size)
			glass_plate(r_md,RED if m_mult > 1.01 else BOSS_RAIL,8.0,0.82 * t_al)
			label(r_md.position.x + 16.0,r_md.position.y + 22.0,"BIẾN THỂ THỬ THÁCH  ·  PHONG CÁCH ×%.2f" % m_mult,10,Color(RED if m_mult > 1.01 else Color("c8d6ec"),t_al))
			var mod_defs := [["hyper","Siêu Tốc",tm.mod_hyper],["phase2","Pha II Sớm",tm.mod_phase2],["no_heal","0 Hồi Máu",tm.mod_no_heal]]
			for mi in 3:
				var mr_raw := lobby_modifier_rect(mi)
				var mr := Rect2(mr_raw.position + Vector2(t_off,0.0),mr_raw.size)
				var mhw := ui_hover("mod_" + str(mi),mr_raw)
				var m_on:bool = bool(mod_defs[mi][2])
				draw_rect(mr,Color(0.32 + 0.08 * mhw,0.06,0.12,0.88 * t_al) if m_on else Color(0.07 + 0.05 * mhw,0.10 + 0.05 * mhw,0.18 + 0.06 * mhw,0.78 * t_al))
				draw_rect(mr,RED if m_on else Color("6c7c98"),false,1.6 if (m_on or mhw > 0.25) else 1.0)
				label(mr.get_center().x,mr.position.y + 22.0,("✦ " if m_on else "") + String(mod_defs[mi][1]),10,Color(WHITE if m_on else Color("9db0cc"),t_al),true)

func draw_lobby_menu_modal():
	draw_rect(Rect2(0,0,1280,720),Color(0.012,0.018,0.044,0.76))
	glass_plate(LOBBY_MENU_RECT,GOLD,14.0,0.93)
	diamond(640,LOBBY_MENU_RECT.position.y,7.0,GOLD)
	label(640,122,"MENU SẢNH  ·  ECLIPSE ASCENSION",18,GOLD,true)
	label(640,142,"Chế độ chơi, công cụ 3D, trộn âm thanh 4 kênh & cài đặt hiển thị",11,Color("b8c8e2"),true)
	var o:Dictionary = host.profile.fields
	var fierce_on:bool = host.profile.fierce_mode
	var dyn_labels := {
		"fierce":"AI: " + ("Khốc liệt [Y]" if fierce_on else "Cổ điển [Y]"),
		"assist":"Chế độ: " + ("Trợ lực [G]" if o.assist else "Tiêu chuẩn [G]"),
		"fx":"Hiệu ứng FX: " + onoff(not o.reduced),
		"calm":"Rung cam: " + onoff(not o.calm and not o.reduced),
		"sound":"Âm thanh: " + onoff(o.sound),
		"low":"Đồ họa: " + ("Thấp" if o.low else "Chuẩn")
	}
	var dyn_cols := {
		"fierce":RED if fierce_on else Color("9fb0cc"),
		"assist":CYAN if o.assist else Color("b8c8e2"),
		"fx":CYAN if not o.reduced else Color("8a96ad"),
		"calm":CYAN if (not o.calm and not o.reduced) else Color("8a96ad"),
		"sound":GOLD if o.sound else Color("8a96ad"),
		"low":GOLD if not o.low else Color("9fb0cc"),
		"close":CYAN,
		"quit":RED
	}
	for it in LOBBY_MENU_ITEMS:
		var k:String = String(it[0])
		var r := lobby_menu_item_rect(int(it[2]),int(it[3]))
		var c:Color = dyn_cols.get(k,WHITE)
		var txt:String = String(dyn_labels.get(k,it[1]))
		sleek_button("lm_" + k,r,c,0.72,k in ["close"])
		label(r.get_center().x,r.position.y + 26.0,txt,11,c,true)
	# Wave-16E: 4-Channel Quick Audio Mixer inside Menu Sảnh
	draw_rect(LOBBY_MIXER_RECT,Color(0.03,0.045,0.095,0.82))
	draw_rect(LOBBY_MIXER_RECT,Color(CYAN,0.34),false,1.2)
	label(LOBBY_MIXER_RECT.position.x + 16.0,LOBBY_MIXER_RECT.position.y + 20.0,"TRỘN ÂM THANH NHANH  ·  4 KÊNH",10,CYAN)
	var mute_note := "Đang tắt tiếng tổng [F3]" if not o.sound else "Click thanh hoặc − / + để chỉnh 10% (lưu tự động)"
	var mn_w := font.get_string_size(mute_note,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x
	label(LOBBY_MIXER_RECT.end.x - 16.0 - mn_w,LOBBY_MIXER_RECT.position.y + 20.0,mute_note,9,RED if not o.sound else Color("9db2d0"),false)
	const CH_NAMES := ["Nhạc nền","Giao chiến","Môi trường","Giao diện"]
	const CH_COLS := [GOLD,RED,CYAN,Color("b8d4ff")]
	for ch_i in 4:
		var mr := lobby_mixer_rects(ch_i)
		var lv := int(host.sound.mix.levels[ch_i]) if (host and host.sound and host.sound.mix) else 100
		var ch_c:Color = CH_COLS[ch_i]
		var cell_r:Rect2 = mr.cell
		var min_r:Rect2 = mr.minus
		var bar_r:Rect2 = mr.bar
		var pls_r:Rect2 = mr.plus
		label(cell_r.position.x + 4.0,cell_r.position.y + 22.0,CH_NAMES[ch_i],11,Color("e6eef8"))
		sleek_button("mx_m_" + str(ch_i),min_r,ch_c,0.68)
		label(min_r.get_center().x,min_r.position.y + 18.0,"−",13,WHITE,true)
		draw_rect(bar_r,Color(0.08,0.11,0.19,0.92))
		draw_rect(Rect2(bar_r.position.x,bar_r.position.y,bar_r.size.x * (float(lv) / 100.0),bar_r.size.y),Color(ch_c,0.88 if o.sound else 0.35))
		draw_rect(bar_r,Color(ch_c,0.48),false,1.0)
		sleek_button("mx_p_" + str(ch_i),pls_r,ch_c,0.68)
		label(pls_r.get_center().x,pls_r.position.y + 18.0,"+",13,WHITE,true)
		var pct_s := "%d%%" % lv
		var pw := font.get_string_size(pct_s,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
		label(cell_r.end.x - 4.0 - pw,cell_r.position.y + 22.0,pct_s,10,ch_c if lv > 0 else Color("78849a"),false)
	# Wave-16E: Fullscreen / Windowed Toggle Button
	var is_fs:bool = host.is_fullscreen() if host.has_method("is_fullscreen") else false
	sleek_button("lm_display",LOBBY_MENU_DISPLAY,GOLD if is_fs else CYAN,0.74)
	label(LOBBY_MENU_DISPLAY.get_center().x,LOBBY_MENU_DISPLAY.position.y + 24.0,"Hiển thị: %s  [Alt+Enter]" % ("Toàn màn hình" if is_fs else "Cửa sổ"),11,GOLD if is_fs else CYAN,true)
	label(640,638,"Nhấn [ESC] hoặc click ra ngoài để quay về Sảnh Chờ",10,Color("a0b2cc"),true)

func boss_pill_rect(i:int) -> Rect2:
	# Wave-13 Clean 3-Row × 5-Column Grid inside "bosses" Modal (y=210..480, zero overlap!)
	var col_i := i % 5
	var row_i := i / 5
	return Rect2(148.0 + float(col_i) * 200.0,204.0 + float(row_i) * 90.0,188.0,72.0)

func draw_boss_carousel(d):
	for i in BOSS_PILLS.size():
		var item:Array = BOSS_PILLS[i]
		var b_id:String = item[0]
		var b_lbl:String = item[1]
		var active:bool = d.encounter.id==b_id
		var unlocked:bool = host.profile.unlocked(b_id)
		var r := boss_pill_rect(i)
		var hw := ui_hover("bp_" + str(i),r)
		var dr := Rect2(r.position + Vector2(0.0,-hw * 2.5),r.size)
		var acc:Color = BOSS_ACCENTS.get(b_id,CYAN)
		var bg := Color(acc.r * 0.22,acc.g * 0.24,acc.b * 0.34,0.92) if active else Color(0.05 + 0.05 * hw,0.08 + 0.06 * hw,0.16 + 0.08 * hw,0.84)
		var bd := acc if (active or hw > 0.25) else (Color(GOLD,0.42) if unlocked else Color("3a445a"))
		draw_rect(dr,bg)
		draw_rect(dr,bd,false,2.0 if active else (1.4 if hw > 0.2 else 1.0))
		draw_rect(Rect2(dr.position.x,dr.position.y,dr.size.x,3.0),acc if unlocked else Color("4a566e"))
		var brec_c:Dictionary = host.tower_meta.boss_record(b_id) if host.live_wide_default else {}
		var has_clear:bool = host.live_wide_default and int(brec_c.get("clears",0)) > 0
		var title_y := dr.position.y + (35.0 if has_clear else 30.0)
		var mark_s := " ★" if bool(brec_c.get("no_hit",false)) else (" ✓" if has_clear else "")
		label(dr.get_center().x,title_y,b_lbl + mark_s,11 if has_clear else 12,WHITE if (active or hw > 0.2) else (Color("e8eef8") if unlocked else Color("7c869e")),true)
		var cls_short := String(BOSS_CLASS_BADGES.get(b_id,"ĐỐI KHÁNG")).split("  ·  ")[0]
		if has_clear:
			var r_code:String = String(host.style_rank.RANKS[clampi(int(brec_c.get("best_rank",0)),0,host.style_rank.RANKS.size() - 1)].code)
			var bt_c := float(int(brec_c.get("best_ticks",0))) / 60.0
			var badge_r := Rect2(dr.end.x - 36.0,dr.position.y + 6.0,30.0,14.0)
			draw_rect(badge_r,Color(0.14,0.11,0.03,0.90))
			draw_rect(badge_r,Color(GOLD,0.84),false,1.0)
			label(badge_r.get_center().x,badge_r.position.y + 11.0,r_code,9,GOLD,true)
			label(dr.get_center().x,dr.position.y + 56.0,"%s · %.1fs" % [cls_short,bt_c],9,Color("8cf5b2"),true)
		else:
			label(dr.get_center().x,dr.position.y + 52.0,cls_short if unlocked else "Chưa mở khóa",9,Color(acc,0.92) if unlocked else Color("78849a"),true)

func click_boss_pill(pt:Vector2) -> int:
	for i in BOSS_PILLS.size():
		if boss_pill_rect(i).has_point(pt):
			return i
	return -1

func hero_portrait_rect(i:int) -> Rect2:
	return Rect2(154.0 + float(i) * 44.5,234.0,39.0,39.0)

func click_hero_portrait(pt:Vector2) -> int:
	for i in 8:
		if hero_portrait_rect(i).has_point(pt):
			return i
	return -1

func lobby_tab_rect(i:int) -> Rect2:
	return Rect2(600.0 + float(i) * 176.0,184.0,168.0,30.0)

func click_lobby_tab(pt:Vector2) -> int:
	for i in 3:
		if lobby_tab_rect(i).has_point(pt):
			return i
	return -1

func lobby_squad_slot_rect(slot_i:int) -> Rect2:
	return Rect2(LOBBY_SQUAD_BOX.position.x + 14.0 + float(slot_i) * 168.0,LOBBY_SQUAD_BOX.position.y + 34.0,158.0,78.0)

func click_lobby_squad_slot(pt:Vector2) -> int:
	for i in 3:
		if lobby_squad_slot_rect(i).has_point(pt):
			return i
	return -1

func lobby_relic_slot_rect(slot_i:int) -> Rect2:
	return Rect2(LOBBY_RELICS_BOX.position.x + 14.0 + float(slot_i) * 168.0,LOBBY_RELICS_BOX.position.y + 34.0,158.0,90.0)

func click_lobby_relic_slot(pt:Vector2) -> int:
	for i in 3:
		if lobby_relic_slot_rect(i).has_point(pt):
			return i
	return -1

func lobby_modifier_rect(idx:int) -> Rect2:
	return Rect2(LOBBY_MODS_BOX.position.x + 14.0 + float(idx) * 168.0,LOBBY_MODS_BOX.position.y + 34.0,158.0,36.0)

func click_lobby_modifier(pt:Vector2) -> String:
	var keys := ["hyper","phase2","no_heal"]
	for i in 3:
		if lobby_modifier_rect(i).has_point(pt):
			return keys[i]
	return ""

func draw_training_lab(d):
	if host.fx.reduced or d.outcome != "" or skill_bar.open: return
	var lab = host.training_lab
	var box := Rect2(18,98,256,136)
	glass_plate(box,CYAN,7.0,0.82)
	label(box.position.x + 10.0,box.position.y + 18.0,"PHÒNG TẬP COMBO  ·  LIVE DPS",10,GOLD)
	var cur_dps:float = lab.rolling_dps()
	label(box.position.x + 10.0,box.position.y + 44.0,"%.0f DPS" % cur_dps,22,CYAN)
	label(box.position.x + 132.0,box.position.y + 36.0,"Đỉnh: %.0f" % lab.peak_dps,10,GOLD)
	label(box.position.x + 132.0,box.position.y + 50.0,"Tổng: %d · Max: %d" % [lab.total_damage,lab.max_hit],9,WHITE)
	var dps_ratio := clampf(cur_dps / maxf(100.0,lab.peak_dps),0.0,1.0)
	meter(box.position.x + 10.0,box.position.y + 56.0,box.size.x - 20.0,4.5,dps_ratio,CYAN,BOSS_RAIL)
	if lab.last_hit_label != "":
		label(box.position.x + 10.0,box.position.y + 77.0,"Đòn cuối: " + lab.last_hit_label,9,Color("d8ecff"))
	else:
		label(box.position.x + 10.0,box.position.y + 77.0,"Tấn công để đo sát thương & DPS...",9,Color("9cb2d0"))
	draw_line(Vector2(box.position.x + 10.0,box.position.y + 86.0),Vector2(box.end.x - 10.0,box.position.y + 86.0),Color(CYAN,0.32),1.0)
	label(box.position.x + 10.0,box.position.y + 101.0,"LỊCH SỬ PHÍM:",8,GOLD)
	var hist:Array = lab.input_history
	var x_h := box.position.x + 10.0
	var start_h := maxi(0,hist.size() - 6)
	for hi in range(start_h,hist.size()):
		var item:Dictionary = hist[hi]
		var k_s:String = String(item.key).substr(0,5)
		var kc:Color = Color(item.col)
		var pill := Rect2(x_h,box.position.y + 108.0,37.0,19.0)
		draw_rect(pill,Color(0.08,0.14,0.26,0.88))
		draw_rect(pill,kc,false,1.2)
		label(pill.position.x + 18.5,pill.position.y + 13.5,k_s,8,kc,true)
		x_h += 39.5

func push_floater(world_pos:Vector3,txt:String,col:Color,big:=false):
	if host and host.fx.reduced: return
	if floaters.size()>=14: floaters.pop_front()
	var jx := float((floaters.size()*37)%19-9)*0.045
	floaters.append({
		"pos":world_pos+Vector3(jx,1.55+(0.32 if big else 0.0),0.0),
		"txt":txt,
		"col":col,
		"big":big,
		"age":0.0,
		"max":0.74 if big else 0.58
	})

func trigger_impact_frame(dur:=0.068,accent:=Color("ff2442"),sakuga_style:="standard"):
	if host and (host.fx.reduced or host.profile.fields.low or (host.cam and host.cam.calm)): return
	impact_flash_max = maxf(0.04,dur)
	impact_flash = impact_flash_max
	impact_flash_col = accent
	impact_flash_style = sakuga_style

func draw_impact_frame():
	if impact_flash<=0.0 or host.fx.reduced or host.profile.fields.low or (host.cam and host.cam.calm): return
	var u := clampf(impact_flash/maxf(0.04,impact_flash_max),0.0,1.0)
	var c := Vector2(640.0,360.0)
	var ac := impact_flash_col
	if impact_flash_style in ["parry","core_break","finisher"]:
		# Wave-15C Sakuga 2-Beat High-Contrast Ink Impact Frame
		var beat1 := u > 0.52
		if beat1:
			draw_rect(Rect2(0,0,1280,720),Color(0.02,0.015,0.04,0.54 * u))
			for i in 36:
				var ang := TAU * float(i) / 36.0 + u * 0.35
				var el := Vector2(cos(ang),sin(ang))
				var r_in := lerpf(210.0,115.0,u) * (0.82 if i % 3 == 0 else 1.0)
				var p_in := c + el * r_in
				var p_out := c + el * 880.0
				var nrm := Vector2(-el.y,el.x) * (12.0 if i % 2 == 0 else 5.5)
				var spike_c := Color(0.98,0.98,0.96,0.78 * u) if (i % 2 == 0) else Color(0.03,0.03,0.05,0.82 * u)
				draw_colored_polygon(PackedVector2Array([p_in,p_out + nrm,p_out - nrm]),spike_c)
			# Crisp diagonal Sakuga slash cut across frame
			var slash_ang := -0.44 if impact_flash_style == "finisher" else (0.38 if impact_flash_style == "parry" else -0.18)
			var s_dir := Vector2(cos(slash_ang),sin(slash_ang))
			var s_nrm := Vector2(-s_dir.y,s_dir.x)
			var w_cut := 26.0 * u if impact_flash_style == "finisher" else 18.0 * u
			draw_colored_polygon(PackedVector2Array([
				c - s_dir * 780.0 - s_nrm * w_cut * 0.25,
				c + s_dir * 780.0 - s_nrm * w_cut * 0.22,
				c + s_dir * 780.0 + s_nrm * w_cut,
				c - s_dir * 780.0 + s_nrm * w_cut * 0.85
			]),Color(1.0,0.99,0.95,0.88 * u))
		else:
			draw_rect(Rect2(0,0,1280,720),Color(ac.r,ac.g,ac.b,0.24 * u))
			for i in 24:
				var ang := TAU * float(i) / 24.0 + 0.14
				var el := Vector2(cos(ang),sin(ang))
				var p_in := c + el * lerpf(290.0,180.0,u)
				var p_out := c + el * 860.0
				var nrm := Vector2(-el.y,el.x) * 7.5
				draw_colored_polygon(PackedVector2Array([p_in,p_out + nrm,p_out - nrm]),Color(ac.r,ac.g,ac.b,0.52 * u))
			draw_arc(c,lerpf(110.0,610.0,1.0 - u),0,TAU,48,Color(ac.r,ac.g,ac.b,0.82 * u),7.5 * u,true)
			draw_arc(c,lerpf(65.0,440.0,1.0 - u),0,TAU,40,Color(1.0,0.98,0.92,0.72 * u),3.2 * u,true)
		return
	# Iconic Anime 2-3 Frame High-Contrast Monochrome + Elemental Accent Impact Flash!
	var inv_phase := u>0.50
	draw_rect(Rect2(0,0,1280,720),Color(0.03,0.02,0.05,0.40*u) if inv_phase else Color(ac.r,ac.g,ac.b,0.20*u))
	for i in 28:
		var ang := TAU*float(i)/28.0+u*0.42
		var el := Vector2(cos(ang),sin(ang))
		var p_in := c+el*lerpf(270.0,150.0,u)
		var p_out := c+el*840.0
		var nrm := Vector2(-el.y,el.x)*(10.5 if inv_phase else 6.0)
		var col := Color(1.0,0.97,0.92,0.58*u) if (i%2==0 and inv_phase) else Color(ac.r,ac.g,ac.b,0.48*u)
		draw_colored_polygon(PackedVector2Array([p_in,p_out+nrm,p_out-nrm]),col)
	draw_arc(c,lerpf(80.0,560.0,1.0-u),0,TAU,40,Color(ac.r,ac.g,ac.b,0.74*u),6.0*u,true)

func advance_floaters(dt:float):
	if is_inside_tree():
		mouse_pos = get_local_mouse_position()
	if lobby_tab != prev_lobby_tab:
		prev_lobby_tab = lobby_tab
		tab_slide_t = 0.0
	tab_slide_t = minf(1.0,tab_slide_t + dt * 5.2)
	if lobby_panel != prev_lobby_panel:
		prev_lobby_panel = lobby_panel
		lobby_panel_t = 0.0
	lobby_panel_t = minf(1.0,lobby_panel_t + dt * 6.0)
	if host and host.duel:
		if host.duel.encounter.id != prev_boss_id:
			prev_boss_id = host.duel.encounter.id
			boss_slide_t = 0.0
		boss_slide_t = minf(1.0,boss_slide_t + dt * 4.8)
		if prev_boss_hp >= 0 and host.duel.bhp < prev_boss_hp:
			boss_bar_shake = 1.0
		prev_boss_hp = host.duel.bhp
		if prev_hero_hp >= 0 and host.duel.hp < prev_hero_hp:
			hero_bar_shake = 1.0
		prev_hero_hp = host.duel.hp
		boss_bar_shake = maxf(0.0,boss_bar_shake - dt * 5.6)
		hero_bar_shake = maxf(0.0,hero_bar_shake - dt * 5.6)
		skill_bar.advance(dt,host.duel)
		var b_t:float = clampf(float(host.duel.bhp) / float(maxi(1,host.duel.max_bhp)),0.0,1.0)
		var h_t:float = clampf(float(host.duel.hp) / 100.0,0.0,1.0)
		boss_hp_trail = b_t if b_t > boss_hp_trail else move_toward(boss_hp_trail,b_t,dt * 0.42)
		hero_hp_trail = h_t if h_t > hero_hp_trail else move_toward(hero_hp_trail,h_t,dt * 0.55)
	if impact_flash>0.0:
		impact_flash = maxf(0.0,impact_flash-dt)
	if voice_timer>0.0:
		voice_timer = maxf(0.0,voice_timer-dt)
	if lobby_toast_t>0.0:
		lobby_toast_t = maxf(0.0,lobby_toast_t-dt)
	var idx := floaters.size()-1
	while idx>=0:
		var fl:Dictionary = floaters[idx]
		fl.age = float(fl.age)+dt
		if float(fl.age)>=float(fl.max):
			floaters.remove_at(idx)
		idx -= 1

func draw_world_combat_ui(d):
	if host.fx.reduced or d.outcome!="": return
	# 1. Overhead World-Space Anime Boss Vitality & Stagger Plate (hidden in Wukong wide mode — shown top-center!)
	var crown_h := 5.15 if d.encounter.id=="sky_wyvern" else (5.35 if d.encounter.id=="eldritch" else (4.45 if d.encounter.id=="titan" else (3.30 if d.encounter.id=="arachnid" else (1.98 if d.encounter.id=="fox" else (2.15 if d.encounter.id in ["duelist","shogun"] else (3.45 if d.encounter.id in ["construct","kirin","behemoth"] else (2.95 if d.furnace else 2.75)))))))
	var head_w:Vector3 = d.boss+Vector3.UP*crown_h
	if not host.live_wide_default and d.action!="totality" and not host.cam.is_position_behind(head_w):
		var sp:Vector2 = host.cam.unproject_position(head_w)
		if sp.x>120.0 and sp.x<1160.0 and sp.y>92.0 and sp.y<560.0:
			var bw := 116.0
			var bx := sp.x-bw*0.5
			var by := sp.y
			var lv_map := {"knight":70,"dragon":75,"empress":80,"shogun":84,"archon":86,"storm":88,"fox":90,"duelist":91,"construct":93,"behemoth":96,"kirin":98,"titan":100,"sky_wyvern":105,"arachnid":102,"eldritch":110}
			var lv_num:int = int(lv_map.get(d.encounter.id,80))
			label(sp.x,by-5.0,"Lv.%d %s"%[lv_num,d.encounter.title],10,WHITE,true)
			draw_rect(Rect2(bx-1,by-1,bw+2,6),Color("070b16d8"))
			var hp_r:float = clampf(float(d.bhp)/float(maxi(1,d.max_bhp)),0.0,1.0)
			draw_rect(Rect2(bx,by,bw*hp_r,4),Color("ff4f47") if d.phase==2 else Color("f06754"))
			draw_rect(Rect2(bx,by+5,bw,2),Color("1b2236d0"))
			draw_rect(Rect2(bx,by+5,bw*clampf(float(d.stagger)/100.0,0.0,1.0),2),GOLD)
	# 2. Compact World-Space 3D->2D Winged Flight Stamina Arc when soaring
	if d.flight_ticks>0:
		var h_world:Vector3 = d.hero+Vector3.UP*1.18
		if not host.cam.is_position_behind(h_world):
			var raw_h:Vector2 = host.cam.unproject_position(h_world)
			var raw_b:Vector2 = Vector2(640.0,360.0) if host.cam.is_position_behind(d.boss) else host.cam.unproject_position(d.boss)
			var out_dx := -142.0 if raw_h.x<=raw_b.x+24.0 else 48.0
			var box_x := clampf(raw_h.x+out_dx,24.0,1130.0)
			var box_y := clampf(raw_h.y-20.0,110.0,550.0)
			var fl_ratio:float = clampf(float(d.flight_ticks)/float(maxi(1,d.flight_max)),0.0,1.0)
			var f_col := CYAN if fl_ratio>0.25 else GOLD
			glass_plate(Rect2(box_x,box_y,126.0,32.0),f_col,6.0,0.74)
			var arc_c := Vector2(box_x+17.0,box_y+16.0)
			draw_arc(arc_c,10.5,-PI*0.65,PI*0.65,14,Color("192844"),3.0,true)
			draw_arc(arc_c,10.5,-PI*0.65,-PI*0.65+PI*1.30*fl_ratio,14,f_col,2.4,true)
			label(box_x+33.0,box_y+14.0,"✦ NGỰ KHÔNG",9,CYAN)
			label(box_x+33.0,box_y+26.0,"%.1fs · [J] Tiễn"%[float(d.flight_ticks)/60.0],9,GOLD)
	# 3. Stylized Floating Anime Damage Numbers & PARRY / RIPOSTE Callouts (Reference Video Frames #1..#150!)
	for fl in floaters:
		var w_pos:Vector3 = fl.pos
		if host.cam.is_position_behind(w_pos): continue
		var u:float = clampf(float(fl.age)/float(fl.max),0.0,1.0)
		var scr:Vector2 = host.cam.unproject_position(w_pos)+Vector2(0.0,-38.0*smoothstep(0.0,1.0,u))
		var alpha:float = 1.0-smoothstep(0.58,1.0,u)
		var big:bool = bool(fl.big)
		var pop:float = 1.0+0.36*(1.0-smoothstep(0.0,0.18,u)) if big else (1.0 + 0.14 * (1.0 - smoothstep(0.0,0.14,u)))
		var f_sz:int = roundi((26.0 if big else 19.0)*pop)
		var c_base:Color = fl.col
		var c_out := Color(0.03,0.04,0.10,0.92*alpha)
		var txt:String = ("✦ " + String(fl.txt)) if (big and not String(fl.txt).begins_with("✦")) else String(fl.txt)
		for ox in [-1.5,1.5]:
			for oy in [-1.5,1.5]:
				label(scr.x+ox,scr.y+oy,txt,f_sz,c_out,true)
		label(scr.x,scr.y,txt,f_sz,Color(c_base.r,c_base.g,c_base.b,alpha),true)

func draw_squad_panel(d):
	if not host.live_wide_default or host.fx.reduced or d.outcome != "" or skill_bar.open: return
	var sq = host.squad
	# Wave-13 Ultra-Slim Right-Edge Wukong-style Party Strips
	var top_y := 210.0
	var p_w := 108.0
	var p_x := 1154.0
	for i in sq.squad_ids.size():
		var hid:int = sq.squad_ids[i]
		var is_act:bool = (i == sq.active_slot)
		var el_k:String = sq.element_for_hero(hid)
		var em:Dictionary = sq.ELEM_META.get(el_k,{"short":"Tinh","color":CYAN})
		var ec:Color = Color(em.color)
		var r := Rect2(p_x,top_y + float(i) * 28.0,p_w,24.0)
		draw_rect(r,Color(0.02,0.03,0.06,0.68 if is_act else 0.42))
		draw_rect(Rect2(r.position.x,r.position.y,2.5,r.size.y),ec if is_act else Color(ec,0.45))
		var h_nm:String = d.HeroSpec.NAMES[clampi(hid,0,d.HeroSpec.COUNT - 1)]
		label(r.position.x + 8.0,r.position.y + 16.0,h_nm,9,WHITE if is_act else Color("b8c4d8"))
		if is_act:
			diamond(r.end.x - 10.0,r.position.y + 12.0,2.8,ec)
		else:
			var key_lbl := "C" if i == sq.next_partner_slot(1) else "V"
			if sq.swap_cd > 0.0:
				label(r.end.x - 16.0,r.position.y + 16.0,"%.1f" % sq.swap_cd,8,GOLD,true)
			else:
				label(r.end.x - 12.0,r.position.y + 16.0,key_lbl,9,ec,true)
	# Compact Joint Burst [G] strip directly below
	var syn = host.synergy
	var g_rect := Rect2(p_x,top_y + 88.0,p_w,22.0)
	var ready_g:bool = syn.can_trigger_burst()
	var g_col := GOLD if ready_g else Color("b47aff")
	draw_rect(g_rect,Color(0.04,0.03,0.08,0.72 if ready_g else 0.44))
	draw_rect(Rect2(g_rect.position.x,g_rect.end.y - 2.5,g_rect.size.x * clampf(syn.gauge / 100.0,0.0,1.0),2.5),g_col)
	if ready_g:
		var pls := 0.65 + 0.35 * sin(host.time * 12.0)
		draw_rect(g_rect,Color(GOLD,pls),false,1.2)
		label(g_rect.get_center().x,g_rect.position.y + 14.0,"[G] HỢP KÍCH!",9,GOLD,true)
	else:
		label(g_rect.position.x + 8.0,g_rect.position.y + 14.0,"HỢP KÍCH",8,g_col)
		label(g_rect.end.x - 18.0,g_rect.position.y + 14.0,"%d%%" % int(round(syn.gauge)),8,Color("d8e2f0"),true)
	# Wave-5A Matrix Slow-Mo & Boss Phase-II Weak-Point Core Callout
	if syn.is_matrix_active():
		var mr := Rect2(460,54,360,34)
		var m_u:float = clampf(syn.matrix_t / maxf(0.1,syn.matrix_max),0.0,1.0)
		glass_plate(mr,Color("b47aff"),7.0,0.84)
		label(640,72,"✦ SIÊU THỜI KHÔNG · MATRIX SLOW-MO ✦",12,Color("d8b4ff"),true)
		meter(mr.position.x + 18.0,mr.end.y - 8.0,mr.size.x - 36.0,4.0,m_u,Color("b47aff"),BOSS_RAIL)
	if syn.core_active and not host.cam.is_position_behind(syn.core_world_pos):
		var cp_w:Vector2 = host.cam.unproject_position(syn.core_world_pos)
		var c_p := 0.72 + 0.28 * sin(host.time * 16.0)
		draw_arc(cp_w,24.0 + 5.0 * c_p,0.0,TAU,20,Color(GOLD,c_p),2.6)
		diamond(cp_w.x,cp_w.y,7.5,Color("ff4455",c_p))
		glass_plate(Rect2(cp_w.x - 118.0,cp_w.y - 52.0,236.0,22.0),GOLD,5.0,0.82)
		label(cp_w.x,cp_w.y - 37.0,"✦ PHÁ LÕI! (KHÔNG KÍCH / CHIÊU)",10,GOLD,true)

func draw_combo_rank(d):
	if host.fx.reduced or d.outcome!="" or skill_bar.open: return
	var sr = host.style_rank
	if host.live_wide_default and sr.score >= 10.0:
		# Wave-13 Frameless Floating DMC5/Wukong Rank Emblem (zero rectangular box!)
		var rk:Dictionary = sr.current_rank()
		var r_col:Color = Color(rk.col)
		var code:String = String(rk.code)
		var pop := 1.0 + 0.28 * clampf(sr.pop_timer / 0.45,0.0,1.0)
		var f_sz := roundi((30.0 if code.length() == 1 else (25.0 if code.length() == 2 else 21.0)) * pop)
		var rc := Vector2(1204.0,130.0)
		draw_circle(rc,27.0,Color(0.02,0.03,0.06,0.46))
		draw_arc(rc,28.5,0.0,TAU,24,Color(r_col,0.28),1.2,true)
		draw_arc(rc,25.0,-PI * 0.5,TAU - PI * 0.5,24,Color(0.12,0.16,0.26,0.62),3.2,true)
		draw_arc(rc,25.0,-PI * 0.5,-PI * 0.5 + TAU * sr.progress_in_tier(),24,r_col,3.8,true)
		label(rc.x + 1.0,rc.y + float(f_sz) * 0.34 + 1.0,code,f_sz,Color(0,0,0,0.82),true)
		label(rc.x,rc.y + float(f_sz) * 0.34,code,f_sz,r_col,true)
		label(rc.x,rc.y + 42.0,"%d HITS" % maxi(d.combo_hits,1),11,WHITE,true)
		if sr.note_timer > 0.0 and sr.last_bonus_note != "":
			label(rc.x,rc.y + 56.0,sr.last_bonus_note,9,GOLD,true)
		return
	if d.combo_hits<2: return
	var hits_c:int = d.combo_hits
	var rank_txt := "C"
	var sub_txt := "KHỞI THẾ"
	var r_col := WHITE
	if hits_c>=22:
		rank_txt = "SSS"
		sub_txt = "TUYỆT ĐỈNH!"
		r_col = GOLD
	elif hits_c>=16:
		rank_txt = "SS"
		sub_txt = "THẦN SẦU"
		r_col = Color("ff8c52")
	elif hits_c>=11:
		rank_txt = "S"
		sub_txt = "BÁ VƯƠNG"
		r_col = CYAN
	elif hits_c>=7:
		rank_txt = "A"
		sub_txt = "TUYỆT KỸ"
		r_col = Color("9df7c8")
	elif hits_c>=4:
		rank_txt = "B"
		sub_txt = "LIÊN KÍCH"
		r_col = Color("b8d8ff")
	var box := Rect2(1144,136,118,54)
	glass_plate(box,r_col,7.0,0.72)
	label(1172,169,rank_txt,23 if rank_txt.length()<3 else 19,r_col,true)
	label(1228,158,str(hits_c)+" HITS",11,WHITE,true)
	label(1228,172,sub_txt,9,r_col,true)
	var rem_r:float = clampf(float(d.combo_timer)/270.0,0.0,1.0)
	meter(1154,180,98,3,rem_r,r_col,BOSS_RAIL)

func show_lobby_toast(title:String,sub:String,col:=GOLD,dur:=1.85):
	lobby_toast_title = title
	lobby_toast_sub = sub
	lobby_toast_col = col
	lobby_toast_max = maxf(0.4,dur)
	lobby_toast_t = lobby_toast_max
	queue_redraw()

func trigger_dialogue(speaker:String,tag:String,line:String,is_boss:=false,dur:=2.25):
	if host and host.fx.reduced: return
	if line=="": return
	voice_speaker = speaker
	voice_tag = tag
	voice_line = line
	voice_is_boss = is_boss
	voice_max = dur
	voice_timer = dur

func draw_battle_dialogue(d):
	if host.fx.reduced or d.outcome!="" or skill_bar.open: return
	# 1. Sleek Compact Cinema Letterbox + Top-Right Skill Cut-In Card on ALL 24 Signature Skills!
	if d.TechniqueSpec.is_tech_action(d.action) and d.age<=24:
		var td:Array = d.TechniqueSpec.timing_for(d.action)
		var s_w := smoothstep(0.0,4.0,float(d.age))*(1.0-smoothstep(float(td[0])+6.0,float(td[1]),float(d.age)))
		if s_w>0.02:
			draw_rect(Rect2(0,0,1280,10.0*s_w),Color(0.02,0.03,0.08,0.76*s_w))
			draw_rect(Rect2(0,720.0-10.0*s_w,1280,10.0*s_w),Color(0.02,0.03,0.08,0.76*s_w))
			var h_idx:int = clampi(d.hero_id,0,d.HeroSpec.COUNT-1)
			var st_s:Array = d.HeroSpec.STYLES[h_idx]
			var s_col := Color(String(st_s[4]))
			var x_s := lerpf(1285.0,992.0,s_w)
			var sk_id:int = clampi(d.tech.active_id,1,d.TechniqueSpec.COUNT)
			draw_rect(Rect2(x_s,16,268,36),Color(0.02,0.03,0.07,0.64 * s_w))
			draw_rect(Rect2(x_s,16,3.0,36),Color(s_col,s_w))
			SkillBar.draw_skill_art(self,Rect2(x_s + 8,20,28,28),sk_id)
			label(x_s + 44,32,d.HeroSpec.NAMES[h_idx].to_upper(),8,Color(GOLD,s_w))
			label(x_s + 44,46,d.TechniqueSpec.NAMES[sk_id],12,Color(WHITE,s_w))
	# 2. Wave-14D Clean Cinema Subtitle Strip (strict zero ghost backdrop when hidden or during intro)
	if voice_timer<=0.06 or voice_line=="" or host.intro_timer>0.0: return
	var u_v:float = 1.0-clampf(voice_timer/maxf(0.2,voice_max),0.0,1.0)
	var fade_v := clampf(smoothstep(0.0,0.06,u_v)*(1.0-smoothstep(0.78,0.95,u_v)),0.0,1.0)
	if fade_v<=0.06: return
	var h_id2:int = clampi(d.hero_id,0,d.HeroSpec.COUNT-1)
	var accent_v := RED if voice_is_boss else Color(String(d.HeroSpec.STYLES[h_id2][4]))
	var slide_y := (1.0 - smoothstep(0.0,0.12,u_v)) * 10.0
	var box_v := Rect2(370,582 + slide_y,540,26)
	draw_rect(box_v,Color(0.02,0.03,0.08,0.68 * fade_v))
	draw_rect(Rect2(box_v.position.x,box_v.position.y + 3.0,2.5,box_v.size.y - 6.0),Color(accent_v,0.95 * fade_v))
	var line_short := voice_line if voice_line.length() <= 58 else voice_line.substr(0,56) + "…"
	var sub_txt := "%s  ·  « %s »" % [voice_speaker,line_short]
	label(640,599 + slide_y,sub_txt,10,Color(RED if voice_is_boss else WHITE,fade_v),true)

func draw_onboarding_overlay():
	# Wave-10E: Concise 30-second 3-card quick onboarding card (shown once on first live launch, reopenable via [?])
	draw_rect(Rect2(0,0,1280,720),Color(0.02,0.03,0.08,0.78))
	glass_plate(Rect2(190,142,900,432),GOLD,14.0,0.92)
	diamond(640,142,7.0,GOLD)
	label(640,188,"NHẬP MÔN NHANH  ·  ECLIPSE: ASCENSION",14,GOLD,true)
	label(640,224,"3 NGUYÊN TẮC LÀM CHỦ CHIẾN TRƯỜNG",26,WHITE,true)
	var cards := [
		["1 · DI CHUYỂN & KHÔNG CHIẾN",CYAN,"WASD · Shift Né · Space×2 Bay","J / K combo đất & trên không\nBổ xuống khi đang bay tạo hố chấn địa"],
		["2 · PHẢN ĐÒN & ĐOẠT ẤN",GOLD,"F Phản đúng nhịp · E Trả ấn","Swordsman Boss có Liên Phản ×3 phá thế\nNhấn [E] khi Boss choáng để Trảm Kết Liễu"],
		["3 · TUYỆT KỸ & TỔ ĐỘI",Color("d67cff"),"1–4 Chiêu · C/V Đổi · Q Tận Nhật","Kết hợp nguyên tố & Hợp Kích [G]\nVượt [L] Tháp Nhật Thực gom ✦ Mảnh"]
	]
	for ci in 3:
		var r := Rect2(226.0 + float(ci) * 282.0,256.0,264.0,224.0)
		var cc:Color = cards[ci][1]
		glass_plate(r,cc,9.0,0.76)
		draw_rect(Rect2(r.position.x,r.position.y,r.size.x,4.0),cc)
		label(r.position.x + r.size.x * 0.5,r.position.y + 38.0,String(cards[ci][0]),12,cc,true)
		draw_line(Vector2(r.position.x + 22.0,r.position.y + 56.0),Vector2(r.end.x - 22.0,r.position.y + 56.0),Color(cc,0.40),1.0)
		label(r.position.x + r.size.x * 0.5,r.position.y + 92.0,String(cards[ci][2]),12,WHITE,true)
		var lines_b := String(cards[ci][3]).split("\n")
		for li in lines_b.size():
			label(r.position.x + r.size.x * 0.5,r.position.y + 132.0 + float(li) * 24.0,lines_b[li],11,Color("d4e2f8"),true)
	sleek_button("onb_ok",ONBOARDING_CLOSE,GOLD,0.92,true)
	label(640,ONBOARDING_CLOSE.position.y + 27.0,"ENTER  ·  BẮT ĐẦU CHIẾN ĐẤU",14,WHITE,true)
	label(640,564,"Có thể xem lại bất cứ lúc nào qua nút [?] góc trên bên phải Sảnh",10,Color("a8b8d6"),true)

func draw_ult_cutin(d):
	if host.fx.reduced or d.outcome!="" or d.action!="totality" or d.hero_id<=0: return
	var age_f := float(d.age)
	var h_id:int = clampi(d.hero_id,0,d.HeroSpec.COUNT-1)
	var st:Array = d.HeroSpec.STYLES[h_id]
	var sig_col := Color(String(st[4]))
	var bar_w := smoothstep(0.0,6.0,age_f)*(1.0-smoothstep(34.0,48.0,age_f))
	if bar_w>0.02:
		draw_rect(Rect2(0,0,1280,14.0*bar_w),Color(0.02,0.03,0.08,0.86*bar_w))
		draw_rect(Rect2(0,720.0-14.0*bar_w,1280,14.0*bar_w),Color(0.02,0.03,0.08,0.86*bar_w))
	if age_f<=30.0:
		var slide := smoothstep(0.0,5.0,age_f)*(1.0-smoothstep(23.0,30.0,age_f))
		var x0 := lerpf(1290.0,884.0,slide)
		var panel := Rect2(x0,14,378,46)
		glass_plate(panel,sig_col,7.0,0.88*slide)
		SkillBar.draw_portrait(self,Rect2(x0+6,19,36,36),h_id,d.weapon,false)
		label(x0+50,32,"CHIÊU CUỐI ĐỘC QUYỀN  •  "+d.HeroSpec.NAMES[h_id].to_upper(),9,GOLD)
		label(x0+50,49,d.HeroSpec.ULT_TITLES[h_id],13,WHITE)
	# Screen-corner Dimensional Glass-Shatter Shards at Ultimate Contact (ticks 17..28)
	if age_f>=17.0 and age_f<=28.0:
		var sh_a := 1.0-smoothstep(18.0,28.0,age_f)
		for sx in [-1.0,1.0]:
			for sy in [-1.0,1.0]:
				var s_x:float = float(sx)
				var s_y:float = float(sy)
				var p_c := Vector2(640.0+s_x*560.0,360.0+s_y*285.0)
				draw_colored_polygon(PackedVector2Array([
					p_c,p_c+Vector2(-s_x*68.0,s_y*12.0),p_c+Vector2(-s_x*28.0,-s_y*54.0)
				]),Color(sig_col.r,sig_col.g,sig_col.b,0.34*sh_a))
