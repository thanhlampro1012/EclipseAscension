extends SceneTree

# Movie Maker supplies the PCM clock. Leave the viewport empty for the isolated buses.
const Chime = preload("res://game/sound/chime.gd")
const Mix = preload("res://game/sound/mix.gd")
const LOOP := 1280 # 470400 sample frames at 22050 Hz, rendered at 60 Hz.
var chime := Chime.new()
var clock := 0
var book:FileAccess

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or FileAccess.file_exists(args[0]) or DisplayServer.get_name()=="headless":
		quit(2)
		return
	book = FileAccess.open(args[0],FileAccess.WRITE)
	if not book:
		quit(2)
		return
	book.store_line("name,frame,count")
	call_deferred("run")

func record(label:String,count:int,rise:=false):
	book.store_line("%s,%d,%d"%[label,clock,count])
	for i in count:
		if rise: chime.advance(2,1.0/60)
		await RenderingServer.frame_post_draw
		clock += 1

func isolate(group:int):
	chime.silence()
	chime.mix.levels.fill(0)
	chime.mix.levels[group] = 100
	chime.mix_layers()

func run():
	root.add_child(chime)
	await record("silence",12)
	isolate(Mix.MUSIC)
	for boss in ["knight","dragon","empress"]:
		chime.transition("play",true,"",boss)
		await record(boss,LOOP+60)
		# Same downbeat one cycle later. A rising second layer must change the PCM.
		await record(boss+"-fade",40,true)
		await record(boss+"-phase",60)
	isolate(Mix.AMBIENT)
	chime.transition("play",true)
	await record("wind",LOOP+60)
	isolate(Mix.COMBAT)
	for cue in ["dash","slash","hit","parry","break","glass","quench","totality","shift"]:
		chime.play(cue)
		await record(cue,60)
	for move in chime.WARNINGS:
		chime.play("warn",move)
		await record("warn-"+move,36)
	chime.mix.levels[Mix.COMBAT] = 50
	chime.play("parry")
	await record("parry-half",60)
	chime.mix.levels[Mix.COMBAT] = 0
	chime.play("parry")
	await record("parry-muted",60)
	isolate(Mix.UI)
	chime.transition("title",false)
	await record("menu",60)
	for boss in ["knight","dragon","empress"]:
		chime.transition("result",false,boss)
		await record("win-"+boss,75)
	chime.silence()
	book.close()
	print("LAYERS frames=",clock)
	quit()
