extends MeshInstance3D

# Record blade endpoints in world space so the arc follows the weapon, not the camera.
var history:Array = []
var strip := ImmediateMesh.new()
var material := StandardMaterial3D.new()

func _ready():
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = strip
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD

func trace(blade:Node3D,length:float,col:Color,active:bool,reduce:bool,tip_x:=0.0):
	strip.clear_surfaces()
	if reduce:
		history.clear()
		return
	if active:
		history.push_front([blade.to_global(Vector3.UP*0.33),blade.to_global(Vector3(tip_x,length,0))])
	if history.size()>7 or (not active and history.size()>0):
		history.pop_back()
	if history.size()<2: return
	strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,material)
	for i in history.size():
		for j in 2:
			col.a = (1.0-float(i)/history.size())*(0.17 if j==0 else 0.76)
			strip.surface_set_color(col)
			strip.surface_add_vertex(history[i][j])
	strip.surface_end()
