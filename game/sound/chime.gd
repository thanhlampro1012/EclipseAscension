extends Node

var enabled := true
var voices := []
var bank := {}
var index := 0
var rng := RandomNumberGenerator.new()

func _ready():
	rng.seed = 402
	for i in 8:
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	for freq in [69,98,147,220,294,440,659,880]:
		bank[freq] = tone(freq)

func tone(hz:int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var raw := PackedByteArray()
	raw.resize(22050)
	for i in 11025:
		var t := i/22050.0
		var phase := TAU*hz*(t-0.025*exp(-t*45.0))
		var x := (sin(phase)+0.33*sin(phase*2.01))*exp(-10*t)
		x += rng.randf_range(-0.65,0.65)*exp(-66*t)
		raw.encode_s16(i*2,int(x*8400*minf(1,t*550)))
	wav.data = raw
	return wav

func play(id:String):
	if not enabled: return
	var freq:int = {"strike":98,"warn":220,"hit":147,"hurt":69,"parry":880,"perfect":659,"heal":659,"echo":440,"totality":69,"finish":659,"shift":98,"break":294,"quake":69,"jump":294,"dash":147,"slash":220}.get(id,0)
	if freq:
		var v:AudioStreamPlayer = voices[index]
		v.stream = bank[freq]
		v.pitch_scale = 0.63 if id in ["totality","shift","finish"] else 1.0
		v.volume_db = -10 if id in ["jump","slash","dash"] else -4
		v.play()
		index = (index+1)%voices.size()
