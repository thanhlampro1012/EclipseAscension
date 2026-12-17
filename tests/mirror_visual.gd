extends SceneTree

# Presentation fixture. No damage, player input, profile writes or combat loop.
const Empress = preload("res://game/art/empress.gd")
const Hall = preload("res://game/art/mirror_hall.gd")
const Stage = preload("res://game/art/sanctum.gd")
const Omens = preload("res://game/art/omens.gd")

var failures := 0
var samples := 0
var folder:String
var camera := Camera3D.new()
var stage := Stage.new()
var hall := Hall.new()
var queen := Empress.new()
var fx := Omens.new()
var sites:Array[Vector3] = []

func _initialize():
	call_deferred("run")

func verify(condition:bool):
	samples += 1
	if not condition:
		failures += 1
		if failures<5: print("Mismatch at sample ",samples)

func pose(phase:int,index:int) -> Dictionary:
	var pivot := sites[index]
	var center := Vector3(0,0,-3)
	var tip := -pivot.rotated(Vector3.UP,0.59 if phase==2 else 0.12)
	var n := ((tip-pivot).normalized()-(pivot-center).normalized()).normalized()
	var glass := {"sites":sites,"index":index,"normal":n,"reflected":true,"tip":tip,
		"broken":[false,false,false,false,false,false],"closed":-1,"turn":0.0,"mist":false}
	return {"hero":Vector3(0,0,4),"boss":center,"origin":center,"end":pivot,
		"phase":phase,"state":"wind","duration":84,"left":15,"mirrors":glass,
		"outcome":"","face":(pivot-center).normalized(),"move":"prism","width":0.65,"HERO_RADIUS":0.35}

func check_ray(ray:MeshInstance3D,a:Vector3,b:Vector3):
	verify(ray.visible)
	var middle := ray.position-Vector3.UP*1.04
	verify((middle-ray.basis.z*0.5).distance_to(a)<0.001)
	verify((middle+ray.basis.z*0.5).distance_to(b)<0.001)

func geometry():
	for phase in [1,2]:
		for i in 6:
			var d := pose(phase,i)
			hall.animate(d,camera.position)
			verify(hall.ice.get_shader_parameter("caster")==d.origin and hall.ice.get_shader_parameter("pivot")==d.end)
			verify(hall.ice.get_shader_parameter("target")==d.mirrors.tip and is_equal_approx(hall.ice.get_shader_parameter("radius"),1.0))
			verify(hall.ice.get_shader_parameter("tracing") and hall.ice.get_shader_parameter("reflected"))
			verify(not hall.beams[0].visible and not hall.beams[1].visible)
			d.state="recover"
			d.left=d.duration
			hall.animate(d,camera.position)
			check_ray(hall.beams[0],d.origin,d.end)
			check_ray(hall.beams[1],d.end,d.mirrors.tip)
			d.mirrors.reflected=false
			d.mirrors.closed=i
			hall.animate(d,camera.position)
			verify(not hall.beams[1].visible and not hall.ice.get_shader_parameter("reflected"))
			verify(hall.stands[i].seal.visible)
			d.mirrors.broken[i]=true
			hall.animate(d,camera.position)
			verify(not hall.stands[i].pane.visible and hall.stands[i].chips.visible)
			d.state="break"
			hall.animate(d,camera.position)
			verify(not hall.beams[0].visible and not hall.ice.get_shader_parameter("tracing"))

func run():
	var args := OS.get_cmdline_user_args()
	folder = args[0] if not args.is_empty() else ""
	root.add_child(stage)
	root.add_child(fx)
	root.add_child(queen)
	root.add_child(camera)
	camera.current=true
	for i in 6: sites.append(Vector3.BACK.rotated(Vector3.UP,TAU*i/6)*12.0)
	stage.add_child(hall)
	hall.build(sites)
	stage.floor_mesh.material_override=hall.ice
	stage.ruins.hide()
	for o in stage.relics: o.hide()
	stage.air.fog_light_color=Color("7fb9f7")
	stage.sun.light_color=Color("b9deff")
	geometry()
	var t:=0
	for label in ["crown","telegraph","ricochet","overlap","seal","broken","low","frost","wave"]:
		var d:=pose(2 if label in ["seal","broken","low","wave"] else 1,2)
		var wide:bool = label in ["telegraph","ricochet","overlap","low","frost","wave"]
		var low:bool = label=="low"
		root.scaling_3d_scale=0.78 if low else 1.0
		stage.air.glow_enabled=not low
		stage.sun.shadow_enabled=not low
		stage.dust.emitting=not low
		if label in ["crown","frost","wave"]:
			d.face=Vector3.BACK
			d.move="snow" if label=="wave" else "frost"
			d.RADIUS=12.0
			d.origin=d.boss if label=="wave" else d.hero
			d.end=d.origin
			d.width=5.4 if label=="wave" else 2.35
		if label=="overlap":
			var return_dir:Vector3 = (d.boss-d.end).normalized()
			d.mirrors.normal=return_dir
			d.mirrors.tip=d.end+return_dir*(-2.0*d.end.dot(return_dir))
		if label=="ricochet":
			d.state="recover"
			d.left=d.duration
		if label in ["seal","broken"]:
			d.mirrors.reflected=false
			if label=="seal": d.mirrors.closed=2
			else: d.mirrors.broken[2]=true
		fx.warn(d)
		verify(fx.warning.visible==(d.move!="prism"))
		for k in 54:
			var u:=float(k)/54.0
			if wide:
				camera.position=Vector3(-6+u*2,11,13)
				camera.look_at(Vector3.ZERO)
			elif label in ["seal","broken"]:
				camera.position=Vector3(1,3,2)
				camera.look_at(d.end)
			else:
				camera.position=Vector3(-1+u*2,1.7,1.74)
				camera.look_at(Vector3(0,1.68,-3))
			if d.state=="wind": d.left=70-k
			queen.pose(d,t/60.0)
			hall.animate(d,camera.position)
			await RenderingServer.frame_post_draw
			if k==44 and folder!="": verify(root.get_texture().get_image().save_png(folder+"/"+label+".png")==OK)
			t+=1
	print("M02 visual fixture frames=",t," checks=",samples," errors=",failures)
	for o in [stage,queen,camera,fx]: o.queue_free()
	await process_frame
	quit(int(failures>0))
