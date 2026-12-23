extends Node

# Visceral AAA Anime Action / Fighting-Game Procedural DSP Synthesizer (100% offline).
# Zero toy sine-beeps or music-box bells: built with sub-bass drops, tanh() saturation,
# metallic FM katana harmonics, taiko war drums, distorted dark brass & creature vocal formants.
const WARNINGS = {"cleave":330,"lance":740,"fall":196,"ring":82,"twin":554,"return":554,"breath":123,"landing":92,"swoop":494,"prism":988,"frost":587,"snow":110}
const CUES = {"strike":98,"perfect":659,"heal":659,"echo":440,"quake":69,"jump":294}
const THEMES = {
	"knight":preload("res://game/sound/sunfall.wav"),
	"dragon":preload("res://game/sound/foundry.wav"),
	"empress":preload("res://game/sound/reflections.wav"),
	"shogun":preload("res://game/sound/sunfall.wav"),
	"archon":preload("res://game/sound/reflections.wav"),
	"storm":preload("res://game/sound/foundry.wav"),
	"construct":preload("res://game/sound/sunfall.wav"),
	"behemoth":preload("res://game/sound/reflections.wav"),
	"kirin":preload("res://game/sound/foundry.wav"),
	"fox":preload("res://game/sound/sunfall.wav"),
	"duelist":preload("res://game/sound/reflections.wav"),
	"titan":preload("res://game/sound/foundry.wav"),
	"sky_wyvern":preload("res://game/sound/foundry.wav"),
	"arachnid":preload("res://game/sound/sunfall.wav"),
	"eldritch":preload("res://game/sound/reflections.wav")
}
const BREATH := {
	"knight":0.40,"dragon":0.52,"empress":0.64,
	"shogun":0.40,"archon":0.64,"storm":0.52,
	"construct":0.40,"behemoth":0.64,"kirin":0.52,
	"fox":0.40,"duelist":0.64,"titan":0.52,
	"sky_wyvern":0.52,"arachnid":0.40,"eldritch":0.64
}
const SHIFT_MAP := {
	"shogun":"knight","construct":"knight","fox":"knight","arachnid":"knight",
	"archon":"empress","behemoth":"empress","duelist":"empress","eldritch":"empress",
	"storm":"dragon","kirin":"dragon","titan":"dragon","sky_wyvern":"dragon"
}
const Mix = preload("res://game/sound/mix.gd")
const AnimeAssets = preload("res://game/art/anime_assets.gd")
const DUCK_SECONDS := 0.18
const IMPACTS := ["parry","break","hurt","totality","finish","block"]
const FADE_SECONDS := 2.0/3.0 # One dotted quarter at 90 BPM.
const VARIANTS := {
	"step_stone": ["step_stone","step_stone_2"],
	"step_snow": ["step_snow","step_snow_2"],
	"wing_flap": ["wing_flap","wing_flap_2"],
	"sheathe_click": ["sheathe_click","sheathe_click_2"],
	"armor_clang": ["armor_clang","armor_clang_2"],
	"hit": ["hit","hit_alt"],
	"parry": ["parry","parry_alt"],
	"block": ["block","block_alt"],
	"hurt": ["hurt","hurt_alt"],
}

var enabled := true:
	set(value):
		enabled = value
		if not enabled: silence()
var music := AudioStreamPlayer.new()
var mix := Mix.new()
var boss := "knight"
var breath := 0.0
var ambient := AudioStreamPlayer.new()
var ui := AudioStreamPlayer.new()
var voice_hero_p := AudioStreamPlayer.new()
var voice_boss_p := AudioStreamPlayer.new()
var voice_hero_cd := 0.0
var voice_boss_cd := 0.0
var score := AudioStreamSynchronized.new()
var duck := 0.0
var cine_duck_db := 0.0
var cine_duck_hold := 0.0
var charge := 0.0
var wings := 0.0
var bgm_surge := 0.0
var fade := 0.0
var p2_pulse_stream:AudioStreamWAV
var has_custom_p2 := false
var voices := []
var bank := {}
var default_bank := {}
var custom_bgm := {}
var custom_bgm_p2 := {}
var custom_bgm_paths := {}
var custom_bgm_p2_paths := {}
var custom_audio_loaded:Array[String] = []
var default_ambient:AudioStream
var default_wings:AudioStream
var assets = null
var index := 0
var variant_seq := {}
var rng := RandomNumberGenerator.new()

func _ready():
	p2_pulse_stream = synth_phase2_pulse()
	score.stream_count = 3
	score.set_sync_stream(0,THEMES.knight)
	score.set_sync_stream(1,preload("res://game/sound/wings.wav"))
	score.set_sync_stream(2,p2_pulse_stream)
	score.set_sync_stream_volume(2,-80.0)
	music.stream = score
	music.bus = &"Music"
	ambient.stream = preload("res://game/sound/wind.wav")
	ambient.bus = &"Ambient"
	ui.bus = &"UI"
	var voice_bus := &"Voice" if AudioServer.get_bus_index(&"Voice") >= 0 else &"UI"
	voice_hero_p.bus = voice_bus
	voice_boss_p.bus = voice_bus
	mix_layers()
	for player in [music,ambient,ui,voice_hero_p,voice_boss_p]: add_child(player)
	rng.seed = 402
	for i in 16:
		var v := AudioStreamPlayer.new()
		v.bus = &"Combat"
		add_child(v)
		voices.append(v)
	for freq in [69,98,147,220,294,440,659,880]:
		bank[freq] = tone(freq)
	for move in WARNINGS:
		bank[move] = tone(WARNINGS[move],move)
	bank["ui"] = synth_ui_click()
	ui.stream = bank.ui
	for id in IMPACTS: bank[id] = impact(id)
	bank.knight = cadence([147,220,294])
	bank.dragon = cadence([110,165,220])
	bank.empress = cadence([196,294,392])
	bank.comet_0 = impact("tech_slash")
	bank.comet_1 = impact("tech_slash_fast")
	bank.tide_0 = impact("tech_boom")
	bank.tide_1 = impact("tech_boom_hi")
	for id in ["dash","slash","hit","glass","quench","shift_knight","shift_dragon","shift_empress"]:
		bank[id] = impact(id)
	var ext_audio:Dictionary = assets.catalog.get("audio",{}) if assets != null else {}
	bank["voice_hero"] = impact("voice_hero")
	bank["voice_boss"] = impact("voice_boss")
	bank["roar_dragon"] = bank["voice_boss"] if ext_audio.has("roar_dragon") else synth_creature("dragon")
	bank["screech_spider"] = bank["voice_boss"] if ext_audio.has("screech_spider") else synth_creature("spider")
	bank["drone_eldritch"] = bank["voice_boss"] if ext_audio.has("drone_eldritch") else synth_creature("eldritch")
	# Weapon-specific real steel/polearm/chakram acoustics (skip synth if external WAV will overwrite!)
	bank["sword_light"] = bank["slash"] if ext_audio.has("sword_light") else synth_weapon("sword_light")
	bank["sword_heavy"] = bank["slash"] if ext_audio.has("sword_heavy") else synth_weapon("sword_heavy")
	bank["sword_twin"] = bank["slash"] if ext_audio.has("sword_twin") else synth_weapon("sword_twin")
	bank["weapon_greatsword"] = bank["slash"] if ext_audio.has("weapon_greatsword") else synth_weapon("sword_heavy")
	bank["weapon_pole"] = bank["slash"] if ext_audio.has("weapon_pole") else synth_weapon("pole")
	bank["weapon_chakram"] = bank["slash"] if ext_audio.has("weapon_chakram") else synth_weapon("chakram")
	bank["finisher_impact"] = bank["finish"]
	# 9 Dedicated Elemental Skill Audio Banks + Conqueror's Haki Clash (skip heavy synth when WAV exists!)
	for elem in ["water","fire","lightning","ice","wind","earth","light","void","nature"]:
		var ek:String = "elem_" + String(elem)
		bank[ek] = bank["hit"] if ext_audio.has(ek) else synth_element(elem)
	bank["haki_clash"] = bank["break"] if ext_audio.has("haki_clash") else synth_haki_clash()
	bank["pillar_crack"] = bank["break"]
	bank["pillar_break"] = bank["elem_earth"]
	bank["swap"] = bank["elem_wind"]
	bank["reaction"] = bank["elem_lightning"]
	bank["rank_up"] = cadence([294,440,587])
	bank["card_pick"] = cadence([220,330,440])
	bank["shutter"] = bank["ui"]
	# Wave-15A / 16B Foley & tactile steel acoustics (skip synth when real CC0 .ogg exists!)
	bank["step_stone"] = bank["ui"] if ext_audio.has("step_stone") else synth_foley("step_stone")
	bank["step_water"] = bank["ui"] if ext_audio.has("step_water") else synth_foley("step_water")
	bank["step_snow"] = bank["ui"] if ext_audio.has("step_snow") else synth_foley("step_snow")
	bank["wing_flap"] = bank["dash"] if ext_audio.has("wing_flap") else synth_foley("wing_flap")
	bank["sheathe_click"] = bank["ui"] if ext_audio.has("sheathe_click") else synth_foley("sheathe_click")
	bank["armor_clang"] = bank["block"] if ext_audio.has("armor_clang") else synth_foley("armor_clang")
	bank["slash_draw"] = bank["sheathe_click"]
	# Upgrade default "slash" itself when no external slash WAV is provided
	if not ext_audio.has("slash"):
		bank["slash"] = synth_weapon("sword_light")
	default_bank = bank.duplicate()
	default_ambient = ambient.stream
	default_wings = score.get_sync_stream(1)
	reload_custom_audio()

func _load_bgm_stream(path:String) -> AudioStream:
	var stream := AnimeAssets.load_audio_file(path)
	if not stream: return null
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var bytes_per_frame := (2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1) * (2 if wav.stereo else 1)
		wav.loop_end = int(wav.data.size() / maxi(1,bytes_per_frame))
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	return stream

func _get_bgm(key:String,is_p2:bool) -> AudioStream:
	var cache:Dictionary = custom_bgm_p2 if is_p2 else custom_bgm
	var paths:Dictionary = custom_bgm_p2_paths if is_p2 else custom_bgm_paths
	if cache.has(key):
		return cache[key]
	if paths.has(key):
		var st := _load_bgm_stream(String(paths[key]))
		if st:
			cache[key] = st
			return st
	return null

func reload_custom_audio() -> int:
	bank = default_bank.duplicate()
	custom_bgm.clear()
	custom_bgm_p2.clear()
	custom_bgm_paths.clear()
	custom_bgm_p2_paths.clear()
	custom_audio_loaded.clear()
	ambient.stream = default_ambient
	if default_wings and score.get_sync_stream(1) != default_wings:
		score.set_sync_stream(1,default_wings)
	if assets == null:
		return 0
	var audio_map:Dictionary = assets.catalog.get("audio",{})
	if audio_map.is_empty():
		return 0
	for key_raw in audio_map:
		var key := String(key_raw)
		var apath := String(audio_map[key_raw])
		if key == "bgm_phase2" or (key.begins_with("bgm_") and key.ends_with("_p2")):
			var b_k := "default" if key == "bgm_phase2" else key.substr(4,key.length() - 7)
			custom_bgm_p2_paths[b_k] = apath
			custom_audio_loaded.append(key)
			continue
		elif key.begins_with("bgm_"):
			custom_bgm_paths[key.substr(4)] = apath
			custom_audio_loaded.append(key)
			continue
		var stream := AnimeAssets.load_audio_file(apath)
		if not stream: continue
		if key == "ambient":
			ambient.stream = stream
			custom_audio_loaded.append(key)
		else:
			bank[key] = stream
			custom_audio_loaded.append(key)
	if audio_map.has("slash") and not audio_map.has("sword_light") and bank.has("slash"):
		bank["sword_light"] = bank["slash"]
	if bank.has("ui"):
		ui.stream = bank.ui
	var def_p1 := _get_bgm("default",false)
	var def_p2 := _get_bgm("default",true)
	if def_p1 and score.get_sync_stream(0) != def_p1:
		score.set_sync_stream(0,def_p1)
	if def_p2 and score.get_sync_stream(1) != def_p2:
		score.set_sync_stream(1,def_p2)
	return custom_audio_loaded.size()

func make_wav(samples:PackedFloat32Array,rate:=22050) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = rate
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var raw := PackedByteArray()
	raw.resize(samples.size()*2)
	for i in samples.size():
		var s := tanh(samples[i]*1.15)
		raw.encode_s16(i*2,int(clampf(s*27500.0,-32767.0,32767.0)))
	wav.data = raw
	return wav

func synth_ui_click() -> AudioStreamWAV:
	# Sleek tactical steel-glass UI latch (no childish bell ding!)
	var n := 3200
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in n:
		var t := float(i)/22050.0
		var click := rng.randf_range(-1.0,1.0)*exp(-140.0*t)*0.55
		var body := sin(TAU*(520.0*exp(-22.0*t)+190.0)*t)*exp(-48.0*t)*0.42
		var sheen := sin(TAU*2140.0*t)*exp(-65.0*t)*0.18
		buf[i] = (click+body+sheen)*minf(1.0,t*2400.0)
	return make_wav(buf)

func cadence(notes:Array,spacing:=0.11) -> AudioStreamWAV:
	# Epic Dark-Brass Power Chord + Japanese Taiko War Drum (replaces toy music-box bells!)
	var n := 19000
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in n:
		var t := float(i)/22050.0
		var x := 0.0
		# Deep taiko boom on beat 0
		var taiko_f := 48.0+86.0*exp(-28.0*t)
		x += sin(TAU*taiko_f*t)*exp(-6.5*t)*0.68
		x += rng.randf_range(-1.0,1.0)*exp(-75.0*t)*0.32
		# Rich dark sawtooth-brass chord swell
		for j in notes.size():
			var tj := t-spacing*float(j)*0.55
			if tj<=0.0: continue
			var f:float = float(notes[j])*0.5
			var env := smoothstep(0.0,0.025,tj)*exp(-3.4*tj)
			var brass := sin(TAU*f*tj)+0.52*sin(TAU*f*2.0*tj)+0.28*sin(TAU*f*3.0*tj)+0.16*sin(TAU*f*4.0*tj)
			x += brass*env*0.24
		buf[i] = x*(1.0-smoothstep(0.74,0.86,t))
	return make_wav(buf)

func synth_creature(kind:String) -> AudioStreamWAV:
	# Authentic monstrous vocalizations: Flying Dragon Roar, Giant Spider Chitin Screech, Eldritch Void Horn!
	var n := 18500
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	var bp := 0.0
	for i in n:
		var t := float(i)/22050.0
		var noise := rng.randf_range(-1.0,1.0)
		var env := smoothstep(0.0,0.04,t)*(1.0-smoothstep(0.58,0.83,t))
		var x := 0.0
		if kind=="dragon":
			var f0 := lerpf(118.0,56.0,clampf(t*1.25,0.0,1.0))+14.0*sin(TAU*26.0*t)
			var growl := sin(TAU*f0*t+1.8*sin(TAU*f0*1.48*t))+0.45*sin(TAU*f0*2.96*t)
			lp += (noise-lp)*0.16
			x = (growl*0.62+lp*0.72)*env*1.15
		elif kind=="spider":
			var chitter := 0.5+0.5*sin(TAU*(42.0-18.0*t)*t)
			var shriek_f := lerpf(1680.0,940.0,t)+220.0*sin(TAU*34.0*t)
			var mod := sin(TAU*shriek_f*t+2.4*sin(TAU*310.0*t))
			lp += (noise-lp)*0.32
			bp += (lp-bp)*0.12
			x = (mod*0.42+(lp-bp)*0.85)*chitter*env*1.12
		else:
			# Eldritch tritone abyssal sub-horn + eerie void phasing
			var f1 := 58.0+3.5*sin(TAU*2.8*t)
			var f2 := 82.0-4.0*cos(TAU*3.3*t)
			var horn := tanh((sin(TAU*f1*t)+0.85*sin(TAU*f2*t)+0.4*sin(TAU*f1*3.0*t))*1.9)
			var eerie := sin(TAU*(420.0+190.0*sin(TAU*5.5*t))*t)*0.22
			x = (horn*0.68+eerie+noise*0.14)*env
		buf[i] = x
	return make_wav(buf)

func synth_phase2_pulse() -> AudioStreamWAV:
	# Wave-10A (perf-tuned): 2-bar 90 BPM Phase-II Taiko & Bass Tension Layer at 16 kHz (~2.8x faster startup)
	var rate := 16000
	var dur := 8.0 * (60.0 / 90.0) # 5.3333s exact 2 bars at 90 BPM
	var n := int(round(float(rate) * dur))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var beat_s := 60.0 / 90.0
	for i in n:
		var t := float(i) / float(rate)
		var beat_f := fmod(t / beat_s, 8.0)
		var bi := int(floor(beat_f))
		var tb := (beat_f - float(bi)) * beat_s
		var sub_f := fmod(t / (beat_s * 0.5), 1.0) * (beat_s * 0.5)
		var x := 0.0
		if bi % 4 == 0 or bi % 4 == 2 or bi == 6 or bi == 7:
			var f_tk := 52.0 + 78.0 * exp(-28.0 * tb)
			x += sin(TAU * f_tk * tb) * exp(-7.2 * tb) * (0.48 if bi % 4 == 0 else 0.34)
		var root_hz := 73.42 if bi < 4 else (65.41 if bi < 6 else 55.0)
		x += tanh((sin(TAU * root_hz * sub_f) + 0.45 * sin(TAU * root_hz * 2.0 * sub_f)) * 1.45) * exp(-9.5 * sub_f) * 0.22
		if sub_f < 0.06:
			x += sin(TAU * 1380.0 * sub_f) * exp(-85.0 * sub_f) * 0.06
		buf[i] = x
	var wav := make_wav(buf,rate)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n
	return wav

func trigger_bgm_intensity(dur:=1.4):
	bgm_surge = maxf(bgm_surge,clampf(dur,0.2,3.0))
	mix_layers()

func _exit_tree():
	silence()
	for v in voices:
		v.stream = null
	ui.stream = null
	music.stream = null
	ambient.stream = null
	# Luồng âm thanh có thể còn trộn bản nhạc này: chỉ nhả tham chiếu, đừng tháo từng lớp ra.
	score = null
	p2_pulse_stream = null
	default_ambient = null
	default_wings = null
	bank.clear()
	default_bank.clear()
	custom_bgm.clear()
	custom_bgm_p2.clear()
	custom_bgm_paths.clear()
	custom_bgm_p2_paths.clear()

func silence():
	for v in voices: v.stop()
	ui.stop()
	voice_hero_p.stop()
	voice_boss_p.stop()
	voice_hero_cd = 0.0
	voice_boss_cd = 0.0
	music.stop()
	ambient.stop()
	duck = 0
	charge = 0
	wings = 0
	bgm_surge = 0.0
	fade = 0
	breath = 0
	variant_seq.clear()
	music.pitch_scale = 1.0

func _bgm_theme_key(encounter:String) -> String:
	if encounter in ["shogun","fox","duelist"]: return "crimson"
	if encounter in ["kirin","sky_wyvern","storm","dragon"]: return "storm"
	if encounter in ["eldritch","empress","behemoth","archon","arachnid","titan","construct"]: return "void"
	return "default"

func transition(mode:String,restart:bool,winner:="",encounter:="knight"):
	if restart:
		silence()
		boss = encounter
		var tk := _bgm_theme_key(boss)
		var want_p1:AudioStream = _get_bgm(boss,false)
		if not want_p1: want_p1 = _get_bgm(tk,false)
		if not want_p1: want_p1 = _get_bgm("default",false)
		if not want_p1: want_p1 = THEMES[boss]
		if score.get_sync_stream(0) != want_p1:
			score.set_sync_stream(0,want_p1)
		var want_p2:AudioStream = _get_bgm(boss,true)
		if not want_p2: want_p2 = _get_bgm(tk,true)
		if not want_p2: want_p2 = _get_bgm("default",true)
		has_custom_p2 = want_p2 != null
		if not want_p2: want_p2 = default_wings
		if want_p2 and score.get_sync_stream(1) != want_p2:
			score.set_sync_stream(1,want_p2)
	if not enabled: return
	if mode=="play":
		music.stream_paused = false
		ambient.stream_paused = false
		if not music.playing:
			mix_layers()
			music.play()
			ambient.play()
	elif mode=="pause":
		music.stream_paused = true
		ambient.stream_paused = true
		for v in voices: v.stop()
	elif mode in ["title","result"]:
		silence()
	if mode in ["pause","title","result"]:
		var win_key:String = SHIFT_MAP.get(winner,winner)
		ui.stream = bank[win_key] if (win_key!="" and bank.has(win_key)) else bank.ui
		ui.play()

func duck_bgm(db_drop:=-7.5,hold_s:=0.85):
	# Phase 6C: Smooth Cinematic Audio Ducking for Parry Clash, Ult [Q], Phase II Roar & Victory Finisher!
	cine_duck_db = minf(cine_duck_db,clampf(db_drop,-16.0,0.0))
	cine_duck_hold = maxf(cine_duck_hold,clampf(hold_s,0.08,3.0))
	mix_layers()

func mix_layers():
	var drop := 4.0*maxf(charge,minf(1.0,duck/0.05))+fade-cine_duck_db
	var elapsed:float = BREATH[boss]-breath
	var space := smoothstep(0.0,0.08,elapsed)*smoothstep(0.0,0.22,breath)
	music.volume_db = -6.0-drop-13.0*space+mix.gain(Mix.MUSIC)
	ambient.volume_db = -12.0-drop-6.0*space+mix.gain(Mix.AMBIENT)
	ui.volume_db = -11.0+mix.gain(Mix.UI)
	score.set_sync_stream_volume(1,linear_to_db(maxf(0.0001,wings)))
	var surge_w := clampf(bgm_surge * 0.55,0.0,1.0)
	var pulse_lv := clampf(wings * (0.55 if not has_custom_p2 else 0.34) + surge_w * 0.25,0.0,0.72)
	score.set_sync_stream_volume(2,-80.0 if pulse_lv <= 0.002 else linear_to_db(maxf(0.0001,pulse_lv)))
	var p_target := lerpf(1.0,1.038,clampf(wings * 0.82 + surge_w * 0.28,0.0,1.0)) if fade < 2.0 else 1.0
	music.pitch_scale = p_target

func advance(phase:int,dt:float,ultimate_age:=0,victory:=0.0):
	if voice_hero_cd > 0.0: voice_hero_cd = maxf(0.0,voice_hero_cd - dt)
	if voice_boss_cd > 0.0: voice_boss_cd = maxf(0.0,voice_boss_cd - dt)
	if not enabled or not music.playing or music.stream_paused: return
	var target := 1.0 if phase==2 else 0.0
	var pull := smoothstep(0,7,ultimate_age)*(1.0-smoothstep(18,35,ultimate_age))
	var resolve := 48.0*smoothstep(0.06,0.96,victory)
	if duck<=0.0 and cine_duck_hold<=0.0 and cine_duck_db>=0.0 and breath<=0.0 and bgm_surge<=0.0 and wings==target and charge==pull and fade==resolve: return
	fade = resolve
	charge = pull
	duck = maxf(0.0,duck-dt)
	bgm_surge = maxf(0.0,bgm_surge-dt)
	if cine_duck_hold > 0.0:
		cine_duck_hold = maxf(0.0,cine_duck_hold-dt)
	elif cine_duck_db < 0.0:
		cine_duck_db = move_toward(cine_duck_db,0.0,dt * 12.0)
	breath = maxf(0.0,breath-dt)
	wings = move_toward(wings,target,dt/FADE_SECONDS)
	mix_layers()

func sub_drop(f_start:float,f_end:float,k_drop:float,decay:float,t:float) -> float:
	# Integrated exponential pitch-drop sine wave (authentic cinematic bass punch!)
	var ph := TAU*(f_end*t+(f_start-f_end)*(1.0-exp(-k_drop*t))/k_drop)
	return sin(ph)*exp(-decay*t)

func impact(id:String) -> AudioStreamWAV:
	var rate := 22050
	var dur := 0.72 if id in ["totality","finish","break","shift_knight","shift_dragon","shift_empress","tech_boom","tech_boom_hi"] else 0.48
	var n := int(float(rate)*dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var air := 0.0
	var body := 0.0
	var hiss := 0.0
	for i in n:
		var t := float(i)/float(rate)
		var noise := rng.randf_range(-1.0,1.0)
		var x := 0.0
		match id:
			"dash":
				# Crisp high-velocity sonic flash-step air-burst
				air += (noise-air)*0.22
				body += (air-body)*0.06
				var whoosh := (air-body)*minf(1.0,t*42.0)*exp(-14.0*t)*2.6
				var punch := sub_drop(160.0,52.0,38.0,22.0,t)*0.55
				x = whoosh+punch
			"slash","tech_slash","tech_slash_fast":
				# Authentic singing steel katana/sword cut: metallic modal steel ring + razor air-slice!
				var spd := 36.0 if id=="tech_slash_fast" else (24.0 if id=="tech_slash" else 30.0)
				air += (noise-air)*(0.20+0.32*minf(1.0,spd*t))
				body += (air-body)*0.055
				hiss = noise-air
				var air_cut := (air-body)*smoothstep(0.0,0.022,t)*exp(-14.5*t)*2.6
				var ring_e := exp(-12.0*t)
				var s_f := 2180.0 if id=="tech_slash_fast" else (1640.0 if id=="tech_slash" else 1920.0)
				# Inharmonic forged-steel blade partials (1.0, 1.61, 2.49) -> real drawn-sword "SHING!"
				var steel := (sin(TAU*s_f*t+0.8*sin(TAU*s_f*1.61*t))+0.62*sin(TAU*s_f*1.61*t)+0.38*sin(TAU*s_f*2.49*t))*ring_e*0.36
				var edge_hiss := hiss*smoothstep(0.0,0.014,t)*exp(-32.0*t)*0.72
				x = air_cut+steel+edge_hiss+(sub_drop(128.0,46.0,32.0,16.0,t)*0.42 if id!="slash" else 0.0)
			"hit":
				# Visceral AAA Fighting-Game Impact: heavy sub-punch + saturated armor crunch + steel bite!
				var sub := sub_drop(148.0,44.0,42.0,14.5,t)*0.95
				var crunch := tanh((noise*exp(-38.0*t)+sub*0.7)*2.6)*0.72
				var bite := (sin(TAU*1420.0*t+1.6*sin(TAU*2180.0*t))+0.4*noise)*exp(-30.0*t)*0.38
				x = sub*0.65+crunch*0.62+bite
			"tech_boom","tech_boom_hi":
				# Seismic Anime Skill Detonation: sub-drop + explosive thunder + crystalline shimmer!
				var base_f := 135.0 if id=="tech_boom_hi" else 108.0
				var sub := sub_drop(base_f,30.0,18.0,5.2,t)*1.15
				air += (noise-air)*0.24
				var blast := tanh((air*exp(-9.5*t)*1.8+sub)*1.9)*0.82
				var shimmer := sin(TAU*(1180.0 if id=="tech_boom_hi" else 840.0)*t+1.9*sin(TAU*1790.0*t))*exp(-9.0*t)*0.28
				x = blast+shimmer
			"parry":
				# Iconic Sekiro / WuWa Steel-on-Steel Deflect CLANG!
				var sub := sub_drop(185.0,58.0,48.0,18.0,t)*0.68
				var fm := sin(TAU*1140.0*t+2.2*sin(TAU*1795.0*t)*exp(-14.0*t))*0.42*exp(-7.2*t)
				var ring2 := (sin(TAU*2640.0*t)+0.65*sin(TAU*3890.0*t))*0.28*exp(-11.5*t)
				var crack := noise*exp(-88.0*t)*0.75
				x = sub+fm+ring2+crack
			"break":
				# Armor Shatter Implosion + cascading steel plate cracks!
				var sub := sub_drop(115.0,28.0,16.0,5.0,t)*1.10
				var crack := 0.0
				for j in 5:
					var tj := t-0.028*float(j)
					if tj>=0.0:
						var hz := 980.0+415.0*float(j)+63.0*float(j*j)
						crack += (sin(TAU*hz*tj+1.5*sin(TAU*hz*1.37*tj))+noise*0.65)*exp(-24.0*tj)*0.28
				x = tanh((sub+crack)*1.4)
			"hurt":
				# Heavy visceral damage thud (deep chest hit + bone crunch)
				var sub := sub_drop(96.0,32.0,28.0,10.5,t)*1.15
				air += (noise-air)*0.18
				x = tanh((sub+air*exp(-24.0*t)*1.1)*1.85)
			"block":
				# Dense iron-guard clank
				var sub := sub_drop(220.0,74.0,36.0,16.0,t)*0.72
				var iron := sin(TAU*640.0*t+1.4*sin(TAU*1020.0*t))*exp(-20.0*t)*0.45
				x = sub+iron+noise*exp(-65.0*t)*0.38
			"glass":
				# Sharp crystalline shatter bursts
				for j in 6:
					var tj := t-0.016*float(j)
					if tj>=0.0:
						var hz := 1520.0+360.0*float(j)+55.0*float(j*j)
						x += (sin(TAU*hz*tj)+noise*0.48)*0.34*exp(-19.0*tj)
			"quench":
				# Pressurized steam hiss + low cooling resonance
				air += (noise-air)*0.22
				body += (air-body)*0.04
				x = (air-body)*smoothstep(0.0,0.03,t)*exp(-6.5*t)*2.2+sub_drop(180.0,95.0,12.0,9.0,t)*0.35
			"shift_knight","shift_dragon","shift_empress":
				# Dark Boss Phase-II Awakening Bass-Horn + War-Gong Shockwave!
				var root_f := 65.4 if id=="shift_dragon" else (82.4 if id=="shift_knight" else 98.0)
				var sub := sub_drop(root_f*2.2,root_f*0.55,10.0,3.8,t)*0.95
				var brass := tanh((sin(TAU*root_f*t)+0.6*sin(TAU*root_f*1.5*t)+0.4*sin(TAU*root_f*3.0*t))*1.6)*exp(-3.6*t)*0.55
				var gong := sin(TAU*root_f*5.13*t+1.6*sin(TAU*root_f*2.71*t))*exp(-6.5*t)*0.26
				x = sub+brass+gong+noise*exp(-14.0*t)*0.24
			"totality","finish":
				# Signature Anime Ultimate Bass-Drop (Za Warudo / HSR / WuWa impact cannon!)
				var sub := sub_drop(165.0 if id=="totality" else 135.0,26.0,15.0,3.4,t)*1.25
				var brass := tanh((sin(TAU*73.4*t)+0.7*sin(TAU*110.0*t)+0.45*sin(TAU*146.8*t))*2.0)*smoothstep(0.015,0.06,t)*exp(-3.2*t)*0.58
				var steel := sin(TAU*1580.0*t+2.1*sin(TAU*2390.0*t))*exp(-9.5*t)*0.34
				air += (noise-air)*0.28
				x = tanh((sub+brass+steel+air*exp(-7.5*t)*0.95)*1.25)
			"voice_hero":
				# Fierce anime kiai steel-unsheathe + taiko whip accent (zero music-box!)
				var taiko := sub_drop(132.0,54.0,30.0,14.0,t)*0.68
				var shing := sin(TAU*lerpf(2100.0,3400.0,clampf(t*4.0,0.0,1.0))*t)*exp(-14.0*t)*0.32
				air += (noise-air)*0.26
				x = taiko+shing+air*exp(-22.0*t)*0.55
			"voice_boss":
				# Ominous dark-brass boss intimidation horn!
				var f0 := 62.0
				var horn := tanh((sin(TAU*f0*t)+0.75*sin(TAU*f0*1.498*t)+0.45*sin(TAU*f0*2.0*t))*2.1)
				x = horn*smoothstep(0.0,0.04,t)*exp(-4.8*t)*0.82+noise*exp(-18.0*t)*0.18
		var env := minf(1.0,t*1600.0)*(1.0-smoothstep(dur-0.05,dur,t))
		buf[i] = x*env
	return make_wav(buf,rate)

func synth_weapon(kind:String) -> AudioStreamWAV:
	# Fallback Forged-Steel Katana / Greatsword / Twin / Polearm / Chakram Acoustics (44.1 kHz; skipped if WAV exists)
	var rate := 44100
	var dur := 0.46 if kind=="sword_heavy" else 0.36
	var n := int(float(rate)*dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	var bp := 0.0
	var ph1 := 0.0
	var ph2 := 0.0
	for i in n:
		var t := float(i)/float(rate)
		var dt := 1.0/float(rate)
		var noise := rng.randf_range(-1.0,1.0)
		var x := 0.0
		match kind:
			"sword_light":
				# Razor-sharp anime katana "SHIIIING-ZWOOSH!" — high-band air slice + tempered steel ring!
				var sweep_f := lerpf(5800.0,1950.0,clampf(t*4.5,0.0,1.0))
				ph1 += TAU*sweep_f*dt
				lp += (noise-lp)*(0.18+0.36*sin(minf(PI,t*11.0)))
				bp += (lp-bp)*0.07
				var air_cut := (lp-bp)*smoothstep(0.0,0.016,t)*exp(-13.5*t)*2.9
				# Unmistakable forged katana steel partials (2920 / 4740 / 7180 / 9420 Hz)
				var st_env := smoothstep(0.0,0.004,t)*exp(-10.5*t)
				var steel := (sin(TAU*2920.0*t+0.45*sin(TAU*4740.0*t))+0.72*sin(TAU*4740.0*t)+0.48*sin(TAU*7180.0*t)+0.28*sin(TAU*9420.0*t))*st_env*0.36
				var whistle := sin(ph1)*smoothstep(0.0,0.012,t)*exp(-16.0*t)*0.24
				var draw_hiss := (noise-lp)*exp(-28.0*t)*0.72
				x = air_cut+steel+whistle+draw_hiss
			"sword_heavy":
				# Heavy Greatsword / Scythe broad-blade cleave ("VWWOOOM-KRANG!")
				var sweep_f := lerpf(2800.0,780.0,clampf(t*3.2,0.0,1.0))
				ph1 += TAU*sweep_f*dt
				lp += (noise-lp)*(0.09+0.20*sin(minf(PI,t*7.5)))
				bp += (lp-bp)*0.035
				var cleave := (lp-bp)*smoothstep(0.0,0.025,t)*exp(-8.5*t)*3.4
				var heavy_steel := (sin(TAU*1380.0*t+0.9*sin(TAU*2240.0*t))+0.65*sin(TAU*2980.0*t)+0.42*sin(TAU*4620.0*t))*exp(-8.8*t)*0.42
				var blade_whir := sin(ph1)*exp(-10.5*t)*0.22
				var weight := sub_drop(138.0,38.0,20.0,9.5,t)*0.78
				x = cleave+heavy_steel+blade_whir+weight
			"sword_twin":
				# Twin crisscrossing steel blades ("SHING-SHING!")
				lp += (noise-lp)*0.26
				bp += (lp-bp)*0.08
				var s1 := (sin(TAU*3180.0*t)+0.68*sin(TAU*5120.0*t)+0.4*sin(TAU*7800.0*t))*exp(-18.0*t)*0.42
				var t2 := t-0.072
				var s2 := ((sin(TAU*3720.0*t2)+0.68*sin(TAU*5940.0*t2)+0.4*sin(TAU*8950.0*t2))*exp(-18.0*t2)*0.46) if t2>0.0 else 0.0
				var air_s := (lp-bp)*exp(-13.5*t)*2.6
				x = air_s+s1+s2
			"pole":
				# Piercing Spear / Staff whip Doppler ("FWWIP-TING!")
				var wf := lerpf(920.0,3100.0,sin(minf(PI,t*10.5)))
				ph1 += TAU*wf*dt
				lp += (noise-lp)*(0.16+0.28*sin(minf(PI,t*12.0)))
				bp += (lp-bp)*0.06
				var whip := (lp-bp)*smoothstep(0.0,0.015,t)*exp(-12.0*t)*3.2
				var whistle := sin(ph1)*exp(-13.5*t)*0.32
				var tip_ring := (sin(TAU*3480.0*t)+0.55*sin(TAU*5640.0*t))*exp(-22.0*t)*0.30
				var thwack := sub_drop(185.0,64.0,32.0,16.0,t)*0.48
				x = whip+whistle+tip_ring+thwack
			_:
				# Spinning bladed Astral Chakram ("ZING-ZING-ZING!")
				var mod_f := 24.0+32.0*exp(-5.5*t)
				ph2 += TAU*mod_f*dt
				var pulse := 0.5+0.5*sin(ph2)
				lp += (noise-lp)*0.28
				var blade_r := (sin(TAU*2450.0*t)+0.65*sin(TAU*4120.0*t)+0.45*sin(TAU*6350.0*t))*pulse*exp(-8.5*t)*0.46
				x = blade_r+(noise-lp)*pulse*exp(-10.0*t)*0.68
		var env := minf(1.0,t*2400.0)*(1.0-smoothstep(dur-0.035,dur,t))
		buf[i] = x*env
	return make_wav(buf,rate)

func synth_element(elem:String) -> AudioStreamWAV:
	# Fallback Physical-Modeled Elemental SFX (44.1 kHz; skipped if WAV exists)
	var rate := 44100
	var dur := 0.88
	var n := int(float(rate)*dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp1 := 0.0
	var lp2 := 0.0
	var bp := 0.0
	var ph := 0.0
	var ph2 := 0.0
	for i in n:
		var t := float(i)/float(rate)
		var dt := 1.0/float(rate)
		var noise := rng.randf_range(-1.0,1.0)
		var x := 0.0
		match elem:
			"water":
				# Unmistakable Crashing Ocean Splash + Bubbling Gurgle + Liquid Froth (zero dry bass boom!)
				var surf_cut := 0.06+0.26*sin(minf(PI,t*3.8))
				lp1 += (noise-lp1)*surf_cut
				lp2 += (lp1-lp2)*0.025
				var splash := (lp1-lp2)*smoothstep(0.0,0.035,t)*exp(-2.6*t)*3.2
				var froth := (noise-lp1)*smoothstep(0.0,0.02,t)*exp(-4.5*t)*0.75
				var bub := 0.0
				for b in 7:
					var period := 0.095+float(b)*0.019
					var tb := fposmod(t+float(b)*0.041,period)
					var bf := (380.0+float(b)*155.0)*exp(tb*16.0)
					if bf<3600.0:
						bub += sin(TAU*bf*tb)*exp(-52.0*tb)*0.30
				x = splash+froth+bub*exp(-1.6*t)
			"fire":
				# Roaring Flamethrower Ignition ("FWOOOOSH!") + Dense Crisp Ember Crackle Pops!
				lp1 += (noise-lp1)*(0.06+0.12*smoothstep(0.0,0.18,t))
				lp2 += (noise-lp2)*0.48
				var flicker := 1.0+0.42*sin(TAU*13.5*t)+0.25*sin(TAU*23.0*t)
				var whoosh := lp1*smoothstep(0.0,0.045,t)*exp(-2.3*t)*3.0*flicker
				var pop := (noise-lp2)*(2.2 if absf(noise)>0.89 else 0.08)*exp(-2.2*t)
				var ignite := sub_drop(142.0,36.0,14.0,4.5,t)*0.92
				x = tanh((whoosh+pop+ignite)*1.32)
			"lightning":
				# High-Voltage 120Hz Tesla Arc Buzz + 5 Stinging Jagged Electric Whip Cracks + Thunder!
				lp1 += (noise-lp1)*0.06
				var buzz_saw := (fposmod(t*120.0,1.0)*2.0-1.0)*0.55+(fposmod(t*240.0,1.0)*2.0-1.0)*0.35
				var zap := 0.0
				for z in 5:
					var tz := t-float(z)*0.068
					if tz>0.0 and tz<0.06:
						var zf := 2400.0+1800.0*sin(TAU*95.0*tz)
						zap += (sin(TAU*zf*tz)+(noise-lp1)*1.4)*exp(-48.0*tz)*0.72
				var thunder := (sub_drop(175.0,26.0,20.0,3.8,maxf(0.0,t-0.06))+lp1*exp(-2.1*t)*2.1)*0.85
				x = tanh((buzz_saw*exp(-6.5*t)*0.72+zap+thunder)*1.42)
			"ice":
				# Sub-Zero Freezing Crystal Shimmer + Brittle Glacier Crack + Tinkling Shattering Ice Splinters!
				lp1 += (noise-lp1)*0.22
				var chill := (noise-lp1)*smoothstep(0.0,0.02,t)*exp(-4.2*t)*0.95
				var crystals := 0.0
				for k in 9:
					var tk := t-float(k)*0.036
					if tk>0.0:
						var cf := 2850.0+float(k)*610.0+float((k*k)%5)*290.0
						crystals += (sin(TAU*cf*tk)+0.55*sin(TAU*cf*1.47*tk))*exp(-11.5*tk)*0.26
				var crack := (noise*exp(-95.0*t)+sin(TAU*1950.0*t)*exp(-35.0*t))*0.65
				x = chill+crystals+crack
			"wind":
				# Howling Dual-Formant Tornado Cyclone Whistle + Supersonic Air-Razor Cuts!
				var wf1 := 520.0+1450.0*sin(minf(PI,t*3.6))+320.0*sin(TAU*4.2*t)
				var wf2 := 980.0+1120.0*cos(minf(PI,t*3.2))
				ph += TAU*wf1*dt
				ph2 += TAU*wf2*dt
				var howl := (sin(ph)*0.42+sin(ph2)*0.24)*smoothstep(0.0,0.04,t)*exp(-2.8*t)
				lp1 += (noise-lp1)*(0.12+0.26*sin(minf(PI,t*3.9)))
				bp += (lp1-bp)*0.055
				var gale := (lp1-bp)*smoothstep(0.0,0.03,t)*exp(-2.5*t)*3.6
				var razor := (sin(TAU*3400.0*t)*exp(-18.0*t)+(sin(TAU*4100.0*maxf(0.0,t-0.14))*exp(-18.0*maxf(0.0,t-0.14)) if t>0.14 else 0.0))*0.28
				x = gale+howl+razor
			"earth":
				# Deep Tectonic Granite Earthquake + 8 Cascading Tumbling Boulder/Rock Crushes!
				lp1 += (noise-lp1)*0.045
				var quake := sub_drop(88.0,22.0,10.0,2.8,t)*1.25+lp1*exp(-2.0*t)*2.5
				var rocks := 0.0
				for r in 8:
					var tr := t-float(r)*0.062
					if tr>0.0:
						var rf := 165.0+float(r%4)*78.0
						rocks += (noise*0.72+sin(TAU*rf*tr)*0.65)*exp(-28.0*tr)*0.48
				x = tanh((quake+rocks)*1.42)
			"light":
				# Radiant Celestial Choir Major-9th Beam Resonance + Angelic Shimmer!
				var freqs := [587.33,880.0,1174.66,1479.98,1760.0,2349.32]
				var chord := 0.0
				var vib := 1.0+0.006*sin(TAU*6.2*t)
				for idx_f in freqs.size():
					chord += sin(TAU*float(freqs[idx_f])*vib*t)/(1.0+float(idx_f)*0.42)
				var beam_env := smoothstep(0.0,0.035,t)*exp(-2.4*t)
				var laser := sin(TAU*lerpf(2800.0,1175.0,clampf(t*2.4,0.0,1.0))*t)*exp(-4.2*t)*0.24
				var punch := sub_drop(148.0,44.0,16.0,4.8,t)*0.72
				x = chord*beam_env*0.36+laser+punch
			"void":
				# Anime Gravity Vacuum Suck-In ("VWOOOOMP!") -> Silence Beat -> Inverted Bass Collapse!
				if t<0.22:
					var u := t/0.22
					var vf := lerpf(160.0,980.0,u*u)
					ph += TAU*vf*dt
					x = sin(ph)*u*0.68+noise*u*0.24
				elif t<0.25:
					x = 0.0
				else:
					var tv := t-0.25
					var drop := sub_drop(220.0,24.0,9.5,2.6,tv)*1.38
					var warp := tanh((sin(TAU*(62.0+14.0*sin(TAU*6.0*tv))*tv)+0.85*sin(TAU*88.0*tv))*2.0)*exp(-3.0*tv)*0.56
					var glass := 0.0
					for g in 5:
						var tg := tv-float(g)*0.028
						if tg>0.0:
							glass += sin(TAU*(2400.0+float(g)*560.0)*tg)*exp(-18.0*tg)*0.25
					x = drop+warp+glass
			_:
				# Luminous Ascending Pentatonic Sakura-Spirit Harp Glissando + Petal Breeze!
				lp1 += (noise-lp1)*0.18
				bp += (lp1-bp)*0.05
				var breeze := (lp1-bp)*smoothstep(0.0,0.05,t)*exp(-2.8*t)*2.1
				var scale := [587.33,659.25,783.99,880.0,1174.66,1318.51,1567.98,1760.0]
				var harp := 0.0
				for k in scale.size():
					var tk := t-float(k)*0.044
					if tk>0.0:
						var f_h:float = float(scale[k])
						harp += (sin(TAU*f_h*tk)+0.42*sin(TAU*f_h*2.0*tk)+0.18*sin(TAU*f_h*3.0*tk))*exp(-5.4*tk)*0.24
				x = breeze+harp
		var env := minf(1.0,t*1800.0)*(1.0-smoothstep(dur-0.06,dur,t))
		buf[i] = x*env
	return make_wav(buf,rate)

func synth_haki_clash() -> AudioStreamWAV:
	# Fallback Conqueror's Haki Clash (44.1 kHz; skipped if WAV exists)
	var rate := 44100
	var dur := 0.96
	var n := int(float(rate)*dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i)/float(rate)
		var noise := rng.randf_range(-1.0,1.0)
		lp += (noise-lp)*0.07
		# Deep pulsing Conqueror's pressure wave + bass drop
		var sub := sub_drop(145.0,22.0,11.0,2.6,t)*1.32
		var pulse := sin(TAU*34.0*t)*exp(-2.8*t)*0.55
		# Crackling crimson-black Haki lightning bolts
		var buzz := (fposmod(t*115.0,1.0)*2.0-1.0)*exp(-4.5*t)*0.48
		var crackle := (noise-lp)*(1.8 if absf(noise)>0.82 else 0.16)*exp(-3.4*t)
		# Ringing shockwave bell overtone
		var ring := (sin(TAU*390.0*t)+0.65*sin(TAU*785.0*t)+0.4*sin(TAU*1560.0*t))*exp(-6.2*t)*0.32
		var env := minf(1.0,t*2000.0)*(1.0-smoothstep(dur-0.08,dur,t))
		buf[i] = tanh((sub+pulse+buzz+crackle+ring)*1.38)*env
	return make_wav(buf,rate)

func tone(hz:int,move:="") -> AudioStreamWAV:
	# Cinematic Boss Telegraph / Tactical Combat Cues — metallic blade glint + dark sub-pulse (NO childish beeps!)
	var rate := 22050
	var dur := 0.42
	var n := int(float(rate)*dur)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var air := 0.0
	for i in n:
		var t := float(i)/float(rate)
		var noise := rng.randf_range(-1.0,1.0)
		air += (noise-air)*0.22
		var x := 0.0
		if move in ["ring","landing","snow"] or hz<=120:
			# Deep seismic warning rumble + sub-thump
			x = sub_drop(120.0,42.0,18.0,7.5,t)*0.88+air*exp(-8.0*t)*0.62
		elif move in ["lance","swoop","prism"]:
			# Sharp rising anime steel-pierce glint (shing!)
			var sw := lerpf(680.0,float(hz)*2.1,clampf(t*3.8,0.0,1.0))
			x = sin(TAU*sw*t+1.4*sin(TAU*sw*1.41*t))*exp(-11.0*t)*0.48+sub_drop(150.0,55.0,28.0,14.0,t)*0.58+air*exp(-18.0*t)*0.35
		elif move=="return":
			# Twin-blade metallic glint double-pulse
			var p1 := sin(TAU*1480.0*t+1.5*sin(TAU*2110.0*t))*exp(-18.0*t)*0.46
			var p2 := (sin(TAU*1820.0*(t-0.14)+1.5*sin(TAU*2590.0*(t-0.14)))*exp(-18.0*(t-0.14))*0.52) if t>=0.14 else 0.0
			x = p1+p2+sub_drop(160.0,62.0,32.0,14.0,t)*0.52
		elif move!="":
			# Ominous steel draw + low brass tension pulse
			var low_f := clampf(float(hz)*0.25,65.0,145.0)
			x = sub_drop(low_f*1.8,low_f*0.65,24.0,11.0,t)*0.72+sin(TAU*float(hz)*2.2*t)*exp(-16.0*t)*0.34+air*exp(-24.0*t)*0.42
		else:
			# Core action cues (jump/strike/perfect/echo/quake) with rich punchy timbre
			var base_f := clampf(float(hz)*0.45,55.0,420.0)
			var sub := sub_drop(base_f*1.6,base_f*0.55,28.0,12.0,t)*0.75
			var metal := sin(TAU*float(hz)*1.5*t+1.2*sin(TAU*float(hz)*2.25*t))*exp(-16.0*t)*0.32
			x = sub+metal+air*exp(-22.0*t)*0.44
		var env := minf(1.0,t*1400.0)*(1.0-smoothstep(dur-0.05,dur,t))
		buf[i] = x*env
	return make_wav(buf,rate)

func configure_reverb_for_theme(theme:int,is_dragon:=false,is_ice:=false):
	var room_c := 0.42
	var damp_c := 0.58
	var wet_c := 0.14
	var room_a := 0.65
	var wet_a := 0.24
	if theme == 2 or is_ice:
		room_c = 0.64; damp_c = 0.46; wet_c = 0.21; room_a = 0.78; wet_a = 0.30
	elif theme == 0:
		room_c = 0.60; damp_c = 0.52; wet_c = 0.19; room_a = 0.72; wet_a = 0.26
	elif theme in [1,4,6]:
		room_c = 0.34; damp_c = 0.62; wet_c = 0.11; room_a = 0.56; wet_a = 0.20
	elif theme == 3 or is_dragon:
		room_c = 0.48; damp_c = 0.72; wet_c = 0.16; room_a = 0.68; wet_a = 0.24
	elif theme == 5:
		room_c = 0.70; damp_c = 0.44; wet_c = 0.22; room_a = 0.82; wet_a = 0.32
	var ci := AudioServer.get_bus_index(&"Combat")
	if ci >= 0:
		for ei in AudioServer.get_bus_effect_count(ci):
			var eff := AudioServer.get_bus_effect(ci,ei)
			if eff is AudioEffectReverb:
				eff.room_size = room_c
				eff.damping = damp_c
				eff.wet = wet_c
				eff.dry = 1.0 - wet_c * 0.42
	var ai := AudioServer.get_bus_index(&"Ambient")
	if ai >= 0:
		for ei in AudioServer.get_bus_effect_count(ai):
			var eff := AudioServer.get_bus_effect(ai,ei)
			if eff is AudioEffectReverb:
				eff.room_size = room_a
				eff.wet = wet_a

func synth_foley(kind:String) -> AudioStreamWAV:
	var rate := 22050
	var dur := 0.11
	if kind == "wing_flap": dur = 0.22
	elif kind == "sheathe_click": dur = 0.18
	elif kind == "armor_clang": dur = 0.20
	elif kind == "step_water": dur = 0.13
	elif kind == "step_snow": dur = 0.12
	else: dur = 0.09
	var count := int(dur * float(rate))
	var buf := PackedFloat32Array()
	buf.resize(count)
	var lp := 0.0
	for i in count:
		var t := float(i) / float(rate)
		var nz := rng.randf_range(-1.0,1.0)
		var x := 0.0
		match kind:
			"step_stone":
				lp = lerpf(lp,nz,0.34)
				var thump := sub_drop(125.0,48.0,40.0,34.0,t) * 0.45
				x = thump + (lp * 0.42 + nz * 0.18) * exp(-42.0 * t)
			"step_water":
				lp = lerpf(lp,nz,0.52)
				var plop := sin(TAU * lerpf(240.0,520.0,clampf(t * 14.0,0.0,1.0)) * t) * exp(-28.0 * t) * 0.22
				x = (lp * 0.52 + nz * 0.26) * exp(-22.0 * t) + plop
			"step_snow":
				lp = lerpf(lp,nz,0.22)
				var crunch := (nz - lp) * 0.45 * exp(-26.0 * t) * (0.65 + 0.35 * sin(t * 95.0))
				x = crunch + sub_drop(88.0,42.0,28.0,32.0,t) * 0.22
			"wing_flap":
				lp = lerpf(lp,nz,0.16)
				var w_env := smoothstep(0.0,0.05,t) * (1.0 - smoothstep(0.07,dur,t))
				x = (lp * 0.72 + sub_drop(92.0,36.0,16.0,10.0,t) * 0.28) * w_env
			"sheathe_click":
				var click := sin(TAU * 2850.0 * t) * exp(-65.0 * t) * 0.42 + sin(TAU * 1920.0 * t) * exp(-42.0 * t) * 0.28
				var ring := sin(TAU * 4280.0 * t + 0.4 * sin(TAU * 1420.0 * t)) * exp(-22.0 * t) * 0.24
				x = click + ring + nz * exp(-80.0 * t) * 0.22
			"armor_clang":
				var c1 := sin(TAU * 620.0 * t + 1.1 * sin(TAU * 940.0 * t)) * exp(-18.0 * t) * 0.40
				var c2 := sin(TAU * 1480.0 * t) * exp(-24.0 * t) * 0.24
				x = c1 + c2 + sub_drop(160.0,62.0,30.0,20.0,t) * 0.34
		var env := minf(1.0,t * 900.0) * (1.0 - smoothstep(dur - 0.025,dur,t))
		buf[i] = clampf(x * env,-0.92,0.92)
	return make_wav(buf,rate)

func play_voice(is_boss:=false,creature_id:="",hero_idx:=-1,context:="attack"):
	if not enabled: return
	var bypass_cd := context in ["ult","victory","lobby"]
	if is_boss:
		if not bypass_cd and voice_boss_cd > 0.0: return
		voice_boss_cd = 0.55
		var k_b := "voice_boss"
		if creature_id in ["sky_wyvern","dragon","storm","kirin"]: k_b = "roar_dragon"
		elif creature_id == "arachnid": k_b = "screech_spider"
		elif creature_id in ["eldritch","behemoth"]: k_b = "drone_eldritch"
		voice_boss_p.stream = bank[k_b]
		voice_boss_p.pitch_scale = 0.90 if context == "ult" else 0.96 + rng.randf_range(-0.04,0.04)
		voice_boss_p.volume_db = (-6.2 if context == "ult" else -7.5) + mix.gain(Mix.UI)
		voice_boss_p.play()
	else:
		if not bypass_cd and voice_hero_cd > 0.0: return
		voice_hero_cd = 0.42
		const HERO_PITCH := [1.06,1.10,1.04,0.92,1.12,0.95,1.08,0.88]
		var hp:float = HERO_PITCH[clampi(hero_idx,0,HERO_PITCH.size() - 1)] if hero_idx >= 0 else 1.0
		if context == "hurt": hp *= 1.10
		elif context == "ult": hp *= 0.96
		voice_hero_p.stream = bank["voice_hero"]
		voice_hero_p.pitch_scale = hp + rng.randf_range(-0.02,0.02)
		var v_db := -7.2 if context == "ult" else (-12.5 if context == "lobby" else (-10.2 if context == "victory" else -9.0))
		voice_hero_p.volume_db = v_db + mix.gain(Mix.UI)
		voice_hero_p.play()

func play_spatial(id:String,world_pos:Vector3,listener_pos:Vector3,listener_right:Vector3,move:=""):
	var rel := world_pos - listener_pos
	var dist := rel.length()
	var atten := clampf(-maxf(0.0,dist - 6.0) * 0.36,-10.0,0.0)
	var pan := 0.0
	if dist > 0.05:
		pan = clampf(rel.normalized().dot(listener_right.normalized()),-1.0,1.0)
	play(id,move,pan,atten)

func play(id:String,move:="",pan:=0.0,dist_atten_db:=0.0):
	if not enabled: return
	var key = move if id=="warn" else CUES.get("echo" if id=="skill" else id,id)
	if id=="shift":
		key = "shift_"+String(SHIFT_MAP.get(boss,boss))
		breath = BREATH[boss]
	if typeof(key) == TYPE_STRING and VARIANTS.has(key):
		var base_k := String(key)
		var cands:Array = VARIANTS[base_k]
		var avail:Array[String] = []
		for ck_raw in cands:
			var ck := String(ck_raw)
			if bank.has(ck):
				avail.append(ck)
		if avail.size() > 1:
			var seq := int(variant_seq.get(base_k,0))
			key = avail[seq % avail.size()]
			variant_seq[base_k] = seq + 1
	if bank.has(key):
		if id=="warn":
			duck = DUCK_SECONDS
			mix_layers()
		var v:AudioStreamPlayer = voices[index]
		if pan < -0.22 and AudioServer.get_bus_index(&"CombatL") >= 0:
			v.bus = &"CombatL"
		elif pan > 0.22 and AudioServer.get_bus_index(&"CombatR") >= 0:
			v.bus = &"CombatR"
		else:
			v.bus = &"Combat"
		v.stream = bank[key]
		var pitch := 1.0
		if id in ["totality","finish"]: pitch = 0.88
		elif id in ["sword_heavy","weapon_greatsword","ult_slash"]: pitch = 0.90 + float(index % 3) * 0.02
		elif id in ["parry","break","core_break"]: pitch = 0.94 + float(index % 3) * 0.025
		elif id in ["slash","hit","dash","sword_light","sword_twin","weapon_pole","weapon_chakram"]:
			pitch = 0.94+float(index%5)*0.032
		elif id.begins_with("step_") or id == "wing_flap":
			pitch = 0.92 + float(index % 5) * 0.04
		v.pitch_scale = pitch
		var pickup := id.begins_with("comet_") or id.begins_with("tide_")
		var is_foley:bool = id.begins_with("step_") or id == "wing_flap"
		var is_elem:bool = id.begins_with("elem_") or id=="haki_clash"
		var is_blade:bool = id=="slash" or id.begins_with("sword_") or id.begins_with("weapon_")
		var base_db := 1.8 if id == "finisher_impact" else (1.2 if id in ["parry","break","core_break"] else (0.4 if id in ["sword_heavy","weapon_greatsword","ult_slash"] else (0.0 if is_elem else (-1.2 if is_blade else (-5.2 if id in ["sheathe_click","armor_clang","slash_draw"] else (-11.5 if is_foley else (-7.5 if pickup or id in ["jump","dash","shift"] else -2.5)))))))
		v.volume_db = base_db + clampf(dist_atten_db,-10.0,0.0) + mix.gain(Mix.COMBAT)
		v.play()
		index = (index+1)%voices.size()
