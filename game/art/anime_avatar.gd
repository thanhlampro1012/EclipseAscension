extends Node3D

# Direction-1 True Smooth-Skinned 3D Anime Humanoid Avatar Controller:
# - Loads ANY VRoid (.vrm), Blender, or Sketchfab (.glb) character at runtime
# - Auto-maps VRM0 / VRM1 / Mixamo / Blender / Unity Humanoid skeletons
# - Converts all surfaces to AAA Genshin/Honkai Cel-Toon + Tinted Ink Outline while keeping real textures
# - Retargets external Mixamo/Blender skeletal animations (.glb) with smooth crossfading
# - Drives organic full-body skeletal motion + VRM facial BlendShapes when no external clip is loaded
# - Simulates real-time Verlet Spring-Bone physics on hair, twin-tails, skirts, coats, and ribbons
# - Attaches 3D weapons cleanly to actual RightHand / LeftHand bones via BoneAttachment3D

const CEL_SHADER = preload("res://game/art/anime_cel.gdshader")
const OUTLINE_SHADER = preload("res://game/art/anime_outline.gdshader")
const OVERLAY_SHADER = preload("res://game/art/anime_vrm_overlay.gdshader")
const AFTERIMAGE_SHADER = preload("res://game/art/afterimage.gdshader")
const TEX_FABRIC_NOR = preload("res://game/assets/pbr/fabric_leather_nor_gl.jpg")
const TEX_METAL_NOR = preload("res://game/assets/pbr/metal_plate_nor_gl.jpg")
const Arsenal3D = preload("res://game/art/arsenal_3d.gd")
const AnimeAssets = preload("res://game/art/anime_assets.gd")
const HeroSpec = preload("res://game/core/hero_spec.gd")

const BONE_ALIASES := {
	"hips":["hips","hip","pelvis","j_bip_c_hips","lowerbody","root_hips","c_root"],
	"spine":["spine","spine0","spine_01","spine_001","j_bip_c_spine","torso","upperbody"],
	"chest":["spine1","spine_02","spine_002","chest","j_bip_c_chest","upperbody2"],
	"upper_chest":["spine2","spine_03","spine_003","upperchest","upper_chest","j_bip_c_upperchest"],
	"neck":["neck","neck_01","j_bip_c_neck"],
	"head":["head","j_bip_c_head"],
	"shoulder_l":["leftshoulder","shoulder_l","l_shoulder","clavicle_l","j_bip_l_shoulder","shoulderl"],
	"upper_arm_l":["leftupperarm","leftarm","upperarm_l","upper_arm_l","arm_l","l_upperarm","l_arm","j_bip_l_upperarm"],
	"lower_arm_l":["leftlowerarm","leftforearm","lowerarm_l","forearm_l","elbow_l","l_lowerarm","l_forearm","j_bip_l_lowerarm"],
	"hand_l":["lefthand","hand_l","wrist_l","l_hand","j_bip_l_hand"],
	"shoulder_r":["rightshoulder","shoulder_r","r_shoulder","clavicle_r","j_bip_r_shoulder","shoulderr"],
	"upper_arm_r":["rightupperarm","rightarm","upperarm_r","upper_arm_r","arm_r","r_upperarm","r_arm","j_bip_r_upperarm"],
	"lower_arm_r":["rightlowerarm","rightforearm","lowerarm_r","forearm_r","elbow_r","r_lowerarm","r_forearm","j_bip_r_lowerarm"],
	"hand_r":["righthand","hand_r","wrist_r","r_hand","j_bip_r_hand"],
	"upper_leg_l":["leftupperleg","leftupleg","upperleg_l","thigh_l","l_thigh","l_upperleg","j_bip_l_upperleg"],
	"lower_leg_l":["leftlowerleg","leftleg","lowerleg_l","calf_l","shin_l","knee_l","l_calf","l_lowerleg","j_bip_l_lowerleg"],
	"foot_l":["leftfoot","foot_l","ankle_l","l_foot","j_bip_l_foot"],
	"upper_leg_r":["rightupperleg","rightupleg","upperleg_r","thigh_r","r_thigh","r_upperleg","j_bip_r_upperleg"],
	"lower_leg_r":["rightlowerleg","rightleg","lowerleg_r","calf_r","shin_r","knee_r","r_calf","r_lowerleg","j_bip_r_lowerleg"],
	"foot_r":["rightfoot","foot_r","ankle_r","r_foot","j_bip_r_foot"]
}

const SPRING_KEYWORDS := [
	"hair","hairjoint","bang","pony","tail","skirt","coat","ribbon","scarf","cape","sleeve",
	"mantle","hem","braid","ahoge","ear","j_sec_","spring","cloth","frill","sash"
]

const ANIM_STATE_KEYWORDS := {
	"idle":["sword_idle","idle_loop","idle","stand","breathe","wait","ready"],
	"run_fwd":["run_fwd"],
	"run_back":["run_back"],
	"strafe_l":["strafe_l"],
	"strafe_r":["strafe_r"],
	"jog_combat":["jog_combat"],
	"run":["sprint_loop","jog_fwd_loop","run","sprint","jog","walk_loop","walk","move","locomotion"],
	"dodge_fwd":["dodge_fwd","dash_fwd","roll_fwd"],
	"dodge_back":["dodge_back","dash_back","backstep"],
	"dodge_left":["dodge_left","dash_left","sidestep_l"],
	"dodge_right":["dodge_right","dash_right","sidestep_r"],
	"dash":["roll","dash","dodge","evade","step","warp"],
	"air_1":["air_1","air1","air_slash_1"],
	"air_2":["air_2","air2","air_slash_2"],
	"plunge":["plunge","air_slam","dive_slash"],
	"jump":["jump_loop","jump_start","jump","air","fall","leap","fly"],
	"attack_1":["attack_1","attack1","slash_1","slash1","combo_1","combo1","sword_attack","light","slash","attack"],
	"attack_2":["attack_2","attack2","slash_2","slash2","combo_2","combo2"],
	"attack_3":["attack_3","attack3","slash_3","slash3","combo_3","combo3"],
	"heavy":["heavy","smash","cleave","strong","power"],
	"parry":["parry","deflect","counter","riposte"],
	"guard":["guard","block","defend"],
	"clash":["clash","lock","struggle"],
	"finisher":["finisher","execute","execution"],
	"hurt":["hit_chest","hit_head","hurt","hit","damage","flinch","stagger","death01"],
	"skill_wave":["skill_wave"],
	"skill_blink":["skill_blink"],
	"skill_spin":["skill_spin"],
	"skill_slam":["skill_slam"],
	"skill_summon":["skill_summon"],
	"skill_flurry":["skill_flurry"],
	"skill_beam":["skill_beam"],
	"skill_dragon":["skill_dragon"],
	"skill":["skill","spell_simple_shoot","cast","magic","spell","tech","special"],
	"ultimate":["ultimate","ult","burst","totality"],
	"victory":["victory","dance_loop","win","celebrate","emote"],
	"boss_idle":["boss_idle"],
	"boss_march":["boss_march"],
	"boss_wind_heavy":["boss_wind_heavy"],
	"boss_slash_sweep":["boss_slash_sweep"],
	"boss_lance_rush":["boss_lance_rush"],
	"boss_stagger":["boss_stagger"],
	"boss_phase2_roar":["boss_phase2_roar"],
	"boss_defeat":["boss_defeat"]
}

var assets = null
var source_path := ""
var is_enemy := false
var model_root:Node3D
var skeleton:Skeleton3D
var bones := {}          # canonical_name -> int bone_idx
var rest_rot := {}       # int bone_idx -> Quaternion
var rest_pos := {}       # int bone_idx -> Vector3
var rest_parent_gq := {} # int bone_idx -> parent global rest Quaternion (for universal retargeting!)
var cur_rot := {}        # int bone_idx -> Quaternion (smoothly blended)
var cel_mats:Array[ShaderMaterial] = []
var cel_kinds:Array[int] = []
var overlay_mats:Array[ShaderMaterial] = []
var outline_mats:Array[ShaderMaterial] = []
var katana_mats:Array[StandardMaterial3D] = []
var boss_glow_mats:Array[StandardMaterial3D] = []
var body_meshes:Array[MeshInstance3D] = []
var applied_palette_hero := -1
var applied_boss_id := ""
var is_builtin_demo := false
var custom_weapons_loaded := 0
var face_meshes:Array[MeshInstance3D] = []
var spring_chains:Array[Dictionary] = []
var finger_bones_r:Array[Dictionary] = []
var finger_bones_l:Array[Dictionary] = []
var back_attach:BoneAttachment3D
var hip_attach:BoneAttachment3D
var flight_wings:Node3D
var flight_wing_mats:Array[StandardMaterial3D] = []
var fox_tails:Node3D
var boss_p2_crown:Node3D
var boss_p2_mat:StandardMaterial3D
var boss_p2_scale := 0.0
var boss_theme_col := Color("ff3b55")
var hero_crest_rig:Node3D
var hero_crest_mat:StandardMaterial3D
# Wave-9A: 3D Dark-Fantasy Eclipse Mantle (Pauldrons + Collar Scarf + Dynamic Split-Hem Flowing Cape!)
var hero_dark_mantle:Node3D
var hero_mantle_panels:Array[Node3D] = []
var hero_mantle_cloth_mat:StandardMaterial3D
var hero_mantle_trim_mat:StandardMaterial3D

# Pure-value animation file cache (no Node/Object/Resource references -> zero ObjectDB leaks!)
static var _anim_file_cache:Dictionary = {}

# External Skeletal Animation Library (Retargeted Mixamo / Quaternius CC0 / Blender .glb clips)
var anim_clips := {}     # state_name -> Dictionary {length, loop, priority, tracks: {canon_bone -> {times, rots}}}
var active_state := "idle"
var state_time := 0.0
var loaded_anim_count := 0
var override_state := ""
var hit_recoil_vec := Vector3.ZERO
var hit_recoil_mag := 0.0

# Real Hand Weapon Attachments (BoneAttachment3D)
var hand_attach_r:BoneAttachment3D
var hand_attach_l:BoneAttachment3D
var weapon_root_r:Node3D
var weapon_root_l:Node3D
var single_blade:Node3D
var twin_blade_r:Node3D
var twin_blade_l:Node3D
var extra_weapons:Array[Node3D] = []
var current_weapon := -1
var weapon_dual := false
var blade_tip_r:Node3D
var ult_face_mode := ""
var face_weights:Dictionary = {
	"blink":0.0,
	"angry":0.0,
	"joy":0.0,
	"sorrow":0.0,
	"surprised":0.0,
	"fun":0.0,
	"mouth_a":0.0,
	"mouth_o":0.0
}
var parry_smirk_t := 0.0
var surprise_t := 0.0
var weapon_recoil_t := 0.0
var weapon_recoil_mag := 0.0
var land_squash_t := 0.0
var was_airborne := false
var lobby_flourish_t := 0.0
var lobby_flourish_max := 1.15
var lobby_flourish_state := "victory"
var cloth_impulse_vec := Vector3.ZERO
var cloth_impulse_t := 0.0
var gaze_yaw_smooth := 0.0
var gaze_pitch_smooth := 0.0
const WEAPON_AURA_SHADER = preload("res://game/art/weapon_aura.gdshader")
var weapon_aura_r:Node3D
var weapon_aura_l:Node3D
var weapon_aura_mat:ShaderMaterial
var weapon_aura_id := 0

# Motion & Secondary Physics State
var last_world_pos := Vector3.ZERO
var last_world_vel := Vector3.ZERO
var smooth_world_vel := Vector3.ZERO
var vel_initialized := false
var smooth_lean := Vector2.ZERO
var last_yaw := 0.0
var last_anim_t := -1.0
var blink_clock := 0.0
var last_style_preset := -1
var last_outline_w := -1.0
var last_outline_on := true
var last_aura_val := -1.0
var last_aura_col := Color(-1.0,-1.0,-1.0)
var last_flash_val := -1.0
var fingers_posed := false
var wing_l_node:Node3D
var wing_r_node:Node3D
var aura_rune_r:Node3D
var aura_rune_l:Node3D
var has_custom_mesh := false
var dst_faces_neg_z := true

static func _detect_faces_neg_z(skel:Skeleton3D,bone_map:Dictionary) -> bool:
	if not skel: return true
	# Primary anatomical test: in Y-up right-handed space, facing -Z has RightArm at +X and LeftArm at -X!
	if bone_map.has("upper_arm_r") and bone_map.has("upper_arm_l"):
		var rx := skel.get_bone_global_rest(int(bone_map["upper_arm_r"])).origin.x
		var lx := skel.get_bone_global_rest(int(bone_map["upper_arm_l"])).origin.x
		if absf(rx - lx) > 0.04:
			return rx > lx
	# Secondary test: toe position relative to foot (facing -Z has toe.z < foot.z)
	var foot_i:int = bone_map.get("foot_l",bone_map.get("foot_r",-1))
	if foot_i >= 0:
		var foot_z := skel.get_bone_global_rest(foot_i).origin.z
		for i in skel.get_bone_count():
			var bn := String(skel.get_bone_name(i)).to_lower()
			if "toe" in bn and not bn.ends_with("_end"):
				var dz := skel.get_bone_global_rest(i).origin.z - foot_z
				if absf(dz) > 0.015:
					return dz < 0.0
	return true

static func _norm_bone_name(raw:String) -> String:
	var s := raw.to_lower().strip_edges()
	for pref in ["mixamorig:","mixamorig_","mixamorig","def-","def_","org-","bip01_","bip01 ","valvebiped.bip01_","armature/"]:
		if s.begins_with(pref):
			s = s.substr(pref.length())
	s = s.replace(".","_").replace("-","_").replace(" ","_").replace(":","_")
	if s.ends_with("_l") or s.ends_with("_r"):
		return s
	return s

static func _match_canonical_bone(raw:String) -> String:
	var n := _norm_bone_name(raw)
	var compact := n.replace("_","")
	for canon in BONE_ALIASES:
		var list:Array = BONE_ALIASES[canon]
		if n in list or compact in list:
			return canon
	# Side-aware substring heuristics for unconventional rigs
	var is_l := n.begins_with("l_") or n.ends_with("_l") or ("left" in n) or (".l" in raw.to_lower())
	var is_r := n.begins_with("r_") or n.ends_with("_r") or ("right" in n) or (".r" in raw.to_lower())
	if "hips" in n or "pelvis" in n: return "hips"
	if "head" in n and not ("top" in n or "end" in n or "hair" in n): return "head"
	if "neck" in n: return "neck"
	if "upperchest" in compact or "chest2" in compact or "spine2" in compact: return "upper_chest"
	if "chest" in n or "spine1" in compact: return "chest"
	if "spine" in n and not ("0" in n and "hips" in n): return "spine"
	if is_l:
		if "shoulder" in n or "clavicle" in n: return "shoulder_l"
		if "upperarm" in compact or ("arm" in n and not ("fore" in n or "lower" in n)): return "upper_arm_l"
		if "lowerarm" in compact or "forearm" in compact or "elbow" in n: return "lower_arm_l"
		if "hand" in n or "wrist" in n: return "hand_l"
		if "upperleg" in compact or "upleg" in compact or "thigh" in n: return "upper_leg_l"
		if "lowerleg" in compact or "calf" in n or "shin" in n or "knee" in n: return "lower_leg_l"
		if "foot" in n or "ankle" in n: return "foot_l"
	if is_r:
		if "shoulder" in n or "clavicle" in n: return "shoulder_r"
		if "upperarm" in compact or ("arm" in n and not ("fore" in n or "lower" in n)): return "upper_arm_r"
		if "lowerarm" in compact or "forearm" in compact or "elbow" in n: return "lower_arm_r"
		if "hand" in n or "wrist" in n: return "hand_r"
		if "upperleg" in compact or "upleg" in compact or "thigh" in n: return "upper_leg_r"
		if "lowerleg" in compact or "calf" in n or "shin" in n or "knee" in n: return "lower_leg_r"
		if "foot" in n or "ankle" in n: return "foot_r"
	return ""

func load_from_path(path:String,enemy_flag:=false,target_height:=1.72) -> bool:
	clear_avatar()
	if assets == null:
		assets = AnimeAssets.new()
	is_enemy = enemy_flag
	var loaded := AnimeAssets.load_gltf_scene(path)
	if not loaded:
		return false
	source_path = path
	is_builtin_demo = ("demo_anime_rig.glb" in path)
	applied_palette_hero = -1
	model_root = Node3D.new()
	model_root.name = "AvatarRoot"
	add_child(model_root)
	model_root.add_child(loaded)

	# Locate primary Skeleton3D & collect MeshInstance3D nodes
	var skels := loaded.find_children("*","Skeleton3D",true,false)
	if not skels.is_empty():
		skeleton = skels[0] as Skeleton3D
		_map_skeleton_bones()
	var meshes := loaded.find_children("*","MeshInstance3D",true,false)
	has_custom_mesh = not meshes.is_empty()
	if not has_custom_mesh:
		clear_avatar()
		return false

	# Normalize scale, ground feet to y = 0, and auto-orient VRM0 (+Z) -> Godot (-Z)
	_normalize_transform(loaded,meshes,target_height,AnimeAssets.is_vrm0_file(path))
	# Convert imported surfaces to AAA Cel-Toon Anime Shaders (keeping ALL real textures!)
	_convert_materials(meshes)
	# Discover hair/skirt/cloth Spring-Bone chains & finger grip bones
	if skeleton:
		_discover_spring_bones()
		_discover_weapon_fingers()
		_setup_weapon_attachments()
	# Load any external Mixamo/Quaternius/Blender skeletal animations
	reload_animations()
	return true

func clear_avatar():
	if model_root and is_instance_valid(model_root):
		model_root.queue_free()
	model_root = null
	skeleton = null
	bones.clear()
	rest_rot.clear()
	rest_pos.clear()
	rest_parent_gq.clear()
	cur_rot.clear()
	cel_mats.clear()
	cel_kinds.clear()
	overlay_mats.clear()
	outline_mats.clear()
	katana_mats.clear()
	boss_glow_mats.clear()
	body_meshes.clear()
	face_meshes.clear()
	spring_chains.clear()
	finger_bones_r.clear()
	finger_bones_l.clear()
	anim_clips.clear()
	extra_weapons.clear()
	override_state = ""
	applied_boss_id = ""
	custom_weapons_loaded = 0
	hit_recoil_vec = Vector3.ZERO
	hit_recoil_mag = 0.0
	hand_attach_r = null
	hand_attach_l = null
	back_attach = null
	hip_attach = null
	flight_wings = null
	flight_wing_mats.clear()
	fox_tails = null
	boss_p2_crown = null
	boss_p2_mat = null
	boss_p2_scale = 0.0
	boss_theme_col = Color("ff3b55")
	hero_crest_rig = null
	hero_crest_mat = null
	hero_dark_mantle = null
	hero_mantle_panels.clear()
	hero_mantle_cloth_mat = null
	hero_mantle_trim_mat = null
	weapon_root_r = null
	weapon_root_l = null
	single_blade = null
	twin_blade_r = null
	twin_blade_l = null
	blade_tip_r = null
	weapon_aura_r = null
	weapon_aura_l = null
	aura_rune_r = null
	aura_rune_l = null
	wing_l_node = null
	wing_r_node = null
	weapon_aura_mat = null
	weapon_aura_id = 0
	last_aura_val = -1.0
	last_aura_col = Color(-1.0,-1.0,-1.0)
	last_flash_val = -1.0
	fingers_posed = false
	source_path = ""
	has_custom_mesh = false
	loaded_anim_count = 0
	current_weapon = -1

func _map_skeleton_bones():
	bones.clear()
	rest_rot.clear()
	rest_pos.clear()
	rest_parent_gq.clear()
	cur_rot.clear()
	if not skeleton: return
	for i in skeleton.get_bone_count():
		var bname := String(skeleton.get_bone_name(i))
		var r := skeleton.get_bone_rest(i)
		rest_rot[i] = r.basis.get_rotation_quaternion().normalized()
		rest_pos[i] = r.origin
		var p_idx := skeleton.get_bone_parent(i)
		rest_parent_gq[i] = skeleton.get_bone_global_rest(p_idx).basis.get_rotation_quaternion().normalized() if p_idx >= 0 else Quaternion.IDENTITY
		cur_rot[i] = rest_rot[i]
		var canon := _match_canonical_bone(bname)
		if canon != "" and not bones.has(canon):
			bones[canon] = i

func _normalize_transform(loaded:Node3D,meshes:Array,target_height:float,is_vrm0:bool):
	var min_y := 1e9
	var max_y := -1e9
	for node in meshes:
		var mi := node as MeshInstance3D
		if not mi or not mi.mesh: continue
		var aabb := mi.mesh.get_aabb()
		if aabb.size.length_squared() < 1e-6: continue
		# Account for mesh local scale
		var s := mi.scale.abs()
		min_y = minf(min_y,mi.position.y + aabb.position.y * s.y)
		max_y = maxf(max_y,mi.position.y + aabb.end.y * s.y)
	if skeleton and bones.has("head") and (bones.has("foot_l") or bones.has("foot_r")):
		var hy := skeleton.get_bone_global_rest(bones["head"]).origin.y + 0.16
		var fy := skeleton.get_bone_global_rest(bones.get("foot_l",bones.get("foot_r"))).origin.y - 0.06
		if hy - fy > 0.45:
			min_y = minf(min_y,fy)
			max_y = maxf(max_y,hy)
	var raw_h := max_y - min_y
	var scl := 1.0
	if raw_h > 0.15 and raw_h < 50.0:
		scl = clampf(target_height / raw_h,0.02,12.0)
	loaded.scale = Vector3.ONE * scl
	if min_y < 1e8:
		loaded.position.y = -min_y * scl
	# Auto-orient +Z forward models to Godot -Z forward using real anatomical skeleton axes (no guessing!)
	dst_faces_neg_z = _detect_faces_neg_z(skeleton,bones) if skeleton else (not is_vrm0)
	if not dst_faces_neg_z:
		model_root.rotation.y = PI
	else:
		model_root.rotation.y = 0.0

func _classify_surface(mat_name:String,mesh_name:String) -> int:
	# Wave-10D: Check material name FIRST so cloth tokens on Body mesh are NEVER misclassified as Skin!
	var m_low := mat_name.to_lower()
	var n_low := mesh_name.to_lower()
	if m_low != "":
		for tok in ["cloth","tops","bottoms","shirt","jacket","coat","dress","skirt","pants","shoe","boot","sleeve","glove","cape","ribbon","tie","belt","scarf","hood","uniform","suit","vest","socks","hat","acc","onepiece","outfit"]:
			if tok in m_low:
				return 0
		if "metal" in m_low or "steel" in m_low or "blade" in m_low or "armor" in m_low or "gold" in m_low or "silver" in m_low or "sword" in m_low or "buckle" in m_low:
			return 4
		if ("eye" in m_low or "iris" in m_low or "cornea" in m_low or "eyeball" in m_low) and not ("brow" in m_low or "lash" in m_low or "lid" in m_low):
			return 3
		if "hair" in m_low or "bang" in m_low or "pony" in m_low or "braid" in m_low or "ahoge" in m_low:
			return 2
		if "face" in m_low or "skin" in m_low or "mouth" in m_low or "brow" in m_low or "lash" in m_low or "cheek" in m_low:
			return 1
	if ("eye" in n_low or "iris" in n_low or "cornea" in n_low or "eyeball" in n_low) and not ("brow" in n_low or "lash" in n_low or "lid" in n_low):
		return 3
	if "hair" in n_low or "bang" in n_low or "pony" in n_low or "braid" in n_low or "ahoge" in n_low:
		return 2
	if "face" in n_low or "skin" in n_low or "mouth" in n_low or "brow" in n_low or "lash" in n_low or "cheek" in n_low:
		return 1
	if "metal" in n_low or "steel" in n_low or "blade" in n_low or "armor" in n_low or "gold" in n_low or "silver" in n_low or "sword" in n_low:
		return 4
	return 0

func _convert_materials(meshes:Array):
	cel_mats.clear()
	cel_kinds.clear()
	overlay_mats.clear()
	outline_mats.clear()
	katana_mats.clear()
	boss_glow_mats.clear()
	body_meshes.clear()
	face_meshes.clear()
	for node in meshes:
		var mi := node as MeshInstance3D
		if not mi or not mi.mesh: continue
		mi.extra_cull_margin = 2.5
		body_meshes.append(mi)
		if mi.get_blend_shape_count() > 0:
			face_meshes.append(mi)
		for si in mi.mesh.get_surface_count():
			var orig:Material = mi.get_active_material(si)
			var mname := String(orig.resource_name) if orig else ""
			var mlow := mname.to_lower()
			var is_boss_emissive := is_enemy and orig is StandardMaterial3D and ("glow" in mlow or "core" in mlow or "visor" in mlow)
			if is_boss_emissive:
				var em_copy := (orig as StandardMaterial3D).duplicate() as StandardMaterial3D
				em_copy.emission_enabled = true
				# Wave-8E: Clamp boss emissive intensity so PBR armor texture stays crisp (zero neon bloom wash!)
				em_copy.emission_energy_multiplier = clampf(em_copy.emission_energy_multiplier,0.85,1.45)
				mi.set_surface_override_material(si,em_copy)
				boss_glow_mats.append(em_copy)
				continue
			var is_vrm_overlay := ("eyehighlight" in mlow or "eyeextra" in mlow or "eyeline" in mlow or "eyelash" in mlow or "facebrow" in mlow or "highlight" in mlow)
			var kind := _classify_surface(mname,String(mi.name))

			if is_vrm_overlay and orig is BaseMaterial3D:
				# Crisp alpha-blended VRoid lashes, brows & luminous eye catchlights (zero jagged scissor artifacts!)
				var bm_o := orig as BaseMaterial3D
				var ovm := ShaderMaterial.new()
				ovm.shader = OVERLAY_SHADER
				ovm.render_priority = 2 if ("highlight" in mlow or "extra" in mlow) else 1
				if bm_o.albedo_texture:
					ovm.set_shader_parameter("albedo_tex",bm_o.albedo_texture)
					ovm.set_shader_parameter("has_albedo_tex",true)
				ovm.set_shader_parameter("albedo_color",bm_o.albedo_color)
				ovm.set_shader_parameter("brightness_mul",1.02 if ("highlight" in mlow or "extra" in mlow) else 0.78)
				mi.set_surface_override_material(si,ovm)
				overlay_mats.append(ovm)
				continue

			var cel := ShaderMaterial.new()
			cel.shader = CEL_SHADER
			cel.set_shader_parameter("surface_kind",kind)
			cel.set_shader_parameter("style_preset",assets.shader_preset)
			# Wave-11B: Attach real CC0 micro-detail normal maps on Cloth (0) & Metal/Armor (4) only
			if kind == 0:
				cel.set_shader_parameter("detail_normal_tex",TEX_FABRIC_NOR)
				cel.set_shader_parameter("has_detail_normal",true)
				cel.set_shader_parameter("detail_normal_scale",0.36)
				cel.set_shader_parameter("detail_uv_scale",7.5)
			elif kind == 4:
				cel.set_shader_parameter("detail_normal_tex",TEX_METAL_NOR)
				cel.set_shader_parameter("has_detail_normal",true)
				cel.set_shader_parameter("detail_normal_scale",0.52)
				cel.set_shader_parameter("detail_uv_scale",4.5)

			var has_alb := false
			var alb_tex:Texture2D = null
			var alb_col := Color.WHITE
			var use_scissor := false
			var scissor_t := 0.42
			var skip_outline := ("highlight" in mlow or "cornea" in mlow or "eyeline" in mlow or "lash" in mlow or "brow" in mlow or "mouth" in mlow or "eye" in mlow)

			if orig is BaseMaterial3D:
				var bm := orig as BaseMaterial3D
				alb_col = bm.albedo_color
				if bm.albedo_texture:
					has_alb = true
					alb_tex = bm.albedo_texture
					cel.set_shader_parameter("albedo_tex",alb_tex)
					cel.set_shader_parameter("has_albedo_tex",true)
				cel.set_shader_parameter("albedo_color",alb_col)
				if bm.normal_enabled and bm.normal_texture:
					cel.set_shader_parameter("normal_tex",bm.normal_texture)
					cel.set_shader_parameter("has_normal_tex",true)
					cel.set_shader_parameter("normal_scale",bm.normal_scale)
				if bm.emission_enabled:
					if bm.emission_texture:
						cel.set_shader_parameter("emission_tex",bm.emission_texture)
						cel.set_shader_parameter("has_emission_tex",true)
					cel.set_shader_parameter("emission_color",bm.emission)
					cel.set_shader_parameter("emission_energy",clampf(bm.emission_energy_multiplier,0.0,1.6))
				cel.set_shader_parameter("roughness_val",bm.roughness)
				cel.set_shader_parameter("metallic_val",bm.metallic)
				if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR or bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
					use_scissor = true
					scissor_t = bm.alpha_scissor_threshold if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR else (0.24 if kind == 2 else 0.30)
					cel.set_shader_parameter("use_alpha_scissor",true)
					cel.set_shader_parameter("alpha_scissor_threshold",scissor_t)
					if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and kind == 3:
						skip_outline = true

			if not skip_outline and kind != 3:
				var outl := ShaderMaterial.new()
				outl.shader = OUTLINE_SHADER
				outl.set_shader_parameter("has_albedo_tex",has_alb)
				if alb_tex: outl.set_shader_parameter("albedo_tex",alb_tex)
				outl.set_shader_parameter("albedo_color",alb_col)
				outl.set_shader_parameter("use_alpha_scissor",use_scissor)
				outl.set_shader_parameter("alpha_scissor_threshold",scissor_t)
				outl.set_shader_parameter("outline_width",assets.outline_width)
				outl.set_shader_parameter("is_face",kind == 1)
				cel.next_pass = outl
				outline_mats.append(outl)

			mi.set_surface_override_material(si,cel)
			cel_mats.append(cel)
			cel_kinds.append(kind)
	last_style_preset = assets.shader_preset
	last_outline_w = assets.outline_width

func _bone_depth(idx:int) -> int:
	var d := 0
	var cur := idx
	while cur >= 0 and d < 40:
		cur = skeleton.get_bone_parent(cur)
		d += 1
	return d

func _discover_spring_bones():
	spring_chains.clear()
	if not skeleton: return
	var core_indices := {}
	for k in bones: core_indices[bones[k]] = true
	for i in skeleton.get_bone_count():
		if core_indices.has(i): continue
		var bn := String(skeleton.get_bone_name(i)).to_lower()
		if bn.ends_with("_end") or "bust" in bn or "breast" in bn or "faceeye" in bn:
			continue
		var matched := false
		for kw in SPRING_KEYWORDS:
			if kw in bn:
				matched = true
				break
		if not matched: continue
		var parent := skeleton.get_bone_parent(i)
		if parent < 0: continue
		var g_rest := skeleton.get_bone_global_rest(i)
		var local_dir := Vector3.DOWN
		var seg_len := 0.14
		var children := skeleton.get_bone_children(i)
		if not children.is_empty():
			var c_off := skeleton.get_bone_rest(children[0]).origin
			if c_off.length() > 0.015:
				seg_len = clampf(c_off.length(),0.04,0.55)
				local_dir = c_off.normalized()
		var tip_world:Vector3 = skeleton.to_global(g_rest * (local_dir * seg_len)) if skeleton.is_inside_tree() else (g_rest * (local_dir * seg_len))
		var is_hair := ("hair" in bn or "bang" in bn or "pony" in bn or "braid" in bn or "ribbon" in bn)
		spring_chains.append({
			"idx":i,
			"parent":parent,
			"depth":_bone_depth(i),
			"local_dir":local_dir,
			"len":seg_len,
			"rest_q":rest_rot[i],
			"tip":tip_world,
			"prev_tip":tip_world,
			"stiffness":0.44 if is_hair else 0.48,
			"drag":0.78,
			"gravity":0.10 if is_hair else 0.09,
			"max_ang":0.44 if is_hair else 0.36
		})
	# Sort parent -> child so child bones always read updated parent global pose in the same frame!
	spring_chains.sort_custom(func(a,b): return int(a.depth) < int(b.depth))

func _discover_weapon_fingers():
	finger_bones_r.clear()
	finger_bones_l.clear()
	if not skeleton: return
	for i in skeleton.get_bone_count():
		var bn := String(skeleton.get_bone_name(i)).to_lower()
		if bn.ends_with("_end"): continue
		var is_thumb := "thumb" in bn
		var is_finger := is_thumb or ("index" in bn) or ("middle" in bn) or ("ring" in bn) or ("little" in bn) or ("pinky" in bn)
		if not is_finger: continue
		var is_r := ("_r_" in bn) or bn.ends_with(".r") or bn.ends_with("_r") or ("right" in bn)
		var is_l := ("_l_" in bn) or bn.ends_with(".l") or bn.ends_with("_l") or ("left" in bn)
		var curl_rad := 0.62 if is_thumb else (1.12 if ("1" in bn or "2" in bn) else 0.92)
		var entry := {"idx":i,"rest_q":rest_rot[i],"p_gq":rest_parent_gq.get(i,Quaternion.IDENTITY),"thumb":is_thumb,"curl":curl_rad}
		if is_r: finger_bones_r.append(entry)
		elif is_l: finger_bones_l.append(entry)

func _apply_sword_grip_fingers():
	if not skeleton: return
	# Facing -Z (VRoid in Godot): Right hand extends +X -> curling down (-Y) rotates around -Z!
	# Facing +Z (Mixamo/Rigify):  Right hand extends -X -> curling down (-Y) rotates around +Z!
	var r_sign := -1.0 if dst_faces_neg_z else 1.0
	for f in finger_bones_r:
		var bi:int = f.idx
		var p_gq:Quaternion = f.p_gq
		var axis := Vector3(0.0,0.42 * r_sign,0.90 * r_sign).normalized() if bool(f.thumb) else Vector3(0.0,0.0,r_sign)
		var char_q := Quaternion(axis,float(f.curl) * (0.78 if bool(f.thumb) else 1.0))
		var local_q := (p_gq.inverse() * char_q * p_gq).normalized()
		skeleton.set_bone_pose_rotation(bi,(local_q * (f.rest_q as Quaternion)).normalized())
	var l_scale := 1.0 if weapon_dual else 0.28
	for f in finger_bones_l:
		var bi:int = f.idx
		var p_gq:Quaternion = f.p_gq
		var axis := Vector3(0.0,-0.42 * r_sign,-0.90 * r_sign).normalized() if bool(f.thumb) else Vector3(0.0,0.0,-r_sign)
		var char_q := Quaternion(axis,float(f.curl) * l_scale)
		var local_q := (p_gq.inverse() * char_q * p_gq).normalized()
		skeleton.set_bone_pose_rotation(bi,(local_q * (f.rest_q as Quaternion)).normalized())

func _load_weapon_glb(parent:Node3D,weapon_id:int,scale_mul:=1.0) -> Node3D:
	if assets == null: return null
	var wp:String = assets.weapon_path_for(weapon_id)
	if wp == "": return null
	var loaded := AnimeAssets.load_gltf_scene(wp)
	if not loaded: return null
	var holder := Node3D.new()
	holder.name = "SculptedWeapon_" + str(weapon_id)
	holder.scale = Vector3.ONE * scale_mul
	parent.add_child(holder)
	holder.add_child(loaded)
	for node in loaded.find_children("*","MeshInstance3D",true,false):
		var mi := node as MeshInstance3D
		if not mi or not mi.mesh: continue
		for si in mi.mesh.get_surface_count():
			var mat:Material = mi.get_active_material(si)
			if mat is StandardMaterial3D:
				var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				var mlow := String(mat.resource_name).to_lower()
				if sm.emission_enabled or "glow" in mlow or "ember" in mlow or "energy" in mlow:
					sm.emission_enabled = true
					sm.emission = Color("ff3b52") if is_enemy else (Color("ff6218") if weapon_id == 5 else Color("42eaff"))
					sm.emission_energy_multiplier = maxf(sm.emission_energy_multiplier,2.4)
					katana_mats.append(sm)
				mi.set_surface_override_material(si,sm)
	custom_weapons_loaded += 1
	return holder

func _setup_weapon_attachments():
	if not skeleton: return
	var arsenal := Arsenal3D.new()
	var hr:int = bones.get("hand_r",-1)
	if hr >= 0:
		hand_attach_r = BoneAttachment3D.new()
		hand_attach_r.bone_name = skeleton.get_bone_name(hr)
		skeleton.add_child(hand_attach_r)
		weapon_root_r = Node3D.new()
		# Auto-detect VRoid horizontal T-pose hand vs vertical demo rig hand & align blade toward character FORWARD!
		var palm_off := Vector3(0.0,0.06,0.0)
		var grip_rot := Vector3(-86.0 if dst_faces_neg_z else 86.0,0.0,0.0)
		for f in finger_bones_r:
			var fn := String(skeleton.get_bone_name(int(f.idx))).to_lower()
			if "middle" in fn and ("1" in fn or "01" in fn):
				var mp := skeleton.get_bone_rest(int(f.idx)).origin
				if absf(mp.x) > absf(mp.y):
					var fwd_z := -0.022 if dst_faces_neg_z else 0.022
					palm_off = mp * 0.78 + Vector3(0.0,-0.026,fwd_z)
					grip_rot = Vector3(-92.0 if dst_faces_neg_z else 92.0,0.0,0.0)
				break
		weapon_root_r.position = palm_off
		weapon_root_r.rotation_degrees = grip_rot
		hand_attach_r.add_child(weapon_root_r)
		var w0 := _load_weapon_glb(weapon_root_r,0,1.08 if is_enemy else 1.0)
		single_blade = w0 if w0 else _build_clean_katana(weapon_root_r,is_enemy)
		var w1r := _load_weapon_glb(weapon_root_r,1,1.0)
		twin_blade_r = w1r if w1r else _build_clean_katana(weapon_root_r,is_enemy,0.82)
		twin_blade_r.visible = false
		var fallbacks := [
			func(): return arsenal.build_greatsword(weapon_root_r),
			func(): return arsenal.build_spear(weapon_root_r),
			func(): return arsenal.build_scythe(weapon_root_r),
			func(): return arsenal.build_staff(weapon_root_r),
			func(): return arsenal.build_chakram(weapon_root_r)
		]
		extra_weapons.clear()
		for i in 5:
			var wid := i + 2
			var w_glb := _load_weapon_glb(weapon_root_r,wid,1.12 if is_enemy else 1.0)
			var w_node:Node3D = w_glb if w_glb else fallbacks[i].call()
			w_node.visible = false
			extra_weapons.append(w_node)
		blade_tip_r = Node3D.new()
		blade_tip_r.position = Vector3(0.0,1.48,0.0)
		weapon_root_r.add_child(blade_tip_r)
		if not is_enemy:
			weapon_aura_r = _build_weapon_ribbon(weapon_root_r)
			aura_rune_r = weapon_aura_r.get_node_or_null("RuneRing") as Node3D
			weapon_aura_r.visible = true
	var hl:int = bones.get("hand_l",-1)
	if hl >= 0:
		hand_attach_l = BoneAttachment3D.new()
		hand_attach_l.bone_name = skeleton.get_bone_name(hl)
		skeleton.add_child(hand_attach_l)
		weapon_root_l = Node3D.new()
		var palm_l := Vector3(0.0,0.06,0.0)
		var grip_l := Vector3(-86.0 if dst_faces_neg_z else 86.0,0.0,0.0)
		for f in finger_bones_l:
			var fn := String(skeleton.get_bone_name(int(f.idx))).to_lower()
			if "middle" in fn and ("1" in fn or "01" in fn):
				var mp := skeleton.get_bone_rest(int(f.idx)).origin
				if absf(mp.x) > absf(mp.y):
					var fwd_z := -0.022 if dst_faces_neg_z else 0.022
					palm_l = mp * 0.78 + Vector3(0.0,-0.026,fwd_z)
					grip_l = Vector3(-92.0 if dst_faces_neg_z else 92.0,0.0,0.0)
				break
		weapon_root_l.position = palm_l
		weapon_root_l.rotation_degrees = grip_l
		hand_attach_l.add_child(weapon_root_l)
		var w1l := _load_weapon_glb(weapon_root_l,1,1.0)
		twin_blade_l = w1l if w1l else _build_clean_katana(weapon_root_l,is_enemy,0.82)
		twin_blade_l.visible = false
		if not is_enemy:
			weapon_aura_l = _build_weapon_ribbon(weapon_root_l)
			aura_rune_l = weapon_aura_l.get_node_or_null("RuneRing") as Node3D
			weapon_aura_l.visible = false
	# Attach 3D Anime Flight Wings & Hero Back-Crest Halos (8/8 distinct Hero silhouettes!)
	var ch_i:int = bones.get("upper_chest",bones.get("chest",bones.get("spine",-1)))
	if ch_i >= 0:
		back_attach = BoneAttachment3D.new()
		back_attach.bone_name = skeleton.get_bone_name(ch_i)
		skeleton.add_child(back_attach)
		var back_piv := Node3D.new()
		back_piv.position = Vector3(0.0,0.08,0.12 if dst_faces_neg_z else -0.12)
		if not dst_faces_neg_z: back_piv.rotation.y = PI
		back_attach.add_child(back_piv)
		if not is_enemy:
			flight_wings = arsenal.build_flight_wings(back_piv)
			wing_l_node = flight_wings.get_node_or_null("WingL") as Node3D
			wing_r_node = flight_wings.get_node_or_null("WingR") as Node3D
			flight_wing_mats.clear()
			for wn in flight_wings.find_children("*","MeshInstance3D",true,false):
				var wmi := wn as MeshInstance3D
				if wmi and wmi.material_override is StandardMaterial3D:
					var wdup := (wmi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
					if wdup.emission_enabled:
						wdup.emission_energy_multiplier = minf(wdup.emission_energy_multiplier,1.15)
					wmi.material_override = wdup
					flight_wing_mats.append(wdup)
			flight_wings.visible = false
			hero_crest_rig = _build_sovereign_halo_rig(back_piv,false)
			hero_crest_rig.visible = false
			hero_dark_mantle = _build_hero_dark_mantle(back_piv)
		else:
			boss_p2_crown = _build_sovereign_halo_rig(back_piv,true)
			boss_p2_crown.scale = Vector3.ONE * 0.01
			boss_p2_crown.visible = false
	if is_enemy:
		# Attach Kitsune 9-Tails rig to enemy hips (shown dynamically when boss_id == "fox"!)
		var hi_i:int = bones.get("hips",-1)
		if hi_i >= 0:
			hip_attach = BoneAttachment3D.new()
			hip_attach.bone_name = skeleton.get_bone_name(hi_i)
			skeleton.add_child(hip_attach)
			var tail_piv := Node3D.new()
			tail_piv.position = Vector3(0.0,-0.06,0.14 if dst_faces_neg_z else -0.14)
			if not dst_faces_neg_z: tail_piv.rotation.y = PI
			hip_attach.add_child(tail_piv)
			var k_gear := arsenal.build_kitsune_regalia(tail_piv,tail_piv,tail_piv)
			if k_gear.size() >= 2:
				fox_tails = k_gear[1]
				for gi in k_gear.size():
					if gi != 1: k_gear[gi].visible = false
				fox_tails.visible = false
	arsenal.free()

func _build_sovereign_halo_rig(parent:Node3D,enemy_flag:bool) -> Node3D:
	var rig := Node3D.new()
	rig.name = "BossPhase2Crown" if enemy_flag else "HeroBackCrest"
	rig.position = Vector3(0.0,0.22 if enemy_flag else 0.14,0.16 if enemy_flag else 0.12)
	parent.add_child(rig)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("ff4460") if enemy_flag else Color("66e8ff")
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 2.8 if enemy_flag else 1.35
	mat.metallic = 0.45
	mat.roughness = 0.18
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if enemy_flag: boss_p2_mat = mat
	else: hero_crest_mat = mat
	var tor := TorusMesh.new()
	tor.inner_radius = 0.44 if enemy_flag else 0.25
	tor.outer_radius = 0.49 if enemy_flag else 0.285
	tor.rings = 24
	tor.ring_segments = 8
	var ring_mi := MeshInstance3D.new()
	ring_mi.name = "HaloRing"
	ring_mi.mesh = tor
	ring_mi.rotation_degrees.x = 90.0
	ring_mi.material_override = mat
	ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig.add_child(ring_mi)
	var spike_count := 6 if enemy_flag else 4
	var sp_mesh := PrismMesh.new()
	sp_mesh.size = Vector3(0.075 if enemy_flag else 0.048,0.42 if enemy_flag else 0.22,0.032)
	for k in spike_count:
		var a := float(k) * TAU / float(spike_count)
		var r_off := 0.56 if enemy_flag else 0.32
		var smi := MeshInstance3D.new()
		smi.mesh = sp_mesh
		smi.material_override = mat
		smi.position = Vector3(cos(a) * r_off,sin(a) * r_off,0.0)
		smi.rotation.z = a - PI * 0.5
		smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig.add_child(smi)
	return rig

func _build_draped_cape_panel(top_w:float,bot_w:float,length:float,curve_z:float) -> ArrayMesh:
	# Wave-14 Polish: Sculpted 3D S-curved swallowtail cloak panel with concave center pleat (replaces flat BoxMesh!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 5
	var rows:Array = []
	for i in range(segs + 1):
		var u := float(i) / float(segs)
		var hw := lerpf(top_w,bot_w,pow(u,0.85)) * 0.5
		var y_e := -length * u
		var y_c := y_e - (0.060 if i == segs else 0.018 * sin(u * PI))
		var z_base := 0.024 + curve_z * (0.35 * sin(u * PI) + 0.65 * u * u)
		var z_mid := z_base + 0.016 * sin(u * PI) + 0.008 * u
		rows.append([
			Vector3(-hw,y_e,z_base),
			Vector3(0.0,y_c,z_mid),
			Vector3(hw,y_e,z_base)
		])
	for i in segs:
		var r0:Array = rows[i]
		var r1:Array = rows[i + 1]
		for k in 2:
			st.add_vertex(r0[k]); st.add_vertex(r1[k]); st.add_vertex(r1[k + 1])
			st.add_vertex(r0[k]); st.add_vertex(r1[k + 1]); st.add_vertex(r0[k + 1])
	st.generate_normals()
	return st.commit()

func _build_draped_hem_trim(top_w:float,bot_w:float,length:float,curve_z:float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u0 := 0.90
	var u1 := 1.00
	var pts:Array = []
	for u_raw in [u0,u1]:
		var u:float = float(u_raw)
		var hw:float = lerpf(top_w,bot_w,pow(u,0.85)) * 0.505
		var y_e:float = -length * u
		var y_c:float = y_e - (0.062 if u >= 0.99 else 0.024)
		var z_b:float = 0.027 + curve_z * (0.35 * sin(u * PI) + 0.65 * u * u)
		var z_m:float = z_b + 0.018 * sin(u * PI) + 0.009 * u
		pts.append([Vector3(-hw,y_e,z_b),Vector3(0.0,y_c,z_m),Vector3(hw,y_e,z_b)])
	for k in 2:
		st.add_vertex(pts[0][k]); st.add_vertex(pts[1][k]); st.add_vertex(pts[1][k + 1])
		st.add_vertex(pts[0][k]); st.add_vertex(pts[1][k + 1]); st.add_vertex(pts[0][k + 1])
	st.generate_normals()
	return st.commit()

func _build_hero_dark_mantle(parent:Node3D) -> Node3D:
	# Wave-14A: Rear-draped dark-fantasy mantle yoke + tucked pauldrons + thin split cape (zero throat clipping!)
	var rig := Node3D.new()
	rig.name = "HeroDarkMantle"
	rig.position = Vector3(0.0,0.02,-0.02)
	parent.add_child(rig)
	hero_mantle_cloth_mat = StandardMaterial3D.new()
	hero_mantle_cloth_mat.albedo_color = Color("111422")
	hero_mantle_cloth_mat.roughness = 0.78
	hero_mantle_cloth_mat.metallic = 0.05
	hero_mantle_cloth_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	hero_mantle_trim_mat = StandardMaterial3D.new()
	hero_mantle_trim_mat.albedo_color = Color("c8a052")
	hero_mantle_trim_mat.roughness = 0.30
	hero_mantle_trim_mat.metallic = 0.82
	hero_mantle_trim_mat.emission_enabled = true
	hero_mantle_trim_mat.emission = Color("3ad8ff")
	hero_mantle_trim_mat.emission_energy_multiplier = 0.28

	# Rear-draped open mantle yoke sitting cleanly behind the upper back/shoulders
	var col_m := CylinderMesh.new()
	col_m.top_radius = 0.102; col_m.bottom_radius = 0.130; col_m.height = 0.046; col_m.radial_segments = 14
	var collar := MeshInstance3D.new()
	collar.name = "MantleYoke"
	collar.mesh = col_m
	collar.position = Vector3(0.0,0.034,-0.012)
	collar.scale = Vector3(1.18,0.56,0.42)
	collar.rotation_degrees.x = 14.0
	collar.material_override = hero_mantle_cloth_mat
	collar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig.add_child(collar)

	var clasp_m := PrismMesh.new()
	clasp_m.size = Vector3(0.056,0.042,0.018)
	var clasp := MeshInstance3D.new()
	clasp.mesh = clasp_m
	clasp.position = Vector3(0.0,0.026,0.020)
	clasp.material_override = hero_mantle_trim_mat
	clasp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig.add_child(clasp)

	# Sleek tucked dark-fantasy armored shoulder guards (hugging real shoulders, zero collarbone clipping)
	var p_mesh := SphereMesh.new()
	p_mesh.radius = 0.062; p_mesh.height = 0.048; p_mesh.radial_segments = 12; p_mesh.rings = 6
	var p_rim := TorusMesh.new()
	p_rim.inner_radius = 0.050; p_rim.outer_radius = 0.062; p_rim.rings = 14; p_rim.ring_segments = 5
	for side_i in 2:
		var sx := -1.0 if side_i == 0 else 1.0
		var piv_p := Node3D.new()
		piv_p.position = Vector3(sx * 0.164,0.018,-0.042)
		piv_p.rotation_degrees = Vector3(6.0,0.0,-sx * 32.0)
		var pm := MeshInstance3D.new()
		pm.mesh = p_mesh
		pm.scale = Vector3(1.18,0.72,1.02)
		pm.material_override = hero_mantle_cloth_mat
		pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piv_p.add_child(pm)
		var rm := MeshInstance3D.new()
		rm.mesh = p_rim
		rm.position.y = -0.014
		rm.material_override = hero_mantle_trim_mat
		rm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piv_p.add_child(rm)
		rig.add_child(piv_p)

	# 3-panel sculpted curved split-hem flowing swordsman cloak (zero flat plank look!)
	hero_mantle_panels.clear()
	var specs := [
		[-0.105, 0.145, 0.225, 0.78, -0.20, 0.075],
		[0.0,    0.190, 0.305, 0.94,  0.0,  0.095],
		[0.105,  0.145, 0.225, 0.78,  0.20, 0.075]
	]
	for sp in specs:
		var p_node := Node3D.new()
		p_node.position = Vector3(float(sp[0]),0.036,0.016)
		p_node.rotation.y = float(sp[4]) * 0.45
		p_node.rotation.z = float(sp[4]) * 0.35
		var cmi := MeshInstance3D.new()
		cmi.mesh = _build_draped_cape_panel(float(sp[1]),float(sp[2]),float(sp[3]),float(sp[5]))
		cmi.material_override = hero_mantle_cloth_mat
		cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p_node.add_child(cmi)
		# Crisp metallic swallowtail bottom hem trim matching curved drape
		var tmi := MeshInstance3D.new()
		tmi.mesh = _build_draped_hem_trim(float(sp[1]),float(sp[2]),float(sp[3]),float(sp[5]))
		tmi.material_override = hero_mantle_trim_mat
		tmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p_node.add_child(tmi)
		rig.add_child(p_node)
		hero_mantle_panels.append(p_node)
	return rig

func apply_boss_theme(boss_id:String):
	if not is_enemy or applied_boss_id == boss_id: return
	applied_boss_id = boss_id
	var armor_tint := Vector3(1.0,1.0,1.0)
	var glow_col := Color("ff2e4c")
	var boss_w := 2 # Default Greatsword for Armored Bosses
	var boss_dual := false
	match boss_id:
		"knight":
			armor_tint = Vector3(1.0,1.0,1.0)
			glow_col = Color("ff5626")
			boss_w = 2 # Fallen Eclipse Paladin Greatsword!
		"shogun":
			armor_tint = Vector3(1.08,0.92,0.92)
			glow_col = Color("ff3248")
			boss_w = 0 # Crimson Samurai Odachi/Katana!
		"construct":
			armor_tint = Vector3(1.0,1.0,1.0)
			glow_col = Color("24f5df")
			boss_w = 3 # Celestial Astral Spear!
		"behemoth":
			armor_tint = Vector3(1.0,1.0,1.0)
			glow_col = Color("2ef2ff")
			boss_w = 2 # Rift Planet Greatsword!
		"archon":
			armor_tint = Vector3(1.0,1.0,1.0)
			glow_col = Color("ffd859")
			boss_w = 3 # Seraphic Judgment Spear!
		"kirin":
			armor_tint = Vector3(1.0,1.0,1.0)
			glow_col = Color("4ee4ff")
			boss_w = 4 # Antler Storm Reaper Scythe!
		"titan":
			armor_tint = Vector3(1.08,1.02,0.92)
			glow_col = Color("ffaa24")
			boss_w = 2 # Colossal Solar Greatsword!
		"duelist":
			armor_tint = Vector3(1.0,1.0,1.0)
			glow_col = Color("c846ff")
			boss_w = 1
			boss_dual = true
		"fox":
			armor_tint = Vector3(1.0,1.0,1.0)
			glow_col = Color("ff4ca8")
			boss_w = 1
			boss_dual = true
		_:
			armor_tint = Vector3(0.98,0.96,1.06)
			glow_col = Color("ff2e4c")
			boss_w = 2
	boss_theme_col = glow_col
	set_weapon(boss_w,boss_dual)
	if fox_tails:
		fox_tails.visible = (boss_id == "fox" and source_path.to_lower().ends_with(".vrm"))
	if boss_p2_mat:
		boss_p2_mat.albedo_color = glow_col
		boss_p2_mat.emission = glow_col
	for bm in boss_glow_mats:
		bm.albedo_color = glow_col
		bm.emission = glow_col
	for km in katana_mats:
		km.emission = glow_col
	if not source_path.to_lower().ends_with(".vrm"):
		for cm in cel_mats:
			cm.set_shader_parameter("tint_override",armor_tint)

func _build_clean_katana(parent:Node3D,enemy_flag:bool,len_scale:=1.0) -> Node3D:
	# Phase 6 Step 2: Sculpted 3D Anime Crystal-Steel Blade (Ref #4 Katana & Ref #5 Jingliu Ice-Crystal Blade!)
	var root := Node3D.new()
	parent.add_child(root)
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("e4effc") if not enemy_flag else Color("d8b2be")
	steel.metallic = 0.94
	steel.roughness = 0.11
	var spine_mat := StandardMaterial3D.new()
	spine_mat.albedo_color = Color("19223a") if not enemy_flag else Color("2a1420")
	spine_mat.metallic = 0.78
	spine_mat.roughness = 0.24
	var rune_mat := StandardMaterial3D.new()
	rune_mat.albedo_color = Color("9af6ff") if not enemy_flag else Color("ff6e54")
	rune_mat.metallic = 0.35
	rune_mat.roughness = 0.16
	rune_mat.emission_enabled = true
	rune_mat.emission = Color("46e8ff") if not enemy_flag else Color("ff4c32")
	rune_mat.emission_energy_multiplier = 0.72
	katana_mats.append(rune_mat)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("141726")
	dark.roughness = 0.62
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("e8b968")
	gold.metallic = 0.86
	gold.roughness = 0.22

	# 1. Wrapped diamond-braid grip + ornate pommel jewel
	var grip := MeshInstance3D.new()
	var gm := CylinderMesh.new()
	gm.top_radius = 0.017
	gm.bottom_radius = 0.015
	gm.height = 0.28
	gm.radial_segments = 10
	grip.mesh = gm
	grip.material_override = dark
	grip.position.y = -0.08
	root.add_child(grip)
	var pommel := MeshInstance3D.new()
	var pm := SphereMesh.new()
	pm.radius = 0.025
	pm.height = 0.056
	pm.radial_segments = 10
	pm.rings = 6
	pommel.mesh = pm
	pommel.material_override = gold
	pommel.position.y = -0.23
	root.add_child(pommel)

	# 2. Sculpted winged crescent handguard (Tsuba) + glowing crystal core
	var tsuba := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.056
	tm.bottom_radius = 0.048
	tm.height = 0.016
	tm.radial_segments = 12
	tsuba.mesh = tm
	tsuba.material_override = gold
	tsuba.position.y = 0.064
	tsuba.scale = Vector3(0.62,1.0,1.45)
	root.add_child(tsuba)
	var guard_wing := MeshInstance3D.new()
	var gw_m := PrismMesh.new()
	gw_m.size = Vector3(0.026,0.085,0.22)
	guard_wing.mesh = gw_m
	guard_wing.material_override = gold
	guard_wing.position = Vector3(0.0,0.088,0.0)
	guard_wing.rotation.x = PI
	root.add_child(guard_wing)
	var core_gem := MeshInstance3D.new()
	var cg_m := PrismMesh.new()
	cg_m.size = Vector3(0.032,0.068,0.052)
	core_gem.mesh = cg_m
	core_gem.material_override = rune_mat
	core_gem.position = Vector3(0.0,0.082,0.0)
	root.add_child(core_gem)

	# 3. Sculpted tapered diamond-cross-section curved anime blade (steel bevels + dark spine + recessed glowing fuller!)
	var blen := 1.28 * len_scale
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 6
	var prof := []
	for i in range(segs + 1):
		var u := float(i) / float(segs)
		var y := 0.08 + blen * u
		var curve_z := -0.045 * u * u
		var half_w := lerpf(0.032,0.002,pow(u,1.65)) * (1.16 if i == 1 else 1.0)
		var half_t := lerpf(0.0095,0.001,pow(u,1.5))
		prof.append([
			Vector3(0.0,y,curve_z + half_w),      # Back spine
			Vector3(half_t,y,curve_z + 0.004),    # Right ridge
			Vector3(0.0,y,curve_z - half_w * 1.25), # Razor front cutting edge
			Vector3(-half_t,y,curve_z + 0.004)    # Left ridge
		])
	for i in segs:
		var a:Array = prof[i]
		var b:Array = prof[i + 1]
		for k in 4:
			var kn := (k + 1) % 4
			st.add_vertex(a[k]); st.add_vertex(b[k]); st.add_vertex(b[kn])
			st.add_vertex(a[k]); st.add_vertex(b[kn]); st.add_vertex(a[kn])
	st.generate_normals()
	var blade := MeshInstance3D.new()
	blade.mesh = st.commit()
	blade.material_override = steel
	root.add_child(blade)

	# Recessed dark titanium back-spine collar + razor-thin glowing elemental rune fuller!
	var spine := MeshInstance3D.new()
	var sp_m := BoxMesh.new()
	sp_m.size = Vector3(0.011,blen * 0.78,0.018)
	spine.mesh = sp_m
	spine.material_override = spine_mat
	spine.position = Vector3(0.0,0.09 + blen * 0.40,0.014)
	root.add_child(spine)
	var fuller := MeshInstance3D.new()
	var fm := PrismMesh.new()
	fm.size = Vector3(0.007,blen * 0.86,0.015)
	fuller.mesh = fm
	fuller.material_override = rune_mat
	fuller.position = Vector3(0.0,0.10 + blen * 0.44,-0.006)
	root.add_child(fuller)
	# Twin crystalline ricasso fins flanking the base of the blade (Ref #5 Jingliu crystal hilt wings!)
	for s_fin in [-1.0,1.0]:
		var fin := MeshInstance3D.new()
		var fin_m := PrismMesh.new()
		fin_m.size = Vector3(0.008,0.22 * len_scale,0.056)
		fin.mesh = fin_m
		fin.material_override = rune_mat
		fin.position = Vector3(0.0,0.19 * len_scale,s_fin * 0.036)
		fin.rotation = Vector3(s_fin * 0.24,0.0,0.0)
		root.add_child(fin)
	return root

func reload_animations():
	anim_clips.clear()
	loaded_anim_count = 0
	if not skeleton or assets == null: return
	for p in assets.anim_paths():
		_ingest_animation_file(p)

func _classify_anim_state(anim_name:String,file_stem:String) -> Array:
	var an := anim_name.to_lower().replace("-","_").replace(" ","_")
	var fs := file_stem.to_lower().replace("-","_").replace(" ","_")
	var states := [
		"finisher","clash","dodge_fwd","dodge_back","dodge_left","dodge_right",
		"run_fwd","run_back","strafe_l","strafe_r","jog_combat",
		"skill_wave","skill_blink","skill_spin","skill_slam","skill_summon","skill_flurry","skill_beam","skill_dragon",
		"boss_idle","boss_march","boss_wind_heavy","boss_slash_sweep","boss_lance_rush","boss_stagger","boss_phase2_roar","boss_defeat",
		"air_1","air_2","plunge","attack_3","attack_2","attack_1","ultimate","heavy","parry","guard","hurt","skill","dash","jump","victory","run","idle"
	]
	# Phase 6B-1 & 7A: Preserve bespoke weapon-prefixed clips (w0_victory, w2_run_fwd, ..., w6_victory)!
	if an.length() >= 4 and an[0] == "w" and an[2] == "_" and an[1] in ["0","1","2","3","4","5","6"]:
		var w_pref := an.substr(0,3)
		var sub_an := an.substr(3)
		for st in states:
			if sub_an == st:
				return [w_pref + st,155]
	# Wave-7A/7D/8C high-priority custom packs (eclipse_locomotion, eclipse_skill_arts, eclipse_boss_arts)
	if an in ["run_fwd","run_back","strafe_l","strafe_r","jog_combat","skill_wave","skill_blink","skill_spin","skill_slam","skill_summon","skill_flurry","skill_beam","skill_dragon","boss_idle","boss_march","boss_wind_heavy","boss_slash_sweep","boss_lance_rush","boss_stagger","boss_phase2_roar","boss_defeat"]:
		return [an,152]
	# First pass: exact or specific animation-name match (higher priority!)
	for st in states:
		var kws:Array = ANIM_STATE_KEYWORDS[st]
		for ki in kws.size():
			var kw := String(kws[ki])
			if an == kw or kw in an:
				return [st,100 - ki * 5]
	# Second pass: fallback to file stem
	for st in states:
		var kws:Array = ANIM_STATE_KEYWORDS[st]
		for ki in kws.size():
			var kw := String(kws[ki])
			if kw in fs:
				return [st,40 - ki * 3]
	return ["",0]

func _ingest_animation_file(path:String):
	var cache_key := path + "|" + str(FileAccess.get_modified_time(path))
	if not _anim_file_cache.has(cache_key):
		var scene := AnimeAssets.load_gltf_scene(path)
		if not scene: return
		var src_skels := scene.find_children("*","Skeleton3D",true,false)
		var src_skel:Skeleton3D = src_skels[0] as Skeleton3D if not src_skels.is_empty() else null
		var src_map := {}
		if src_skel:
			for si in src_skel.get_bone_count():
				var c := _match_canonical_bone(String(src_skel.get_bone_name(si)))
				if c != "" and not src_map.has(c): src_map[c] = si
		var src_faces_neg_z := _detect_faces_neg_z(src_skel,src_map) if src_skel else true
		var parsed_clips:Array = []
		var players := scene.find_children("*","AnimationPlayer",true,false)
		for p_node in players:
			var ap := p_node as AnimationPlayer
			if not ap: continue
			for aname in ap.get_animation_list():
				var anim := ap.get_animation(aname)
				if not anim or anim.length <= 0.01: continue
				var raw_tracks := {}
				for ti in anim.get_track_count():
					if anim.track_get_type(ti) != Animation.TYPE_ROTATION_3D:
						continue
					var tpath := anim.track_get_path(ti)
					var bname := String(tpath.get_subname(0)) if tpath.get_subname_count() > 0 else ""
					if bname == "": continue
					var canon := _match_canonical_bone(bname)
					if canon == "": continue
					var src_g_rest := Quaternion.IDENTITY
					var src_p_rest := Quaternion.IDENTITY
					if src_skel:
						var sidx := src_skel.find_bone(bname)
						if sidx >= 0:
							src_g_rest = src_skel.get_bone_global_rest(sidx).basis.get_rotation_quaternion().normalized()
							var sp_idx := src_skel.get_bone_parent(sidx)
							if sp_idx >= 0:
								src_p_rest = src_skel.get_bone_global_rest(sp_idx).basis.get_rotation_quaternion().normalized()
					var times:PackedFloat32Array = PackedFloat32Array()
					var deltas:Array[Quaternion] = []
					var kc := anim.track_get_key_count(ti)
					for ki in kc:
						var kt := anim.track_get_key_time(ti,ki)
						var q_raw:Quaternion = anim.rotation_track_interpolate(ti,kt).normalized()
						var global_delta := (src_p_rest * q_raw * src_g_rest.inverse()).normalized()
						times.append(kt)
						deltas.append(global_delta)
					if not times.is_empty():
						raw_tracks[canon] = {"times":times,"deltas":deltas}
				if not raw_tracks.is_empty():
					parsed_clips.append({"aname":String(aname),"length":anim.length,"tracks":raw_tracks})
		scene.free()
		_anim_file_cache[cache_key] = {"faces_neg_z":src_faces_neg_z,"clips":parsed_clips}
	var cached:Dictionary = _anim_file_cache[cache_key]
	var need_y_flip := (bool(cached.faces_neg_z) != dst_faces_neg_z)
	var q_flip_y := Quaternion(Vector3.UP,PI)
	var fstem := path.get_file().get_basename()
	var is_combo_pack := ("combo" in fstem.to_lower() or "eclipse_sword" in fstem.to_lower())
	for c_item in cached.clips:
		var cls := _classify_anim_state(String(c_item.aname),fstem)
		var state_key := String(cls[0])
		var prio := int(cls[1]) + (30 if is_combo_pack else 0)
		if state_key == "": continue
		if anim_clips.has(state_key) and int(anim_clips[state_key].get("priority",0)) > prio:
			continue
		var tracks := {}
		var raw_tracks:Dictionary = c_item.tracks
		for canon in raw_tracks:
			if not bones.has(canon): continue
			var dst_idx:int = bones[canon]
			var dst_rest:Quaternion = rest_rot[dst_idx]
			var dst_p_rest:Quaternion = rest_parent_gq.get(dst_idx,Quaternion.IDENTITY)
			var dst_p_inv := dst_p_rest.inverse()
			var r_tr:Dictionary = raw_tracks[canon]
			var src_deltas:Array = r_tr.deltas
			var rots:Array[Quaternion] = []
			rots.resize(src_deltas.size())
			for ki in src_deltas.size():
				var gd:Quaternion = src_deltas[ki]
				if need_y_flip:
					gd = (q_flip_y * gd * q_flip_y.inverse()).normalized()
				rots[ki] = (dst_p_inv * gd * dst_p_rest * dst_rest).normalized()
			tracks[canon] = {"times":r_tr.times,"rots":rots}
		if not tracks.is_empty():
			var was_new := not anim_clips.has(state_key)
			anim_clips[state_key] = {
				"length":float(c_item.length),
				"loop":state_key in ["idle","run","run_fwd","run_back","strafe_l","strafe_r","jog_combat","w2_run_fwd","guard","clash","jump"] or state_key.ends_with("_idle") or state_key.ends_with("_run_fwd"),
				"priority":prio,
				"tracks":tracks
			}
			if was_new:
				loaded_anim_count += 1

func _sample_clip(clip:Dictionary,t:float) -> Dictionary:
	var out := {}
	var length:float = maxf(0.02,float(clip.length))
	var ct := fposmod(t,length) if bool(clip.loop) else clampf(t,0.0,length)
	var tracks:Dictionary = clip.tracks
	for canon in tracks:
		var tr:Dictionary = tracks[canon]
		var times:PackedFloat32Array = tr.times
		var rots:Array = tr.rots
		var n := times.size()
		if n == 1:
			out[canon] = rots[0]
			continue
		if ct <= times[0]:
			out[canon] = rots[0]
			continue
		if ct >= times[n - 1]:
			out[canon] = rots[n - 1]
			continue
		var lo := 0
		var hi := n - 1
		while hi - lo > 1:
			var mid := (lo + hi) >> 1
			if times[mid] <= ct:
				lo = mid
			else:
				hi = mid
		var span_t := maxf(0.0001,times[hi] - times[lo])
		var w := clampf((ct - times[lo]) / span_t,0.0,1.0)
		out[canon] = (rots[lo] as Quaternion).slerp(rots[hi] as Quaternion,w).normalized()
	return out

func _build_weapon_ribbon(parent:Node3D) -> Node3D:
	# Phase 6 Step 2: Sleek Fresnel Edge-Only Flowing Crystal/Rune Sheath + Hairline Crossguard Ring (zero fat neon tube!)
	if not weapon_aura_mat:
		weapon_aura_mat = ShaderMaterial.new()
		weapon_aura_mat.shader = WEAPON_AURA_SHADER
		weapon_aura_mat.set_shader_parameter("tint",Vector3(0.28,0.92,1.0))
		weapon_aura_mat.set_shader_parameter("secondary_tint",Vector3(0.95,0.98,1.0))
		weapon_aura_mat.set_shader_parameter("intensity",0.68)
		weapon_aura_mat.set_shader_parameter("prismatic",0.0)
	var root_a := Node3D.new()
	root_a.name = "WeaponElementRibbon"
	parent.add_child(root_a)
	var strip_m := CylinderMesh.new()
	strip_m.top_radius = 0.005
	strip_m.bottom_radius = 0.032
	strip_m.height = 1.24
	strip_m.radial_segments = 10
	strip_m.rings = 4
	var sheath := MeshInstance3D.new()
	sheath.name = "Sheath"
	sheath.mesh = strip_m
	sheath.position = Vector3(0.0,0.72,-0.012)
	sheath.scale = Vector3(0.42,1.0,1.48) # Flattened diamond envelope hugging blade edge only!
	sheath.material_override = weapon_aura_mat
	sheath.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root_a.add_child(sheath)
	var ring_m := TorusMesh.new()
	ring_m.inner_radius = 0.088
	ring_m.outer_radius = 0.098
	ring_m.rings = 24
	ring_m.ring_segments = 6
	var rg := MeshInstance3D.new()
	rg.name = "RuneRing"
	rg.mesh = ring_m
	rg.position = Vector3(0.0,0.12,0.0)
	rg.rotation = Vector3(0.32,0.0,0.22)
	rg.material_override = weapon_aura_mat
	rg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root_a.add_child(rg)
	return root_a

func set_weapon_aura(aura_id:int):
	weapon_aura_id = clampi(aura_id,0,4)
	_refresh_weapon_aura_style()

func _refresh_weapon_aura_style():
	if is_enemy or not weapon_aura_mat: return
	var col := Color("42eaff")
	var sec := Color("e8fbff")
	var inten := 0.56
	if weapon_aura_id == 1:
		col = Color("ff5218"); sec = Color("ffe082"); inten = 0.86 # Hỏa Ngục Nhật Thực
	elif weapon_aura_id == 2:
		col = Color("46e8ff"); sec = Color("e8ffff"); inten = 0.84 # Băng Nguyệt Tinh Vân
	elif weapon_aura_id == 3:
		col = Color("ffd842"); sec = Color("fff8cc"); inten = 0.86 # Lôi Đình Cửu Thiên
	elif weapon_aura_id == 4:
		col = Color("76e8ff"); sec = Color("ff8ce2"); inten = 0.88 # Chí Tôn Nhật Thực (Prismatic Crystal)
	else:
		match current_weapon:
			1: col = Color("52f4ff"); inten = 0.52
			2: col = Color("ff7838"); sec = Color("ffe094"); inten = 0.66
			3: col = Color("a67cff"); sec = Color("d8e8ff"); inten = 0.68
			4: col = Color("7cf7ff"); inten = 0.66
			5: col = Color("ff5c14"); sec = Color("ffd65c"); inten = 0.84 # Ref #6 Wukong Fiery Staff
			6: col = Color("ffd866"); inten = 0.64
			_: col = Color("42eaff"); inten = 0.52
	weapon_aura_mat.set_shader_parameter("tint",Vector3(col.r,col.g,col.b))
	weapon_aura_mat.set_shader_parameter("secondary_tint",Vector3(sec.r,sec.g,sec.b))
	weapon_aura_mat.set_shader_parameter("intensity",inten)
	weapon_aura_mat.set_shader_parameter("prismatic",1.0 if weapon_aura_id == 4 else 0.0)
	for km in katana_mats:
		km.emission = col
		km.emission_energy_multiplier = 1.35 if weapon_aura_id > 0 else 0.78
	if weapon_aura_r:
		var len_s := 1.0
		match current_weapon:
			1: len_s = 0.78
			2: len_s = 1.38
			3: len_s = 1.56
			4: len_s = 1.24
			5: len_s = 1.32
			6: len_s = 0.68
		weapon_aura_r.scale = Vector3(1.06 if weapon_aura_id > 0 else 0.94,len_s,1.06 if weapon_aura_id > 0 else 0.94)
		weapon_aura_r.visible = (current_weapon <= 1)
	if weapon_aura_l:
		weapon_aura_l.scale = Vector3(1.0,0.78,1.0)
		weapon_aura_l.visible = weapon_dual

func set_weapon(weapon_id:int,dual:bool):
	if current_weapon == weapon_id and weapon_dual == dual: return
	current_weapon = weapon_id
	weapon_dual = dual
	fingers_posed = false
	if single_blade: single_blade.visible = (not dual and weapon_id == 0)
	if twin_blade_r: twin_blade_r.visible = dual
	if twin_blade_l: twin_blade_l.visible = dual
	for i in extra_weapons.size():
		extra_weapons[i].visible = (not dual and weapon_id == i + 2)
	_refresh_weapon_aura_style()

func get_blade_segment() -> Array[Vector3]:
	if weapon_root_r and blade_tip_r and weapon_root_r.is_inside_tree():
		return [weapon_root_r.global_position,blade_tip_r.global_position]
	return []

func sync_render_settings(outline_enabled:bool,aura_val:float,aura_col:Color,flash_val:float):
	if assets == null: return
	var preset_changed:bool = (last_style_preset != assets.shader_preset)
	var out_changed:bool = (not is_equal_approx(last_outline_w,assets.outline_width)) or (last_outline_on != outline_enabled)
	var aura_changed:bool = absf(last_aura_val - aura_val) > 0.004 or last_aura_col != aura_col
	var flash_changed:bool = absf(last_flash_val - flash_val) > 0.004
	if not preset_changed and not out_changed and not aura_changed and not flash_changed:
		return
	for cm in cel_mats:
		if preset_changed:
			cm.set_shader_parameter("style_preset",assets.shader_preset)
		if aura_changed:
			cm.set_shader_parameter("aura_glow",aura_val)
			cm.set_shader_parameter("aura_color",Vector3(aura_col.r,aura_col.g,aura_col.b))
		if flash_changed:
			cm.set_shader_parameter("flash_amount",flash_val)
	if flash_changed:
		for om_v in overlay_mats:
			om_v.set_shader_parameter("flash_amount",flash_val)
	if out_changed:
		var w:float = assets.outline_width if outline_enabled else 0.0
		for om in outline_mats:
			om.set_shader_parameter("outline_width",w)
		last_outline_w = assets.outline_width
		last_outline_on = outline_enabled
	last_style_preset = assets.shader_preset
	last_aura_val = aura_val
	last_aura_col = aura_col
	last_flash_val = flash_val

func apply_hit_recoil(impulse_local:Vector3,strength:float):
	hit_recoil_vec = impulse_local.normalized() if impulse_local.length_squared() > 0.001 else Vector3.BACK
	hit_recoil_mag = maxf(hit_recoil_mag,clampf(strength,0.0,1.25))

func trigger_parry_smirk(dur:=0.75):
	parry_smirk_t = maxf(parry_smirk_t,clampf(dur,0.2,2.0))

func trigger_surprise(dur:=0.55):
	surprise_t = maxf(surprise_t,clampf(dur,0.2,1.6))

func trigger_hit_recoil(strength:=1.0):
	weapon_recoil_t = 0.11
	weapon_recoil_mag = maxf(weapon_recoil_mag,clampf(strength,0.2,1.4))

func trigger_cloth_impulse(world_dir:Vector3,strength:=1.0):
	var d_v := world_dir
	if d_v.length_squared() < 0.0001:
		d_v = Vector3.BACK
	cloth_impulse_vec = d_v.normalized() * clampf(strength,0.2,2.6)
	cloth_impulse_t = 0.42

func trigger_lobby_flourish(hero_idx:=0):
	const STATES := ["attack_1","attack_2","skill_wave","parry","victory","skill_spin","skill_summon","heavy"]
	lobby_flourish_state = STATES[posmod(hero_idx,STATES.size())]
	lobby_flourish_max = 1.05
	lobby_flourish_t = lobby_flourish_max
	parry_smirk_t = maxf(parry_smirk_t,0.95)
	trigger_cloth_impulse(Vector3(0.45,0.22,0.86),1.15)

static func _skill_anim_for_tech(tid:int) -> String:
	match tid:
		1,6,26,28: return "skill_wave"
		2,7,8,18: return "skill_blink"
		5,15,21: return "skill_spin"
		10,13,25,32: return "skill_slam"
		3,9,14,20,23: return "skill_summon"
		24,29,31: return "skill_flurry"
		4,11,19,22,30: return "skill_beam"
		12,16,17,27: return "skill_dragon"
	return "skill"

func _pick_combat_state(actor,d) -> String:
	if override_state != "":
		return override_state
	if not is_enemy and d.ticks <= 2 and d.outcome == "" and lobby_flourish_t > 0.0:
		return lobby_flourish_state if anim_clips.has(lobby_flourish_state) else "victory"
	if d.outcome == "won":
		return "victory" if not is_enemy else "hurt"
	if d.outcome == "lost":
		return "hurt" if not is_enemy else "victory"
	if not is_enemy:
		match d.action:
			"dash":
				# Wave-2 Direction H: 4-Way Directional Combat Evade animation!
				var loc_v:Vector3 = actor.basis.inverse() * smooth_world_vel
				if loc_v.length_squared() > 0.35:
					if absf(loc_v.x) > absf(loc_v.z) * 1.15:
						return "dodge_right" if loc_v.x > 0.0 else "dodge_left"
					return "dodge_back" if loc_v.z > 0.0 else "dodge_fwd"
				return "dodge_fwd" if anim_clips.has("dodge_fwd") else "dash"
			"parry": return "parry"
			"guard": return "guard"
			"hurt": return "hurt"
			"totality": return "ultimate"
			"plunge": return "plunge"
			"air1": return "air_1"
			"air2": return "air_2"
			"heavy","echo": return "heavy"
			"light","light1": return "attack_1"
			"light2": return "attack_2"
			"light3": return "attack_3"
			_:
				if d.action != "idle":
					var sk_st := _skill_anim_for_tech(int(d.tech.active_id))
					return sk_st if anim_clips.has(sk_st) else "skill"
				if d.hero.y > 0.14: return "jump"
				if actor.get("running") == true:
					# Wave-7A: True 8-Way Directional Combat Locomotion (zero sideways Sprint_Loop skating!)
					var lv:Vector3 = actor.basis.inverse() * smooth_world_vel
					lv.y = 0.0
					var spd := lv.length()
					if spd > 0.45:
						if lv.z > 0.55 and lv.z > absf(lv.x) * 0.90:
							return "run_back" if anim_clips.has("run_back") else "run"
						if absf(lv.x) > 0.55 and absf(lv.x) > absf(lv.z) * 1.05:
							var st_lr := "strafe_r" if lv.x > 0.0 else "strafe_l"
							return st_lr if anim_clips.has(st_lr) else "run"
						if spd < 4.4 and anim_clips.has("jog_combat"):
							return "jog_combat"
					return "run_fwd" if anim_clips.has("run_fwd") else "run"
				return "idle"
	else:
		if d.outcome == "won":
			return "boss_defeat" if anim_clips.has("boss_defeat") else "hurt"
		if d.state == "shift":
			return "boss_phase2_roar" if anim_clips.has("boss_phase2_roar") else "heavy"
		if d.state in ["stun","stagger","break"]:
			return "boss_stagger" if anim_clips.has("boss_stagger") else "hurt"
		if d.state == "wind":
			if d.move == "lance":
				return "boss_lance_rush" if anim_clips.has("boss_lance_rush") else "heavy"
			if d.move in ["fall","ring"]:
				return "boss_wind_heavy" if anim_clips.has("boss_wind_heavy") else "heavy"
			return "boss_slash_sweep" if anim_clips.has("boss_slash_sweep") else "attack_1"
		if d.state == "approach":
			return "boss_march" if anim_clips.has("boss_march") else ("run_fwd" if anim_clips.has("run_fwd") else "run")
		return "boss_idle" if anim_clips.has("boss_idle") else "idle"

func spawn_afterimage(world_parent:Node,tint:Color,lifetime:=0.38) -> Node3D:
	# Wave-2 Direction H: Bake actual current Skeleton3D posed VRM meshes into a luminous ghost afterimage!
	if not skeleton or body_meshes.is_empty() or not is_inside_tree() or world_parent == null:
		return null
	var ghost := Node3D.new()
	ghost.name = "VRMAfterimage"
	var g_mat := ShaderMaterial.new()
	g_mat.shader = AFTERIMAGE_SHADER
	g_mat.set_shader_parameter("tint_color",Vector3(tint.r,tint.g,tint.b))
	g_mat.set_shader_parameter("fade",0.86)
	var built := 0
	for mi in body_meshes:
		if not is_instance_valid(mi) or not mi.visible or not mi.mesh: continue
		var baked:Mesh = null
		var sref := mi.get_skin_reference()
		if mi.skin != null and sref != null and sref.get_skeleton().is_valid():
			baked = mi.bake_mesh_from_current_skeleton_pose()
		if baked == null:
			baked = mi.mesh
		if baked == null or baked.get_surface_count() == 0: continue
		var gmi := MeshInstance3D.new()
		gmi.mesh = baked
		gmi.material_override = g_mat
		gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ghost.add_child(gmi)
		gmi.transform = mi.global_transform
		built += 1
		if built >= 4: break
	if built == 0:
		ghost.free()
		return null
	world_parent.add_child(ghost)
	ghost.set_meta("fade_mat",g_mat)
	ghost.set_meta("life",lifetime)
	ghost.set_meta("max_life",lifetime)
	return ghost

func update_avatar(actor,d,live_time:float,outline_enabled:bool):
	if not skeleton: return
	var anim_t := live_time if (d.ticks == 0 and live_time >= 0.0) else float(d.ticks) / 60.0
	var dt := 1.0 / 60.0
	if last_anim_t >= 0.0:
		dt = clampf(anim_t - last_anim_t,0.002,0.05)
	last_anim_t = anim_t

	# Wave-7A: Compute accurate world velocity EVERY frame (even without spring chains!) before state picking!
	if actor.is_inside_tree():
		var cur_wp:Vector3 = actor.global_position
		if not vel_initialized:
			last_world_pos = cur_wp
			last_world_vel = Vector3.ZERO
			smooth_world_vel = Vector3.ZERO
			vel_initialized = true
		else:
			var raw_v := (cur_wp - last_world_pos) / maxf(0.004,dt)
			if raw_v.length() > 28.0:
				raw_v = Vector3.ZERO
			last_world_pos = cur_wp
			last_world_vel = raw_v
			smooth_world_vel = smooth_world_vel.lerp(raw_v,clampf(dt * 16.0,0.0,1.0))

	# Track state transitions for smooth crossfade
	var want_state := _pick_combat_state(actor,d)
	var is_loco := want_state in ["run","run_fwd","run_back","strafe_l","strafe_r","jog_combat"]
	var was_loco := active_state in ["run","run_fwd","run_back","strafe_l","strafe_r","jog_combat"]
	if want_state != active_state:
		active_state = want_state
		# Preserve stride phase smoothly when transitioning between directional locomotion clips!
		if not (is_loco and was_loco):
			state_time = 0.0
	else:
		var loco_rate := 1.0
		if is_loco:
			var h_spd := Vector2(smooth_world_vel.x,smooth_world_vel.z).length()
			loco_rate = clampf(h_spd / 6.0,0.72,1.32) if h_spd > 0.3 else 1.0
		state_time += dt * loco_rate

	# Determine target bone rotations: Phase 6B-1/7A weapon-specific Blender clip first, then universal clip, else procedural
	var targets := {}
	var active_wid:int = (1 if (not is_enemy and actor.get("dual") == true) else (d.weapon if not is_enemy else maxi(0,current_weapon)))
	var w_pref := "w" + str(active_wid) + "_"
	var w_state_key := w_pref + active_state
	var used_clip_len := 0.68
	if active_state == "run_fwd" and active_wid in [2,4] and anim_clips.has("w2_run_fwd"):
		targets = _sample_clip(anim_clips["w2_run_fwd"],state_time)
		used_clip_len = float(anim_clips["w2_run_fwd"].length)
	elif anim_clips.has(w_state_key):
		targets = _sample_clip(anim_clips[w_state_key],state_time)
		used_clip_len = float(anim_clips[w_state_key].length)
	elif active_state in ["attack_2","attack_3"] and anim_clips.has(w_pref + "attack_1"):
		targets = _sample_clip(anim_clips[w_pref + "attack_1"],state_time)
		used_clip_len = float(anim_clips[w_pref + "attack_1"].length)
	elif active_state.begins_with("skill") and anim_clips.has(active_state):
		targets = _sample_clip(anim_clips[active_state],state_time)
		used_clip_len = float(anim_clips[active_state].length)
	elif active_state.begins_with("skill") and anim_clips.has(w_pref + "heavy"):
		targets = _sample_clip(anim_clips[w_pref + "heavy"],state_time)
		used_clip_len = float(anim_clips[w_pref + "heavy"].length)
	elif anim_clips.has(active_state):
		targets = _sample_clip(anim_clips[active_state],state_time)
		used_clip_len = float(anim_clips[active_state].length)
	elif active_state in ["dodge_fwd","dodge_back","dodge_left","dodge_right"] and anim_clips.has("dash"):
		targets = _sample_clip(anim_clips["dash"],state_time)
	elif active_state in ["run_fwd","run_back","strafe_l","strafe_r","jog_combat"] and anim_clips.has("run"):
		targets = _sample_clip(anim_clips["run"],state_time)
	elif active_state in ["air_1","air_2"] and anim_clips.has("attack_1"):
		targets = _sample_clip(anim_clips["attack_1"],state_time)
	elif active_state == "plunge" and anim_clips.has("heavy"):
		targets = _sample_clip(anim_clips["heavy"],state_time)
	elif active_state in ["attack_2","attack_3"] and anim_clips.has("attack_1"):
		targets = _sample_clip(anim_clips["attack_1"],state_time)
	elif active_state.begins_with("skill") and anim_clips.has("heavy"):
		targets = _sample_clip(anim_clips["heavy"],state_time)
	else:
		targets = _procedural_humanoid_pose(actor,d,anim_t,"run" if is_loco else active_state,state_time)

	# Smooth critically-damped quaternion slerp on ALL humanoid bones (zero robotic snapping!)
	var fast_act := active_state.begins_with("skill") or active_state in ["attack_1","attack_2","attack_3","heavy","parry","dash","dodge_fwd","dodge_back","dodge_left","dodge_right","air_1","air_2","plunge","hurt","clash","finisher"]
	var blend_speed := 21.0 if fast_act else (14.5 if is_loco else 11.0)
	var alpha := clampf(1.0 - exp(-blend_speed * dt),0.12,0.85)
	for canon in bones:
		var bi:int = bones[canon]
		var tgt:Quaternion = targets.get(canon,rest_rot[bi])
		var prev:Quaternion = cur_rot.get(bi,rest_rot[bi])
		var nxt := prev.slerp(tgt,alpha).normalized()
		cur_rot[bi] = nxt
		skeleton.set_bone_pose_rotation(bi,nxt)

	# Direction-D / Wave-8C-2 Physical Hit-Reaction Recoil Spring across spine/chest/head!
	if hit_recoil_mag > 0.004:
		var r_amp := 0.44 if is_enemy else 0.34
		var r_pitch := -r_amp * hit_recoil_mag * hit_recoil_vec.z
		var r_roll := (r_amp * 0.85) * hit_recoil_mag * hit_recoil_vec.x
		var r_yaw := 0.22 * hit_recoil_mag * hit_recoil_vec.x
		for r_part in [["spine",0.48],["chest",0.68],["head",0.42]]:
			var b_nm := String(r_part[0])
			var w_p := float(r_part[1])
			if bones.has(b_nm):
				var bi:int = bones[b_nm]
				var p_gq:Quaternion = rest_parent_gq.get(bi,Quaternion.IDENTITY)
				var ch_q := Quaternion.from_euler(Vector3(r_pitch * w_p,r_yaw * w_p,r_roll * w_p))
				var loc_q := (p_gq.inverse() * ch_q * p_gq).normalized()
				skeleton.set_bone_pose_rotation(bi,(loc_q * (cur_rot[bi] as Quaternion)).normalized())
		hit_recoil_mag = maxf(0.0,hit_recoil_mag - dt * 4.4)

	# Wave-7A: Subtle Lateral Turn Banking ONLY (eliminates double forward hunching on run_fwd!)
	if not is_enemy and d.outcome == "" and (is_loco or active_state in ["dash","dodge_fwd","dodge_back","dodge_left","dodge_right","jump","air_1","air_2"]):
		var loc_v:Vector3 = actor.basis.inverse() * smooth_world_vel
		var fwd_pitch := clampf(-loc_v.z * 0.014,-0.06,0.14) if not is_loco else 0.0
		var goal_lean := Vector2(
			fwd_pitch,
			clampf(-loc_v.x * 0.016,-0.12,0.12)
		)
		smooth_lean = smooth_lean.lerp(goal_lean,clampf(dt * 10.0,0.0,1.0))
	else:
		smooth_lean = smooth_lean.lerp(Vector2.ZERO,clampf(dt * 10.0,0.0,1.0))
	if smooth_lean.length_squared() > 0.0002:
		for lp in [["spine",0.55],["chest",0.45]]:
			var b_nm := String(lp[0])
			var w_l := float(lp[1])
			if bones.has(b_nm):
				var bi:int = bones[b_nm]
				var p_gq:Quaternion = rest_parent_gq.get(bi,Quaternion.IDENTITY)
				var lq := Quaternion.from_euler(Vector3(smooth_lean.x * w_l,0.0,smooth_lean.y * w_l))
				var loc_lq := (p_gq.inverse() * lq * p_gq).normalized()
				skeleton.set_bone_pose_rotation(bi,(loc_lq * (cur_rot[bi] as Quaternion)).normalized())

	# Natural curl on all 15 weapon-hand finger bones (applied once per weapon change)
	if not fingers_posed:
		_apply_sword_grip_fingers()
		fingers_posed = true

	# Wave-15B: Weapon-hit micro-recoil on right arm & spine
	if weapon_recoil_t > 0.0:
		var wr_u := clampf(weapon_recoil_t / 0.11,0.0,1.0)
		var wr_a := sin(wr_u * PI) * weapon_recoil_mag
		for wp in [["upper_arm_r",Vector3(-0.085 * wr_a,0.03 * wr_a,-0.04 * wr_a)],["hand_r",Vector3(-0.11 * wr_a,0.0,0.0)],["spine",Vector3(0.038 * wr_a,0.0,0.0)]]:
			var w_bn := String(wp[0])
			if bones.has(w_bn):
				var w_bi:int = bones[w_bn]
				var w_pgq:Quaternion = rest_parent_gq.get(w_bi,Quaternion.IDENTITY)
				var w_cq := Quaternion.from_euler(Vector3(wp[1]))
				var w_lq := (w_pgq.inverse() * w_cq * w_pgq).normalized()
				var w_base:Quaternion = skeleton.get_bone_pose_rotation(w_bi)
				skeleton.set_bone_pose_rotation(w_bi,(w_lq * w_base).normalized())
		weapon_recoil_t = maxf(0.0,weapon_recoil_t - dt)
		if weapon_recoil_t <= 0.0:
			weapon_recoil_mag = 0.0

	# Wave-15B: Advance expression, flourish & cloth shockwave timers
	if parry_smirk_t > 0.0: parry_smirk_t = maxf(0.0,parry_smirk_t - dt)
	if surprise_t > 0.0: surprise_t = maxf(0.0,surprise_t - dt)
	if lobby_flourish_t > 0.0: lobby_flourish_t = maxf(0.0,lobby_flourish_t - dt)
	if cloth_impulse_t > 0.0: cloth_impulse_t = maxf(0.0,cloth_impulse_t - dt)

	# Wave-15B: Detect airborne -> grounded transition for weighted landing squash
	var is_air_now:bool = (not is_enemy) and d.hero.y > 0.14
	if was_airborne and not is_air_now and d.outcome == "":
		land_squash_t = 0.16
	was_airborne = is_air_now

	# Wave-7A: Phase-Locked Stride Hip Weight Shift + Wave-15B Landing Squash
	if bones.has("hips"):
		var hi:int = bones["hips"]
		var h_off := Vector3.ZERO
		if is_loco:
			var stride_ph := fposmod(state_time / maxf(0.18,used_clip_len),1.0)
			h_off.y = -0.042 - 0.022 * cos(stride_ph * TAU * 2.0)
		elif active_state.begins_with("skill") or active_state in ["attack_1","attack_2","attack_3","heavy","parry","plunge"]:
			h_off.y = -0.062
		elif active_state in ["dash","dodge_fwd","dodge_back","dodge_left","dodge_right"]:
			h_off.y = -0.095
		elif active_state == "idle":
			h_off.y = 0.009 * sin(anim_t * 2.4)
		if land_squash_t > 0.0:
			var l_u := clampf(1.0 - land_squash_t / 0.16,0.0,1.0)
			h_off.y -= 0.065 * sin(l_u * PI)
			land_squash_t = maxf(0.0,land_squash_t - dt)
		skeleton.set_bone_pose_position(hi,rest_pos[hi] + h_off)

	# Weapon hand visibility, dynamic Hero/Boss blade aura colors, Flight Wings & Kitsune Tails!
	if not is_enemy:
		var is_dual:bool = (actor.get("dual") == true)
		set_weapon(1 if is_dual else d.weapon,is_dual)
		# Phase 6B-1: Live weapon-specific dynamic articulation (Chakram spin, Greatsword shoulder cant, Spear forward guard!)
		if extra_weapons.size() >= 5:
			if extra_weapons[0] and extra_weapons[0].visible: # Greatsword
				extra_weapons[0].rotation_degrees.x = lerpf(extra_weapons[0].rotation_degrees.x,-22.0 if active_state == "idle" else 0.0,clampf(dt * 10.0,0.0,1.0))
			if extra_weapons[1] and extra_weapons[1].visible: # Spear
				extra_weapons[1].rotation_degrees.x = lerpf(extra_weapons[1].rotation_degrees.x,14.0 if active_state in ["idle","attack_1","heavy"] else 0.0,clampf(dt * 12.0,0.0,1.0))
			if extra_weapons[4] and extra_weapons[4].visible: # Chakram
				var c_spd := 12.5 if active_state not in ["idle","victory"] else 3.2
				extra_weapons[4].rotation.y += dt * c_spd
		var st_h:Array = HeroSpec.STYLES[clampi(d.hero_id,0,HeroSpec.COUNT - 1)]
		var glow_c := Color(String(st_h[4]))
		# Wave-9A: Grade bright school-shirt whites into rich dark-fantasy eclipse cloth even before first hero change!
		if applied_palette_hero != d.hero_id:
			applied_palette_hero = d.hero_id
			for km in katana_mats:
				km.emission = Color("ff6218") if d.weapon == 5 else glow_c
			if not is_enemy:
				var coat_hex:String = String(st_h[6]) if st_h.size() > 6 else "14192a"
				var coat_c := Color(coat_hex).darkened(0.28)
				if hero_mantle_cloth_mat:
					hero_mantle_cloth_mat.albedo_color = coat_c
				if hero_mantle_trim_mat:
					hero_mantle_trim_mat.emission = glow_c
					hero_mantle_trim_mat.albedo_color = Color("d8b060").lerp(glow_c,0.28)
				if not flight_wing_mats.is_empty():
					var wp_a := Color("ffd86a")
					var wp_b := Color("fff0b8")
					match d.hero_id:
						2: wp_a = Color("ffd86a"); wp_b = Color("ffeeb0")
						3: wp_a = Color("b86cff"); wp_b = Color("5a2e98")
						4: wp_a = Color("6ce8ff"); wp_b = Color("b8f6ff")
						6: wp_a = Color("fff0a6"); wp_b = Color("7ceeff")
						7: wp_a = Color("ff2e55"); wp_b = Color("2a0e18")
					for w_i in flight_wing_mats.size():
						var wm := flight_wing_mats[w_i]
						if wm.emission_enabled:
							var wc := wp_a if w_i % 2 == 0 else wp_b
							wm.albedo_color = wc
							wm.emission = wc
							wm.emission_energy_multiplier = 1.05 if d.hero_id == 7 else 1.22
				for ci in cel_mats.size():
					var k_s:int = cel_kinds[ci] if ci < cel_kinds.size() else 0
					if k_s == 0:
						cel_mats[ci].set_shader_parameter("dark_fantasy_cloth",0.92 if not is_builtin_demo else 0.45)
			if is_builtin_demo:
				var hair_t:Vector3 = st_h[0] if st_h[0] is Vector3 else Vector3.ONE
				var cloth_t:Vector3 = st_h[1] if st_h[1] is Vector3 else Vector3.ONE
				for ci in cel_mats.size():
					var k_s:int = cel_kinds[ci] if ci < cel_kinds.size() else 0
					if k_s == 2:
						cel_mats[ci].set_shader_parameter("tint_override",hair_t)
					elif k_s == 0:
						cel_mats[ci].set_shader_parameter("tint_override",cloth_t)
		# Wave-9A: Dynamic velocity-coupled wind billow on split-hem Dark-Fantasy cape panels!
		if hero_dark_mantle and not hero_mantle_panels.is_empty():
			var h_spd_m := Vector2(smooth_world_vel.x,smooth_world_vel.z).length()
			var billow := clampf(0.18 + h_spd_m * 0.068,0.18,0.78)
			for pi in hero_mantle_panels.size():
				var pn:Node3D = hero_mantle_panels[pi]
				var sway := sin(anim_t * (3.2 + h_spd_m * 0.55) + float(pi) * 1.15) * (0.06 + 0.04 * minf(h_spd_m,6.0))
				pn.rotation.x = billow + sway
		if flight_wings:
			var is_flying_now:bool = d.flight_ticks > 0 and d.outcome == ""
			var is_lobby_showcase:bool = d.ticks <= 2 and d.outcome == "" and HeroSpec.can_fly(d.hero_id)
			var show_fw:bool = is_flying_now or is_lobby_showcase
			flight_wings.visible = show_fw
			if is_flying_now:
				flight_wings.scale = Vector3.ONE
				var flap := 0.36 * sin(anim_t * 13.0)
				if wing_l_node: wing_l_node.rotation.y = -0.25 - flap
				if wing_r_node: wing_r_node.rotation.y = 0.25 + flap
			elif is_lobby_showcase:
				flight_wings.scale = Vector3(0.76,0.72,0.76)
				var flap_l := 0.075 * sin(anim_t * 2.4)
				if wing_l_node: wing_l_node.rotation.y = -0.34 - flap_l
				if wing_r_node: wing_r_node.rotation.y = 0.34 + flap_l
		if hero_crest_rig:
			# Distinct elemental halo silhouette for heroes 4 (Băng Nguyệt), 6 (Thiên Dực), 7 (Ma Hoàng)!
			var show_crest:bool = d.hero_id in [4,6,7]
			hero_crest_rig.visible = show_crest
			if show_crest:
				hero_crest_rig.rotation.z = anim_t * (0.95 if d.hero_id == 7 else -0.65)
				hero_crest_rig.scale = Vector3.ONE * (1.0 + 0.06 * sin(anim_t * 3.0))
				if hero_crest_mat:
					var hc := Color("5cf4ff") if d.hero_id == 4 else (Color("ffe066") if d.hero_id == 6 else Color("d862ff"))
					hero_crest_mat.albedo_color = hc
					hero_crest_mat.emission = hc
	else:
		if fox_tails and fox_tails.visible:
			for ti in fox_tails.get_child_count():
				var tp:Node3D = fox_tails.get_child(ti)
				var ang_t := lerpf(-1.22,1.22,float(ti) / 8.0)
				tp.rotation.x = 0.48 + 0.14 * absf(ang_t) + 0.18 * sin(anim_t * 7.2 + float(ti) * 0.7)
		# Phase 6A-2: Boss Phase II Sovereign Transformation Awakening Halo & Pulsing Core Surge!
		var p2_on:bool = d.phase >= 2 and d.outcome == ""
		boss_p2_scale = lerpf(boss_p2_scale,1.0 if p2_on else 0.0,clampf(dt * 7.5,0.0,1.0))
		if boss_p2_crown:
			boss_p2_crown.visible = boss_p2_scale > 0.03
			if boss_p2_crown.visible:
				var pulse := 1.0 + 0.085 * sin(anim_t * 6.4)
				boss_p2_crown.scale = Vector3.ONE * maxf(0.01,boss_p2_scale * pulse)
				boss_p2_crown.rotation.z = anim_t * 1.45
		if not boss_glow_mats.is_empty():
			var e_mul := (2.65 + 0.75 * sin(anim_t * 8.0)) if p2_on else 1.25
			for bm in boss_glow_mats:
				bm.emission_energy_multiplier = e_mul
	# Subtle alive head/eye micro-gaze tracking toward Boss in combat or Camera in lobby/victory!
	if not is_enemy and bones.has("head") and active_state in ["idle","run","run_fwd","run_back","strafe_l","strafe_r","jog_combat","guard","victory"]:
		var aim_target:Vector3 = d.boss
		var is_lobby_or_win:bool = d.ticks <= 2 or d.outcome == "won"
		if is_lobby_or_win:
			var vp:Viewport = actor.get_viewport()
			var active_cam:Camera3D = vp.get_camera_3d() if vp else null
			if active_cam:
				aim_target = active_cam.global_position
		var to_b:Vector3 = aim_target - actor.global_position
		var flat_len := Vector2(to_b.x,to_b.z).length()
		var goal_g_yaw := 0.0
		var goal_g_pitch := 0.0
		if flat_len > 0.35:
			var aim_yaw := atan2(-to_b.x,-to_b.z)
			goal_g_yaw = clampf(angle_difference(actor.rotation.y,aim_yaw),-0.175,0.175)
			goal_g_pitch = clampf(atan2(to_b.y - 1.35,flat_len) * 0.45,-0.105,0.105)
		var g_alpha := clampf(dt * 8.5,0.0,1.0)
		gaze_yaw_smooth = lerpf(gaze_yaw_smooth,goal_g_yaw,g_alpha)
		gaze_pitch_smooth = lerpf(gaze_pitch_smooth,goal_g_pitch,g_alpha)
		if absf(gaze_yaw_smooth) > 0.002 or absf(gaze_pitch_smooth) > 0.002:
			var h_bi:int = bones["head"]
			var h_cur:Quaternion = cur_rot.get(h_bi,rest_rot[h_bi])
			var p_gq:Quaternion = rest_parent_gq.get(h_bi,Quaternion.IDENTITY)
			var look_q := (p_gq.inverse() * Quaternion.from_euler(Vector3(gaze_pitch_smooth,gaze_yaw_smooth,0.0)) * p_gq).normalized()
			skeleton.set_bone_pose_rotation(h_bi,(look_q * h_cur).normalized())
	else:
		gaze_yaw_smooth = lerpf(gaze_yaw_smooth,0.0,clampf(dt * 8.0,0.0,1.0))
		gaze_pitch_smooth = lerpf(gaze_pitch_smooth,0.0,clampf(dt * 8.0,0.0,1.0))
	if not is_enemy and weapon_aura_r and weapon_aura_r.visible:
		weapon_aura_r.rotation.y = 0.0
		if aura_rune_r: aura_rune_r.rotation.y = anim_t * (3.6 if weapon_aura_id > 0 else 2.0)
		if weapon_aura_l and weapon_aura_l.visible:
			weapon_aura_l.rotation.y = 0.0
			if aura_rune_l: aura_rune_l.rotation.y = -anim_t * (3.6 if weapon_aura_id > 0 else 2.0)
		if weapon_aura_id == 4 and weapon_aura_mat:
			var pr := 0.48 + 0.48 * sin(anim_t * 3.4)
			var pg := 0.56 + 0.42 * sin(anim_t * 3.4 + 2.09)
			var pb := 0.72 + 0.28 * sin(anim_t * 3.4 + 4.18)
			for km in katana_mats:
				km.emission = Color(pr,pg,pb)
	var aura_val := 0.0
	var aura_col := Color(String(HeroSpec.STYLES[clampi(d.hero_id,0,HeroSpec.COUNT - 1)][4])) if not is_enemy else boss_theme_col
	if not is_enemy and d.outcome == "":
		if d.flight_ticks > 0 or d.action == "totality": aura_val = 0.55
		elif d.energy >= 100: aura_val = 0.26
	elif is_enemy and d.outcome == "" and d.phase >= 2:
		aura_val = 0.44 + 0.16 * sin(anim_t * 5.8)
	var flash_val := (float(d.boss_flash) / 5.0) if (is_enemy and d.boss_flash > 0) else 0.0
	sync_render_settings(outline_enabled,aura_val,aura_col,flash_val)

	# Organic VRM facial BlendShapes (blinking + battle expression)
	_update_face_blendshapes(d,dt)

	# Real-time Verlet Spring-Bone Hair & Cloth Physics (biome-wind & dash-inertia responsive!)
	if assets != null and assets.spring_physics and not spring_chains.is_empty():
		var storm_wind := 2.4 if (d.phase >= 2 or d.encounter.map_theme in [3,6]) else 1.0
		_step_spring_bones(actor,anim_t,dt,storm_wind)

func _rot_delta(canon:String,euler_rad:Vector3) -> Quaternion:
	# Apply Euler rotation in Character Root Space (X=pitch, Y=yaw, Z=roll) so every VRoid/Mixamo/Blender
	# skeleton poses anatomically identically regardless of per-bone local axis roll!
	var bi:int = bones.get(canon,-1)
	if bi < 0: return Quaternion.IDENTITY
	var base_q:Quaternion = rest_rot[bi]
	var p_gq:Quaternion = rest_parent_gq.get(bi,Quaternion.IDENTITY)
	var char_q := Quaternion.from_euler(euler_rad)
	var local_q := (p_gq.inverse() * char_q * p_gq).normalized()
	return (local_q * base_q).normalized()

func _procedural_humanoid_pose(actor,d,t:float,st:String,st_t:float) -> Dictionary:
	var p := {}
	var br := sin(t * 2.35)
	if st == "idle":
		p["spine"] = _rot_delta("spine",Vector3(0.03 + 0.018 * br,-0.16,0.0))
		p["chest"] = _rot_delta("chest",Vector3(0.02 * br,-0.08,0.0))
		p["head"] = _rot_delta("head",Vector3(-0.02 * br,0.22,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(0.24,-0.18,-1.12 - 0.03 * br))
		p["lower_arm_r"] = _rot_delta("lower_arm_r",Vector3(0.38,-0.25,-0.18))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(0.16,0.12,1.16 + 0.03 * br))
		p["lower_arm_l"] = _rot_delta("lower_arm_l",Vector3(0.26,0.18,0.14))
		p["upper_leg_l"] = _rot_delta("upper_leg_l",Vector3(-0.08,0.0,0.06))
		p["lower_leg_l"] = _rot_delta("lower_leg_l",Vector3(0.12,0.0,0.0))
		p["upper_leg_r"] = _rot_delta("upper_leg_r",Vector3(0.10,0.0,-0.06))
		p["lower_leg_r"] = _rot_delta("lower_leg_r",Vector3(0.12,0.0,0.0))
	elif st == "run":
		var cyc := t * 10.5
		var s := sin(cyc)
		var c := cos(cyc)
		p["hips"] = _rot_delta("hips",Vector3(0.14,0.14 * s,0.05 * s))
		p["spine"] = _rot_delta("spine",Vector3(0.16,-0.18 * s,0.0))
		p["chest"] = _rot_delta("chest",Vector3(0.08,-0.14 * s,0.0))
		p["head"] = _rot_delta("head",Vector3(-0.20,0.10 * s,0.0))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(0.55 * s,0.0,0.52))
		p["lower_arm_l"] = _rot_delta("lower_arm_l",Vector3(0.75 + 0.25 * maxf(0.0,s),0.0,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(-0.48 * s - 0.15,0.0,-0.52))
		p["lower_arm_r"] = _rot_delta("lower_arm_r",Vector3(0.52,0.0,0.0))
		p["upper_leg_l"] = _rot_delta("upper_leg_l",Vector3(-0.68 * s - 0.10,0.0,0.03))
		p["lower_leg_l"] = _rot_delta("lower_leg_l",Vector3(maxf(0.08,0.85 * c + 0.25),0.0,0.0))
		p["upper_leg_r"] = _rot_delta("upper_leg_r",Vector3(0.68 * s - 0.10,0.0,-0.03))
		p["lower_leg_r"] = _rot_delta("lower_leg_r",Vector3(maxf(0.08,-0.85 * c + 0.25),0.0,0.0))
	elif st == "dash":
		p["hips"] = _rot_delta("hips",Vector3(0.36,-0.25,0.0))
		p["spine"] = _rot_delta("spine",Vector3(0.28,0.12,0.0))
		p["head"] = _rot_delta("head",Vector3(-0.42,0.12,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(-0.65,0.0,-0.45))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(0.45,0.0,0.45))
		p["upper_leg_l"] = _rot_delta("upper_leg_l",Vector3(-0.52,0.0,0.0))
		p["lower_leg_l"] = _rot_delta("lower_leg_l",Vector3(0.72,0.0,0.0))
		p["upper_leg_r"] = _rot_delta("upper_leg_r",Vector3(0.48,0.0,0.0))
		p["lower_leg_r"] = _rot_delta("lower_leg_r",Vector3(0.35,0.0,0.0))
	elif st == "jump":
		p["spine"] = _rot_delta("spine",Vector3(0.14,-0.10,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(-0.35,0.0,-0.32))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(0.28,0.0,0.34))
		p["upper_leg_l"] = _rot_delta("upper_leg_l",Vector3(-0.68,0.0,0.05))
		p["lower_leg_l"] = _rot_delta("lower_leg_l",Vector3(0.95,0.0,0.0))
		p["upper_leg_r"] = _rot_delta("upper_leg_r",Vector3(-0.24,0.0,-0.05))
		p["lower_leg_r"] = _rot_delta("lower_leg_r",Vector3(0.48,0.0,0.0))
	elif st in ["attack_1","attack_2","attack_3","heavy","skill","ultimate"]:
		var sw := smoothstep(0.0,0.16,st_t)
		var dir := -1.0 if st == "attack_2" else 1.0
		var twist := lerpf(-0.78 * dir,0.88 * dir,sw)
		var lift := -1.25 if st in ["heavy","ultimate"] else -0.45
		var drop := 0.92 if st in ["heavy","ultimate"] else 0.55
		var arm_x := lerpf(lift,drop,sw)
		p["hips"] = _rot_delta("hips",Vector3(0.16,twist * 0.45,0.0))
		p["spine"] = _rot_delta("spine",Vector3(0.14,twist * 0.55,0.06 * dir))
		p["chest"] = _rot_delta("chest",Vector3(0.10,twist * 0.40,0.0))
		p["head"] = _rot_delta("head",Vector3(-0.18,-twist * 0.72,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(arm_x,twist * 0.52,-0.36))
		p["lower_arm_r"] = _rot_delta("lower_arm_r",Vector3(0.32,0.0,0.0))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(-0.25 * dir,-twist * 0.35,0.58))
		p["lower_arm_l"] = _rot_delta("lower_arm_l",Vector3(0.55,0.0,0.0))
		p["upper_leg_l"] = _rot_delta("upper_leg_l",Vector3(-0.42,0.0,0.08))
		p["lower_leg_l"] = _rot_delta("lower_leg_l",Vector3(0.52,0.0,0.0))
		p["upper_leg_r"] = _rot_delta("upper_leg_r",Vector3(0.36,0.0,-0.08))
		p["lower_leg_r"] = _rot_delta("lower_leg_r",Vector3(0.38,0.0,0.0))
	elif st in ["parry","guard"]:
		p["spine"] = _rot_delta("spine",Vector3(0.12,-0.36,0.0))
		p["head"] = _rot_delta("head",Vector3(-0.08,0.34,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(-0.72,0.68,-0.32))
		p["lower_arm_r"] = _rot_delta("lower_arm_r",Vector3(0.92,0.0,0.0))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(-0.35,-0.25,0.48))
		p["upper_leg_l"] = _rot_delta("upper_leg_l",Vector3(-0.32,0.0,0.08))
		p["lower_leg_l"] = _rot_delta("lower_leg_l",Vector3(0.45,0.0,0.0))
		p["upper_leg_r"] = _rot_delta("upper_leg_r",Vector3(0.28,0.0,-0.08))
	elif st == "hurt":
		p["spine"] = _rot_delta("spine",Vector3(-0.32,0.18,0.0))
		p["head"] = _rot_delta("head",Vector3(-0.22,-0.15,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(0.38,0.0,-0.22))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(0.32,0.0,0.22))
	elif st == "victory":
		p["spine"] = _rot_delta("spine",Vector3(-0.04,-0.18,0.0))
		p["head"] = _rot_delta("head",Vector3(-0.06,0.16,0.0))
		p["upper_arm_r"] = _rot_delta("upper_arm_r",Vector3(-0.92,0.18,-0.25))
		p["lower_arm_r"] = _rot_delta("lower_arm_r",Vector3(0.24,0.0,0.0))
		p["upper_arm_l"] = _rot_delta("upper_arm_l",Vector3(0.18,0.0,0.68))
	return p

func _update_face_blendshapes(d,dt:float):
	if face_meshes.is_empty(): return
	blink_clock = fmod(blink_clock + dt,3.6)
	var blink_v := 0.0
	if blink_clock > 3.42:
		blink_v = sin(((blink_clock - 3.42) / 0.18) * PI)
	var in_lobby:bool = (not is_enemy) and d.ticks <= 2 and d.outcome == ""
	var battle_focus := 1.0 if (d.action in ["heavy","totality","parry"] or active_state in ["clash","finisher"] or d.state == "wind") else 0.0
	var is_hurt := 1.0 if (d.action == "hurt" or hit_recoil_mag > 0.25) else 0.0
	var happy := 1.0 if (d.outcome == "won" and not is_enemy) else 0.0
	var t_blink := maxf(blink_v,is_hurt * 0.72)
	var t_angry := battle_focus * 0.78
	var t_joy := happy * 0.82
	var t_fun := happy * 0.45
	var t_sorrow := is_hurt * 0.65
	var t_surprised := 0.0
	var t_mouth_a := 0.0
	var t_mouth_o := 0.0
	if in_lobby:
		t_joy = maxf(t_joy,0.28)
		t_fun = maxf(t_fun,0.18)
		if lobby_flourish_t > 0.0:
			t_joy = maxf(t_joy,0.55)
			t_angry = maxf(t_angry,0.28)
	if not is_enemy and parry_smirk_t > 0.0:
		t_fun = maxf(t_fun,0.68)
		t_angry = maxf(t_angry,0.35)
	if not is_enemy and surprise_t > 0.0:
		t_surprised = 0.82
		t_mouth_o = 0.38
	if not is_enemy and active_state in ["ultimate","finisher"] and d.outcome == "":
		t_angry = maxf(t_angry,0.92)
		t_mouth_a = maxf(t_mouth_a,0.52 + 0.32 * absf(sin(state_time * 8.0)))
	if not is_enemy and ult_face_mode != "":
		match ult_face_mode:
			"calm_close":
				t_blink = maxf(t_blink,0.88)
				t_angry = 0.25
			"smirk":
				t_joy = maxf(t_joy,0.72)
				t_fun = maxf(t_fun,0.72)
				t_angry = maxf(t_angry,0.65)
			"intense":
				t_angry = 1.0
				t_mouth_a = maxf(t_mouth_a,0.22)
			"shout":
				t_angry = 1.0
				t_mouth_a = maxf(t_mouth_a,0.86)
	var lerp_a := clampf(1.0 - exp(-dt * 12.0),0.0,1.0)
	face_weights["blink"] = lerpf(float(face_weights["blink"]),t_blink,lerp_a)
	face_weights["angry"] = lerpf(float(face_weights["angry"]),t_angry,lerp_a)
	face_weights["joy"] = lerpf(float(face_weights["joy"]),t_joy,lerp_a)
	face_weights["sorrow"] = lerpf(float(face_weights["sorrow"]),t_sorrow,lerp_a)
	face_weights["surprised"] = lerpf(float(face_weights["surprised"]),t_surprised,lerp_a)
	face_weights["fun"] = lerpf(float(face_weights["fun"]),t_fun,lerp_a)
	face_weights["mouth_a"] = lerpf(float(face_weights["mouth_a"]),t_mouth_a,lerp_a)
	face_weights["mouth_o"] = lerpf(float(face_weights["mouth_o"]),t_mouth_o,lerp_a)
	var w_blink:float = float(face_weights["blink"])
	var w_angry:float = float(face_weights["angry"])
	var w_joy:float = float(face_weights["joy"])
	var w_sorrow:float = float(face_weights["sorrow"])
	var w_surp:float = float(face_weights["surprised"])
	var w_fun:float = float(face_weights["fun"])
	var w_ma:float = float(face_weights["mouth_a"])
	var w_mo:float = float(face_weights["mouth_o"])
	for fm in face_meshes:
		for bi in fm.get_blend_shape_count():
			var bn := String(fm.mesh.get_blend_shape_name(bi)).to_lower()
			if ("fcl_eye_close" == bn or "blink" in bn or "eye_close" in bn) and not ("_l" in bn or "_r" in bn):
				fm.set_blend_shape_value(bi,w_blink)
			elif bn in ["fcl_all_angry","fcl_brw_angry","fcl_mth_angry"] or "angry" in bn or "serious" in bn:
				fm.set_blend_shape_value(bi,w_angry)
			elif bn == "fcl_all_joy" or "joy" in bn or "smile" in bn:
				fm.set_blend_shape_value(bi,w_joy)
			elif bn in ["fcl_all_fun","fcl_mth_fun"] or "fun" in bn:
				fm.set_blend_shape_value(bi,w_fun)
			elif bn in ["fcl_all_surprised","fcl_brw_surprised"] or "surprised" in bn or "surprise" in bn:
				fm.set_blend_shape_value(bi,w_surp)
			elif bn == "fcl_all_sorrow" or "sorrow" in bn or "fcl_mth_i" in bn:
				fm.set_blend_shape_value(bi,w_sorrow)
			elif bn in ["fcl_mth_a","a","aa"]:
				fm.set_blend_shape_value(bi,w_ma)
			elif bn in ["fcl_mth_o","o","oh"]:
				fm.set_blend_shape_value(bi,w_mo)

func _step_spring_bones(actor,anim_t:float,dt:float,wind_mult:=1.0):
	if not skeleton or not skeleton.is_inside_tree() or not actor.is_inside_tree(): return
	var world_vel := last_world_vel
	if world_vel == Vector3.ZERO and (actor.global_position - last_world_pos).length() > 1.2:
		for sp in spring_chains:
			var gp:Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose(sp.idx)
			var tw:Vector3 = gp * (Vector3(sp.local_dir) * float(sp.len))
			sp.tip = tw
			sp.prev_tip = tw
	var wind := Vector3(0.75 * sin(anim_t * 2.4) - 0.55 * (wind_mult - 1.0),0.18 * cos(anim_t * 1.9),0.62 * cos(anim_t * 1.6)) * wind_mult
	var inertia_drag := (-world_vel * 0.016).limit_length(0.24)
	var shock_force := cloth_impulse_vec * (cloth_impulse_t / 0.42) * 0.55 if cloth_impulse_t > 0.0 else Vector3.ZERO
	for sp in spring_chains:
		var idx:int = sp.idx
		var p_idx:int = sp.parent
		var p_glob:Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose(p_idx)
		var base_local:Transform3D = skeleton.get_bone_rest(idx)
		var head_world:Vector3 = p_glob * base_local.origin
		var r_q:Quaternion = sp.rest_q
		var l_dir:Vector3 = sp.local_dir
		var rest_world_basis:Basis = (p_glob.basis * Basis(r_q)).orthonormalized()
		var rest_dir_w:Vector3 = (rest_world_basis * l_dir).normalized()
		var vel:Vector3 = (Vector3(sp.tip) - Vector3(sp.prev_tip)) * float(sp.drag)
		sp.prev_tip = sp.tip
		var ext_force:Vector3 = Vector3.DOWN * float(sp.gravity) + wind * 0.032 + inertia_drag * 0.85 + shock_force
		var nxt_tip:Vector3 = Vector3(sp.tip) + vel + rest_dir_w * (float(sp.stiffness) * float(sp.len)) + ext_force * dt
		var cur_dir:Vector3 = nxt_tip - head_world
		if cur_dir.length_squared() < 1e-6:
			cur_dir = rest_dir_w
		else:
			cur_dir = cur_dir.normalized()
		sp.tip = head_world + cur_dir * float(sp.len)
		# Convert simulated world tip direction back to local bone rotation with safe angle clamp!
		var target_local_dir:Vector3 = (rest_world_basis.inverse() * cur_dir).normalized()
		var cos_a := clampf(l_dir.dot(target_local_dir),-1.0,1.0)
		var ang := acos(cos_a)
		var max_a:float = float(sp.get("max_ang",0.44))
		var delta_q := Quaternion.IDENTITY
		if ang > 0.001:
			var axis_d := l_dir.cross(target_local_dir)
			if axis_d.length_squared() > 1e-6:
				delta_q = Quaternion(axis_d.normalized(),minf(ang,max_a))
		var out_q:Quaternion = (r_q * delta_q).normalized()
		skeleton.set_bone_pose_rotation(idx,out_q)
