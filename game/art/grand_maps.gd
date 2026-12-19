extends "res://game/art/forge.gd"

# Three monumental 3D Anime battle arenas (baked per sector for <15 draw calls total):
# 1. Đình Huyết Anh Đào (Blood-Moon Sakura Shrine — Torii gates, sakura cliffs & lanterns)
# 2. Tháp Tinh Cầu Vô Cực (Astral Celestial Spire — giant rotating armillary rings & star obelisks)
# 3. Vực Hắc Lôi Cổ Thành (Abyssal Thunder Citadel — shattered basalt bastions, chains & lightning rods)

static func bake_group(stage,sector:Node3D):
	stage.bake_sector(sector)

func build_shrine(stage) -> Node3D:
	var root := joint(stage,Vector3.ZERO)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4401
	for i in 8:
		var sector := joint(root,Vector3.ZERO)
		sector.rotation.y = PI+0.3927+TAU*float(i)/8.0
		var z := 21.5+(i%2)*2.4
		var gate := joint(sector,Vector3(0,0,z))
		# Monumental Vermilion & Gold Torii Gate
		for s in [-1.0,1.0]:
			column(gate,Vector3(s*3.4,-1.2,0),0.68,0.78,2.6,"171826",8)
			column(gate,Vector3(s*3.4,4.2,0),0.46,0.56,8.4,"b92624",12)
			column(gate,Vector3(s*3.4,8.3,0),0.54,0.50,0.42,"d7a158",12)
			# Hanging shrine lantern
			column(gate,Vector3(s*2.15,6.55,0),0.26,0.22,0.58,"241926",6)
			shard(gate,Vector3(s*2.15,6.52,-0.16),0.14,0.38,"+ff9e44")
		# Lower tie beam (Nuki) & curved upper lintel (Kasagi)
		block(gate,Vector3(0,6.9,0),Vector3(8.6,0.46,0.48),"9e1e20")
		block(gate,Vector3(0,8.55,0),Vector3(9.8,0.58,0.76),"c92b27")
		block(gate,Vector3(0,8.92,0),Vector3(10.6,0.26,0.92),"181a2c")
		for s in [-1.0,1.0]:
			var wing := block(gate,Vector3(s*5.5,9.12,0),Vector3(1.5,0.28,0.88),"181a2c")
			wing.rotation.z = s*0.22
			block(gate,Vector3(s*5.4,8.82,0),Vector3(1.4,0.34,0.72),"d8a25a").rotation.z = s*0.22
		shard(gate,Vector3(0,7.72,-0.28),0.36,1.15,"d8a25a")
		# Blossoming Sakura tree cliff island beside each gate
		var cliff := joint(sector,Vector3(6.8,-1.8,z+4.5))
		column(cliff,Vector3(0,-2.6,0),0.4,3.4,6.2,"1c1d30",7)
		column(cliff,Vector3(0,0.4,0),3.3,3.5,0.55,"3a2838",7)
		var trunk := column(cliff,Vector3(0,2.4,0),0.36,0.62,3.8,"2d1b28",7)
		trunk.rotation.z = 0.18
		for b_i in 5:
			var ang := TAU*float(b_i)/5.0
			var crown_pos := Vector3(cos(ang)*1.7,4.2+0.45*(b_i%2),sin(ang)*1.5)
			column(cliff,crown_pos,1.55,1.85,1.15,"e85a8b" if b_i%2==0 else "f58cb2",7)
			column(cliff,crown_pos+Vector3(0,0.55,0),1.05,1.45,0.72,"ffb8d2",7)
		bake_group(stage,sector)
	return root

func build_spire(stage) -> Node3D:
	var root := joint(stage,Vector3.ZERO)
	# 12 Floating Astral Obelisks & Sapphire Prisms around the perimeter
	for i in 12:
		var sector := joint(root,Vector3.ZERO)
		sector.rotation.y = TAU*float(i)/12.0
		var z := 22.0+(i%3)*3.2
		var y := 2.4+1.8*sin(float(i)*1.7)
		var obelisk := joint(sector,Vector3(0,y,z))
		shard(obelisk,Vector3.ZERO,1.35,7.8 if i%2==0 else 5.6,"182c52")
		shard(obelisk,Vector3(0,0.5,-0.45),0.82,4.4,"38699e")
		shard(obelisk,Vector3(0,0.6,-0.92),0.26,2.8,"+6cf4ff")
		hoop(obelisk,Vector3(0,1.2,0),2.25,0.09,"dfb06a").rotation = Vector3(1.12,0.35,0)
		hoop(obelisk,Vector3(0,-0.8,0),1.65,0.06,"56a8c8").rotation = Vector3(0.68,-0.42,0)
		bake_group(stage,sector)
	# 3 Giant Rotating Golden Armillary Rings (kept unbaked as 3 clean torus draw calls so they rotate live!)
	var armillary := joint(root,Vector3.ZERO)
	armillary.name = "Armillary"
	for r_i in 3:
		var ring := hoop(armillary,Vector3(0,2.5,0),28.5+r_i*3.4,0.22-r_i*0.03,"d9a85c" if r_i!=1 else "5ec2e6")
		ring.rotation = Vector3(0.52+r_i*0.44,r_i*0.85,0.28*r_i)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root

func build_citadel(stage) -> Node3D:
	var root := joint(stage,Vector3.ZERO)
	for i in 8:
		var sector := joint(root,Vector3.ZERO)
		sector.rotation.y = 0.22+TAU*float(i)/8.0
		var z := 23.5+(i%2)*3.0
		var tower := joint(sector,Vector3(0,-3.5,z))
		var h := 15.5 if i%2==0 else 12.2
		# Shattered Dark Basalt Citadel Bastion
		column(tower,Vector3(0,h*0.5,0),2.2,3.4,h,"171628",6)
		column(tower,Vector3(0,h+0.4,0),2.65,2.35,0.85,"2b2540",6)
		for c_i in 4:
			var ca := TAU*float(c_i)/4.0
			shard(tower,Vector3(cos(ca)*2.1,h+1.6,sin(ca)*2.1),0.48,2.2,"241f38")
		# Violet-Gold Lightning Rod Spire & Glowing Core Slit
		column(tower,Vector3(0,h+3.2,0),0.12,0.42,5.6,"bfa065",6)
		shard(tower,Vector3(0,h+5.8,0),0.28,1.35,"+c97aff")
		shard(tower,Vector3(0,h*0.62,-2.35),0.18,h*0.44,"+b66eff")
		# Giant Broken Titan Chain Links angling down toward the abyss
		var chain := joint(sector,Vector3(4.2,h*0.48,z-1.5))
		chain.rotation = Vector3(0.48,0.25,-0.62)
		for lk in 5:
			var link := hoop(chain,Vector3(0,-lk*1.55,0),0.95,0.19,"2d2a3e")
			link.rotation.y = (PI*0.5) if lk%2==1 else 0.0
		bake_group(stage,sector)
	return root

func build_maple_sanctuary(stage) -> Node3D:
	# Map 7 (theme=4): Thánh Địa Phong Đỏ (Sunlit Scarlet-Maple Courtyard — inspired by & surpassing reference video)
	var root := joint(stage,Vector3.ZERO)
	for i in 8:
		var sector := joint(root,Vector3.ZERO)
		sector.rotation.y = 0.18+TAU*float(i)/8.0
		var z := 23.2+(i%2)*1.8
		# Sunlit Sacred Stone Pavilion Archway with Shimenawa rope & white Shide paper streamers
		var arch := joint(sector,Vector3(0,0,z))
		for s in [-1.0,1.0]:
			column(arch,Vector3(s*3.6,-1.0,0),0.72,0.82,2.4,"3a4052",8)
			column(arch,Vector3(s*3.6,3.8,0),0.48,0.56,7.6,"7c8294",10)
			column(arch,Vector3(s*3.6,7.7,0),0.62,0.54,0.46,"c99b52",10)
			# Stone courtyard lantern (Ishidoro) & crimson banner
			var lx:float = float(s)*5.1
			column(arch,Vector3(lx,0.9, -0.6),0.22,0.30,1.8,"6d7386",6)
			block(arch,Vector3(lx,1.95,-0.6),Vector3(0.56,0.44,0.56),"f2e5cf")
			shard(arch,Vector3(lx,1.95,-0.6),0.18,0.34,"+ffb84d")
			column(arch,Vector3(lx,2.35,-0.6),0.08,0.48,0.38,"4d5366",6)
			block(arch,Vector3(s*3.0,4.6,-0.32),Vector3(0.52,2.4,0.06),"b91d28")
		block(arch,Vector3(0,7.95,0),Vector3(8.8,0.58,0.82),"6e7488")
		block(arch,Vector3(0,8.42,0),Vector3(9.8,0.34,1.02),"2d3244")
		# Sacred Shimenawa rope + 5 white zig-zag Shide streamers
		block(arch,Vector3(0,6.85,0),Vector3(6.8,0.22,0.24),"c9a25e")
		for sh in range(-2,3):
			var shide := block(arch,Vector3(float(sh)*1.25,6.28,-0.06),Vector3(0.24,0.78,0.04),"fff8ee")
			shide.rotation.z = 0.14*float(sh%2*2-1)
		# Giant Gnarly Ancient Scarlet-Maple Tree overhanging the courtyard
		var tree := joint(sector,Vector3(6.6,-0.8,z+2.2))
		column(tree,Vector3(0,-1.8,0),1.2,2.8,3.6,"3e4354",7)
		var trunk := column(tree,Vector3(0,2.4,0),0.46,0.82,4.8,"2b1d1e",7)
		trunk.rotation = Vector3(-0.14,0.0,0.22)
		for b_i in 6:
			var ang := TAU*float(b_i)/6.0
			var b_pos := Vector3(cos(ang)*2.2-0.6,5.0+0.55*(b_i%2),sin(ang)*1.9-0.5)
			var leaf_hex := "c91622" if b_i%3==0 else ("e62b35" if b_i%3==1 else "ff4d4d")
			column(tree,b_pos,1.85,2.25,1.35,leaf_hex,7)
			column(tree,b_pos+Vector3(0,0.68,0),1.25,1.72,0.86,"ff6659",7)
		bake_group(stage,sector)
	return root

func build_split_planet(stage) -> Node3D:
	# Map 8 (theme=5): Phế Tích Hành Tinh Vỡ (Ruined Colosseum & Colossal 3D Shattered Turquoise Split-Planet — Ảnh 4)
	var root := joint(stage,Vector3.ZERO)
	for i in 12:
		var sector := joint(root,Vector3.ZERO)
		sector.rotation.y = TAU*float(i)/12.0
		var z := 25.0+(i%2)*2.2
		# Leave northern gap (i in [5,6,7]) lower so the Colossal Split Planet dominates the horizon unobstructed!
		var north_gap:bool = i in [5,6,7]
		var col_h := (4.8 if i==6 else 9.5) if north_gap else (14.8 if i%2==0 else 11.4)
		var pillar := joint(sector,Vector3(0,-1.2,z))
		block(pillar,Vector3(0,0.5,0),Vector3(2.5,1.4,2.5),"2b3342")
		column(pillar,Vector3(0,col_h*0.5+0.9,0),0.96,1.12,col_h,"3c4759",12)
		block(pillar,Vector3(0,col_h+1.1,0),Vector3(2.35,0.58,2.35),"4b586e")
		if i%3==0 and not north_gap:
			# Broken stone lintel arch & levitating turquoise rune shard
			var lintel := block(pillar,Vector3(2.4,col_h+1.4,0),Vector3(3.6,0.72,1.65),"354052")
			lintel.rotation.z = -0.18
		var rock := shard(sector,Vector3(2.8,3.6+(i%3)*2.1,z+2.6),0.68,1.85,"1b2636")
		rock.rotation = Vector3(0.42*i,0.3*i,-0.35)
		shard(sector,Vector3(2.8,3.6+(i%3)*2.1,z+2.1),0.20,0.85,"+38f2ff")
		bake_group(stage,sector)
	# Monumental 3D Shattered Split-Planet Megastructure off the northern cliff
	var planet := joint(root,Vector3(-4.0,9.5,-62.0))
	planet.name = "SplitPlanet"
	for side in [-1.0,1.0]:
		var hemi := joint(planet,Vector3(side*4.6,side*1.4,0))
		hemi.rotation = Vector3(0.18,side*0.24,side*0.36)
		column(hemi,Vector3(side*5.2,0,0),13.5,16.8,11.5,"164b5c" if side<0 else "1c5c6e",18)
		column(hemi,Vector3(side*2.1,0,0),15.2,11.0,5.6,"0e2b38",16)
		for cr in 5:
			var ca := TAU*float(cr)/5.0
			var chunk := shard(hemi,Vector3(-side*1.8,cos(ca)*8.5,sin(ca)*8.5),1.65,4.2,"123847")
			chunk.rotation = Vector3(ca,0.4,-side*0.5)
	# Blazing Turquoise-Cyan Planetary Core & Orbiting Asteroid Ring
	shard(planet,Vector3(0,0.4,2.0),4.2,9.6,"+42f5ff")
	hoop(planet,Vector3(0,0.4,1.5),8.4,0.34,"+6ef9ff").rotation = Vector3(0.42,0.28,0.65)
	for ast in 10:
		var a_ang := -0.9+float(ast)*0.22
		var deb := shard(planet,Vector3(sin(a_ang)*21.0,cos(a_ang*2.3)*7.5+3.0,cos(a_ang)*12.0+8.0),0.95+0.25*(ast%3),2.6,"162c3a")
		deb.rotation = Vector3(0.5*ast,0.8*ast,0.3*ast)
	bake_group(stage,planet)
	return root

func build_snow_peak(stage) -> Node3D:
	# Map 9 (theme=6): Đỉnh Tuyết Lôi Cổ Thần (Blizzard Thunder-Snow Summit — inspired by & surpassing Ảnh 6)
	var root := joint(stage,Vector3.ZERO)
	for i in 8:
		var sector := joint(root,Vector3.ZERO)
		sector.rotation.y = 0.12+TAU*float(i)/8.0
		var z := 26.2+(i%2)*2.6
		var h := 17.5 if i%2==0 else 13.8
		var crag := joint(sector,Vector3(0,-2.4,z))
		# Dark Himalayan Granite Cliff Base + Thick Gleaming White Snow Cap Shelves
		column(crag,Vector3(0,h*0.45,0),2.4,4.8,h,"232836",7)
		column(crag,Vector3(0,h*0.88,0),1.35,2.75,h*0.32,"d8e4f2",7)
		column(crag,Vector3(0,h*0.52,-1.1),2.1,2.9,1.35,"e8f0fa",7)
		# Gnarled bare winter branches & crimson war-totem banner + crackling white-violet lightning spire
		var totem := column(crag,Vector3(-2.6,3.8,-1.8),0.14,0.22,5.6,"3a2a28",6)
		totem.rotation.z = 0.16
		block(crag,Vector3(-2.2,4.8,-1.8),Vector3(0.85,2.2,0.08),"9e1b28")
		shard(crag,Vector3(1.8,h+1.2,-0.5),0.32,3.4,"+d6ecff")
		for br in 3:
			var limb := column(crag,Vector3(2.4+br*0.45,3.2+br*0.7,-1.6),0.05,0.12,2.4,"2c262b",5)
			limb.rotation = Vector3(-0.35,0.4*br,-0.48+0.3*br)
		bake_group(stage,sector)
	return root
