extends Control

const Bindings = preload("res://game/input/bindings.gd")
const SkillBar = preload("res://game/ui/skill_bar.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")
const Hours = preload("res://game/core/hours.gd")
const HEROES = preload("res://game/assets/portraits/heroes.png")
const BOSSES = preload("res://game/assets/portraits/bosses.png")
# Nắng, mực, xương, trăng, lửa. Cả giao diện chỉ dùng năm màu này.
const GOLD = Color("ffb43a")
const INK = Color("0d0a12e0")
const WHITE = Color("efe9e1")
const CYAN = Color("c3d4f2")
const RED = Color("ff6a4d")
const BOSS_RAIL = Color("5b5264")
const DIM = Color("b9b0ad")
# Phần giữa phía trên để trống cho đầu của đối thủ.
const BOSS_HEADER = Rect2(40,24,420,56)
const BOSS_CUE = Rect2(440,588,400,44)
const BOSS_TRACK = Rect2(440,624,400,6)
const CUE_SIZE = 20
const LOBBY_PLAY = Rect2(52,206,330,54)
const LOBBY_NAV_BOSSES = Rect2(52,266,330,42)
const LOBBY_NAV_LOADOUT = Rect2(52,310,330,42)
const LOBBY_NAV_TOWER = Rect2(52,354,330,42)
const LOBBY_NAV_TRAIN = Rect2(52,398,330,42)
const LOBBY_NAV_MENU = Rect2(52,442,330,42)
const LOBBY_BOSS_PREV = Rect2(20,640,44,48)
const LOBBY_BOSS_CURRENT = Rect2(820,500,420,112)
const LOBBY_BOSS_NEXT = Rect2(1216,640,44,48)
const LOBBY_HELP = Rect2(1120,22,130,44)
const LOBBY_PANEL_RECT = Rect2(64,28,1152,676)
const LOBBY_PANEL_CLOSE = Rect2(1096,40,120,44)
const LOBBY_BOSSES_PLAY = Rect2(1008,636,208,52)
const LOBBY_BOSSES_SCALE = Rect2(760,636,230,52)
const LOBBY_MENU_RECT = Rect2(64,28,1152,676)
const LOBBY_MIXER_RECT = Rect2(84,452,1112,140)
const LOBBY_MENU_DISPLAY = Rect2(84,616,360,46)
const LOBBY_SKILLS = Rect2(84,556,520,84)
const LOBBY_SCALE = Rect2(700,592,240,46)
const LOBBY_STUDIO = Rect2(956,592,150,46)
const LOBBY_INSPECT = Rect2(1112,592,100,46)
const LOBBY_TOWER = Rect2(700,196,510,120)
const LOBBY_SUMMARY_BOX = Rect2(700,336,510,150)
const LOBBY_SQUAD_BOX = Rect2(700,196,510,196)
const LOBBY_AURA = Rect2(700,420,510,86)
const LOBBY_RELICS_BOX = Rect2(700,196,510,206)
const LOBBY_MODS_BOX = Rect2(700,424,510,110)
const RESULT_NEXT_BTN = Rect2(60,628,250,50)
const RESULT_RETRY_BTN = Rect2(330,628,170,50)
const RESULT_LOBBY_BTN = Rect2(520,628,170,50)
const TOWER_ENDLESS_BTN = Rect2(60,520,420,52)
const ONBOARDING_CLOSE = Rect2(96,612,260,54)
const PAUSE_ITEMS := [["resume","Chơi tiếp","Esc","Start"],["again","Đấu lại từ đầu","R","A"],["skills","Đổi chiêu","N",""],
	["controls","Phím và âm thanh","C","X"],["photo","Chụp ảnh","F12",""],["lobby","Về sảnh","M","Back"]]
const LOBBY_MENU_ITEMS := [
	["fierce","Đối thủ dữ hơn",0,0],
	["assist","Trợ lực",0,1],
	["drill","Tập một đòn",0,2],
	["lesson","Học đoạt ấn",0,3],
	["controls","Phím và tay cầm",0,4],
	["skills","Đổi bốn chiêu",1,0],
	["studio","Mô hình của bạn",1,1],
	["inspect","Ngắm nhân vật",1,2],
	["help","Cách chơi",1,3],
	["close","Trở về",1,4],
	["fx","Hiệu ứng",2,0],
	["calm","Rung màn hình",2,1],
	["sound","Âm thanh",2,2],
	["low","Hình ảnh",2,3],
	["quit","Thoát game",2,4]
]
const BOSS_ACCENTS := {
	"knight":Color("ffb84d"),"dragon":Color("ff6a2c"),"empress":Color("a8e4ff"),
	"shogun":Color("ff5c6e"),"archon":Color("cfe6ff"),"storm":Color("a98cff"),
	"construct":Color("ffd166"),"behemoth":Color("5fd6c6"),"kirin":Color("bcd3ef"),
	"fox":Color("ff9ec4"),"duelist":Color("b59aff"),"titan":Color("7fd0b8"),
	"sky_wyvern":Color("7fb0e6"),"arachnid":Color("d18af0"),"eldritch":Color("f2a0d0")
}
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
var font:Font = preload("res://game/assets/fonts/AlegreyaSans-Medium.ttf")
var bold:Font = preload("res://game/assets/fonts/AlegreyaSans-Bold.ttf")
var soft:Font = preload("res://game/assets/fonts/AlegreyaSans-Italic.ttf")
var gothic := FontVariation.new()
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
var impact_flash_col := Color("ff6a4d")
var impact_flash_style := "standard"
# Vị trí mặt trời trên cung giờ, trượt theo đối thủ đang chọn.
var sun_at := 0.0
var result_t := 0.0
# Âm là chưa chạy. Từ 0 trở lên là số giây đã xem đoạn kết.
var epilogue := -1.0
var pad_hints := false:
	set(value):
		if pad_hints==value: return
		pad_hints = value
		queue_redraw()

func _init():
	var ts := TextServerManager.get_primary_interface()
	gothic.base_font = preload("res://game/assets/fonts/GrenzeGotisch.ttf")
	gothic.variation_opentype = {ts.name_to_tag("wght"):520}
	gothic.opentype_features = {ts.name_to_tag("lnum"):1}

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

func hours_back() -> int:
	return host.profile.hours() if host else 0

# align: 0 trái, 1 giữa, 2 phải
func ink(p:Vector2,words:String,size:int,color:=WHITE,align:=0,face:Font=null,shadow:=0.62):
	var f:Font = face if face else font
	if align>0: p.x -= f.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*(0.5 if align==1 else 1.0)
	if shadow>0.0:
		draw_string_outline(f,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,maxi(4,size/6),Color(0.05,0.03,0.07,shadow*color.a))
	draw_string(f,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func wide(words:String,size:int,face:Font=null) -> float:
	return (face if face else font).get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func label(x:float,y:float,words:String,size:=18,color:=WHITE,center:=false):
	ink(Vector2(x,y),words,maxi(14,size),color,1 if center else 0)

func para(p:Vector2,words:String,size:int,color:Color,width:float,face:Font=null,gap:=1.34) -> float:
	var line := ""
	for word in words.split(" "):
		var next := word if line=="" else line+" "+word
		if line!="" and wide(next,size,face)>width:
			ink(p,line,size,color,0,face)
			p.y += size*gap
			line = word
		else: line = next
	if line!="":
		ink(p,line,size,color,0,face)
		p.y += size*gap
	return p.y

func diamond(x:float,y:float,r:float,c:Color):
	if r<0.25: return
	var p := Vector2(x,y)
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func ui_hover(key:String,rect:Rect2) -> float:
	var inside:bool = rect.has_point(mouse_pos)
	var cur := float(hover_weights.get(key,0.0))
	var tgt := 1.0 if inside else 0.0
	hover_weights[key] = lerpf(cur,tgt,0.24)
	return float(hover_weights[key])

func veil(alpha:=0.86):
	draw_rect(Rect2(0,0,1280,720),Color(0.045,0.032,0.062,alpha))

func side_shade(width:float,alpha:float,right:=false):
	var dark := Color(0.045,0.032,0.062,alpha)
	var clear := Color(dark,0.0)
	var mid := Color(dark,alpha*0.62)
	var x0 := 1280.0 if right else 0.0
	var dir := -1.0 if right else 1.0
	for seg in [[0.0,0.45,dark,mid],[0.45,1.0,mid,clear]]:
		var a:float = x0+dir*width*float(seg[0])
		var b:float = x0+dir*width*float(seg[1])
		draw_polygon(PackedVector2Array([Vector2(a,0),Vector2(b,0),Vector2(b,720),Vector2(a,720)]),
			PackedColorArray([seg[2],seg[3],seg[3],seg[2]]))

func shade(y:float,edge:float,opacity:float):
	var dark := Color(0.045,0.032,0.062,opacity)
	var clear := Color(dark,0.0)
	draw_polygon(PackedVector2Array([Vector2(0,y),Vector2(1280,y),Vector2(1280,edge),Vector2(0,edge)]),
		PackedColorArray([dark,dark,clear,clear]))

# Mặt trời nhỏ: k=0 còn bị che, k=1 đã sáng hẳn.
func sun_mark(p:Vector2,r:float,k:float,color:=GOLD):
	draw_circle(p,r,color,true,-1.0,true)
	if k<0.98:
		draw_circle(p+Vector2(r*(0.36+1.9*k),-r*(0.24+0.9*k)),r*0.98,Color("171120"),true,-1.0,true)

func slab(key:String,rect:Rect2,active:=false,color:=WHITE) -> float:
	var h := ui_hover(key,rect)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color,0.05+0.09*h+(0.08 if active else 0.0))
	box.set_corner_radius_all(6)
	draw_style_box(box,rect)
	return h

# Nút chính: nền nắng, chữ mực.
func main_button(key:String,rect:Rect2,words:String,hint:=""):
	var h := ui_hover(key,rect)
	var box := StyleBoxFlat.new()
	box.bg_color = GOLD.lightened(0.18*h)
	box.set_corner_radius_all(6)
	draw_style_box(box,rect)
	var y := rect.get_center().y+8.0
	ink(Vector2(rect.position.x+20,y),words,23,Color("171120"),0,bold,0.0)
	if hint!="": ink(Vector2(rect.end.x-16,y-1),hint,16,Color("4a3414"),2,bold,0.0)

func plain_button(key:String,rect:Rect2,words:String,hint:="",active:=false,color:=WHITE):
	var h := slab(key,rect,active)
	var y := rect.get_center().y+7.0
	ink(Vector2(rect.position.x+16,y),words,20,color.lerp(GOLD,h))
	if hint!="": ink(Vector2(rect.end.x-14,y-1),hint,15,DIM,2)

func hero_face(rect:Rect2,id:int,tint:=Color.WHITE):
	draw_texture_rect_region(HEROES,rect,Rect2(160*(id%4),160*(id/4),160,160),tint)

func boss_face(rect:Rect2,id:int,tint:=Color.WHITE):
	draw_texture_rect_region(BOSSES,rect,Rect2(288*(id%5),180*(id/5),288,180),tint)

func bar(rect:Rect2,ratio:float,color:Color,trail:=-1.0,trail_color:=WHITE):
	draw_rect(rect.grow(1.0),Color(0.05,0.03,0.07,0.72))
	if trail>ratio+0.002: draw_rect(Rect2(rect.position,Vector2(rect.size.x*clampf(trail,0,1),rect.size.y)),Color(trail_color,0.75))
	draw_rect(Rect2(rect.position,Vector2(rect.size.x*clampf(ratio,0,1),rect.size.y)),color)

func meter(x:float,y:float,w:float,h:float,t:float,c:Color,_track:=INK,_notches:=0,trail:=-1.0):
	bar(Rect2(x,y,w,h),t,c,trail)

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
	if d.action=="echo": return "Đang trả ấn "+d.echo_spec(d.held_echo).title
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
		"circle": return "Giáp đã vỡ. Để dành ấn sóng." if d.state=="break" else "Trả ấn sóng để phá giáp nó."
		"seal": return "Trả ấn để hồi tối đa 14 máu."
		_: return "Trả ấn mạnh hơn khi nó lấy đà."

func seal_age(d) -> int:
	return host.fx.seal_age(d)

func seal_center(_i:int) -> Vector2:
	return SkillBar.WUKONG_ECHO_RECT.get_center()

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
		return "Kế, sắp mất" if next else "Sắp mất"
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
		if i>0 and p!=previous: draw_line(previous,p,Color(GOLD,0.15*i),0.8+0.5*i,true)
		previous = p
	sun_mark(previous,6.0,1.0)

func echo_panel(d):
	var key := echo_key(d)
	var counter_on:bool = d.counter>1 and d.action in ["idle","parry"] and d.state!="shift" and d.outcome==""
	var right := Vector2(1240,622)
	if counter_on:
		ink(right,button("light")+"  Phản kích ngay",20,GOLD,2,bold)
		return
	if d.echoes.is_empty():
		if d.training and d.ticks<empty_echo_until: ink(right,empty_echo_label(d),17,DIM,2)
	else:
		var words:String = d.echo_spec(d.next_echo()).title
		ink(right,(key+"  Trả ấn " if key!="" else "Đang giữ ")+words.to_lower(),18,WHITE if key!="" else DIM,2)
	if d.training:
		var tip := echo_tip(d)
		if tip!="": ink(right-Vector2(0,26),tip,16,CYAN,2)

func boss_hint(d) -> String:
	if d.outcome!="": return ""
	if d.furnace and d.furnace.hot(d.ground(d.hero),d.HERO_RADIUS):
		var is_storm:bool = d.encounter.map_theme in [3,6]
		if d.furnace.burning>0: return ("Ra khỏi bão" if d.encounter.map_theme==6 else "Ra khỏi vùng sấm") if is_storm else "Ra khỏi dung nham"
		if not d.caught(): return "Ra khỏi vùng kẻ vạch"
	if d.state!="wind": return ""
	if not d.caught(): return "ngoài tầm"
	if d.move in ["ring","landing","snow"]: return "sóng sát đất" if d.hero.y>0 else "nhảy hoặc né"
	return "trên không vẫn trúng" if d.hero.y>0 else "phản hoặc né"

func boss_panel(d):
	var shake := Vector2(sin(host.time*58.0)*boss_bar_shake*3.0,0) if boss_bar_shake>0.01 else Vector2.ZERO
	var p := BOSS_HEADER.position+shake
	ink(p+Vector2(0,28),d.encounter.title,32,WHITE,0,gothic)
	var name_w := wide(d.encounter.title,32,gothic)
	if d.phase>1: ink(p+Vector2(name_w+14,27),"giận dữ",18,RED,0,soft)
	var hp:float = float(d.bhp)/float(maxi(1,d.max_bhp))
	var track := Rect2(p+Vector2(0,40),Vector2(BOSS_HEADER.size.x,8))
	bar(track,hp,RED if d.phase>1 else Color("d9482f"),boss_hp_trail)
	if d.phase==1: draw_line(track.position+Vector2(track.size.x*0.5,-2),track.position+Vector2(track.size.x*0.5,10),WHITE,1.5)
	var tired:float = clampf(float(d.stagger)/100.0,0,1)
	bar(Rect2(p+Vector2(0,52),Vector2(BOSS_HEADER.size.x,3)),tired,GOLD)
	var tags:PackedStringArray = []
	if host.tower.active:
		var floor_n:int = int(host.tower.current_floor_info().floor)
		tags.append("Tháp, tầng %d"%floor_n)
	if host.squad.boss_aura!="" and host.squad.ELEM_META.has(host.squad.boss_aura):
		tags.append("Đang dính "+String(host.squad.ELEM_META[host.squad.boss_aura].name).to_lower())
	if host.squad.is_shredded(): tags.append("Giáp mỏng đi")
	if not tags.is_empty(): ink(p+Vector2(0,76),", ".join(tags),16,DIM)
	cue_panel(d)

func cue_panel(d):
	var hint := boss_hint(d)
	if hint!="":
		var wave:bool = d.move in ["ring","landing","snow"]
		var burning:bool = d.furnace!=null and d.furnace.burning>0
		var window := 13 if d.assist else 9
		var can_parry:bool = not burning and d.state=="wind" and d.moves.has(d.move) and d.moves[d.move].kind!="circle" and d.caught()
		var now:bool = can_parry and d.left<=window
		var move = d.moves.get(d.move,null)
		var what:String = {6:"Bão tuyết",3:"Sấm"}.get(d.encounter.map_theme,"Dung nham") if burning else (move.title if move else "")
		var done:float = float(d.furnace.burning)/float(d.furnace.BURN_TICKS) if burning else 1.0-float(d.left)/float(maxi(1,d.duration))
		var c := GOLD if wave or now else RED
		if now: ink(Vector2(640,614),button("parry")+"  Phản!",30,GOLD,1,gothic)
		else:
			var w := wide(what,CUE_SIZE)+16+wide(hint,CUE_SIZE,bold)
			ink(Vector2(640-w*0.5,614),what,CUE_SIZE,WHITE)
			ink(Vector2(640+w*0.5,614),hint,CUE_SIZE,c,2,bold)
		bar(BOSS_TRACK,done,c)
		if can_parry:
			var zone := clampf(float(window)/float(maxi(1,d.duration)),0.06,0.42)*BOSS_TRACK.size.x
			draw_rect(Rect2(BOSS_TRACK.end.x-zone,BOSS_TRACK.position.y-3,zone,2),GOLD)
			draw_rect(Rect2(BOSS_TRACK.end.x-zone,BOSS_TRACK.position.y-3,2,12),GOLD)
	elif d.state=="break": ink(Vector2(640,616),"Đã vỡ thế, đánh đi",24,GOLD,1,gothic)
	elif d.state=="shift":
		var words := "Đang đổi thế, chưa đánh được"
		if d.furnace: words = "Gió đổi chiều, chưa đánh được"
		if d.mirrors: words = "Gương đang xoay, chưa đánh được"
		ink(Vector2(640,616),words,19,CYAN,1)

func lesson_lines(d) -> Array:
	var exit_keys := "Start rồi Back" if pad_hints else "Esc rồi M"
	if returned:
		return ["Trả được rồi","Thử phản kích rồi trả ấn lần nữa.",exit_keys+"   Về sảnh để khiêu chiến."]
	if d.action=="echo":
		return ["Trả ấn","Đang trả "+d.echo_spec(d.held_echo).title+".","Nếu bị ngắt, hãy đoạt ấn mới."]
	if not d.echoes.is_empty():
		var use := button("echo")+"   Trả ấn khi nút sáng."
		if d.state=="shift": use = "Chờ chuyển pha xong để trả ấn."
		var follow := "Giữ ấn đến lúc đối thủ lấy đà."
		if d.counter>1 and d.action in ["idle","parry"]:
			follow = button("light")+"   Phản kích vẫn giữ ấn."
		return ["Giờ thì trả ấn",use,follow]
	var parry := button("parry")
	if d.state=="wind":
		if not d.caught():
			return ["Đoạt ấn trước","Bạn đã ra ngoài đường kiếm.","Đón nhát kế tiếp ở gần Kỵ Sĩ."]
		if d.action=="parry":
			return ["Đoạt ấn trước","Đã vào thế phản.","Nếu trượt, thử lại ở nhát kế."]
		if d.action=="idle" and d.parry_cd<=1 and d.left<=(13 if d.assist else 9):
			return ["Đoạt ấn trước",parry+"   Phản ngay!","Bấm một lần, không cần giữ."]
	if d.state=="recover" and d.hits>0:
		return ["Đoạt ấn trước","Chờ nhát sau rồi thử lại.","Bạn luôn còn ít nhất 1 máu."]
	return ["Đoạt ấn trước","Nhìn thanh báo dưới tên Kỵ Sĩ.",parry+"   Phản khi thanh vào ô cuối."]

func lesson_panel(d):
	var lines := lesson_lines(d)
	ink(Vector2(1240,60),lines[0],28,GOLD if not returned else WHITE,2,gothic)
	ink(Vector2(1240,92),lines[1],20,WHITE,2)
	ink(Vector2(1240,118),lines[2],18,DIM,2)

func art_hint(d) -> String:
	var light:String = "Phản kích" if d.counter>0 else d.art_name("comet")+" (%d)"%d.WeaponSpec.COST.comet
	return "%s  %s     %s  %s (%d)"%[button("light"),light,button("heavy"),d.art_name("tide"),d.WeaponSpec.COST.tide]

func player_panel(d):
	var shake := Vector2(sin(host.time*62.0)*hero_bar_shake*3.0,0) if hero_bar_shake>0.01 else Vector2.ZERO
	var x := 40.0+shake.x
	var low:bool = d.hp<=30
	if d.ticks<damage_until and damage_source!="":
		var fade:float = 1.0 if host.fx.reduced else clampf(float(damage_until-d.ticks)/18.0,0.0,1.0)
		var top := 592.0 if not (host.live_wide_default and d.outcome=="") else 566.0
		ink(Vector2(x,top),damage_text+"  "+source_title(d,damage_source).to_lower(),18,Color(RED,fade))
	ink(Vector2(x,660),str(d.hp),40,RED if low else WHITE,0,gothic)
	var hero_name:String = "Luyện tập" if d.training else String(d.HeroSpec.NAMES[clampi(d.hero_id,0,d.HeroSpec.COUNT-1)])
	var nx := x+wide(str(d.hp),40,gothic)+12
	ink(Vector2(nx,658),hero_name+(", trợ lực" if d.assist and not d.training else ""),17,DIM)
	ink(Vector2(x+280,658),"%d:%02d"%[d.ticks/3600,(d.ticks/60)%60],17,DIM,2)
	bar(Rect2(x,670,280,9),float(d.hp)/100.0,RED if low else WHITE,hero_hp_trail,RED)
	var full:bool = d.energy>=100
	bar(Rect2(x,684,200,5),float(d.energy)/100.0,GOLD.lightened(0.25) if full else GOLD)
	for cost in d.WeaponSpec.COST.values():
		var cx:float = x+2.0*float(cost)
		draw_line(Vector2(cx,683),Vector2(cx,690),Color(0.05,0.03,0.07,0.9),1.5)
	var most:int = 2 if d.agile_combat else 1
	var left:int = d.dash_charges if d.agile_combat else (1 if d.dash_cd<=0 else 0)
	for i in most:
		draw_circle(Vector2(x+218+i*16,686),4.5,CYAN if i<left else BOSS_RAIL,true,-1.0,true)
	if not d.locked: ink(Vector2(x+280,692),button("lock")+" khóa",14,DIM,2)
	for i in 2:
		var id:int = d.skills.active[i]
		if id==0: continue
		var ready:bool = d.action=="idle" and d.skills.reason(d,id)==""
		ink(Vector2(x+i*150,712),host.controls.bindings.skill_label(pad_hints,i)+"  "+d.SkillSpec.NAMES[id],15,WHITE if ready else DIM)
	if d.drill!="" and not lesson and not d.guard and d.state!="wind":
		ink(Vector2(640,616),"Đang tập "+String(d.moves[d.drill].title).to_lower()+".  "+("Start" if pad_hints else "Esc")+"  đổi đòn",17,DIM,1)

func lock_reticle(d,p:Vector2):
	var winding:bool = d.state=="wind" and d.outcome==""
	var window := 13 if d.assist else 9
	var can_parry:bool = winding and d.moves.has(d.move) and d.moves[d.move].kind!="circle"
	var now:bool = can_parry and d.left<=window
	if winding:
		# Vòng khép dần. Khép kín đúng lúc là phản được.
		var done := clampf(1.0-float(d.left)/float(maxi(1,d.duration)),0.0,1.0)
		draw_arc(p,20.0,0,TAU,40,Color(0.05,0.03,0.07,0.5),4.0,true)
		draw_arc(p,20.0,-PI*0.5,-PI*0.5+TAU*done,40,GOLD if now else RED,3.0,true)
	if now: sun_mark(p,9.0,1.0)
	else: draw_circle(p,3.2,WHITE if d.state!="break" else GOLD,true,-1.0,true)

func callout_banner():
	var life := clampf(timer/0.81,0.0,1.0)
	var alpha := 1.0 if host.fx.reduced else clampf(life*2.6,0.0,1.0)
	var d = host.duel
	if d.outcome=="":
		# Tên chiêu đã hiện to ở ngay chỗ này rồi.
		if d.action=="totality": return
		if d.TechniqueSpec.is_tech_action(d.action) and note==d.TechniqueSpec.NAMES[clampi(d.tech.active_id,1,d.TechniqueSpec.COUNT)]: return
	ink(Vector2(640,566),note,19,Color(GOLD if note.to_lower().contains("vỡ giáp") else WHITE,alpha),1)

func speed_edges(d):
	if host.fx.reduced or host.profile.fields.low or d.action not in ["dash","totality"]: return
	var c := Vector2(640,360)
	var spin:float = float(int(d.ticks/2))*0.618
	for i in 16:
		var a:float = TAU*float(i)/16.0+sin(float(i)*3.7+spin)*0.12
		var e := Vector2(cos(a),sin(a))
		var reach:float = 0.90+0.08*absf(sin(float(i)*2.3+spin))
		var side := Vector2(-e.y,e.x)*2.6
		draw_colored_polygon(PackedVector2Array([c+Vector2(e.x*640,e.y*360)*reach,c+Vector2(e.x*780,e.y*450)+side,c+Vector2(e.x*780,e.y*450)-side]),Color(WHITE,0.13))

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
		return {"code":"S+","color":GOLD,"title":"Không chê được"}
	elif score >= 62:
		return {"code":"S","color":CYAN,"title":"Rất đẹp"}
	elif score >= 38:
		return {"code":"A","color":Color("a6e68a"),"title":"Đẹp"}
	return {"code":"B","color":Color("c8d2e6"),"title":"Qua được"}

func click_result_action(pt:Vector2) -> String:
	if RESULT_RETRY_BTN.has_point(pt): return "retry"
	if RESULT_NEXT_BTN.has_point(pt): return "next"
	if RESULT_LOBBY_BTN.has_point(pt): return "lobby"
	return ""

# Cung giờ. Đường chân trời, mười lăm vạch, mặt trời đứng ở giờ đang chọn.
func hour_pos(i:float) -> Vector2:
	var x := 88.0+i*78.857
	return Vector2(x,642.0+34.0*pow((x-640.0)/552.0,2.0))

func hour_rect(i:int) -> Rect2:
	return Rect2(hour_pos(i)-Vector2(36,30),Vector2(72,72))

func click_hour(pt:Vector2) -> int:
	for i in Hours.ORDER.size():
		if hour_rect(i).has_point(pt): return i
	return -1

func hour_arc(sel:int,shift:=Vector2.ZERO,fresh:=-1,clickable:=true):
	var before := PackedVector2Array()
	for i in 57: before.append(hour_pos(float(i)*0.25)+shift)
	draw_polyline(before,Color(0.05,0.03,0.07,0.55),4.0,true)
	draw_polyline(before,Color(WHITE,0.42),1.4,true)
	for i in Hours.ORDER.size():
		var id:String = Hours.ORDER[i]
		var p := hour_pos(i)+shift
		var won:bool = host.profile.beaten(id)
		var open:bool = host.profile.unlocked(id)
		var h := ui_hover("hour%d"%i,Rect2(hour_rect(i).position+shift,hour_rect(i).size)) if clickable else 0.0
		if won:
			var grow := 1.0
			if i==fresh and not host.fx.reduced: grow = smoothstep(0.6,1.5,result_t)*(1.0+0.6*(1.0-smoothstep(1.5,2.4,result_t)))
			draw_circle(p,(5.0+2.0*h)*maxf(0.01,grow),GOLD,true,-1.0,true)
		else:
			draw_circle(p,4.5+2.0*h,Color("171120"),true,-1.0,true)
			draw_arc(p,4.5+2.0*h,0,TAU,20,Color(WHITE,0.8 if open else 0.35),1.4,true)
		ink(p+Vector2(0,30),Hours.DIGITS[i],18 if i!=sel else 22,WHITE if i==sel else Color(GOLD if won else DIM,0.95 if open else 0.5),1,bold if i==sel else font)
	if sel>=0:
		var at := hour_pos(sun_at)+shift-Vector2(0,24)
		draw_circle(at,17.0,Color(GOLD,0.16),true,-1.0,true)
		sun_mark(at,11.0,1.0 if host.profile.beaten(Hours.ORDER[sel]) else 0.08)

func result_stats(d) -> String:
	var parts:PackedStringArray = ["Trận kéo dài "+Hours.clock(d.ticks),"đánh trúng %d lần"%d.landed]
	if d.parries>0: parts.append("phản %d lần"%d.parries)
	if d.dodges>0: parts.append("né đẹp %d lần"%d.dodges)
	parts.append("không trúng đòn nào" if d.hits==0 else "trúng đòn %d lần"%d.hits)
	return ", ".join(parts)+"."

func win_panel(d,_mode:String):
	side_shade(860,0.9)
	shade(720,430,0.92)
	var id:String = d.encounter.id
	var i := Hours.index(id)
	var earned:bool = host.reward!=""
	var first:bool = host.fresh_hour==id
	ink(Vector2(62,96),"Đã lấy lại" if first else "Thắng lần nữa",24,CYAN,0,soft)
	ink(Vector2(60,164),Hours.NAMES[i],76,GOLD,0,gothic)
	ink(Vector2(62,212),Hours.after(id),25,WHITE,0,soft)
	var y := para(Vector2(62,268),result_stats(d),19,WHITE,400)
	var grade := compute_match_grade(d,host.style_rank.peak_rank_idx if host.style_rank else 0)
	ink(Vector2(62,y+6),"Hạng %s"%grade.code,30,grade.color,0,gothic)
	ink(Vector2(62+wide("Hạng %s"%grade.code,30,gothic)+12,y+4),String(grade.title).to_lower(),18,DIM)
	y += 44
	if host.last_boss_medals is Dictionary and bool(host.last_boss_medals.get("new_best",false)) and not first:
		ink(Vector2(62,y),"Nhanh nhất từ trước tới giờ.",19,GOLD)
		y += 28
	if earned:
		var lines := award_lines(host.profile.cleared())
		ink(Vector2(62,y),"Vừa mở: "+lines[0],19,WHITE)
		ink(Vector2(62,y+26),lines[1],17,DIM)
		y += 54
	var count := hours_back()
	ink(Vector2(62,maxf(y+10,470)),"Còn %d giờ nữa là hết một ngày."%(15-count) if count<15 else "Đủ một ngày rồi.",19,CYAN)
	hour_arc(i,Vector2(0,-94),i if first else -1,false)
	var next:bool = host.live_wide_default and not host.tower.active
	if next: main_button("res_next",RESULT_NEXT_BTN,"Giờ tiếp theo","Enter")
	plain_button("res_retry",RESULT_RETRY_BTN,"Đấu lại","A" if pad_hints else "R")
	plain_button("res_lobby",RESULT_LOBBY_BTN,"Về sảnh","Back" if pad_hints else "M")
	var oldest:bool = host.profile.oldest[host.profile.selected]
	ink(Vector2(1240,660),"← →  Khi trả ấn, dùng ấn %s trước"%("cũ nhất" if oldest else "mới nhất"),16,DIM,2)

func tower_card_rect(i:int) -> Rect2:
	return Rect2(84.0+float(i)*376.0,250.0,352.0,270.0)

func click_tower_card(pt:Vector2) -> int:
	if not host or not host.tower.active or not host.tower.picking_card:
		return -1
	for i in host.tower.current_choices.size():
		if tower_card_rect(i).has_point(pt):
			return i
	return -1

func draw_tower_cards(_d):
	veil(0.9)
	var fi:Dictionary = host.tower.current_floor_info()
	ink(Vector2(84,110),"Qua tầng %d"%int(fi.floor),54,WHITE,0,gothic)
	ink(Vector2(84,150),"Nhặt một thứ mang theo lên tầng sau.",22,DIM,0,soft)
	if not host.tower.new_aura_unlocks.is_empty():
		ink(Vector2(84,190),"Mở thêm ánh kiếm: "+", ".join(host.tower.new_aura_unlocks),19,GOLD)
	for i in host.tower.current_choices.size():
		var card:Dictionary = host.tower.current_choices[i]
		var r := tower_card_rect(i)
		var h := slab("card%d"%i,r)
		ink(r.position+Vector2(28,64),str(i+1),46,DIM.lerp(GOLD,h),0,gothic)
		ink(r.position+Vector2(28,116),String(card.title),27,WHITE,0,gothic)
		para(r.position+Vector2(28,154),String(card.desc),19,WHITE,296)
		ink(r.position+Vector2(28,246),String(card.tag),16,DIM)
	ink(Vector2(84,600),"Nhấn 1, 2, 3 hoặc bấm vào thứ bạn chọn.   M  về sảnh",18,DIM)

func draw_tower_victory():
	side_shade(1100,0.94)
	shade(720,300,0.8)
	ink(Vector2(62,130),"Lên tới đỉnh tháp",66,GOLD,0,gothic)
	ink(Vector2(62,176),"Từ đây nhìn thấy cả thành phố.",24,WHITE,0,soft)
	var rank:String = String(host.style_rank.RANKS[clampi(host.tower.best_style_idx,0,host.style_rank.RANKS.size()-1)].code)
	para(Vector2(62,240),"Cả năm tầng hết %s, cao nhất từng đạt hạng %s. Tầng xa nhất bạn từng lên là %d."%[
		Hours.clock(host.tower.total_ticks),rank,maxi(5,host.tower_meta.best_floor)],20,WHITE,560)
	if not host.tower.new_aura_unlocks.is_empty():
		ink(Vector2(62,350),"Mở thêm ánh kiếm: "+", ".join(host.tower.new_aura_unlocks),19,GOLD)
	main_button("tw_more",TOWER_ENDLESS_BTN,"Leo tiếp, không có đỉnh","E")
	ink(Vector2(62,612),"R  leo lại từ tầng một      M  về sảnh",18,DIM)

func results(d):
	if host.tower.active and d.outcome=="won":
		if host.tower.completed:
			draw_tower_victory()
			return
		if host.tower.picking_card:
			draw_tower_cards(d)
			return
	if d.outcome=="won" and not d.training:
		win_panel(d,"")
		return
	side_shade(1000,0.94)
	shade(720,420,0.8)
	var y := 120.0
	if d.training:
		ink(Vector2(62,y),"Tập xong",64,WHITE,0,gothic)
		ink(Vector2(62,y+44),String(d.moves[d.drill].title) if d.drill!="" else "Cả trận với "+d.encounter.title,22,DIM,0,soft)
	else:
		ink(Vector2(62,y),"Mặt trời vẫn đứng yên",60,WHITE,0,gothic)
		ink(Vector2(62,y+44),"%s còn giữ %s."%[d.encounter.title,Hours.name_of(d.encounter.id)],23,DIM,0,soft)
	y = para(Vector2(62,236),result_stats(d),19,WHITE,560)+22
	var move:String = damage_source if d.outcome=="lost" else rescue_source
	if move=="": move = d.last_hit if d.outcome=="lost" else d.rescue_move
	if move!="":
		var cause := "Lần đầu suýt gục là ở %s, vì "%Hours.clock(d.rescue_tick) if d.training else "Đòn cuối cùng là "
		y = para(Vector2(62,y),cause+source_title(d,move).to_lower()+".",22,RED,620)
		var advice := "Đợi thanh báo gần đầy rồi nhấn "+button("parry")+"."
		if move in ["breath","lava"]: advice = "Rời vùng kẻ vạch, hoặc trả ấn lửa để mở lối nguội."
		if move=="prism": advice = "Rời cả hai vạch, hoặc trả ấn băng để chặn tia phản."
		if move in ["ring","landing","snow"]: advice = "Khi thanh báo đầy một nửa, nhấn "+button("jump")+" để nhảy qua sóng vàng."
		para(Vector2(62,y+6),advice,21,WHITE,620)
	elif d.training: ink(Vector2(62,y),"Không lần nào phải đỡ lại ở 1 máu. Vào trận thật được rồi.",20,GOLD)
	var actions := [("A" if pad_hints else "R")+"  Đấu lại"]
	if d.training: actions.append(("LB" if pad_hints else "V")+"  Chọn đòn khác")
	elif d.outcome=="lost": actions.append(("LB" if pad_hints else "V")+"  Tập đúng đòn vừa trúng")
	actions.append(("Back" if pad_hints else "M")+"  Về sảnh")
	for i in actions.size(): ink(Vector2(62,540+i*36),actions[i],23,GOLD if i==0 else WHITE)

func _draw():
	if not host: return
	if epilogue>=0.0:
		draw_epilogue()
		return
	for screen in [[host.practice,true],[host.gear,true],[host.menu,false]]:
		if screen[0].visible:
			screen[0].draw(self,host.duel if screen[1] else host.controls.bindings)
			return
	if host.studio.open:
		host.studio.draw(self,host)
		return
	var d = host.duel
	if host.battle_photo_mode:
		draw_photo_bar()
		return
	if host.mode=="title":
		if host.inspect_mode: draw_inspect_bar(d)
		else: draw_lobby(d)
	elif host.mode=="pause": draw_pause(d)
	elif host.mode=="result": results(d)
	elif host.mode=="ending" and d.outcome=="won":
		if host.victory>0.47:
			var a:float = 1.0 if host.fx.reduced else smoothstep(0.47,0.8,host.victory)
			shade(720,480,0.7*a)
			ink(Vector2(640,628),"Tập xong" if d.training else Hours.NAMES[Hours.index(d.encounter.id)],52,Color(GOLD,a),1,gothic)
	else: draw_fight(d)
	var warn := ""
	if host.profile.read_only: warn = host.profile.notice
	elif host.save_error: warn = "Không lưu được. Vẫn chơi tiếp được, nhưng lần sau mở lại sẽ mất phần vừa rồi."
	elif host.profile.notice!="" and host.mode in ["title","result","pause"]: warn = host.profile.notice
	if warn!="": ink(Vector2(640,20),warn,16,RED if host.save_error or host.profile.read_only else GOLD,1)
	if host.stats: ink(Vector2(1240,20),"%d hình/giây, %d lệnh vẽ"%[Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],15,WHITE,2)

func letterbox(k:float,height:=44.0):
	draw_rect(Rect2(0,0,1280,height*k),Color(0.03,0.02,0.04))
	draw_rect(Rect2(0,720.0-height*k,1280,height*k),Color(0.03,0.02,0.04))

func draw_fight(d):
	speed_edges(d)
	draw_impact_frame()
	seal_flight(d)
	if host.intro_timer>0.0 and host.entrance.active:
		var u:float = host.entrance.progress()
		var a := smoothstep(0.0,0.16,u)*(1.0-smoothstep(0.86,1.0,u))
		letterbox(a,56.0)
		shade(720,440,0.75*a)
		var id:String = d.encounter.id
		ink(Vector2(640,566),Hours.name_of(id),24,Color(GOLD,a),1,soft)
		ink(Vector2(640,612),d.encounter.title,50,Color(WHITE,a),1,gothic)
		ink(Vector2(640,644),Hours.before(id),21,Color(WHITE,a),1,soft)
		ink(Vector2(1240,702),"Space  bỏ qua",15,Color(DIM,a),2)
		return
	boss_panel(d)
	var focus:float = host.monstrosities.focus_height if (host.monstrosities and host.monstrosities.visible) else (host.dragon.focus_height if (d.furnace and host.dragon and host.dragon.visible) else 2.0)
	var anchor:Vector3 = d.boss+Vector3.UP*focus
	if d.locked and not host.cam.is_position_behind(anchor): lock_reticle(d,host.cam.unproject_position(anchor))
	draw_world_combat_ui(d)
	draw_combo_rank(d)
	draw_squad_panel(d)
	if host.live_wide_default and d.training: draw_training_lab(d)
	if host.clash_timer>0.0:
		var pw:float = clampf(host.clash_power,0.0,1.0)
		var r := Rect2(400,150,480,10)
		ink(Vector2(640,132),"Ghì kiếm! Bấm "+button("light")+" liên tục",30,GOLD,1,gothic)
		draw_rect(r.grow(2),Color(0.05,0.03,0.07,0.8))
		draw_rect(Rect2(r.position,Vector2(r.size.x*pw,r.size.y)),WHITE)
		draw_rect(Rect2(r.position+Vector2(r.size.x*pw,0),Vector2(r.size.x*(1.0-pw),r.size.y)),RED)
		sun_mark(Vector2(r.position.x+r.size.x*pw,155),10,1.0)
	elif host.finisher_timer>0.0:
		var u:float = 1.0-host.finisher_timer/host.finisher_max
		letterbox(smoothstep(0.0,0.12,u)*(1.0-smoothstep(0.86,1.0,u)))
	elif host.phase_cam_t>0.0:
		var u:float = 1.0-host.phase_cam_t/host.phase_cam_max
		var a := smoothstep(0.0,0.14,u)*(1.0-smoothstep(0.82,1.0,u))
		letterbox(a)
		ink(Vector2(640,640),d.encounter.title+" nổi giận",40,Color(RED,a),1,gothic)
	elif host.can_execute_finisher():
		var beat := 0.75+0.25*sin(host.time*12.0)
		if not host.cam.is_position_behind(anchor):
			var at:Vector2 = host.cam.unproject_position(anchor)
			draw_arc(at,30.0+5.0*beat,0,TAU,40,Color(GOLD,beat),3.0,true)
			ink(at+Vector2(0,-46),("Y" if pad_hints else "E")+"  Kết liễu",30,GOLD,1,gothic)
	draw_ult_cutin(d)
	draw_battle_dialogue(d)
	if timer>0: callout_banner()
	player_panel(d)
	skill_bar.draw_dock(self,d)
	echo_panel(d)
	if lesson: lesson_panel(d)
	skill_bar.draw_picker(self,host.profile)

func draw_photo_bar():
	if host.photo_hide_hud: return
	var focus := ["nhân vật","giữa trận","đối thủ"]
	var filters := ["gốc","hoàng hôn","ánh trăng","rực","đen trắng"]
	shade(720,560,0.86)
	ink(Vector2(40,640),"Chụp ảnh",34,WHITE,0,gothic)
	ink(Vector2(200,638),"Ngắm %s, màu %s, ống kính %d độ, nghiêng %+d độ, mờ nền %s."%[
		focus[clampi(host.photo_focus_idx,0,2)],filters[clampi(host.photo_filter,0,4)],int(round(host.photo_fov)),
		int(round(rad_to_deg(host.photo_roll))),onoff(host.photo_dof_on).to_lower()],17,DIM)
	ink(Vector2(40,670),"Kéo trái xoay    Kéo phải dời    Cuộn phóng    Z X ống kính    [ ] nghiêng    1–5 màu    T đổi chỗ ngắm    F mờ nền    R đặt lại",16,WHITE)
	ink(Vector2(40,696),"Space chụp    H giấu chữ    Esc chơi tiếp",16,GOLD)
	if host.photo_notice_t>0.0: ink(Vector2(640,60),host.photo_notice,20,GOLD,1)

func draw_inspect_bar(d):
	if host.inspect_hide_hud: return
	var poses := ["đứng","chém","đánh mạnh","phản","thắng"]
	var moods := ["bình thường","cười","nghiêm","nhắm mắt","quyết tâm"]
	var lights := ["gốc","ánh trăng","hoàng hôn","lạnh","trắng","tím"]
	var skies := ["sân đấu","trăng","trăng đỏ","mặt trời đen","lửa"]
	shade(720,560,0.86)
	ink(Vector2(40,640),d.HeroSpec.NAMES[clampi(host.profile.hero_id,0,d.HeroSpec.COUNT-1)],38,WHITE,0,gothic)
	ink(Vector2(260,638),"Dáng %s, mặt %s, đèn %s, nền %s."%[poses[clampi(host.inspect_pose,0,4)],moods[clampi(host.inspect_expr,0,4)],
		lights[clampi(host.inspect_light,0,5)],skies[clampi(host.inspect_backdrop,0,4)]],17,DIM)
	ink(Vector2(40,670),"Kéo xoay    Cuộn phóng    1–5 dáng    E mặt    L đèn    B nền    W gió tuyết    P nhân vật    O vũ khí    A ánh kiếm    S nét vẽ",16,WHITE)
	ink(Vector2(40,696),"Space chụp    H giấu chữ    Esc về sảnh",16,GOLD)
	if host.photo_notice_t>0.0: ink(Vector2(640,60),host.photo_notice,20,GOLD,1)

func nav(key:String,rect:Rect2,words:String,hint:String,size:=24,strong:=false):
	var h := ui_hover(key,rect)
	var y := rect.get_center().y+size*0.33
	var x := rect.position.x+8.0+h*22.0
	if strong or h>0.03: sun_mark(Vector2(rect.position.x+14.0+h*4.0,rect.get_center().y),8.0 if strong else 7.0*h,h)
	if strong: x = rect.position.x+36.0+h*8.0
	ink(Vector2(x,y),words,size,(GOLD if strong else WHITE).lerp(GOLD,h),0,gothic if strong else font)
	if hint!="": ink(Vector2(x+wide(words,size,gothic if strong else font)+16,y-1),hint,15,Color(DIM,0.75+0.25*h))

func draw_lobby(d):
	var id:String = d.encounter.id
	var i := Hours.index(id)
	var open:bool = host.profile.unlocked(id)
	var count := hours_back()
	if lobby_panel=="none" and not show_onboarding and not skill_bar.open:
		side_shade(620,0.82)
		shade(720,470,0.9)
		ink(Vector2(56,92),"Eclipse Ascension",62,WHITE,0,gothic)
		var story := "Mặt trời đã đứng yên rất lâu." if count==0 else ("Bạn đã lấy lại %d giờ. Còn %d."%[count,15-count] if count<15 else "Đủ mười lăm giờ. Tối nay có hoàng hôn.")
		ink(Vector2(60,132),story,22,WHITE,0,soft)
		nav("nav_play",LOBBY_PLAY,"Vào trận" if open else "Chưa vào được","Enter" if not pad_hints else "Start",36,true)
		nav("nav_boss",LOBBY_NAV_BOSSES,"Chọn đối thủ","")
		nav("nav_load",LOBBY_NAV_LOADOUT,"Nhân vật và vũ khí","Tab")
		nav("nav_tower",LOBBY_NAV_TOWER,"Leo tháp","L")
		nav("nav_train",LOBBY_NAV_TRAIN,"Tập","T")
		nav("nav_menu",LOBBY_NAV_MENU,"Cài đặt","Esc")
		var hh := ui_hover("help",LOBBY_HELP)
		ink(Vector2(LOBBY_HELP.end.x-10,LOBBY_HELP.position.y+29),"Xem lại hoàng hôn" if count==15 else "Cách chơi",19,WHITE.lerp(GOLD,hh),2)
		# Người đang giữ giờ này
		var a := smoothstep(0.0,1.0,boss_slide_t)
		var right := 1240.0+(1.0-a)*14.0
		ink(Vector2(right,528),Hours.NAMES[i],23,Color(GOLD,a),2,soft)
		ink(Vector2(right,568),d.encounter.title,42,Color(WHITE,a),2,gothic)
		var line := Hours.after(id) if host.profile.beaten(id) else Hours.before(id)
		if not open: line = "Phải thắng %s trước."%host.Duel.ALL_ENCOUNTERS[maxi(0,i-1)].title
		ink(Vector2(right,598),line,19,Color(WHITE,0.92*a),2,soft)
		hour_arc(i)
		for side in [[LOBBY_BOSS_PREV,"‹","b_prev"],[LOBBY_BOSS_NEXT,"›","b_next"]]:
			var hw := ui_hover(side[2],side[0])
			ink(side[0].get_center()+Vector2(0,10),side[1],34,WHITE.lerp(GOLD,hw),1)
		if lobby_toast_t>0.04 and lobby_toast_title!="":
			var u := 1.0-clampf(lobby_toast_t/maxf(0.2,lobby_toast_max),0.0,1.0)
			var ta := smoothstep(0.0,0.10,u)*(1.0-smoothstep(0.76,1.0,u))
			ink(Vector2(640,60),lobby_toast_title,28,Color(WHITE,ta),1,gothic)
			ink(Vector2(640,86),lobby_toast_sub,17,Color(DIM,ta),1)
		if timer>0: ink(Vector2(640,118),note,18,GOLD,1)
	elif lobby_panel=="bosses": draw_lobby_bosses_modal(d)
	elif lobby_panel=="loadout": draw_lobby_loadout_modal(d)
	elif lobby_panel=="menu": draw_lobby_menu_modal()
	skill_bar.draw_picker(self,host.profile)
	if show_onboarding: draw_onboarding_overlay()

func panel_head(title:String,sub:String):
	veil(0.9)
	ink(Vector2(84,76),title,44,WHITE,0,gothic)
	ink(Vector2(84+wide(title,44,gothic)+20,74),sub,19,DIM,0,soft)
	var h := ui_hover("lp_close",LOBBY_PANEL_CLOSE)
	ink(Vector2(LOBBY_PANEL_CLOSE.end.x-10,LOBBY_PANEL_CLOSE.position.y+29),"Esc  Đóng",19,WHITE.lerp(GOLD,h),2)

func boss_pill_rect(i:int) -> Rect2:
	return Rect2(84.0+float(i%5)*226.0,104.0+float(i/5)*172.0,208.0,160.0)

func draw_lobby_bosses_modal(d):
	panel_head("Chọn đối thủ","Mỗi kẻ giữ một giờ của ngày.")
	for i in Hours.ORDER.size():
		var id:String = Hours.ORDER[i]
		var spec = host.Duel.ALL_ENCOUNTERS[i]
		var r := boss_pill_rect(i)
		var h := ui_hover("bp_%d"%i,r)
		var open:bool = host.profile.unlocked(id)
		var won:bool = host.profile.beaten(id)
		var on:bool = d.encounter.id==id
		var img := Rect2(r.position,Vector2(208,118))
		boss_face(img,i,Color.WHITE if on or h>0.3 else (Color(0.78,0.76,0.8) if open else Color(0.24,0.22,0.27)))
		if on: draw_rect(Rect2(img.position+Vector2(0,img.size.y),Vector2(208,3)),GOLD)
		if won: sun_mark(img.position+Vector2(190,18),8,1.0)
		ink(r.position+Vector2(0,140),spec.title,20,GOLD if on else (WHITE if open else DIM),0,gothic)
		ink(r.position+Vector2(0,158),Hours.NAMES[i] if open else "thắng người trước đã",15,DIM)
	var line := "%s. %s"%[d.encounter.title,d.encounter.arena]
	if not host.profile.unlocked(d.encounter.id):
		var lock_idx:int = Hours.ORDER.find(d.encounter.id)
		if lock_idx > 0 and lock_idx < host.Duel.ALL_ENCOUNTERS.size():
			line += ". Cần thắng %s trước"%host.Duel.ALL_ENCOUNTERS[lock_idx - 1].title
		else:
			line += ". Thắng đối thủ trước để mở khóa"
	var rec:int = maxi(host.profile.best(d.encounter.id,false),host.profile.best(d.encounter.id,true))
	if rec>0:
		var a:int = host.profile.best(d.encounter.id,false)
		var b:int = host.profile.best(d.encounter.id,true)
		line += ". Nhanh nhất "+Hours.clock(mini(a if a>0 else b,b if b>0 else a))
	ink(Vector2(84,668),line,19,WHITE)
	plain_button("lb_scale",LOBBY_BOSSES_SCALE,SkillBar.SCALE_LABELS[host.effective_scale_idx()],"F7")
	if host.profile.unlocked(d.encounter.id): main_button("lb_play",LOBBY_BOSSES_PLAY,"Vào trận","Enter")

func hero_portrait_rect(i:int) -> Rect2:
	return Rect2(84.0+float(i%4)*130.0,104.0+float(i/4)*112.0,118.0,102.0)

func weapon_rect(i:int) -> Rect2:
	return Rect2(84.0+float(i%4)*130.0,436.0+float(i/4)*48.0,122.0,42.0)

func click_weapon(pt:Vector2) -> int:
	for i in 7:
		if weapon_rect(i).has_point(pt): return i
	return -1

func draw_lobby_loadout_modal(d):
	panel_head("Nhân vật và vũ khí","")
	var hero:int = clampi(host.profile.hero_id,0,d.HeroSpec.COUNT-1)
	var weapon:int = host.active_weapon_id()
	for i in d.HeroSpec.COUNT:
		var r := hero_portrait_rect(i)
		var h := ui_hover("hp_%d"%i,r)
		var on:bool = i==hero
		draw_texture_rect_region(HEROES,r,Rect2(160*(i%4),160*(i/4)+8,160,138),Color.WHITE if on or h>0.3 else Color(0.62,0.6,0.66))
		if on: draw_rect(Rect2(r.position+Vector2(0,r.size.y),Vector2(r.size.x,3)),GOLD)
	ink(Vector2(84,360),d.HeroSpec.NAMES[hero],32,GOLD,0,gothic)
	ink(Vector2(84+wide(d.HeroSpec.NAMES[hero],32,gothic)+14,358),d.HeroSpec.TITLES[hero],18,DIM,0,soft)
	ink(Vector2(84,386),d.HeroSpec.PASSIVES[hero],17,WHITE)
	ink(Vector2(84,410),"Chiêu cuối: "+d.HeroSpec.ULT_TITLES[hero],17,WHITE)
	for i in d.WeaponSpec.COUNT:
		var r := weapon_rect(i)
		var on:bool = i==weapon
		var h := slab("wp_%d"%i,r,on)
		ink(Vector2(r.position.x+12,r.position.y+27),d.WeaponSpec.NAMES[i],18,GOLD if on else WHITE.lerp(GOLD,h))
	var hs := slab("l_skil",LOBBY_SKILLS)
	for i in 4:
		var sr := Rect2(LOBBY_SKILLS.position+Vector2(14+i*56,18),Vector2(48,48))
		SkillBar.draw_skill_art(self,sr,host.profile.deck[i])
	ink(LOBBY_SKILLS.position+Vector2(250,38),"Bốn chiêu đang mang",20,WHITE.lerp(GOLD,hs))
	ink(LOBBY_SKILLS.position+Vector2(250,62),"N  đổi, có 32 chiêu",16,DIM)
	plain_button("l_scal",LOBBY_SCALE,SkillBar.SCALE_LABELS[host.effective_scale_idx()],"F7")
	plain_button("studio",LOBBY_STUDIO,"Mô hình","U")
	plain_button("inspect",LOBBY_INSPECT,"Ngắm","I")
	if not host.live_wide_default: return
	var names := ["Đường đi","Ba người","Bùa"]
	for i in 3:
		var r := lobby_tab_rect(i)
		var h := ui_hover("tab_%d"%i,r)
		var on:bool = i==lobby_tab
		ink(Vector2(r.position.x+4,r.position.y+30),names[i],26,GOLD if on else DIM.lerp(WHITE,h),0,gothic)
		if on: draw_rect(Rect2(r.position+Vector2(4,40),Vector2(wide(names[i],26,gothic),2)),GOLD)
	var tm = host.tower_meta
	var a := smoothstep(0.0,1.0,tab_slide_t)
	var off := Vector2((1.0-a)*16.0,0)
	if lobby_tab==0:
		var r := Rect2(LOBBY_TOWER.position+off,LOBBY_TOWER.size)
		var h := slab("tower",LOBBY_TOWER)
		ink(r.position+Vector2(20,44),"Leo tháp",28,WHITE.lerp(GOLD,h),0,gothic)
		ink(Vector2(r.end.x-18,r.position.y+40),"L",16,DIM,2)
		para(r.position+Vector2(20,74),"Năm tầng, năm đối thủ, máu không hồi hẳn. Qua mỗi tầng được nhặt một thứ." if tm.best_floor<=0 else "Xa nhất bạn từng lên là tầng %d."%tm.best_floor,18,DIM,470)
		var box := Rect2(LOBBY_SUMMARY_BOX.position+off,LOBBY_SUMMARY_BOX.size)
		var all:Dictionary = tm.total_boss_medals()
		ink(box.position+Vector2(20,34),"Tới giờ này",24,WHITE,0,gothic)
		para(box.position+Vector2(20,66),"Lấy lại %d trên 15 giờ. Thắng mà không trúng đòn nào: %d đối thủ. Phản đòn thật giỏi: %d đối thủ."%[
			hours_back(),int(all.no_hit_count),int(all.parry_master_count)],18,DIM,470)
	elif lobby_tab==1:
		ink(LOBBY_SQUAD_BOX.position+off+Vector2(0,24),"C và V đổi người giữa trận. Bấm vào ô để đổi.",17,DIM)
		for i in 3:
			var r0 := lobby_squad_slot_rect(i)
			var r := Rect2(r0.position+off,r0.size)
			var h := slab("sq_%d"%i,r0,i==0)
			var hid:int = host.squad.squad_ids[i]
			hero_face(Rect2(r.position+Vector2(14,14),Vector2(76,76)),hid)
			ink(r.position+Vector2(14,116),d.HeroSpec.NAMES[hid],20,WHITE.lerp(GOLD,h),0,gothic)
			var el:Dictionary = host.squad.ELEM_META.get(host.squad.element_for_hero(hid),{})
			ink(r.position+Vector2(14,138),"đi đầu" if i==0 else String(el.get("name","")).to_lower(),15,DIM)
		var info:Dictionary = tm.aura_info()
		var ha := slab("aura",LOBBY_AURA)
		ink(LOBBY_AURA.position+off+Vector2(20,38),"Ánh kiếm: "+String(info.name),22,WHITE.lerp(GOLD,ha),0,gothic)
		ink(LOBBY_AURA.position+off+Vector2(20,64),"K  đổi, đã mở %d trên %d"%[tm.unlocked_aura_ids().size(),tm.AURAS.size()],16,DIM)
	else:
		ink(LOBBY_RELICS_BOX.position+off+Vector2(0,24),"Mang tối đa ba bùa, đã có %d trên 12."%(tm.unlocked_relic_ids().size()-1),17,DIM)
		for i in 3:
			var r0 := lobby_relic_slot_rect(i)
			var r := Rect2(r0.position+off,r0.size)
			var h := slab("rel_%d"%i,r0)
			var rid:int = tm.equipped_relics[i] if i<tm.equipped_relics.size() else 0
			var info:Dictionary = tm.relic_info(rid)
			ink(r.position+Vector2(14,36),String(info.short),22,(WHITE if rid>0 else DIM).lerp(GOLD,h),0,gothic)
			para(r.position+Vector2(14,62),String(info.desc),16,DIM,136,null,1.22)
		var mult:float = tm.modifier_style_mult()
		ink(LOBBY_MODS_BOX.position+off+Vector2(0,24),"Làm khó mình"+("" if mult<=1.01 else ", điểm đánh đẹp nhân %.2f"%mult),17,DIM)
		var mods := [["Đối thủ nhanh hơn",tm.mod_hyper],["Giận dữ từ đầu",tm.mod_phase2],["Không hồi máu",tm.mod_no_heal]]
		for i in 3:
			var r0 := lobby_modifier_rect(i)
			var h := slab("mod_%d"%i,r0,bool(mods[i][1]),RED if mods[i][1] else WHITE)
			ink(r0.position+off+Vector2(12,28),mods[i][0],17,RED if mods[i][1] else WHITE.lerp(GOLD,h))

func lobby_menu_item_rect(col_i:int,row_i:int) -> Rect2:
	return Rect2(84.0+float(col_i)*380.0,120.0+float(row_i)*56.0,352.0,48.0)

func lobby_mixer_rects(ch_i:int) -> Dictionary:
	var bx := 84.0+float(ch_i%2)*570.0
	var by := 488.0+float(ch_i/2)*50.0
	return {
		"cell":Rect2(bx,by,540.0,44.0),
		"minus":Rect2(bx+126.0,by,44.0,44.0),
		"bar":Rect2(bx+176.0,by+17.0,240.0,10.0),
		"plus":Rect2(bx+422.0,by,44.0,44.0)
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

func draw_lobby_menu_modal():
	panel_head("Cài đặt","")
	var o:Dictionary = host.profile.fields
	var values := {
		"fierce":onoff(host.profile.fierce_mode),"assist":onoff(o.assist),"fx":"Ít" if o.reduced else "Đủ",
		"calm":onoff(not o.calm and not o.reduced),"sound":onoff(o.sound),"low":"Nhẹ máy" if o.low else "Đẹp"
	}
	var keys := {"fierce":"Y","assist":"G","drill":"V","lesson":"H","controls":"C","skills":"N","studio":"U","inspect":"I","close":"Esc",
		"fx":"F1","calm":"F2","sound":"F3","low":"F4"}
	for it in LOBBY_MENU_ITEMS:
		var k:String = it[0]
		var r := lobby_menu_item_rect(it[2],it[3])
		var h := slab("lm_"+k,r)
		var y := r.position.y+31
		ink(Vector2(r.position.x+16,y),it[1],20,(RED if k=="quit" else WHITE).lerp(GOLD,h))
		if values.has(k): ink(Vector2(r.end.x-52,y),values[k],19,GOLD,2,bold)
		ink(Vector2(r.end.x-14,y),keys.get(k,""),15,DIM,2)
	ink(Vector2(84,474),"Âm lượng" if o.sound else "Âm lượng (đang tắt hết tiếng, F3 để bật)",20,DIM)
	var names := ["Nhạc nền","Đánh nhau","Xung quanh","Nút bấm"]
	for i in 4:
		var mr := lobby_mixer_rects(i)
		var level:int = int(host.sound.mix.levels[i]) if (host.sound and host.sound.mix) else 100
		ink(mr.cell.position+Vector2(0,29),names[i],19,WHITE)
		for side in [["minus","−"],["plus","+"]]:
			var h := slab("mx_%s%d"%[side[0],i],mr[side[0]])
			ink(mr[side[0]].get_center()+Vector2(0,9),side[1],26,WHITE.lerp(GOLD,h),1)
		var track:Rect2 = mr.bar
		bar(track,level*0.01,GOLD if o.sound else DIM)
		draw_circle(Vector2(track.position.x+track.size.x*level*0.01,track.get_center().y),8,WHITE,true,-1.0,true)
		ink(Vector2(mr.cell.end.x-18,mr.cell.position.y+29),str(level),18,WHITE,2)
	plain_button("lm_display",LOBBY_MENU_DISPLAY,"Toàn màn hình" if host.is_fullscreen() else "Cửa sổ","Alt Enter")

func click_boss_pill(pt:Vector2) -> int:
	for i in Hours.ORDER.size():
		if boss_pill_rect(i).has_point(pt):
			return i
	return -1

func click_hero_portrait(pt:Vector2) -> int:
	for i in 8:
		if hero_portrait_rect(i).has_point(pt):
			return i
	return -1

func lobby_tab_rect(i:int) -> Rect2:
	return Rect2(700.0+float(i)*150.0,110.0,140.0,48.0)

func click_lobby_tab(pt:Vector2) -> int:
	for i in 3:
		if lobby_tab_rect(i).has_point(pt):
			return i
	return -1

func lobby_squad_slot_rect(i:int) -> Rect2:
	return Rect2(LOBBY_SQUAD_BOX.position.x+float(i)*172.0,LOBBY_SQUAD_BOX.position.y+42.0,164.0,152.0)

func click_lobby_squad_slot(pt:Vector2) -> int:
	for i in 3:
		if lobby_squad_slot_rect(i).has_point(pt):
			return i
	return -1

func lobby_relic_slot_rect(i:int) -> Rect2:
	return Rect2(LOBBY_RELICS_BOX.position.x+float(i)*172.0,LOBBY_RELICS_BOX.position.y+42.0,164.0,156.0)

func click_lobby_relic_slot(pt:Vector2) -> int:
	for i in 3:
		if lobby_relic_slot_rect(i).has_point(pt):
			return i
	return -1

func lobby_modifier_rect(i:int) -> Rect2:
	return Rect2(LOBBY_MODS_BOX.position.x+float(i)*172.0,LOBBY_MODS_BOX.position.y+42.0,164.0,46.0)

func click_lobby_modifier(pt:Vector2) -> String:
	var keys := ["hyper","phase2","no_heal"]
	for i in 3:
		if lobby_modifier_rect(i).has_point(pt):
			return keys[i]
	return ""

func pause_rect(i:int) -> Rect2:
	return Rect2(56,170+i*52,330,46)

func click_pause(pt:Vector2) -> String:
	for i in PAUSE_ITEMS.size():
		if pause_rect(i).has_point(pt): return PAUSE_ITEMS[i][0]
	return ""

func draw_pause(d):
	veil(0.72)
	side_shade(700,0.7)
	ink(Vector2(56,96),"Tạm dừng",56,WHITE,0,gothic)
	var sub:String = d.encounter.title+", "+Hours.name_of(d.encounter.id)
	if lesson: sub = "Đang học đoạt ấn"
	elif d.training: sub = "Đang tập "+("cả trận" if d.drill=="" else String(d.moves[d.drill].title).to_lower())
	ink(Vector2(60,132),sub,20,DIM,0,soft)
	for i in PAUSE_ITEMS.size():
		var it:Array = PAUSE_ITEMS[i]
		nav("ps_"+it[0],pause_rect(i),it[1],it[3] if pad_hints else it[2],24)
	if d.training: ink(Vector2(64,512),("LB" if pad_hints else "V")+"  chọn đòn để tập",18,DIM)
	var rows := [
		[movement(),"đi"],[button("dash"),"né"],[button("jump"),"nhảy, nhấn hai lần để bay"],
		[button("light",true),"chém, ba nhát liền"],[button("heavy",true),"đánh mạnh, trên không là bổ xuống"],
		[button("parry"),"phản khi thanh gần đầy, giữ để đỡ"],[button("echo"),"trả lại chiêu vừa lấy"],
		["1 2 3 4","bốn chiêu"],[button("totality"),"chiêu cuối, cần đầy thanh vàng"],[button("lock"),"khóa hoặc thả mục tiêu"]
	]
	if host.live_wide_default: rows.append(["C  V  G","đổi người, cả ba cùng đánh"])
	for i in rows.size():
		var y := 188.0+i*34.0
		ink(Vector2(760,y),rows[i][0],19,GOLD,2,bold)
		ink(Vector2(780,y),rows[i][1],19,WHITE)
	ink(Vector2(780,596),"Vòng vàng: nhảy qua hoặc né. Vạch đỏ: phản hoặc né.",18,CYAN)
	if d.furnace: ink(Vector2(780,622),"Trả ấn lửa để mở lối nguội trên dung nham.",18,CYAN)
	if d.mirrors: ink(Vector2(780,622),"Đánh mạnh gần trụ để phá gương.",18,CYAN)
	var o:Dictionary = host.profile.fields
	ink(Vector2(60,690),"F1  hiệu ứng %s      F2  rung %s      F3  tiếng %s      F4  hình %s"%["ít" if o.reduced else "đủ",
		onoff(not o.calm and not o.reduced).to_lower(),onoff(o.sound).to_lower(),"nhẹ máy" if o.low else "đẹp"],16,DIM)
	skill_bar.draw_picker(self,host.profile)

func draw_training_lab(d):
	if d.outcome!="" or skill_bar.open or lesson: return
	var lab = host.training_lab
	ink(Vector2(40,150),"%d"%int(lab.rolling_dps()),44,WHITE,0,gothic)
	ink(Vector2(40+wide("%d"%int(lab.rolling_dps()),44,gothic)+10,148),"sát thương mỗi giây",17,DIM)
	ink(Vector2(40,176),"cao nhất %d, mạnh nhất một đòn %d"%[int(lab.peak_dps),lab.max_hit],16,DIM)
	var words:PackedStringArray = []
	for item in lab.input_history.slice(-7): words.append(String(item.key))
	if not words.is_empty(): ink(Vector2(40,204),"  ".join(words),17,GOLD)

func push_floater(world_pos:Vector3,txt:String,col:Color,big:=false):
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

# Hai khung hình: tối viền, rồi một vết chém sáng. Không phủ kín màn hình.
func draw_impact_frame():
	if impact_flash<=0.0 or host.fx.reduced or host.profile.fields.low or (host.cam and host.cam.calm): return
	var u := clampf(impact_flash/maxf(0.04,impact_flash_max),0.0,1.0)
	draw_rect(Rect2(0,0,1280,720),Color(0.05,0.03,0.07,0.20*u))
	if impact_flash_style not in ["parry","core_break","finisher"]: return
	var a := -0.44 if impact_flash_style=="finisher" else 0.38
	var dir := Vector2(cos(a),sin(a))
	var side := Vector2(-dir.y,dir.x)*(9.0 if impact_flash_style=="finisher" else 5.0)*u
	var c := Vector2(640,330)
	draw_colored_polygon(PackedVector2Array([c-dir*780,c-side,c+dir*780,c+side]),Color(1.0,0.97,0.90,0.85*u))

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
	if epilogue>=0.0: epilogue += dt
	if host and host.duel:
		result_t = result_t+dt if host.mode=="result" else 0.0
		sun_at = lerpf(sun_at,float(Hours.index(host.duel.encounter.id)),1.0-exp(-dt*7.0))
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
	if d.outcome!="": return
	if d.flight_ticks>0:
		var world:Vector3 = d.hero+Vector3.UP*2.1
		if not host.cam.is_position_behind(world):
			var at:Vector2 = host.cam.unproject_position(world)
			bar(Rect2(at.x-40,at.y,80,4),float(d.flight_ticks)/float(maxi(1,d.flight_max)),CYAN)
	for fl in floaters:
		if host.cam.is_position_behind(fl.pos): continue
		var u:float = clampf(float(fl.age)/float(fl.max),0.0,1.0)
		var at:Vector2 = host.cam.unproject_position(fl.pos)+Vector2(0,-38.0*smoothstep(0.0,1.0,u))
		var a := 1.0-smoothstep(0.58,1.0,u)
		var pop:float = 1.0+0.30*(1.0-smoothstep(0.0,0.18,u)) if fl.big else 1.0
		ink(at,String(fl.txt),roundi((32.0 if fl.big else 23.0)*pop),Color(fl.col,a),1,gothic,0.8)

func draw_squad_panel(d):
	if not host.live_wide_default or d.outcome!="" or skill_bar.open: return
	var sq = host.squad
	for i in sq.squad_ids.size():
		var r := Rect2(40+i*56,576,46,40)
		var on:bool = i==sq.active_slot
		var id:int = sq.squad_ids[i]
		draw_texture_rect_region(HEROES,r,Rect2(160*(id%4),160*(id/4)+10,160,139),Color.WHITE if on else Color(0.6,0.58,0.64))
		if on: draw_rect(Rect2(r.position+Vector2(0,40),Vector2(46,2)),GOLD)
		elif sq.swap_cd>0.0: ink(r.get_center()+Vector2(0,7),"%d"%ceili(sq.swap_cd),20,WHITE,1,bold,0.9)
		else: ink(r.position+Vector2(43,37),"C" if i==sq.next_partner_slot(1) else "V",15,WHITE,2,bold,0.9)
	var syn = host.synergy
	var ready:bool = syn.can_trigger_burst()
	ink(Vector2(214,594),"G  Cả ba cùng đánh" if ready else "Hợp sức",16,GOLD if ready else DIM,0,bold if ready else font)
	bar(Rect2(214,604,106,4),syn.gauge/100.0,GOLD if ready else CYAN)
	if syn.is_matrix_active():
		ink(Vector2(640,60),"Thời gian chậm lại",24,CYAN,1,gothic)
		bar(Rect2(560,72,160,3),clampf(syn.matrix_t/maxf(0.1,syn.matrix_max),0,1),CYAN)
	if syn.core_active and not host.cam.is_position_behind(syn.core_world_pos):
		var at:Vector2 = host.cam.unproject_position(syn.core_world_pos)
		draw_arc(at,24.0+4.0*sin(host.time*14.0),0,TAU,32,GOLD,3.0,true)
		ink(at+Vector2(0,-36),"Đánh vào đây",20,GOLD,1,gothic)

func draw_combo_rank(d):
	if d.outcome!="" or skill_bar.open or lesson: return
	var sr = host.style_rank
	if not host.live_wide_default or sr.score<10.0:
		if d.combo_hits>=2: ink(Vector2(1240,70),"%d nhát liền"%d.combo_hits,22,WHITE,2,gothic)
		return
	var rk:Dictionary = sr.current_rank()
	var pop := 1.0+0.22*clampf(sr.pop_timer/0.45,0.0,1.0)
	ink(Vector2(1240,78),String(rk.code),roundi(56*pop),Color(rk.col),2,gothic)
	bar(Rect2(1170,90,70,3),sr.progress_in_tier(),Color(rk.col))
	ink(Vector2(1240,114),"%d nhát liền"%maxi(d.combo_hits,1),17,WHITE,2)
	if sr.note_timer>0.0 and sr.last_bonus_note!="": ink(Vector2(1240,138),sr.last_bonus_note,17,DIM,2)

func show_lobby_toast(title:String,sub:String,col:=GOLD,dur:=1.85):
	lobby_toast_title = title
	lobby_toast_sub = sub
	lobby_toast_col = col
	lobby_toast_max = maxf(0.4,dur)
	lobby_toast_t = lobby_toast_max
	queue_redraw()

func trigger_dialogue(speaker:String,tag:String,line:String,is_boss:=false,dur:=2.25):
	if line=="": return
	voice_speaker = speaker
	voice_tag = tag
	voice_line = line
	voice_is_boss = is_boss
	voice_max = dur
	voice_timer = dur

func draw_battle_dialogue(d):
	if d.outcome!="" or skill_bar.open: return
	if d.TechniqueSpec.is_tech_action(d.action) and d.age<=34:
		var a := smoothstep(0.0,4.0,float(d.age))*(1.0-smoothstep(24.0,34.0,float(d.age)))
		ink(Vector2(640,560),d.TechniqueSpec.NAMES[clampi(d.tech.active_id,1,d.TechniqueSpec.COUNT)],28,Color(WHITE,a),1,gothic)
	if voice_timer<=0.06 or voice_line=="" or host.intro_timer>0.0 or d.action=="totality": return
	var u := 1.0-clampf(voice_timer/maxf(0.2,voice_max),0.0,1.0)
	var fade := smoothstep(0.0,0.06,u)*(1.0-smoothstep(0.82,0.97,u))
	ink(Vector2(640,672),voice_line,21,Color(RED.lerp(WHITE,0.45) if voice_is_boss else WHITE,fade),1,soft)

func draw_onboarding_overlay():
	veil(0.93)
	ink(Vector2(92,104),"Mặt trời đã đứng yên rất lâu.",50,WHITE,0,gothic)
	ink(Vector2(96,146),"Mười lăm kẻ giữ mười lăm giờ của một ngày. Thắng một kẻ, lấy lại một giờ.",22,DIM,0,soft)
	var rows := [
		[movement(),"để đi. "+button("dash")+" để né. "+button("jump")+" để nhảy, vài nhân vật nhấn hai lần sẽ bay."],
		[button("light"),"chém, "+button("heavy")+" đánh mạnh. Trên không thì đánh mạnh là bổ xuống."],
		[button("parry"),"khi vòng quanh đối thủ gần khép: chặn được đòn và lấy luôn chiêu đó."],
		[button("echo"),"trả chiêu vừa lấy lại cho nó."],
		["1 2 3 4","là bốn chiêu của bạn. "+button("totality")+" là chiêu cuối, khi thanh vàng đầy."],
		["C  V","đổi sang hai người còn lại. G thì cả ba cùng đánh."]
	]
	for i in rows.size():
		var y := 218.0+i*58.0
		ink(Vector2(250,y),rows[i][0],23,GOLD,2,bold)
		para(Vector2(276,y-1),rows[i][1],21,WHITE,880)
	main_button("onb_ok",ONBOARDING_CLOSE,"Bắt đầu","Enter")
	ink(Vector2(380,646),"Muốn xem lại thì bấm Cách chơi ở góc trên sảnh.",17,DIM)

func draw_ult_cutin(d):
	if d.outcome!="" or d.action!="totality": return
	var t := float(d.age)
	var a := smoothstep(0.0,5.0,t)*(1.0-smoothstep(34.0,48.0,t))
	if a<=0.02: return
	var slide := (1.0-smoothstep(0.0,7.0,t))*-60.0 if not host.fx.reduced else 0.0
	ink(Vector2(640+slide,656),d.HeroSpec.ULT_TITLES[clampi(d.hero_id,0,d.HeroSpec.COUNT-1)],52,Color(WHITE,a),1,gothic)

# Đoạn kết, khi đủ mười lăm giờ: mặt trời lặn, trời tối, sao lên.
func draw_epilogue():
	var t := epilogue
	var dusk := smoothstep(0.0,9.0,t)
	var night := smoothstep(7.0,16.0,t)
	var top := Color("4a5f9a").lerp(Color("3a2a5c"),dusk).lerp(Color("0a0d22"),night)
	var mid := Color("ffc27a").lerp(Color("d9603f"),dusk).lerp(Color("1a1f45"),night)
	var low := Color("fff0c4").lerp(Color("ff9a4a"),dusk).lerp(Color("2c2f5e"),night)
	for band in [[0.0,380.0,top,mid],[380.0,560.0,mid,low],[560.0,720.0,low,low]]:
		draw_polygon(PackedVector2Array([Vector2(0,band[0]),Vector2(1280,band[0]),Vector2(1280,band[1]),Vector2(0,band[1])]),
			PackedColorArray([band[2],band[2],band[3],band[3]]))
	var stars := RandomNumberGenerator.new()
	stars.seed = 15
	for i in 170:
		var p := Vector2(stars.randf()*1280,stars.randf()*500)
		var r := stars.randf_range(0.6,1.7)
		var on := clampf(night*1.6-stars.randf()*0.6,0,1)*(0.7+0.3*sin(t*stars.randf_range(0.6,2.0)+i))
		if on>0.01: draw_circle(p,r,Color(1,0.97,0.88,on),true,-1.0,true)
	var sun := Vector2(820,lerpf(330,690,smoothstep(0.0,10.0,t)))
	for i in 5: draw_circle(sun,70.0+i*46.0,Color(1.0,0.72,0.36,0.07*(1.0-night)),true,-1.0,true)
	draw_circle(sun,58,Color("ffdf9a").lerp(Color("ff7a3c"),dusk),true,-1.0,true)
	for layer in [[560.0,34.0,0.0052,1.3,0.55],[600.0,46.0,0.0038,3.1,0.3],[652.0,30.0,0.0071,5.2,0.12]]:
		var hill := PackedVector2Array([Vector2(0,720)])
		for i in 65:
			var x := i*20.0
			hill.append(Vector2(x,layer[0]-layer[1]*(sin(x*layer[2]+layer[3])+0.5*sin(x*layer[2]*2.3+layer[3]*2.0))))
		hill.append(Vector2(1280,720))
		draw_colored_polygon(hill,low.lerp(Color("120e1e"),1.0-layer[4]))
	# Nhà lên đèn, rồi tắt dần.
	stars.seed = 7
	for i in 26:
		var x := stars.randf_range(80,1200)
		var y := stars.randf_range(650,700)
		var lit := smoothstep(8.0+stars.randf()*4.0,10.0+stars.randf()*4.0,t)*(1.0-smoothstep(17.0+stars.randf()*6.0,19.0+stars.randf()*7.0,t))
		if lit>0.01: draw_rect(Rect2(x,y,3,4),Color(1.0,0.78,0.42,lit))
	for i in Hours.EPILOGUE.size():
		var from := 3.0+i*5.2
		var a := smoothstep(from,from+1.4,t)*(1.0-smoothstep(from+4.2,from+5.2,t) if i<Hours.EPILOGUE.size()-1 else 1.0)
		if a>0.01: ink(Vector2(640,250),Hours.EPILOGUE[i],44,Color(WHITE,a),1,gothic,0.4)
	if t>20.0: ink(Vector2(1240,696),"Enter  về sảnh",16,Color(WHITE,0.7*smoothstep(20.0,21.5,t)),2)

func Duel_index_of(b_id:String) -> int:
	return Hours.index(b_id)

