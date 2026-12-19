extends "res://art_source/m06_shape.gd"

# D. Separate contour study using the same attachment IDs and replay sockets.
const INK := "111723"
const LAPIS := "192d44"
const JADE := "2b8c98"
const LINEN := "d1e1dd"
const FROST := "e4f4ff"
const HAIR := "8299bb"
const ASH := "29202f"
const WINE := "731e38"
const COPPER := "c99155"
const EDGE := "eed09a"
var cloth_mat := "fefefe"
var hair_mat := "fcfcfc"
var scarf:Node3D

func _init(style:int,enemy:bool):
	super(style,enemy)
	plate = ASH if foe else LAPIS
	ivory = "9f5851" if foe else LINEN
	brass = COPPER if foe else "c8a363"
	textile = WINE if foe else JADE
	light = "+ff5226" if foe else "+45e3fc"
	finish_metal()
	for tint in [cloth_mat,hair_mat]:
		var m := ink(tint)
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.79 if tint==cloth_mat else 0.51
		m.metallic = 0.0
	ink(STEEL).roughness = 0.38
	ink(STEEL).metallic = 0.46
	ink(light).emission_energy_multiplier = 1.16
	var spine := pivot("spine")
	coat(spine)
	var head := pivot("head")
	if foe: helm(head)
	else: wanderer(head)
	var halo := pivot("crown")
	if foe:
		broken_dial(halo)
		wing_root = pivot("wings")
		wings()
	var mantle := pivot("mantle")
	clasp(mantle)
	for i in 5: tails(pivot("hem"+str(i)),i-2)
	for s in [-1,1]:
		var suffix := "_L" if s<0 else "_R"
		sleeve(pivot("arm"+suffix),pivot("elbow"+suffix),s)
		riding_boot(pivot("thigh"+suffix),pivot("knee"+suffix),pivot("foot"+suffix),s)
	left_hand = pivot("hand_L")
	glove(left_hand,-1)
	var grip := pivot("grip_R")
	glove(grip,1)
	weapon = joint(grip,Vector3.ZERO)
	edge(weapon,false)
	if not foe:
		twin = joint(grip,Vector3.ZERO)
		edge(twin,true)
		var second := pivot("grip_L")
		edge(second,true)
		glove(second,-1)
		equip(false)

# Tapered cubic section. The normal of the wide face follows a guide instead of
# twisting with the curvature. Keep the tips finite so their normals are defined.
func sweep(p:Node3D,a:Vector3,b:Vector3,c:Vector3,d:Vector3,w:float,depth:float,base:String,tip:String,mat:String=STEEL,guide:=Vector3.FORWARD,end_width:=0.018):
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var old := []
	var first := Color(base).srgb_to_linear()
	var last := Color(tip).srgb_to_linear()
	var axis := Vector3.RIGHT
	for i in 11:
		var t := i*0.1
		var pos := a.bezier_interpolate(b,c,d,t)
		var along := a.bezier_derivative(b,c,d,t).normalized()
		var right := along.cross(guide)
		if right.length_squared()<0.001: right = along.cross(Vector3.UP if absf(along.y)<0.8 else Vector3.RIGHT)
		right = right.normalized()
		if i>0 and right.dot(axis)<0: right = -right
		axis = right
		var out := right.cross(along)
		var scale_at := lerpf(1.0,end_width,t*t)*(1.0+0.22*sin(PI*t))
		var ring := []
		for j in 8:
			var angle := j*TAU/8.0
			var dir := right*sin(angle)
			var front := out*cos(angle)
			var v := pos+(dir*w+front*depth)*scale_at
			var n := (dir*depth+front*w).normalized()
			var tint := first.lerp(last,t)
			if j in [2,6]: tint = tint.lerp(last,0.55)
			ring.append([v,n,tint])
		if i>0:
			for j in 8:
				var k := (j+1)%8
				for v in [old[j],ring[j],ring[k],old[j],ring[k],old[k]]:
					mesh.set_normal(v[1])
					mesh.set_color(v[2])
					mesh.add_vertex(v[0])
		old = ring
	mesh.index()
	place(p,mesh.commit(),Vector3.ZERO,mat)

func coat(p:Node3D):
	var suit := joint(p,Vector3.ZERO)
	if foe: suit.scale = Vector3(1.21,1,1.14)
	shell(suit,Vector3.ZERO,[
		[-0.104,0.152,0.102,INK],[-0.059,0.174,0.121,INK],[0.025,0.156,0.12,plate],
		[0.091,0.134,0.106,plate],[0.15,0.13,0.1,plate],[0.215,0.138,0.105,plate],
		[0.322,0.177,0.128,plate],[0.383,0.195,0.142,plate,-0.008],
		[0.434,0.213,0.126,plate],[0.489,0.206,0.11,plate],[0.535,0.131,0.098,INK],
		[0.568,0.071,0.069,INK],[0.69,0.069,0.062,INK]],4)
	var belt := joint(suit,Vector3(0,0.077,0))
	belt.rotation.z = 0.108
	shell(belt,Vector3.ZERO,[
		[-0.041,0.164,0.126,brass],[-0.034,0.166,0.127,INK],[0.006,0.157,0.12,INK],
		[0.013,0.153,0.119,brass],[0.017,0.151,0.118,brass],[0.021,0.15,0.117,INK],
		[0.034,0.148,0.113,INK]])
	hoop(belt,Vector3(-0.05,0,-0.126),0.031,0.006,brass).rotation.x = PI/2
	for s in [-1,1]:
		var edge_length := 0.31 if foe else 0.207
		sweep(suit,Vector3(s*0.054,0.041,-0.114),Vector3(s*0.098,0.021,-0.152),
			Vector3(s*0.143,-0.065,-0.148),Vector3(s*0.189,-edge_length,-0.104),0.079,0.013,plate,INK,cloth_mat)
		sweep(suit,Vector3(s*0.011,0.04,-0.131),Vector3(s*0.031,-0.044,-0.154),
			Vector3(s*0.082,-0.081,-0.159),Vector3(s*0.189,-edge_length,-0.104),0.007,0.003,brass,plate)
		var lapel := joint(suit,Vector3.ZERO)
		sweep(lapel,Vector3(s*0.147,0.51,-0.072),Vector3(s*0.175,0.413,-0.156),Vector3(s*0.044,0.352,-0.192),
			Vector3(-s*0.036,0.053,-0.104),0.039,0.011,plate,INK,cloth_mat)
		sweep(lapel,Vector3(s*0.12,0.508,-0.094),Vector3(s*0.129,0.403,-0.194),Vector3(s*0.014,0.31,-0.166),
			Vector3(-s*0.033,0.101,-0.122),0.005,0.004,EDGE,brass)
		# A continuous seam from shoulder to hip instead of belts around the torso.
		for z in [-1,1]:
			sweep(suit,Vector3(s*0.188,0.487,z*0.065),Vector3(s*0.106,0.355,z*0.149),Vector3(s*0.062,0.228,z*0.101),
				Vector3(s*0.117,0.113,z*0.07),0.009,0.004,brass,plate)
		for i in 3:
			var y := 0.163+i*0.042
			sweep(suit,Vector3(s*(0.061+i*0.009),y+0.018,-0.108),Vector3(s*0.042,y,-0.121),
				Vector3(s*0.02,y,-0.129),Vector3(0,y-0.022,-0.124),0.004,0.003,brass,EDGE)
	if foe:
		for s in [-1,1]:
			for i in 4:
				var y := 0.415-0.043*i
				sweep(suit,Vector3(s*0.162,y+0.028,-0.078),Vector3(s*0.14,y+0.02,-0.17),Vector3(s*0.066,y-0.013,-0.184),
					Vector3(0,y-0.114,-0.16),0.036,0.014,ASH,"945349")
		shard(suit,Vector3(0,0.317,-0.188),0.036,0.17,brass).rotation.z = PI
		shard(suit,Vector3(0,0.316,-0.215),0.01,0.103,light).rotation.z = PI
	else:
		sweep(suit,Vector3(-0.174,0.494,-0.063),Vector3(-0.193,0.431,-0.232),Vector3(0.096,0.411,-0.196),
			Vector3(0.156,0.513,-0.066),0.064,0.023,INK,JADE,cloth_mat,Vector3.FORWARD,0.66)
		shard(suit,Vector3(-0.106,0.453,-0.149),0.021,0.065,brass).rotation.z = PI
	shell(suit,Vector3.ZERO,[[0.512,0.124,0.107,plate],[0.545,0.141,0.12,plate],
		[0.555,0.138,0.117,brass],[0.56,0.138,0.116,brass],[0.565,0.135,0.115,INK],
		[0.604,0.104,0.092,INK,0.022],[0.632,0.12,0.102,plate,0.035],
		[0.635,0.123,0.104,brass,0.035],[0.641,0.11,0.093,INK,0.035]])

func wanderer(p:Node3D):
	# Slim three-quarter mask. Leave forehead, hairline and the eyes free.
	shell(p,Vector3.ZERO,[[-0.114,0.038,0.044,"986954",-0.03],[-0.084,0.064,0.076,"deac88",-0.022],
		[-0.032,0.09,0.099,"f0c49f",-0.011],[0.012,0.092,0.104,"e8bd9d"],
		[0.071,0.097,0.106,"c18e75"],[0.113,0.07,0.084,HAIR],[0.133,0.017,0.015,FROST]])
	shell(p,Vector3.ZERO,[[-0.127,0.038,0.05,INK,-0.031],[-0.105,0.062,0.073,INK,-0.028],
		[-0.083,0.078,0.088,plate,-0.025],[-0.062,0.087,0.102,INK,-0.015],
		[-0.031,0.094,0.113,INK,-0.013],[-0.026,0.096,0.113,brass,-0.013]],4)
	for s in [-1,1]:
		var eye := joint(p,Vector3(s*0.038,-0.004,-0.101))
		eye.rotation = Vector3(0,-0.38*s,0.105*s)
		facet(eye,Vector3.ZERO,[-0.027,0.002,0,0.007,0.028,0.004,0,-0.006],0.004,"e4e3db")
		shard(eye,Vector3(0,0,-0.004),0.007,0.008,"11425c")
		shard(eye,Vector3(0,0.014,0),0.005,0.043,INK).rotation.z = s*-1.36
		sweep(p,Vector3(s*0.088,-0.028,-0.069),Vector3(s*0.074,-0.046,-0.104),Vector3(s*0.037,-0.074,-0.122),
			Vector3(0,-0.094,-0.109),0.004,0.003,brass,LINEN)
	shell(p,Vector3(0,0.05,0.013),[[-0.069,0.092,0.091,HAIR],[0.009,0.115,0.119,HAIR],
		[0.063,0.091,0.096,"bed6e8"],[0.089,0.061,0.058,FROST],[0.104,0.002,0.002,FROST]])
	# Stagger strand roots around the part. Sweep the longer locks behind the ear.
	for i in 19:
		var a := i*TAU/19
		var x := sin(a)
		var z := cos(a)
		var n := Vector3(x,0,z)
		var side := Vector3(z,0,-x)
		var tip := Vector3(0,-0.065-0.031*sin(i*3.17)+maxf(-z,0)*0.065,0.035)+n*0.137+side*0.048
		sweep(p,Vector3(-0.036,0.122,0.021),n*0.082+Vector3(-0.032,0.171,0.017),
			n*0.143+Vector3(0,0.074,0),tip,0.042,0.019,FROST,HAIR,hair_mat,n)
	for i in 8:
		var x := float(i)/7.0
		sweep(p,Vector3(-0.06,0.094,-0.041),Vector3(-0.018+0.115*x,0.191,-0.123),
			Vector3(-0.062+0.191*x,0.039,-0.162+0.036*x),Vector3(-0.104+0.247*x,0.014-0.051*absf(x-0.47),-0.11+0.055*x),
			0.024,0.012,FROST,"aec0de",hair_mat)
	for i in 6:
		var s := -1.0 if i%2==0 else 1.0
		sweep(p,Vector3(-0.042,0.101,0.031),Vector3(0,0.168,0.106),Vector3(s*0.071,0.034,0.212),
			Vector3(s*(0.127+0.014*i),-0.043-0.018*i,0.174+0.018*i),0.033,0.017,FROST,HAIR,hair_mat)

func helm(p:Node3D):
	shell(p,Vector3.ZERO,[[-0.185,0.012,0.019,brass,-0.116],[-0.137,0.076,0.073,ASH,-0.066],
		[-0.057,0.112,0.126,INK,-0.013],[0.038,0.125,0.142,INK],
		[0.111,0.104,0.119,ASH,0.012],[0.168,0.049,0.066,brass,0.043],[0.237,0.001,0.002,brass,0.096]],5)
	for s in [-1,1]:
		sweep(p,Vector3(s*0.087,0.037,-0.084),Vector3(s*0.17,0.091,0.08),Vector3(s*0.29,0.114,0.304),
			Vector3(s*0.341,0.371,0.42),0.059,0.042,ASH,COPPER)
		sweep(p,Vector3(s*0.105,0.05,-0.107),Vector3(s*0.204,0.073,0.031),Vector3(s*0.319,0.152,0.321),
			Vector3(s*0.341,0.371,0.42),0.012,0.011,COPPER,EDGE)
		sweep(p,Vector3(s*0.089,0.141,-0.03),Vector3(s*0.097,0.123,-0.182),Vector3(s*0.039,-0.113,-0.151),
			Vector3(0,-0.209,-0.158),0.037,0.036,brass,ASH)
		shard(p,Vector3(s*0.048,-0.003,-0.153),0.012,0.089,light).rotation.z = -s*1.19
		for j in 3:
			sweep(p,Vector3(s*0.109,0.005-j*0.033,-0.036),Vector3(s*0.119,0,0.076),
				Vector3(s*0.155,0.057-j*0.046,0.173),Vector3(s*0.214,0.153-j*0.065,0.263),0.023,0.012,WINE,COPPER)
	shard(p,Vector3(0,0.06,-0.153),0.016,0.193,light).rotation.z = PI

func broken_dial(p:Node3D):
	# Two offset arcs leave the helm readable at the top of a windup.
	for s in [-1,1]:
		var arc := joint(p,Vector3(s*0.032,0,0))
		arc.rotation.z = 0.29
		for j in 15:
			var a := 0.244+j*0.155
			var b := a+0.154
			var r:float = 0.479+0.044*s
			var start := Vector3(s*sin(a),cos(a),0)*r
			var end := Vector3(s*sin(b),cos(b),0)*r
			var segment := column(arc,(start+end)*0.5,0.008,0.008,start.distance_to(end),brass)
			segment.basis = Basis(Quaternion(Vector3.UP,start.direction_to(end)))
			if j%4==0:
				shard(arc,start,0.015,0.045 if j else 0.121,brass).rotation.z = -s*a

func wings():
	for s in [-1,1]:
		for i in 8:
			var a := 0.53+i*0.227
			var tip := Vector3(s*(sin(a)*1.42+0.35),cos(a)*1.59-0.116,0.49+0.063*i)
			var start := Vector3(0.095*s,0.126,0.093+i*0.021)
			var elbow := Vector3(0.48*s,0.38-i*0.079,0.15)
			var fan := Vector3(s*1.15,cos(a)*1.08+0.112,0.469)
			sweep(wing_root,start,elbow,fan,tip,0.097,0.032,INK,"7e3641")
			sweep(wing_root,start+Vector3.FORWARD*0.035,elbow-Vector3(0,0,0.063),fan-Vector3(0,0,0.051),
				tip,0.018,0.009,COPPER,EDGE)

func clasp(p:Node3D):
	var mark := joint(p,Vector3(0,-0.079,0.023))
	for i in 2:
		var diamond := joint(mark,Vector3.ZERO)
		diamond.rotation.z = PI*i
		shard(diamond,Vector3.ZERO,0.048,0.116,brass)
		shard(diamond,Vector3(0,0,0.018),0.036,0.094,plate)
		shard(diamond,Vector3(0,0,0.042),0.017,0.066,light)
	for s in [-1,1]:
		sweep(p,Vector3(s*0.155,0.013,-0.082),Vector3(s*0.144,-0.069,0.03),Vector3(s*0.028,-0.12,0.003),
			Vector3(0,-0.211,-0.023),0.018,0.006,brass,INK)
	if foe: return
	scarf = joint(p,Vector3(0.092,0.064,-0.085))
	for j in 2:
		var end := Vector3(0.407+0.131*j,-0.648+0.164*j,0.598+0.184*j)
		sweep(scarf,Vector3.ZERO,Vector3(0.04,0.034,0.424),Vector3(0.284,-0.679,0.368+j*0.27),end,
			0.015 if j else 0.026,0.004,JADE,"8dd1da",cloth_mat,Vector3.BACK,0.17)

# Five curved coat panels start at the belt. They use the live hem frames for sway.
func tails(p:Node3D,s:int):
	var start := Vector3(-s*0.022,-0.414,-0.172)
	var n := absf(s)*0.5
	var length := (0.911 if foe else 0.818)-n*0.204+s*0.039
	var end := Vector3(s*0.074-(0.184 if foe else 0.088),-0.414-length,0.181+s*0.051)
	var a := Vector3(0.019*s,-0.698,-0.143)
	var b := Vector3(0.057*s-0.079,-0.89,0.116)
	var width := 0.101 if foe else 0.074
	sweep(p,start,a,b,end,width,0.012,plate,WINE if foe else "203b51",cloth_mat,Vector3.BACK,0.036)
	for side in [-1,1]:
		var offset := Vector3(width*side*0.79,0,0.014)
		sweep(p,start+offset,a+offset,b+offset*0.64,end,0.004,0.003,brass,EDGE,cloth_mat,Vector3.BACK)

func sleeve(arm:Node3D,elbow:Node3D,s:int):
	var fabric := joint(arm,Vector3.ZERO)
	if foe: fabric.scale = Vector3(1.2,1,1.19)
	shell(fabric,Vector3.ZERO,[[-0.341,0.049,0.053,INK],[-0.28,0.05,0.056,plate],[-0.264,0.061,0.061,INK],
		[-0.25,0.063,0.071,plate],[-0.236,0.055,0.061,plate],[-0.166,0.065,0.076,plate],
		[-0.098,0.069,0.085,plate],[-0.053,0.078,0.091,plate],[0.028,0.076,0.079,plate],
		[0.067,0.05,0.057,plate],[0.076,0.003,0.006,INK]],5)
	if foe or s<0:
		var n := 4 if foe else 2
		for j in n:
			var a := Vector3(-s*0.069,0.05-j*0.028,-0.01)
			var b := Vector3(s*0.052,0.108-j*0.036,-0.032)
			var c := Vector3(s*0.114,0.063-j*0.056,0.013)
			var d := Vector3(s*(0.271 if foe else 0.159),0.19-j*0.087,0.167) if foe and s<0 else Vector3(s*0.109,-0.052-j*0.065,0.068)
			sweep(arm,a,b,c,d,0.106,0.028,plate,ivory,STEEL,Vector3.UP)
			sweep(arm,a+Vector3.FORWARD*0.074,b+Vector3.FORWARD*0.121,c+Vector3.FORWARD*0.101,d,0.006,0.006,COPPER,EDGE)
	else:
		sweep(arm,Vector3(-0.047,0.024,-0.054),Vector3(0.066,-0.026,-0.128),Vector3(0.082,-0.132,-0.062),
			Vector3(0.066,-0.156,0.02),0.016,0.007,brass,LAPIS)
	shell(elbow,Vector3.ZERO,[[-0.295,0.036,0.042,INK],[-0.26,0.041,0.046,INK],
		[-0.248,0.043,0.047,brass],[-0.239,0.043,0.047,brass],[-0.231,0.041,0.046,plate],
		[-0.108,0.059,0.066,plate],[-0.086,0.064,0.073,ivory],[-0.076,0.063,0.07,brass],
		[-0.067,0.061,0.063,plate],[-0.014,0.051,0.056,INK],[0.022,0.041,0.045,INK]],5)
	sweep(elbow,Vector3(s*0.017,-0.231,-0.041),Vector3(s*0.029,-0.192,-0.061),
		Vector3(s*0.064,-0.11,-0.064),Vector3(s*0.091,0.034,-0.034),0.023,0.013,plate,brass)

func riding_boot(upper:Node3D,knee:Node3D,foot:Node3D,s:int):
	shell(upper,Vector3.ZERO,[[-0.492,0.046,0.057,INK],[-0.414,0.054,0.069,INK],
		[-0.372,0.058,0.068,plate],[-0.349,0.065,0.074,plate],[-0.318,0.061,0.071,INK],
		[-0.214,0.079,0.081,INK],[-0.124,0.091,0.103,plate],[-0.059,0.088,0.112,plate],[0.033,0.074,0.091,INK]])
	shell(knee,Vector3.ZERO,[[-0.394,0.043,0.046,INK],[-0.367,0.045,0.052,brass],[-0.355,0.047,0.053,plate],
		[-0.313,0.042,0.05,INK],[-0.239,0.049,0.06,plate,0.006],[-0.142,0.069,0.082,plate,0.014],
		[-0.086,0.068,0.079,plate,0.012],[-0.069,0.071,0.086,brass],[-0.059,0.066,0.08,plate],
		[0.002,0.062,0.072,plate],[0.044,0.053,0.054,INK]],6)
	sweep(knee,Vector3(s*0.023,0.023,-0.054),Vector3(s*0.012,-0.078,-0.118),
		Vector3(s*0.041,-0.204,-0.061),Vector3(s*0.024,-0.324,-0.048),0.031,0.011,brass,plate)
	shell(foot,Vector3.ZERO,[[-0.076,0.055,0.134,INK,-0.066],[-0.06,0.06,0.141,INK,-0.068],
		[-0.054,0.063,0.141,brass,-0.068],[-0.047,0.064,0.141,plate,-0.068],
		[-0.013,0.063,0.119,INK,-0.054],[0.017,0.057,0.083,INK,-0.025],
		[0.047,0.046,0.054,INK],[0.066,0.043,0.048,plate]])

func glove(p:Node3D,s:int):
	var base := joint(p,Vector3.ZERO)
	base.scale = Vector3(0.74,0.82,0.84)
	fist(base,s)

func edge(p:Node3D,dual:bool):
	var h := 1.13 if dual else (1.92 if foe else 1.56)
	var w := 0.054 if foe else 0.029
	var bend := 0.091 if dual else 0.0
	var tip := Vector3(bend,h,0)
	var a := Vector3(0,0.135,0)
	var b := Vector3(-0.019,h*0.36,0)
	var c := Vector3(-0.008,h*0.81,0)
	sweep(p,a,b,c,tip,w,0.013,"98b2c1",FROST)
	for s in [-1,1]:
		sweep(p,a,b+Vector3(0,0,s*0.012),c+Vector3(0,0,s*0.012),tip,w*0.51,0.011,plate,ivory)
		var guard := Vector3(s*0.177,0.232+0.069*s,0)
		sweep(p,a,Vector3(s*0.071,0.183,0),Vector3(s*0.14,0.134,0),guard,0.019,0.012,brass,EDGE)
		shard(p,Vector3(0,0.167,0.019*s),0.021,0.104,light)
	column(p,Vector3(0,-0.018,0),0.019,0.016,0.335,INK,12)
	for i in 10:
		column(p,Vector3(0,-0.163+0.033*i,0),0.02,0.02,0.004,brass)
	shard(p,Vector3(0,-0.178,0),0.023,0.074,brass).rotation.z = PI

# Maintain the pose endpoints while narrowing the shoulders and moving the belt.
# This is a display fit, not a change to the rig or its combat clock.
func span_to(part:Node3D,src:Vector3,dst:Vector3,size:float,thickness:float):
	part.position = src
	part.basis = Basis(Quaternion(Vector3.DOWN,src.direction_to(dst)))
	part.scale = Vector3(thickness,src.distance_to(dst)/size,thickness)

func fit(standing:bool):
	var body:Node3D = bones.spine
	for i in 5:
		var flap:Node3D = bones["hem"+str(i)]
		var s := i-2
		flap.position = body.transform*Vector3(s*0.071,0.071,0.108-0.022*absf(s))-flap.basis*Vector3(-s*0.022,-0.414,-0.172)
	for s in [-1,1]:
		var id := "_L" if s<0 else "_R"
		var arm:Node3D = bones["arm"+id]
		var fore:Node3D = bones["elbow"+id]
		var shoulder := body.transform*Vector3((0.259 if foe else 0.204)*s,0.46,0)
		var wrist:Vector3 = left_hand.position if s<0 and left_hand.visible else bones["grip"+id].position
		var middle := fore.position
		if not standing:
			middle += body.basis.x*s*(-0.009 if foe else -0.041)
		span_to(arm,shoulder,middle,0.30,1.0)
		span_to(fore,middle,wrist,0.32,1.12 if foe else 1.0)
		var leg:Node3D = bones["thigh"+id]
		var knee:Node3D = bones["knee"+id]
		var foot:Node3D = bones["foot"+id]
		var hip := leg.position
		hip.x = (0.113 if foe else 0.087)*s
		if not standing: hip.y += 0.036
		span_to(leg,hip,knee.position,0.46,1.11 if foe else 1.0)
		span_to(knee,knee.position,foot.position,0.401,1.12 if foe else 1.0)

func follow(actor):
	super.follow(actor)
	if not foe:
		# Follow the shared mantle and outer fold, including on frozen ticks.
		var sway:Vector3 = actor.strips[4].rotation
		scarf.rotation = Vector3(0.37*actor.mantle.rotation.x,0.56*sway.y,1.3*(sway.z-0.26))
	fit(false)

func exhibit(phase:int,dual:bool):
	equip(dual)
	var body:Node3D = bones.spine
	body.position = Vector3(0.017 if foe else -0.046,0.973 if foe else 1.004,0)
	body.rotation = Vector3(-0.142 if foe else -0.057,-0.17 if foe else -0.38,0.063 if foe else -0.078)
	bones.head.transform = body.transform.translated_local(Vector3(0,0.747,0))
	bones.head.rotation = Vector3(-0.135 if foe else -0.069,-0.49 if foe else 0.227,0.04)
	bones.crown.transform = body.transform.translated_local(Vector3(0,0.764,0.263))
	bones.mantle.transform = body.transform.translated_local(Vector3(0,0.509,0.14))
	if foe:
		wing_root.transform = body.transform.translated_local(Vector3(0,0.358,0.23))
		wing_root.visible = phase==2
	for i in 5:
		var s := i-2
		bones["hem"+str(i)].rotation = Vector3(-0.228,0.104*s,s*0.069+(0.107 if foe else -0.124))
	for s in [-1,1]:
		var id := "_R" if s>0 else "_L"
		bones["thigh"+id].position = Vector3(0.105*s,body.position.y,0)
		bones["knee"+id].position = Vector3(0.149*s-0.042,0.53,-0.131+0.126*s)
		var foot:Node3D = bones["foot"+id]
		foot.position = Vector3((0.258 if foe else 0.156)*s,0.077,s*0.249)
		foot.rotation.y = -s*0.246
		var shoulder:Vector3 = body.transform*Vector3((0.259 if foe else 0.204)*s,0.46,0)
		var elbow := shoulder+Vector3((0.143 if foe else 0.084)*s,-0.283,0.081)
		bones["elbow"+id].position = elbow
		var wrist := elbow+Vector3(s*0.073,-0.243,-0.226 if s==1 or dual else -0.126)
		if s<0: left_hand.position = wrist
		if s>0 or dual:
			var grip:Node3D = bones["grip"+id]
			grip.position = wrist
			var aim := Vector3(s*0.66,-0.248,-0.614) if foe else Vector3(s*0.827,-0.363,-0.341)
			grip.basis = Basis(Quaternion(Vector3.UP,aim.normalized()))*Basis(Vector3.UP,s*0.14)
	fit(true)
