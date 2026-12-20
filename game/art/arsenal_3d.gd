extends "res://game/art/forge.gd"

# Sculpted 3D Anime Weapons (Greatsword, Astral Spear, Crescent War-Scythe) & Character Back-Crests.
# Attached directly to StarPose display sockets (local +Y aligns along the blade from grip to tip).

func build_greatsword(parent:Node3D) -> Node3D:
	var root := joint(parent,Vector3.ZERO)
	# Long wrapped two-handed obsidian hilt & pommel sun-ring
	column(root,Vector3(0,-0.16,0),0.036,0.040,0.58,"141428",8)
	for i in 4:
		column(root,Vector3(0,-0.34+i*0.13,0),0.044,0.044,0.025,"e5b165",8)
	hoop(root,Vector3(0,-0.48,0),0.085,0.022,"e5b165").rotation.x = PI*0.5
	shard(root,Vector3(0,-0.48,0),0.045,0.09,"+ff5938")
	# Colossal winged eclipse crossguard
	for s in [-1.0,1.0]:
		facet(root,Vector3.ZERO,[0,0.14,s*0.24,0.18,s*0.44,0.38,s*0.18,0.30,0,0.25],0.068,"e5b165")
		shard(root,Vector3(s*0.19,0.26,0),0.058,0.26,"232038").rotation.z = -s*0.52
	# Massive 2.26 m broadsword blade: silver-steel outer bevels, obsidian core plate & molten eclipse fuller
	facet(root,Vector3.ZERO,[-0.135,0.20,-0.185,0.62,-0.145,1.68,0.0,2.26,0.145,1.68,0.185,0.62,0.135,0.20],0.056,"d6e4f0")
	facet(root,Vector3.ZERO,[-0.078,0.23,-0.115,0.64,-0.082,1.62,0.0,2.14,0.082,1.62,0.115,0.64,0.078,0.23],0.070,"1c223b")
	facet(root,Vector3.ZERO,[0.0,0.28,-0.046,0.68,0.0,2.02,0.046,0.68],0.082,"+ff7b3a")
	hoop(root,Vector3(0,0.38,0),0.14,0.020,"e5b165").rotation.x = PI*0.5
	root.hide()
	return root

func build_spear(parent:Node3D) -> Node3D:
	var root := joint(parent,Vector3.ZERO)
	# 2.58 m gold-banded dark-ash polearm shaft
	column(root,Vector3(0,0.62,0),0.029,0.032,2.15,"19223a",8)
	for y_off in [-0.38,0.15,0.75,1.32,1.64]:
		column(root,Vector3(0,y_off,0),0.038,0.038,0.045,"e8b96e",8)
	shard(root,Vector3(0,-0.48,0),0.052,0.22,"e8b96e").rotation.z = PI
	# Astrolabe collar ring & twin crescent halberd wings
	hoop(root,Vector3(0,1.68,0),0.18,0.018,"e8b96e").rotation.x = PI*0.5
	for s in [-1.0,1.0]:
		facet(root,Vector3.ZERO,[0,1.58,s*0.26,1.72,s*0.34,1.98,s*0.14,1.82,0,1.74],0.036,"c8e2f8")
		shard(root,Vector3(s*0.16,1.62,0),0.036,0.32,"+5ef6ff").rotation.z = s*0.65
	# Long diamond star-crystal spearhead reaching y = 2.56 m
	facet(root,Vector3.ZERO,[-0.075,1.68,-0.105,1.94,0.0,2.56,0.105,1.94,0.075,1.68],0.048,"e2f2ff")
	facet(root,Vector3.ZERO,[0.0,1.72,-0.042,1.96,0.0,2.48,0.042,1.96],0.062,"+6ef7ff")
	root.hide()
	return root

func build_scythe(parent:Node3D) -> Node3D:
	var root := joint(parent,Vector3.ZERO)
	# Curved dark-violet & gold war-scythe pole
	column(root,Vector3(0,0.42,0),0.032,0.035,1.72,"1b1530",8)
	column(root,Vector3(0,1.26,0.06),0.036,0.033,0.48,"291d45",8).rotation.x = 0.24
	for y_off in [-0.32,0.28,0.92,1.38]:
		column(root,Vector3(0,y_off,0),0.042,0.042,0.04,"dfb068",8)
	# Eye-of-eclipse scythe socket at y = 1.54 m
	hoop(root,Vector3(0,1.54,0.08),0.16,0.024,"dfb068").rotation.y = PI*0.5
	shard(root,Vector3(0,1.54,0.08),0.08,0.22,"+d46bff")
	# Sweeping 1.32 m crescent reaper blade curving forward (-Z) and up (+Y)
	var blade := joint(root,Vector3(0,1.56,0.06))
	facet(blade,Vector3.ZERO,[
		0.0,-0.08, 0.0,0.22, -0.32,0.42, -0.78,0.40, -1.24,0.12, -1.46,-0.28,
		-1.12,-0.04, -0.68,0.16, -0.26,0.14
	],0.044,"d8d4f2")
	facet(blade,Vector3.ZERO,[
		-0.08,0.16, -0.36,0.34, -0.82,0.32, -1.32,-0.06, -0.96,0.05, -0.44,0.18
	],0.056,"+cf6eff")
	blade.rotation.y = PI*0.5
	root.hide()
	return root

func build_staff(parent:Node3D) -> Node3D:
	# Weapon 5: Thiết Bổng Hỏa Lưu — 2.46 m Twin-Ended Blazing Molten-Tip Quarterstaff (Ảnh 6 Inspiration!)
	var root := joint(parent,Vector3.ZERO)
	column(root,Vector3(0,0.34,0),0.036,0.036,1.62,"1d1928",10)
	for ring_y in [-0.36,0.0,0.42,0.84,1.12]:
		column(root,Vector3(0,ring_y,0),0.045,0.045,0.042,"e6b15c",10)
	# Twin Blazing Molten-Lava Ember Caps at BOTH ends (y = -0.58..-0.92 and y = 1.18..1.88)
	for end_i in 2:
		var dir_s := 1.0 if end_i==0 else -1.0
		var base_y := 1.18 if end_i==0 else -0.50
		var len_h := 0.68 if end_i==0 else 0.44
		hoop(root,Vector3(0,base_y,0),0.072,0.018,"f0bc68").rotation.x = PI*0.5
		column(root,Vector3(0,base_y+dir_s*len_h*0.5,0),0.052,0.058,len_h,"+ff6a1e",10)
		for cr in 3:
			var ry := base_y+dir_s*(0.14+cr*0.16)
			hoop(root,Vector3(0,ry,0),0.062,0.012,"3b1a14").rotation = Vector3(PI*0.5+0.18*cr,0.3*cr,0)
		shard(root,Vector3(0,base_y+dir_s*(len_h+0.08),0),0.054,0.16,"+ffb238")
	root.hide()
	return root

func build_chakram(parent:Node3D) -> Node3D:
	# Weapon 6: Nguyệt Luân Tinh Không — 1.16 m Sculpted Bladed Celestial Ring-Glaive
	var root := joint(parent,Vector3.ZERO)
	var wheel := joint(root,Vector3(0,0.62,0))
	wheel.name = "Wheel"
	hoop(wheel,Vector3.ZERO,0.54,0.036,"d8e8f8").rotation.y = PI*0.5
	hoop(wheel,Vector3.ZERO,0.44,0.022,"e8b662").rotation.y = PI*0.5
	hoop(wheel,Vector3.ZERO,0.20,0.018,"+5cf6ff").rotation.y = PI*0.5
	shard(wheel,Vector3.ZERO,0.085,0.22,"+75f8ff")
	for i in 8:
		var ang := TAU*float(i)/8.0
		var tooth := joint(wheel,Vector3(0,sin(ang)*0.56,cos(ang)*0.56))
		tooth.rotation.x = -ang
		shard(tooth,Vector3(0,0.12,0),0.048,0.24 if i%2==0 else 0.16,"+54f5ff" if i%2==0 else "f0c26e")
	root.hide()
	return root

func build_back_crests(crown_joint:Node3D) -> Array[Node3D]:
	# Five toggleable 3D back-halos for Ronin (1), Valkyrie (2), Phantom (3), Frostmoon (4), Sovereign (5)
	var out:Array[Node3D] = []
	# 1. Crimson Ronin Spiked Blood-Eclipse Halo
	var ronin := joint(crown_joint,Vector3(0,-0.12,0.08))
	hoop(ronin,Vector3.ZERO,0.42,0.016,"c92a38").rotation.x = PI*0.5
	for i in 8:
		var sp := joint(ronin,Vector3.ZERO)
		sp.rotation.z = TAU*float(i)/8.0
		shard(sp,Vector3(0,0.45,0),0.032,0.16 if i%2==0 else 0.10,"+ff3b52")
	ronin.hide()
	out.append(ronin)

	# 2. Astral Valkyrie Golden Seraph Pinions
	var valk := joint(crown_joint,Vector3(0,-0.26,0.10))
	for s in [-1.0,1.0]:
		for k in 3:
			var w := joint(valk,Vector3(s*(0.16+k*0.09),0.04-k*0.04,0.03*k))
			w.rotation.z = -s*(0.52+k*0.26)
			shard(w,Vector3(0,0.34,0),0.046,0.58-k*0.10,"+ffd875" if k==0 else "f5e4b8")
	valk.hide()
	out.append(valk)

	# 3. Void Phantom 4-Point Abyssal Star Crest
	var phan := joint(crown_joint,Vector3(0,-0.14,0.09))
	for i in 4:
		var ray := joint(phan,Vector3.ZERO)
		ray.rotation.z = PI*0.25+TAU*float(i)/4.0
		shard(ray,Vector3(0,0.36,0),0.042,0.38,"+c96bff")
	hoop(phan,Vector3.ZERO,0.34,0.012,"8a5cf5").rotation.x = PI*0.5
	phan.hide()
	out.append(phan)

	# 4. Frostmoon 6-Point Crystalline Snowflake-Moon Halo (Ảnh 5 Jingliu Inspiration)
	var frost := joint(crown_joint,Vector3(0,-0.14,0.09))
	hoop(frost,Vector3.ZERO,0.44,0.014,"+6ef7ff").rotation.x = PI*0.5
	for i in 6:
		var ic := joint(frost,Vector3.ZERO)
		ic.rotation.z = TAU*float(i)/6.0
		shard(ic,Vector3(0,0.44,0),0.036,0.26,"+8cfaff")
	frost.hide()
	out.append(frost)

	# 5. Blazing Sovereign 8-Ray Volcanic Sun-Wheel (Ảnh 6 Inspiration)
	var sov := joint(crown_joint,Vector3(0,-0.15,0.09))
	hoop(sov,Vector3.ZERO,0.45,0.020,"f2b652").rotation.x = PI*0.5
	for i in 8:
		var fl := joint(sov,Vector3.ZERO)
		fl.rotation.z = TAU*float(i)/8.0
		shard(fl,Vector3(0,0.48,0),0.038,0.22 if i%2==0 else 0.14,"+ff7324")
	sov.hide()
	out.append(sov)

	# 6. Thiên Dực (Seraph) — 6 Permanent Radiant Archangel Starlight Wings!
	var seraph := joint(crown_joint,Vector3(0,-0.22,0.12))
	for s in [-1.0,1.0]:
		var s_f:float = float(s)
		for tier in 3:
			var wing_p := joint(seraph,Vector3(s_f*(0.14+tier*0.08),0.12-tier*0.14,0.04*tier))
			wing_p.rotation = Vector3(0.14,-s_f*0.18,-s_f*(0.42+tier*0.36))
			shard(wing_p,Vector3(0,0.48,0),0.062-tier*0.008,0.92-tier*0.12,"+7df9ff" if tier%2==0 else "+ffe58f")
			shard(wing_p,Vector3(s_f*0.08,0.34,0.02),0.038,0.62-tier*0.08,"fff6dc")
	hoop(seraph,Vector3(0,0.28,-0.04),0.26,0.014,"+ffe885")
	seraph.hide()
	out.append(seraph)

	# 7. Ma Hoàng (Abyssal Demon Monarch) — Twin Giant Crimson-Obsidian X-Winged Demon Pinion-Blades!
	var monarch := joint(crown_joint,Vector3(0,-0.20,0.13))
	for s in [-1.0,1.0]:
		var s_m:float = float(s)
		for tier in 2:
			var dw := joint(monarch,Vector3(s_m*(0.18+tier*0.10),0.08-tier*0.16,0.05))
			dw.rotation = Vector3(0.18,-s_m*0.24,-s_m*(0.56+tier*0.48))
			facet(dw,Vector3.ZERO,[-0.08,0,0.08,0,0.14,0.55,0.0,1.05-tier*0.18,-0.10,0.48],0.036,"1a0c18")
			shard(dw,Vector3(0,0.48,0),0.042,0.86-tier*0.15,"+ff1e4d")
	monarch.hide()
	out.append(monarch)
	return out

func _build_curved_feather_mesh(width:float,length:float,sweep_x:float,arch_z:float) -> ArrayMesh:
	# Wave-14 Polish: Curved organic anime pinion feather with central quill ridge (zero stiff triangle needles!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 5
	var rows:Array = []
	for i in range(segs + 1):
		var u := float(i) / float(segs)
		var profile := maxf(0.06,sin(pow(u,0.72) * PI))
		var hw := width * 0.5 * profile
		var cx := sweep_x * u * u
		var cy := length * u
		var cz := arch_z * sin(u * PI * 0.85)
		var ridge := 0.014 * profile
		rows.append([
			Vector3(cx - hw,cy,cz),
			Vector3(cx,cy,cz + ridge),
			Vector3(cx + hw,cy,cz)
		])
	for i in segs:
		var r0:Array = rows[i]
		var r1:Array = rows[i + 1]
		for k in 2:
			st.add_vertex(r0[k]); st.add_vertex(r0[k + 1]); st.add_vertex(r1[k + 1])
			st.add_vertex(r0[k]); st.add_vertex(r1[k + 1]); st.add_vertex(r1[k])
			# Double-sided back faces for clean alpha/outline-free wing silhouette from both front & rear
			st.add_vertex(r0[k]); st.add_vertex(r1[k + 1]); st.add_vertex(r0[k + 1])
			st.add_vertex(r0[k]); st.add_vertex(r1[k]); st.add_vertex(r1[k + 1])
	st.generate_normals()
	return st.commit()

func build_flight_wings(spine_joint:Node3D) -> Node3D:
	# Wave-14 Polish: 7 layered arched organic anime pinion feathers per side (4 sweeping primaries + 3 secondary coverts!)
	var root := joint(spine_joint,Vector3(0,0.20,0.16))
	for s in [-1.0,1.0]:
		var s_gn:float = float(s)
		var side_wing := joint(root,Vector3(s_gn*0.11,0,0))
		side_wing.name = "WingR" if s_gn>0 else "WingL"
		# Slender curved metallic wing-arch bar
		var q_bar := column(side_wing,Vector3(s_gn*0.26,0.08,0.02),0.016,0.008,0.56,"d4c298",6)
		q_bar.rotation = Vector3(0.10,-s_gn*0.18,-s_gn*1.16)
		# 4 sweeping primary pinion feathers + 3 shorter layered covert feathers below
		for f_i in 7:
			var is_prim:bool = f_i < 4
			var k_i:int = f_i if is_prim else (f_i - 4)
			var off_x := s_gn * ((0.12 + float(k_i) * 0.115) if is_prim else (0.11 + float(k_i) * 0.105))
			var off_y := (0.12 - float(k_i) * 0.042) if is_prim else (-0.02 - float(k_i) * 0.055)
			var off_z := (0.012 * float(k_i)) if is_prim else (0.036 + 0.010 * float(k_i))
			var fw := (0.135 - float(k_i) * 0.010) if is_prim else (0.120 - float(k_i) * 0.008)
			var fl := (1.02 - float(k_i) * 0.10) if is_prim else (0.64 - float(k_i) * 0.09)
			var sweep := s_gn * ((0.18 + float(k_i) * 0.05) if is_prim else (0.11 + float(k_i) * 0.03))
			var arch := 0.14 if is_prim else 0.09
			var feather := joint(side_wing,Vector3(off_x,off_y,off_z))
			feather.rotation = Vector3(0.10 if is_prim else 0.16,-s_gn*(0.12+0.04*float(k_i)),-s_gn*((0.44+float(k_i)*0.22) if is_prim else (0.72+float(k_i)*0.24)))
			var f_mi := MeshInstance3D.new()
			f_mi.mesh = _build_curved_feather_mesh(fw,fl,sweep,arch)
			var f_mat := StandardMaterial3D.new()
			var hex_c := "+7ceeff" if f_i%2==0 else "+ffe08a"
			var col_f := Color(hex_c.substr(1))
			f_mat.albedo_color = col_f
			f_mat.emission_enabled = true
			f_mat.emission = col_f
			f_mat.emission_energy_multiplier = 1.05
			f_mat.roughness = 0.28
			f_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			f_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			f_mi.material_override = f_mat
			f_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			feather.add_child(f_mi)
	root.hide()
	return root

func build_shogun_regalia(head_joint:Node3D,spine_joint:Node3D,grip_joint:Node3D) -> Array[Node3D]:
	# 1. Samurai Kabuto Crescent Blood-Moon Horn Crest
	var helm_crest := joint(head_joint,Vector3(0,0.18,-0.17))
	for s in [-1.0,1.0]:
		var horn := joint(helm_crest,Vector3(s*0.06,0.02,0))
		horn.rotation.z = -s*0.62
		facet(horn,Vector3.ZERO,[-0.04,0.0,0.04,0.0,0.07,0.26,0.0,0.52,-0.05,0.24],0.032,"f0b95e")
		shard(horn,Vector3(0,0.22,-0.02),0.022,0.34,"+ff2b4a")
	shard(helm_crest,Vector3(0,0.06,-0.03),0.065,0.18,"+ff2b4a")
	helm_crest.hide()

	# 2. Twin Samurai Sashimono Back War-Banners
	var banners := joint(spine_joint,Vector3(0,0.42,0.22))
	for s in [-1.0,1.0]:
		var pole := column(banners,Vector3(s*0.22,0.48,0.06),0.018,0.022,1.25,"d8a456",6)
		pole.rotation.z = -s*0.16
		var flag := block(banners,Vector3(s*0.32,0.68,0.16),Vector3(0.28,0.72,0.025),"7a1022")
		flag.rotation.z = -s*0.16
		shard(banners,Vector3(s*0.32,0.68,0.18),0.065,0.28,"+ff3855").rotation.z = -s*0.16
	banners.hide()

	# 3. 2.48 m Glowing Crimson Odachi Great-Katana
	var odachi := joint(grip_joint,Vector3.ZERO)
	column(odachi,Vector3(0,-0.14,0),0.035,0.035,0.56,"180e1c",8)
	hoop(odachi,Vector3(0,0.16,0),0.14,0.022,"e6b05c").rotation.x = PI*0.5
	facet(odachi,Vector3.ZERO,[-0.052,0.18,-0.088,0.85,-0.045,1.88,0.06,2.48,0.035,1.82,0.015,0.82,0.032,0.18],0.038,"e8dce4")
	facet(odachi,Vector3.ZERO,[-0.018,0.22,-0.038,0.88,0.04,2.38,0.012,0.86],0.048,"+ff2948")
	odachi.hide()
	return [helm_crest,banners,odachi]

func build_construct_regalia(head_joint:Node3D,spine_joint:Node3D,grip_r:Node3D,hand_l:Node3D) -> Array[Node3D]:
	# Boss 7: Kim Giáp Thần Cơ — Golden Tacet Construct Mecha-Titan (Reference Video Boss Surpassed!)
	# 1. Angular Golden Winged Mecha Crown & Glowing Amber Core Visor
	var visor := joint(head_joint,Vector3(0,0.08,-0.15))
	for s in [-1.0,1.0]:
		var ear := facet(visor,Vector3.ZERO,[0,0,s*0.14,0.06,s*0.42,0.28,s*0.18,0.22],0.042,"f0c46c")
		ear.rotation.y = -s*0.22
	shard(visor,Vector3(0,0.04,-0.05),0.085,0.22,"+ffd454")
	visor.hide()

	# 2. Four Giant Angular Golden Wing-Thruster Pauldrons & Floating Reactor Ring
	var wings := joint(spine_joint,Vector3(0,0.44,0.16))
	hoop(wings,Vector3(0,0.06,0.10),0.56,0.032,"+ffd25e").rotation.x = PI*0.5
	shard(wings,Vector3(0,0.08,-0.24),0.14,0.34,"+ffe066")
	for s in [-1.0,1.0]:
		for tier in 2:
			var fin := joint(wings,Vector3(s*(0.30+tier*0.14),0.18-tier*0.16,0.06))
			fin.rotation = Vector3(0.15,-s*0.24,-s*(0.58+tier*0.36))
			facet(fin,Vector3.ZERO,[-0.12,0.0,0.12,0.0,0.18,0.68,0.0,1.18-tier*0.22,-0.14,0.56],0.055,"e8be6b")
			shard(fin,Vector3(0,0.52,0),0.045,0.68,"1a1d2e")
	wings.hide()

	# 3. Right Giant Golden-Obsidian Clawed Mech-Gauntlet + Energy Halberd Blade
	var claw_r := joint(grip_r,Vector3.ZERO)
	block(claw_r,Vector3(0,0.10,0),Vector3(0.32,0.38,0.34),"1c2033")
	block(claw_r,Vector3(0,0.12,0.06),Vector3(0.36,0.30,0.22),"ebc16a")
	for f_i in range(-1,2):
		var talon := shard(claw_r,Vector3(float(f_i)*0.10,0.48,0.04),0.056,0.52,"f2cc78")
		talon.rotation.x = -0.18
	facet(claw_r,Vector3.ZERO,[-0.08,0.25,-0.12,0.92,0.0,2.15,0.12,0.92,0.08,0.25],0.052,"+ffd966")
	claw_r.hide()

	# 4. Left Giant Floating Golden-Obsidian Clawed Mech-Gauntlet
	var claw_l := joint(hand_l,Vector3.ZERO)
	block(claw_l,Vector3(0,0.06,0),Vector3(0.32,0.38,0.34),"1c2033")
	block(claw_l,Vector3(0,0.08,0.06),Vector3(0.36,0.30,0.22),"ebc16a")
	for f_i in range(-1,2):
		shard(claw_l,Vector3(float(f_i)*0.10,0.42,0.04),0.054,0.46,"+ffd463")
	claw_l.hide()
	return [visor,wings,claw_r,claw_l]

func build_anime_streamers(head_joint:Node3D,spine_joint:Node3D) -> Array[Node3D]:
	# Articulated 3-segment 3D Anime Flowing Hair Twin-Locks & Astral Silk Shoulder Ribbons!
	var chains:Array[Node3D] = []
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var h0 := joint(head_joint,Vector3(sf*0.125,0.04,0.13))
		shard(h0,Vector3(0,-0.17,0.02),0.044,0.36,"dfe9ff").rotation.x = PI
		var h1 := joint(h0,Vector3(sf*0.015,-0.32,0.03))
		shard(h1,Vector3(0,-0.16,0.01),0.035,0.34,"c8dcff").rotation.x = PI
		var h2 := joint(h1,Vector3(0,-0.30,0.02))
		shard(h2,Vector3(0,-0.14,0.01),0.024,0.30,"+74f2ff").rotation.x = PI
		chains.append(h0)
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var r0 := joint(spine_joint,Vector3(sf*0.165,0.46,0.12))
		facet(r0,Vector3.ZERO,[-0.038,0,0.038,0,0.048,-0.42,0,-0.48,-0.048,-0.42],0.008,"1b3d63")
		var r1 := joint(r0,Vector3(sf*0.02,-0.44,0.03))
		facet(r1,Vector3.ZERO,[-0.042,0,0.042,0,0.052,-0.44,0,-0.52,-0.052,-0.44],0.007,"255685")
		var r2 := joint(r1,Vector3(0,-0.46,0.02))
		facet(r2,Vector3.ZERO,[-0.036,0,0.036,0,0.028,-0.36,0,-0.48,-0.028,-0.36],0.006,"+6eeeff")
		chains.append(r0)
	return chains

func build_kitsune_regalia(head_joint:Node3D,spine_joint:Node3D,grip_r:Node3D) -> Array[Node3D]:
	# Boss 10: Ảnh Vũ Linh Hồ (0.86x Petite Cyber-Fox Nine-Tailed Anime Assassin!)
	var ears := joint(head_joint,Vector3(0,0.15,-0.04))
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var ear := joint(ears,Vector3(sf*0.11,0.03,0))
		ear.rotation = Vector3(-0.18,0,-sf*0.32)
		shard(ear,Vector3(0,0.16,0),0.068,0.34,"f7e8ff")
		shard(ear,Vector3(0,0.15,-0.02),0.036,0.24,"+ff4fd8")
	ears.hide()
	var tails := joint(spine_joint,Vector3(0,0.10,0.17))
	tails.name = "FoxTails"
	for i in 9:
		var ang := lerpf(-1.22,1.22,float(i)/8.0)
		var t_piv := joint(tails,Vector3(sin(ang)*0.12,0.04+0.05*cos(ang*1.5),0.04))
		t_piv.rotation = Vector3(0.48+0.14*absf(ang),ang*0.45,-ang*0.82)
		shard(t_piv,Vector3(0,0.44,0),0.072,0.92,"2a143d")
		shard(t_piv,Vector3(0,0.62,0),0.048,0.68,"+ff54e8" if i%2==0 else "+57f7ff")
	tails.hide()
	var dagger := joint(grip_r,Vector3.ZERO)
	column(dagger,Vector3.ZERO,0.028,0.028,0.34,"1a1029")
	facet(dagger,Vector3.ZERO,[-0.045,0.14,-0.085,0.48,0.06,1.32,0.075,0.44,0.04,0.14],0.028,"+ff54e8")
	dagger.hide()
	return [ears,tails,dagger]

func build_duelist_regalia(head_joint:Node3D,spine_joint:Node3D,grip_r:Node3D,hand_l:Node3D) -> Array[Node3D]:
	# Boss 11: Song Tuyệt Kiếm Cơ (0.94x Lithe Twin-Blade Valkyrie Rival!)
	var tiara := joint(head_joint,Vector3(0,0.14,-0.14))
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var w := joint(tiara,Vector3(sf*0.13,0.02,0.08))
		w.rotation = Vector3(0.32,sf*0.35,-sf*0.48)
		shard(w,Vector3(0,0.18,0),0.038,0.38,"+7df9ff")
	shard(tiara,Vector3(0,0.06,-0.04),0.044,0.18,"+ffd978")
	tiara.hide()
	var cape := joint(spine_joint,Vector3(0,0.42,0.16))
	for s in [-1.0,1.0]:
		var sf:float = float(s)
		var st := joint(cape,Vector3(sf*0.18,0,0))
		st.rotation = Vector3(0.28,0,-sf*0.26)
		facet(st,Vector3.ZERO,[-0.05,0,0.05,0,0.08,-0.95,0,-1.28,-0.08,-0.95],0.008,"+5ceeff" if s<0 else "+ff66a3")
	cape.hide()
	var rap_r := joint(grip_r,Vector3.ZERO)
	hoop(rap_r,Vector3(0,0.18,0),0.13,0.016,"f5d27a")
	shard(rap_r,Vector3(0,0.92,0),0.034,1.52,"+78f7ff")
	rap_r.hide()
	var rap_l := joint(hand_l,Vector3.ZERO)
	hoop(rap_l,Vector3(0,0.14,0),0.12,0.015,"f5d27a")
	shard(rap_l,Vector3(0,0.82,0),0.032,1.36,"+ff66a3")
	rap_l.hide()
	return [tiara,cape,rap_r,rap_l]

func build_titan_regalia(head_joint:Node3D,spine_joint:Node3D,grip_r:Node3D) -> Array[Node3D]:
	# Boss 12: Thái Cổ Nhật Thực Thần Vương (2.22x Towering Cosmic Eclipse God-Titan!)
	var crown := joint(head_joint,Vector3(0,0.20,-0.06))
	hoop(crown,Vector3(0,0.12,0.06),0.32,0.022,"f5c869")
	for i in range(-2,3):
		var sp := joint(crown,Vector3(float(i)*0.075,0.06,-0.06))
		sp.rotation.z = -float(i)*0.24
		shard(sp,Vector3(0,0.22,0),0.042,0.44-absf(float(i))*0.06,"+ffb84d" if i==0 else "f2c977")
	crown.hide()
	var wheel := joint(spine_joint,Vector3(0,0.46,0.26))
	wheel.name = "TitanWheel"
	hoop(wheel,Vector3.ZERO,0.96,0.034,"ebc067").rotation.x = PI*0.5
	hoop(wheel,Vector3.ZERO,0.68,0.022,"+ff5c2b").rotation.x = PI*0.5
	for i in 8:
		var ray := joint(wheel,Vector3.ZERO)
		ray.rotation.z = TAU*float(i)/8.0
		shard(ray,Vector3(0,1.08,0),0.064,0.42 if i%2==0 else 0.26,"+ffd269" if i%2==0 else "+ff4929")
	wheel.hide()
	var halberd := joint(grip_r,Vector3.ZERO)
	column(halberd,Vector3(0,0.72,0),0.042,0.046,2.15,"1a1626")
	facet(halberd,Vector3(0,1.42,0),[0.04,0.0,0.44,0.28,0.52,0.76,0.16,0.54,0.04,0.34],0.046,"f0c36a")
	facet(halberd,Vector3(0,1.42,0),[-0.04,0.0,-0.34,0.22,-0.38,0.58,-0.12,0.44,-0.04,0.28],0.042,"+ff5529")
	shard(halberd,Vector3(0,2.12,0),0.068,0.68,"+ffd873")
	halberd.hide()
	return [crown,wheel,halberd]


