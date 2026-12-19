extends RefCounted

# Two reusable cliff-and-tree silhouettes, all outside the playable circle.
var rng := RandomNumberGenerator.new()
var tool := SurfaceTool.new()
var copper := Color("c93b22").srgb_to_linear()
var scarlet := Color("e85d2a").srgb_to_linear()
var ochre := Color("ffc145").srgb_to_linear()
var shade := Color("46132b").srgb_to_linear()
var bark := Color("332334").srgb_to_linear()

func triangle(a:Vector3,b:Vector3,c:Vector3,ink:Color):
	var normal := (c-a).cross(b-a).normalized()
	if normal.is_zero_approx(): return
	tool.set_normal(normal)
	tool.set_color(ink)
	for p in [a,b,c]: tool.add_vertex(p)

func stem(a:Vector3,b:Vector3,r1:float,r2:float,color:Color,sides:=7):
	var dir := (b-a).normalized()
	var basis := dir.cross(Vector3.BACK if absf(dir.z)<0.91 else Vector3.RIGHT).normalized()
	var prev := basis
	for j in range(1,sides+1):
		var axis := basis.rotated(dir,j*TAU/sides)
		var hue := color.lerp(Color("6d423a").srgb_to_linear(),0.25*(1.0+axis.y))
		triangle(a+prev*r1,b+prev*r2,b+axis*r2,hue)
		triangle(a+prev*r1,b+axis*r2,a+axis*r1,hue)
		prev = axis

func leaves(p:Vector3,span:float):
	# Layered anime crimson-maple masses: deep plum underside, vermilion core, sunlit gold crown.
	for i in 9:
		var center := p+Vector3(rng.randf_range(-0.72,0.72),rng.randf_range(-0.15,0.18),rng.randf_range(-0.54,0.54))*span
		var axis := Vector3.RIGHT*span*rng.randf_range(0.36,0.76)
		var forward := Vector3.BACK*span*rng.randf_range(0.33,0.60)
		var peak := center+Vector3.UP*span*0.30
		var base := center-Vector3.UP*span*0.34
		var edge := [axis,forward,-axis,-forward]
		var top_col := copper.lerp(scarlet,0.45*float(i%3))
		for j in 4:
			triangle(peak,center+edge[j],center+edge[(j+1)%4],top_col)
			triangle(base,center+edge[(j+1)%4],center+edge[j],shade)
	for i in 96:
		var phi := rng.randf_range(0,TAU)
		var radial := sqrt(rng.randf())
		var height := rng.randf_range(-0.38,0.68)-0.28*radial
		var outward := Vector3(cos(phi),0,sin(phi))
		var center := p+(outward*Vector3(1.32,0,1.02)*radial+Vector3.UP*height)*span
		var axis := outward.rotated(Vector3.UP,rng.randf_range(-0.88,0.88))
		axis.y = rng.randf_range(-0.26,0.48)-0.44*radial
		var across := axis.cross(Vector3.UP)*rng.randf_range(0.062,0.152)*span
		var tip := axis*rng.randf_range(0.15,0.37)*span
		var tint := shade.lerp(copper,smoothstep(-0.40,0.05,height)).lerp(scarlet,smoothstep(0.0,0.38,height))
		tint = tint.lerp(ochre,smoothstep(0.16,0.68,height+0.24*rng.randf()))
		triangle(center-tip,center+across,center+tip,tint)
		triangle(center-tip,center+tip,center-across+Vector3.UP*span*0.078,tint.lerp(copper,0.34))

func limb(start:Vector3,dir:Vector3,width:float,depth:int):
	var elbow := start+dir*0.58+Vector3.UP*width*1.38
	var end := start+dir
	stem(start,elbow,width,width*0.68,bark)
	stem(elbow,end,width*0.68,width*0.42,bark)
	if depth==0:
		leaves(end,rng.randf_range(0.82,1.42))
		return
	for side in [-1,1]:
		var branch := dir.rotated(Vector3.UP,side*rng.randf_range(0.46,1.18))
		branch.y = rng.randf_range(0.18,1.12)
		limb(end,branch*0.64,width*0.54,depth-1)

func build(variant:int) -> Mesh:
	rng.seed = 7301+variant
	tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var p := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)*sqrt(float(i))*0.76
		p.y = rng.randf_range(-0.82,0.05)
		var w := rng.randf_range(0.65,1.65)
		var h := rng.randf_range(3.6,10.2)
		stem(p+Vector3.DOWN*h,p,0.07,w,Color("1c273a").srgb_to_linear(),5)
		stem(p,p+Vector3.UP*0.42,w,0.16,Color("6c4838").srgb_to_linear(),5)
		# Gnarled surface roots hugging the floating stone shelf.
		if i%2==1:
			var root_knuckle := p*0.55+Vector3.UP*0.52
			stem(p+Vector3.UP*0.34,root_knuckle,0.06,0.19,bark,5)
			stem(root_knuckle,Vector3(0,0.72,0),0.19,0.31,bark,6)
	var fork := Vector3(-0.58,2.02,0.15)
	var upper := Vector3(0.42,3.72,0.26)
	stem(Vector3.DOWN*0.48,fork,0.76,0.40,bark,10)
	stem(fork,upper,0.41,0.29,bark,9)
	for i in 7:
		var origin := fork if i<2 else upper
		var dir := Vector3.RIGHT.rotated(Vector3.UP,i*2.25+0.24)*rng.randf_range(1.62,2.72)
		dir.y = rng.randf_range(0.58,1.42)+float(i)*0.22
		limb(origin,dir,0.24 if i<2 else 0.17,2)
	tool.index()
	return tool.commit()

func populate(parent:Node3D):
	var trees := [build(0),build(1)]
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.84
	for i in 8:
		var island := MeshInstance3D.new()
		var angle:float = [-1.33,-0.93,0.71,1.15,1.96,2.74,3.42,4.32][i]
		island.position = Vector3(sin(angle),0,-cos(angle))*(20.6 if i%2 else 23.6)
		island.position.y = -2.65 if i%2 else -1.05
		island.rotation.y = i*2.37
		island.scale = Vector3.ONE*(1.08 if i%2 else 1.42)
		island.mesh = trees[i%2]
		island.material_override = mat
		island.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(island)
