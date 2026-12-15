extends Control

const GOLD = Color("f6ca85")
const INK = Color("0a0e1aeb")
const WHITE = Color("fff4e4")
const CYAN = Color("79f4f5")
const RED = Color("ff9573")
var host
var note := ""
var timer := 0.0
var font := ThemeDB.fallback_font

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
		label(117,463,"ENTER     Khiêu chiến",23,CYAN)
		label(117,506,"T     Luyện tập      /      G     "+("Trợ lực" if host.profile.fields.assist else "Tiêu chuẩn"),17)
		var best:int = host.profile.fields.guide if host.profile.fields.assist else host.profile.fields.normal
		if best>0: label(80,553,"Kỷ lục   %.2f s" % (best/60.0),17,GOLD)
		options()
		label(640,675,"WASD   Di chuyển      Chuột   Nhìn      Tab   Khóa mục tiêu      Space   Nhảy      Esc   Tạm dừng và xem phím",16,GOLD,true)
	elif host.mode=="pause":
		draw_rect(Rect2(0,0,1280,720),INK)
		label(640,114,"TẠM DỪNG",34,GOLD,true)
		var lines := ["WASD   Di chuyển    •    Tab   Bật / tắt khóa    •    Chuột   Xoay khi mở khóa",
		"J / Chuột trái   Chém   ×3    •    K / Chuột phải   Đánh mạnh    •    Shift   Né",
		"Space   Nhảy    →    J    →    J    →    K   Bổ xuống",
		"F   Phản đúng nhịp    →    J   Phản kích    •    Giữ F để đỡ sau thế phản",
		"Vòng vàng   Nhảy qua hoặc né    •    Vạch đỏ   Phản hoặc né",
		"E   Trả ấn mới nhất    •    Kiếm tăng sát thương lúc lấy đà, ấn trời hồi máu, sóng phá giáp",
		"Q   Tận nhật khi đầy năng lượng    •    R   Đấu lại    •    M   Về sảnh"]
		for i in lines.size(): label(640,187+i*48,lines[i],18,WHITE,true)
		label(640,559,"ESC    Tiếp tục",23,CYAN,true)
		options()
	else:
		draw_rect(Rect2(298,16,684,77),Color("080d1aba"))
		label(640,47,("I" if d.phase==1 else "II")+"    /    KỴ SĨ SA NGÃ",20,GOLD,true)
		meter(326,60,628,10,float(d.bhp)/d.MAX_BOSS,Color("d25a50"))
		meter(326,78,628,3,d.stagger/100.0,GOLD)
		if d.state=="wind" and d.outcome=="":
			var msg:String = d.Knight.MOVES[d.move].title+"    /    "+("NHẢY HOẶC NÉ" if d.move=="ring" else "PHẢN HOẶC NÉ")
			draw_rect(Rect2(432,108,416,51),INK)
			label(640,137,msg,21,GOLD if d.move=="ring" else RED,true)
			meter(526,148,228,4,1.0-float(d.left)/d.duration,GOLD)
		elif d.state=="break": label(640,132,"VỠ GIÁP   ×1.4",19,GOLD,true)
		elif d.state=="shift": label(640,132,"NHẬT THỰC    /    Miễn sát thương",18,GOLD,true)
		if d.locked and not host.cam.is_position_behind(d.boss+Vector3.UP*2):
			var p:Vector2 = host.cam.unproject_position(d.boss+Vector3.UP*2)
			draw_arc(p,11,0,TAU,24,WHITE,1.4,true)
			diamond(p.x,p.y,3,GOLD)
		if timer>0: label(640,506,note,23,CYAN,true)
		draw_rect(Rect2(0,579,1280,141),Color("070d1ae3"))
		label(43,608,("LUYỆN TẬP" if d.training else ("TRỢ LỰC" if d.assist else "KẺ ĐOẠT ẤN"))+"     "+str(d.hp)+" / 100",16)
		meter(44,622,283,9,d.hp/100.0,CYAN)
		meter(44,643,283,5,d.energy/100.0,GOLD)
		label(44,677,"Q    Tận nhật   "+str(d.energy)+"%",16,GOLD if d.energy==100 else WHITE)
		label(395,615,"E    DƯ ẢNH",15,GOLD)
		for i in 3: diamond(416+i*32,647,10,CYAN if d.echoes.size()>i else Color("445069"))
		if not d.echoes.is_empty(): label(395,685,d.Knight.MOVES[d.echoes.back()].title,16,CYAN)
		label(646,616,"J   Chém      K   Nặng      Space   Nhảy      Shift   Né      F   Phản",17)
		label(646,651,"Tab   "+("Đang khóa" if d.locked else "Tự do")+"      Esc   Hướng dẫn      %.1f s" % (d.ticks/60.0),16,GOLD)
		if d.counter>0: label(646,684,"J   Phản kích ngay",18,CYAN)
		if host.mode=="result":
			draw_rect(Rect2(0,0,1280,720),Color("080c19ca"))
			label(640,264,"ĐOẠT NHẬT" if d.outcome=="won" else "TÀN QUANG",48,GOLD,true)
			label(640,325,"%.2f s    /    Phản %d    /    Né chuẩn hoặc vượt sóng %d    /    Trúng %d" % [d.ticks/60.0,d.parries,d.dodges,d.hits],19,WHITE,true)
			if d.outcome=="lost":
				label(640,377,"Đòn kết thúc    "+d.Knight.MOVES[d.last_hit].title+"     •     "+("Nhảy qua sóng vàng." if d.last_hit=="ring" else "Đợi thanh báo gần đầy rồi nhấn F."),18,RED,true)
			label(640,459,"R    Đấu lại          M    Về sảnh",21,CYAN,true)
	if host.save_error: label(640,707,"Không lưu được dữ liệu. Vẫn chơi được trong phiên này.",14,RED,true)
	if host.stats: label(20,30,"%d FPS   •   %d draws" % [Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],15)
