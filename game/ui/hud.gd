extends Control

const Bindings = preload("res://game/input/bindings.gd")
const GOLD = Color("f6ca85")
const INK = Color("0a0e1aeb")
const WHITE = Color("fff4e4")
const CYAN = Color("79f4f5")
const RED = Color("ff9573")
# Leave the top center clear for the knight's helm during the close Q sweep.
const BOSS_HEADER = Rect2(20,16,572,44)
const BOSS_CUE = Rect2(20,64,572,52)
const BOSS_TRACK = Rect2(218,101,356,6)
const BOSS_RAIL = Color("343d55")
const CUE_SIZE = 21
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

func meter(x:float,y:float,w:float,h:float,t:float,c:Color,track:=INK):
	draw_rect(Rect2(x-2,y-2,w+4,h+4),INK)
	if track!=INK: draw_rect(Rect2(x,y,w,h),track)
	if t<=0: return
	draw_rect(Rect2(x,y,w*t,h),c)
	draw_line(Vector2(x,y),Vector2(x+w*t,y),WHITE*Color(1,1,1,0.62))

func onoff(enabled:bool) -> String:
	return "Bật" if enabled else "Tắt"

func options():
	var o:Dictionary = host.profile.fields
	var settings := "F1   Giảm hiệu ứng  "+onoff(o.reduced)+"      F2   Rung  "+onoff(not o.calm and not o.reduced)+"      F3   Âm  "+onoff(o.sound)+"      F4   "+("Thấp" if o.low else "Tiêu chuẩn")
	label(640,625,settings+"      "+("X" if pad_hints else "C")+"   Điều khiển",16,WHITE,true)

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
		if d.echoes.back()=="breath": return "Trả ấn lửa khi Dấu băng đang báo."
		if d.echoes.back()=="snow": return "Trả ấn sóng để phá giáp Nữ Hoàng."
		if d.mirrors.next_mirror()<0: return "Đã vỡ hết trụ. Tia sẽ đi thẳng."
		return "Trả ấn băng để chặn tia phản."
	if d.furnace:
		match d.echoes.back():
			"breath": return "Trả ấn lửa để mở lối nguội."
			"landing": return "Trả ấn sóng để phá giáp rồng."
			_: return "Trả ấn khi rồng lấy đà."
	match d.moves[d.echoes.back()].kind:
		"circle": return "Giáp đã vỡ. Để dành ấn sóng." if d.state=="break" else "Trả ấn sóng để phá giáp kỵ sĩ."
		"seal": return "Trả ấn để hồi tối đa 14 HP."
		_: return "Trả ấn mạnh hơn khi kỵ sĩ lấy đà."

func seal_age(d) -> int:
	var fx = host.fx
	if not fx.seal_mark or d.echoes.is_empty() or d.echoes.size()!=fx.seal_count or d.outcome!="": return -1
	var age:int = d.ticks-fx.seal_tick
	return age if age<28 else -1

func seal_flight(d):
	var age := seal_age(d)
	if age<0 or age>=18 or host.fx.reduced: return
	var point:Vector3 = host.fx.seal_mark.global_position
	if host.cam.is_position_behind(point): return
	var start:Vector2 = host.cam.unproject_position(point)
	var end := Vector2(988+27*(d.echoes.size()-1),623)
	var bend := Vector2(end.x+38,minf(start.y,end.y)-66)
	var previous := start
	for i in 7:
		var t := clampf((age+i-6)/17.0,0.0,1.0)
		var p := start.lerp(bend,t).lerp(bend.lerp(end,t),t)
		if i>0 and p!=previous:
			draw_line(previous,p,Color(GOLD,0.12*i),0.5+0.5*i,true)
		previous = p
	diamond(previous.x,previous.y,6,GOLD)
	diamond(previous.x,previous.y,3,WHITE)

func echo_panel(d):
	var key := echo_key(d)
	var age := seal_age(d)
	draw_rect(Rect2(876,604,384,96),INK)
	label(894,629,"DƯ ẢNH",16,GOLD)
	for i in d.echo_cap():
		var x:float = 988.0+float(i)*27.0
		if i==d.echoes.size()-1:
			diamond(x,623,11,CYAN)
			diamond(x,623,8,INK)
			diamond(x,623,5,CYAN)
			if age>=0 and (host.fx.reduced or age>=16):
				# Still brackets identify the newly awarded seal even at capacity.
				for side in [-1,1]:
					var apex := Vector2(x,623+side*15)
					for dx in [-7,7]:
						draw_line(apex,apex+Vector2(dx,-side*6),GOLD,2.5,true)
		else: diamond(x,623,7,CYAN if i<d.echoes.size() else Color("56647a"))
	if d.echoes.is_empty():
		label(894,657,empty_echo_label(d),17,WHITE)
	else:
		label(894,657,d.echo_spec(d.echoes.back()).title,18,CYAN)
		if key!="":
			draw_rect(Rect2(1107,613,64,24),CYAN)
			draw_string(font,Vector2(1107,631),key,HORIZONTAL_ALIGNMENT_CENTER,64,16,Color("091a27"))
			label(1180,631,"Trả ấn",17,WHITE)
	var tip := echo_tip(d)
	if tip!="": label(894,684,tip,16,CYAN)

func boss_hint(d) -> String:
	if d.outcome!="": return ""
	if d.furnace and d.furnace.hot(d.ground(d.hero),d.HERO_RADIUS):
		if d.furnace.burning>0: return "RỜI DUNG NHAM"
		if not d.caught(): return "RỜI MÚI KẺ VẠCH"
	if d.state!="wind": return ""
	if not d.caught(): return "NGOÀI TẦM"
	if d.move in ["ring","landing","snow"]: return "SÓNG SÁT ĐẤT" if d.hero.y>0 else "NHẢY HOẶC NÉ"
	return "CÓ THỂ TRÚNG TRÊN KHÔNG" if d.hero.y>0 else "PHẢN HOẶC NÉ"

func boss_panel(d):
	draw_rect(BOSS_HEADER,INK)
	diamond(46,38,17,GOLD)
	diamond(46,38,15,INK)
	label(46,44,"I" if d.phase==1 else "II",16,GOLD,true)
	label(139 if d.mirrors else 132,45,d.encounter.title,16 if d.mirrors else 19,GOLD,true)
	var x := BOSS_TRACK.position.x
	var w := BOSS_TRACK.size.x
	meter(x,27,w,10,float(d.bhp)/d.MAX_BOSS,Color("ee6b58"),BOSS_RAIL)
	meter(x,45,w,4,d.stagger/100.0,GOLD,BOSS_RAIL)
	var hint := boss_hint(d)
	if hint!="":
		var wave:bool = d.move in ["ring","landing","snow"]
		var color := GOLD if wave else RED
		draw_rect(BOSS_CUE,INK)
		var burning:bool = d.furnace!=null and d.furnace.burning>0
		label(110,97,"Dung nham" if burning else d.moves[d.move].title,CUE_SIZE,WHITE,true)
		diamond(202,90,4,color)
		label(x+w*0.5,91,hint,CUE_SIZE,color,true)
		var progress:float = float(d.furnace.burning)/d.furnace.BURN_TICKS if burning else 1.0-float(d.left)/d.duration
		meter(x,BOSS_TRACK.position.y,w,BOSS_TRACK.size.y,progress,color,Color("48526b"))
		if wave: diamond(x+w*0.5,BOSS_TRACK.end.y+4,3,WHITE)
	elif d.state in ["break","shift"]:
		draw_rect(BOSS_CUE,INK)
		var status := "VỠ GIÁP   ×1.4" if d.state=="break" else "NHẬT THỰC    /    Miễn sát thương"
		if d.furnace and d.state=="shift": status = "GIÓ ĐẢO CHIỀU    /    Miễn sát thương"
		if d.mirrors and d.state=="shift": status = "GƯƠNG XOAY    /    Miễn sát thương"
		label(306,97,status,19,GOLD,true)

func player_panel(d):
	for i in 2:
		var id:int = d.skills.active[i]
		if id==0: continue
		var key:String = host.controls.bindings.skill_label(pad_hints,i)
		var ready:bool = d.action=="idle" and d.skills.reason(d,id)==""
		var x := 20+i*149
		draw_rect(Rect2(x,566,145,33),INK)
		label(x+72,588,key+"  "+d.SkillSpec.NAMES[id],15,CYAN if ready else Color("c2c8da"),true)
	draw_rect(Rect2(20,604,294,96),INK)
	var mode := "LUYỆN TẬP" if d.training else ("TRỢ LỰC" if d.assist else "KẺ ĐOẠT ẤN")
	label(36,629,mode+"     "+str(d.hp)+" / 100",16)
	label(260,629,"%.1f s" % (d.ticks/60.0),15,GOLD,true)
	meter(37,640,260,8,d.hp/100.0,CYAN)
	meter(37,656,260,4,d.energy/100.0,GOLD)
	label(36,685,button("totality")+"  Tận nhật  "+str(d.energy)+"%",15,GOLD if d.energy==100 else WHITE)
	label(252,685,"Đang khóa" if d.locked else "Tự do",15,GOLD,true)
	# Leave the middle of the floor clear while the boss marks the impact area.
	if d.state=="wind": return
	draw_rect(Rect2(326,630,538,70),INK)
	label(595,657,"%s  Chém    %s  Nặng    %s  Nhảy    %s  Né    %s  Phản"%[button("light"),button("heavy"),button("jump"),button("dash"),button("parry")],16,WHITE,true)
	label(595,684,button("lock")+"   Đổi khóa      "+("Start" if pad_hints else "Esc")+"   Hướng dẫn",16,GOLD,true)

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
		label(640,398,cause+"  •  "+d.moves[move].title,18,RED,true)
		var advice := "Đợi thanh báo gần đầy rồi nhấn "+button("parry")+"."
		if move=="breath": advice = "Rời vùng kẻ vạch hoặc trả ấn lửa để mở lối nguội."
		if move=="prism": advice = "Rời cả hai vạch hoặc trả ấn băng để chặn tia phản."
		if move in ["ring","landing","snow"]:
			advice = "Khi thanh báo đầy một nửa, nhấn "+button("jump")+" để nhảy qua sóng vàng."
		label(640,431,advice,17,WHITE,true)
	elif d.training:
		label(640,415,"Bạn đã hoàn thành trận tập mà không cần giữ mạng.",18,GOLD,true)
	label(640,492,"A    Đấu lại          Back    Về sảnh" if pad_hints else "R    Đấu lại          M    Về sảnh",21,CYAN,true)

func _draw():
	if not host: return
	if host.gear.visible:
		host.gear.draw(self,host.duel)
		return
	if host.menu.visible:
		host.menu.draw(self,host.controls.bindings)
		return
	var d = host.duel
	if host.mode=="title":
		for i in 64:
			draw_rect(Rect2(i*13,0,13,720),Color(0.019,0.033,0.074,0.92-i/72.0))
		draw_rect(Rect2(0,581,1280,139),INK)
		var number := "III" if d.mirrors else ("II" if d.furnace else "I")
		label(79,142,number+"     /     "+d.encounter.arena.to_upper(),17,GOLD)
		label(69,229,"E C L I P S E",70)
		label(82,273,"A   S   C   E   N   S   I   O   N",24,GOLD)
		draw_line(Vector2(80,309),Vector2(480,309),GOLD,1.5)
		diamond(480,309,5,GOLD)
		if d.mirrors:
			label(80,357,"Tia đổi hướng một lần ở gương.",21)
			label(80,388,"Trả ấn để đóng gương, đánh mạnh để phá trụ.",21)
		else:
			label(80,357,"Rời múi sáng trước khi lửa tràn." if d.furnace else "Cướp lấy một đòn của thần linh.",21)
			label(80,388,"Trả ấn lửa để mở lối nguội." if d.furnace else "Giữ lại đến khi ngài sơ hở.",21)
		diamond(91,456,9,CYAN)
		label(117,463,("START" if pad_hints else "ENTER")+"     Khiêu chiến",23,CYAN)
		label(117,506,("Y" if pad_hints else "T")+"     Luyện tập      /      G     "+("Trợ lực" if host.profile.fields.assist else "Tiêu chuẩn"),17)
		var best:int = host.profile.fields.guide if host.profile.fields.assist else host.profile.fields.normal
		var select := "D-pad  ←  Kỵ Sĩ    →  Rồng Lửa    ↑  Nữ Hoàng Băng" if pad_hints else "1   Kỵ Sĩ     /     2   Rồng Lửa     /     3   Nữ Hoàng Băng"
		label(80,553,select,17,GOLD)
		if d.furnace or d.mirrors or not host.gear.classic(): label(585,553,"Chưa lưu kỷ lục",16,CYAN)
		elif best>0: label(585,553,"Kỷ lục   %.2f s" % (best/60.0),17,GOLD)
		draw_rect(Rect2(917,518,329,49),INK)
		label(936,549,"B    Trang bị",18,CYAN)
		label(1158,549,host.gear.WEAPONS[host.gear.equipped[0]],18,GOLD,true)
		options()
		var keys := "%s   Di chuyển      %s   Nhìn      %s   Khóa mục tiêu      %s   Nhảy      %s   Tạm dừng và xem phím"%[movement(),"Cần phải" if pad_hints else "Chuột",button("lock"),button("jump"),"Start" if pad_hints else "Esc"]
		label(640,675,keys,16,GOLD,true)
	elif host.mode=="pause":
		draw_rect(Rect2(0,0,1280,720),INK)
		label(640,114,"TẠM DỪNG",34,GOLD,true)
		var lines := [
			"%s   Di chuyển    •    %s   Bật / tắt khóa    •    %s   Xoay khi mở khóa"%[movement(),button("lock",true),"Cần phải" if pad_hints else "Chuột"],
			"%s   Chém   ×3    •    %s   Đánh mạnh    •    %s   Né"%[button("light",true),button("heavy",true),button("dash",true)],
			"%s   Nhảy    →    %s    →    %s    →    %s   Bổ xuống"%[button("jump",true),button("light"),button("light"),button("heavy")],
			"%s   Phản đúng nhịp    →    %s   Phản kích    •    Giữ %s để đỡ sau thế phản"%[button("parry",true),button("light"),button("parry")],
			"Vòng vàng   Nhảy qua hoặc né    •    Vạch đỏ   Phản hoặc né",
			button("echo",true)+"   Trả ấn mới nhất    •    Kiếm tăng sát thương lúc lấy đà, ấn trời hồi máu, sóng phá giáp",
			button("totality",true)+"   Tận nhật khi đầy năng lượng    •    "+("Back   Về sảnh" if pad_hints else "R   Đấu lại    •    M   Về sảnh")]
		if d.furnace: lines[5] = button("echo",true)+"   Trả ấn lửa để mở lối nguội    •    Chạy khỏi múi kẻ vạch trước khi lửa tràn"
		if d.mirrors: lines[5] = button("echo",true)+"   Trả ấn tia hoặc dấu băng để đóng gương    •    Đánh mạnh gần trụ để phá gương"
		for i in lines.size(): label(640,187+i*48,lines[i],18,WHITE,true)
		if not host.gear.classic():
			var gear = host.gear
			var list:String = gear.WEAPONS[d.weapon]
			for i in range(1,5):
				var id:int = gear.equipped[i]
				if id==0: continue
				var key:String = host.controls.bindings.skill_label(pad_hints,i-1)+"  " if i<=2 else ""
				list += "    •    "+key+gear.NAMES[id]
			label(640,517,list,17,CYAN,true)
		label(640,559,("START" if pad_hints else "ESC")+"    Tiếp tục",23,CYAN,true)
		options()
	elif host.mode=="result":
		results(d)
	else:
		seal_flight(d)
		boss_panel(d)
		var anchor:Vector3 = d.boss+Vector3.UP*(host.dragon.focus_height if d.furnace else 2.0)
		if d.locked and not host.cam.is_position_behind(anchor):
			var p:Vector2 = host.cam.unproject_position(anchor)
			draw_arc(p,11,0,TAU,24,WHITE,1.4,true)
			diamond(p.x,p.y,3,GOLD)
		if timer>0:
			var width := font.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+32
			draw_rect(Rect2(640-width*0.5,523,width,42),INK)
			label(640,552,note,23,CYAN,true)
		player_panel(d)
		echo_panel(d)
	if host.save_error: label(640,707,"Không lưu được dữ liệu. Vẫn chơi được trong phiên này.",14,RED,true)
	if host.stats: label(1060,30,"%d FPS   •   %d draws" % [Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],15)
