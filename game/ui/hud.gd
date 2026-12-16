extends Control

const GOLD = Color("f6ca85")
const INK = Color("0a0e1aeb")
const WHITE = Color("fff4e4")
const CYAN = Color("79f4f5")
const RED = Color("ff9573")
var host
var note := ""
var timer := 0.0
var empty_echo_until := 0
var font := ThemeDB.fallback_font
var pad_hints := false:
	set(value):
		if pad_hints==value: return
		pad_hints = value
		queue_redraw()

func label(x:float,y:float,words:String,size:=18,color:=WHITE,center:=false):
	var p := Vector2(x,y)
	if center: p.x -= font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5
	draw_string_outline(font,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color("060a16cb"))
	draw_string(font,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func diamond(x:float,y:float,r:float,c:Color):
	var p := Vector2(x,y)
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func meter(x:float,y:float,w:float,h:float,t:float,c:Color):
	draw_rect(Rect2(x-2,y-2,w+4,h+4),INK)
	draw_rect(Rect2(x,y,w*t,h),c)
	draw_line(Vector2(x,y),Vector2(x+w*t,y),WHITE*Color(1,1,1,0.62))

func onoff(enabled:bool) -> String:
	return "Bật" if enabled else "Tắt"

func options():
	var o:Dictionary = host.profile.fields
	label(640,625,"F1   Giảm hiệu ứng  "+onoff(o.reduced)+"      F2   Rung  "+onoff(not o.calm and not o.reduced)+"      F3   Âm  "+onoff(o.sound)+"      F4   "+("Thấp" if o.low else "Tiêu chuẩn"),16,WHITE,true)

func echo_key(d) -> String:
	if d.echoes.is_empty() or d.state=="shift" or d.action!="idle" or d.outcome!="": return ""
	return "RB" if pad_hints else "E"

func empty_echo_label(d) -> String:
	if d.training and d.ticks<empty_echo_until:
		return "Chưa có ấn để dùng "+("RB" if pad_hints else "E")
	return "Chưa có ấn"

func echo_tip(d) -> String:
	if d.outcome!="": return ""
	if d.state=="shift": return "Chờ chuyển pha xong để trả ấn." if d.training and not d.echoes.is_empty() else ""
	# The next simulation step decrements counter before consuming the input.
	if d.counter>1 and d.action in ["idle","parry"]:
		var prompt := ("X" if pad_hints else "J")+"   Phản kích ngay"
		return prompt if d.echoes.is_empty() else prompt+", không tốn ấn."
	if not d.training: return ""
	if d.action=="echo": return "Đang trả ấn  •  "+d.Knight.MOVES[d.held_echo].title
	if d.echoes.is_empty():
		if d.state=="wind":
			if not d.caught(): return "Đang ở ngoài vùng trúng đòn."
			if d.move=="ring":
				if d.hero.y>0: return "Ở trên cao khi sóng tới để đoạt ấn."
				return ("A" if pad_hints else "Space")+"   Nhảy khi thanh đầy một nửa."
			return ("LB" if pad_hints else "F")+" khi thanh gần đầy để đoạt ấn."
		return "Phản hoặc né đúng lúc để đoạt ấn."
	if d.parry_open and d.action=="idle" and d.left>=d.ATTACKS.echo[0]: return "Trả ấn ngay để gây thêm 16 sát thương."
	match d.Knight.MOVES[d.echoes.back()].kind:
		"circle": return "Giáp đã vỡ. Để dành ấn sóng." if d.state=="break" else "Trả ấn sóng để phá giáp kỵ sĩ."
		"seal": return "Trả ấn để hồi tối đa 14 HP."
		_: return "Trả ấn mạnh hơn khi kỵ sĩ lấy đà."

func echo_panel(d):
	var key := echo_key(d)
	draw_rect(Rect2(876,604,384,96),INK)
	label(894,629,"DƯ ẢNH",16,GOLD)
	for i in d.ECHO_CAP:
		var x:float = 988.0+float(i)*27.0
		if i==d.echoes.size()-1:
			diamond(x,623,11,CYAN)
			diamond(x,623,8,INK)
			diamond(x,623,5,CYAN)
		else: diamond(x,623,7,CYAN if i<d.echoes.size() else Color("56647a"))
	if d.echoes.is_empty():
		label(894,657,empty_echo_label(d),17,WHITE)
	else:
		label(894,657,d.Knight.MOVES[d.echoes.back()].title,18,CYAN)
		if key!="":
			draw_rect(Rect2(1135,613,36,24),CYAN)
			draw_string(font,Vector2(1135,631),key,HORIZONTAL_ALIGNMENT_CENTER,36,16,Color("091a27"))
			label(1180,631,"Trả ấn",17,WHITE)
	var tip := echo_tip(d)
	if tip!="": label(894,684,tip,16,CYAN)

func player_panel(d):
	draw_rect(Rect2(20,604,294,96),INK)
	var mode := "LUYỆN TẬP" if d.training else ("TRỢ LỰC" if d.assist else "KẺ ĐOẠT ẤN")
	label(36,629,mode+"     "+str(d.hp)+" / 100",16)
	label(260,629,"%.1f s" % (d.ticks/60.0),15,GOLD,true)
	meter(37,640,260,8,d.hp/100.0,CYAN)
	meter(37,656,260,4,d.energy/100.0,GOLD)
	label(36,685,("D-pad ↑" if pad_hints else "Q")+"  Tận nhật  "+str(d.energy)+"%",15,GOLD if d.energy==100 else WHITE)
	label(252,685,"Đang khóa" if d.locked else "Tự do",15,GOLD,true)
	# Leave the middle of the floor clear while the boss marks the impact area.
	if d.state=="wind": return
	draw_rect(Rect2(326,630,538,70),INK)
	label(595,657,"X   Chém      Y   Nặng      A   Nhảy      B   Né      LB   Phản" if pad_hints else "J   Chém      K   Nặng      Space   Nhảy      Shift   Né      F   Phản",16,WHITE,true)
	label(595,684,"Nhấn cần phải   Đổi khóa      Start   Hướng dẫn" if pad_hints else "Tab   Đổi khóa      Esc   Hướng dẫn",16,GOLD,true)

func results(d):
	draw_rect(Rect2(0,0,1280,720),Color("080c19c4"))
	draw_rect(Rect2(220,144,840,392),INK)
	draw_line(Vector2(220,144),Vector2(1060,144),GOLD,2)
	diamond(640,144,7,GOLD)
	var mode := "LUYỆN TẬP" if d.training else ("TRỢ LỰC" if d.assist else "TIÊU CHUẨN")
	label(640,190,mode+"    /    %.2f s" % (d.ticks/60.0),17,GOLD,true)
	label(640,249,"ĐOẠT NHẬT" if d.outcome=="won" else "TÀN QUANG",44,WHITE,true)
	var stats := [["Đánh trúng",d.landed],["Nhận đòn",d.hits],["Phản",d.parries],["Né chuẩn / vượt sóng",d.dodges]]
	for i in stats.size():
		var x := 340+i*200
		label(x,310,str(stats[i][1]),29,CYAN,true)
		label(x,339,stats[i][0],16,WHITE,true)
	draw_line(Vector2(278,364),Vector2(1002,364),Color("475165"))
	var move:String = d.last_hit if d.outcome=="lost" else d.rescue_move
	if move!="":
		var cause := "Lần đầu được giữ ở 1 HP  •  %.2f s" % (d.rescue_tick/60.0) if d.training else "Đòn kết thúc"
		label(640,398,cause+"  •  "+d.Knight.MOVES[move].title,18,RED,true)
		var advice := "Đợi thanh báo gần đầy rồi nhấn "+("LB." if pad_hints else "F.")
		if move=="ring":
			advice = "Khi thanh báo đầy một nửa, nhấn "+("A" if pad_hints else "Space")+" để nhảy qua sóng vàng."
		label(640,431,advice,17,WHITE,true)
	elif d.training:
		label(640,415,"Bạn đã hoàn thành trận tập mà không cần giữ mạng.",18,GOLD,true)
	label(640,492,"A    Đấu lại          Back    Về sảnh" if pad_hints else "R    Đấu lại          M    Về sảnh",21,CYAN,true)

func _draw():
	if not host: return
	var d = host.duel
	if host.mode=="title":
		for i in 64:
			draw_rect(Rect2(i*13,0,13,720),Color(0.019,0.033,0.074,0.92-i/72.0))
		draw_rect(Rect2(0,581,1280,139),INK)
		label(79,142,"I     /     Đ À I   T À N   N H Ậ T",17,GOLD)
		label(69,229,"E C L I P S E",70)
		label(82,273,"A   S   C   E   N   S   I   O   N",24,GOLD)
		draw_line(Vector2(80,309),Vector2(480,309),GOLD,1.5)
		diamond(480,309,5,GOLD)
		label(80,357,"Cướp lấy một đòn của thần linh.",21)
		label(80,388,"Giữ lại đến khi ngài sơ hở.",21)
		diamond(91,456,9,CYAN)
		label(117,463,("START" if pad_hints else "ENTER")+"     Khiêu chiến",23,CYAN)
		label(117,506,("Y" if pad_hints else "T")+"     Luyện tập      /      G     "+("Trợ lực" if host.profile.fields.assist else "Tiêu chuẩn"),17)
		var best:int = host.profile.fields.guide if host.profile.fields.assist else host.profile.fields.normal
		if best>0: label(80,553,"Kỷ lục   %.2f s" % (best/60.0),17,GOLD)
		options()
		var keys := "Cần trái   Di chuyển      Cần phải   Nhìn      Nhấn cần phải   Khóa mục tiêu      A   Nhảy      Start   Tạm dừng" if pad_hints else "WASD   Di chuyển      Chuột   Nhìn      Tab   Khóa mục tiêu      Space   Nhảy      Esc   Tạm dừng và xem phím"
		label(640,675,keys,16,GOLD,true)
	elif host.mode=="pause":
		draw_rect(Rect2(0,0,1280,720),INK)
		label(640,114,"TẠM DỪNG",34,GOLD,true)
		var lines := ["Cần trái   Di chuyển    •    Nhấn cần phải   Bật / tắt khóa    •    Cần phải   Nhìn" if pad_hints else "WASD   Di chuyển    •    Tab   Bật / tắt khóa    •    Chuột   Xoay khi mở khóa",
		"X   Chém   ×3    •    Y   Đánh mạnh    •    B   Né" if pad_hints else "J / Chuột trái   Chém   ×3    •    K / Chuột phải   Đánh mạnh    •    Shift   Né",
		"A   Nhảy    →    X    →    X    →    Y   Bổ xuống" if pad_hints else "Space   Nhảy    →    J    →    J    →    K   Bổ xuống",
		"LB   Phản đúng nhịp    →    X   Phản kích    •    Giữ LB để đỡ sau thế phản" if pad_hints else "F   Phản đúng nhịp    →    J   Phản kích    •    Giữ F để đỡ sau thế phản",
		"Vòng vàng   Nhảy qua hoặc né    •    Vạch đỏ   Phản hoặc né",
		("RB" if pad_hints else "E")+"   Trả ấn mới nhất    •    Kiếm tăng sát thương lúc lấy đà, ấn trời hồi máu, sóng phá giáp",
		"D-pad lên   Tận nhật khi đầy năng lượng    •    Back   Về sảnh" if pad_hints else "Q   Tận nhật khi đầy năng lượng    •    R   Đấu lại    •    M   Về sảnh"]
		for i in lines.size(): label(640,187+i*48,lines[i],18,WHITE,true)
		label(640,559,("START" if pad_hints else "ESC")+"    Tiếp tục",23,CYAN,true)
		options()
	elif host.mode=="result":
		results(d)
	else:
		draw_rect(Rect2(298,16,684,77),Color("080d1aba"))
		label(640,47,("I" if d.phase==1 else "II")+"    /    KỴ SĨ SA NGÃ",20,GOLD,true)
		meter(326,60,628,10,float(d.bhp)/d.MAX_BOSS,Color("d25a50"))
		meter(326,78,628,3,d.stagger/100.0,GOLD)
		if d.state=="wind" and d.outcome=="":
			var hint := "PHẢN HOẶC NÉ"
			if not d.caught(): hint = "NGOÀI TẦM"
			elif d.move=="ring": hint = "SÓNG SÁT ĐẤT" if d.hero.y>0 else "NHẢY HOẶC NÉ"
			elif d.hero.y>0: hint = "CÓ THỂ TRÚNG TRÊN KHÔNG"
			var msg:String = d.Knight.MOVES[d.move].title+"    /    "+hint
			var width := maxf(416,font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+32)
			var color := GOLD if d.move=="ring" else RED
			draw_rect(Rect2(640-width*0.5,108,width,51),INK)
			label(640,137,msg,21,color,true)
			meter(526,148,228,4,1.0-float(d.left)/d.duration,color)
		elif d.state=="break": label(640,132,"VỠ GIÁP   ×1.4",19,GOLD,true)
		elif d.state=="shift": label(640,132,"NHẬT THỰC    /    Miễn sát thương",18,GOLD,true)
		if d.locked and not host.cam.is_position_behind(d.boss+Vector3.UP*2):
			var p:Vector2 = host.cam.unproject_position(d.boss+Vector3.UP*2)
			draw_arc(p,11,0,TAU,24,WHITE,1.4,true)
			diamond(p.x,p.y,3,GOLD)
		if timer>0:
			var width := font.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+32
			draw_rect(Rect2(640-width*0.5,523,width,42),INK)
			label(640,552,note,23,CYAN,true)
		player_panel(d)
		echo_panel(d)
	if host.save_error: label(640,707,"Không lưu được dữ liệu. Vẫn chơi được trong phiên này.",14,RED,true)
	if host.stats: label(20,30,"%d FPS   •   %d draws" % [Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],15)
