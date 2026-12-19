extends "res://game/art/regalia.gd"
# M06.2 silhouette studies only. Coordinates are local to the 1.9 m Warden.
# A swept, B fortified, C split arc. These pieces never enter the released scene.
const DARK := "121529"
const PALETTES := [
	["163755","d6ebfa","dcb775","1a95b5"], ["223350","ecdfbd","bc8046","266b9c"],
	["17223d","7194b8","ebc386","484098"], ["331a33","984158","d89452","631136"],
	["392534","be7764","efaa55","7d2630"], ["231a32","804969","dd9567","590e42"]
]
var design:int
var foe:bool
var plate:String
var ivory:String
var brass:String
var textile:String
var light:String
var bones := {}
var weapon:Node3D
var twin:Node3D
var left_hand:Node3D
var wing_root:Node3D
var span:float

func pivot(id:String) -> Node3D:
	var p := joint(self,Vector3.ZERO)
	p.name = id
	bones[id] = p
	return p

func _init(style:int,enemy:bool):
	design = style
	foe = enemy
	if style==3: return # The separate fitted-coat study builds its own pieces.
	var palette:Array = PALETTES[style+(3 if foe else 0)]
	plate = palette[0]
	ivory = palette[1]
	brass = palette[2]
	textile = palette[3]
	light = "+ff4e28" if foe else "+3decff"
	span = [0.91,1.16,0.99][style]
	finish_metal()
	for tint in [ivory,brass,plate,DARK,textile]:
		var m := ink(tint)
		m.metallic = 0.68 if tint==brass else (0.0 if tint==textile else 0.34)
		m.roughness = 0.78 if tint==textile else 0.39
		m.rim_enabled = true
		m.rim = 0.23
	ink(STEEL).roughness = 0.43
	ink(light).emission_energy_multiplier = 1.22
	var body := pivot("spine")
	cuirass(body)
	visor(pivot("head"))
	cloak(pivot("mantle"))
	headdress(pivot("crown"))
	if foe:
		wing_root = pivot("wings")
		plumes()
	for s in [-1,1]:
		var suffix := "_L" if s<0 else "_R"
		limb(pivot("arm"+suffix),pivot("elbow"+suffix),s)
		boot(pivot("thigh"+suffix),pivot("knee"+suffix),pivot("foot"+suffix),s)
	left_hand = pivot("hand_L")
	fist(left_hand,-1)
	var grip := pivot("grip_R")
	fist(grip,1)
	weapon = joint(grip,Vector3.ZERO)
	blade(weapon,false)
	if not foe:
		twin = joint(grip,Vector3.ZERO)
		blade(twin,true)
		var second := pivot("grip_L")
		blade(second,true)
		fist(second,-1)
		equip(false)

func equip(dual:bool):
	if foe: return
	twin.visible = dual
	bones.grip_L.visible = dual
	weapon.visible = not dual
	left_hand.visible = not dual

# A tapered metal rib with a narrow enamel face. Paths may turn at each joint.
func rib(parent:Node3D,points:Array,widths:Array,base:String,inset:String):
	for i in range(1,points.size()):
		var step:Vector3 = points[i]-points[i-1]
		var mid:Vector3 = (points[i]+points[i-1])*0.5
		var shaft := column(parent,mid,widths[i-1],widths[i],step.length()+0.002,base,8)
		shaft.basis = Basis(Quaternion(Vector3.UP,step.normalized()))
		for z in [-1,1]:
			var a:Vector3 = points[i-1]+Vector3.BACK*widths[i-1]*z*0.96
			var b:Vector3 = points[i]+Vector3.BACK*widths[i]*z*0.96
			var line := column(parent,(a+b)/2,widths[i-1]*0.28,widths[i]*0.28,a.distance_to(b),inset,6)
			line.basis = Basis(Quaternion(Vector3.UP,a.direction_to(b)))

func cuirass(p:Node3D):
	var waist:float = [0.161,0.20,0.17][design]
	var chest := 0.264*span
	var hip:float = [0.201,0.24,0.216][design]
	shell(p,Vector3.ZERO,[
		[-0.103,hip*0.92,0.12,DARK],[-0.035,hip,0.152,plate],[0.031,hip,0.146,plate],
		[0.044,hip,0.15,brass],[0.058,hip-0.003,0.151,brass],[0.069,hip,0.152,DARK],
		[0.104,waist+0.011,0.149,DARK],[0.112,waist+0.012,0.15,brass],[0.127,waist,0.135,plate],
		[0.242,waist+0.013,0.14,plate],[0.277,chest*0.84,0.16,brass],
		[0.286,chest*0.87,0.163,plate],[0.398,chest,0.195,plate],
		[0.476,chest,0.17,plate],[0.524,chest*0.84,0.135,ivory],[0.554,0.11,0.092,DARK]
	],8)
	for i in 3:
		var a := waist+0.015+i*0.008
		shell(p,Vector3.UP*(0.137+i*0.047),[
			[0,a,0.151,brass],[0.008,a,0.151,plate],[0.02,a,0.15,plate],[0.049,a-0.011,0.142,DARK]
		],8)
	for s in [-1,1]:
		var breast := joint(p,Vector3(0.109*s*span,0.4,-0.153))
		breast.rotation = Vector3(0,-0.47*s,0.23*s)
		breast.scale.x = span
		var panel := [-0.126,0.05,0.007,0.108,0.145,0.084,0.119,-0.045,0,-0.139,-0.109,-0.045]
		facet(breast,Vector3.ZERO,panel,0.052,brass)
		facet(breast,Vector3(0,0.008,-0.012),panel,0.053,ivory if design!=2 else plate).scale *= 0.93
		for i in 3:
			var leaf := shard(breast,Vector3(s*(0.019+i*0.025),-0.018,-0.065+i*0.007),0.011,0.083-i*0.01,brass)
			leaf.rotation = Vector3(0.22,-s*0.26,-s*0.51)
		var collar := joint(p,Vector3(s*0.117,0.526,-0.136))
		collar.rotation.z = 0.37*s
		for i in 2:
			var v := facet(collar,Vector3(0,-0.055*i,-0.043-i*0.021),[-0.134,0.026,0.118,0.016,0.078,-0.025,-0.044,-0.066,-0.126,-0.031],0.022,brass if i==0 else plate)
			v.rotation.y = -s*0.35
		var skirt := joint(p,Vector3(s*hip,0.055,-0.044))
		skirt.rotation = Vector3(0.25,-0.95*s,s*(0.31 if design!=2 else 0.43))
		var n := 4 if design==1 else 2
		for i in n:
			var y := -0.075*(n-1-i)
			var flap := joint(skirt,Vector3(0,y,-i*0.012))
			var depth := 0.157 if design==1 else (0.23 if design==2 else 0.145)
			var rim := [-0.115,0.032,0.115,0.032,0.138,-depth*0.54,0,-depth,-0.138,-depth*0.54]
			facet(flap,Vector3.ZERO,rim,0.027,brass)
			facet(flap,Vector3(0,0.005,-0.008),rim,0.027,plate).scale *= 0.93
	for i in [-1,1]:
		shard(p,Vector3(0,0.402,-0.231),0.061,0.122,brass).rotation.z = PI if i==1 else 0.0
	hoop(p,Vector3(0,0.401,-0.259),0.079,0.006,brass).rotation.x = PI/2
	shard(p,Vector3(0,0.406,-0.268),0.034,0.077,light).rotation.z = PI
	var tail := facet(p,Vector3(0,0.092,-0.165),[-0.081,0,0.081,0,0.076,-0.31,0,-0.45,-0.073,-0.325],0.026,textile)
	tail.rotation.x = 0.19
	shard(tail,Vector3(0,-0.263,-0.029),0.018,0.124,brass).rotation.z = PI
	shard(p,Vector3(0,0.085,-0.2),0.064,0.068,brass)
	var high := 0.65 if design==2 else 0.599
	shell(p,Vector3.ZERO,[[0.505,0.18,0.15,DARK],[0.534,0.209,0.18,brass],
		[0.55,0.206,0.179,textile],[high,0.188,0.16,textile,0.023],
		[high+0.009,0.196,0.164,brass,0.023],[high+0.016,0.11,0.103,DARK]],6)

func visor(p:Node3D):
	var crown_color := plate if design!=1 else ivory
	var head := joint(p,Vector3(0,-0.015,0))
	head.scale.x = 1.08 if design==1 else 0.95
	shell(head,Vector3.ZERO,[
		[-0.161,0.071,0.116,DARK,-0.016],[-0.127,0.116,0.133,brass],
		[-0.109,0.13,0.144,plate],[-0.04,0.14,0.151,plate],[-0.009,0.141,0.157,DARK],
		[0.034,0.151,0.169,DARK],[0.043,0.158,0.173,brass],[0.058,0.159,0.175,crown_color],
		[0.109,0.139,0.146,crown_color],[0.154,0.108,0.108,crown_color],[0.184,0.057,0.061,crown_color],
		[0.196,0.001,0.001,brass]],6)
	for s in [-1,1]:
		var mask := joint(head,Vector3(0.077*s,-0.051,-0.131))
		mask.rotation.y = -0.51*s
		facet(mask,Vector3.ZERO,[-0.065,0.048,0.065,0.048,0.058,-0.056,0,-0.137,-0.055,-0.061],0.043,ivory if design!=1 else plate)
		for i in 3:
			shard(mask,Vector3((i-1)*0.02,-0.027,-0.039),0.005,0.031,DARK)
		var slit := facet(head,Vector3(0,0.01,-0.171),[0,-0.009,s*0.115,0.031,s*0.089,0.004,s*0.035,-0.012],0.009,light)
		slit.rotation.y = -s*0.25
		shard(head,Vector3(s*0.062,0.042,-0.158),0.021,0.112,brass).rotation.z = -s*1.22
		var crest := joint(head,Vector3(s*0.134,0.016,0))
		if design==0:
			for j in 3:
				var length := 0.293-j*0.058+(0.127 if foe else 0.0)
				var fin := shard(crest,Vector3(0,0.007-j*0.034,0.049),0.034,length,brass if j==1 else ivory)
				fin.rotation = Vector3(0.68+j*0.22,0,-s*(0.61 if foe else 0.43))
		elif design==1:
			column(crest,Vector3.ZERO,0.069,0.069,0.057,brass,10).rotation.z = PI/2
			if foe:
				rib(crest,[Vector3.ZERO,Vector3(s*0.131,0.088,0),Vector3(s*0.247,0.26,0.037),
					Vector3(s*0.223,0.396,0.055)],[0.075,0.066,0.031,0.001],brass,plate)
		else:
			var h := 0.424 if foe else 0.299
			rib(crest,[Vector3.ZERO,Vector3(s*0.072,0.082,0.021),Vector3(s*0.102,h*0.54,0.039),
				Vector3(s*0.086,h*0.77,0.068),Vector3(s*0.023,h,0.083)],[0.041,0.039,0.029,0.019,0.001],ivory,brass)
			shard(crest,Vector3(s*0.014,0.042,-0.004),0.039,h*0.64,brass).rotation.z = -s*0.079
	shard(head,Vector3(0,0.054,-0.171),0.027,0.204,brass).rotation.z = PI
	shard(head,Vector3(0,0.094,-0.166),0.014,0.063,light)
	if design==1:
		var ridge := facet(head,Vector3(0,0.106,0),[-0.19,-0.043,-0.115,0.153,0.078,0.164,0.212,0.061,0.193,-0.081],0.038,brass)
		ridge.rotation.y = -PI/2
		for j in 13:
			var a := -0.86+0.138*j
			var plume := shard(head,Vector3(0,0.108+0.101*cos(a),0.158*sin(a)),0.034,0.128,textile)
			plume.rotation.x = a

func cloak(back:Node3D):
	for i in 5:
		var flap := pivot("hem"+str(i))
		var side := i-2
		var length:float = [1.07,0.91,1.29][design]-abs(side)*[0.159,0.078,0.225][design]
		if design==0: length -= 0.077*side
		var fabric := joint(flap,Vector3.ZERO)
		fabric.scale.x = [0.89,1.12,1.01][design]
		fabric.rotation.z = side*[0.008,0.1,0.049][design]
		drape(fabric,length,side,foe)
	var mark := joint(back,Vector3(0,-0.163,0.128))
	hoop(mark,Vector3.ZERO,0.133,0.011,brass).rotation.x = PI/2
	for i in 2:
		var face := joint(mark,Vector3.ZERO)
		face.rotation.z = i*PI
		shard(face,Vector3.ZERO,0.093,0.21,brass)
		shard(face,Vector3.BACK*0.036,0.072,0.169,plate)
		shard(face,Vector3.BACK*0.081,0.032,0.092,light)

func headdress(back:Node3D):
	if not foe: return
	var r:float = [0.46,0.515,0.568][design]
	hoop(back,Vector3.ZERO,r,0.009 if design!=1 else 0.024,brass).rotation.x = PI/2
	if design==2:
		hoop(back,Vector3.ZERO,r-0.051,0.005,ivory).rotation.x = PI/2
	var count:int = [12,8,16][design]
	for i in count:
		var spoke := joint(back,Vector3.ZERO)
		spoke.rotation.z = i*TAU/count
		var h := 0.158 if i%4==0 else 0.066
		shard(spoke,Vector3(0,r,0),0.023 if design!=1 else 0.061,h,brass)
		shard(spoke,Vector3(0,r,-0.021),0.013,h*0.8,light)

func plumes():
	for s in [-1,1]:
		for j in 7:
			var feather := joint(wing_root,Vector3(s*0.174,0.06,0.08+j*0.051))
			feather.rotation.z = -s*([0.69,0.83,0.51][design]+j*0.219)
			var h:float = [1.81,1.58,1.92][design]-j*(0.121 if design!=1 else 0.083)
			var w := 0.178 if design==1 else 0.113
			var offset:float = s*(0.46 if design==2 else 0.19)
			var edge := [-0.046,0,0.043,0,w,h*0.48,offset,h,-w,h*0.55]
			facet(feather,Vector3.ZERO,edge,0.067,brass)
			facet(feather,Vector3(0,0.031,-0.029),edge,0.07,plate).scale *= 0.937
			rib(feather,[Vector3(0,0.28,-0.078),Vector3(0,h*0.53,-0.106),Vector3(offset*0.84,h*0.91,-0.047)],
				[0.012,0.025,0.002],ivory,light)

func limb(arm:Node3D,elbow:Node3D,s:int):
	shell(arm,Vector3.ZERO,[
		[-0.328,0.065,0.063,DARK],[-0.293,0.075,0.08,DARK],[-0.267,0.074,0.075,brass],
		[-0.256,0.082,0.088,plate],[-0.139,0.086,0.092,plate],[-0.069,0.091,0.088,DARK],
		[0.031,0.084,0.081,DARK]],6)
	var pauldron := joint(arm,Vector3(0.014*s,-0.032,0))
	var width := span*(1.08 if foe else 1.0)
	if design==0: width *= 1.23 if s<0 else 0.84
	pauldron.scale = Vector3(width,width,width)
	pauldron.rotation.z = -s*0.27
	if foe:
		for j in 3:
			var lamella := joint(arm,Vector3(s*(0.081+0.014*j),-0.201+0.043*j,0))
			lamella.rotation.z = s*0.26
			shell(lamella,Vector3.ZERO,[[0,0.068,0.115,brass],[0.009,0.068,0.114,brass],
				[0.015,0.066,0.111,plate],[0.061,0.046,0.094,plate]])
	var depth := 0.116 if design!=1 else 0.164
	shell(pauldron,Vector3.ZERO,[
		[-0.107,depth,0.117,plate],[-0.083,depth+0.02,0.133,brass],
		[-0.072,depth+0.022,0.138,brass],[-0.061,depth+0.014,0.128,plate],
		[-0.011,depth+0.027,0.151,plate],[0.006,depth+0.041,0.16,brass],
		[0.017,depth+0.039,0.16,brass],[0.026,depth+0.031,0.155,ivory],
		[0.068,depth+0.025,0.129,ivory],[0.107,depth-0.014,0.083,ivory],[0.13,0.011,0.01,plate]
	],8)
	if design==1:
		for j in 3:
			var tier := joint(pauldron,Vector3(s*(0.073+0.04*j),0.078-0.048*j,0))
			tier.rotation.z = -s*0.27
			var shape := [-0.144,0.049,0.114,0.042,0.111,-0.043,0,-0.109,-0.145,-0.031]
			facet(tier,Vector3.ZERO,shape,0.123,brass)
			facet(tier,Vector3(0,0.009,0),shape,0.128,plate).scale *= 0.961
			shard(tier,Vector3(0,-0.008,-0.121),0.029,0.056,ivory)
	elif design==2 or s==-1:
		for i in 3:
			var vane := joint(pauldron,Vector3(s*(0.029+i*0.04),0.056-i*0.033,0.037*i))
			vane.rotation = Vector3(0.39+0.12*i,0,-s*(0.21+0.13*i if design==2 else 0.86))
			var h := (0.318 if foe else 0.246)-i*0.026
			shard(vane,Vector3.ZERO,0.062,h,brass)
			shard(vane,Vector3(0,0,-0.019),0.05,h*0.854,plate if design==2 else ivory)
	shell(elbow,Vector3.ZERO,[
		[-0.302,0.052,0.054,DARK],[-0.272,0.057,0.063,brass],[-0.256,0.063,0.068,brass],
		[-0.244,0.061,0.061,plate],[-0.141,0.081,0.081,plate],[-0.086,0.091,0.092,ivory],
		[-0.074,0.093,0.094,brass],[-0.062,0.091,0.092,plate],[-0.006,0.078,0.084,DARK],
		[0.041,0.062,0.055,DARK]],6)
	var bracer := shard(elbow,Vector3(s*0.045,-0.126,-0.059),0.052,0.113,ivory)
	bracer.rotation = Vector3(0,-s*0.71,PI)

func boot(thigh:Node3D,knee:Node3D,foot:Node3D,s:int):
	shell(thigh,Vector3.ZERO,[[-0.483,0.064,0.075,DARK],[-0.425,0.076,0.08,DARK],
		[-0.391,0.088,0.087,brass],[-0.382,0.089,0.088,plate],[-0.304,0.087,0.098,plate],
		[-0.221,0.097,0.106,DARK],[-0.104,0.119,0.122,DARK],[0.025,0.104,0.106,DARK]],6)
	greave(knee,foot,plate,ivory,brass)
	shard(knee,Vector3(0,-0.014,-0.098),0.099,0.153,brass).rotation.z = PI
	shard(knee,Vector3(0,-0.011,-0.118),0.081,0.134,plate).rotation.z = PI
	shard(knee,Vector3(0,-0.029,-0.164),0.023,0.063,ivory)
	shard(knee,Vector3(s*0.028,-0.199,-0.089),0.038,0.129,brass).rotation.z = PI+s*0.17

func fist(p:Node3D,s:int):
	var palm := joint(p,Vector3.ZERO)
	palm.rotation.y = s*0.25
	column(palm,Vector3.ZERO,0.055,0.052,0.134,DARK,10)
	for i in 4:
		var y := 0.045-0.03*i
		column(palm,Vector3(0,y,-0.008),0.058,0.057,0.024,plate,10)
		column(palm,Vector3(0,y,-0.057),0.013,0.013,0.054,brass if i==0 else plate).rotation.z = PI/2
	column(palm,Vector3(s*0.041,0.019,-0.032),0.018,0.022,0.079,brass).rotation.z = s*0.68

func blade(p:Node3D,dual:bool):
	var tip := 1.13 if dual else (1.92 if foe else 1.56)
	var w:float = [0.063,0.119,0.083][design]*(0.82 if dual else 1.0)
	var offset := 0.116 if dual else 0.0
	var outline := [-w*0.57,0.194,-w,0.379,offset-w*0.43,tip*0.855,offset,tip,offset+w*0.43,tip*0.855,w,0.379,w*0.57,0.194]
	facet(p,Vector3.ZERO,outline,0.045,"dae9f4")
	facet(p,Vector3(0,0.021,0),outline,0.052,plate).scale = Vector3(0.74,0.952,1)
	facet(p,Vector3.ZERO,[0,0.253,-0.012,0.398,offset,tip*0.919,0.012,0.398],0.063,light)
	column(p,Vector3(0,-0.009,0),0.029,0.029,0.425,DARK)
	for i in 8:
		column(p,Vector3(0,-0.197+0.052*i,0),0.031,0.031,0.009,brass)
	for s in [-1,1]:
		var side := joint(p,Vector3(0,0.162,0))
		var end := Vector3(s*(0.163 if dual else 0.244),[0.143,-0.04,0.227][design],0)
		rib(side,[Vector3.ZERO,Vector3(s*0.113,0.021,0),end],[0.035,0.021,0.002],brass,ivory)
		if design==2: shard(side,Vector3(s*0.085,0.022,0),0.026,0.145,ivory).rotation.z = -s*0.32
	shard(p,Vector3(0,0.182,0),0.061,0.137,brass)
	shard(p,Vector3(0,0.194,-0.031),0.032,0.108,light)
	shard(p,Vector3(0,-0.19,0),0.035,0.091,brass).rotation.z = PI

# Preview at the exact current pose, sampling the same sockets as the trail.
func follow(actor):
	transform = actor.transform
	var baked:bool = actor.pair.model.visible
	if baked:
		var rig:Skeleton3D = actor.pair.bones
		var root_to_rig:Transform3D = actor.global_transform.affine_inverse()*rig.global_transform
		for id in bones:
			if id=="grip_L": continue
			var at := rig.find_bone(id)
			assert(at>=0)
			var pose := root_to_rig*rig.get_bone_global_pose(at)
			bones[id].transform = pose.orthonormalized()
	else:
		bones.spine.transform = actor.torso.transform
		bones.head.transform = actor.torso.transform.translated_local(Vector3(0,0.752,-0.024))
		bones.crown.transform = actor.torso.transform*actor.crown.transform
		bones.mantle.transform = actor.torso.transform*actor.mantle.transform
		if foe: wing_root.transform = actor.torso.transform*actor.wings.transform
		for i in 5:
			bones["hem"+str(i)].transform = bones.mantle.transform*actor.strips[i].transform
		for i in 2:
			var side := "_L" if i==0 else "_R"
			var upper:Transform3D = actor.torso.transform*actor.arms[i].transform
			bones["arm"+side].transform = upper
			bones["elbow"+side].transform = upper.translated_local(Vector3.DOWN*0.30)
			bones["thigh"+side].transform = actor.legs[i].transform
			bones["knee"+side].transform = actor.legs[i].transform*actor.knees[i].transform
			bones["foot"+side].transform = bones["knee"+side].transform*actor.ankles[i].transform
			if i==0: left_hand.transform = upper.translated_local(Vector3.DOWN*0.62)
	if foe: wing_root.visible = actor.wings.visible
	equip(actor.dual)
	var grip:Node3D = actor.twins[1] if actor.dual else actor.sword
	bones.grip_R.global_transform = grip.global_transform
	if actor.dual: bones.grip_L.global_transform = actor.twins[0].global_transform

# Neutral comparison pose. Only the studio varies limb lengths. Combat keeps the rig.
func exhibit(phase:int,dual:bool):
	equip(dual)
	var upper:float = [0.291,0.316,0.301][design]
	var lower:float = [0.329,0.322,0.324][design]
	var hip:float = [0.121,0.145,0.134][design]
	var height:float = [0.954,0.923,0.941][design]
	bones.spine.position = Vector3.UP*height
	bones.spine.scale.y = (1.49-height)/0.53
	bones.head.position = Vector3(0,1.71,-0.028)
	bones.head.rotation.x = -0.074
	bones.crown.position = Vector3(0,1.686,0.29)
	bones.mantle.position = Vector3(0,1.484,0.185)
	bones.mantle.rotation.x = -0.267
	for i in 5:
		var s := i-2
		var flap:Node3D = bones["hem"+str(i)]
		flap.transform = bones.mantle.transform.translated_local(Vector3(0.09*s,0,0.04-0.032*abs(s)))
		flap.rotate_object_local(Vector3.BACK,s*0.133)
		flap.rotate_object_local(Vector3.UP,s*0.091)
	if foe:
		wing_root.position = Vector3(0,1.263,0.3)
		wing_root.visible = phase==2
	for s in [-1,1]:
		var id := "_R" if s==1 else "_L"
		var leg:Node3D = bones["thigh"+id]
		var knee:Node3D = bones["knee"+id]
		var foot:Node3D = bones["foot"+id]
		leg.position = Vector3(s*hip,height,0)
		knee.position = Vector3(s*0.158,height*0.52,-0.058+s*0.062)
		foot.position = Vector3(s*0.221,0.077,s*0.136)
		foot.rotation.y = -s*0.23
		leg.basis = Basis(Quaternion(Vector3.DOWN,leg.position.direction_to(knee.position)))
		leg.scale.y = leg.position.distance_to(knee.position)/0.46
		knee.basis = Basis(Quaternion(Vector3.DOWN,knee.position.direction_to(foot.position)))
		knee.scale.y = knee.position.distance_to(foot.position)/0.401
		var arm:Node3D = bones["arm"+id]
		var fore:Node3D = bones["elbow"+id]
		arm.position = Vector3(s*(0.16+0.126*span),1.411,0)
		arm.rotation = Vector3(-0.173,0,s*(0.303 if design==1 else 0.237))
		fore.position = arm.position-arm.basis.y*upper
		arm.scale.y = upper/0.30
		fore.rotation = Vector3(0.52 if s==1 or dual else 0.344,0,s*0.213)
		var hand := fore.position-fore.basis.y*lower
		fore.scale.y = lower/0.32
		if s<0: left_hand.position = hand
		if s>0 or dual:
			var grip:Node3D = bones["grip"+id]
			grip.position = hand
			var aim := Vector3(s*0.68,-0.253,-0.628) if foe else Vector3(s*0.86,-0.361,-0.29)
			aim = aim.normalized()
			grip.basis = Basis(Quaternion(Vector3.UP,aim))*Basis(Vector3.UP,s*0.24)
