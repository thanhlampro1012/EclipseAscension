extends "res://game/art/forge.gd"

# Profiles run from the lower edge to the upper edge. Each row is
# height, half-width, half-depth, colour and optional fore/aft offset.
const STEEL := "ffffff"
const SILK := "fdfdfd"

var impact_duel := 0
var impact_tick := -100
var impact_weight := 0.0

func _make_contact_shadow_tex() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0,0.48,0.82,1.0])
	g.colors = PackedColorArray([
		Color(0.010,0.010,0.026,0.96),
		Color(0.014,0.014,0.036,0.62),
		Color(0.018,0.018,0.044,0.18),
		Color(0.020,0.018,0.046,0.0)
	])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 64
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5,0.5)
	gt.fill_to = Vector2(1.0,0.5)
	return gt

func create_contact_shadow(radius:float,y_offset:=0.030) -> Dictionary:
	var pm := PlaneMesh.new()
	pm.size = Vector2(radius * 2.0,radius * 2.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	mat.albedo_texture = _make_contact_shadow_tex()
	mat.albedo_color = Color(1.0,1.0,1.0,0.78)
	mat.render_priority = -2
	var mi := MeshInstance3D.new()
	mi.name = "ContactShadow"
	mi.mesh = pm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0.0,y_offset,0.0)
	add_child(mi)
	return {"mesh":mi,"mat":mat,"base_y":y_offset,"base_r":radius}

# Guard the silhouette of a tell or a chained attack. A whiff has a slash
# event too, so only the confirmed hit can move a boss's upper body.
func art_reaction(d) -> float:
	if d.state not in ["approach","recover"] or d.outcome!="":
		impact_tick = -100
		return 0.0
	for e in d.events:
		if e.id=="hit" and (e.action in d.WeaponSpec.ARTS or e.action=="totality"):
			impact_duel = d.get_instance_id()
			impact_tick = d.ticks
			impact_weight = 1.0 if e.action=="totality" else (0.83 if e.action=="tide" else 0.61)
	var t:int = d.ticks-impact_tick
	if impact_duel!=d.get_instance_id() or t<0 or t>=19: return 0.0
	var kick := (0.46+0.54*smoothstep(5,8,t))*(1.0-smoothstep(8,15,t))
	var settle := smoothstep(12,15,t)*(1.0-smoothstep(15,19,t))
	return (kick-0.13*settle)*impact_weight*smoothstep(0,5,d.left)

func finish_metal():
	var metal := ink(STEEL)
	metal.vertex_color_use_as_albedo = true
	metal.metallic = 0.61
	metal.roughness = 0.32
	metal.rim_enabled = true
	metal.rim = 0.21
	metal.rim_tint = 0.68
	var silk := ink(SILK)
	silk.vertex_color_use_as_albedo = true
	silk.roughness = 0.81
	silk.metallic = 0.0

func plate_mesh(rows:Array,flutes:int) -> Mesh:
	var key := str(["plate",rows,flutes])
	if shapes.has(key): return shapes[key]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 24
	var lower := []
	for i in rows.size():
		var row:Array = rows[i]
		var upper := []
		var first:Array = rows[maxi(0,i-1)]
		var last:Array = rows[mini(rows.size()-1,i+1)]
		var height:float = last[0]-first[0]
		var tint := Color(row[3]).srgb_to_linear()
		for j in count:
			var a := j*TAU/count
			var x := sin(a)
			var z := cos(a)
			var ridge := 0.035*cos(flutes*a) if flutes>0 else 0.0
			var inset:float = row[4] if row.size()>4 else 0.0
			var p := Vector3(x*row[1]*(1.0+ridge),row[0],z*row[2]*(1.0+ridge)+inset)
			var along := Vector3(x*(last[1]-first[1]),height,z*(last[2]-first[2]))
			var slope := -0.035*flutes*sin(flutes*a)
			var around := Vector3((z+x*slope)*row[1],0,(z*slope-x)*row[2])
			upper.append([p,around.cross(along).normalized(),tint])
		if i>0:
			for j in count:
				var k := (j+1)%count
				for v in [lower[j],upper[j],upper[k],lower[j],upper[k],lower[k]]:
					tool.set_normal(v[1])
					tool.set_color(v[2])
					tool.add_vertex(v[0])
		lower = upper
	tool.index()
	shapes[key] = tool.commit()
	return shapes[key]

func shell(parent:Node3D,pos:Vector3,rows:Array,flutes:=0) -> MeshInstance3D:
	return place(parent,plate_mesh(rows,flutes),pos,STEEL)

# Woven folds share the same five pivots as the skinned parry and attack clips.
func drape(parent:Node3D,length:float,index:int,enemy:bool):
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var main := Color("751830" if enemy else ("135678" if index%2 else "132f50")).srgb_to_linear()
	var border := Color("cb8747" if enemy else "e3b775").srgb_to_linear()
	var lining := Color("391427" if enemy else "08162d").srgb_to_linear()
	var thread := Color("ff9371" if enemy else "82d6dd").srgb_to_linear()
	var across := [-1.0,-0.92,-0.86,-0.73,-0.67,-0.49,-0.31,-0.12,0.0,0.12,0.31,0.49,0.67,0.73,0.86,0.92,1.0]
	var previous := []
	for t in [0.0,0.08,0.16,0.25,0.34,0.43,0.52,0.59,0.64,0.68,0.71,0.75,0.79,0.82,0.84,0.88,0.915,0.932,0.965,1.0]:
		var row := []
		for u in across:
			var edge := absf(u)
			var span:float = 0.071+t*0.076
			var fold:float = u*3.55+0.34*sin(t*6.0+index)
			var billow:float = sin(t*PI)*0.048+(0.010+0.018*t)*cos(fold)
			var fall:float = t-0.138*edge*t*t*t
			var p := Vector3(u*span+0.016*sin(t*5+index)*t,-fall*length,0.017+billow+0.065*t*t)
			var n := Vector3(0.56*sin(fold),0.09+0.16*cos(t*PI),1).normalized()
			var c := main.lerp(lining,0.25*(1.0-cos(fold))+0.24*(1.0-t))
			if edge>0.91 or t>=0.965: c = border
			elif edge>0.84 or t>=0.915: c = lining
			elif t>=0.82 and t<=0.84: c = border
			elif edge>0.66 and edge<0.74 and t>0.34: c = border.lerp(main,0.47)
			elif edge+absf(t-0.68)*3.6<0.38: c = thread if edge<0.1 else border
			row.append([p,n,c])
		for j in range(1,row.size()):
			if previous.is_empty(): break
			for v in [previous[j-1],previous[j],row[j],previous[j-1],row[j],row[j-1]]:
				tool.set_normal(v[1])
				tool.set_color(v[2])
				tool.add_vertex(v[0])
		previous = row
	tool.index()
	ink(SILK).cull_mode = BaseMaterial3D.CULL_DISABLED
	place(parent,tool.commit(),Vector3.ZERO,SILK)

func pauldron(arm:Node3D,plate:String,pale:String,gold:String):
	shell(arm,Vector3.ZERO,[
		[-0.194,0.083,0.080,plate],[-0.188,0.148,0.148,gold],[-0.173,0.150,0.148,gold],
		[-0.163,0.149,0.143,plate],[-0.117,0.161,0.159,plate],[-0.112,0.174,0.166,gold],
		[-0.097,0.177,0.166,gold],[-0.087,0.170,0.164,plate],[-0.033,0.186,0.168,plate],
		[-0.024,0.207,0.193,gold],[-0.006,0.212,0.198,gold],[0.005,0.209,0.193,plate],
		[0.020,0.204,0.192,plate],[0.033,0.201,0.185,pale],[0.079,0.177,0.161,pale],
		[0.115,0.130,0.119,pale],[0.135,0.073,0.071,gold],[0.148,0.001,0.001,plate]
	],8)

func greave(knee:Node3D,ankle:Node3D,plate:String,pale:String,gold:String):
	shell(knee,Vector3(0,-0.192,0),[
		[-0.187,0.068,0.065,plate],[-0.152,0.096,0.095,gold],[-0.133,0.093,0.097,gold],
		[-0.126,0.092,0.094,plate],[-0.088,0.080,0.085,plate],[-0.033,0.082,0.090,plate],
		[0.024,0.098,0.116,plate],[0.078,0.108,0.126,pale],[0.095,0.114,0.128,gold],
		[0.108,0.114,0.128,gold],[0.119,0.110,0.117,plate],[0.168,0.098,0.092,plate],
		[0.191,0.083,0.081,plate]
	],6)
	shell(ankle,Vector3(0,0,-0.05),[
		[-0.076,0.098,0.162,"101024", -0.034],[-0.060,0.111,0.182,"211c2a",-0.038],
		[-0.048,0.113,0.184,gold,-0.038],[-0.038,0.114,0.185,plate,-0.038],
		[0.003,0.112,0.174,plate,-0.032],[0.025,0.106,0.148,plate,-0.016],
		[0.052,0.091,0.107,"101024",0.024],[0.092,0.081,0.081,"101024",0.049]
	])
