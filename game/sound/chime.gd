extends Node

const WARNINGS = {"cleave":330,"lance":740,"fall":196,"ring":82,"twin":554,"return":554,"breath":123,"landing":92,"swoop":494,"prism":988,"frost":587,"snow":110}
const CUES = {"strike":98,"hit":147,"hurt":69,"parry":880,"perfect":659,"heal":659,"echo":440,"totality":69,"finish":659,"shift":98,"break":294,"quake":69,"jump":294,"dash":147,"slash":220}
const DUCK_SECONDS := 0.18
const FADE_SECONDS := 2.0/3.0 # One dotted quarter at 90 BPM.

var enabled := true:
	set(value):
		enabled = value
		if not enabled: silence()
var music := AudioStreamPlayer.new()
var ambient := AudioStreamPlayer.new()
var ui := AudioStreamPlayer.new()
var score := AudioStreamSynchronized.new()
var duck := 0.0
var wings := 0.0
var voices := []
var bank := {}
var index := 0
var rng := RandomNumberGenerator.new()

func _ready():
	score.stream_count = 2
	score.set_sync_stream(0,preload("res://game/sound/sunfall.wav"))
	score.set_sync_stream(1,preload("res://game/sound/wings.wav"))
	music.stream = score
	music.bus = &"Music"
	ambient.stream = preload("res://game/sound/wind.wav")
	ambient.bus = &"Ambient"
	ui.bus = &"UI"
	ui.volume_db = -13
	for player in [music,ambient,ui]: add_child(player)
	rng.seed = 402
	for i in 8:
		var v := AudioStreamPlayer.new()
		v.bus = &"Combat"
		add_child(v)
		voices.append(v)
	for freq in [69,98,147,220,294,440,659,880]:
		bank[freq] = tone(freq)
	for move in WARNINGS:
		bank[move] = tone(WARNINGS[move],move)
	ui.stream = tone(1175)

func silence():
	for v in voices: v.stop()
	ui.stop()
	music.stop()
	ambient.stop()
	duck = 0
	wings = 0

func transition(mode:String,restart:bool):
	if not enabled: return
	if restart: silence()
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
	if mode in ["pause","title","result"]: ui.play()

func mix_layers():
	var drop := 4.0*minf(1.0,duck/0.05)
	music.volume_db = -6.0-drop
	ambient.volume_db = -12.0-drop
	score.set_sync_stream_volume(1,linear_to_db(maxf(0.0001,wings)))

func advance(phase:int,dt:float):
	if not enabled or not music.playing or music.stream_paused: return
	var target := 1.0 if phase==2 else 0.0
	if duck<=0.0 and wings==target: return
	duck = maxf(0.0,duck-dt)
	wings = move_toward(wings,target,dt/FADE_SECONDS)
	mix_layers()

func pulse(hz:int,t:float) -> float:
	var phase := TAU*hz*(t-0.025*exp(-t*45.0))
	var x := (sin(phase)+0.33*sin(phase*2.01))*exp(-10*t)
	x += rng.randf_range(-0.65,0.65)*exp(-66*t)
	return x*minf(1,t*550)

func tone(hz:int,move:="") -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var raw := PackedByteArray()
	raw.resize(22050)
	for i in 11025:
		var t := i/22050.0
		var x := pulse(hz,t)
		if move=="return" and t>=0.16: x += pulse(hz,t-0.16)
		if move=="ring": x += rng.randf_range(-0.24,0.24)*exp(-6*t)*minf(1,t*30)
		raw.encode_s16(i*2,int(x*8400*minf(1,(0.5-t)*100)))
	wav.data = raw
	return wav

func play(id:String,move:=""):
	if not enabled: return
	var key = move if id=="warn" else CUES.get("echo" if id=="skill" else id,0)
	if bank.has(key):
		if id=="warn":
			duck = DUCK_SECONDS
			mix_layers()
		var v:AudioStreamPlayer = voices[index]
		v.stream = bank[key]
		v.pitch_scale = 0.63 if id in ["totality","shift","finish"] else 1.0
		v.volume_db = -10 if id in ["jump","slash","dash"] else -4
		v.play()
		index = (index+1)%voices.size()
