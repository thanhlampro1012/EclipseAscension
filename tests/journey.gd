extends SceneTree
# Hành trình mười lăm giờ, và mười lăm trận đánh thật qua arena.drive().
# Các bộ test khác gọi thẳng Duel; bộ này đi đúng đường mà người chơi đi: phím, vòng lặp, máu, kết trận.

const Duel = preload("res://game/core/duel.gd")
const Hours = preload("res://game/core/hours.gd")
const Hud = preload("res://game/ui/hud.gd")
const BattleLines = preload("res://game/core/battle_lines.gd")
const FIGHT := 1500

var faults := 0
var cases := 0
var arena

func check(ok:bool,msg:String):
	cases += 1
	if ok: return
	faults += 1
	printerr("FAIL [journey]: ",msg)

func _initialize():
	call_deferred("run")

func key(code:int,down:=true):
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	arena._input(e)

func tap(code:int):
	key(code)
	key(code,false)

func bot():
	var d = arena.duel
	if d.state=="wind" and d.caught():
		if d.moves[d.move].kind=="circle":
			if d.left==16: tap(KEY_SPACE)
		elif d.left==6: tap(KEY_F)
		return
	if d.ticks%6!=0 or d.action!="idle": return
	var gap:float = d.ground(d.hero).distance_to(d.boss)
	if d.echoes.size()>0 and d.state=="recover": tap(KEY_E)
	elif gap<3.4: tap(KEY_J)
	elif d.ticks%120==0: tap(KEY_1+int(d.ticks/120)%4)

func fights():
	for spec in Duel.ALL_ENCOUNTERS:
		arena.change("title")
		arena.select_encounter(spec)
		arena.launch(false,11)
		var d = arena.duel
		check(arena.mode=="play" and d.encounter==spec,spec.id+" starts from the lobby")
		arena.intro_timer = 0.0
		var full:int = d.bhp
		var sane := true
		var moved := {}
		for i in FIGHT:
			if arena.mode!="play": break
			d.hp = maxi(d.hp,70)
			var near:bool = d.ground(d.hero).distance_to(d.boss)<2.3
			key(KEY_W,not near)
			bot()
			arena.drive()
			if d.move!="": moved[d.move] = true
			sane = sane and d.hero.is_finite() and d.boss.is_finite() and d.ground(d.hero).length()<=d.radius+0.2 and d.bhp>=0 and d.hp>=0
		key(KEY_W,false)
		check(sane,spec.id+" keeps both fighters inside the arena with finite positions")
		check(d.bhp<full,spec.id+" takes damage through the real input path (%d/%d)"%[d.bhp,full])
		check(moved.size()>=2,spec.id+" uses more than one attack in 25 seconds")
		check(d.landed>0 and d.bhp>full*0.05,spec.id+" is neither untouchable nor melted by a simple bot (%d/%d)"%[d.bhp,full])

func win(spec):
	arena.change("title")
	arena.select_encounter(spec)
	arena.launch(false,3)
	arena.intro_timer = 0.0
	arena.duel.outcome = "won"
	arena.duel.ticks = 6000
	arena._record_win()
	arena.change("result")

func story():
	check(Hours.ORDER.size()==15 and Hours.NAMES.size()==15 and Hours.DIGITS.size()==15,"fifteen hours exist")
	for i in Duel.ALL_ENCOUNTERS.size():
		var id:String = Duel.ALL_ENCOUNTERS[i].id
		check(Hours.ORDER[i]==id and Hours.before(id)!="" and Hours.after(id)!="",id+" holds hour %d with a line before and after"%i)
		check(String(BattleLines.BOSS_INTRO_LINES[id])!="" and String(BattleLines.BOSS_SHIFT_LINES[id])!="",id+" speaks twice")
	check(Hours.clock(3138)=="52,3 giây" and Hours.clock(6000)=="1 phút 40 giây","times read the Vietnamese way")
	check(arena.profile.hours()==0 and arena.next_encounter()==1 or not arena.profile.unlocked("dragon"),"a new player starts with no hours")
	var seen := {}
	for i in 15:
		var spec = Duel.ALL_ENCOUNTERS[i]
		win(spec)
		seen[spec.id] = true
		check(arena.fresh_hour==spec.id and arena.profile.hours()==i+1,spec.id+" gives back exactly one hour")
		if i<14:
			check(arena.hud.epilogue<0.0,"the ending waits for the last hour")
			check(not seen.has(Duel.ALL_ENCOUNTERS[arena.next_encounter()].id),"the next button always offers an hour not yet won")
	check(arena.hud.epilogue>=0.0,"the fifteenth hour brings the sunset")
	arena.handle(KEY_ENTER)
	check(arena.hud.epilogue>=0.0 and arena.mode=="result","a stray key cannot skip the first three seconds")
	arena.hud.epilogue = 4.0
	arena.handle(KEY_ENTER)
	check(arena.hud.epilogue<0.0 and arena.mode=="title" and arena.fresh_hour=="","the sunset leads back to the lobby once")
	win(Duel.KNIGHT)
	check(arena.fresh_hour=="" and arena.hud.epilogue<0.0 and arena.profile.hours()==15,"beating someone again does not replay the ending")
	arena.change("title")
	check(arena.hud.epilogue<0.0,"the lobby stays quiet afterwards")

func pictures():
	var hud = arena.hud
	check(Hud.HEROES.get_width()==640 and Hud.HEROES.get_height()==320,"eight hero portraits are cut on a 4 by 2 sheet")
	check(Hud.BOSSES.get_width()==1440 and Hud.BOSSES.get_height()==540,"fifteen boss portraits are cut on a 5 by 3 sheet")
	for letter in "ăâđêôơưẰỆỘỢỮẲỸ":
		check(hud.font.has_char(letter.unicode_at(0)) and hud.gothic.has_char(letter.unicode_at(0)),"both typefaces can write "+letter)

func run():
	arena = load("res://game/arena.tscn").instantiate()
	var saved := OS.get_user_data_dir()+"/journey_"+str(OS.get_process_id())+".cfg"
	arena.profile.path = saved
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.focused = true
	arena.hud.show_onboarding = false
	story()
	pictures()
	fights()
	for ext in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(saved+ext): DirAccess.remove_absolute(saved+ext)
	print("JOURNEY cases=%d faults=%d"%[cases,faults])
	arena.sound.silence()
	await create_timer(0.4).timeout
	arena.free()
	arena = null
	await process_frame
	quit(1 if faults else 0)
