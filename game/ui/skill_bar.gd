extends RefCounted

const TechniqueSpec = preload("res://game/core/technique_spec.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
const WeaponSpec = preload("res://game/core/weapon_spec.gd")

const DOCK := Rect2(416,642,448,64)
const PORTRAIT := Rect2(424,649,42,42)
const WEAPON_CAP := Rect2(449,676,17,15)
const SLOT_Y := 649.0
const SLOT_SIZE := 40.0
const SLOT_X := [474.0,520.0,566.0,612.0]
const ECHO_RECT := Rect2(660,650,38,38)
const ULT_RECT := Rect2(706,646,46,46)
const PICK_BTN := Rect2(760,650,94,38)
const PICK_BTN_WUKONG := Rect2(1224,664,26,26)
const WUKONG_SLOT_X := [944.0,988.0,1032.0,1076.0]
const WUKONG_SLOT_Y := 652.0
const WUKONG_SLOT_SZ := 38.0
const WUKONG_ECHO_RECT := Rect2(1124,652,38,38)
const WUKONG_ULT_RECT := Rect2(1170,646,46,46)
const PICKER_PANEL := Rect2(44,214,1192,412)
const PRESETS := [
	["Bá Vương Shonen (29–32)",[29,30,31,32]],
	["Tứ Hệ Nguyên Tố (25–28)",[25,26,27,28]],
	["Bão Tuyệt Kỹ (21–24)",[21,22,23,24]],
	["Không Chiến Hư Không (17–20)",[17,18,19,20]]
]

const SCALE_LABELS := ["Sân 24m","Đại 48m","Vô Cực 70m"]
const WEAPON_BADGES := ["I","II","ĐK","TT","LT","TB","NL"]

const DOCK_LABELS := [
	"",
	"Nguyệt",
	"Ảnh Kích",
	"Thiên Ấn",
	"Nhật Giáp",
	"Liên Vũ",
	"Phá Không",
	"Huyết Nhật",
	"Tinh Lưu",
	"Vạn Kiếm",
	"Thiên Thạch",
	"Thời Không",
	"Long Hồn",
	"Băng Hà",
	"Lôi Ngục",
	"Viêm Quyển",
	"Tinh Đồ",
	"Ngự Không",
	"Hư Không",
	"Hố Đen",
	"Thiên Phạt",
	"Thủy Long",
	"Bạo Phá",
	"Thần Lôi",
	"Liên Trảm",
	"Địa Chấn",
	"Cuồng Phong",
	"Huyền Mộc",
	"Băng Hỏa",
	"Liên Hoàn",
	"Bá Vương",
	"Thiên Tuyến",
	"Đại Địa"
]

const SHORT_NAMES := [
	"",
	"Nguyệt Trảm",
	"Ảnh Kích",
	"Thiên Ấn",
	"Nhật Giáp",
	"Liên Vũ",
	"Phá Không",
	"Huyết Nhật",
	"Tinh Lưu",
	"Vạn Kiếm",
	"Thiên Thạch",
	"Thời Không",
	"Long Hồn",
	"Băng Hà",
	"Lôi Ngục",
	"Viêm Quyển",
	"Tinh Đồ",
	"Ngự Không ✦",
	"Hư Không",
	"Hố Đen",
	"Thiên Phạt",
	"Thủy Long",
	"Nhật Thực",
	"Thần Lôi",
	"Ảnh Nguyệt",
	"Địa Chấn",
	"Cuồng Phong",
	"Huyền Mộc",
	"Băng Hỏa",
	"Liên Hoàn",
	"Bá Vương",
	"Thiên Tuyến",
	"Đại Địa"
]
const PICKER_TAGS := [
	"",
	"Băng · Sóng",
	"Hư · Biến ảnh",
	"Quang · Trụ",
	"Quang · Khiên",
	"Phong · 3 nhát",
	"Băng · Hất",
	"Hỏa · Đâm",
	"Quang · Nạp Q",
	"Quang · 9 kiếm",
	"Hỏa · Nứt sàn",
	"Hư · Chậm",
	"Lôi · Song long",
	"Băng · 16 gai",
	"Lôi · Giật×3",
	"Hỏa · Bão 6m",
	"Quang · Cánh",
	"Phong · Bay",
	"Hư · 7 vết cắt",
	"Hư · Hố đen",
	"Quang · 6 thương",
	"Thủy · Vòm",
	"Hỏa · Tân tinh",
	"Lôi · Thánh trụ",
	"Phong · 5 nhát",
	"Thổ · 10 trụ đá",
	"Phong · Lốc×3",
	"Mộc · +14 HP",
	"Băng+Hỏa · Nổ",
	"Shonen · 7 nhát",
	"Bá Vương · Sét",
	"Tơ · 12 sợi×4",
	"Bổ 7m · Vỡ sân"
]

# Elemental palette per skill: [bg_top, bg_bot, primary, accent]
const PALETTES := {
	1:  [Color("0d2648"),Color("061126"),Color("6ef5ff"),Color("c49bff")], # Nguyệt Trảm
	2:  [Color("271347"),Color("0d0720"),Color("e17aff"),Color("6ef5ff")], # Ảnh Kích
	3:  [Color("16264a"),Color("090f24"),Color("ffd37a"),Color("7af5ff")], # Thiên Ấn
	4:  [Color("143638"),Color("07181d"),Color("f7cb74"),Color("79f7c8")], # Nhật Giáp
	5:  [Color("3b1430"),Color("160716"),Color("ff7fa8"),Color("ffe29e")], # Liên Vũ
	6:  [Color("103152"),Color("071529"),Color("7ee4ff"),Color("fff1b8")], # Phá Không
	7:  [Color("42111d"),Color("18050b"),Color("ff5c5c"),Color("ffd07a")], # Huyết Nhật
	8:  [Color("113344"),Color("061422"),Color("7bf7e6"),Color("f6ca85")], # Tinh Lưu
	9:  [Color("182952"),Color("080f24"),Color("85f2ff"),Color("ffd980")], # Vạn Kiếm
	10: [Color("471816"),Color("19070d"),Color("ff8347"),Color("d47aff")], # Thiên Thạch
	11: [Color("1a1b4b"),Color("090b22"),Color("a799ff"),Color("72f7ee")], # Thời Không
	12: [Color("103645"),Color("061420"),Color("62f5d9"),Color("ffd26e")], # Long Hồn
	13: [Color("0d3154"),Color("06162b"),Color("7cf7ff"),Color("d6f8ff")], # Băng Hà
	14: [Color("26144d"),Color("0c0721"),Color("8ef7ff"),Color("cf75ff")], # Lôi Ngục
	15: [Color("4d190e"),Color("1c0705"),Color("ff7b29"),Color("ffe066")], # Viêm Quyển
	16: [Color("132654"),Color("070e26"),Color("ffd97d"),Color("72f5ff")], # Tinh Đồ
	17: [Color("0e3a5c"),Color("06182c"),Color("7ef9ff"),Color("ffe382")], # Ngự Không
	18: [Color("3d0c24"),Color("14040e"),Color("ff2968"),Color("e294ff")], # Hư Không
	19: [Color("1c0d3b"),Color("070312"),Color("ffb047"),Color("c970ff")], # Hố Đen
	20: [Color("3d2c0e"),Color("171005"),Color("ffe074"),Color("fff6cc")], # Thiên Phạt
	21: [Color("0b364d"),Color("041524"),Color("42e8ff"),Color("d4ffff")], # Thủy Long Toàn
	22: [Color("541808"),Color("1f0603"),Color("ff6a14"),Color("fff088")], # Nhật Thực Bạo Phá
	23: [Color("2b2410"),Color("0d0b08"),Color("ffe875"),Color("7cf7ff")], # Cửu Thiên Thần Lôi
	24: [Color("420c2b"),Color("150412"),Color("ff4796"),Color("75f5ff")], # Ảnh Nguyệt Liên Trảm
	25: [Color("3b220d"),Color("170c04"),Color("ffb838"),Color("ff661a")], # Địa Chấn Nham Thạch (Thổ)
	26: [Color("0c3b29"),Color("041712"),Color("42f59e"),Color("8cfaff")], # Cuồng Phong Liệt Nhận (Phong)
	27: [Color("38142f"),Color("120c14"),Color("ff80c4"),Color("7cf7b8")], # Huyền Mộc Hoa Vũ (Mộc)
	28: [Color("142c4a"),Color("290c08"),Color("5cf2ff"),Color("ff661c")], # Băng Hỏa Lưỡng Nghi (Song hệ)
	29: [Color("4f0e1c"),Color("1a050b"),Color("ff3b5c"),Color("ffd852")], # Liên Hoàn Bộc Phá (Shonen)
	30: [Color("380512"),Color("0c0206"),Color("ff1438"),Color("ffd448")], # Bá Vương Chấn Thiên (Bá Vương)
	31: [Color("470b22"),Color("14040c"),Color("ff245e"),Color("ffe070")], # Thiên Tuyến Đoạn Không (Tơ)
	32: [Color("52120a"),Color("1a0404"),Color("ff2838"),Color("ffd448")]  # Đại Địa Phá Toái (Meteor Slam)
}

var open := false
var slot_cursor := 0
var skill_cursor := 1
var prev_cd := [0,0,0,0]
var ready_pop := [0.0,0.0,0.0,0.0]

func reset_fx():
	prev_cd = [0,0,0,0]
	ready_pop = [0.0,0.0,0.0,0.0]

func advance(dt:float,d):
	for i in 4:
		var cur_c:int = d.tech.cd[i]
		if prev_cd[i] > 0 and cur_c <= 0:
			ready_pop[i] = 1.0
		prev_cd[i] = cur_c
		ready_pop[i] = maxf(0.0,ready_pop[i] - dt * 3.8)

static func square_fill(hud,r:Rect2,top:Color,bot:Color):
	var pts := PackedVector2Array([
		r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)
	])
	hud.draw_polygon(pts,PackedColorArray([top,top,bot,bot]))

static func square_border(hud,r:Rect2,outer:Color,inner:Color,thick:=1.8):
	hud.draw_rect(r.grow(1.0),Color(0.02,0.03,0.08,0.92),false,2.0)
	hud.draw_rect(r,outer,false,thick)
	hud.draw_rect(r.grow(-2.0),inner,false,1.0)

static func ray_on_square(c:Vector2,half:float,ang:float) -> Vector2:
	var dx := cos(ang)
	var dy := sin(ang)
	var scale_s := half/maxf(0.0001,maxf(absf(dx),absf(dy)))
	return c+Vector2(dx,dy)*scale_s

static func draw_cd_pie(hud,r:Rect2,ratio:float):
	var rem := clampf(ratio,0.0,1.0)
	if rem<=0.001: return
	hud.draw_rect(r,Color(0.02,0.04,0.09,0.44))
	var c := r.position+r.size*0.5
	var half := r.size.x*0.5
	var start_a := -PI*0.5+TAU*(1.0-rem)
	var end_a := PI*1.5
	var steps := maxi(4,int(ceil(rem*24.0)))
	var poly := PackedVector2Array([c])
	for i in range(steps+1):
		var a := lerpf(start_a,end_a,float(i)/float(steps))
		poly.append(ray_on_square(c,half,a))
	hud.draw_colored_polygon(poly,Color(0.02,0.03,0.08,0.68))
	var hand := ray_on_square(c,half-1.0,start_a)
	hud.draw_line(c,hand,Color(0.65,0.95,1.0,0.85),1.4,true)

static func keycap(hud,x:float,y:float,txt:String,lit:bool,w:=14.0):
	var h := 14.0
	var box := Rect2(x,y,w,h)
	var gold_c:Color = hud.GOLD
	hud.draw_rect(box,Color("070d1ceb"))
	hud.draw_rect(box,gold_c if lit else Color("596782"),false,1.1)
	hud.draw_string(hud.font,Vector2(x,y+11.0),txt,HORIZONTAL_ALIGNMENT_CENTER,w,9 if w>15.0 else 10,gold_c if lit else Color("b9c3d8"))

static func draw_portrait(hud,r:Rect2,hero_id:int,weapon_id:int,show_caps:=true):
	var st:Array = HeroSpec.STYLES[clampi(hero_id,0,HeroSpec.COUNT-1)]
	var hair_col := Color(String(st[5]))
	var coat_col := Color(String(st[6]))
	var eye_v:Vector3 = st[3]
	var eye_col := Color(eye_v.x,eye_v.y,eye_v.z)
	var gold_c:Color = hud.GOLD
	var s := r.size.x/52.0
	square_fill(hud,r,coat_col.darkened(0.35),Color("070d1c"))
	var c := r.position+r.size*0.5
	hud.draw_circle(c+Vector2(0,-4)*s,17.0*s,Color("060a16"))
	hud.draw_arc(c+Vector2(0,-4)*s,17.2*s,0,TAU,24,Color(gold_c,0.72),1.4*s,true)
	hud.draw_arc(c+Vector2(0,-4)*s,14.2*s,-0.6,2.3,14,Color(eye_col,0.65),1.1*s,true)
	hud.draw_colored_polygon(PackedVector2Array([
		c+Vector2(-21,25)*s,c+Vector2(-13,9)*s,c+Vector2(0,14)*s,c+Vector2(13,9)*s,c+Vector2(21,25)*s
	]),coat_col)
	hud.draw_line(c+Vector2(-13,9)*s,c+Vector2(0,16)*s,gold_c,1.3*s,true)
	hud.draw_line(c+Vector2(13,9)*s,c+Vector2(0,16)*s,gold_c,1.3*s,true)
	hud.draw_colored_polygon(PackedVector2Array([
		c+Vector2(-15,10)*s,c+Vector2(-16,-8)*s,c+Vector2(-9,-18)*s,c+Vector2(0,-20)*s,
		c+Vector2(9,-18)*s,c+Vector2(16,-8)*s,c+Vector2(15,10)*s,c+Vector2(10,0)*s,c+Vector2(-10,0)*s
	]),hair_col.darkened(0.1))
	hud.draw_colored_polygon(PackedVector2Array([
		c+Vector2(-9,-4)*s,c+Vector2(9,-4)*s,c+Vector2(7,6)*s,c+Vector2(0,11)*s,c+Vector2(-7,6)*s
	]),Color("ffe5d8"))
	hud.draw_colored_polygon(PackedVector2Array([
		c+Vector2(-12,-11)*s,c+Vector2(12,-11)*s,c+Vector2(9,-1)*s,c+Vector2(3,-6)*s,
		c+Vector2(0,0)*s,c+Vector2(-4,-6)*s,c+Vector2(-10,-1)*s
	]),hair_col.lightened(0.14))
	for sx in [-1.0,1.0]:
		hud.draw_rect(Rect2(c.x+(sx*4.6-2.1)*s,c.y+0.5*s,4.2*s,2.4*s),eye_col)
		hud.draw_rect(Rect2(c.x+(sx*4.6-0.8)*s,c.y+0.6*s,1.5*s,1.3*s),Color.WHITE)
	square_border(hud,r,gold_c,Color(eye_col,0.42),1.6)
	if show_caps:
		keycap(hud,r.position.x+1,r.position.y+1,"P",true,13.0)
		var badge:String = WEAPON_BADGES[clampi(weapon_id,0,WEAPON_BADGES.size()-1)]
		keycap(hud,r.end.x-17,r.end.y-15,badge,true,17.0)

static func draw_skill_art(hud,r:Rect2,id:int):
	var pal:Array = PALETTES.get(id,PALETTES[1])
	square_fill(hud,r,pal[0],pal[1])
	var c := r.position+r.size*0.5
	var s := r.size.x/50.0
	var pri:Color = pal[2]
	var acc:Color = pal[3]
	hud.draw_circle(c,18.0*s,Color(pri.r,pri.g,pri.b,0.13))
	match id:
		TechniqueSpec.MOON:
			hud.draw_arc(c+Vector2(-3,3)*s,17.0*s,-PI*0.78,PI*0.24,22,Color(acc,0.55),6.2*s,true)
			hud.draw_arc(c+Vector2(-2,2)*s,15.5*s,-PI*0.75,PI*0.21,22,Color("091024"),4.2*s,true)
			hud.draw_arc(c+Vector2(-1,1)*s,17.2*s,-PI*0.76,PI*0.22,22,pri,2.4*s,true)
			hud.draw_arc(c+Vector2(-1,1)*s,17.6*s,-PI*0.55,PI*0.05,16,Color.WHITE,1.3*s,true)
			for off in [Vector2(11,-13),Vector2(-13,11),Vector2(14,4)]:
				hud.diamond(c.x+off.x*s,c.y+off.y*s,2.6*s,Color.WHITE)
		TechniqueSpec.BLINK:
			hud.draw_colored_polygon(PackedVector2Array([
				c+Vector2(-5,-14)*s,c+Vector2(4,-6)*s,c+Vector2(1,14)*s,c+Vector2(-9,8)*s
			]),Color(acc,0.24))
			for sign_x in [-1.0,1.0]:
				var a := c+Vector2(-16.0*sign_x,-15.0)*s
				var b := c+Vector2(16.0*sign_x,15.0)*s
				hud.draw_line(a,b,Color("120624"),5.2*s,true)
				hud.draw_line(a,b,pri if sign_x>0 else acc,2.6*s,true)
				hud.draw_line(a.lerp(b,0.2),a.lerp(b,0.8),Color.WHITE,1.2*s,true)
			hud.diamond(c.x,c.y,4.8*s,Color.WHITE)
		TechniqueSpec.STAR:
			hud.draw_rect(Rect2(c.x-7.5*s,r.position.y+3*s,15*s,34*s),Color(acc,0.24))
			hud.draw_rect(Rect2(c.x-3.8*s,r.position.y+3*s,7.6*s,34*s),pri)
			hud.draw_rect(Rect2(c.x-1.6*s,r.position.y+3*s,3.2*s,34*s),Color.WHITE)
			hud.draw_arc(c+Vector2(0,12*s),12.5*s,0,TAU,20,pri,1.6*s,true)
			for ang in [0.0,PI*0.5,PI,PI*1.5]:
				var dir := Vector2(cos(ang),sin(ang)*0.55)
				hud.draw_line(c+Vector2(0,12*s),c+Vector2(0,12*s)+dir*16.0*s,Color.WHITE,1.6*s,true)
		TechniqueSpec.AEGIS:
			var shield := PackedVector2Array([
				c+Vector2(0,-15)*s,c+Vector2(12,-7)*s,c+Vector2(10,8)*s,
				c+Vector2(0,16)*s,c+Vector2(-10,8)*s,c+Vector2(-12,-7)*s
			])
			hud.draw_colored_polygon(shield,Color(pri,0.28))
			var closed := shield.duplicate()
			closed.append(shield[0])
			hud.draw_polyline(closed,pri,2.2*s,true)
			hud.diamond(c.x,c.y,6.0*s,acc)
			hud.diamond(c.x,c.y,3.0*s,Color.WHITE)
			for i in 3:
				var a := -PI*0.5+TAU*float(i)/3.0
				var p := c+Vector2(cos(a),sin(a))*17.0*s
				hud.diamond(p.x,p.y,3.6*s,acc)
		TechniqueSpec.FLURRY:
			for i in 3:
				var a0 := TAU*float(i)/3.0
				hud.draw_arc(c,15.5*s,a0,a0+1.55,16,pri,3.2*s,true)
				hud.draw_arc(c,11.2*s,a0+0.35,a0+1.75,14,acc,2.0*s,true)
			hud.diamond(c.x,c.y,5.2*s,Color.WHITE)
		TechniqueSpec.UPPER:
			for k in 2:
				var yy := (8.0-float(k)*9.0)*s
				hud.draw_polyline(PackedVector2Array([
					c+Vector2(-13*s,yy+6*s),c+Vector2(0,yy-7*s),c+Vector2(13*s,yy+6*s)
				]),acc if k==1 else Color(pri,0.65),2.2*s,true)
			hud.draw_colored_polygon(PackedVector2Array([
				c+Vector2(0,-19)*s,c+Vector2(6,-2)*s,c+Vector2(0,16)*s,c+Vector2(-6,-2)*s
			]),pri)
			hud.draw_line(c+Vector2(0,-18)*s,c+Vector2(0,12)*s,Color.WHITE,1.8*s,true)
		TechniqueSpec.PIERCE:
			hud.draw_arc(c+Vector2(-2,2)*s,12.5*s,0,TAU,22,Color(pri,0.65),2.0*s,true)
			hud.draw_colored_polygon(PackedVector2Array([
				c+Vector2(18,-18)*s,c+Vector2(3,5)*s,c+Vector2(-16,16)*s,c+Vector2(-5,-3)*s
			]),pri)
			hud.draw_line(c+Vector2(-15,15)*s,c+Vector2(17,-17)*s,acc,2.4*s,true)
			hud.draw_line(c+Vector2(-6,6)*s,c+Vector2(17,-17)*s,Color.WHITE,1.3*s,true)
		TechniqueSpec.SLIP:
			hud.draw_arc(c,16.0*s,0.2,PI-0.2,14,acc,1.7*s,true)
			hud.draw_arc(c,16.0*s,PI+0.2,TAU-0.2,14,acc,1.7*s,true)
			hud.draw_arc(c,11.0*s,0,TAU,20,Color(pri,0.55),1.3*s,true)
			for i in 4:
				var a := PI*0.25*float(i)
				var len_r := (14.5 if i%2==0 else 8.5)*s
				var v := Vector2(cos(a),sin(a))*len_r
				hud.draw_line(c-v,c+v,Color.WHITE if i%2==0 else pri,1.8*s,true)
			hud.diamond(c.x,c.y,3.8*s,Color.WHITE)
		TechniqueSpec.RAIN:
			# 5 raining astral swords descending diagonally
			for k in range(-2,3):
				var ox := float(k)*6.8*s
				var oy := float(abs(k))*2.2*s
				var top_p := c+Vector2(ox-3*s,-16*s+oy)
				var tip_p := c+Vector2(ox+3*s,14*s+oy)
				hud.draw_line(top_p,tip_p,pri if k%2==0 else acc,2.3*s,true)
				hud.draw_line(top_p+Vector2(-3.2,4.5)*s,top_p+Vector2(4.2,2.5)*s,acc,1.5*s,true)
				hud.diamond(tip_p.x,tip_p.y,2.2*s,Color.WHITE)
		TechniqueSpec.METEOR:
			# Blazing eclipse meteor sphere + impact crater rays
			hud.draw_line(c+Vector2(-15,-17)*s,c+Vector2(3,3)*s,acc,5.5*s,true)
			hud.draw_circle(c+Vector2(4,4)*s,10.5*s,pri)
			hud.draw_circle(c+Vector2(5,5)*s,6.2*s,Color("1a0616"))
			hud.draw_arc(c+Vector2(4,4)*s,11.2*s,0,TAU,20,Color.WHITE,1.5*s,true)
			for sx in [-1.0,1.0]:
				hud.draw_line(c+Vector2(4,14)*s,c+Vector2(4+14*sx,18)*s,pri,1.8*s,true)
		TechniqueSpec.CHRONO:
			# Chrono astrolabe dome + clock hands
			hud.draw_circle(c,16.0*s,Color(pri,0.20))
			hud.draw_arc(c,16.5*s,0,TAU,24,pri,2.0*s,true)
			hud.draw_arc(c,11.5*s,-0.4,PI*1.3,18,acc,1.4*s,true)
			hud.draw_line(c,c+Vector2(0,-12)*s,Color.WHITE,2.0*s,true)
			hud.draw_line(c,c+Vector2(9,4)*s,acc,1.8*s,true)
			hud.diamond(c.x,c.y,3.2*s,Color.WHITE)
		TechniqueSpec.DRAGON:
			# Twin intertwining helical dragon waves
			for wave_s in [-1.0,1.0]:
				var pts := PackedVector2Array()
				for st in 9:
					var u := float(st)/8.0
					var px := lerpf(-16.0,16.0,u)*s
					var py:float = sin(u*PI*2.0)*8.5*float(wave_s)*s
					pts.append(c+Vector2(px,-px*0.35+py))
				hud.draw_polyline(pts,pri if wave_s>0 else acc,2.6*s,true)
			hud.diamond(c.x+14*s,c.y-6*s,4.2*s,Color.WHITE)
		TechniqueSpec.FROST_NOVA:
			# 6 Radiating Glacial Ice Crystal Spikes (Ảnh 3b)
			for i in 6:
				var a := -PI*0.5+TAU*float(i)/6.0
				var tip_f := c+Vector2(cos(a),sin(a))*18.0*s
				var side_f := Vector2(-sin(a),cos(a))*3.6*s
				hud.draw_colored_polygon(PackedVector2Array([c+side_f,tip_f,c-side_f]),pri if i%2==0 else acc)
			hud.diamond(c.x,c.y,4.8*s,Color.WHITE)
		TechniqueSpec.THUNDER_CAGE:
			# Hexagonal Thunder Prison Cage + Central Lightning Bolt (Ảnh 3)
			var hex := PackedVector2Array()
			for i in 7:
				var a := TAU*float(i%6)/6.0
				hex.append(c+Vector2(cos(a),sin(a))*16.5*s)
			hud.draw_polyline(hex,acc,2.0*s,true)
			hud.draw_polyline(PackedVector2Array([
				c+Vector2(3,-14)*s,c+Vector2(-5,-1)*s,c+Vector2(4,1)*s,c+Vector2(-4,15)*s
			]),Color.WHITE,2.4*s,true)
		TechniqueSpec.FIRE_TORNADO:
			# Spiraling Blazing Fire Tornado Column (Ảnh 3c)
			for r_i in 4:
				var yy := (11.0-float(r_i)*7.2)*s
				var rx := (7.0+float(r_i)*3.0)*s
				hud.draw_arc(c+Vector2(0,yy),rx,0.1,PI*1.65,16,pri if r_i%2==0 else acc,2.6*s,true)
			hud.draw_line(c+Vector2(0,14)*s,c+Vector2(0,-16)*s,Color.WHITE,1.8*s,true)
		TechniqueSpec.CONSTELLATION:
			# Connected Star-Constellation Wing Diagram (Ảnh 3 bottom-right)
			for sx in [-1.0,1.0]:
				var s_gn:float = float(sx)
				var w_pts := PackedVector2Array([
					c+Vector2(s_gn*3,4)*s,c+Vector2(s_gn*10,-4)*s,c+Vector2(s_gn*17,-13)*s,c+Vector2(s_gn*16,5)*s
				])
				hud.draw_polyline(w_pts,acc,1.7*s,true)
				for wp in w_pts:
					hud.diamond(wp.x,wp.y,2.8*s,pri)
			hud.diamond(c.x,c.y-2*s,4.2*s,Color.WHITE)
		TechniqueSpec.SKY_SOAR:
			# Spread Celestial Flight Wings + Ascending Star Arrow
			for sx in [-1.0,1.0]:
				var s_w:float = float(sx)
				for k in 3:
					var p0 := c+Vector2(s_w*3.0,4.0-float(k)*3.0)*s
					var p1 := c+Vector2(s_w*(17.0-float(k)*2.5),-11.0+float(k)*5.5)*s
					hud.draw_line(p0,p1,pri if k%2==0 else acc,2.3*s,true)
			hud.draw_line(c+Vector2(0,13)*s,c+Vector2(0,-15)*s,Color.WHITE,2.0*s,true)
			hud.diamond(c.x,c.y-15*s,3.8*s,Color.WHITE)
		TechniqueSpec.DIM_SLASH:
			# Acheron 5 Criss-Crossing Dimensional Glass-Shatter Rifts
			var lines_d := [
				[Vector2(-17,-14),Vector2(17,12)],[Vector2(-16,13),Vector2(16,-15)],
				[Vector2(-4,-18),Vector2(6,18)],[Vector2(-18,2),Vector2(18,-3)]
			]
			for seg in lines_d:
				hud.draw_line(c+seg[0]*s,c+seg[1]*s,pri,2.4*s,true)
				hud.draw_line(c+seg[0]*0.6*s,c+seg[1]*0.6*s,Color.WHITE,1.1*s,true)
			hud.diamond(c.x,c.y,4.6*s,acc)
		TechniqueSpec.SINGULARITY:
			# Black-Hole Event Horizon + Tilted Golden Accretion Ring
			hud.draw_arc(c,16.0*s,-0.3,PI+0.3,18,pri,2.8*s,true)
			hud.draw_circle(c,8.8*s,Color("05020d"))
			hud.draw_arc(c,9.4*s,0,TAU,22,acc,1.8*s,true)
			hud.draw_arc(c,16.0*s,PI-0.2,TAU+0.2,18,pri,2.8*s,true)
		TechniqueSpec.GATE_LANCES:
			# 3 Golden Ripple Halo Portals Firing Divine Lances
			for k in range(-1,2):
				var gx := float(k)*11.0*s
				var gy := (-10.0+absf(float(k))*3.0)*s
				hud.draw_arc(c+Vector2(gx,gy),4.6*s,0,TAU,14,pri,1.6*s,true)
				hud.draw_line(c+Vector2(gx,gy+2*s),c+Vector2(gx*0.65,15*s),Color.WHITE,2.1*s,true)
				hud.diamond(c.x+gx*0.65,c.y+15*s,2.4*s,pri)
		TechniqueSpec.WATER_VORTEX:
			# Glassy Aqua Sphere + Swirling Hydro Vortex Rings (Ảnh 3 bottom-left)
			hud.draw_circle(c,10.5*s,Color(pri,0.28))
			hud.draw_arc(c,10.8*s,0,TAU,22,acc,1.8*s,true)
			hud.draw_arc(c,17.2*s,-0.2,PI*1.15,20,pri,2.8*s,true)
			hud.draw_arc(c,15.4*s,PI*0.95,TAU+0.1,18,Color.WHITE,1.7*s,true)
			hud.diamond(c.x,c.y-3*s,3.4*s,Color.WHITE)
		TechniqueSpec.SOLAR_NOVA:
			# 8-Point Nuclear Solar Flare Star Explosion (Ảnh 3 bottom-3rd)
			for i in 8:
				var a := TAU*float(i)/8.0
				var rad_n := (19.0 if i%2==0 else 13.0)*s
				var side_n := Vector2(-sin(a),cos(a))*3.4*s
				hud.draw_colored_polygon(PackedVector2Array([c+side_n,c+Vector2(cos(a),sin(a))*rad_n,c-side_n]),pri if i%2==0 else acc)
			hud.draw_circle(c,5.8*s,Color.WHITE)
		TechniqueSpec.HEAVEN_SMITE:
			# Towering Divine Judgment Beam + Orbital Lightning Bolts (Ảnh 3 top-2nd)
			hud.draw_rect(Rect2(c.x-6.0*s,r.position.y+2*s,12.0*s,40*s),Color(pri,0.32))
			hud.draw_rect(Rect2(c.x-2.8*s,r.position.y+2*s,5.6*s,40*s),Color.WHITE)
			for sx in [-1.0,1.0]:
				hud.draw_polyline(PackedVector2Array([
					c+Vector2(sx*12,-16)*s,c+Vector2(sx*7,-4)*s,c+Vector2(sx*14,4)*s,c+Vector2(sx*5,16)*s
				]),acc,1.9*s,true)
			hud.draw_arc(c+Vector2(0,13*s),13.0*s,0,TAU,18,pri,1.7*s,true)
		TechniqueSpec.PHANTOM_BLOSSOM:
			# 5-Slash Sakura-Cyan Starburst Web + Blossom Core
			for i in 5:
				var a := -PI*0.5+TAU*float(i)/5.0
				var v := Vector2(cos(a),sin(a))*17.5*s
				hud.draw_line(c-v*0.55,c+v,pri if i%2==0 else acc,2.3*s,true)
				hud.draw_line(c,c+v*0.75,Color.WHITE,1.1*s,true)
			hud.diamond(c.x,c.y,5.0*s,Color.WHITE)
		TechniqueSpec.EARTH_QUAKE:
			# Rising Jagged Tectonic Stone Spires + Magma Ground Crack (Thổ)
			for k in range(-1,2):
				var ox := float(k)*10.5*s
				var hh := (18.0 if k==0 else 13.0)*s
				hud.draw_colored_polygon(PackedVector2Array([
					c+Vector2(ox-5.0*s,15*s),c+Vector2(ox,15*s-hh*1.55),c+Vector2(ox+5.0*s,15*s)
				]),pri if k==0 else acc)
			hud.draw_line(c+Vector2(-17,15)*s,c+Vector2(17,15)*s,Color.WHITE,2.0*s,true)
		TechniqueSpec.WIND_TEMPEST:
			# Swirling Emerald Cyclone + Curved Wind Blades (Phong)
			for r_i in 3:
				var yy := (10.0-float(r_i)*9.5)*s
				var rx := (7.0+float(r_i)*4.5)*s
				hud.draw_arc(c+Vector2(0,yy),rx,-0.2,PI*1.45,16,pri if r_i%2==0 else acc,2.4*s,true)
			hud.draw_arc(c,17.0*s,-PI*0.8,0.1,16,Color.WHITE,1.7*s,true)
		TechniqueSpec.NATURE_BLOOM:
			# Luminous 5-Petal Spirit Sakura Blossom + Jade Leaf Ring (Mộc)
			hud.draw_arc(c,16.5*s,0,TAU,20,acc,1.7*s,true)
			for i in 5:
				var a := -PI*0.5+TAU*float(i)/5.0
				hud.draw_circle(c+Vector2(cos(a),sin(a))*7.5*s,5.4*s,pri)
			hud.diamond(c.x,c.y,4.0*s,Color.WHITE)
		TechniqueSpec.DUAL_ECLIPSE:
			# Yin-Yang Dual Frost-Cyan & Solar-Fire Colliding Arcs (Băng+Hỏa)
			hud.draw_arc(c,15.5*s,-PI*0.5,PI*0.5,18,acc,3.4*s,true)
			hud.draw_arc(c,15.5*s,PI*0.5,PI*1.5,18,pri,3.4*s,true)
			hud.draw_circle(c+Vector2(0,-6)*s,4.2*s,pri)
			hud.draw_circle(c+Vector2(0,6)*s,4.2*s,acc)
			hud.diamond(c.x,c.y,3.5*s,Color.WHITE)
		TechniqueSpec.GATLING_RUSH:
			for i in 5:
				var a := -PI*0.75+TAU*float(i)/5.0
				var p := c+Vector2(cos(a),sin(a))*11.0*s
				hud.draw_arc(p,6.5*s,0,TAU,14,pri if i%2==0 else acc,2.0*s,true)
			hud.diamond(c.x,c.y,5.2*s,Color.WHITE)
		TechniqueSpec.HAKI_CONQUEROR:
			hud.draw_circle(c,11.5*s,Color("0e0208"))
			hud.draw_arc(c,14.5*s,0,TAU,20,pri,2.8*s,true)
			for i in 6:
				var a := TAU*float(i)/6.0
				var p1 := c+Vector2(cos(a),sin(a))*10.0*s
				var p2 := c+Vector2(cos(a+0.25),sin(a+0.25))*18.5*s
				hud.draw_line(p1,p2,pri if i%2==0 else acc,2.0*s,true)
			hud.diamond(c.x,c.y,4.4*s,pri)
		TechniqueSpec.STRING_TEMPEST:
			for k in range(-2,3):
				var off := float(k)*6.5*s
				hud.draw_line(c+Vector2(-17*s,off-8*s),c+Vector2(17*s,off+8*s),pri if k%2==0 else acc,1.7*s,true)
				hud.draw_line(c+Vector2(-17*s,off+8*s),c+Vector2(17*s,off-8*s),acc if k%2==0 else pri,1.4*s,true)
			hud.diamond(c.x,c.y,4.0*s,Color.WHITE)
		TechniqueSpec.KING_SLAM:
			hud.draw_line(c+Vector2(-12,-16)*s,c+Vector2(3,10)*s,pri,4.5*s,true)
			hud.draw_line(c+Vector2(-12,-16)*s,c+Vector2(3,10)*s,Color.WHITE,1.8*s,true)
			hud.draw_arc(c+Vector2(2,12)*s,13.5*s,PI,TAU,18,acc,2.4*s,true)
			hud.diamond(c.x+2*s,c.y+10*s,5.5*s,acc)

static func draw_ult_art(hud,r:Rect2,ready:bool):
	var gold_c:Color = hud.GOLD
	var cyan_c:Color = hud.CYAN
	var s := r.size.x/56.0
	square_fill(hud,r,Color("1c2650") if ready else Color("0d152b"),Color("080c1c"))
	var c := r.position+r.size*0.5
	hud.draw_circle(c,16.5*s,Color("050813"))
	hud.draw_arc(c,17.2*s,0,TAU,26,gold_c if ready else Color("8b7654"),2.1*s,true)
	hud.draw_arc(c,21.5*s,-0.5,2.4,18,cyan_c if ready else Color("4a6e7d"),1.4*s,true)
	hud.draw_line(r.position+Vector2(7,49)*s,r.end-Vector2(7,49)*s,Color("190a30"),5.0*s,true)
	hud.draw_line(r.position+Vector2(7,49)*s,r.end-Vector2(7,49)*s,cyan_c if ready else Color("6ea6bd"),2.4*s,true)
	hud.draw_line(r.position+Vector2(12,44)*s,r.end-Vector2(12,44)*s,Color.WHITE,1.2*s,true)
	hud.diamond(c.x,c.y,4.4*s,Color.WHITE if ready else gold_c)

func draw_dock(hud,d):
	var gold_c:Color = hud.GOLD
	var cyan_c:Color = hud.CYAN
	var white_c:Color = hud.WHITE
	if hud.host and hud.host.live_wide_default:
		# Wave-13 Black Myth: Wukong Minimalist Bottom-Right Spell Cluster (zero bulky box!)
		if d.guard and d.state!="shift" and d.action not in d.WeaponSpec.ARTS and d.action!="totality":
			hud.label(640,636,hud.art_hint(d),12,Color(gold_c,0.92),true)
		# Soft tapered dark ink gradient only behind bottom-right spell icons
		for gi in 12:
			var t_g := float(gi) / 11.0
			hud.draw_rect(Rect2(920.0 + t_g * 360.0,640.0,32.0,80.0),Color(0.012,0.018,0.04,0.42 * smoothstep(0.0,0.4,t_g)))
		# 4 Compact Square Skill Tiles [1] [2] [3] [4] — clean icons, NO text clutter below!
		for i in 4:
			var r_base := Rect2(WUKONG_SLOT_X[i],WUKONG_SLOT_Y,WUKONG_SLOT_SZ,WUKONG_SLOT_SZ)
			var pop_w:float = ready_pop[i]
			var hw_s:float = hud.ui_hover("sk_slot_" + str(i),r_base)
			var r := r_base.grow(sin(pop_w * PI) * 3.0 + hw_s * 1.4)
			var id:int = d.tech.slots[i]
			var cd_ticks:int = d.tech.cd[i]
			var casting:bool = d.tech.active_slot==i
			var ready:bool = cd_ticks<=0 and d.state!="shift"
			draw_skill_art(hud,r,id)
			if cd_ticks>0:
				draw_cd_pie(hud,r,d.tech.cooldown_ratio(i))
				var secs:float = float(cd_ticks)/60.0
				var txt := "%.1f"%secs if secs<10.0 else "%d"%int(ceil(secs))
				hud.label(r.position.x + r.size.x * 0.5,r.position.y + r.size.y * 0.5 + 5.0,txt,12,white_c,true)
			if pop_w > 0.02:
				hud.draw_rect(r.grow(pop_w * 4.5),Color(cyan_c,0.72 * pop_w),false,1.8)
			var bd_col:Color = white_c if casting else (cyan_c if ((open and slot_cursor==i) or hw_s > 0.25) else (Color(gold_c,0.82) if ready else Color("3c455c")))
			hud.draw_rect(r,bd_col,false,1.8 if casting else 1.2)
			if ready and not casting:
				hud.draw_line(Vector2(r.position.x + 5.0,r.position.y - 2.0),Vector2(r.end.x - 5.0,r.position.y - 2.0),Color(cyan_c,0.58 + 0.32 * hw_s),1.5)
			var k_lbl := str(i+1) if not hud.pad_hints else ("D↓" if i==0 else str(i+1))
			keycap(hud,r.position.x + 1.0,r.position.y + 1.0,k_lbl,ready,12.0)
		# Borrowed Seal [E] Tile
		var has_seal_w:bool = not d.echoes.is_empty()
		var e_key_w:String = hud.echo_key(d)
		square_fill(hud,WUKONG_ECHO_RECT,Color("103044") if has_seal_w else Color("0a0f1c"),Color("050912"))
		var ec_w := WUKONG_ECHO_RECT.position + WUKONG_ECHO_RECT.size * 0.5
		if has_seal_w:
			var kind_w:String = hud.seal_type(d,d.next_echo())
			hud.draw_circle(ec_w,11.5,Color(cyan_c,0.18))
			hud.seal_glyph(ec_w,kind_w,8.8,cyan_c if e_key_w!="" else gold_c)
		else:
			hud.draw_arc(ec_w,8.2,0,TAU,16,Color("3c4862"),1.1,true)
			hud.diamond(ec_w.x,ec_w.y,3.2,Color("3c4862"))
		hud.draw_rect(WUKONG_ECHO_RECT,cyan_c if e_key_w!="" else (gold_c if has_seal_w else Color("3c455c")),false,1.3)
		keycap(hud,WUKONG_ECHO_RECT.position.x + 1.0,WUKONG_ECHO_RECT.position.y + 1.0,hud.button("echo"),e_key_w!="",12.0)
		for p_idx in d.echo_cap():
			var px_w:float = WUKONG_ECHO_RECT.position.x + 9.0 + float(p_idx) * 10.0
			hud.diamond(px_w,696.0,2.5,cyan_c if p_idx < d.echoes.size() else Color("3d4860"))
		# Ultimate [Q] Eclipse Emblem
		var ult_rdy_w:bool = d.energy>=100 and d.state!="shift"
		var uc_w := WUKONG_ULT_RECT.position + WUKONG_ULT_RECT.size * 0.5
		hud.draw_circle(uc_w,22.5,Color(0.03,0.04,0.09,0.88))
		draw_ult_art(hud,WUKONG_ULT_RECT.grow(-3.0),ult_rdy_w)
		if d.energy < 100:
			draw_cd_pie(hud,WUKONG_ULT_RECT.grow(-3.0),1.0 - float(d.energy) / 100.0)
			hud.label(uc_w.x,uc_w.y + 4.0,str(d.energy) + "%",11,gold_c,true)
		hud.draw_arc(uc_w,23.5,0.0,TAU,28,Color(gold_c,0.92 if ult_rdy_w else 0.38),2.0 if ult_rdy_w else 1.2,true)
		if ult_rdy_w:
			var u_pls_w := 0.55 + 0.45 * sin(hud.host.time * 7.5)
			hud.draw_arc(uc_w,26.0,0.0,TAU,28,Color(gold_c,0.62 * u_pls_w),1.4,true)
			for ca in [0.0,PI * 0.5,PI,PI * 1.5]:
				hud.diamond(uc_w.x + cos(ca) * 24.0,uc_w.y + sin(ca) * 24.0,3.0,cyan_c)
		keycap(hud,WUKONG_ULT_RECT.position.x,WUKONG_ULT_RECT.position.y,hud.button("totality"),ult_rdy_w,12.0)
		# Minimal [N] 32-Skill Picker Grid Button
		var hw_n:float = hud.ui_hover("pick_n_w",PICK_BTN_WUKONG)
		hud.draw_rect(PICK_BTN_WUKONG,Color(0.05,0.08,0.16,0.72 + 0.22 * hw_n))
		hud.draw_rect(PICK_BTN_WUKONG,cyan_c if (open or hw_n > 0.25) else Color(gold_c,0.52),false,1.1)
		for gx in 2:
			for gy in 2:
				hud.draw_rect(Rect2(PICK_BTN_WUKONG.position.x + 6.0 + gx * 8.0,PICK_BTN_WUKONG.position.y + 6.0 + gy * 8.0,6.0,6.0),cyan_c if open else gold_c,false,1.1)
		return
	if d.guard and d.state!="shift" and d.action not in d.WeaponSpec.ARTS and d.action!="totality":
		hud.glass_plate(Rect2(422,606,436,28),gold_c,6.0,0.74)
		hud.label(640,625,hud.art_hint(d),13,gold_c,true)

	hud.glass_plate(DOCK,gold_c if d.energy>=100 else Color("8a7655"),8.0,0.80)
	hud.draw_line(Vector2(DOCK.position.x+8,DOCK.position.y+1),Vector2(DOCK.end.x-8,DOCK.position.y+1),Color(gold_c,0.55),1.2)
	draw_portrait(hud,PORTRAIT,d.hero_id,d.weapon)
	hud.label(PORTRAIT.position.x+21,702,HeroSpec.NAMES[clampi(d.hero_id,0,HeroSpec.COUNT-1)],9,gold_c,true)

	# 4 Compact Crisp Square Skill Tiles [1] [2] [3] [4] with Cooldown-Ready Pop Bounce & Hover!
	for i in 4:
		var r_base := Rect2(SLOT_X[i],SLOT_Y,SLOT_SIZE,SLOT_SIZE)
		var pop_w:float = ready_pop[i]
		var hw_s:float = hud.ui_hover("sk_slot_" + str(i),r_base)
		var r := r_base.grow(sin(pop_w * PI) * 3.5 + hw_s * 1.4)
		var id:int = d.tech.slots[i]
		var cd_ticks:int = d.tech.cd[i]
		var casting:bool = d.tech.active_slot==i
		var ready:bool = cd_ticks<=0 and d.state!="shift"
		draw_skill_art(hud,r,id)
		if cd_ticks>0:
			draw_cd_pie(hud,r,d.tech.cooldown_ratio(i))
			var secs:float = float(cd_ticks)/60.0
			var txt := "%.1f"%secs if secs<10.0 else "%d"%int(ceil(secs))
			hud.label(r.position.x+20,r.position.y+26,txt,13,white_c,true)
		if pop_w > 0.02:
			hud.draw_rect(r.grow(pop_w * 5.0),Color(cyan_c,0.75 * pop_w),false,2.0)
		if ready and not casting:
			var ready_pls := 0.35 + 0.25 * sin(hud.host.time * 4.2 + float(i) * 0.9)
			hud.draw_line(Vector2(r.position.x + 6.0,r.position.y + 1.0),Vector2(r.end.x - 6.0,r.position.y + 1.0),Color(cyan_c,ready_pls + 0.35 * hw_s),1.8)
		var border_col:Color = white_c if casting else (cyan_c if ((open and slot_cursor==i) or hw_s > 0.25) else (gold_c if ready else Color("4a556e")))
		square_border(hud,r,border_col,Color(cyan_c,0.52 if ready else 0.15),2.0 if (casting or (open and slot_cursor==i)) else 1.6)
		if casting:
			hud.draw_rect(r.grow(2.0),Color(cyan_c,0.55),false,1.4)
		var k_lbl := str(i+1) if not hud.pad_hints else ("D↓" if i==0 else str(i+1))
		keycap(hud,r.position.x+1,r.position.y+1,k_lbl,ready,13.0)
		var d_lbl:String = DOCK_LABELS[id]
		hud.label(r.position.x+20,702,d_lbl,8 if d_lbl.length()>=9 else 9,cyan_c if ready else Color("98a4bc"),true)

	# Compact Borrowed Seal [E] Square Tile
	var has_seal:bool = not d.echoes.is_empty()
	var e_key:String = hud.echo_key(d)
	square_fill(hud,ECHO_RECT,Color("113447") if has_seal else Color("0d1324"),Color("060c18"))
	var ec := ECHO_RECT.position+ECHO_RECT.size*0.5
	if has_seal:
		var kind:String = hud.seal_type(d,d.next_echo())
		hud.draw_circle(ec,12.5,Color(cyan_c,0.16))
		hud.seal_glyph(ec,kind,9.2,cyan_c if e_key!="" else gold_c)
	else:
		hud.draw_arc(ec,8.8,0,TAU,16,Color("3c4862"),1.2,true)
		hud.diamond(ec.x,ec.y,3.6,Color("3c4862"))
	square_border(hud,ECHO_RECT,cyan_c if e_key!="" else (gold_c if has_seal else Color("434e66")),Color(cyan_c,0.22),1.5)
	keycap(hud,ECHO_RECT.position.x+1,ECHO_RECT.position.y+1,hud.button("echo"),e_key!="",13.0)
	for p_idx in d.echo_cap():
		var px:float = ECHO_RECT.position.x+9.0+float(p_idx)*10.0
		hud.diamond(px,698,2.6,cyan_c if p_idx<d.echoes.size() else Color("46526b"))

	# Refined Ultimate [Q] Square Tile
	var ult_ready:bool = d.energy>=100 and d.state!="shift"
	draw_ult_art(hud,ULT_RECT,ult_ready)
	if d.energy<100:
		draw_cd_pie(hud,ULT_RECT,1.0-float(d.energy)/100.0)
		hud.label(ULT_RECT.position.x+23,ULT_RECT.position.y+28,str(d.energy)+"%",12,gold_c,true)
	square_border(hud,ULT_RECT,gold_c if ult_ready else Color("6a5d4b"),Color(cyan_c if ult_ready else gold_c,0.45),2.2 if ult_ready else 1.5)
	if ult_ready:
		var u_pls := 0.55 + 0.45 * sin(hud.host.time * 7.5)
		hud.draw_rect(ULT_RECT.grow(2.2),Color(gold_c,0.72 * u_pls),false,1.8)
		for corner in [ULT_RECT.position,Vector2(ULT_RECT.end.x,ULT_RECT.position.y),ULT_RECT.end,Vector2(ULT_RECT.position.x,ULT_RECT.end.y)]:
			hud.diamond(corner.x,corner.y,3.2,cyan_c)
	keycap(hud,ULT_RECT.position.x+1,ULT_RECT.position.y+1,hud.button("totality"),ult_ready,13.0)
	hud.label(ULT_RECT.position.x+23,702,"Tận Nhật",9,gold_c if ult_ready else Color("b8b0a2"),true)

	# Compact 24-Skill Picker Button [N]
	square_fill(hud,PICK_BTN,Color("1c354c") if open else Color("111b31"),Color("080e1d"))
	square_border(hud,PICK_BTN,cyan_c if open else gold_c,Color(gold_c,0.28),1.5)
	keycap(hud,PICK_BTN.position.x+2,PICK_BTN.position.y+2,"N",true,13.0)
	for gx in 2:
		for gy in 2:
			hud.draw_rect(Rect2(PICK_BTN.position.x+64+gx*10,PICK_BTN.position.y+6+gy*10,7,7),cyan_c if open else gold_c,false,1.2)
	hud.label(PICK_BTN.position.x+34,PICK_BTN.position.y+31,"KHO CHIÊU",9,cyan_c if open else gold_c,true)
	hud.label(PICK_BTN.position.x+47,702,"32 Chiêu",9,Color("aeb9cf"),true)

func draw_picker(hud,profile):
	if not open: return
	var gold_c:Color = hud.GOLD
	var cyan_c:Color = hud.CYAN
	var white_c:Color = hud.WHITE
	hud.glass_plate(PICKER_PANEL,cyan_c,10.0,0.95)
	var h_id:int = clampi(profile.hero_id,0,HeroSpec.COUNT-1)
	var w_id:int = profile.weapon_choice if profile.weapon_choice>=0 else int(profile.kits[profile.selected][0])
	var s_idx:int = hud.host.effective_scale_idx() if hud.host else clampi(profile.arena_scale_idx,0,2)
	var fly_tag := " ✦BAY" if HeroSpec.can_fly(h_id) else ""
	hud.glass_plate(Rect2(60,224,380,26),gold_c,6.0,0.78)
	hud.label(250,242,"[P] Nhân vật (%d/8): %s%s"%[h_id+1,HeroSpec.NAMES[h_id],fly_tag],12,gold_c,true)
	hud.glass_plate(Rect2(450,224,380,26),cyan_c,6.0,0.78)
	hud.label(640,242,"[O] Vũ khí (%d/7): %s"%[w_id+1,WeaponSpec.NAMES[w_id]],12,cyan_c,true)
	hud.glass_plate(Rect2(840,224,380,26),gold_c,6.0,0.78)
	hud.label(1030,242,"[F7] "+SCALE_LABELS[s_idx],12,gold_c,true)

	var cur_slot_skill:int = profile.deck[slot_cursor]
	hud.label(62,268,"KHO 32 TUYỆT KỸ SHONEN & NGUYÊN TỐ   •   Đang gán Ô [%d] (%s)"%[slot_cursor+1,TechniqueSpec.NAMES[cur_slot_skill]],12,gold_c)
	hud.label(884,268,"Q: "+HeroSpec.ULT_TITLES[h_id],11,cyan_c,true)
	hud.label(1168,268,"N / Esc  Đóng",11,cyan_c,true)

	# Ultra-Clean 4 Rows x 8 Columns Grid (ALL 32 Shonen + Full-Elemental Skills at a glance!)
	for idx in TechniqueSpec.COUNT:
		var id := idx+1
		var col_i := idx%8
		var row_i := idx/8
		var r := Rect2(60+col_i*145,278+row_i*54,34,34)
		draw_skill_art(hud,r,id)
		var equipped_in:int = profile.deck.find(id)
		var selected:bool = skill_cursor==id
		square_border(hud,r,cyan_c if selected else (gold_c if equipped_in>=0 else Color("4a5670")),
			Color(white_c,0.5 if selected else 0.15),2.0 if selected else 1.3)
		if selected:
			hud.draw_rect(r.grow(1.8),Color(cyan_c,0.5),false,1.2)
		if equipped_in>=0:
			keycap(hud,r.position.x+1,r.position.y+1,str(equipped_in+1),true,12.0)
		var cd_s:float = float(TechniqueSpec.SPECS[id][2])/60.0
		var sn:String = SHORT_NAMES[id]
		hud.label(r.end.x+5,r.position.y+13,sn,10,cyan_c if selected else white_c)
		hud.label(r.end.x+5,r.position.y+27,"%.1fs·%s"%[cd_s,PICKER_TAGS[id]],8,gold_c)
		# Wave-8B: Crisp role pill above card bottom edge for quick deck planning
		var role_s:String = TechniqueSpec.ROLES[id]
		var role_r := Rect2(r.end.x+5,r.end.y+1,62,12)
		hud.draw_rect(role_r,Color(0.06,0.12,0.24,0.88))
		hud.draw_rect(role_r,Color(cyan_c if selected else gold_c,0.52),false,0.8)
		hud.label(role_r.position.x+31,role_r.position.y+9.5,role_s,7,cyan_c if selected else gold_c,true)

	hud.draw_line(Vector2(60,502),Vector2(1220,502),Color(gold_c,0.34),1.0)
	var spec:Array = TechniqueSpec.SPECS[skill_cursor]
	var head := "%s  [%s]   •   %s   •   Hồi %.1f s   |   %s"%[
		TechniqueSpec.NAMES[skill_cursor],TechniqueSpec.ROLES[skill_cursor],TechniqueSpec.TAGS[skill_cursor],float(spec[2])/60.0,
		HeroSpec.PASSIVES[h_id]]
	hud.label(62,524,head,12,cyan_c)
	var desc:Array = TechniqueSpec.DESC[skill_cursor]
	hud.label(62,546,desc[0]+" "+desc[1],12,white_c)
	# 4 1-Click Quick-Deck Preset Buttons!
	hud.label(62,576,"BỘ CHIÊU NHANH:",11,gold_c)
	for p_i in PRESETS.size():
		var pr := Rect2(180+p_i*260,562,250,24)
		var active_p:bool = profile.deck==PRESETS[p_i][1]
		hud.draw_rect(pr,Color("24122ef0") if active_p else Color("0d162be0"))
		hud.draw_rect(pr,cyan_c if active_p else Color(gold_c,0.55),false,1.6 if active_p else 1.0)
		hud.label(pr.position.x+125,pr.position.y+16,String(PRESETS[p_i][0]),10,cyan_c if active_p else white_c,true)
	hud.label(62,608,"Nhấn 1–4 chọn ô · Mũi tên / Chuột chọn chiêu · Click bộ chiêu nhanh để trang bị ngay cả 4 chiêu!",11,Color("9aa8c4"))

func toggle(profile):
	open = not open
	if open:
		skill_cursor = profile.deck[slot_cursor]

func assign(arena,slot_idx:int,skill_id:int):
	slot_cursor = clampi(slot_idx,0,3)
	skill_cursor = clampi(skill_id,1,TechniqueSpec.COUNT)
	arena.profile.deck[slot_cursor] = skill_cursor
	arena.duel.tech.swap_slot(slot_cursor,skill_cursor)
	arena.profile.deck = arena.duel.tech.slots.duplicate()
	arena.save_error = not arena.profile.store()
	arena.sound.ui.stream = arena.sound.bank.ui
	if arena.sound.enabled: arena.sound.ui.play()

func handle_input(arena,event) -> bool:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var pt:Vector2 = event.position
		var is_wukong_dock:bool = arena.live_wide_default
		if (PICK_BTN_WUKONG.has_point(pt) if is_wukong_dock else PICK_BTN.has_point(pt)):
			toggle(arena.profile)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if (open or arena.mode!="play") else Input.MOUSE_MODE_CAPTURED
			arena.hud.queue_redraw()
			return true
		if not is_wukong_dock and WEAPON_CAP.has_point(pt):
			arena.cycle_weapon(1)
			return true
		if not is_wukong_dock and PORTRAIT.has_point(pt):
			arena.cycle_hero(1)
			return true
		if open:
			if Rect2(60,224,380,26).has_point(pt):
				arena.cycle_hero(1)
				return true
			if Rect2(450,224,380,26).has_point(pt):
				arena.cycle_weapon(1)
				return true
			if Rect2(840,224,380,26).has_point(pt):
				arena.cycle_arena_scale()
				return true
			for p_i in PRESETS.size():
				var pr := Rect2(180+p_i*260,562,250,24)
				if pr.has_point(pt):
					var p_deck:Array = PRESETS[p_i][1].duplicate()
					arena.profile.deck = p_deck
					arena.duel.tech.equip(p_deck)
					arena.save_error = not arena.profile.store()
					skill_cursor = p_deck[slot_cursor]
					arena.sound.ui.stream = arena.sound.bank.ui
					if arena.sound.enabled: arena.sound.ui.play()
					arena.hud.queue_redraw()
					return true
			for i in 4:
				var sr := Rect2(WUKONG_SLOT_X[i],WUKONG_SLOT_Y,WUKONG_SLOT_SZ,WUKONG_SLOT_SZ) if is_wukong_dock else Rect2(SLOT_X[i],SLOT_Y,SLOT_SIZE,SLOT_SIZE)
				if sr.has_point(pt):
					slot_cursor = i
					skill_cursor = arena.profile.deck[i]
					arena.hud.queue_redraw()
					return true
			for idx in TechniqueSpec.COUNT:
				var col_i := idx%8
				var row_i := idx/8
				var ir := Rect2(60+col_i*145,278+row_i*54,142,44)
				if ir.has_point(pt):
					assign(arena,slot_cursor,idx+1)
					arena.hud.queue_redraw()
					return true
			var active_dock := Rect2(936,642,324,62) if is_wukong_dock else DOCK
			if not PICKER_PANEL.has_point(pt) and not active_dock.has_point(pt):
				open = false
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if arena.mode=="play" else Input.MOUSE_MODE_VISIBLE
				arena.hud.queue_redraw()
				return true
			return true
	if not open: return false
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_N,KEY_ESCAPE:
				open = false
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if arena.mode=="play" else Input.MOUSE_MODE_VISIBLE
			KEY_P: arena.cycle_hero(1)
			KEY_O: arena.cycle_weapon(1)
			KEY_F7: arena.cycle_arena_scale()
			KEY_1,KEY_2,KEY_3,KEY_4:
				slot_cursor = event.keycode-KEY_1
				skill_cursor = arena.profile.deck[slot_cursor]
			KEY_LEFT:
				skill_cursor = posmod(skill_cursor-2,TechniqueSpec.COUNT)+1
			KEY_RIGHT:
				skill_cursor = posmod(skill_cursor,TechniqueSpec.COUNT)+1
			KEY_UP,KEY_DOWN:
				var next_s := skill_cursor+(-8 if event.keycode==KEY_UP else 8)
				if next_s>=1 and next_s<=TechniqueSpec.COUNT: skill_cursor = next_s
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:
				assign(arena,slot_cursor,skill_cursor)
		arena.hud.queue_redraw()
		return true
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_B,JOY_BUTTON_START,JOY_BUTTON_BACK:
				open = false
			JOY_BUTTON_Y: arena.cycle_hero(1)
			JOY_BUTTON_X: arena.cycle_weapon(1)
			JOY_BUTTON_LEFT_SHOULDER:
				slot_cursor = posmod(slot_cursor-1,4)
				skill_cursor = arena.profile.deck[slot_cursor]
			JOY_BUTTON_RIGHT_SHOULDER:
				slot_cursor = posmod(slot_cursor+1,4)
				skill_cursor = arena.profile.deck[slot_cursor]
			JOY_BUTTON_DPAD_LEFT:
				skill_cursor = posmod(skill_cursor-2,TechniqueSpec.COUNT)+1
			JOY_BUTTON_DPAD_RIGHT:
				skill_cursor = posmod(skill_cursor,TechniqueSpec.COUNT)+1
			JOY_BUTTON_A:
				assign(arena,slot_cursor,skill_cursor)
		arena.hud.queue_redraw()
		return true
	return false
