extends RefCounted

# Only sample presentation. Duel owns the clock, including hit stop and interruption.
const PARRY_CONTACT := 5
const PARRY_END := 19
var model:Node3D
var bones:Skeleton3D
var player:AnimationPlayer
var tree := AnimationTree.new()
var clip := AnimationNodeAnimation.new()
var wings:MeshInstance3D
var socket := Node3D.new()
var grip:int
var enemy:bool
var duel_id := 0
var exit_start := -1
var exit_state := ""
var exit_body:Transform3D
var exit_arms:Array[Basis] = []
var exit_edge:Basis
var guard_turn := Quaternion.IDENTITY

func _init(actor):
	enemy = actor.enemy
	var scene:PackedScene = load("res://game/assets/knight/Knight.glb" if enemy else "res://game/assets/warden/Warden.glb")
	model = scene.instantiate()
	model.visible = false
	# GLB coordinates already include the actor's real size in metres.
	model.scale = Vector3.ONE/actor.scale
	actor.add_child(model)
	model.add_child(socket)
	bones = model.get_node("Skeleton3D")
	grip = bones.find_bone("grip_R")
	for part in bones.get_children():
		if not part is MeshInstance3D: continue
		if part.name!="body": wings = part
		for i in part.mesh.get_surface_count():
			var mat:StandardMaterial3D = part.mesh.surface_get_material(i)
			mat.vertex_color_use_as_albedo = true
			mat.rim_enabled = true
			mat.rim = 0.36
			mat.rim_tint = 0.72
	player = model.get_node("AnimationPlayer")
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var graph := AnimationNodeBlendTree.new()
	clip.animation = "cleave" if enemy else "parry"
	graph.add_node("Motion",clip)
	graph.add_node("Clock",AnimationNodeTimeSeek.new())
	graph.connect_node("Clock",0,"Motion")
	graph.connect_node("output",0,"Clock")
	tree.tree_root = graph
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	model.add_child(tree)
	tree.anim_player = tree.get_path_to(player)
	tree.active = true

func sample(id:StringName,tick:float):
	if clip.animation!=id: clip.animation = id
	tree.set("parameters/Clock/seek_request",tick/60.0)
	tree.advance(0)

func frame(d) -> float:
	if d.outcome=="won" or d.state not in ["wind","link","recover"]: return -1
	var elapsed:int = d.duration-d.left
	if enemy:
		var spec = d.Knight.MOVES.get(d.move)
		if not spec: return -1
		# Hold the ready pose during the extra assist ticks. Keep the cut at full speed.
		if d.state=="wind":
			var ready_at := 36 if d.move=="cleave" else floori(spec.contact_tick*0.74)
			return mini(elapsed,maxi(ready_at,spec.contact_tick-d.left))
		# A parried cleave retraces the baked windup. The planted feet and the
		# contact pose during hit stop follow the same clock as a regular cut.
		if d.move=="cleave" and d.parry_open:
			return spec.contact_tick*float(d.left)/d.duration
		# Lead with the elbow on the return stroke instead of lingering inside
		# the target. Keep both ends of the baked recovery and the link tick.
		if d.move in ["twin","return"]:
			var span := mini(spec.recover,21)
			if elapsed<span:
				var ease := 1.8 if d.move=="twin" else 4.4
				return spec.contact_tick+span*(1.0-pow(1.0-float(elapsed)/span,ease))
		return minf(spec.clip_ticks,spec.contact_tick+elapsed)
	if d.move!="cleave" or d.action!="parry": return -1
	# An earlier successful F may still have parry_open on a subsequent press.
	if d.parry_open and elapsed<d.age:
		var remaining:int = PARRY_END-(d.age-elapsed)
		return lerpf(PARRY_CONTACT,PARRY_END,float(elapsed)/remaining)
	var limit := 13 if d.assist else 9
	var ready := PARRY_CONTACT-1
	if d.age<=limit or d.guard: return mini(d.age,ready)
	return ready*float(PARRY_END-d.age)/(PARRY_END-limit)

# At a successful parry the same animation plays at different distances. Aim the
# wrist at the visible edge, then release the correction during follow-through.
func match_guard(opponent,weight:float):
	var start:Vector3 = bones.to_local(opponent.sword.to_global(Vector3.UP*0.33))
	var tip:Vector3 = bones.to_local(opponent.sword.to_global(Vector3.UP*1.92))
	if tip.z-start.z<0.01: return
	var point := start.lerp(tip,clampf((-0.70-start.z)/(tip.z-start.z),0,1))
	var hand := bones.get_bone_global_pose(grip)
	var reach := point-hand.origin
	if reach.length()>1.56 or reach.length()<0.30: return
	var angle := Quaternion(Vector3.UP,(hand.basis.inverse()*reach).normalized())
	if angle.get_angle()>PI*0.55: return
	var turn := Quaternion.IDENTITY.slerp(angle,weight)
	bones.set_bone_pose_rotation(grip,bones.get_bone_pose_rotation(grip)*turn)

# Steer the actual grip in rig space so the edge, trail and skin stay together.
func knight_wrist(d,tick:float):
	var offset:float = tick-d.Knight.MOVES[d.move].contact_tick
	if offset<=-5 or offset>=7: return
	var hand := bones.get_bone_global_pose(grip).basis
	var turn := Basis.IDENTITY
	match d.move:
		"lance":
			var weight := smoothstep(-5,-1,offset)*(1.0-smoothstep(1,7,offset))
			turn = Basis(Vector3.UP,-0.105*weight)
		"twin":
			var angle := 0.085 if d.parry_open else -0.04
			turn = Basis(Vector3.UP,angle*smoothstep(-4,0,offset)*(1.0-smoothstep(0,4,offset)))
		"return":
			var lift := 0.22*smoothstep(-5,-2,offset)
			lift *= 1.0-smoothstep(0,7,offset) if d.parry_open else 1.0-smoothstep(-2,2,offset)
			turn = Basis(Quaternion(hand.y,hand.y.slerp(Vector3.UP,lift)))
		_: return
	var local := hand.inverse()*turn*hand
	bones.set_bone_pose_rotation(grip,bones.get_bone_pose_rotation(grip)*local.get_rotation_quaternion())

# The other line attacks use the procedural guard. Meet the incoming edge
# near the middle of the Warden's blade without moving either character.
func line_guard(d,actor,opponent):
	if d.move not in ["lance","twin","return"] or d.action!="parry": return
	var sword:Node3D = actor.sword
	var elapsed:int = d.duration-d.left
	# Release the contact orientation instead of chasing the retreating blade.
	if d.parry_open and elapsed>0:
		if elapsed<d.age and elapsed<5:
			sword.basis *= Basis(guard_turn.slerp(Quaternion.IDENTITY,smoothstep(0,5,elapsed)))
		return
	var weight := 1.0
	if d.state=="wind" and d.age+d.left<=(13 if d.assist else 9):
		weight = 1.0-smoothstep(0,4,d.left)
	elif not d.parry_open: return
	if weight<=0: return
	var point := Geometry3D.get_closest_point_to_segment(sword.to_global(Vector3.UP*0.81),
		opponent.sword.to_global(Vector3.UP*0.33),opponent.sword.to_global(Vector3.UP*1.92))
	var reach := sword.to_local(point)
	guard_turn = Quaternion.IDENTITY
	if reach.length()<0.33 or reach.length()>1.56: return
	guard_turn = Quaternion(Vector3.UP,reach.normalized())
	sword.basis *= Basis(Quaternion.IDENTITY.slerp(guard_turn,weight))

# On exit the procedural model owns the pose immediately. Project each articulated
# arm onto its single pivot and preserve the socket orientation in actor space.
func begin_exit(actor):
	exit_body = bones.get_bone_global_pose(bones.find_bone("spine"))
	exit_body.origin /= actor.scale
	exit_arms.clear()
	for side in ["_L","_R"]:
		var upper := bones.get_bone_pose_rotation(bones.find_bone("arm"+side))
		var elbow := bones.get_bone_pose_rotation(bones.find_bone("elbow"+side))
		exit_arms.append(Basis(upper*Quaternion.IDENTITY.slerp(elbow,0.32/0.62)))
	exit_edge = bones.get_bone_global_pose(grip).basis

func blend_exit(d,actor,leaving:bool):
	var state:String = d.state if enemy else d.action
	var progress:int = d.duration-d.left if enemy else d.age
	if leaving and d.outcome=="":
		begin_exit(actor)
		exit_state = state
		exit_start = progress
	if state!=exit_state or d.outcome!="": exit_start = -1
	if exit_start<0: return
	# Use state age instead of render time. Do not blend across a new hit marker.
	var length := 12 if enemy else 7
	if enemy and d.move=="fall": length = 18
	if not enemy and d.ATTACKS.has(state): length = d.attack_data(state)[0]
	var age := progress-exit_start+1
	if age>=length:
		exit_start = -1
		return
	var weight := smoothstep(0,length,age)
	var edge:Basis = actor.torso.basis*actor.arms[1].basis*actor.procedural_grip.basis
	actor.torso.transform = exit_body.interpolate_with(actor.torso.transform,weight)
	for i in 2:
		actor.arms[i].basis = exit_arms[i].slerp(actor.arms[i].basis,weight)
	var parent:Basis = actor.torso.basis*actor.arms[1].basis
	# Interpolate direction independently of roll so a wrist turn cannot lower the tip.
	var blended := exit_edge.slerp(edge,weight)
	var direction := exit_edge.y.slerp(edge.y,weight).normalized()
	blended = Basis(Quaternion(blended.y.normalized(),direction))*blended
	actor.procedural_grip.basis = parent.inverse()*blended

func pose(d,actor,opponent):
	var same_duel:bool = duel_id==d.get_instance_id()
	if not same_duel:
		duel_id = d.get_instance_id()
		exit_start = -1
		guard_turn = Quaternion.IDENTITY
	var leaving := same_duel and model.visible
	# The baked Warden guard includes its single blade. Two grips use the procedural guard.
	var tick := -1.0 if actor.dual else frame(d)
	model.visible = tick>=0
	actor.torso.visible = not model.visible
	for leg in actor.legs: leg.visible = not model.visible
	if not model.visible:
		blend_exit(d,actor,leaving)
		if opponent and not actor.dual: line_guard(d,actor,opponent)
		return
	exit_start = -1
	if wings: wings.visible = d.phase==2
	sample(d.Knight.MOVES[d.move].animation if enemy else "parry",tick)
	if enemy: knight_wrist(d,tick)
	if opponent and tick>=PARRY_CONTACT and tick<9:
		match_guard(opponent,1.0-smoothstep(PARRY_CONTACT,9,tick))
	# Keep the existing trail and debug probes on the same world-space socket.
	socket.transform = bones.transform*bones.get_bone_global_pose(grip)
	socket.scale = actor.scale
