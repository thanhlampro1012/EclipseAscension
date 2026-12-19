extends Node3D

# Wave-5A (Direction N) — Peak Combat Synergy Engine:
# 1. Matrix Slow-Mo (Witch Time): Perfect Dodge triggers 1.60s slow-motion dilation on Boss
#    while Hero stays at 100% combo speed + cinematic cyan-violet Matrix screen tint!
# 2. 3-VRM Joint Assist Burst ([G]): Charges to 100% via Reactions, Swaps, Parries & Core Breaks.
#    Summons BOTH reserve VRM squadmates directly onto the arena flanks for a synchronized
#    triple-hero 3D slash barrage that chains elemental reactions!
# 3. Boss Phase-II Weak-Point Core Break: Glowing 3D crystalline core exposes during heavy Phase-II
#    wind-ups; Aerial hits, Echoes, Skills, or Joint Bursts shatter it for instant stagger & SSS boost!

const AnimeAvatar = preload("res://game/art/anime_avatar.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")

var assets
var gauge := 0.0
var burst_t := 0.0
var burst_max := 1.25
var burst_stage := 0
var burst_partners:Array[int] = []
var burst_elems:Array[String] = []
var burst_origin := Vector3.ZERO
var burst_dir := Vector3.FORWARD

# Matrix Slow-Mo (Witch Time) state
var matrix_t := 0.0
var matrix_max := 1.60
var matrix_cd := 0.0
var matrix_tick_toggle := false

# Boss Weak-Point Core state
var core_active := false
var core_cd := 0.0
var core_world_pos := Vector3.ZERO
var core_root:Node3D
var core_orb:MeshInstance3D
var core_ring_a:MeshInstance3D
var core_ring_b:MeshInstance3D
var core_mat:StandardMaterial3D

# Reusable Partner VRM Showcase Slots (zero per-burst scene leaks!)
var partner_slots:Array[Node3D] = []
var partner_avatars:Array = [null,null]
var partner_loaded_ids:Array[int] = [-1,-1]
var partner_rings:Array[MeshInstance3D] = []
var partner_ring_mats:Array[StandardMaterial3D] = []

func _ready():
	name = "TeamSynergySystem"

	# Build reusable 3D Boss Weak-Point Core visual
	core_root = Node3D.new()
	core_root.name = "BossWeakCore"
	add_child(core_root)

	core_mat = StandardMaterial3D.new()
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	core_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	core_mat.albedo_color = Color(1.0,0.82,0.22,0.92)

	var oct := SphereMesh.new()
	oct.radius = 0.34
	oct.height = 0.68
	oct.radial_segments = 10
	oct.rings = 6
	core_orb = MeshInstance3D.new()
	core_orb.mesh = oct
	core_orb.material_override = core_mat
	core_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core_root.add_child(core_orb)

	var tor := TorusMesh.new()
	tor.inner_radius = 0.52
	tor.outer_radius = 0.62
	tor.rings = 24
	tor.ring_segments = 6
	core_ring_a = MeshInstance3D.new()
	core_ring_a.mesh = tor
	core_ring_a.material_override = core_mat
	core_ring_a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core_root.add_child(core_ring_a)

	core_ring_b = MeshInstance3D.new()
	core_ring_b.mesh = tor
	core_ring_b.rotation = Vector3(PI * 0.5,0.0,0.4)
	core_ring_b.material_override = core_mat
	core_ring_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core_root.add_child(core_ring_b)
	core_root.visible = false

	# Build 2 reusable partner assist rigs with ground elemental summon rings
	var ring_m := TorusMesh.new()
	ring_m.inner_radius = 0.88
	ring_m.outer_radius = 1.08
	ring_m.rings = 28
	ring_m.ring_segments = 6
	for i in 2:
		var slot := Node3D.new()
		slot.name = "AssistPartner_" + str(i)
		slot.visible = false
		add_child(slot)
		partner_slots.append(slot)

		var rm := StandardMaterial3D.new()
		rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		rm.cull_mode = BaseMaterial3D.CULL_DISABLED
		rm.albedo_color = Color(0.35,0.92,1.0,0.78)
		partner_ring_mats.append(rm)

		var gr := MeshInstance3D.new()
		gr.mesh = ring_m
		gr.position = Vector3(0.0,0.08,0.0)
		gr.material_override = rm
		gr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slot.add_child(gr)
		partner_rings.append(gr)

func _exit_tree():
	for i in partner_avatars.size():
		partner_avatars[i] = null
	partner_loaded_ids = [-1,-1]

func reset_combat():
	gauge = 0.0
	burst_t = 0.0
	burst_stage = 0
	burst_partners.clear()
	burst_elems.clear()
	matrix_t = 0.0
	matrix_cd = 0.0
	matrix_tick_toggle = false
	core_active = false
	core_cd = 0.0
	if core_root: core_root.visible = false
	for s in partner_slots:
		if s: s.visible = false

func add_gauge(amount:float):
	gauge = clampf(gauge + amount,0.0,100.0)

func can_trigger_burst() -> bool:
	return gauge >= 100.0 and burst_t <= 0.0

func trigger_matrix(bonus_dur:=0.0) -> bool:
	if matrix_cd > 0.0 or matrix_t > 0.0:
		return false
	matrix_max = 1.60 + bonus_dur
	matrix_t = matrix_max
	matrix_cd = 5.5
	matrix_tick_toggle = false
	add_gauge(16.0)
	return true

func is_matrix_active() -> bool:
	return matrix_t > 0.0

func should_slow_boss_tick() -> bool:
	if matrix_t <= 0.0:
		return false
	matrix_tick_toggle = not matrix_tick_toggle
	return matrix_tick_toggle

func _ensure_partner_avatar(slot_i:int,hero_id:int):
	if slot_i < 0 or slot_i >= 2 or assets == null:
		return
	if partner_loaded_ids[slot_i] == hero_id and partner_avatars[slot_i] != null:
		return
	if partner_avatars[slot_i] != null and is_instance_valid(partner_avatars[slot_i]):
		partner_avatars[slot_i].queue_free()
		partner_avatars[slot_i] = null
	var p:String = assets.hero_path_for(hero_id)
	if p == "":
		partner_loaded_ids[slot_i] = -1
		return
	var av := AnimeAvatar.new()
	av.assets = assets
	partner_slots[slot_i].add_child(av)
	if av.load_from_path(p,false,1.62):
		partner_avatars[slot_i] = av
		partner_loaded_ids[slot_i] = hero_id
	else:
		av.queue_free()
		partner_loaded_ids[slot_i] = -1

func start_joint_burst(d,squad,boss_pos:Vector3,fwd:Vector3,arena_r:float) -> Dictionary:
	if not can_trigger_burst():
		return {"ok":false}
	gauge = 0.0
	burst_t = burst_max
	burst_stage = 0
	burst_origin = boss_pos
	burst_dir = fwd.normalized() if fwd.length_squared() > 0.001 else Vector3.FORWARD
	burst_partners.clear()
	burst_elems.clear()
	for i in squad.squad_ids.size():
		if i != squad.active_slot:
			var hid:int = int(squad.squad_ids[i])
			burst_partners.append(hid)
			burst_elems.append(squad.element_for_hero(hid))
	var side := Vector3(-burst_dir.z,0.0,burst_dir.x)
	for pi in mini(2,burst_partners.size()):
		var hid:int = burst_partners[pi]
		_ensure_partner_avatar(pi,hid)
		var slot_n := partner_slots[pi]
		var sgn := -1.0 if pi == 0 else 1.0
		var p_pos := boss_pos + side * (sgn * 2.55) - burst_dir * 0.95
		if p_pos.length() > arena_r - 1.2:
			p_pos = p_pos.normalized() * (arena_r - 1.2)
		slot_n.position = Vector3(p_pos.x,0.0,p_pos.z)
		var to_b := boss_pos - slot_n.position
		to_b.y = 0.0
		if to_b.length_squared() > 0.01:
			slot_n.rotation.y = atan2(-to_b.x,-to_b.z)
		var ec:Color = squad.element_color(burst_elems[pi])
		partner_ring_mats[pi].albedo_color = Color(ec.r * 1.25,ec.g * 1.25,ec.b * 1.25,0.82)
		slot_n.visible = true
		if partner_avatars[pi] != null:
			partner_avatars[pi].override_state = "heavy" if pi == 0 else "light_3"
			partner_avatars[pi].set_weapon(0,false)
			partner_avatars[pi].update_avatar(slot_n,d,0.05,false)
	return {
		"ok":true,
		"partners":burst_partners.duplicate(),
		"elems":burst_elems.duplicate()
	}

func advance(dt:float,d,time:float,enabled:bool) -> Dictionary:
	var out := {"wave":0,"elem":"","partner_id":-1,"pos":burst_origin}
	if not enabled or d == null or d.outcome != "":
		if core_root: core_root.visible = false
		core_active = false
		if burst_t > 0.0:
			burst_t = 0.0
			for s in partner_slots:
				if s: s.visible = false
		matrix_t = 0.0
		return out

	if matrix_cd > 0.0: matrix_cd = maxf(0.0,matrix_cd - dt)
	if matrix_t > 0.0: matrix_t = maxf(0.0,matrix_t - dt)
	if core_cd > 0.0: core_cd = maxf(0.0,core_cd - dt)

	# 1. Animate & Trigger 2 Synchronized Joint Burst Strike Waves (at 0.25 and 0.62 progress)
	if burst_t > 0.0:
		burst_t = maxf(0.0,burst_t - dt)
		var u := 1.0 - burst_t / maxf(0.1,burst_max)
		var side := Vector3(-burst_dir.z,0.0,burst_dir.x)
		for pi in mini(2,burst_partners.size()):
			var slot_n := partner_slots[pi]
			var sgn := -1.0 if pi == 0 else 1.0
			var dash_in := smoothstep(0.0,0.45,u)
			var b_pos:Vector3 = d.boss
			var p_goal:Vector3 = b_pos + side * (sgn * lerpf(3.2,1.65,dash_in)) - burst_dir * lerpf(1.6,0.35,dash_in)
			slot_n.position = Vector3(p_goal.x,0.0,p_goal.z)
			var to_b:Vector3 = b_pos - slot_n.position
			to_b.y = 0.0
			if to_b.length_squared() > 0.01:
				slot_n.rotation.y = atan2(-to_b.x,-to_b.z)
			partner_rings[pi].rotation.y = time * (3.2 if pi == 0 else -3.2)
			var fade_p := 1.0 - smoothstep(0.78,1.0,u)
			slot_n.scale = Vector3.ONE * lerpf(0.85,1.0,smoothstep(0.0,0.14,u)) * maxf(0.05,fade_p)
			if partner_avatars[pi] != null:
				partner_avatars[pi].update_avatar(slot_n,d,time + float(pi) * 0.25,false)
		if burst_stage == 0 and u >= 0.24 and burst_partners.size() >= 1:
			burst_stage = 1
			out.wave = 1
			out.partner_id = burst_partners[0]
			out.elem = burst_elems[0]
			out.pos = d.boss
		elif burst_stage == 1 and u >= 0.60 and burst_partners.size() >= 2:
			burst_stage = 2
			out.wave = 2
			out.partner_id = burst_partners[1]
			out.elem = burst_elems[1]
			out.pos = d.boss
		if burst_t <= 0.0:
			for s in partner_slots:
				if s:
					s.visible = false
					s.scale = Vector3.ONE

	# 2. Boss Phase-II Weak-Point Core Exposure
	var heavy_wind:bool = d.phase >= 2 and d.state == "wind" and d.left >= 8 and d.move in ["cleave","lance","ring","slam","breath","prism","swoop","fall","landing","twin"]
	if heavy_wind and core_cd <= 0.0:
		core_active = true
		var ch := 3.2 if d.encounter.id in ["sky_wyvern","eldritch","titan"] else (1.8 if d.encounter.id == "arachnid" else 2.15)
		core_world_pos = d.boss + Vector3.UP * ch
		core_root.visible = true
		core_root.global_position = core_world_pos
		var pulse := 0.88 + 0.24 * sin(time * 16.0)
		core_orb.scale = Vector3.ONE * pulse
		core_ring_a.rotation = Vector3(time * 3.8,time * 2.4,0.0)
		core_ring_b.rotation = Vector3(-time * 3.2,0.5,time * 4.1)
	else:
		core_active = false
		core_root.visible = false

	return out

func try_break_core(d,is_burst:=false) -> bool:
	if not core_active:
		return false
	var qualified:bool = is_burst or d.action in ["air1","air2","plunge","echo","counter","totality"] or d.flight_ticks > 0 or d.TechniqueSpec.is_tech_action(d.action)
	if not qualified:
		return false
	core_active = false
	core_cd = 7.5
	if core_root: core_root.visible = false
	add_gauge(30.0)
	return true
