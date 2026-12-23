extends "res://game/art/regalia.gd"

const PairRig = preload("res://game/art/pair_rig.gd")
const StarPose = preload("res://game/art/star_pose.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")
var star:StarPose

# Local forward is -Z. Animation pivots are independent of the hurt volumes.
var enemy := false
var torso:Node3D
var mantle:Node3D
var arms:Array[Node3D] = []
var legs:Array[Node3D] = []
var knees:Array[Node3D] = []
var ankles:Array[Node3D] = []
var cycle := 0.0
var stride_length:float
var travel := Vector3.FORWARD
var supports := [false,false]
var contacts := [Transform3D.IDENTITY,Transform3D.IDENTITY]
var release_age := [-1,-1]
var last_step := -1
var guarded_tick := -100
var running := false
var sword:Node3D
var procedural_grip:Node3D
var elbow_flex := Vector2.ZERO
var twins:Array[Node3D] = []
var dual := false
var pair:PairRig
var crown:Node3D
var wings:Node3D
var strips:Array[Node3D] = []
var glow:OmniLight3D
var rune:String
var trail := preload("res://game/art/ribbon.gd").new()
var contact_shadow:MeshInstance3D
var contact_shadow_mat:StandardMaterial3D
var reduced := false:
	set(value):
		reduced = value
		if reduced: clear_trail()
		if contact_shadow: contact_shadow.visible = not reduced
var recoil_impulse := Vector3.ZERO
var recoil_strength := 0.0
var hit_jitter_t := 0.0
var weapon_aura_id := 0

const AURA_TRAIL_COLORS := [
	[Color("3decff"),Color("fff2d8")], # 0: Default
	[Color("ff4414"),Color("ffd652")], # 1: Hỏa Ngục Nhật Thực
	[Color("52f4ff"),Color("ffffff")], # 2: Băng Nguyệt Tinh Vân
	[Color("ffe048"),Color("c47aff")], # 3: Lôi Đình Cửu Thiên
	[Color("ffd466"),Color("e27aff")]  # 4: Chí Tôn Nhật Thực (Prismatic)
]

func apply_impact_recoil(world_dir:Vector3,strength:float,jitter_s:=0.055):
	var local_dir := (basis.inverse() * world_dir)
	local_dir.y = 0.0
	recoil_impulse = local_dir.normalized() if local_dir.length_squared() > 0.001 else Vector3.BACK
	recoil_strength = maxf(recoil_strength,clampf(strength,0.0,1.2))
	hit_jitter_t = maxf(hit_jitter_t,jitter_s)
	if star and star.active_avatar:
		star.active_avatar.apply_hit_recoil(recoil_impulse,strength)

func clear_trail():
	trail.history.clear()
	trail.strip.clear_surfaces()

func _init(is_enemy := false):
	enemy = is_enemy
	stride_length = 1.61 if enemy else 2.96

func _ready():
	add_child(trail)
	finish_metal()
	var plate := "37243c" if enemy else "173754"
	var pale := "ad5353" if enemy else "c4d6e2"
	var cloth := "78152f" if enemy else "135777"
	var dark := "101024"
	var gold := "e5a457" if enemy else "eaba70"
	rune = "+ff4e28" if enemy else "+3decff"
	for tint in [plate,pale,gold,dark,cloth]:
		var surface := ink(tint)
		surface.metallic = 0.56 if tint==gold else (0.0 if tint==cloth else 0.32)
		surface.roughness = 0.73 if tint==cloth else 0.36
		surface.rim_enabled = true
		surface.rim = 0.19 if tint==dark else 0.36
		surface.rim_tint = 0.72
	ink(rune).emission_energy_multiplier = 1.72
	if enemy: scale = Vector3.ONE*1.58
	torso = joint(self,Vector3(0,0.96,0))
	shell(torso,Vector3.ZERO,[
		[0.01,0.221,0.167,dark],[0.045,0.242,0.184,gold],[0.067,0.238,0.181,gold],
		[0.078,0.222,0.165,dark],[0.130,0.213,0.163,dark],[0.138,0.219,0.166,gold],
		[0.157,0.217,0.163,gold],[0.167,0.210,0.161,plate],[0.227,0.222,0.167,plate],
		[0.241,0.233,0.172,gold],[0.249,0.226,0.168,plate],[0.341,0.275,0.190,plate],
		[0.443,0.307,0.213,plate],[0.491,0.302,0.196,pale],[0.554,0.221,0.134,plate]
	],8)
	# Overlapping breastplate, gorget and the inset hour mark.
	for s in [-1,1]:
		var chest := joint(torso,Vector3(s*0.125,0.39,-0.163))
		chest.rotation.y = -s*0.38
		chest.rotation.z = s*0.32
		facet(chest,Vector3.ZERO,[-0.15,0.09,0.09,0.15,0.159,0.018,0.02,-0.18,-0.14,-0.09],0.066,pale)
		shard(chest,Vector3(0,-0.03,-0.06),0.029,0.14,gold).rotation.z = -s*0.72
		var skirt := facet(torso,Vector3(s*0.185,0.016,-0.074),[-0.086,0.064,0.086,0.064,0.116,-0.17,0,-0.31,-0.10,-0.16],0.061,plate)
		skirt.rotation = Vector3(0.28,-s*0.49,s*0.3)
	facet(torso,Vector3(0,0.064,-0.18),[-0.102,0.035,0.102,0.035,0.09,-0.28,0,-0.4,-0.09,-0.28],0.026,cloth).rotation.x = 0.2
	shard(torso,Vector3(0,0.108,-0.209),0.072,0.074,gold).rotation.z = PI
	shard(torso,Vector3(0,0.353,-0.218),0.126,0.198,gold).rotation.z = PI
	shard(torso,Vector3(0,0.357,-0.274),0.082,0.151,dark).rotation.z = PI
	shard(torso,Vector3(0,0.361,-0.312),0.039,0.102,rune).rotation.z = PI
	var helm := joint(torso,Vector3(0,0.752,-0.024))
	shell(helm,Vector3.ZERO,[
		[-0.162,0.133,0.148,dark],[-0.126,0.164,0.164,gold],[-0.114,0.167,0.169,plate],
		[-0.074,0.170,0.179,plate],[-0.069,0.179,0.185,gold],[-0.058,0.179,0.186,plate],
		[-0.012,0.184,0.191,plate],[0.006,0.187,0.194,dark],[0.049,0.195,0.198,dark],
		[0.067,0.197,0.205,gold],[0.084,0.194,0.203,gold],[0.093,0.190,0.198,plate],
		[0.134,0.180,0.183,plate],[0.172,0.155,0.158,plate],[0.206,0.108,0.111,plate],
		[0.223,0.069,0.071,gold],[0.241,0.001,0.001,gold]
	],8)
	facet(helm,Vector3(0,-0.02,-0.158),[-0.152,0.12,0.152,0.12,0.114,-0.06,0,-0.213,-0.114,-0.06],0.064,plate)
	for s in [-1,1]:
		var cheek := joint(helm,Vector3(0.136*s,-0.026,-0.116))
		cheek.rotation.y = -s*0.58
		facet(cheek,Vector3.ZERO,[-0.069,0.114,0.069,0.115,0.072,-0.045,0,-0.169,-0.071,-0.04],0.041,pale)
		shard(helm,Vector3(s*0.075,0.01,-0.219),0.076,0.029,rune).rotation.z = s*0.235
		shard(helm,Vector3(s*0.094,0.073,-0.187),0.109,0.066,gold).rotation.z = s*0.27
	shard(helm,Vector3(0,-0.007,-0.232),0.032,0.174,gold).rotation.z = PI
	shard(helm,Vector3(0,0.123,-0.207),0.065,0.252,gold)
	shard(helm,Vector3(0,0.131,-0.246),0.029,0.104,rune)
	shard(helm,Vector3(0,0.125,0.197),0.052,0.182,gold).rotation.z = PI
	shard(helm,Vector3(0,0.099,0.220),0.026,0.108,rune).rotation.z = PI
	for s in [-1,1]:
		var vane := joint(helm,Vector3(0.149*s,0.051,0.066))
		vane.rotation.y = s*0.8
		vane.rotation.z = -s*0.42
		for i in 3:
			shard(vane,Vector3(s*0.028*i,0.065*i,0.025*i),0.051,0.21-i*0.027,pale if i==1 else gold).rotation.x = 0.81-i*0.26
	mantle = joint(torso,Vector3(0,0.51,0.153))
	column(torso,Vector3(0,0.568,0),0.282,0.207,0.13,cloth)
	column(torso,Vector3(0,0.544,0),0.279,0.26,0.031,gold)
	for i in range(-2,3):
		var flap := joint(mantle,Vector3(i*0.09,0,0.047-0.034*abs(i)))
		var length:float = (1.27 if enemy else 1.18)-abs(i)*0.156
		drape(flap,length,i,enemy)
		flap.rotation.z = i*0.128
		strips.append(flap)
	shard(mantle,Vector3(0,-0.16,0.114),0.145,0.28,gold).rotation.z = PI
	shard(mantle,Vector3(0,-0.16,0.17),0.105,0.208,dark).rotation.z = PI
	shard(mantle,Vector3(0,-0.16,0.221),0.053,0.147,rune).rotation.z = PI
	for s in [-1,1]:
		var horn := joint(helm,Vector3(0.149*s,0.1,0))
		horn.rotation.z = -s*0.52
		horn.rotation.x = 0.32
		facet(horn,Vector3.ZERO,[-0.071,-0.082,0.064,-0.081,0.067,0.14,0,0.47 if enemy else 0.249,-0.066,0.135],0.063,gold if enemy else pale)
		shard(horn,Vector3(0,0.057,-0.05),0.033,0.264 if enemy else 0.166,plate)
		var leg := joint(self,Vector3(s*0.137,0.946,0))
		legs.append(leg)
		column(leg,Vector3(0,-0.233,0),0.085,0.122,0.48,dark)
		var knee := joint(leg,Vector3.DOWN*0.46)
		var ankle := joint(knee,Vector3.DOWN*0.401)
		knees.append(knee)
		ankles.append(ankle)
		greave(knee,ankle,plate,pale,gold)
		shard(knee,Vector3(0,-0.028,-0.084),0.118,0.18,gold).rotation.z = PI
		shard(knee,Vector3(0,-0.03,-0.118),0.095,0.254,pale).rotation.z = PI
		var arm := joint(torso,Vector3(s*0.302,0.454,0))
		arms.append(arm)
		column(arm,Vector3(0,-0.266,0),0.079,0.095,0.54,dark)
		column(arm,Vector3(0,-0.43,0),0.086,0.117,0.229,plate)
		shard(arm,Vector3(0,-0.422,-0.089),0.088,0.177,pale)
		column(arm,Vector3(0,-0.54,0),0.088,0.088,0.077,gold)
		column(arm,Vector3(0,-0.615,0),0.085,0.082,0.103,dark)
		pauldron(arm,plate,pale,gold)
		shard(arm,Vector3(s*0.065,-0.05,-0.149),0.104,0.182,plate).rotation.z = PI+s*0.34
		shard(arm,Vector3(s*0.128,0.024,0),0.101,0.29 if enemy else 0.145,plate).rotation.z = -s*0.59
	sword = joint(arms[1],Vector3(0,-0.62,0))
	procedural_grip = sword
	column(sword,Vector3.ZERO,0.038,0.038,0.51,dark)
	for i in 3:
		column(sword,Vector3(0,-0.17+0.17*i,0),0.043,0.043,0.027,gold)
	var blade_length := 1.92 if enemy else 1.56
	# The bevel and the luminous fuller share a centre ridge all the way to the point.
	facet(sword,Vector3.ZERO,[-0.064,0.19,-0.115,0.47,0,blade_length,0.115,0.47,0.064,0.19],0.049,pale)
	facet(sword,Vector3.ZERO,[-0.032,0.21,-0.081,0.47,0,blade_length-0.036,0.081,0.47,0.032,0.21],0.061,plate)
	facet(sword,Vector3.ZERO,[0,0.27,-0.034,0.49,0,blade_length-0.086,0.034,0.49],0.073,rune)
	for s in [-1,1]:
		facet(sword,Vector3.ZERO,[0,0.16,s*0.19,0.195,s*0.313,0.372,s*0.126,0.3,0,0.24],0.053,gold)
		shard(sword,Vector3(s*0.115,0.257,0),0.05,0.218,plate).rotation.z = -s*0.51
		shard(sword,Vector3(0,0.235,s*0.044),0.085,0.187,gold)
		shard(sword,Vector3(0,0.238,s*0.084),0.046,0.106,rune)
	shard(sword,Vector3(0,-0.24,0),0.063,0.089,gold)
	crown = joint(torso,Vector3(0,0.812,0.26))
	hoop(crown,Vector3.ZERO,0.52 if enemy else 0.295,0.014 if enemy else 0.008,gold).rotation.x = PI/2
	if enemy:
		for i in 12:
			var spoke := joint(crown,Vector3.ZERO)
			spoke.rotation.z = i*TAU/12
			shard(spoke,Vector3(0,0.53,0),0.039,0.13 if i%3 else 0.245,rune)
	wings = joint(torso,Vector3(0,0.32,0.26))
	if enemy:
		for s in [-1,1]:
			for i in 5:
				var feather := joint(wings,Vector3(s*(0.31+i*0.082),0.06,0.13+i*0.068))
				feather.rotation.z = -s*(0.49+i*0.32)
				var height := 1.28-i*0.14
				facet(feather,Vector3(0,0.61,0),[-0.105,-0.54,0.112,-0.44,0.169,0.06,0,height,-0.165,0.16],0.104,plate)
				shard(feather,Vector3(0,0.68,-0.074),0.082,height*0.81,pale)
				shard(feather,Vector3(0,0.77,-0.12),0.035,height*0.69,rune)
	glow = OmniLight3D.new()
	glow.light_color = Color(rune.substr(1))
	glow.omni_range = 2.5
	glow.position = Vector3(0,1.26,-0.6)
	add_child(glow)
	var cs := create_contact_shadow(1.22 if enemy else 0.92,0.030)
	contact_shadow = cs.mesh
	contact_shadow_mat = cs.mat
	contact_shadow.visible = not reduced

func equip_twins(enabled:bool):
	if enemy or dual==enabled: return
	clear_trail()
	dual = enabled
	procedural_grip.visible = not enabled
	if enabled and twins.is_empty():
		for i in 2:
			var grip := joint(arms[i],Vector3(0,-0.62,0))
			twins.append(grip)
			if star: continue
			var tint := rune if i else "+ffb353"
			column(grip,Vector3.ZERO,0.037,0.037,0.39,"101024")
			shard(grip,Vector3(0,0.145,0),0.22,0.078,"eaba70")
			facet(grip,Vector3.ZERO,[-0.058,0.15,-0.109,0.39,0.13,1.13,0.117,0.42,0.052,0.15],0.043,"cedfe5")
			for side in [-1,1]:
				facet(grip,Vector3(0,0,side*0.044),[-0.053,0.32,0.099,0.96,0.054,0.37,0.0,0.19],0.006,tint)
			shard(grip,Vector3(0,-0.18,0),0.063,0.093,tint)
	for grip in twins: grip.visible = enabled

func pose_twins(action:String,guard:float,recoil:float):
	var lead := 0 if action in ["light2","air2"] else 1
	for i in 2:
		var side := -1.0 if i==0 else 1.0
		arms[i].basis = Basis.from_euler(Vector3(0.37+0.75*guard,0,side*0.43))
		twins[i].position.y = -0.62
		twins[i].basis = Basis.from_euler(Vector3(-2.21,side*0.32,side*lerpf(-0.87,0.82,guard)))
		if recoil>0:
			var low := (torso.basis*arms[i].basis).inverse()*Basis(Vector3.RIGHT,-1.86)
			twins[i].basis = twins[i].basis.slerp(low,recoil)
	sword = twins[lead]

func unfold(d, time:float):
	var progress:float = 1.0-float(d.left)/d.duration if d.state=="shift" else 1.0
	var spread := smoothstep(0.13,0.84,progress)
	if d.state=="break":
		var brace := smoothstep(0,9,d.duration-d.left)*smoothstep(0,18,d.left)
		spread *= 1.0-0.63*brace
	wings.visible = d.phase==2 and spread>0.001
	wings.scale = Vector3(lerpf(0.02,1.0,spread),lerpf(0.18,1.0,spread),1)
	wings.rotation.x = 0.13*sin(time*3)+0.68*(1.0-spread)
	crown.rotation.z = time*0.39+TAU*smoothstep(0.0,1.0,progress)
	if d.state!="shift": return
	var pulse := sin(progress*PI)
	torso.rotation.x -= pulse*(0.52-0.84*spread)
	arms[0].rotation.z -= pulse*(0.26+1.34*spread)
	arms[1].rotation.z += pulse*(0.26+1.34*spread)

func anchor_foot(i:int,planted:bool,moving:bool,continuing:bool):
	# A reversal changes the desired stride immediately, but the planted sole
	# stays in world space until push-off. Fade the correction during flight.
	var ankle := ankles[i]
	var goal := ankle.global_transform
	if not continuing:
		supports[i] = false
		release_age[i] = -1
	if supports[i] and planted and (moving or running):
		ankle.global_transform = contacts[i]
		if not moving: release_age[i] = 0
		return
	if supports[i] and not planted:
		release_age[i] = 0
	if release_age[i]>=0:
		release_age[i] += 1
		var frames := 4 if moving else 7
		var t := minf(float(release_age[i])/frames,1.0)
		var pose:Transform3D = contacts[i].interpolate_with(goal,smoothstep(0.0,1.0,t))
		pose.origin.y = goal.origin.y
		if not moving: pose.origin.y += 0.058*sin(PI*t)*scale.y
		ankle.global_transform = pose
		supports[i] = false
		if t>=1.0 or (moving and planted): release_age[i] = -1
		if release_age[i]>=0: return
	supports[i] = planted and moving
	if supports[i]: contacts[i] = ankle.global_transform

func footwork(moving:bool,altitude:float,pressure:float,continuing:bool):
	# Each plant cancels the distance travelled. A longer flight gives the runner
	# time to swing the leg through without overextending the knee.
	var height := 0.903-0.062*pressure
	var airborne := altitude>0.0
	var tuck := smoothstep(0.0,0.65,altitude)
	if moving: height -= 0.054+0.017*cos((cycle-0.28/stride_length)*TAU*2.0)
	for i in 2:
		var side := 1.0 if i==0 else -1.0
		# Bend the knee under load without widening a planted stance.
		var step := Vector3.FORWARD*side*(0.151+0.12*pressure if enemy else 0.151)
		var rise := 0.0
		if moving:
			var offset := fposmod(cycle+i*0.5,1.0)*stride_length
			var reach := 0.28-offset
			if offset>0.56:
				var t := (offset-0.56)/(stride_length-0.56)
				reach = lerpf(-0.28,0.28,smoothstep(0,1,t))-0.116*sin(TAU*t)
				rise = 0.237*pow(sin(PI*t),2.0)
			step = travel*reach+Vector3.FORWARD*(side*0.52*rise*absf(travel.x))
		if airborne:
			step = Vector3.FORWARD*side*lerpf(0.151,0.27,tuck)
			rise = (0.31 if i==0 else 0.093)*tuck
		var length := height-0.078-rise
		var span := minf(0.861,(step+Vector3.DOWN*length).length())
		var hip := acos(clampf((0.46*0.46+span*span-0.401*0.401)/(0.92*span),-1,1))
		var bend := acos(clampf((span*span-0.46*0.46-0.401*0.401)/(2*0.46*0.401),-1,1))
		legs[i].position.y = height
		var pitch := atan2(-step.z,Vector2(length,step.x).length())+hip
		legs[i].basis = Basis(Vector3.BACK,atan2(step.x,length))*Basis(Vector3.RIGHT,pitch)
		knees[i].rotation.x = -bend
		ankles[i].basis = (legs[i].basis*knees[i].basis).transposed()*Basis(Vector3.RIGHT,-0.69*rise)
		ankles[i].position = Vector3.DOWN*0.401
		anchor_foot(i,rise<0.0001,moving and not airborne,continuing and not airborne)
	running = moving and not airborne

# Sample in actor space. The chest leads, then the shoulder, then the edge.
# The same normalized cut passes through forward on every contact tick.
func strike_pose(id:String,weight:float,turn:float,arm:float,edge:float,compact:float,w_id:=0):
	var reverse := id in ["light2","air2","tech_moon"]
	var overhead := id in ["heavy","plunge","light3","shatter","tech_star","tech_meteor","tech_rain"] or (id=="tide" and not dual) or (w_id in [2,5] and id=="light1")
	var paired := dual and id in ["heavy","plunge","totality","counter","shatter","tide","tech_blink","tech_flurry","tech_dragon"]
	var thrust := id in ["counter","echo","tech_pierce"] or (id=="comet" and not dual) or (w_id==3 and id in ["light1","light3"])
	var lead := -1.0 if dual and reverse else 1.0
	var twist := 0.14 if paired else (0.27 if overhead or thrust else 0.515)
	if w_id==2: twist *= 1.32
	elif w_id==3: twist *= 1.16
	elif w_id==4: twist *= 1.28
	elif w_id==5: twist *= 1.44
	elif w_id==6: twist *= 1.26
	# Snappy 3-phase anime torso coil -> whip snap -> weighted follow-through!
	var snap_amt := 0.12 if w_id>=2 else 0.045
	var snap_turn := clampf(turn+snap_amt*sin(PI*turn)*(1.0-compact),0.0,1.0)
	var yaw := lead*twist*lerpf(-1.02,1.38,snap_turn)*weight*(1.0-0.57*compact)
	torso.rotation = Vector3(-0.085+weight*lerpf(0.13,-0.25,snap_turn),yaw,-0.125*yaw)
	torso.position.z += weight*lerpf(0.05,-0.095,snap_turn)
	# Bespoke weapon-class body dynamics so Greatsword, Spear, Scythe, Staff & Chakram feel heavy and distinct!
	if w_id==2 and not dual:
		torso.position.y -= weight*0.065*snap_turn
		torso.rotation.x -= weight*0.10*snap_turn
	elif w_id==3 and not dual:
		torso.position.z -= weight*0.09*sin(PI*arm)
		torso.rotation.x -= weight*0.11*sin(PI*arm)
	elif w_id==4 and not dual:
		torso.rotation.z -= lead*weight*0.12*sin(PI*snap_turn)
	elif w_id==5 and not dual and id in ["light2","light3","heavy"]:
		torso.rotation.y += weight*(1.05 if id=="heavy" else 0.68)*snap_turn
	elif w_id==6 and not dual:
		torso.rotation.z += lead*weight*0.16*sin(PI*arm)
		torso.position.y += weight*0.045*sin(PI*arm)
	if id=="comet":
		torso.position.z -= weight*0.12*sin(PI*arm)
		torso.rotation.x -= weight*0.17
	elif id=="tide":
		torso.position.y -= weight*0.09*turn
		torso.rotation.x += weight*lerpf(0.12,-0.16,turn)
	elif id=="tech_moon":
		torso.position.y -= weight*0.095*(1.0-0.6*turn)
		torso.rotation.z += weight*0.18*lerpf(-1.0,1.0,turn)
	elif id=="tech_blink":
		torso.position.y -= weight*0.11*sin(PI*arm)
		torso.rotation.x -= weight*0.21
	elif id=="tech_aegis":
		torso.rotation.y += weight*sin(PI*arm)*0.78
	elif id=="tech_flurry":
		torso.rotation.y += weight*TAU*1.85*turn
		torso.position.y -= weight*0.075
	elif id=="tech_upper":
		torso.rotation.y += weight*1.12*turn
		torso.rotation.x += weight*0.22*sin(PI*arm)
	elif id=="tech_pierce":
		torso.position.z -= weight*0.19*sin(PI*arm)
		torso.rotation.x -= weight*0.26
	elif id in ["tech_rain","tech_chrono"]:
		torso.rotation.x += weight*0.16*sin(PI*arm)
	elif id=="tech_meteor":
		torso.rotation.x -= weight*0.32*turn
		torso.position.y += weight*0.14*(1.0-turn)
	elif id=="tech_dragon":
		torso.rotation.y += weight*0.64*lerpf(-1.0,1.0,turn)
		torso.position.z -= weight*0.12*turn
	elif id=="tech_frost":
		torso.position.y -= weight*0.14*sin(PI*arm)
		torso.rotation.x += weight*0.18*(1.0-turn)
	elif id=="tech_thunder":
		torso.rotation.y += weight*1.45*turn
		torso.rotation.x -= weight*0.14
	elif id=="tech_inferno":
		torso.rotation.y += weight*TAU*1.15*turn
		torso.position.y += weight*0.09*sin(PI*arm)
	elif id=="tech_constellation":
		torso.position.y += weight*0.12*sin(PI*arm)
		torso.rotation.x += weight*0.20*sin(PI*arm)
	elif id=="tech_soar":
		torso.position.y += weight*0.16*sin(PI*arm)
		torso.rotation.x += weight*0.24*(1.0-turn)
	elif id=="tech_dimslash":
		torso.position.y -= weight*0.18*(1.0-turn)
		torso.rotation.x -= weight*0.28*(1.0-0.5*turn)
		torso.rotation.y += weight*0.85*lerpf(-1.0,1.0,turn)
	elif id=="tech_blackhole":
		torso.position.y += weight*0.10*sin(PI*arm)
		torso.rotation.y -= weight*0.42*sin(PI*arm)
	elif id=="tech_gatelances":
		torso.rotation.x += weight*0.18*sin(PI*arm)
	elif id=="tech_water":
		torso.rotation.y += weight*TAU*0.85*turn
		torso.position.y += weight*0.08*sin(PI*arm)
	elif id=="tech_nova":
		torso.position.y += weight*0.18*(1.0-turn)
		torso.rotation.x -= weight*0.30*turn
	elif id=="tech_smite":
		torso.position.y += weight*0.12*sin(PI*arm)
		torso.rotation.x += weight*0.24*(1.0-turn)
	elif id=="tech_blossom":
		torso.rotation.y += weight*TAU*2.15*turn
		torso.position.y -= weight*0.10*sin(PI*arm)
		torso.rotation.z -= weight*0.16*sin(PI*arm)
	elif id=="tech_earth":
		torso.position.y -= weight*0.16*turn
		torso.rotation.x -= weight*0.32*turn
	elif id=="tech_wind":
		torso.rotation.y += weight*TAU*1.65*turn
		torso.position.y += weight*0.10*sin(PI*arm)
	elif id=="tech_nature":
		torso.position.y += weight*0.14*sin(PI*arm)
		torso.rotation.x += weight*0.20*sin(PI*arm)
	elif id=="tech_dual":
		torso.rotation.y += weight*1.15*lerpf(-1.0,1.0,turn)
		torso.position.y += weight*0.12*(1.0-turn)
	elif id=="tech_gatling":
		torso.rotation.y += weight*TAU*2.65*turn
		torso.position.z -= weight*0.18*sin(PI*arm)
		torso.rotation.x -= weight*0.22
	elif id=="tech_haki":
		torso.position.y += weight*0.16*sin(PI*arm)
		torso.rotation.x += weight*0.28*(1.0-turn)
	elif id=="tech_strings":
		torso.rotation.y += weight*1.55*lerpf(-1.0,1.0,turn)
		torso.rotation.z += weight*0.22*sin(PI*arm)
	elif id=="tech_kingslam":
		torso.rotation.x -= weight*0.42*turn
		torso.position.y += weight*0.18*(1.0-turn)
	for i in 2:
		var side := -1.0 if i==0 else 1.0
		var grip:Node3D = twins[i] if dual else procedural_grip
		if not paired and side!=lead:
			# Counterbalance with the free arm, or bring left hand across to brace heavy 2H weapons (Greatsword / Spear / Staff)!
			if id=="tech_star" and not dual:
				arms[i].rotation = arms[i].rotation.lerp(Vector3(-2.55,0,-0.32),weight)
			elif w_id in [2,3,5] and not dual:
				arms[i].rotation = arms[i].rotation.lerp(Vector3(1.18-0.35*arm,0,0.42),weight*0.85)
			else:
				arms[i].rotation.z += side*weight*(0.47 if not dual else 0.18)
				arms[i].rotation.x += weight*lerpf(0.61,0.02,arm)
			continue
		var rest := Basis(Vector3.RIGHT,-0.08)*arms[i].basis*grip.basis
		var raised := 2.47 if overhead else (1.05 if thrust else 1.76)
		var across := 0.18 if overhead else (0.28 if thrust else 0.74)
		# A short link cuts directly from guard. Keep the long windup for heavy blows.
		var pitch := lerpf(raised-0.54*compact,1.03 if overhead else 1.29,arm)+0.38*(1.0-compact)*sin(PI*arm)
		var reach := lerpf(across,-0.18 if paired else -0.48,arm)*(1.0-0.45*compact)
		if reverse and not dual: reach = 0.2-reach*0.65
		arms[i].rotation = arms[i].rotation.lerp(Vector3(pitch,0,side*reach),weight)
		elbow_flex[i] = weight*(1.0-0.81*sin(PI*arm))
		grip.position.y += 0.115*elbow_flex[i]
		var sweep := side*(0.24 if overhead else (0.39 if thrust else 1.05))
		if reverse and not dual: sweep = -sweep
		var angle := sweep*(1.0-2.0*edge)*(1.0-0.46*compact)
		var high := 1.36 if overhead else (0.32 if thrust else 0.68)
		if id=="totality": high = 0.94
		if id=="tide" and dual: high = 1.04
		var elevation := lerpf(high*(1.0-0.46*compact),-0.39 if overhead else -0.12,edge)
		if id=="tech_upper": elevation = lerpf(-0.46,1.18,edge)
		elif id=="tech_moon": elevation = lerpf(-0.34,0.62,edge)
		var axis := Vector3(sin(angle)*cos(elevation),sin(elevation),-cos(angle)*cos(elevation))
		var target := rest.y.slerp(axis,weight).normalized()
		var parent := torso.basis*arms[i].basis
		grip.basis = parent.inverse()*Basis(Quaternion(rest.y.normalized(),target))*rest

func pose(d, time:float, opponent:Node3D=null,victory:=0.0):
	if not pair:
		pair = PairRig.new(self)
		# The original pieces are only used by the source bake and motion probes.
		for piece in find_children("*","MeshInstance3D",true,false):
			if piece!=trail and piece!=contact_shadow and not trail.is_ancestor_of(piece): piece.layers = 0
		star = StarPose.new()
		add_child(star)
		star.setup(self)
	var previous := position
	position = d.boss if enemy else d.hero
	if hit_jitter_t > 0.0:
		var jt := sin(time * 220.0) * minf(0.065,hit_jitter_t * 1.15)
		position += (basis * recoil_impulse) * jt
		hit_jitter_t = maxf(0.0,hit_jitter_t - 1.0 / 60.0)
	if recoil_strength > 0.002:
		recoil_strength = maxf(0.0,recoil_strength - 1.0 / 14.0)
	var f:Vector3 = d.face if enemy else d.facing
	rotation.y = atan2(-f.x,-f.z)
	var moving:bool = (d.state=="approach" and d.ground(d.hero).distance_to(d.boss)>2.45) if enemy else d.walking
	var delta:Vector3 = d.ground(position-previous)/scale.x
	if not enemy and d.action=="comet" and d.age<=d.attack_data("comet")[0] and d.freeze==0:
		moving = delta.length_squared()>0.0001
	if pair.duel_id!=d.get_instance_id(): guarded_tick = -100
	if d.guard: guarded_tick = d.ticks
	if not moving or pair.duel_id!=d.get_instance_id():
		# At spawn the travel direction is unknown. Place the planted ankle under the hip.
		cycle = 0.28/stride_length
		travel = Vector3.FORWARD
	elif delta.length_squared()>0.000001:
		travel = (basis.inverse()*delta).normalized()
		cycle = fposmod(cycle+delta.length()/stride_length,1.0)
	var stride := cos(TAU*cycle) if moving else 0.0
	var wind:bool = enemy and d.state=="wind"
	var down:bool = (d.state=="break" or d.outcome=="won") if enemy else (d.action=="hurt" or d.outcome=="lost")
	var flying:bool = not enemy and d.hero.y>0
	var load := 0.0
	var cut := 0.0
	var is_tech:bool = not enemy and d.TechniqueSpec.is_tech_action(d.action)
	var attack:bool = not enemy and (d.ATTACKS.has(d.action) or d.action=="shatter" or is_tech)
	var stroke := 0.0
	var turn := 0.0
	var arm := 0.0
	var edge := 0.0
	var compact := 0.0
	if enemy:
		if wind:
			load = 1.0-float(d.left)/d.duration
			cut = 1.0-smoothstep(0,8,d.left)
		if d.state in ["recover","link"]:
			cut = 1.0-smoothstep(0,mini(21,d.duration),d.duration-d.left)
	elif attack:
		var data:Array = d.TechniqueSpec.timing_for(d.action) if is_tech else ([8,18] if d.action=="shatter" else d.attack_data(d.action))
		var at:float = data[0]
		compact = 1.0-smoothstep(3.0,7.0,at)
		if d.age < at: load = d.age/at
		else: cut = maxf(0,1.0-(d.age-at)/12.0)
		var drive := minf(6.0,at*0.64)
		var follow := minf(3.0,drive*0.66)
		var launch := at-drive
		# The second airborne twin cut has just seven ticks left after contact.
		# Begin relaxing the grip during follow-through on that short link.
		var unwind := clampf(data[1]-7.0,at,at+follow)
		var settle := smoothstep(unwind,minf(data[1],at+22),d.age)
		stroke = smoothstep(0,launch+drive*0.56,d.age)*(1.0-settle)
		turn = smoothstep(launch-drive*0.28,at+follow*0.55,d.age)
		arm = smoothstep(launch-drive*0.14,at+follow*0.78,d.age)
		edge = smoothstep(launch,at+follow,d.age)
	var defend:bool = not enemy and (d.action=="parry" or d.guard)
	var lean := 0.0
	if not enemy and d.action in ["dash","slip"]:
		var end := 18 if d.action=="dash" else 8
		# An incoming edge can reach a new dodge on its first tick. Clear it
		# before hit stop, including all repeated samples of the held pose.
		var passing:bool = d.action=="dash" and d.state in ["link","recover"] and d.duration-d.left<d.age
		var entry := 1.0 if passing else smoothstep(0,3,d.age)
		lean = entry*(1.0-smoothstep(end-4,end,d.age))
	elif not enemy and d.action=="tech_slip":
		lean = -0.34*sin(PI*clampf(float(d.age)/16.0,0.0,1.0))
	var recoil := 1.0 if down else 0.0
	if not enemy and d.action=="hurt" and d.outcome=="":
		# Keep the impact readable on the held tick, compress, then regain balance.
		recoil = (0.56+0.44*smoothstep(0,3,d.age))*(1.0-smoothstep(4,14,d.age))
	torso.position = Vector3(0,0.96 + 0.017*sin(time*3) - 0.21*recoil,0)
	var lift := stroke*(1.0-turn)
	var swing := stroke*turn
	# These pivots also receive blended transforms. Rebuild unit bases so a frozen
	# frame cannot inherit numerical scale from the previous sample.
	torso.basis = Basis(Vector3.RIGHT,-0.08-0.77*recoil-0.54*lean)
	if not enemy and d.flight_ticks>0 and d.outcome=="":
		# Aerodynamic True 3D Winged Flight posture + 360° Mid-Air Barrel-Roll Dash!
		var soar_lean := 0.28 if moving else 0.08
		torso.position.y += 0.06*sin(time*4.2)
		torso.rotate_object_local(Vector3.RIGHT,-soar_lean)
		if d.action=="dash":
			var roll_a := TAU*smoothstep(0.0,15.0,float(d.age))
			torso.rotate_object_local(Vector3.FORWARD,roll_a)
	var pressure := maxf(maxf(recoil,lean),0.38*lift+0.83*swing)
	var continuing:bool = pair.duel_id==d.get_instance_id() and last_step+1==d.ticks and not pair.model.visible
	footwork(moving,d.hero.y if flying else 0.0,pressure,continuing)
	last_step = d.ticks
	torso.position.y += (legs[0].position.y-0.927)*(1.0-recoil)
	arms[0].basis = Basis.from_euler(Vector3(0.94 if defend else 0.26-stride*0.38,0,-0.26))
	arms[1].basis = Basis.from_euler(Vector3(1.23 if defend else 0.34,0,0.28))
	sword = procedural_grip
	elbow_flex = Vector2.ZERO
	sword.position.y = -0.62
	sword.basis = Basis.from_euler(Vector3(-2.04 if defend else -2.22,0.34,0.92 if defend else -0.91))
	var guard := 1.0 if defend else 0.0
	if not enemy and d.action in d.WeaponSpec.ARTS and d.ticks-guarded_tick<=5:
		# Begin a special at the held guard instead of snapping through idle.
		guard = 1.0-smoothstep(0,5,d.age)
		arms[0].rotation.x = lerpf(arms[0].rotation.x,0.94,guard)
		arms[1].rotation.x = lerpf(arms[1].rotation.x,1.23,guard)
		sword.basis = sword.basis.slerp(Basis.from_euler(Vector3(-2.04,0.34,0.92)),guard)
	if defend and not d.guard and (dual or not opponent or d.move!="cleave"):
		# Ease into the procedural parry and unwind the wrist before idle.
		var ready := 1.0 if d.parry_open else smoothstep(0,4,d.age)
		guard = ready*(1.0-smoothstep(13,19,d.age))
		arms[0].basis = Basis.from_euler(Vector3(0.26,0,-0.26)).slerp(arms[0].basis,guard)
		arms[1].basis = Basis.from_euler(Vector3(0.34,0,0.28)).slerp(arms[1].basis,guard)
		sword.basis = Basis.from_euler(Vector3(-2.22,0.34,-0.91)).slerp(sword.basis,guard)
	if down:
		# Keep the resting edge above the floor while the torso pitches forward.
		var resting := Basis(Vector3.UP,-0.78)*Basis(Vector3.RIGHT,-PI/2-0.13)
		var low := (torso.basis*arms[1].basis).inverse()*resting
		sword.basis = sword.basis.slerp(low,recoil)
	if enemy: unfold(d,time)
	if dual: pose_twins(d.action,guard,recoil)
	if attack and not down:
		strike_pose(d.action,stroke,turn,arm,edge,compact,d.weapon)
		if flying and d.hero.y>0.24 and d.action in ["air1","air2"]:
			# Dynamic mid-air corkscrew bank during airborne dual/single slashes (Video 079-133).
			var air_bank := smoothstep(0.24,0.68,d.hero.y)*sin(PI*turn)*stroke
			var dir_s := -1.0 if d.action=="air2" else 1.0
			torso.rotate_object_local(Vector3.BACK,-0.22*dir_s*air_bank)
			torso.rotate_object_local(Vector3.UP,0.24*dir_s*air_bank)
	if victory>0.0:
		if enemy:
			# Fold the second-phase pinions behind the shoulders as the helm bows.
			var fold := smoothstep(0.09,0.91,victory)
			wings.scale *= Vector3(1.0-0.62*fold,1.0-0.28*fold,1)
			wings.rotation.x -= 0.76*fold
			crown.rotation.z -= 0.45*fold
			arms[0].rotation.x = lerpf(arms[0].rotation.x,-0.22,fold)
		else:
			# Release the attacking wrist while the simulation stays on its lethal tick.
			var rest := smoothstep(0.16,0.92,victory)
			torso.basis = torso.basis.slerp(Basis(Vector3.RIGHT,-0.03),rest)
			for i in 2:
				var side := -1.0 if i==0 else 1.0
				arms[i].basis = arms[i].basis.slerp(Basis.from_euler(Vector3(0.31,0,side*0.41)),rest)
				if i==0 and not dual: continue
				var grip:Node3D = twins[i] if dual else sword
				var target := Basis.from_euler(Vector3(-2.15,side*0.32,-side*0.86))
				grip.basis = grip.basis.slerp(target,rest)
	# Keep the fabric streaming between footfalls. Offset each fold across the back.
	var speed := maxf(lean,smoothstep(0.0,0.65,d.hero.y) if flying else (0.48 if moving else 0.0))
	mantle.rotation.x = -0.26-speed*0.67-absf(stride)*0.085-0.14*swing
	for i in strips.size():
		var side := float(i-2)
		var wave := time*(3.4+2.0*speed)+side*0.62
		strips[i].rotation.x = -0.036*absf(side)-(0.055+speed*0.093)*sin(wave)
		strips[i].rotation.y = side*0.102+(0.045+speed*0.09)*cos(wave)
		strips[i].rotation.z = side*(0.128+speed*0.032)+0.023*sin(wave*0.67)+0.14*(swing-lift)
	glow.light_energy = 0.27+load*1.65*(1.0-cut)+cut*0.62+(1.0 if defend else 0.0)
	if enemy:
		var bid_s:String = d.encounter.id
		var b_scale := 1.58
		match bid_s:
			"fox": b_scale = 0.86
			"duelist": b_scale = 0.94
			"shogun": b_scale = 1.30
			"construct": b_scale = 1.88
			"titan": b_scale = 2.22
			_: b_scale = 1.58
		scale = Vector3.ONE*b_scale
		var jolt := maxf(art_reaction(d),recoil_strength * 0.95)
		torso.basis = Basis.from_euler(Vector3(0.24*jolt,-0.20*jolt,0.12*jolt*recoil_impulse.x))*torso.basis
		arms[0].rotation.x -= 0.22*jolt
		arms[1].rotation.x += 0.16*jolt
	if contact_shadow and contact_shadow_mat:
		contact_shadow.visible = not reduced
		if contact_shadow.visible:
			var h_air := maxf(0.0,position.y)
			var sy := maxf(0.2,scale.y)
			contact_shadow.position = Vector3(0.0,(0.030 - h_air) / sy,0.0)
			var air_t := clampf(h_air / 4.2,0.0,1.0)
			var s_sc := lerpf(1.0,0.62,air_t)
			contact_shadow.scale = Vector3(s_sc,1.0,s_sc)
			contact_shadow_mat.albedo_color.a = lerpf(0.76 if enemy else 0.80,0.42,air_t)
	pair.pose(d,self,opponent)
	if pair.model.visible: sword = pair.socket
	star.follow(self,d,time)
	if not enemy and star and star.active_avatar and star.active_avatar.weapon_aura_id != weapon_aura_id:
		star.active_avatar.set_weapon_aura(weapon_aura_id)
	if enemy:
		# Break and shift can already be one tick old when the arena first draws them.
		# The lunge uses its own streak across the locked segment.
		var reset:bool = d.left==d.duration and (wind or (d.move=="lance" and d.state=="recover"))
		if reset or down or d.state=="shift":
			clear_trail()
			return
	elif down or cut==1.0 or (d.action=="echo" and cut>0.0):
		clear_trail()
		return
	# On the first hit-stop tick the pose has advanced. Frozen steps clear the events.
	if not d.freeze or d.outcome!="" or (enemy and not d.events.is_empty()):
		# A new swing must not bridge the previous arc across the boss.
		if not enemy and d.age==1 and (d.ATTACKS.has(d.action) or d.action=="shatter" or is_tech): trail.history.clear()
		var w_id:int = 1 if dual else (0 if enemy else d.weapon)
		var reach := 1.13 if dual else (1.92 if enemy else (2.22 if w_id==2 else (2.50 if w_id==3 else (1.92 if w_id in [4,5] else (1.24 if w_id==6 else 1.56)))))
		var base_hex:String = HeroSpec.STYLES[clampi(d.hero_id,0,HeroSpec.COUNT-1)][4] if not enemy else rune.substr(1)
		var tint := Color("ffb353") if dual and sword==twins[0] else Color(base_hex)
		if is_tech:
			match d.action:
				"tech_blink","tech_dimslash": tint = Color("e17aff")
				"tech_star","tech_aegis","tech_gatelances","tech_smite": tint = Color("ffd870")
				"tech_flurry","tech_blossom": tint = Color("ff5fa2")
				"tech_pierce","tech_meteor","tech_inferno","tech_nova": tint = Color("ff5c24")
				"tech_water","tech_frost": tint = Color("4ef2ff")
				"tech_thunder": tint = Color("a67aff")
				"tech_blackhole": tint = Color("c96bff")
				"tech_earth": tint = Color("ffb838")
				"tech_wind": tint = Color("42f59e")
				"tech_nature": tint = Color("ff80c4")
				"tech_dual": tint = Color("ff6c38") if d.age%2==0 else Color("5ef2ff")
				"tech_gatling": tint = Color("ff3b5c") if d.age%2==0 else Color("ffd852")
				"tech_haki","tech_kingslam": tint = Color("ff1438")
				"tech_strings": tint = Color("ff245e") if d.age%2==0 else Color("ffe070")
				_: tint = Color(base_hex).lightened(0.22)
		var trace_on:bool = ((load>0.18 or cut>0.08) if is_tech else (load>0.26 or cut>0.12)) and d.outcome==""
		var flare := 1.0
		if not enemy:
			if d.action in ["totality","tech_gatling","tech_haki","tech_strings","tech_kingslam"]: flare = 1.84
			elif is_tech: flare = 1.66
			elif d.action in ["heavy","plunge","light3","counter","echo","shatter"] or d.action in d.WeaponSpec.ARTS: flare = 1.48
			elif d.action in ["light1","light2","air1","air2"]: flare = 1.32
		var trace_grip:Node3D = star.active_avatar.weapon_root_r if (star and star.active_avatar and star.active_avatar.weapon_root_r) else sword
		var sec_col := Color("fff2d8")
		var is_prism := false
		if not enemy and weapon_aura_id > 0 and weapon_aura_id < AURA_TRAIL_COLORS.size():
			var ap:Array = AURA_TRAIL_COLORS[weapon_aura_id]
			if not is_tech:
				tint = Color(ap[0])
			sec_col = Color(ap[1])
			is_prism = (weapon_aura_id == 4)
			flare = maxf(flare,1.42)
		trail.trace(trace_grip,reach,tint,trace_on,reduced,0.13 if dual else 0.0,flare,w_id,sec_col,is_prism)
