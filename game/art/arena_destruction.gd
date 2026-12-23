extends "res://game/art/forge.gd"

# Real Persistent 3D Arena Floor Destruction System (Pha 46):
# Leaves jagged upturned 3D broken stone slabs, rubble debris, and glowing fractured craters
# permanently on the arena floor when Bosses slam or Heroes unleash destructive elemental skills!

const CRATER_SHADER = preload("res://game/art/crater_decal.gdshader")
const TEX_ROCK_DIFF = preload("res://game/assets/pbr/dark_rock_diff.jpg")
const TEX_ROCK_NOR = preload("res://game/assets/pbr/dark_rock_nor_gl.jpg")
const TEX_ROCK_ARM = preload("res://game/assets/pbr/dark_rock_arm.jpg")
const POOL_SIZE := 10
const SCAR_POOL_SIZE := 8
const DEBRIS_COUNT := 24
# Sàn tự lành: hố nguội dần rồi lún mất để mặt sàn luôn đọc được vùng nguy hiểm.
const CRATER_HOLD := 1.5
const CRATER_FADE := 1.1
const PILLAR_COUNT := 6

var slots:Array[Dictionary] = []
var slash_scars:Array[Dictionary] = []
var debris:Array[Dictionary] = []
var pillars:Array[Dictionary] = []
var debris_cursor := 0
var cursor := 0
var scar_cursor := 0
var reduced := false
var pillars_active := false

func _ready():
	CRATER_SHADER.get_rid()
	build_pool()
	clear()

func build_slab_mesh(w:float,h:float,d:float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Irregular beveled jagged stone slab sticking up out of the cracked floor
	var top := [
		Vector3(-w*0.52,h,d*0.42),
		Vector3(w*0.48,h*0.92,d*0.48),
		Vector3(w*0.58,h*0.72,-d*0.44),
		Vector3(-w*0.46,h*0.84,-d*0.48)
	]
	var bot := [
		Vector3(-w*0.64,-0.08,d*0.56),
		Vector3(w*0.62,-0.08,d*0.58),
		Vector3(w*0.68,-0.08,-d*0.54),
		Vector3(-w*0.60,-0.08,-d*0.58)
	]
	var faces := [
		[top[0],top[1],top[2],top[3]],
		[bot[0],bot[1],top[1],top[0]],
		[bot[1],bot[2],top[2],top[1]],
		[bot[2],bot[3],top[3],top[2]],
		[bot[3],bot[0],top[0],top[3]]
	]
	for f in faces:
		var n:Vector3 = (f[2]-f[0]).cross(f[1]-f[0]).normalized()
		for tri in [[f[0],f[1],f[2]],[f[0],f[2],f[3]]]:
			for v in tri:
				st.set_normal(n)
				st.add_vertex(v)
	st.index()
	return st.commit()

func _append_transformed_mesh(st:SurfaceTool,src_mesh:Mesh,xf:Transform3D):
	var arrays:Array = src_mesh.surface_get_arrays(0)
	var verts:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var idxs = arrays[Mesh.ARRAY_INDEX]
	var nb := xf.basis.inverse().transposed()
	var list = range(verts.size()) if idxs == null else idxs
	for i in list:
		var vi := int(i)
		st.set_normal((nb * norms[vi]).normalized())
		st.add_vertex(xf * verts[vi])

func build_crater_ring_mesh(seed_i:int,slab_big:Mesh,slab_mid:Mesh,chunk_m:Mesh) -> ArrayMesh:
	# Wave-10B: Merged single-draw-call 3D upturned slab ring (outer 12 + inner 8 steep shards + 8 chunks)!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 12:
		var ang := TAU * float(k) / 12.0 + 0.16 * sin(float(seed_i * 3 + k * 5))
		var rad := 0.62 + 0.15 * sin(float(k * 2.7 + seed_i))
		var tilt := -(0.46 + 0.24 * absf(sin(float(k * 3.1 + seed_i))))
		var b := Basis.from_euler(Vector3(0.12 * sin(float(k * 5.3 + seed_i)),-ang + 0.18 * cos(float(k * 4 + seed_i)),tilt))
		b = b.scaled(Vector3(1.18,1.52 if k % 3 == 0 else 1.24,1.18))
		_append_transformed_mesh(st,slab_big if k % 2 == 0 else slab_mid,Transform3D(b,Vector3(cos(ang) * rad,-0.06,sin(ang) * rad)))
	for k_in in 8:
		var ang_in := TAU * float(k_in) / 8.0 + 0.35 + 0.14 * cos(float(seed_i * 5 + k_in * 3))
		var rad_in := 0.39 + 0.08 * absf(sin(float(k_in * 2.1 + seed_i)))
		var tilt_in := -(0.66 + 0.26 * absf(cos(float(k_in * 2.9 + seed_i))))
		var b_in := Basis.from_euler(Vector3(0.10 * cos(float(k_in * 4.1 + seed_i)),-ang_in,tilt_in))
		b_in = b_in.scaled(Vector3(0.86,1.68 if k_in % 2 == 0 else 1.38,0.82))
		_append_transformed_mesh(st,slab_mid,Transform3D(b_in,Vector3(cos(ang_in) * rad_in,-0.07,sin(ang_in) * rad_in)))
	for c in 8:
		var ang2 := TAU * float(c) / 8.0 + 0.42 + 0.18 * sin(float(seed_i + c * 3))
		var rad2 := 0.98 + 0.28 * absf(cos(float(c * 4.1 + seed_i)))
		var b2 := Basis.from_euler(Vector3(0.38 * c,ang2,0.34 * c)).scaled(Vector3.ONE * (0.85 + 0.35 * float(c % 3) * 0.5))
		_append_transformed_mesh(st,chunk_m,Transform3D(b2,Vector3(cos(ang2) * rad2,0.03,sin(ang2) * rad2)))
	st.index()
	return st.commit()

func build_crater_veins_mesh(seed_i:int) -> ArrayMesh:
	# Wave-10B: Merged 8-spoke raised 3D magma/void fissure ridges radiating between upturned slabs!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v_i in 8:
		var ang := TAU * float(v_i) / 8.0 + 0.21 * sin(float(seed_i * 4 + v_i * 3))
		# Wave-11 polish: Tight recessed magma/void fissures nestled inside the crater slabs (no spiky starfish!)
		var len_v := 0.36 + 0.22 * absf(cos(float(v_i * 3.7 + seed_i)))
		var w0 := 0.044
		var w1 := 0.010
		var dir := Vector3(cos(ang),0.0,sin(ang))
		var side := Vector3(-dir.z,0.0,dir.x)
		var p0 := dir * 0.14 + Vector3(0.0,0.052,0.0)
		var pm := dir * (0.14 + len_v * 0.48) + side * (0.06 * sin(float(v_i * 5 + seed_i))) + Vector3(0.0,0.068,0.0)
		var p1 := dir * (0.14 + len_v) + Vector3(0.0,0.036,0.0)
		var n := Vector3.UP
		for seg in [[p0,pm,w0,w0 * 0.65],[pm,p1,w0 * 0.65,w1]]:
			var a:Vector3 = seg[0]; var b:Vector3 = seg[1]
			var wa:float = seg[2]; var wb:float = seg[3]
			var va := a - side * wa; var vb := a + side * wa
			var vc := b + side * wb; var vd := b - side * wb
			for tri in [[va,vb,vc],[va,vc,vd]]:
				for pt in tri:
					st.set_normal(n)
					st.add_vertex(pt)
	st.index()
	return st.commit()

func build_pool():
	var decal_pl := PlaneMesh.new()
	decal_pl.size = Vector2(2.0,2.0)
	var slab_big := build_slab_mesh(0.68,0.22,0.52)
	var slab_mid := build_slab_mesh(0.46,0.18,0.38)
	var chunk_m := build_slab_mesh(0.24,0.16,0.22)
	for i in POOL_SIZE:
		var root := joint(self,Vector3.ZERO)
		var mat := ShaderMaterial.new()
		mat.shader = CRATER_SHADER
		var dec := MeshInstance3D.new()
		dec.mesh = decal_pl
		dec.position = Vector3(0,0.028+float(i)*0.0012,0)
		dec.material_override = mat
		dec.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(dec)

		var stone_mat := StandardMaterial3D.new()
		stone_mat.albedo_color = Color("5a6274")
		stone_mat.albedo_texture = TEX_ROCK_DIFF
		stone_mat.normal_enabled = true
		stone_mat.normal_texture = TEX_ROCK_NOR
		stone_mat.normal_scale = 1.35
		stone_mat.roughness = 0.78
		stone_mat.roughness_texture = TEX_ROCK_ARM
		stone_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		stone_mat.ao_enabled = true
		stone_mat.ao_texture = TEX_ROCK_ARM
		stone_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		stone_mat.ao_light_affect = 0.65
		stone_mat.uv1_triplanar = true
		stone_mat.uv1_scale = Vector3(0.68,0.68,0.68)
		stone_mat.metallic = 0.24
		stone_mat.rim_enabled = true
		stone_mat.rim = 0.58
		stone_mat.rim_tint = 0.45
		stone_mat.emission_enabled = true
		stone_mat.emission = Color("ff5814")
		stone_mat.emission_energy_multiplier = 0.14

		var vein_mat := StandardMaterial3D.new()
		vein_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		vein_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		vein_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		vein_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		vein_mat.albedo_color = Color(1.0,0.38,0.10,0.92)

		var rim := joint(root,Vector3.ZERO)
		var ring_mi := MeshInstance3D.new()
		ring_mi.mesh = build_crater_ring_mesh(i,slab_big,slab_mid,chunk_m)
		ring_mi.material_override = stone_mat
		ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		rim.add_child(ring_mi)

		var veins := MeshInstance3D.new()
		veins.mesh = build_crater_veins_mesh(i)
		veins.material_override = vein_mat
		veins.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(veins)

		root.hide()
		slots.append({
			"root":root,"rim":rim,"veins":veins,"mat":mat,"stone":stone_mat,"vein_mat":vein_mat,
			"active":false,"age":0.0,"rad":2.4,"col":Color("ff5c18")
		})
	# Pool of 24 3D Flying Physics Rock Debris Boulders (real PBR dark rock, NOT glowing pink cubes!)
	var deb_mat := StandardMaterial3D.new()
	deb_mat.albedo_color = Color("4c5466")
	deb_mat.albedo_texture = TEX_ROCK_DIFF
	deb_mat.normal_enabled = true
	deb_mat.normal_texture = TEX_ROCK_NOR
	deb_mat.normal_scale = 1.25
	deb_mat.roughness = 0.80
	deb_mat.roughness_texture = TEX_ROCK_ARM
	deb_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	deb_mat.uv1_triplanar = true
	deb_mat.uv1_scale = Vector3(0.85,0.85,0.85)
	deb_mat.metallic = 0.22
	deb_mat.emission_enabled = true
	deb_mat.emission = Color("ff5818")
	deb_mat.emission_energy_multiplier = 0.04
	for j in DEBRIS_COUNT:
		var m := MeshInstance3D.new()
		m.mesh = slab_mid if j%3==0 else chunk_m
		m.material_override = deb_mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		m.hide()
		debris.append({
			"node":m,"vel":Vector3.ZERO,"spin":Vector3.ZERO,"age":-1.0,"max":1.15,"sc":1.0
		})
	build_pillars()
	build_slash_scars()

func build_slash_scars():
	# Tapered double-pointed anime sword-scar diamond on XZ plane (no flat rectangular ends!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v_tip_f := Vector3(0.0,0.0,0.5)
	var v_tip_b := Vector3(0.0,0.0,-0.5)
	var v_mid_l := Vector3(-0.23,0.0,0.0)
	var v_mid_r := Vector3(0.23,0.0,0.0)
	var v_c := Vector3(0.0,0.004,0.0)
	for tri in [
		[v_tip_f,v_mid_r,v_c],
		[v_tip_f,v_c,v_mid_l],
		[v_tip_b,v_mid_l,v_c],
		[v_tip_b,v_c,v_mid_r]
	]:
		for v in tri:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var scar_mesh := st.commit()
	for i in SCAR_POOL_SIZE:
		var m := MeshInstance3D.new()
		m.mesh = scar_mesh
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.14,0.11,0.12,0.85)
		mat.emission_enabled = true
		mat.emission = Color("ff6218")
		mat.emission_energy_multiplier = 0.72
		mat.roughness = 0.55
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = mat
		add_child(m)
		m.hide()
		slash_scars.append({
			"node":m,
			"mat":mat,
			"active":false,
			"age":0.0,
			"col":Color("ff6218"),
			"life":24.0
		})

func build_pillars():
	# Direction-D Interactive Destructible Ancient Monolith Pillars (Ref #4 Bleak Faith dark weathered stone!)
	# Standing pillars shatter with real falling physics when Boss charges or Heavy/Tech skills hit them!
	var ruin_cap_mesh := build_slab_mesh(1.55,0.68,1.45)
	for p_i in PILLAR_COUNT:
		var root := joint(self,Vector3.ZERO)
		var base_mat := StandardMaterial3D.new()
		base_mat.albedo_color = Color("161c29")
		base_mat.roughness = 0.86
		base_mat.metallic = 0.14
		var shaft_mat := StandardMaterial3D.new()
		shaft_mat.albedo_color = Color("1d2638")
		shaft_mat.roughness = 0.82
		shaft_mat.metallic = 0.16
		shaft_mat.emission_enabled = true
		shaft_mat.emission = Color("ff7a22")
		shaft_mat.emission_energy_multiplier = 0.0
		var crack_mat := StandardMaterial3D.new()
		crack_mat.albedo_color = Color("ffb84d")
		crack_mat.emission_enabled = true
		crack_mat.emission = Color("ff6c1e")
		crack_mat.emission_energy_multiplier = 1.45

		# Permanent weathered octagonal stone pedestal with bronze band
		var base := joint(root,Vector3.ZERO)
		column(base,Vector3(0,0.42,0),1.05,1.26,0.84,"141a26",8)
		hoop(base,Vector3(0,0.80,0),1.08,0.055,"8b633c")

		# Falling upper monolithic column shaft with architectural collars & jagged broken temple crown!
		var pivot := joint(root,Vector3(0,0.85,0))
		var shaft := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.68
		sm.bottom_radius = 0.86
		sm.height = 4.55
		sm.radial_segments = 8
		shaft.mesh = sm
		shaft.position = Vector3(0,2.28,0)
		shaft.material_override = shaft_mat
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		pivot.add_child(shaft)
		# Carved stone collars along the weathered shaft (prevents plain smooth tube look!)
		for cy in [1.45,3.15]:
			var collar := MeshInstance3D.new()
			var clm := CylinderMesh.new()
			clm.top_radius = 0.86
			clm.bottom_radius = 0.90
			clm.height = 0.22
			clm.radial_segments = 8
			collar.mesh = clm
			collar.position = Vector3(0,cy,0)
			collar.material_override = base_mat
			pivot.add_child(collar)
		# Broken jagged ancient capital slab tilted organically on top
		var cap := MeshInstance3D.new()
		cap.mesh = ruin_cap_mesh
		cap.position = Vector3(0,4.55,0)
		cap.rotation = Vector3(0.14 * sin(float(p_i) * 2.3),float(p_i) * 1.1,0.18 * cos(float(p_i) * 1.9))
		cap.material_override = base_mat
		pivot.add_child(cap)
		var crack_ring := MeshInstance3D.new()
		var crm := TorusMesh.new()
		crm.inner_radius = 0.78
		crm.outer_radius = 0.94
		crack_ring.mesh = crm
		crack_ring.position = Vector3(0,0.22,0)
		crack_ring.material_override = crack_mat
		crack_ring.visible = false
		pivot.add_child(crack_ring)

		root.hide()
		pillars.append({
			"root":root,"pivot":pivot,"shaft":shaft,"crack":crack_ring,"mat":shaft_mat,"base_mat":base_mat,"crack_mat":crack_mat,
			"pos":Vector3.ZERO,"hp":2,"state":"off","fall_ang":0.0,"fall_vel":0.0,
			"fall_yaw":0.0,"bounced":false,"shake_t":0.0
		})

func setup_pillars(arena_r:float,enable:bool,map_theme:=0):
	pillars_active = enable and not reduced and arena_r > 13.0
	# Push destructible columns gracefully to 0.70 R so center combat & North Gate landmarks stay 100% clear!
	var ring_r := clampf(arena_r * 0.70,10.8,20.4)
	# Biome-native architectural materials so pillars blend organically into all 7 distinct worlds!
	var palette := [
		[Color("2d3852"),Color("1c253a"),Color("ffb448")], # 0: Eclipse Observatory Marble & Amber Gold
		[Color("7a1824"),Color("241c28"),Color("ff6a8e")], # 1: Sakura Shrine Vermilion & Rose Gold
		[Color("486492"),Color("1c2c4e"),Color("5cf0ff")], # 2: Astral Mirror Sapphire Marble & Cyan
		[Color("1c1926"),Color("110f18"),Color("ff3b88")], # 3: DMC5 Obsidian Crater & Magenta
		[Color("6a5e54"),Color("4a241c"),Color("ffbe54")], # 4: Maple Courtyard Warm Stone & Red Timber
		[Color("2d3d4e"),Color("182430"),Color("2ef4ff")], # 5: Split Planet Weathered Megalith & Teal
		[Color("8496b2"),Color("242c3e"),Color("66e4ff")]  # 6: Wukong Snow Summit Frost-Capped Slate
	]
	var pal:Array = palette[clampi(map_theme,0,palette.size() - 1)]
	for i in pillars.size():
		var p:Dictionary = pillars[i]
		var root:Node3D = p.root
		var pivot:Node3D = p.pivot
		var crack:Node3D = p.crack
		var mat:StandardMaterial3D = p.mat
		var bmat:StandardMaterial3D = p.base_mat
		var cmat:StandardMaterial3D = p.crack_mat
		if not pillars_active:
			p.state = "off"
			p.hp = 0
			root.hide()
			continue
		# Angles at 24, 62, 118, 156, 210, 330 deg -> completely clears North (270/-90) Boss Gate & South (90) Camera!
		var ang_list := [24.0,62.0,118.0,156.0,204.0,336.0]
		var ang := deg_to_rad(float(ang_list[i % ang_list.size()]))
		var pos := Vector3(cos(ang) * ring_r,0.0,sin(ang) * ring_r)
		p.pos = pos
		p.hp = 2
		p.state = "intact"
		p.fall_ang = 0.0
		p.fall_vel = 0.0
		p.fall_yaw = 0.0
		p.bounced = false
		p.shake_t = 0.0
		root.position = pos
		root.rotation = Vector3(0.0,ang,0.0)
		pivot.rotation = Vector3.ZERO
		pivot.position = Vector3(0,0.85,0)
		pivot.scale = Vector3.ONE
		pivot.show()
		crack.visible = false
		mat.albedo_color = pal[0]
		bmat.albedo_color = pal[1]
		cmat.albedo_color = pal[2]
		cmat.emission = pal[2]
		mat.emission = pal[2]
		mat.emission_energy_multiplier = 0.06
		root.show()

func intact_pillar_count() -> int:
	var c := 0
	for p in pillars:
		if String(p.state) in ["intact","cracked"]:
			c += 1
	return c

func hit_pillar_near(pos:Vector3,reach:float,impact_dir:Vector3,is_boss_charge:=false) -> Dictionary:
	if not pillars_active or reduced:
		return {"hit":false,"broken":false,"pos":Vector3.ZERO}
	var flat := Vector3(pos.x,0.0,pos.z)
	for p in pillars:
		if String(p.state) not in ["intact","cracked"]: continue
		var p_pos:Vector3 = p.pos
		if flat.distance_to(p_pos) <= reach:
			var dmg := 2 if is_boss_charge else 1
			p.hp = maxi(0,int(p.hp) - dmg)
			p.shake_t = 0.22
			var fdir := Vector3(impact_dir.x,0.0,impact_dir.z)
			if fdir.length_squared() < 0.01:
				fdir = (p_pos - flat)
				fdir.y = 0.0
			fdir = fdir.normalized() if fdir.length_squared() > 0.001 else Vector3.FORWARD
			if int(p.hp) <= 0:
				p.state = "falling"
				p.fall_ang = 0.04
				p.fall_vel = 1.65
				p.fall_yaw = atan2(fdir.x,fdir.z) - float((p.root as Node3D).rotation.y)
				p.bounced = false
				(p.crack as Node3D).visible = true
				(p.mat as StandardMaterial3D).emission = Color("ff661c")
				(p.mat as StandardMaterial3D).emission_energy_multiplier = 0.95
				spawn_debris(p_pos + Vector3.UP * 1.4,18,1.35)
				add_crater(p_pos,2.5,"earth",35.0)
				return {"hit":true,"broken":true,"pos":p_pos}
			else:
				p.state = "cracked"
				(p.crack as Node3D).visible = true
				(p.mat as StandardMaterial3D).emission = Color("ffaa33")
				(p.mat as StandardMaterial3D).emission_energy_multiplier = 0.55
				spawn_debris(p_pos + Vector3.UP * 1.2,8,0.92)
				return {"hit":true,"broken":false,"pos":p_pos}
	return {"hit":false,"broken":false,"pos":Vector3.ZERO}

func clear():
	cursor = 0
	scar_cursor = 0
	for s in slots:
		s.active = false
		s.age = 0.0
		s.root.hide()
	for sc in slash_scars:
		sc.active = false
		sc.age = 0.0
		(sc.node as MeshInstance3D).hide()
	for d_i in debris:
		d_i.age = -1.0
		d_i.node.hide()

func add_slash_scar(pos:Vector3,dir:Vector3,length:=3.8,elem:="fire",arena_r:=24.0):
	if reduced or slash_scars.is_empty(): return
	var flat := Vector3(pos.x,0.032,pos.z)
	var max_p := maxf(2.0,arena_r - 1.6)
	var flat_xz := Vector2(flat.x,flat.z)
	if flat_xz.length() > max_p:
		flat_xz = flat_xz.normalized() * max_p
		flat.x = flat_xz.x
		flat.z = flat_xz.y
	var d_xz := Vector2(dir.x,dir.z)
	if d_xz.length_squared() < 0.001:
		d_xz = Vector2(0.0,-1.0)
	var yaw := atan2(d_xz.x,d_xz.y)
	var sc:Dictionary = slash_scars[scar_cursor]
	scar_cursor = (scar_cursor + 1) % SCAR_POOL_SIZE
	sc.active = true
	sc.age = 0.0
	var base_c := Color("231d20")
	var em_c := Color("ff6218")
	var rough := 0.78
	var metal := 0.10
	var life_s := 3.4
	match elem:
		"fire","earth":
			base_c = Color("231d20"); em_c = Color("ff6218"); rough = 0.85; metal = 0.08; life_s = 3.4
		"ice","water":
			base_c = Color("62c8e8"); em_c = Color("4ef0ff"); rough = 0.14; metal = 0.22; life_s = 3.4
		"void","lightning","thunder":
			base_c = Color("1f182e"); em_c = Color("c454ff"); rough = 0.48; metal = 0.30; life_s = 3.4
		"light","solar":
			base_c = Color("3a3324"); em_c = Color("ffd452"); rough = 0.35; metal = 0.42; life_s = 3.4
		"wind","nature":
			base_c = Color("1f322a"); em_c = Color("4cf7a8"); rough = 0.52; metal = 0.15; life_s = 3.4
	sc.col = em_c
	sc.life = life_s
	var mat:StandardMaterial3D = sc.mat
	mat.albedo_color = Color(base_c.r,base_c.g,base_c.b,0.86)
	mat.emission = em_c
	mat.emission_energy_multiplier = 0.82
	mat.roughness = rough
	mat.metallic = metal
	var n:MeshInstance3D = sc.node
	n.position = flat
	n.rotation = Vector3(0.0,yaw,0.0)
	n.scale = Vector3(clampf(length * 0.15,0.45,0.95),1.0,clampf(length * 0.8,1.6,4.6))
	n.show()

func spawn_debris(pos:Vector3,count:=12,power:=1.0):
	if reduced: return
	for k in mini(count,DEBRIS_COUNT):
		var slot:Dictionary = debris[debris_cursor]
		debris_cursor = (debris_cursor+1)%DEBRIS_COUNT
		var ang := TAU*float(k)/float(maxi(1,count))+randf_range(-0.25,0.25)
		var spd := randf_range(3.6,8.8)*power
		slot.age = 0.0
		slot.max = randf_range(0.85,1.35)
		slot.sc = randf_range(0.35,0.85)*minf(1.2,power)
		slot.vel = Vector3(cos(ang)*spd,randf_range(5.8,12.2)*power,sin(ang)*spd)
		slot.spin = Vector3(randf_range(-10,10),randf_range(-10,10),randf_range(-10,10))
		var n:MeshInstance3D = slot.node
		n.position = Vector3(pos.x,0.18,pos.z)+Vector3(cos(ang)*0.6,0,sin(ang)*0.6)
		n.scale = Vector3.ONE*float(slot.sc)
		n.show()

func add_crater(pos:Vector3,rad:float,elem:="fire",arena_r:=24.0):
	if reduced: return
	var flat := Vector3(pos.x,0.0,pos.z)
	var max_p := maxf(2.0,arena_r-maxf(1.8,rad*0.75))
	if flat.length()>max_p:
		flat = flat.normalized()*max_p
	var s:Dictionary = slots[cursor]
	cursor = (cursor+1)%POOL_SIZE
	s.active = true
	s.age = 0.0
	s.rad = clampf(rad * 0.62,1.1,2.5)
	var root:Node3D = s.root
	root.position = flat
	root.rotation.y = randf()*TAU
	root.scale = Vector3(s.rad,1.0,s.rad)
	var rim:Node3D = s.rim
	rim.position.y = -0.35
	rim.scale = Vector3(1.0,0.2,1.0)

	var col := Color("ff5c18")
	var stone_c := Color("565e70")
	var stone_r := 0.72
	var stone_m := 0.26
	match elem:
		"fire","earth":
			col = Color("ff6218"); stone_c = Color("231d20"); stone_r = 0.86; stone_m = 0.12
		"ice","water":
			col = Color("4ef0ff"); stone_c = Color("527894"); stone_r = 0.14; stone_m = 0.22
		"void","lightning","thunder":
			col = Color("c454ff"); stone_c = Color("2c223e"); stone_r = 0.56; stone_m = 0.28
		"light","solar":
			col = Color("ffd452"); stone_c = Color("635e6b"); stone_r = 0.42; stone_m = 0.36
		"wind","nature":
			col = Color("4cf7a8"); stone_c = Color("3b5850"); stone_r = 0.62; stone_m = 0.18

	s.col = col
	s.mat.set_shader_parameter("glow_col",Vector3(col.r,col.g,col.b))
	s.mat.set_shader_parameter("heat",1.0)
	s.mat.set_shader_parameter("fade",1.0)
	s.mat.set_shader_parameter("seed_v",float(cursor)*2.73+flat.x*0.37)
	s.stone.albedo_color = stone_c
	s.stone.roughness = stone_r
	s.stone.metallic = stone_m
	s.stone.emission = col
	s.stone.emission_energy_multiplier = 0.04
	if s.has("vein_mat"):
		var vm:StandardMaterial3D = s.vein_mat
		vm.albedo_color = Color(col.r * 0.9,col.g * 0.9,col.b * 0.9,0.42)
	root.show()
	spawn_debris(flat,10,clampf(rad/2.5,0.8,1.35))

func advance(dt:float):
	for s in slots:
		if not s.active: continue
		if reduced:
			s.active = false
			s.root.hide()
			continue
		s.age = float(s.age)+dt
		if float(s.age) >= CRATER_HOLD + CRATER_FADE:
			s.active = false
			s.root.hide()
			continue
		var pop := smoothstep(0.0,0.16,float(s.age))
		var rim:Node3D = s.rim
		var sink := smoothstep(CRATER_HOLD,CRATER_HOLD + CRATER_FADE,float(s.age))
		rim.position.y = lerpf(-0.35,0.0,pop) - sink * 0.62
		var height_s := clampf(float(s.rad)*0.20,0.28,0.52)
		rim.scale = Vector3(1.0,lerpf(0.25,height_s,pop),1.0)
		var heat := clampf(1.0-float(s.age)/2.4,0.0,1.0)
		s.mat.set_shader_parameter("fade",1.0 - sink)
		s.mat.set_shader_parameter("heat",heat)
		s.stone.emission_energy_multiplier = 0.01+0.05*heat
		if s.has("vein_mat"):
			var vc:Color = s.col
			var vm:StandardMaterial3D = s.vein_mat
			vm.albedo_color = Color(vc.r * 1.15,vc.g * 1.15,vc.b * 1.15,0.55 * heat)
	for sc in slash_scars:
		if not sc.active: continue
		if reduced:
			sc.active = false
			(sc.node as MeshInstance3D).hide()
			continue
		sc.age = float(sc.age) + dt
		var life_v := float(sc.life)
		if float(sc.age) >= life_v:
			sc.active = false
			(sc.node as MeshInstance3D).hide()
			continue
		var cool := clampf(1.0 - float(sc.age) / life_v,0.0,1.0)
		var mat_sc:StandardMaterial3D = sc.mat
		mat_sc.albedo_color.a = 0.86 * smoothstep(0.0,0.28,cool)
		mat_sc.emission_energy_multiplier = 0.14 + 0.72 * cool * cool
	for d_i in debris:
		if float(d_i.age)<0.0: continue
		d_i.age = float(d_i.age)+dt
		if float(d_i.age)>=float(d_i.max) or reduced:
			d_i.age = -1.0
			d_i.node.hide()
			continue
		var v:Vector3 = d_i.vel
		v.y -= 24.0*dt
		var n:MeshInstance3D = d_i.node
		n.position += v*dt
		if n.position.y<0.12 and v.y<0.0:
			n.position.y = 0.12
			v.y = -v.y*0.36
			v.x *= 0.72
			v.z *= 0.72
		d_i.vel = v
		n.rotation += Vector3(d_i.spin)*dt
		var fade := 1.0-smoothstep(0.68,1.0,float(d_i.age)/float(d_i.max))
		n.scale = Vector3.ONE*(float(d_i.sc)*maxf(0.05,fade))
	for p in pillars:
		var st := String(p.state)
		if st == "off": continue
		var pivot:Node3D = p.pivot
		if float(p.shake_t) > 0.0 and st in ["intact","cracked"]:
			p.shake_t = maxf(0.0,float(p.shake_t) - dt)
			var sk := float(p.shake_t) * 0.25
			pivot.position = Vector3(sin(sk * 180.0) * sk,0.85,cos(sk * 150.0) * sk)
		elif st in ["intact","cracked"]:
			pivot.position = Vector3(0.0,0.85,0.0)
		elif st == "falling":
			p.fall_vel = float(p.fall_vel) + 9.2 * dt
			p.fall_ang = float(p.fall_ang) + float(p.fall_vel) * dt
			if float(p.fall_ang) >= 1.48:
				p.fall_ang = 1.48
				if not bool(p.bounced):
					p.bounced = true
					p.fall_vel = -float(p.fall_vel) * 0.22
					spawn_debris(Vector3(p.pos) + Vector3(sin(float(p.fall_yaw) + float((p.root as Node3D).rotation.y)),0.0,cos(float(p.fall_yaw) + float((p.root as Node3D).rotation.y))) * 2.6,12,1.1)
				else:
					p.state = "broken"
					p.fall_vel = 0.0
			pivot.rotation = Vector3(float(p.fall_ang),float(p.fall_yaw),0.0)
			pivot.position = Vector3(0.0,lerpf(0.85,0.62,clampf(float(p.fall_ang) / 1.48,0.0,1.0)),0.0)
			(p.mat as StandardMaterial3D).emission_energy_multiplier = maxf(0.08,float((p.mat as StandardMaterial3D).emission_energy_multiplier) - dt * 0.8)
