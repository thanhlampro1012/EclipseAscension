extends SceneTree
# M06.3. Exercise the actual imported meshes on the normal Duel clock.
const Duel = preload("res://game/core/duel.gd")
const Probe = preload("res://tests/knight_skin.gd")
const SEED := 2088
var arena
var hero
var boss
var faults := 0
var frames := 0
var cases := 0
var folder := ""
var movie := false
var trace:FileAccess
var peaks := {}
var floor_y := INF
var max_gap := 0.0
var max_mark := 0.0
var max_release := 0.0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()>0:
		folder = args[0]+"/"
		movie = args.size()>1 and args[1]=="movie"
		if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK or (movie and DisplayServer.get_name()=="headless"):
			printerr("Expected fresh output directory and renderer for movie")
			quit(2)
			return
		trace = FileAccess.open(folder+"knight.csv",FileAccess.WRITE)
		if not trace:
			printerr("Cannot write motion trace")
			quit(2)
			return
		trace.store_line("move,case,gap,tick,state,left,action,age,hold,clip,contact,hero_self,boss_self,hit_hero,hit_boss,sole_y,tip_y,blade_gap,wings,boss_hand,tip,hero_hand,hero_tip")
	call_deferred("run")

func verify(ok:bool,msg:String):
	if ok: return
	faults += 1
	if faults<=10: printerr("FAIL ",msg)

func run():
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = "user://knight-motion-"+str(Time.get_ticks_usec())+".cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.profile.fields.low = false
	arena.profile.fields.reduced = false
	arena.settings()
	arena.launch(false,SEED)
	hero = Probe.new(arena.hero)
	boss = Probe.new(arena.knight)
	verify(hero.valid and boss.valid,"rigid skin and blade lengths")
	print("PROBE edges ",hero.blade.size()/2," ",boss.blade.size()/2)
	if not faults:
		for id in Duel.Knight.MOVES:
			var far := 15.0 if id=="lance" else 4.0
			var actions := ["hit","early","guard","assist","break","shift"]
			if movie:
				actions = ["guard","early"]
				if id=="twin": actions.append("shift")
			elif Duel.Knight.MOVES[id].kind=="line":
				actions.append_array(["late","limit","extended"])
			for mode in actions:
				await exercise(id,mode,far)
			if not movie:
				for distance in [2.0,2.8,5.0]:
					await exercise(id,"guard",distance)
				if id=="twin": await exercise(id,"link",4.0)
	if trace: trace.close()
	print("PEAKS ",peaks," gap=",max_gap," mark=",max_mark," release=",max_release)
	print("KNIGHT_SKIN cases=",cases," frames=",frames," min_y=",floor_y," faults=",faults)
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	quit(1 if faults else 0)

func exercise(id:String,mode:String,gap:float):
	cases += 1
	arena.time = 0
	arena.launch(false,SEED)
	arena.select_pad(-1)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.assist = mode in ["assist","extended"]
	d.phase = 1 if mode=="shift" else 2
	d.hero = Vector3.BACK*gap*0.5
	d.boss = -d.hero
	d.telegraph(id)
	arena.refresh(0,true)
	var spec = d.Knight.MOVES[id]
	var expected:int = spec.contact_tick+(12 if d.assist else 0)
	var guarded := mode in ["guard","assist","late","limit","extended"]
	var lead:int = {"late":0,"limit":8,"extended":12}.get(mode,4)
	var interrupted := mode in ["break","shift"]
	var impact := -1
	var hold := 0
	var run_length := [0,0,0,0]
	var last_tip := Vector3.ZERO
	var last_hero_tip := Vector3.ZERO
	var releasing := false
	var last_wing := 0.0
	var linked := false
	var window := 0
	var limit := expected+maxi(spec.recover+15,103 if interrupted else 18)
	if mode=="link": limit += 65
	for tick in range(1,limit+1):
		var press := ""
		if arena.mode=="pause":
			arena.handle(KEY_ESCAPE)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if guarded and id=="ring":
			if tick==expected-16: press = "jump"
		elif guarded and tick==expected-lead: press = "parry"
		if mode=="early" and tick==expected-16: press = "parry"
		arena.controls.held_keys[KEY_D] = mode=="link" and tick==expected
		if mode=="link" and tick==expected: press = "dash"
		var stopped := d.freeze>0
		# Inject the interruption, then let the real arena draw it and the five holds.
		if interrupted and tick==expected-2:
			if mode=="shift": d.phase = 2
			d.begin(mode,88 if mode=="shift" else 86)
			d.freeze = 6
		if press!="": arena.controls.press(press)
		arena._physics_process(1.0/60)
		verify(d.ticks==tick and arena.mode=="play",id+" arena clock "+str(tick))
		var contact := false
		for e in d.events:
			if e.id==spec.contact_cue() and d.move==id: contact = true
		var step_clip:float = arena.knight.pair.frame(d)
		if contact:
			impact = tick
			verify(is_equal_approx(step_clip,float(spec.contact_tick)),id+" clip contact "+mode)
		if d.move=="return": linked = true
		var pose:Transform3D = boss.world("star_grip_R")
		var tip:Vector3 = pose*boss.tip
		var hpose:Transform3D = hero.world("star_grip_R")
		var hero_tip:Vector3 = hpose*hero.tip
		var dist := Geometry3D.get_closest_points_between_segments(pose*(Vector3.UP*0.33),tip,hpose*(Vector3.UP*0.33),hero_tip)
		var separation := dist[0].distance_to(dist[1])
		var foot := minf(hero.minimum_y(),boss.minimum_y())
		floor_y = minf(floor_y,foot)
		verify(foot>=-0.001 and hero.blade_y(hpose)>=-0.001 and boss.blade_y(pose)>=-0.001,id+" floor "+str(tick))
		if stopped:
			hold += 1
			verify(last_tip.distance_to(tip)<0.0001,id+" frozen weapon "+mode)
			verify(last_hero_tip.distance_to(hero_tip)<0.0001,id+" frozen guard "+mode)
		if contact and guarded and spec.kind=="line":
			max_gap = maxf(max_gap,separation)
			verify(separation<0.05,id+" guard gap "+str(separation))
			var mark:Node3D = arena.fx.seal_mark
			verify(mark!=null and arena.fx.seal_tick==tick,id+" guard mark")
			if mark:
				var error := mark.global_position.distance_to(dist[0].lerp(dist[1],0.5))
				max_mark = maxf(max_mark,error)
				verify(error<0.005,id+" guard effect offset "+str(error))
		if releasing and guarded and id!="cleave":
			max_release = maxf(max_release,last_hero_tip.distance_to(hero_tip))
			verify(last_hero_tip.distance_to(hero_tip)<1.0,id+" guard exit "+mode)
		releasing = d.action=="parry" and d.age>=13 and d.parry_open
		if interrupted and tick>=expected-2:
			verify(not arena.knight.pair.model.visible and arena.knight.trail.history.is_empty(),id+" cancel")
			if mode=="shift" and d.state=="shift":
				var wing := 0.0
				if arena.knight.star.visual.wings.visible:
					wing = boss.world("star_wings").basis.get_scale().x
				verify(wing>=last_wing-0.0001 and wing-last_wing<0.16,id+" wing step")
				last_wing = wing
		var hits := [hero.crossing(hero),boss.crossing(boss),boss.crossing(hero),hero.crossing(boss)]
		for j in 4:
			run_length[j] = 0 if hits[j]=="" else run_length[j]+1
			var key:String = ["hero_self","boss_self","hit_hero","hit_boss"][j]
			peaks[key] = maxi(peaks.get(key,0),run_length[j])
			window = maxi(window,run_length[j])
		if trace:
			trace.store_csv_line(PackedStringArray([id,mode,gap,tick,d.state,d.left,d.action,d.age,stopped,step_clip,contact,
				hits[0],hits[1],hits[2],hits[3],foot,tip.y,separation,last_wing,
				pose.origin-d.hero,tip-d.hero,hpose.origin-d.hero,hero_tip-d.hero]))
		frames += 1
		last_tip = tip
		last_hero_tip = hero_tip
		if movie:
			await RenderingServer.frame_post_draw
			if tick in [expected-6,expected,expected+8]:
				var file := folder+id+"-"+mode+"-"+str(tick-expected)+".png"
				verify(root.get_texture().get_image().save_png(file)==OK,"capture")
		if d.state=="approach" or (id=="twin" and mode!="link" and linked): break
	verify(impact==(-1 if interrupted else expected),id+" strike tick "+str(impact))
	if mode=="shift": verify(last_wing>1.7,id+" full wings")
	if guarded: verify(d.parries+d.dodges==1 and d.hits==0,id+" defend "+str(gap))
	if mode=="early": verify(d.hits>0 and d.parries==0,id+" early miss")
	if not (guarded and id=="ring"): verify(hold>0,id+" missing hit stop")
	if mode=="link": verify(linked and d.dodges==1,"linked return")
	verify(window<=2,id+" "+mode+" "+str(gap)+" crossing frames="+str(window))
