extends RefCounted

const TechniqueSpec = preload("res://game/core/technique_spec.gd")

const SLOT_SIZE := 46.0
const WUKONG_SLOT_X := [872.0,926.0,980.0,1034.0]
const WUKONG_SLOT_Y := 640.0
const WUKONG_SLOT_SZ := 46.0
const WUKONG_ECHO_RECT := Rect2(1092,640,46,46)
const WUKONG_ULT_RECT := Rect2(1146,634,58,58)
const PICK_BTN_WUKONG := Rect2(1208,640,44,46)
const PICKER_PANEL := Rect2(64,28,1152,676)
const PRESETS := [
	["Mạnh tay",[29,30,31,32]],
	["Đất, gió, cây, lửa",[25,26,27,28]],
	["Nước và sét",[21,22,23,24]],
	["Trên không",[17,18,19,20]]
]
const SCALE_LABELS := ["Sân nhỏ","Sân vừa","Sân rộng"]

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

static func ray_on_square(c:Vector2,half:float,ang:float) -> Vector2:
	var dx := cos(ang)
	var dy := sin(ang)
	var scale_s := half/maxf(0.0001,maxf(absf(dx),absf(dy)))
	return c+Vector2(dx,dy)*scale_s

static func draw_cd_pie(hud,r:Rect2,ratio:float):
	var rem := clampf(ratio,0.0,1.0)
	if rem<=0.001: return
	hud.draw_rect(r,Color(0.05,0.03,0.07,0.40))
	var c := r.position+r.size*0.5
	var half := r.size.x*0.5
	var start_a := -PI*0.5+TAU*(1.0-rem)
	var end_a := PI*1.5
	var steps := maxi(4,int(ceil(rem*24.0)))
	var poly := PackedVector2Array([c])
	for i in range(steps+1):
		var a := lerpf(start_a,end_a,float(i)/float(steps))
		poly.append(ray_on_square(c,half,a))
	hud.draw_colored_polygon(poly,Color(0.05,0.03,0.07,0.70))

static func draw_skill_art(hud,r:Rect2,id:int):
	var pal:Array = PALETTES.get(id,PALETTES[1])
	# Nền mực chung cho mọi chiêu, chỉ hình vẽ mang màu, nên bốn ô đứng cạnh nhau không chói.
	var ground := Color("1a1421").lerp(pal[0],0.35)
	square_fill(hud,r,ground,ground.darkened(0.25))
	var c := r.position+r.size*0.5
	var s := r.size.x/50.0
	var pri:Color = (pal[2] as Color).lerp(Color("efe9e1"),0.25)
	var acc:Color = (pal[3] as Color).lerp(Color("efe9e1"),0.25)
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

static func draw_ult_art(hud,r:Rect2,charge:float):
	var c := r.get_center()
	var rad := r.size.x*0.5
	hud.draw_circle(c,rad,Color("171120"),true,-1.0,true)
	# Nhật thực tan dần theo năng lượng, đầy là mặt trời tròn.
	hud.draw_circle(c,rad*0.66,Color("ffb43a") if charge>=1.0 else Color("a67a3a"),true,-1.0,true)
	if charge<1.0: hud.draw_circle(c+Vector2(1.0,-0.55)*rad*1.2*charge,rad*0.68,Color("171120"),true,-1.0,true)
	hud.draw_arc(c,rad-1.5,-PI*0.5,-PI*0.5+TAU*clampf(charge,0.0,1.0),48,Color("ffb43a"),3.0,true)

func slot_rect(i:int) -> Rect2:
	return Rect2(WUKONG_SLOT_X[i],WUKONG_SLOT_Y,WUKONG_SLOT_SZ,WUKONG_SLOT_SZ)

func draw_dock(hud,d):
	if d.guard and d.state!="shift" and d.action not in d.WeaponSpec.ARTS and d.action!="totality":
		hud.ink(Vector2(640,580),hud.art_hint(d),18,hud.GOLD,1)
	for i in 4:
		var r := slot_rect(i).grow(sin(ready_pop[i]*PI)*3.0)
		var cd:int = d.tech.cd[i]
		var ready:bool = cd<=0 and d.state!="shift"
		draw_skill_art(hud,r,d.tech.slots[i])
		if cd>0:
			draw_cd_pie(hud,r,d.tech.cooldown_ratio(i))
			hud.ink(r.get_center()+Vector2(0,8),str(ceili(float(cd)/60.0)),24,hud.WHITE,1,hud.gothic)
		if d.tech.active_slot==i: hud.draw_rect(r.grow(2),hud.GOLD,false,2.0)
		var key:String = ("D↓" if i==0 else str(i+1)) if hud.pad_hints else str(i+1)
		hud.ink(Vector2(r.get_center().x,708),key,17,hud.WHITE if ready else hud.DIM,1,hud.bold)
	# Ấn đang giữ
	var e := WUKONG_ECHO_RECT.get_center()
	var held:bool = not d.echoes.is_empty()
	var key:String = hud.echo_key(d)
	hud.draw_circle(e,23,Color("171120"),true,-1.0,true)
	if held: hud.seal_glyph(e,hud.seal_type(d,d.next_echo()),12.0,hud.GOLD if key!="" else hud.DIM)
	for i in d.echo_cap():
		var a := -PI*0.5+TAU*float(i)/float(d.echo_cap())
		hud.draw_arc(e,23,a+0.12,a+TAU/float(d.echo_cap())-0.12,16,hud.GOLD if i<d.echoes.size() else hud.BOSS_RAIL,2.5,true)
	hud.ink(Vector2(e.x,708),hud.button("echo"),17,hud.WHITE if key!="" else hud.DIM,1,hud.bold)
	var full:bool = d.energy>=100 and d.state!="shift"
	draw_ult_art(hud,WUKONG_ULT_RECT,float(d.energy)/100.0)
	hud.ink(Vector2(WUKONG_ULT_RECT.get_center().x,708),hud.button("totality"),17,hud.GOLD if full else hud.DIM,1,hud.bold)
	hud.ink(Vector2(PICK_BTN_WUKONG.get_center().x,708),"N",17,hud.DIM.lerp(hud.GOLD,hud.ui_hover("pick_n",PICK_BTN_WUKONG)),1,hud.bold)
	var g := PICK_BTN_WUKONG.get_center()
	for i in 4: hud.draw_circle(g+Vector2(-5+10*(i%2),-5+10*(i/2)),2.6,hud.DIM,true,-1.0,true)

func picker_rect(idx:int) -> Rect2:
	return Rect2(84+(idx%8)*142,196+(idx/8)*82,134,74)

func picker_slot_rect(i:int) -> Rect2:
	return Rect2(84+i*200,104,190,68)

func preset_rect(i:int) -> Rect2:
	return Rect2(230+i*196,642,184,44)

func draw_picker(hud,profile):
	if not open: return
	hud.panel_head("Bốn chiêu mang theo","Chọn một ô, rồi chọn chiêu để đặt vào.")
	for i in 4:
		var r := picker_slot_rect(i)
		var h:float = hud.slab("ps%d"%i,r,i==slot_cursor)
		draw_skill_art(hud,Rect2(r.position+Vector2(10,10),Vector2(48,48)),profile.deck[i])
		hud.ink(r.position+Vector2(68,30),str(i+1),20,hud.GOLD if i==slot_cursor else hud.DIM,0,hud.gothic)
		hud.ink(r.position+Vector2(68,54),TechniqueSpec.NAMES[profile.deck[i]],18,hud.GOLD if i==slot_cursor else hud.WHITE.lerp(hud.GOLD,h))
		if i==slot_cursor: hud.draw_rect(Rect2(r.position+Vector2(0,r.size.y),Vector2(r.size.x,2)),hud.GOLD)
	for idx in TechniqueSpec.COUNT:
		var id:int = idx+1
		var r := picker_rect(idx)
		var on:bool = skill_cursor==id
		var held:int = profile.deck.find(id)
		var h:float = hud.slab("pk%d"%id,r,on)
		draw_skill_art(hud,Rect2(r.position+Vector2(8,8),Vector2(36,36)),id)
		hud.ink(r.position+Vector2(8,64),TechniqueSpec.NAMES[id],16,hud.GOLD if on else hud.WHITE.lerp(hud.GOLD,h))
		hud.ink(Vector2(r.end.x-8,r.position.y+22),"%d giây"%roundi(float(TechniqueSpec.SPECS[id][2])/60.0),14,hud.DIM,2)
		if held>=0: hud.ink(Vector2(r.end.x-8,r.position.y+42),"ô %d"%(held+1),14,hud.GOLD,2,hud.bold)
	var desc:Array = TechniqueSpec.DESC[skill_cursor]
	hud.ink(Vector2(84,560),TechniqueSpec.NAMES[skill_cursor],30,hud.GOLD,0,hud.gothic)
	hud.ink(Vector2(84+hud.wide(TechniqueSpec.NAMES[skill_cursor],30,hud.gothic)+16,558),TechniqueSpec.ROLES[skill_cursor],18,hud.DIM,0,hud.soft)
	hud.para(Vector2(84,592),desc[0]+" "+desc[1],20,hud.WHITE,1100)
	hud.ink(Vector2(84,671),"Lấy cả bộ:",19,hud.DIM)
	for i in PRESETS.size():
		var on:bool = profile.deck==PRESETS[i][1]
		var h:float = hud.slab("pr%d"%i,preset_rect(i),on)
		hud.ink(preset_rect(i).get_center()+Vector2(0,7),PRESETS[i][0],18,hud.GOLD if on else hud.WHITE.lerp(hud.GOLD,h),1)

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
		if not open:
			if arena.mode=="play" and PICK_BTN_WUKONG.has_point(pt):
				toggle(arena.profile)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				arena.hud.queue_redraw()
				return true
			return false
		for i in PRESETS.size():
			if preset_rect(i).has_point(pt):
				var picked:Array = PRESETS[i][1].duplicate()
				arena.profile.deck = picked
				arena.duel.tech.equip(picked)
				arena.save_error = not arena.profile.store()
				skill_cursor = picked[slot_cursor]
				arena.sound.ui.stream = arena.sound.bank.ui
				if arena.sound.enabled: arena.sound.ui.play()
				arena.hud.queue_redraw()
				return true
		for i in 4:
			if picker_slot_rect(i).has_point(pt):
				slot_cursor = i
				skill_cursor = arena.profile.deck[i]
				arena.hud.queue_redraw()
				return true
		for idx in TechniqueSpec.COUNT:
			if picker_rect(idx).has_point(pt):
				assign(arena,slot_cursor,idx+1)
				arena.hud.queue_redraw()
				return true
		if arena.hud.LOBBY_PANEL_CLOSE.has_point(pt) or not PICKER_PANEL.has_point(pt):
			open = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if arena.mode=="play" else Input.MOUSE_MODE_VISIBLE
			arena.hud.queue_redraw()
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
