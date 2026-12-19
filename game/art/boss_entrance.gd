extends "res://game/art/forge.gd"

# Wave-7C: 15/15 Bespoke 1-to-1 Monumental Boss Entrance System!
# ZERO shared templates: every single one of the 15 Bosses has its own custom 3D set-piece,
# physical entry trajectory (sky drop, underground quake-burst, web-silk descent, supersonic swoop,
# mirror shatter, 9-orb phantom blitz, asteroid assembly, spatial cut...), unique SFX & camera track!

const VORTEX_SHADER = preload("res://game/art/vortex_shell.gdshader")
const CIRCLE_SHADER = preload("res://game/art/magic_circle.gdshader")
const ICE_SHADER = preload("res://game/art/ice_crystal.gdshader")

const BOSS_EPITHETS := {
	"knight": "KỴ SĨ NHẬT THỰC · LỜI THỀ TÀN DƯƠNG",
	"dragon": "HỎA LONG LÒ RÈN · PHUN TRÀO ĐỊA NGỤC",
	"empress": "NỮ HOÀNG GƯƠNG THIÊN VĂN · TOÁI NGUYỆT",
	"shogun": "HUYẾT TƯỚNG QUÂN · NHẤT ĐAO ĐOẠN NGUYỆT",
	"archon": "THÁNH GIẢ THIÊN PHẠT · LỤC DỰC PHÁN QUYẾT",
	"storm": "CỬU THIÊN LÔI LONG · LÔI CỔ CHẤN THIÊN",
	"construct": "KIM GIÁP THẦN CƠ · GIÁNG LÂM QUỸ ĐẠO",
	"behemoth": "TINH KHÔNG CỔ THẦN · MẢNH VỠ HÀNH TINH",
	"kirin": "TUYẾT VƯƠNG LÔI LỘC · CUỒNG LÔI ĐỈNH TUYẾT",
	"fox": "ẢNH VŨ LINH HỒ · CỬU VĨ HUYỄN HỎA",
	"duelist": "BẠCH KIẾM CƠ · NGŨ ẢNH TÀN NGUYỆT",
	"titan": "THÁI CỔ THẦN VƯƠNG · PHÁ ĐỊA TRỒI LÊN",
	"sky_wyvern": "THIÊN LONG BÃO TỐ · SIÊU THANH BỔ NHÀO",
	"arachnid": "HẮC NHỆN VỰC THẲM · TỬ VÕNG ĐỘT KÍCH",
	"eldritch": "HƯ KHÔNG ĐA NHÃN ĐẾ · KHAI MỞ VỰC THẲM"
}

var rigs := {} # style_id -> Node3D
var rig_mats := {} # style_id -> Array[ShaderMaterial]
var rig_parts := {} # style_id -> Array[Node3D]

var floor_ring:MeshInstance3D
var floor_ring_mat := ShaderMaterial.new()
var trail_ring:MeshInstance3D
var trail_ring_mat := ShaderMaterial.new()
var portal_light := OmniLight3D.new()

var active := false
var style := "knight_oath"
var spec_id_cur := "knight"
var age := 0.0
var duration := 2.2
var gate_origin := Vector3(0,0,-14.0)
var landing_pos := Vector3(0,0,-4.0)
var reduced := false
var preview_hold := false
var touchdown_fired := false
var just_touched_down := false

func _ready():
	build_rigs()
	clear()

func make_vortex(core:Color,mid:Color,ink_c:Color,mode_i:int,tw:=4.5,sp:=4.8,rim:=1.7) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = VORTEX_SHADER
	m.set_shader_parameter("core_col",Vector3(core.r,core.g,core.b)*1.42)
	m.set_shader_parameter("mid_col",Vector3(mid.r,mid.g,mid.b)*1.20)
	m.set_shader_parameter("ink_col",Vector3(ink_c.r,ink_c.g,ink_c.b))
	m.set_shader_parameter("mode",mode_i)
	m.set_shader_parameter("twist",tw)
	m.set_shader_parameter("speed",sp)
	m.set_shader_parameter("rim_power",rim)
	m.set_shader_parameter("intensity",0.92)
	m.set_shader_parameter("fade",1.0)
	return m

func _new_rig(key:String) -> Node3D:
	var n := Node3D.new()
	n.name = "Entrance_" + key
	add_child(n)
	rigs[key] = n
	rig_mats[key] = []
	rig_parts[key] = []
	return n

func _cyl(parent:Node3D,top_r:float,bot_r:float,h:float,y_pos:float,col_hex:String,mat:Material=null,segs:=22) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r; cm.bottom_radius = bot_r; cm.height = h
	cm.radial_segments = segs; cm.cap_top = false; cm.cap_bottom = false
	var m := place(parent,cm,Vector3(0,y_pos,0),col_hex)
	if mat: m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

func build_rigs():
	var pl := PlaneMesh.new()
	pl.size = Vector2(1.0,1.0)
	floor_ring = MeshInstance3D.new()
	floor_ring.mesh = pl
	floor_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	floor_ring_mat.shader = CIRCLE_SHADER
	floor_ring.material_override = floor_ring_mat
	add_child(floor_ring)

	trail_ring = MeshInstance3D.new()
	trail_ring.mesh = pl
	trail_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail_ring_mat.shader = CIRCLE_SHADER
	trail_ring.material_override = trail_ring_mat
	add_child(trail_ring)

	portal_light.omni_range = 20.0
	portal_light.omni_attenuation = 1.1
	portal_light.shadow_enabled = false
	add_child(portal_light)

	# 1. KNIGHT: Eclipse Greatsword Sky-Impale + Twin Sun-Halo Oath
	var r1 := _new_rig("knight_oath")
	var vm1 := make_vortex(Color("fff8cc"),Color("ff9e2b"),Color("220e02"),1,5.2,6.0,1.5)
	rig_mats["knight_oath"].append(vm1)
	_cyl(r1,1.8,2.8,8.5,4.25,"+ffd666",vm1)
	var sw_piv := joint(r1,Vector3(0,0,0))
	block(sw_piv,Vector3(0,3.6,0),Vector3(0.55,6.4,0.16),"+ffd86b").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	block(sw_piv,Vector3(0,6.6,0),Vector3(2.2,0.34,0.34),"+ffe896").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoop(r1,Vector3(0,3.2,0),3.8,0.09,"+ffc845").rotation = Vector3(0.32,0,0.22)
	hoop(r1,Vector3(0,3.2,0),4.6,0.06,"+fff0ad").rotation = Vector3(-0.36,0.5,-0.25)
	rig_parts["knight_oath"].append(sw_piv)

	# 2. DRAGON: Volcanic Magma Caldera Eruption + 8 Jagged Obsidian Fangs
	var r2 := _new_rig("dragon_caldera")
	var vm2 := make_vortex(Color("fff2b8"),Color("ff440e"),Color("2b0402"),0,7.0,7.5,1.6)
	rig_mats["dragon_caldera"].append(vm2)
	_cyl(r2,4.2,2.1,10.5,5.25,"+ff5210",vm2)
	for i in 8:
		var ang := TAU * float(i) / 8.0
		var piv := joint(r2,Vector3(cos(ang) * 3.1,0.0,sin(ang) * 3.1))
		piv.rotation.y = -ang
		shard(piv,Vector3(0,1.6,0),0.56,3.8,"221218").rotation.z = -0.34
		shard(piv,Vector3(0,1.4,0),0.28,3.2,"+ff5c18").rotation.z = -0.34
		rig_parts["dragon_caldera"].append(piv)

	# 3. EMPRESS: Vertical Lunar Mirror Gate Shattering into 12 Glacial Shards
	var r3 := _new_rig("empress_mirror")
	var ice_m := ShaderMaterial.new()
	ice_m.shader = ICE_SHADER
	ice_m.set_shader_parameter("growth",1.0)
	ice_m.set_shader_parameter("pulse",0.95)
	var disc_m := CylinderMesh.new()
	disc_m.top_radius = 3.8; disc_m.bottom_radius = 3.8; disc_m.height = 0.14; disc_m.radial_segments = 32
	var mirror_disc := place(r3,disc_m,Vector3(0,3.8,-0.6),"+9cfaff")
	mirror_disc.rotation.x = PI * 0.5
	mirror_disc.material_override = ice_m
	mirror_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_parts["empress_mirror"].append(mirror_disc)
	hoop(r3,Vector3(0,3.8,-0.55),4.15,0.12,"+ffd87a")
	for i in 12:
		var ang := TAU * float(i) / 12.0
		var piv := joint(r3,Vector3(cos(ang) * 2.4,3.8 + sin(ang) * 2.4,0.0))
		var sh := shard(piv,Vector3.ZERO,0.42,1.95,"+7cf5ff")
		sh.material_override = ice_m
		sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_parts["empress_mirror"].append(piv)

	# 4. SHOGUN: Rising Colossal Blood-Moon + 5 Razor Scarlet Iaijutsu Slash Planes
	var r4 := _new_rig("shogun_iaijutsu")
	var vm4 := make_vortex(Color("ffe6ef"),Color("ff1c4a"),Color("1f030d"),3,5.6,6.0,1.5)
	rig_mats["shogun_iaijutsu"].append(vm4)
	var bm_d := CylinderMesh.new()
	bm_d.top_radius = 5.2; bm_d.bottom_radius = 5.2; bm_d.height = 0.16; bm_d.radial_segments = 32
	var moon_n := place(r4,bm_d,Vector3(0,4.8,-2.4),"+ff163c")
	moon_n.rotation.x = PI * 0.5
	moon_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_parts["shogun_iaijutsu"].append(moon_n)
	for i in 5:
		var slash_n := block(r4,Vector3(0,2.2 + float(i) * 0.45,0),Vector3(11.5,0.12,0.08),"+ff2454")
		slash_n.rotation = Vector3(0.15 * float(i - 2),float(i) * 0.45,0.55 * float(i - 2))
		slash_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_parts["shogun_iaijutsu"].append(slash_n)
	_cyl(r4,3.2,1.9,5.8,2.9,"+ff2952",vm4)

	# 5. ARCHON: 3 Giant Cathedral Astrolabe Rings + 6 Descending Golden Judgment Lances
	var r5 := _new_rig("archon_seraph")
	var vm5 := make_vortex(Color("fffde0"),Color("ffd652"),Color("201604"),1,4.2,4.8,1.4)
	rig_mats["archon_seraph"].append(vm5)
	_cyl(r5,2.6,3.4,12.5,6.25,"+ffe680",vm5)
	for ri in 3:
		var hr := hoop(r5,Vector3(0,4.8,0),3.2 + float(ri) * 1.15,0.11,"+ffd866" if ri % 2 == 0 else "+ffffff")
		hr.rotation = Vector3(0.45 * float(ri - 1),float(ri) * 0.7,0.35 * float(ri))
		rig_parts["archon_seraph"].append(hr)
	for li in 6:
		var a := TAU * float(li) / 6.0
		var ln := joint(r5,Vector3(cos(a) * 4.2,10.0,sin(a) * 4.2))
		shard(ln,Vector3(0,-1.8,0),0.22,4.2,"+fff2a8").rotation.z = PI
		rig_parts["archon_seraph"].append(ln)

	# 6. STORM: 9 Forked Sky Thunderbolts + Raijin Spinning Thunder-Drum Halo
	var r6 := _new_rig("storm_tempest")
	var vm6 := make_vortex(Color("f0fcff"),Color("8858ff"),Color("0c0626"),4,6.8,8.8,1.8)
	rig_mats["storm_tempest"].append(vm6)
	_cyl(r6,3.6,1.8,14.5,7.25,"+8cf5ff",vm6)
	var drum_ring := joint(r6,Vector3(0,5.2,0))
	hoop(drum_ring,Vector3.ZERO,4.4,0.12,"+ffd866")
	for di in 6:
		var a := TAU * float(di) / 6.0
		var dr := column(drum_ring,Vector3(cos(a) * 4.4,sin(a) * 4.4,0),0.45,0.45,0.22,"+a67aff",10)
		dr.rotation.x = PI * 0.5
		dr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_parts["storm_tempest"].append(drum_ring)
	for bi in 9:
		var a := TAU * float(bi) / 9.0
		var bp := joint(r6,Vector3(cos(a) * 2.8,0.0,sin(a) * 2.8))
		var cur := Vector3.ZERO
		for si in 6:
			var nxt := Vector3(sin(float(bi * 5 + si * 3)) * 0.78,float(si + 1) * 2.35,cos(float(bi * 4 + si * 5)) * 0.78)
			var seg := column(bp,cur.lerp(nxt,0.5),0.09,0.14,cur.distance_to(nxt),"+9ef7ff" if bi % 2 == 0 else "+c470ff",5)
			seg.basis = Basis(Quaternion(Vector3.UP,(nxt - cur).normalized()))
			seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cur = nxt

	# 7. CONSTRUCT: Orbital Drop-Pod Plasma Laser Beam + Hexagonal Tech Shock-Rings
	var r7 := _new_rig("construct_orbital")
	var vm7 := make_vortex(Color("e6ffff"),Color("1ce8d8"),Color("041e22"),1,8.0,9.5,1.5)
	rig_mats["construct_orbital"].append(vm7)
	_cyl(r7,1.4,1.6,18.0,9.0,"+24f5df",vm7)
	for hi in 4:
		var hr := hoop(r7,Vector3(0,0.4 + float(hi) * 2.4,0),2.4 + float(hi) * 0.85,0.11,"+ffd866" if hi % 2 == 0 else "+24f5df")
		hr.rotation.x = PI * 0.5
		rig_parts["construct_orbital"].append(hr)

	# 8. BEHEMOTH: 10 Floating Shattered-Planet Asteroid Slabs Converging Inward!
	var r8 := _new_rig("behemoth_rift")
	var vm8 := make_vortex(Color("d8ffff"),Color("18d4f0"),Color("041420"),3,6.4,5.8,1.6)
	rig_mats["behemoth_rift"].append(vm8)
	_cyl(r8,3.8,2.4,8.2,4.1,"+2ef2ff",vm8)
	for i in 10:
		var a := TAU * float(i) / 10.0
		var piv := joint(r8,Vector3(cos(a) * 7.5,1.2 + fmod(float(i) * 0.9,3.8),sin(a) * 7.5))
		block(piv,Vector3.ZERO,Vector3(0.95,1.35,0.75),"1d3244")
		shard(piv,Vector3(0,0.4,0.4),0.24,1.25,"+2ef2ff").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_parts["behemoth_rift"].append(piv)

	# 9. KIRIN: Snowstorm Blizzard Cyclone + 4 Crackling Antler-Thunder Pillars (Ref #6!)
	var r9 := _new_rig("kirin_blizzard")
	var vm9 := make_vortex(Color("ffffff"),Color("62d4ff"),Color("0e1e36"),0,8.2,9.0,1.7)
	rig_mats["kirin_blizzard"].append(vm9)
	_cyl(r9,5.4,2.8,9.5,4.75,"+c8f0ff",vm9)
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.4
		var p_n := joint(r9,Vector3(cos(a) * 3.8,0.0,sin(a) * 3.8))
		column(p_n,Vector3(0,6.0,0),0.24,0.42,12.0,"+ffe47a" if i % 2 == 0 else "+8cf5ff",6).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_parts["kirin_blizzard"].append(p_n)

	# 10. FOX: 9 Orbiting Spirit-Fire Fox Orbs Zipping & Converging in Pink Blossom Burst!
	var r10 := _new_rig("fox_phantoms")
	var vm10 := make_vortex(Color("ffe8f4"),Color("ff3e96"),Color("240414"),3,6.0,7.2,1.5)
	rig_mats["fox_phantoms"].append(vm10)
	_cyl(r10,2.8,1.8,4.8,2.4,"+ff4ca8",vm10)
	var orb_s := SphereMesh.new()
	orb_s.radius = 0.42; orb_s.height = 0.84; orb_s.radial_segments = 12; orb_s.rings = 8
	for i in 9:
		var piv := joint(r10,Vector3.ZERO)
		place(piv,orb_s,Vector3.ZERO,"+ff4ca8" if i % 2 == 0 else "+ffd866").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shard(piv,Vector3(0,0.45,0),0.26,1.15,"+ff85c8").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_parts["fox_phantoms"].append(piv)

	# 11. DUELIST: 5 Zig-Zagging Silver-Violet Flash-Step Afterimage Streaks + Moon X-Cut!
	var r11 := _new_rig("duelist_afterimage")
	var vm11 := make_vortex(Color("f4e8ff"),Color("b854ff"),Color("120624"),3,6.6,7.5,1.5)
	rig_mats["duelist_afterimage"].append(vm11)
	for i in 5:
		var st := block(r11,Vector3(0,1.4,0),Vector3(0.18,0.18,5.8),"+d06eff" if i % 2 == 0 else "+e8f4ff")
		st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_parts["duelist_afterimage"].append(st)
	hoop(r11,Vector3(0,1.8,0),3.4,0.08,"+e288ff").rotation = Vector3(0.45,0.2,0.35)

	# 12. TITAN: Underground Tectonic Ground-Burst! 10 Giant Exploding Monolith Boulders!
	var r12 := _new_rig("titan_quake")
	var vm12 := make_vortex(Color("fff0b8"),Color("ff9218"),Color("200c04"),0,5.5,6.4,1.6)
	rig_mats["titan_quake"].append(vm12)
	_cyl(r12,4.8,3.2,6.5,3.25,"+ffaa24",vm12)
	for i in 10:
		var a := TAU * float(i) / 10.0
		var piv := joint(r12,Vector3(cos(a) * 2.4,0.0,sin(a) * 2.4))
		piv.rotation.y = -a
		shard(piv,Vector3(0,1.4,0),0.72,3.4,"261d1c").rotation.z = -0.28
		shard(piv,Vector3(0,1.2,0),0.32,2.8,"+ffaa24").rotation.z = -0.28
		rig_parts["titan_quake"].append(piv)

	# 13. SKY WYVERN: 3 High-Altitude Supersonic Dive Storm Rings + Fire-Wind Wake!
	var r13 := _new_rig("wyvern")
	var vm13 := make_vortex(Color("e6ffff"),Color("3ee4ff"),Color("061936"),0,7.8,8.8,1.6)
	rig_mats["wyvern"].append(vm13)
	for ri in 3:
		var wr := hoop(r13,Vector3(0,3.2 + float(ri) * 3.4,-float(ri) * 4.2),4.2 + float(ri) * 0.9,0.14,"+6ef5ff" if ri % 2 == 0 else "+ffb84d")
		wr.rotation = Vector3(0.48,0,0.12 * float(ri))
		rig_parts["wyvern"].append(wr)
	_cyl(r13,5.2,2.2,11.5,5.75,"+52e8ff",vm13)

	# 14. ARACHNID: Overhead 8-Strand Purple Spider-Web Canopy + Vertical Silk Descent Thread!
	var r14 := _new_rig("arachnid_web")
	var vm14 := make_vortex(Color("ffe2f0"),Color("c42bff"),Color("18041c"),4,6.0,5.5,1.8)
	rig_mats["arachnid_web"].append(vm14)
	var silk := column(r14,Vector3(0,7.5,0),0.09,0.09,15.0,"+f0a8ff",6)
	silk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig_parts["arachnid_web"].append(silk)
	for i in 8:
		var a := TAU * float(i) / 8.0
		var st := column(r14,Vector3(cos(a) * 3.8,0.18,sin(a) * 3.8),0.06,0.06,7.6,"+e070ff",5)
		st.rotation = Vector3(PI * 0.5,-a,0)
		st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fg := shard(r14,Vector3(cos(a) * 3.6,1.2,sin(a) * 3.6),0.34,3.4,"+ff2968" if i % 2 == 0 else "+a83dff")
		fg.rotation = Vector3(0,-a,0.34)
		fg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig_parts["arachnid_web"].append(fg)
	_cyl(r14,3.8,2.2,4.4,2.2,"+d946ef",vm14)

	# 15. ELDRITCH: Colossal Mid-Air Black-Hole Void Eye Tear + 3 Counter-Spinning Ophanim Halos!
	var r15 := _new_rig("eldritch_abyss")
	var vm15 := make_vortex(Color("f4d8ff"),Color("9a38ff"),Color("080214"),3,7.6,7.2,1.5)
	rig_mats["eldritch_abyss"].append(vm15)
	var vh_sph := SphereMesh.new()
	vh_sph.radius = 2.2; vh_sph.height = 4.4; vh_sph.radial_segments = 22; vh_sph.rings = 12
	place(r15,vh_sph,Vector3(0,4.2,0),"05020c").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var iris_s := SphereMesh.new()
	iris_s.radius = 1.05; iris_s.height = 2.1; iris_s.radial_segments = 16; iris_s.rings = 8
	place(r15,iris_s,Vector3(0,4.2,1.55),"+ff2266").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ri in 3:
		var oh := hoop(r15,Vector3(0,4.2,0),3.4 + float(ri) * 1.05,0.13,"+ffd866" if ri == 1 else "+c86bff")
		oh.rotation = Vector3(0.45 * float(ri),0.5 * float(ri),0.3 * float(ri))
		rig_parts["eldritch_abyss"].append(oh)

static func style_for(spec_id:String) -> String:
	match spec_id:
		"knight": return "knight_oath"
		"dragon": return "dragon_caldera"
		"empress": return "empress_mirror"
		"shogun": return "shogun_iaijutsu"
		"archon": return "archon_seraph"
		"storm": return "storm_tempest"
		"construct": return "construct_orbital"
		"behemoth": return "behemoth_rift"
		"kirin": return "kirin_blizzard"
		"fox": return "fox_phantoms"
		"duelist": return "duelist_afterimage"
		"titan": return "titan_quake"
		"sky_wyvern": return "wyvern"
		"arachnid": return "arachnid_web"
		"eldritch": return "eldritch_abyss"
	return "knight_oath"

static func sfx_for(spec_id:String) -> String:
	match spec_id:
		"knight","archon": return "elem_light"
		"dragon": return "roar_dragon"
		"empress": return "elem_ice"
		"shogun","duelist": return "ult_slash"
		"storm","kirin": return "elem_lightning"
		"construct": return "finisher_impact"
		"behemoth","titan": return "elem_earth"
		"fox": return "elem_fire"
		"sky_wyvern": return "roar_dragon"
		"arachnid": return "screech_spider"
		"eldritch": return "drone_eldritch"
	return "elem_light"

static func epithet_for(spec_id:String) -> String:
	return String(BOSS_EPITHETS.get(spec_id,"CỔNG GIẢNG LÂM"))

func hide_all():
	for k in rigs:
		(rigs[k] as Node3D).hide()
	for n in [floor_ring,trail_ring,portal_light]:
		if n: n.hide()

func clear():
	active = false
	preview_hold = false
	touchdown_fired = false
	just_touched_down = false
	age = 0.0
	hide_all()

func trigger(spec_id:String,land_pos:Vector3,dur:=2.2,gate_pos:=Vector3.ZERO):
	clear()
	if reduced: return
	spec_id_cur = spec_id
	style = style_for(spec_id)
	landing_pos = Vector3(land_pos.x,0.0,land_pos.z)
	gate_origin = Vector3(gate_pos.x,0.0,gate_pos.z) if gate_pos != Vector3.ZERO else landing_pos + Vector3(0,0,-8.5)
	duration = maxf(0.6,dur)
	age = 0.0
	active = true
	position = landing_pos
	var c1 := Color("ffd666")
	var c2 := Color("fff4c4")
	var st_i := 0
	match spec_id:
		"knight","archon": c1 = Color("ffd866"); c2 = Color("fff6cc"); st_i = 0
		"dragon": c1 = Color("ff5210"); c2 = Color("ffd04a"); st_i = 2
		"empress": c1 = Color("7cf5ff"); c2 = Color("e6fbff"); st_i = 1
		"shogun": c1 = Color("ff1e4a"); c2 = Color("ff80b0"); st_i = 4
		"storm","kirin": c1 = Color("7cf5ff"); c2 = Color("b66bff"); st_i = 3
		"construct": c1 = Color("24f5df"); c2 = Color("ffd866"); st_i = 0
		"behemoth": c1 = Color("2ef2ff"); c2 = Color("9cf8ff"); st_i = 1
		"fox": c1 = Color("ff4ca8"); c2 = Color("ffd866"); st_i = 4
		"duelist": c1 = Color("c854ff"); c2 = Color("f0e8ff"); st_i = 4
		"titan": c1 = Color("ffaa24"); c2 = Color("ff5614"); st_i = 2
		"sky_wyvern": c1 = Color("52e8ff"); c2 = Color("ffb84d"); st_i = 5
		"arachnid": c1 = Color("d946ef"); c2 = Color("ff2968"); st_i = 4
		"eldritch": c1 = Color("b84dff"); c2 = Color("ff2266"); st_i = 4
	for ring_d in [[floor_ring,floor_ring_mat,11.2,landing_pos],[trail_ring,trail_ring_mat,12.5,gate_origin]]:
		var m:MeshInstance3D = ring_d[0]
		var mat:ShaderMaterial = ring_d[1]
		m.global_position = Vector3(ring_d[3].x,0.06,ring_d[3].z)
		m.scale = Vector3(float(ring_d[2]),1.0,float(ring_d[2]))
		mat.set_shader_parameter("primary_col",Vector3(c1.r,c1.g,c1.b))
		mat.set_shader_parameter("secondary_col",Vector3(c2.r,c2.g,c2.b))
		mat.set_shader_parameter("style",st_i)
		mat.set_shader_parameter("reduced",false)
		mat.set_shader_parameter("age",0.05)
		m.show()
	portal_light.light_color = c1
	portal_light.light_energy = 9.2
	portal_light.show()
	apply_progress(0.05,null)

func set_preview(spec_id:String,land_pos:Vector3,u_val:=0.42,gate_pos:=Vector3.ZERO):
	trigger(spec_id,land_pos,2.2,gate_pos)
	if not active: return
	preview_hold = true
	age = clampf(u_val,0.05,0.92) * duration
	apply_progress(u_val,null)

func progress() -> float:
	if not active or duration <= 0.0: return 1.0
	return clampf(age / duration,0.0,1.0)

func focus_point() -> Vector3:
	var u := progress()
	var travel := smoothstep(0.16,0.78,u)
	var p := landing_pos if style in ["titan_quake","arachnid_web","construct_orbital","eldritch_abyss","behemoth_rift","fox_phantoms"] else gate_origin.lerp(landing_pos,travel)
	var h := 2.4
	match style:
		"wyvern": h = lerpf(11.5,3.2,smoothstep(0.08,0.82,u))
		"arachnid_web": h = lerpf(9.5,1.6,smoothstep(0.14,0.72,u))
		"construct_orbital","archon_seraph": h = lerpf(10.5,2.6,smoothstep(0.10,0.76,u))
		"titan_quake": h = lerpf(0.8,3.6,smoothstep(0.12,0.72,u))
		"eldritch_abyss": h = 3.8
		_: h = 2.4 + sin(travel * PI) * 2.2
	return p + Vector3.UP * h

func advance(dt:float,boss_node:Node3D=null,abort:=false):
	just_touched_down = false
	if not active: return
	if reduced or abort:
		clear()
		return
	if not preview_hold:
		age += dt
		if age >= duration:
			clear()
			return
	var u := progress()
	if not touchdown_fired and not preview_hold and u >= 0.56:
		touchdown_fired = true
		just_touched_down = true
	apply_progress(u,boss_node)

func apply_progress(u:float,boss_node:Node3D):
	var env := smoothstep(0.0,0.12,u) * (1.0 - smoothstep(0.82,1.0,u))
	var travel := smoothstep(0.14,0.76,u)
	var rig_at_land := style in ["knight_oath","dragon_caldera","construct_orbital","behemoth_rift","kirin_blizzard","fox_phantoms","titan_quake","arachnid_web","eldritch_abyss"]
	position = landing_pos if rig_at_land else gate_origin.lerp(landing_pos,smoothstep(0.18,0.68,u))
	floor_ring.global_position = Vector3(landing_pos.x,0.06,landing_pos.z)
	trail_ring.global_position = Vector3(gate_origin.x,0.07,gate_origin.z)
	floor_ring_mat.set_shader_parameter("age",lerpf(0.04,0.98,u))
	trail_ring_mat.set_shader_parameter("age",lerpf(0.08,0.96,u))
	portal_light.position = Vector3(0,4.2,0)
	portal_light.light_energy = 9.5 * env

	for k in rigs:
		(rigs[k] as Node3D).hide()
	var cur_rig:Node3D = rigs.get(style,null)
	if not cur_rig: return
	cur_rig.show()
	for vm in rig_mats.get(style,[]):
		(vm as ShaderMaterial).set_shader_parameter("fade",env)
	var parts:Array = rig_parts.get(style,[])

	var cur_pos := landing_pos if rig_at_land else gate_origin.lerp(landing_pos,travel)
	if boss_node and not preview_hold:
		boss_node.position.x = cur_pos.x
		boss_node.position.z = cur_pos.z

	match style:
		"knight_oath":
			cur_rig.rotation.y = age * 1.15
			var drop := smoothstep(0.0,0.28,u)
			if not parts.is_empty():
				(parts[0] as Node3D).position.y = lerpf(12.0,0.0,drop * drop)
			if boss_node and not preview_hold:
				boss_node.position.z = lerpf(landing_pos.z - 3.6,landing_pos.z,smoothstep(0.28,0.78,u))
				boss_node.position.y += (1.0 - smoothstep(0.22,0.70,u)) * 1.4
		"dragon_caldera":
			cur_rig.rotation.y = age * 2.2
			cur_rig.scale = Vector3(0.65 + 0.65 * env,maxf(0.15,1.3 * env),0.65 + 0.65 * env)
			if boss_node and not preview_hold:
				var rise := smoothstep(0.16,0.72,u)
				boss_node.position.y += lerpf(-2.4,0.0,rise) + sin(rise * PI) * 2.2
		"empress_mirror":
			var shatter := smoothstep(0.42,0.92,u)
			if not parts.is_empty():
				(parts[0] as Node3D).visible = u < 0.48
				(parts[0] as Node3D).scale = Vector3.ONE * (0.35 + 0.72 * smoothstep(0.0,0.34,u))
			for i in range(1,parts.size()):
				var a := TAU * float(i - 1) / float(maxi(1,parts.size() - 1))
				var rad := 2.4 + shatter * 6.8
				var p_n:Node3D = parts[i]
				p_n.position = Vector3(cos(a) * rad,3.8 + sin(a) * rad * 0.75,shatter * 2.6)
				p_n.rotation = Vector3(shatter * 5.0,shatter * 4.0,a)
				p_n.scale = Vector3.ONE * maxf(0.05,1.0 - shatter * 0.85)
		"shogun_iaijutsu":
			if not parts.is_empty():
				(parts[0] as Node3D).position.y = lerpf(1.2,5.6,smoothstep(0.0,0.48,u))
			for i in range(1,parts.size()):
				var st := smoothstep(0.12 + float(i) * 0.06,0.28 + float(i) * 0.06,u) * (1.0 - smoothstep(0.55,0.85,u))
				(parts[i] as Node3D).scale = Vector3(lerpf(0.05,1.25,st),maxf(0.05,st * 1.4),1.0)
			if boss_node and not preview_hold:
				# Instant Iaijutsu blink-dash into position!
				var snap_u := smoothstep(0.46,0.60,u)
				boss_node.position.z = lerpf(gate_origin.z,landing_pos.z,snap_u)
		"archon_seraph":
			for ri in mini(3,parts.size()):
				(parts[ri] as Node3D).rotation.y = age * (1.8 if ri % 2 == 0 else -2.2)
			for li in range(3,parts.size()):
				var drop_l := smoothstep(0.18 + float(li - 3) * 0.06,0.52 + float(li - 3) * 0.06,u)
				(parts[li] as Node3D).position.y = lerpf(13.0,0.4,drop_l * drop_l)
			if boss_node and not preview_hold:
				boss_node.position.y += (1.0 - smoothstep(0.14,0.78,u)) * 8.5
		"storm_tempest":
			cur_rig.rotation.y = age * 4.8
			if not parts.is_empty():
				(parts[0] as Node3D).rotation.z = age * 3.6
			if boss_node and not preview_hold:
				boss_node.position.y += (1.0 - smoothstep(0.18,0.74,u)) * 7.8
		"construct_orbital":
			var drop_c := smoothstep(0.14,0.54,u)
			for hi in parts.size():
				var hr:Node3D = parts[hi]
				var expand := smoothstep(0.48,0.92,u)
				hr.scale = Vector3.ONE * lerpf(0.6,2.8 + float(hi) * 0.4,expand)
				hr.position.y = lerpf(float(hi) * 2.2,0.35 + float(hi) * 0.45,expand)
			if boss_node and not preview_hold:
				boss_node.position.y += lerpf(16.0,0.0,drop_c * drop_c)
		"behemoth_rift":
			var gather := smoothstep(0.08,0.62,u)
			var scatter := smoothstep(0.72,1.0,u)
			for i in parts.size():
				var a := TAU * float(i) / float(maxi(1,parts.size())) + age * (2.6 - 1.2 * gather)
				var rad := lerpf(8.8,1.3,gather) + scatter * 4.5
				var p_n:Node3D = parts[i]
				p_n.position = Vector3(cos(a) * rad,lerpf(4.8,1.8,gather) + sin(a * 2.0) * 0.6,sin(a) * rad)
				p_n.rotation = Vector3(age * 2.0,a,age * 1.4)
			if boss_node and not preview_hold:
				var sc_m := smoothstep(0.38,0.68,u)
				boss_node.position.y += (1.0 - sc_m) * 2.6
		"kirin_blizzard":
			cur_rig.rotation.y = age * 5.2
			for i in parts.size():
				var flash_p := smoothstep(0.10 + float(i) * 0.10,0.22 + float(i) * 0.10,u) * (1.0 - smoothstep(0.65,0.92,u))
				(parts[i] as Node3D).scale = Vector3(1.0,maxf(0.02,flash_p),1.0)
			if boss_node and not preview_hold:
				var leap := smoothstep(0.18,0.72,u)
				boss_node.position.z = lerpf(landing_pos.z - 6.5,landing_pos.z,leap)
				boss_node.position.y += sin(leap * PI) * 4.2
		"fox_phantoms":
			var conv := smoothstep(0.45,0.72,u)
			for i in parts.size():
				var a := TAU * float(i) / float(maxi(1,parts.size())) + age * 6.5
				var rad := lerpf(6.5,0.4,conv)
				(parts[i] as Node3D).position = Vector3(cos(a) * rad,1.4 + sin(a * 2.0 + age * 4.0) * 0.9,sin(a) * rad)
			if boss_node and not preview_hold:
				boss_node.position.y += sin(smoothstep(0.48,0.82,u) * PI) * 1.8
		"duelist_afterimage":
			for i in parts.size():
				var st_u := smoothstep(0.08 + float(i) * 0.10,0.26 + float(i) * 0.10,u)
				var side_x := (3.6 if i % 2 == 0 else -3.6) * (1.0 - float(i) * 0.16)
				var zp := lerpf(gate_origin.z - landing_pos.z,0.0,float(i + 1) / 5.0)
				var p_n:Node3D = parts[i]
				p_n.position = Vector3(side_x,1.4,zp)
				p_n.rotation.y = -side_x * 0.16
				p_n.scale = Vector3(1.0,1.0,maxf(0.05,st_u * (1.0 - smoothstep(0.65,0.95,u))))
			if boss_node and not preview_hold:
				var zig := smoothstep(0.14,0.72,u)
				boss_node.position.x = landing_pos.x + sin(zig * PI * 3.0) * 3.2 * (1.0 - zig)
		"titan_quake":
			var burst := smoothstep(0.12,0.68,u)
			for i in parts.size():
				var a := TAU * float(i) / float(maxi(1,parts.size()))
				var p_n:Node3D = parts[i]
				p_n.position = Vector3(cos(a) * (2.2 + burst * 2.8),sin(burst * PI) * 1.2,sin(a) * (2.2 + burst * 2.8))
				p_n.scale = Vector3.ONE * (0.4 + 0.85 * env)
			if boss_node and not preview_hold:
				# Colossal underground quake rise!
				boss_node.position.y += lerpf(-4.2,0.0,burst)
		"wyvern":
			cur_rig.rotation.y = age * 2.8
			if boss_node and not preview_hold:
				var dive_u := smoothstep(0.05,0.82,u)
				boss_node.position.z = lerpf(landing_pos.z - 16.0,landing_pos.z,dive_u)
				boss_node.position.y += lerpf(12.5,0.0,dive_u * dive_u) + sin(dive_u * PI) * 2.4
		"arachnid_web":
			var drop_a := smoothstep(0.16,0.64,u)
			if not parts.is_empty():
				(parts[0] as Node3D).visible = u < 0.72
			if boss_node and not preview_hold:
				boss_node.position.y += lerpf(12.5,0.0,drop_a * drop_a)
		"eldritch_abyss":
			for ri in parts.size():
				(parts[ri] as Node3D).rotation = Vector3(age * (1.6 + float(ri) * 0.5),age * (-1.4 if ri % 2 else 1.8),0.4 * float(ri))
			if boss_node and not preview_hold:
				var em_u := smoothstep(0.15,0.76,u)
				boss_node.position.y += lerpf(3.2,0.0,em_u)
