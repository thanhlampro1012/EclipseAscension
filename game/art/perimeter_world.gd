extends Node3D

# Sparse Scenic Natural 3D Perimeter Ring + Monumental North Boss Arena Gate (Pha 48):
# - Leaves WIDE OPEN vistas so the sky, eclipsed sun, mountains & distant ruins shine through!
# - Pushes tall rocks & anime trees cleanly OUTSIDE the camera orbit zone (r + 8.5m .. r + 19m)
#   so standing with your back to the rim NEVER blocks the camera view of the Boss!
# - Constructs a dedicated, biome-reactive Monumental Boss Gate on the North (-Z) perimeter rim
#   where every Boss makes its unique cinematic 3D entrance!

var rock_mm:MultiMeshInstance3D
var trunk_mm:MultiMeshInstance3D
var canopy_mm:MultiMeshInstance3D
var bush_mm:MultiMeshInstance3D
var outer_ruins_mm:MultiMeshInstance3D
var gate_root:Node3D
var gate_sigil:MeshInstance3D
var gate_ring:MeshInstance3D
var gate_light:OmniLight3D

var rock_mat := StandardMaterial3D.new()
var trunk_mat := StandardMaterial3D.new()
var canopy_mat := StandardMaterial3D.new()
var bush_mat := StandardMaterial3D.new()
var outer_ruins_mat := StandardMaterial3D.new()
var gate_stone_mat := StandardMaterial3D.new()
var gate_trim_mat := StandardMaterial3D.new()
var gate_sigil_mat := ShaderMaterial.new()

var rock_data:Array[Dictionary] = []
var tree_data:Array[Dictionary] = []
var bush_data:Array[Dictionary] = []
var outer_ruins_data:Array[Dictionary] = []

var cur_radius := 12.0
var is_low := false

func _ready():
	build_meshes_and_data()
	build_boss_gate()
	apply_layout(12.0)
	set_biome(0,false,false)

func make_rock_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [
		[0.0, 1.18, 0.0],
		[0.52, 1.05, 0.14],
		[1.12, 0.72, -0.08],
		[1.62, 0.18, 0.12]
	]
	var sides := 7
	var pts:Array = []
	for r_i in rings.size():
		var row := []
		var y:float = rings[r_i][0]
		var rad:float = rings[r_i][1]
		var twist:float = rings[r_i][2]
		for s in sides:
			var ang := TAU*float(s)/float(sides)+twist+float(r_i)*0.22
			var jag := 1.0+0.24*sin(float(s*3+r_i*5))+0.14*cos(float(s*2-r_i*3))
			row.append(Vector3(cos(ang)*rad*jag,y-0.18,sin(ang)*rad*jag))
		pts.append(row)
	for r_i in range(rings.size()-1):
		for s in sides:
			var ns := (s+1)%sides
			var a:Vector3 = pts[r_i][s]
			var b:Vector3 = pts[r_i][ns]
			var c:Vector3 = pts[r_i+1][ns]
			var d:Vector3 = pts[r_i+1][s]
			for tri in [[a,b,c],[a,c,d]]:
				var n:Vector3 = (tri[2]-tri[0]).cross(tri[1]-tri[0]).normalized()
				for v in tri:
					st.set_normal(n)
					st.add_vertex(v)
	var peak := Vector3(0.08,1.76,-0.06)
	var top_r:Array = pts[rings.size()-1]
	for s in sides:
		var a:Vector3 = top_r[s]
		var b:Vector3 = top_r[(s+1)%sides]
		var n:Vector3 = (peak-a).cross(b-a).normalized()
		for v in [a,b,peak]:
			st.set_normal(n)
			st.add_vertex(v)
	st.index()
	return st.commit()

func make_trunk_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := [
		[Vector3(0,-0.3,0),Vector3(0.22,1.65,0.08),0.48,0.28],
		[Vector3(0.22,1.65,0.08),Vector3(-0.14,3.35,-0.10),0.28,0.18],
		[Vector3(0.16,1.80,0.05),Vector3(1.38,2.95,0.55),0.19,0.09],
		[Vector3(0.08,1.95,0.02),Vector3(-1.32,3.15,0.48),0.18,0.09],
		[Vector3(-0.08,2.70,-0.06),Vector3(0.38,4.10,-1.05),0.16,0.08],
		[Vector3(-0.10,2.90,-0.08),Vector3(-0.88,4.28,-0.65),0.15,0.08]
	]
	for seg in segs:
		var a:Vector3 = seg[0]
		var b:Vector3 = seg[1]
		var r1:float = seg[2]
		var r2:float = seg[3]
		var dir := (b-a).normalized()
		var side := dir.cross(Vector3.BACK if absf(dir.z)<0.9 else Vector3.RIGHT).normalized()
		var prev := side
		for j in range(1,7):
			var cur := side.rotated(dir,TAU*float(j)/6.0)
			var p0 := a+prev*r1; var p1 := b+prev*r2; var p2 := b+cur*r2; var p3 := a+cur*r1
			for tri in [[p0,p1,p2],[p0,p2,p3]]:
				var n:Vector3 = (tri[2]-tri[0]).cross(tri[1]-tri[0]).normalized()
				for v in tri:
					st.set_normal(n)
					st.add_vertex(v)
			prev = cur
	st.index()
	return st.commit()

func make_canopy_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4619
	for i in 7:
		var ang := TAU*float(i)/7.0+0.3
		var rad := 0.0 if i==0 else rng.randf_range(0.55,1.08)
		var c := Vector3(cos(ang)*rad,rng.randf_range(-0.22,0.42)+(0.35 if i==0 else 0.0),sin(ang)*rad)
		var sx := rng.randf_range(0.72,1.18)
		var sy := rng.randf_range(0.36,0.58)
		var sz := rng.randf_range(0.68,1.12)
		var peak := c+Vector3(0,sy,0)
		var bot := c+Vector3(0,-sy*0.78,0)
		var ring_p:Array[Vector3] = []
		for k in 6:
			var a2 := TAU*float(k)/6.0+float(i)*0.4
			var j := 1.0+0.26*sin(float(k*3+i*5))
			ring_p.append(c+Vector3(cos(a2)*sx*j,0.08*sin(float(k*2+i)),sin(a2)*sz*j))
		for k in 6:
			var nk := (k+1)%6
			for tri in [[peak,ring_p[k],ring_p[nk]],[bot,ring_p[nk],ring_p[k]]]:
				var n:Vector3 = (tri[2]-tri[0]).cross(tri[1]-tri[0]).normalized()
				for v in tri:
					st.set_normal(n)
					st.add_vertex(v)
	for f in 36:
		var a := rng.randf_range(0,TAU)
		var r := sqrt(rng.randf())*1.55
		var y := rng.randf_range(-0.32,0.68)-0.16*r
		var pos := Vector3(cos(a)*r,y,sin(a)*r)
		var dir := Vector3(cos(a),rng.randf_range(-0.25,0.45),sin(a)).normalized()
		var side := dir.cross(Vector3.UP).normalized()*rng.randf_range(0.18,0.34)
		var tip := dir*rng.randf_range(0.38,0.72)
		var v0 := pos-tip*0.4; var v1 := pos+side; var v2 := pos+tip; var v3 := pos-side+Vector3.UP*0.12
		for tri in [[v0,v1,v2],[v0,v2,v3]]:
			var n:Vector3 = (tri[2]-tri[0]).cross(tri[1]-tri[0]).normalized()
			for v in tri:
				st.set_normal(n)
				st.add_vertex(v)
	st.index()
	return st.commit()

func build_meshes_and_data():
	var rng := RandomNumberGenerator.new()
	rng.seed = 4809

	# 8 Scenic Landmark Clusters spaced around the arena (leaving wide scenic vistas & clear north Boss Gate!)
	# All tall boulders & trees sit at r + 8.5m .. r + 18.5m — safely OUTSIDE the camera orbit zone!
	var cluster_angles := [-2.42, -1.78, -1.08, -0.48, 0.48, 1.08, 1.78, 2.42]

	# 1. 36 Scenic Rocks: 16 low ankle-height rim curb stones (height <= 0.65m, never blocks camera!) + 20 outer scenic cliff boulders!
	for i in 16:
		var ang := TAU*float(i)/16.0+0.19
		if absf(wrapf(ang-PI,-PI,PI))<0.34: continue
		rock_data.append({
			"ang":ang,"dr":rng.randf_range(1.6,2.8),"y":-0.28,
			"rot":Vector3(rng.randf_range(-0.1,0.1),rng.randf_range(0,TAU),rng.randf_range(-0.1,0.1)),
			"scale":Vector3(rng.randf_range(1.1,1.8),rng.randf_range(0.32,0.52),rng.randf_range(0.9,1.5)),
			"tint":rng.randf_range(0.75,1.08),"outer":false
		})
	for c_ang in cluster_angles:
		for k in 3:
			var ang:float = c_ang+rng.randf_range(-0.18,0.18)
			rock_data.append({
				"ang":ang,"dr":rng.randf_range(8.4,15.2),"y":-0.95,
				"rot":Vector3(rng.randf_range(-0.16,0.16),rng.randf_range(0,TAU),rng.randf_range(-0.16,0.16)),
				"scale":Vector3(rng.randf_range(2.2,4.4),rng.randf_range(1.5,3.8),rng.randf_range(2.0,3.8)),
				"tint":rng.randf_range(0.78,1.16),"outer":true
			})

	# 2. 14 Iconic Stylized Anime Trees grouped into the 8 outer scenic clusters (far outside camera swing!)
	for idx in cluster_angles.size():
		var c_ang:float = cluster_angles[idx]
		var count_here := 2 if idx%2==0 else 1
		if idx in [0,7]: count_here = 2
		for k in count_here:
			var ang := c_ang+(float(k)-0.5)*0.19+rng.randf_range(-0.04,0.04)
			tree_data.append({
				"ang":ang,"dr":rng.randf_range(9.2,15.8),"y":-0.45,
				"ry":rng.randf_range(0,TAU),
				"tilt":Vector3(rng.randf_range(-0.07,0.07),0,rng.randf_range(-0.07,0.07)),
				"scale":rng.randf_range(1.12,1.68),
				"hue":rng.randf()
			})

	# 3. 16 Sparse Low Accent Shrubs nestled beside the outer scenic boulders (never cluttering the rim!)
	for c_ang in cluster_angles:
		for k in 2:
			var ang:float = c_ang+rng.randf_range(-0.22,0.22)
			bush_data.append({
				"ang":ang,"dr":rng.randf_range(7.8,11.6),"y":0.02,
				"ry":rng.randf_range(0,TAU),
				"scale":Vector3(rng.randf_range(0.75,1.25),rng.randf_range(0.45,0.78),rng.randf_range(0.75,1.25)),
				"hue":rng.randf()
			})

	rock_mat.vertex_color_use_as_albedo = true
	rock_mat.roughness = 0.86
	rock_mat.metallic = 0.08
	rock_mm = create_mm(make_rock_mesh(),rock_data.size(),rock_mat,false)

	trunk_mat.roughness = 0.90
	trunk_mat.metallic = 0.03
	trunk_mm = create_mm(make_trunk_mesh(),tree_data.size(),trunk_mat,false)

	canopy_mat.vertex_color_use_as_albedo = true
	canopy_mat.roughness = 0.76
	canopy_mat.metallic = 0.02
	canopy_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	canopy_mat.emission_enabled = true
	canopy_mat.emission_energy_multiplier = 0.14
	canopy_mm = create_mm(make_canopy_mesh(),tree_data.size()*3,canopy_mat,false)

	bush_mat.vertex_color_use_as_albedo = true
	bush_mat.roughness = 0.80
	bush_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bush_mat.emission_enabled = true
	bush_mat.emission_energy_multiplier = 0.09
	bush_mm = create_mm(make_canopy_mesh(),bush_data.size(),bush_mat,false)

	# Wave-10B: 22 Distant parallax monolith ruin silhouettes (1 MultiMesh draw call, wide arenas only!)
	var ruined_angles := []
	for ri in 22:
		var ang_r := TAU * float(ri) / 22.0 + rng.randf_range(-0.08,0.08)
		# Keep North (PI = Boss Gate) & South (0 = Camera entry) vistas wide open!
		if absf(wrapf(ang_r - PI,-PI,PI)) < 0.38 or absf(wrapf(ang_r,-PI,PI)) < 0.32:
			continue
		ruined_angles.append(ang_r)
	for ang_r in ruined_angles:
		outer_ruins_data.append({
			"ang":float(ang_r),
			"mul":rng.randf_range(1.46,1.72),
			"h":rng.randf_range(5.8,14.2),
			"w":rng.randf_range(1.25,2.45),
			"tilt":Vector3(rng.randf_range(-0.14,0.14),rng.randf_range(0.0,TAU),rng.randf_range(-0.16,0.16))
		})
	var ru_mesh := CylinderMesh.new()
	ru_mesh.top_radius = 0.58
	ru_mesh.bottom_radius = 0.92
	ru_mesh.height = 1.0
	ru_mesh.radial_segments = 6
	outer_ruins_mat.roughness = 0.92
	outer_ruins_mat.metallic = 0.12
	outer_ruins_mat.albedo_color = Color("182032")
	outer_ruins_mm = create_mm(ru_mesh,maxi(1,outer_ruins_data.size()),outer_ruins_mat,false)
	outer_ruins_mm.visible = false

func add_gate_box(parent:Node3D,pos:Vector3,sz:Vector3,mat:Material,rot:=Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func add_gate_cyl(parent:Node3D,pos:Vector3,r_top:float,r_bot:float,h:float,mat:Material,segs:=12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h; cm.radial_segments = segs
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func build_boss_gate():
	# Monumental Dedicated Boss Entrance Gate standing proudly on the North (-Z) perimeter rim!
	gate_root = Node3D.new()
	gate_root.name = "BossGate"
	add_child(gate_root)

	gate_stone_mat.albedo_color = Color("222c42")
	gate_stone_mat.roughness = 0.62
	gate_stone_mat.metallic = 0.22

	gate_trim_mat.albedo_color = Color("d8a45c")
	gate_trim_mat.roughness = 0.34
	gate_trim_mat.metallic = 0.72
	gate_trim_mat.emission_enabled = true
	gate_trim_mat.emission = Color("ffae42")
	gate_trim_mat.emission_energy_multiplier = 0.85

	# Twin monumental carved stone gate towers flanking a wide 11m Boss summoning archway
	for s in [-1.0,1.0]:
		var px:float = s*5.8
		# Stepped base plinth
		add_gate_box(gate_root,Vector3(px,0.55,0),Vector3(2.8,1.1,2.6),gate_stone_mat)
		add_gate_box(gate_root,Vector3(px,1.25,0),Vector3(2.2,0.35,2.1),gate_trim_mat)
		# Main tapering monolith pillar (height 10.5m)
		add_gate_cyl(gate_root,Vector3(px,6.2,0),0.88,1.18,10.2,gate_stone_mat,8)
		# Ornate flanking buttress wing & glowing rune strip
		add_gate_box(gate_root,Vector3(px+s*1.25,4.2,0),Vector3(0.75,7.2,1.15),gate_stone_mat,Vector3(0,0,-s*0.12))
		add_gate_box(gate_root,Vector3(px-s*0.72,5.6,0.58),Vector3(0.18,8.4,0.18),gate_trim_mat)
		# Capital crown & finial lantern
		add_gate_box(gate_root,Vector3(px,11.3,0),Vector3(2.4,0.65,2.2),gate_stone_mat)
		add_gate_cyl(gate_root,Vector3(px,12.5,0),0.08,0.58,1.9,gate_trim_mat,6)

	# Curved grand anime lintel beams & upturned shrine eaves crowning the Boss Gate
	add_gate_box(gate_root,Vector3(0,10.2,0),Vector3(14.8,0.85,1.45),gate_stone_mat)
	add_gate_box(gate_root,Vector3(0,11.45,0),Vector3(16.8,0.95,1.85),gate_stone_mat)
	add_gate_box(gate_root,Vector3(0,10.82,0.55),Vector3(14.2,0.22,0.32),gate_trim_mat)
	for s in [-1.0,1.0]:
		add_gate_box(gate_root,Vector3(s*8.8,12.25,0),Vector3(3.2,0.58,1.65),gate_stone_mat,Vector3(0,0,s*0.32))
		add_gate_box(gate_root,Vector3(s*8.6,12.55,0.45),Vector3(2.9,0.18,0.35),gate_trim_mat,Vector3(0,0,s*0.32))
	# Central crowning crest diamond
	add_gate_box(gate_root,Vector3(0,13.1,0.25),Vector3(1.6,1.6,0.45),gate_trim_mat,Vector3(0,0,PI*0.25))

	# Spinning Celestial Portal Ring & Translucent Arcane Gate Veil inside the archway!
	var torus := TorusMesh.new()
	torus.inner_radius = 3.85; torus.outer_radius = 4.18; torus.rings = 32; torus.ring_segments = 12
	gate_ring = MeshInstance3D.new()
	gate_ring.mesh = torus
	gate_ring.position = Vector3(0,5.2,0)
	gate_ring.rotation.x = PI*0.5
	gate_ring.material_override = gate_trim_mat
	gate_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate_root.add_child(gate_ring)

	gate_sigil_mat.shader = preload("res://game/art/magic_circle.gdshader")
	gate_sigil_mat.set_shader_parameter("primary_col",Vector3(1.0,0.78,0.34))
	gate_sigil_mat.set_shader_parameter("secondary_col",Vector3(0.45,0.94,1.0))
	gate_sigil_mat.set_shader_parameter("style",0)
	gate_sigil_mat.set_shader_parameter("age",0.45)
	var veil := PlaneMesh.new()
	veil.size = Vector2(9.2,9.2)
	gate_sigil = MeshInstance3D.new()
	gate_sigil.mesh = veil
	gate_sigil.position = Vector3(0,5.2,0.12)
	gate_sigil.rotation.x = PI*0.5
	gate_sigil.material_override = gate_sigil_mat
	gate_sigil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate_root.add_child(gate_sigil)

	gate_light = OmniLight3D.new()
	gate_light.position = Vector3(0,5.5,2.2)
	gate_light.omni_range = 18.0
	gate_light.omni_attenuation = 1.15
	gate_light.light_energy = 3.2
	gate_light.shadow_enabled = false
	gate_root.add_child(gate_light)

func create_mm(mesh:Mesh,count:int,mat:Material,shadows:bool) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = count
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi

func get_gate_position() -> Vector3:
	return Vector3(0.0,0.0,-(cur_radius+2.4))

func animate_gate(t:float,portal_boost:=0.0):
	if not gate_root: return
	if gate_ring:
		gate_ring.rotation.z = t*(0.45+portal_boost*1.8)
		var rs := 1.0+0.12*portal_boost
		gate_ring.scale = Vector3.ONE*rs
	if gate_sigil:
		gate_sigil.visible = not is_low
		gate_sigil_mat.set_shader_parameter("age",0.42+0.12*sin(t*1.6))
	if gate_light:
		gate_light.light_energy = 2.6+portal_boost*6.5

func apply_layout(r:float):
	cur_radius = clampf(r,12.0,36.0)
	var scale_boost := lerpf(0.85,1.32,clampf((cur_radius-12.0)/23.0,0.0,1.0))

	# Position Monumental Boss Gate cleanly at the North (-Z) perimeter rim
	if gate_root:
		gate_root.position = Vector3(0.0,0.0,-(cur_radius+2.4))
		gate_root.scale = Vector3.ONE*lerpf(0.82,1.22,clampf((cur_radius-12.0)/23.0,0.0,1.0))

	var rmm := rock_mm.multimesh
	for i in rock_data.size():
		var d:Dictionary = rock_data[i]
		var dist := cur_radius+float(d.dr)*(scale_boost if d.outer else 1.0)
		var pos := Vector3(sin(float(d.ang))*dist,float(d.y),cos(float(d.ang))*dist)
		var b := Basis.from_euler(d.rot).scaled(d.scale*(scale_boost if d.outer else 1.0))
		rmm.set_instance_transform(i,Transform3D(b,pos))

	var tmm := trunk_mm.multimesh
	var cmm := canopy_mm.multimesh
	var crown_offs := [
		[Vector3(1.25,3.45,0.52),Vector3(1.24,0.84,1.18)],
		[Vector3(-1.22,3.65,0.40),Vector3(1.20,0.88,1.14)],
		[Vector3(0.05,4.55,-0.62),Vector3(1.52,0.94,1.40)]
	]
	for i in tree_data.size():
		var d:Dictionary = tree_data[i]
		var dist := cur_radius+float(d.dr)*scale_boost
		var sc := float(d.scale)*scale_boost
		var pos := Vector3(sin(float(d.ang))*dist,float(d.y),cos(float(d.ang))*dist)
		var tb := Basis.from_euler(Vector3(d.tilt.x,float(d.ry),d.tilt.z)).scaled(Vector3.ONE*sc)
		tmm.set_instance_transform(i,Transform3D(tb,pos))
		for c_i in 3:
			var loff:Vector3 = crown_offs[c_i][0]
			var lsc:Vector3 = crown_offs[c_i][1]
			var cpos := pos+tb*loff
			var cb := Basis.from_euler(Vector3(0.08*c_i,float(d.ry)+float(c_i)*1.7,0.06*(c_i-1))).scaled(lsc*sc)
			cmm.set_instance_transform(i*3+c_i,Transform3D(cb,cpos))

	var bmm := bush_mm.multimesh
	for i in bush_data.size():
		var d:Dictionary = bush_data[i]
		var dist := cur_radius+float(d.dr)*scale_boost
		var pos := Vector3(sin(float(d.ang))*dist,float(d.y),cos(float(d.ang))*dist)
		var bb := Basis.from_euler(Vector3(0,float(d.ry),0)).scaled(d.scale*scale_boost)
		bmm.set_instance_transform(i,Transform3D(bb,pos))

	if outer_ruins_mm:
		outer_ruins_mm.visible = cur_radius > 13.5 and not is_low
		var omm := outer_ruins_mm.multimesh
		for i in outer_ruins_data.size():
			var d:Dictionary = outer_ruins_data[i]
			var dist := cur_radius * float(d.mul)
			var h_r := float(d.h) * scale_boost
			var w_r := float(d.w) * scale_boost
			var pos := Vector3(sin(float(d.ang)) * dist,h_r * 0.42 - 1.2,cos(float(d.ang)) * dist)
			var ob := Basis.from_euler(d.tilt).scaled(Vector3(w_r,h_r,w_r))
			omm.set_instance_transform(i,Transform3D(ob,pos))

func set_biome(theme:int,dragon:bool,ice:bool):
	var r_col := Color("28344c")
	var t_col := Color("2f202c")
	var f_a := Color("d93b26")
	var f_b := Color("ff8c38")
	var f_em := Color("ff6a24")
	var g_pri := Color("ffd466")
	var g_sec := Color("66f2ff")
	var g_st := 0
	var em_str := 0.14
	if dragon and theme==0:
		r_col = Color("1f1826"); t_col = Color("1e1218")
		f_a = Color("c92a1d"); f_b = Color("ff6e24"); f_em = Color("ff4c14"); em_str = 0.28
		g_pri = Color("ff5c18"); g_sec = Color("ffd04a"); g_st = 2
	elif ice or theme==2:
		r_col = Color("364f75"); t_col = Color("1d2a42")
		f_a = Color("62c8f5"); f_b = Color("c8f4ff"); f_em = Color("52dcff"); em_str = 0.20
		g_pri = Color("7cf5ff"); g_sec = Color("e6fbff"); g_st = 1
	elif theme==1:
		r_col = Color("2b1c2e"); t_col = Color("2e1824")
		f_a = Color("ff5c93"); f_b = Color("ffa6c9"); f_em = Color("ff5492"); em_str = 0.22
		g_pri = Color("ff2e68"); g_sec = Color("ff94c2"); g_st = 4
	elif theme==3:
		r_col = Color("261e3d"); t_col = Color("1e1833")
		f_a = Color("964dff"); f_b = Color("54f0ff"); f_em = Color("9c5cff"); em_str = 0.26
		g_pri = Color("a66bff"); g_sec = Color("66f5ff"); g_st = 3
	elif theme==4:
		r_col = Color("4a4854"); t_col = Color("362426")
		f_a = Color("d93622"); f_b = Color("ffae38"); f_em = Color("ff7c24"); em_str = 0.18
		g_pri = Color("ffd452"); g_sec = Color("ff7828"); g_st = 0
	elif theme==5:
		r_col = Color("1d3242"); t_col = Color("152430")
		f_a = Color("28c9d9"); f_b = Color("82ffea"); f_em = Color("32e8ff"); em_str = 0.26
		g_pri = Color("42f5ff"); g_sec = Color("b85cff"); g_st = 4
	elif theme==6:
		r_col = Color("3b4459"); t_col = Color("262d3d")
		f_a = Color("89a8c9"); f_b = Color("e2f0ff"); f_em = Color("7cb8ff"); em_str = 0.14
		g_pri = Color("82e8ff"); g_sec = Color("b58cff"); g_st = 3

	rock_mat.albedo_color = Color.WHITE
	trunk_mat.albedo_color = t_col
	canopy_mat.albedo_color = Color.WHITE
	canopy_mat.emission = f_em
	canopy_mat.emission_energy_multiplier = em_str
	bush_mat.albedo_color = Color.WHITE
	bush_mat.emission = f_em
	bush_mat.emission_energy_multiplier = em_str*0.75

	gate_stone_mat.albedo_color = r_col.darkened(0.18)
	outer_ruins_mat.albedo_color = r_col.darkened(0.32)
	gate_trim_mat.albedo_color = g_pri
	gate_trim_mat.emission = g_pri
	gate_sigil_mat.set_shader_parameter("primary_col",Vector3(g_pri.r,g_pri.g,g_pri.b))
	gate_sigil_mat.set_shader_parameter("secondary_col",Vector3(g_sec.r,g_sec.g,g_sec.b))
	gate_sigil_mat.set_shader_parameter("style",g_st)
	if gate_light: gate_light.light_color = g_pri

	var rmm := rock_mm.multimesh
	for i in rock_data.size():
		var tint:float = float(rock_data[i].tint)
		rmm.set_instance_color(i,Color(clampf(r_col.r*tint,0,1),clampf(r_col.g*tint,0,1),clampf(r_col.b*tint,0,1)))

	var cmm := canopy_mm.multimesh
	for i in tree_data.size():
		var h:float = float(tree_data[i].hue)
		for c_i in 3:
			var mix_v := clampf(h*0.65+float(c_i)*0.22,0.0,1.0)
			cmm.set_instance_color(i*3+c_i,f_a.lerp(f_b,mix_v))

	var bmm := bush_mm.multimesh
	for i in bush_data.size():
		var bh:float = float(bush_data[i].hue)
		bmm.set_instance_color(i,f_a.lerp(f_b,bh).darkened(0.18))

func set_quality(low:bool):
	is_low = low
	if canopy_mm: canopy_mm.visible = not low
	if trunk_mm: trunk_mm.visible = not low
	if bush_mm: bush_mm.visible = not low
	if outer_ruins_mm: outer_ruins_mm.visible = cur_radius > 13.5 and not low
	if rock_mm: rock_mm.visible = true
	if gate_sigil: gate_sigil.visible = not low
