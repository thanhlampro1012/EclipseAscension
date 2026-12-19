extends MeshInstance3D

# Record blade endpoints in world space so the arc follows the weapon, not the camera.
var history:Array = []
var strip := ImmediateMesh.new()
var material := ShaderMaterial.new()

func _ready():
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = strip
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material.shader = preload("res://game/art/blade_trail.gdshader")

static func catmull(p0:Vector3,p1:Vector3,p2:Vector3,p3:Vector3,t:float) -> Vector3:
	var t2 := t*t
	var t3 := t2*t
	return 0.5*((2.0*p1)+(-p0+p2)*t+(2.0*p0-5.0*p1+4.0*p2-p3)*t2+(-p0+3.0*p1-3.0*p2+p3)*t3)

func trace(blade:Node3D,length:float,col:Color,active:bool,reduce:bool,tip_x:=0.0,flare:=1.0,style:=0,sec_col:=Color("fff2d8"),prismatic:=false):
	strip.clear_surfaces()
	if reduce:
		history.clear()
		return
	var max_hist := 13 if flare>1.01 else 7
	if active:
		var base_p:Vector3 = blade.to_global(Vector3.UP*0.33)
		var tip_p:Vector3 = blade.to_global(Vector3(tip_x,length,0.0))
		history.push_front([base_p,tip_p])
	if history.size()>max_hist or (not active and history.size()>0):
		history.pop_back()
		if not active and history.size()>7:
			history.pop_back()
	if history.size()<2: return
	material.set_shader_parameter("tint",Vector3(col.r,col.g,col.b))
	material.set_shader_parameter("intensity",clampf(0.88+0.42*(flare-1.0),0.88,1.55))
	material.set_shader_parameter("weapon_style",style)
	material.set_shader_parameter("secondary_tint",Vector3(sec_col.r,sec_col.g,sec_col.b))
	material.set_shader_parameter("prismatic",1.0 if prismatic else 0.0)
	strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,material)
	var sub := 4
	var segs := history.size()-1
	var total := segs*sub
	for i in total+1:
		var idx := mini(i/sub,segs-1)
		var t := 1.0 if i==total else float(i%sub)/float(sub)
		var strength := 1.0-float(i)/float(total)
		var i0 := maxi(0,idx-1)
		var i1 := idx
		var i2 := mini(history.size()-1,idx+1)
		var i3 := mini(history.size()-1,idx+2)
		var p_base := catmull(history[i0][0],history[i1][0],history[i2][0],history[i3][0],t)
		var p_tip := catmull(history[i0][1],history[i1][1],history[i2][1],history[i3][1],t)
		if flare>1.01:
			# Extend blazing anime crescent energy beyond physical tip while keeping recorded endpoints exact!
			var ext := lerpf(1.0,flare,smoothstep(0.0,0.45,strength))
			p_tip = p_base+(p_tip-p_base)*ext
			var tail_pull := (1.0-strength)*(1.0-strength)*0.32
			p_base = p_base.lerp(p_tip,tail_pull)
		for j in 2:
			strip.surface_set_color(Color(float(j),strength,0,1))
			strip.surface_set_uv(Vector2(1.0-strength,float(j)))
			strip.surface_add_vertex(p_base if j==0 else p_tip)
	strip.surface_end()
