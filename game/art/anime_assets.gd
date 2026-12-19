extends RefCounted

# Direction-1 Runtime Custom 3D Anime Asset Registry (100% Offline, Plug-and-Play).
# Loads external VRoid (.vrm), Blender/Sketchfab (.glb), Mixamo skeletal animation (.glb),
# and real Foley/SFX/BGM audio (.wav/.ogg/.mp3) directly from disk at runtime —
# works both in Godot Editor AND standalone EclipseAscension.exe without re-exporting!

const HERO_ALIASES := {
	"tinh_ve":0,"hero_0":0,"hero0":0,"warden":0,
	"huyet_kiem":1,"hero_1":1,"hero1":1,"ronin":1,
	"thien_vu":2,"hero_2":2,"hero2":2,"valkyrie":2,
	"anh_sat":3,"hero_3":3,"hero3":3,"shadow":3,
	"bang_nguyet":4,"hero_4":4,"hero4":4,"frost":4,
	"viem_vuong":5,"hero_5":5,"hero5":5,"flame":5,
	"thien_duc":6,"hero_6":6,"hero6":6,"seraph":6,
	"ma_hoang":7,"hero_7":7,"hero7":7,"monarch":7
}

const BOSS_IDS := [
	"knight","dragon","empress","shogun","archon","storm","construct",
	"behemoth","kirin","fox","duelist","titan","sky_wyvern","arachnid","eldritch"
]

const WEAPON_ALIASES := {
	"weapon_0":0,"katana":0,"single":0,"sword":0,
	"weapon_1":1,"twin":1,"twin_blades":1,"dual":1,
	"weapon_2":2,"greatsword":2,"claymore":2,
	"weapon_3":3,"spear":3,"halberd":3,
	"weapon_4":4,"scythe":4,"reaper":4,
	"weapon_5":5,"staff":5,"ruyi":5,
	"weapon_6":6,"chakram":6,"ring":6
}

const PRESET_NAMES := [
	"Honkai / Genshin Cel-Toon",
	"Wuthering Cinematic",
	"Dark Fantasy Rim"
]

var shader_preset := 1 # Wave-8E: Default to Wuthering Cinematic soft-ramp shading
var outline_width := 1.0
var spring_physics := true
var clean_robot_gear := true
var use_demo_humanoid := false
var revision := 0
var catalog := {
	"root":"",
	"heroes":{},       # int slot (0..7) -> abs path
	"hero_default":"", # fallback .vrm/.glb for any empty hero slot
	"hero_files":[],   # Array[String] all discovered hero files
	"bosses":{},       # String boss_id -> abs path
	"boss_default":"",
	"maps":{},         # String key (map_0..map_6 / boss_id) -> abs path
	"map_default":"",
	"weapons":{},      # int weapon_id (0..6) -> abs path
	"animations":[],   # Array[String] abs paths to .glb animation files
	"audio":{},        # String lowercase stem -> abs path (.wav/.ogg/.mp3)
	"errors":[]
}

static func resolve_root() -> String:
	var candidates:Array[String] = []
	var is_exported := OS.has_feature("template") or OS.has_feature("standalone") or not OS.has_feature("editor")
	var exe_dir := OS.get_executable_path().get_base_dir()
	if is_exported and exe_dir != "":
		candidates.append(exe_dir.path_join("custom_assets"))
	var proj_root := ProjectSettings.globalize_path("res://").simplify_path()
	if proj_root != "" and not proj_root.begins_with("res:"):
		var p_cand := proj_root.path_join("custom_assets")
		if not candidates.has(p_cand):
			candidates.append(p_cand)
	if not is_exported and exe_dir != "":
		var e_cand := exe_dir.path_join("custom_assets")
		if not candidates.has(e_cand):
			candidates.append(e_cand)
	for c in candidates:
		if DirAccess.dir_exists_absolute(c):
			return c
	return candidates[0] if not candidates.is_empty() else ProjectSettings.globalize_path("user://custom_assets")

static func ensure_folders(create_readmes:=true) -> String:
	var root := resolve_root()
	for sub in ["heroes","bosses","maps","weapons","animations","audio"]:
		DirAccess.make_dir_recursive_absolute(root.path_join(sub))
	# Prevent Godot Editor/Importer from trying to import raw external VRM/WAV drops!
	var gdign := root.path_join(".gdignore")
	if not FileAccess.file_exists(gdign):
		var f := FileAccess.open(gdign,FileAccess.WRITE)
		if f: f.store_string("")
	if create_readmes:
		_write_if_missing(root.path_join("heroes/DOC_NGAY.txt"),
			"THA FILE NHAN VAT 3D ANIME (.vrm tu VRoid Studio hoac .glb) VAO THU MUC NAY!\n" +
			"- Ten bat ky (vd: MyAnimeHero.vrm) se tu gan vao o Nhan vat 1..8.\n" +
			"- Hoac dat ten chinh xac: hero_0.vrm .. hero_7.vrm (hoac hero_default.vrm cho tat ca).\n" +
			"- Vao game bam [F11] hoac mo Kho Asset [U] -> bam Tai lai ngay.\n")
		_write_if_missing(root.path_join("bosses/DOC_NGAY.txt"),
			"THA FILE BOSS 3D (.glb hoac .vrm) VAO THU MUC NAY!\n" +
			"- Dat ten theo ma Boss: knight.glb, dragon.glb, empress.glb, shogun.glb, duelist.glb, titan.glb...\n" +
			"- Hoac boss_default.glb de ap dung cho moi Boss dang nguoi.\n")
		_write_if_missing(root.path_join("maps/DOC_NGAY.txt"),
			"THA BOI CANH DAU TRUONG 3D (.glb tu Blender / Sketchfab) VAO THU MUC NAY!\n" +
			"- Dat ten: map_default.glb (cho moi san dau), hoac map_0.glb .. map_6.glb, hoac theo ma Boss (vd: knight.glb).\n" +
			"- Game se tu dong an da/cay low-poly va hien thi boi canh 3D that cua ban!\n")
		_write_if_missing(root.path_join("animations/DOC_NGAY.txt"),
			"THA FILE ANIMATION XUONG KHUNG (.glb tu Mixamo / Blender) VAO THU MUC NAY!\n" +
			"- Co the tha 1 goi mixamo_pack.glb chua nhieu animation, HOAC tung file le:\n" +
			"  idle.glb, run.glb, dash.glb, jump.glb, attack_1.glb, attack_2.glb, attack_3.glb,\n" +
			"  heavy.glb, parry.glb, guard.glb, hurt.glb, skill.glb, ultimate.glb, victory.glb\n" +
			"- Neu tai .fbx tu Mixamo, chay: python tools/prepare_anime_assets.py <thu_muc_fbx>\n")
		_write_if_missing(root.path_join("audio/DOC_NGAY.txt"),
			"THA FILE AM THANH THU AM THAT (.wav, .ogg, .mp3) VAO THU MUC NAY!\n" +
			"- Kiem/Chien dau: slash.wav, sword_light.wav, sword_heavy.wav, parry.wav, hit.wav, block.wav, break.wav, dash.wav, haki_clash.wav\n" +
			"- Nguyen to: elem_fire.wav, elem_water.wav, elem_lightning.wav, elem_ice.wav, elem_wind.wav, elem_earth.wav, elem_light.wav, elem_void.wav, elem_nature.wav\n" +
			"- Quai & Nhac nen: roar_dragon.wav, screech_spider.wav, bgm_knight.ogg, bgm_dragon.ogg, bgm_empress.ogg, bgm_default.ogg\n")
	return root

static func _write_if_missing(path:String,text:String):
	if FileAccess.file_exists(path): return
	var f := FileAccess.open(path,FileAccess.WRITE)
	if f: f.store_string(text)

static func _list_files(dir_path:String,exts:Array[String]) -> Array[String]:
	var out:Array[String] = []
	if not DirAccess.dir_exists_absolute(dir_path): return out
	var d := DirAccess.open(dir_path)
	if not d: return out
	d.list_dir_begin()
	var fn := d.get_next()
	while fn != "":
		if not d.current_is_dir() and not fn.begins_with("."):
			var ext := fn.get_extension().to_lower()
			if ext in exts:
				out.append(dir_path.path_join(fn))
		fn = d.get_next()
	d.list_dir_end()
	out.sort()
	return out

func scan(create_if_missing:=false,force_bump:=true) -> Dictionary:
	var prev_sig := str(catalog.heroes) + "|" + String(catalog.hero_default) + "|" + str(catalog.bosses) + "|" + String(catalog.boss_default) + "|" + str(catalog.get("maps",{})) + "|" + String(catalog.get("map_default","")) + "|" + str(catalog.get("weapons",{})) + "|" + str(catalog.animations)
	var root := ensure_folders(true) if create_if_missing else resolve_root()
	var heroes := {}
	var hero_default := ""
	var hero_files := _list_files(root.path_join("heroes"),["vrm","glb","gltf"])
	var unassigned:Array[String] = []
	for p in hero_files:
		var stem := p.get_file().get_basename().to_lower().replace("-","_").replace(" ","_")
		if stem in ["hero_default","default","all"]:
			hero_default = p
		elif HERO_ALIASES.has(stem):
			heroes[HERO_ALIASES[stem]] = p
		else:
			var matched_slot := -1
			for alias_k in HERO_ALIASES:
				if stem.begins_with(String(alias_k) + "_"):
					matched_slot = int(HERO_ALIASES[alias_k])
					break
			if matched_slot >= 0 and not heroes.has(matched_slot):
				heroes[matched_slot] = p
			else:
				unassigned.append(p)
	var next_slot := 0
	for p in unassigned:
		while heroes.has(next_slot) and next_slot < 8:
			next_slot += 1
		if next_slot < 8:
			heroes[next_slot] = p
			next_slot += 1
	var bosses := {}
	var boss_default := ""
	for p in _list_files(root.path_join("bosses"),["vrm","glb","gltf"]):
		var stem := p.get_file().get_basename().to_lower().replace("-","_").replace(" ","_")
		if stem in ["boss_default","default","all"]:
			boss_default = p
		elif stem in BOSS_IDS:
			bosses[stem] = p
		elif boss_default == "":
			boss_default = p
	var maps := {}
	var map_default := ""
	for p in _list_files(root.path_join("maps"),["glb","gltf"]):
		var stem := p.get_file().get_basename().to_lower().replace("-","_").replace(" ","_")
		if stem in ["map_default","default","all"]:
			map_default = p
		else:
			maps[stem] = p
			if map_default == "" and not stem.begins_with("map_") and stem not in BOSS_IDS:
				map_default = p
	var weapons := {}
	for p in _list_files(root.path_join("weapons"),["glb","gltf"]):
		var stem := p.get_file().get_basename().to_lower().replace("-","_").replace(" ","_")
		if WEAPON_ALIASES.has(stem):
			weapons[int(WEAPON_ALIASES[stem])] = p
		else:
			for wk in WEAPON_ALIASES:
				if stem.begins_with(String(wk) + "_"):
					weapons[int(WEAPON_ALIASES[wk])] = p
					break
	var anims := _list_files(root.path_join("animations"),["glb","gltf"])
	var audio := {}
	for p in _list_files(root.path_join("audio"),["wav","ogg","mp3"]):
		var stem := p.get_file().get_basename().to_lower().replace("-","_").replace(" ","_")
		audio[stem] = p
	catalog = {
		"root":root,
		"heroes":heroes,
		"hero_default":hero_default,
		"hero_files":hero_files,
		"bosses":bosses,
		"boss_default":boss_default,
		"maps":maps,
		"map_default":map_default,
		"weapons":weapons,
		"animations":anims,
		"audio":audio,
		"errors":[]
	}
	var next_sig := str(heroes) + "|" + hero_default + "|" + str(bosses) + "|" + boss_default + "|" + str(maps) + "|" + map_default + "|" + str(weapons) + "|" + str(anims)
	if force_bump or next_sig != prev_sig:
		revision += 1
	return catalog

func hero_path_for(hero_id:int) -> String:
	if catalog.heroes.has(hero_id):
		return String(catalog.heroes[hero_id])
	if String(catalog.hero_default) != "":
		return String(catalog.hero_default)
	var hf:Array = catalog.get("hero_files",[])
	if not hf.is_empty():
		return String(hf[posmod(hero_id,hf.size())])
	if use_demo_humanoid:
		var sample := ProjectSettings.globalize_path("res://game/assets/custom/samples/demo_anime_rig.glb")
		if FileAccess.file_exists(sample):
			return sample
		if ResourceLoader.exists("res://game/assets/custom/samples/demo_anime_rig.glb"):
			return "res://game/assets/custom/samples/demo_anime_rig.glb"
	return ""

func boss_path_for(boss_id:String) -> String:
	if catalog.bosses.has(boss_id):
		return String(catalog.bosses[boss_id])
	# Wave-1 Direction E: Anime rival bosses reuse real VRoid avatars with boss dark-aura + regalia!
	if boss_id == "duelist":
		var p_d := hero_path_for(1)
		if p_d != "" and p_d.to_lower().ends_with(".vrm"): return p_d
	elif boss_id == "fox":
		var p_f := hero_path_for(2)
		if p_f != "" and p_f.to_lower().ends_with(".vrm"): return p_f
	if String(catalog.boss_default) != "":
		return String(catalog.boss_default)
	return ""

func weapon_path_for(weapon_id:int) -> String:
	var wd:Dictionary = catalog.get("weapons",{})
	if wd.has(weapon_id):
		return String(wd[weapon_id])
	return ""

func map_path_for(theme:int,boss_id:String) -> String:
	var maps_d:Dictionary = catalog.get("maps",{})
	if maps_d.has(boss_id): return String(maps_d[boss_id])
	var tk := "map_" + str(theme)
	if maps_d.has(tk): return String(maps_d[tk])
	# Wave-1 Direction G: Smart biome mapping across our 3 sculpted 3D arenas (Ruins / Crater / Snow Summit)!
	if (theme == 3 or boss_id in ["dragon","storm","sky_wyvern"]) and maps_d.has("map_3"):
		return String(maps_d["map_3"])
	if (theme in [2,6] or boss_id in ["empress","kirin","archon","behemoth"]) and maps_d.has("map_6"):
		return String(maps_d["map_6"])
	if maps_d.has("map_0"):
		return String(maps_d["map_0"])
	if String(catalog.get("map_default","")) != "":
		return String(catalog.get("map_default",""))
	return ""

func anim_paths() -> Array[String]:
	var out:Array[String] = []
	var base_packs:Array[String] = []
	var custom_packs:Array[String] = []
	for p in catalog.animations:
		var ps := String(p)
		if "ual1" in ps.get_file().to_lower() or "quaternius" in ps.get_file().to_lower():
			base_packs.append(ps)
		else:
			custom_packs.append(ps)
	for ps in base_packs:
		out.append(ps)
	for ps in custom_packs:
		out.append(ps)
	if out.is_empty() and use_demo_humanoid:
		var sample := ProjectSettings.globalize_path("res://game/assets/custom/samples/demo_combat_anims.glb")
		if FileAccess.file_exists(sample):
			out.append(sample)
		elif ResourceLoader.exists("res://game/assets/custom/samples/demo_combat_anims.glb"):
			out.append("res://game/assets/custom/samples/demo_combat_anims.glb")
	return out

static func is_vrm0_file(abs_path:String) -> bool:
	if abs_path.begins_with("res://"):
		return false
	if not FileAccess.file_exists(abs_path):
		return false
	var f := FileAccess.open(abs_path,FileAccess.READ)
	if not f or f.get_length() < 28:
		return false
	# glTF binary header: magic(4), version(4), length(4), chunk0_len(4), chunk0_type(4)
	var magic := f.get_32()
	if magic != 0x46546C67:
		return false
	f.seek(12)
	var json_len := mini(f.get_32(),262144)
	var chunk_type := f.get_32()
	if chunk_type != 0x4E4F534A or json_len <= 0:
		return false
	var head := f.get_buffer(json_len).get_string_from_utf8()
	# VRM 0.x stores "VRM" extension (faces +Z); VRM 1.0 stores "VRMC_vrm" (faces -Z)
	return head.find("\"VRMC_vrm\"") == -1 and head.find("\"VRM\"") != -1

static func load_gltf_scene(path:String) -> Node3D:
	if path == "":
		return null
	if path.begins_with("res://") and ResourceLoader.exists(path):
		var packed:PackedScene = load(path)
		if packed:
			return packed.instantiate() as Node3D
	if not FileAccess.file_exists(path):
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(path,state)
	if err != OK:
		# Fallback via buffer load (handles .vrm extension cleanly across all platforms)
		var bytes := FileAccess.get_file_as_bytes(path)
		if bytes.is_empty():
			return null
		state = GLTFState.new()
		err = doc.append_from_buffer(bytes,path.get_base_dir(),state)
	if err != OK:
		return null
	var root := doc.generate_scene(state)
	if root is Node3D:
		return root as Node3D
	if root:
		root.free()
	return null

static func load_audio_file(path:String) -> AudioStream:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var ext := path.get_extension().to_lower()
	if ext == "wav":
		return AudioStreamWAV.load_from_file(path)
	if ext == "ogg":
		return AudioStreamOggVorbis.load_from_file(path)
	if ext == "mp3":
		return AudioStreamMP3.load_from_file(path)
	return null

func summary_counts() -> Dictionary:
	var maps_d:Dictionary = catalog.get("maps",{})
	var weap_d:Dictionary = catalog.get("weapons",{})
	return {
		"heroes":catalog.hero_files.size(),
		"bosses":catalog.bosses.size() + (1 if String(catalog.boss_default) != "" else 0),
		"maps":maps_d.size() + (1 if String(catalog.get("map_default","")) != "" and not maps_d.values().has(catalog.get("map_default","")) else 0),
		"weapons":weap_d.size(),
		"animations":catalog.animations.size(),
		"audio":catalog.audio.size()
	}
