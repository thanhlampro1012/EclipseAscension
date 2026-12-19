extends "res://art_source/m06_lithe.gd"

# M06.2 E. Reuse the fitted study's skeleton, blade endpoints and pose sampling.
# Lighting and linework are local to this study. The arena remains untouched.
const BLUE := "123568"
const PEARL := "e1f4ff"
const INDIGO := "28295a"
const AQUA := "39c7d5"
const ICE := "97e8ff"
const GOLD := "f9c972"
var pony:Node3D
var side_locks := []
var streamers := []
var face_paint:ShaderMaterial

const PAINT := """
shader_type spatial;
render_mode unshaded;
uniform vec4 tint : source_color = vec4(1.);
uniform bool vertex_paint = false;
uniform bool silk = false;
uniform bool hair = false;
uniform bool rune = false;
uniform bool enemy = false;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	vec3 base = vertex_paint ? COLOR.rgb : tint.rgb;
	vec3 n = normalize(NORMAL);
	vec3 l = normalize(vec3(.49,.61,.55));
	float sun = dot(n,l);
	float light = smoothstep(.105,.155,sun);
	float shade = smoothstep(-.41,-.38,sun);
	vec3 cold = enemy ? vec3(.35,.18,.36) : vec3(.29,.39,.62);
	vec3 lit = base * mix(mix(cold*.55,cold,shade), vec3(1.06,1.03,1.04),light);
	float facing = max(0.,dot(n,VIEW));
	float shine = dot(n,normalize(l+VIEW));
	float edge = smoothstep(.53,.78,1.-facing)*smoothstep(.12,.45,abs(n.x));
	if(hair){
		float band = local.y+.57*local.x*local.x+.004*sin(local.x*107.);
		lit = mix(base*vec3(.39,.52,.79),base*.97,smoothstep(.31,.36,sun));
		lit *= mix(.76,1.04,smoothstep(.15,.41,facing));
		lit += vec3(.26,.25,.21)*(1.-smoothstep(.006,.011,abs(band-.093)))*light;
	} else if(!silk){
		float metal = smoothstep(.03,.28,max(base.r,max(base.g,base.b)));
		lit += (base+.027)*.41*smoothstep(.865,.88,shine);
		lit += vec3(.35,.31,.22)*metal*smoothstep(.967,.983,shine);
	}
	lit += (enemy ? vec3(.41,.07,.035) : vec3(.05,.21,.31))*edge*.36;
	lit *= mix(.54,1.,smoothstep(.045,.13,facing));
	ALBEDO = rune ? base*1.73 : lit;
}
"""

# The eyes, eyebrows and lips follow the head surface even from oblique angles.
# Coordinates in this shader are in centimetres, mirrored about the nose.
const PORTRAIT = preload("res://game/art/star_face.gdshader")

func _init(style:int,enemy:bool):
	super(3,enemy)
	design = style
	var shader := Shader.new()
	shader.code = PAINT
	var palette := {}
	for key in inks:
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("tint",Color(key.trim_prefix("+")))
		m.set_shader_parameter("vertex_paint",key in [STEEL,SILK,cloth_mat,hair_mat])
		m.set_shader_parameter("silk",key==cloth_mat)
		m.set_shader_parameter("hair",key==hair_mat)
		m.set_shader_parameter("rune",key.begins_with("+"))
		m.set_shader_parameter("enemy",enemy)
		palette[inks[key]] = m
	for mesh in find_children("*","MeshInstance3D",true,false):
		if palette.has(mesh.material_override):
			mesh.material_override = palette[mesh.material_override]

func wanderer(p:Node3D):
	var head := joint(p,Vector3(0,0.005,-0.006))
	head.scale = Vector3(1.01,1.04,1.04)
	var face := shell(head,Vector3.ZERO,[
		[-0.127,0.005,0.008,"ffffff",-0.065],[-0.116,0.033,0.045,"ffffff",-0.043],
		[-0.089,0.064,0.077,"ffffff",-0.017],[-0.051,0.091,0.094,"ffffff",-0.013],
		[-0.026,0.097,0.105,"ffffff",-0.005],[0.018,0.102,0.104,"ffffff",-0.005],
		[0.051,0.106,0.107,"ffffff",0.004],[0.095,0.091,0.094,"ffffff",0.006],
		[0.135,0.037,0.058,"ffffff"],[0.142,0.003,0.005,"ffffff"]])
	face_paint = ShaderMaterial.new()
	face_paint.shader = PORTRAIT
	face.material_override = face_paint
	shell(head,Vector3.ZERO,[[-0.071,0.061,0.065,HAIR,0.061],[-0.015,0.112,0.09,HAIR,0.059],
		[0.043,0.121,0.113,HAIR,0.031],[0.083,0.114,0.124,PEARL,0.007],
		[0.136,0.076,0.083,FROST,0.003],[0.161,0.019,0.022,FROST],[0.162,0.001,0.001,FROST]])
	for s in [-1,1]:
		var ear := joint(head,Vector3(0.096*s,-0.022,0.009))
		hoop(ear,Vector3(0.012*s,-0.049,0),0.013,0.003,GOLD).rotation.x = PI/2
		shard(ear,Vector3(0.012*s,-0.075,0),0.008,0.022,light).rotation.z = PI
		var lock := joint(head,Vector3(s*0.083,0.087,-0.044))
		side_locks.append(lock)
		for j in 3:
			var tip := Vector3(s*(0.009+0.024*j),-0.211+j*0.024,-0.054+0.051*j)
			sweep(lock,Vector3.ZERO,Vector3(s*0.039,0.027,-0.041+0.028*j),
				Vector3(s*0.016,-0.143,-0.046+0.038*j),tip,0.025,0.014,FROST,HAIR,hair_mat)
		for j in 7:
			var n := j/6.0
			var root_pos := Vector3(0.018,0.135,0.026)
			var end := Vector3(s*(0.151-0.062*n),-0.056-0.072*n+0.023*sin(4*j),0.014+0.174*n)
			sweep(head,root_pos,Vector3(s*0.135,0.167,-0.073+n*0.184),
				Vector3(s*(0.107-0.031*n),-0.004+0.036*cos(3*j),0.054+n*0.144),
				end,0.034,0.018,FROST,HAIR,hair_mat,Vector3(s,0,0.26))
	# Forelocks fan out from an off-centre part and leave both irises visible.
	for i in 9:
		var f := i/8.0
		var x := lerpf(-0.123,0.118,f)
		var y:float = [-0.034,0.004,0.037,0.023,-0.011,0.052,0.032,-0.002,-0.054][i]
		var root_pos := Vector3(0.042,0.134,0.011)
		var end := Vector3(x,y,-0.136+0.055*absf(f-0.5))
		var split := -1 if i<5 else 1
		var arch := Vector3(x*0.74+0.042,0.194+0.012*sin(i*4),-0.097)
		var curl := Vector3(x*0.73+0.022*split,0.052,-0.162)
		sweep(head,root_pos,arch,curl,end,0.025,0.012,FROST,"91a7d1",hair_mat)
		if i in [1,3,5,7]:
			sweep(head,root_pos,arch+Vector3(0,0.016,-0.022),curl+Vector3(0.018,0,-0.015),
				end+Vector3(-0.009*split,0.014,-0.012),0.007,0.003,PEARL,HAIR,hair_mat)
	sweep(head,Vector3(-0.02,0.125,-0.006),Vector3(-0.051,0.219,0.049),
		Vector3(-0.104,0.176,0.11),Vector3(-0.133,0.179,0.129),0.011,0.006,FROST,HAIR,hair_mat)
	pony = joint(head,Vector3(0,0.074,0.116))
	for i in 7:
		var f := (i-3)/3.0
		sweep(pony,Vector3.ZERO,Vector3(0.118*f,0.132,0.141),
			Vector3(0.123*f-0.038,-0.226,0.187),Vector3(0.127*f+0.103,-0.331+0.069*cos(i*3),0.287+0.075*sin(i)),
			0.031,0.018,PEARL,HAIR,hair_mat,Vector3.BACK)
	hoop(pony,Vector3(0,0.047,0.047),0.049,0.009,brass).rotation.x = 0.81
	for i in 3:
		var pin := shard(head,Vector3(-0.096+0.008*i,0.029+i*0.023,-0.091),0.013,0.063,GOLD)
		pin.rotation.z = 0.94-0.29*i
	shard(head,Vector3(-0.087,0.043,-0.101),0.012,0.028,light)


func helm(p:Node3D):
	super.helm(p)
	# The thin red plume trails behind the visor, clear of the sword hand.
	for i in 5:
		var n := (i-2)*0.5
		sweep(p,Vector3(0,0.146,0.076),Vector3(-0.081,0.434+n*0.064,0.296),
			Vector3(-0.183+n*0.076,0.036,0.524),Vector3(-0.43+n*0.09,0.064+n*0.24,0.77),
			0.041,0.011,"fa5736",WINE,cloth_mat,Vector3.LEFT)
	for s in [-1,1]:
		sweep(p,Vector3(0,0,-0.187),Vector3(s*0.108,0.04,-0.173),Vector3(s*0.098,0.053,-0.063),
			Vector3(s*0.182,0.126,0.029),0.012,0.008,"fff1b5","ff5721")

func coat(p:Node3D):
	super.coat(p)
	if foe:
		for s in [-1,1]:
			sweep(p,Vector3(s*0.236,0.485,-0.065),Vector3(s*0.122,0.452,-0.201),
				Vector3(s*0.146,0.431,-0.19),Vector3(0,0.291,-0.22),0.018,0.008,COPPER,"fe513b")
		return
	# Overlapping white revers, split at the throat by a solar brooch.
	for s in [-1,1]:
		sweep(p,Vector3(s*0.092,0.582,0.064),Vector3(s*0.212,0.583,-0.126),
			Vector3(s*0.092,0.458,-0.222),Vector3(-s*0.026,0.315,-0.146),0.043,0.012,PEARL,ICE,cloth_mat)
		sweep(p,Vector3(s*0.131,0.566,0.043),Vector3(s*0.244,0.561,-0.136),
			Vector3(s*0.122,0.441,-0.239),Vector3(-s*0.028,0.311,-0.156),0.009,0.006,GOLD,EDGE)
		sweep(p,Vector3(s*0.161,0.496,-0.106),Vector3(s*0.112,0.421,-0.198),
			Vector3(s*0.126,0.274,-0.102),Vector3(s*0.06,0.168,-0.121),0.023,0.006,BLUE,AQUA,cloth_mat)
	hoop(p,Vector3(0,0.404,-0.188),0.04,0.007,GOLD).rotation.x = PI/2
	shard(p,Vector3(0,0.403,-0.196),0.024,0.076,GOLD).rotation.z = PI
	shard(p,Vector3(0,0.398,-0.213),0.014,0.052,light).rotation.z = PI

func tails(p:Node3D,s:int):
	if foe:
		super.tails(p,s)
		return
	var start := Vector3(-s*0.022,-0.414,-0.172)
	var a := Vector3(0.02*s,-0.712,-0.137)
	var b := Vector3(0.052*s-0.17,-0.936,0.234)
	var tip := Vector3(0.049*s+0.031,-1.287+0.084*absf(s)+0.038*s,0.24+s*0.061)
	sweep(p,start,a,b,tip,0.089,0.012,INK,BLUE if s==0 else INDIGO,cloth_mat,Vector3.BACK,0.29)
	for side in [-1,1]:
		var edge_pos := Vector3(0.061*side,0,0.014)
		sweep(p,start+edge_pos,a+edge_pos,b+edge_pos*0.74,tip,0.006,0.004,GOLD,ICE,cloth_mat,Vector3.BACK)
	sweep(p,start,a+Vector3.BACK*0.017,b+Vector3.BACK*0.034,tip,0.018,0.004,BLUE,JADE,cloth_mat,Vector3.BACK)
	if abs(s)==2:
		var ribbon := joint(p,start)
		streamers.append(ribbon)
		var end := Vector3(0.087*s,-0.773-s*0.042,0.672)
		sweep(ribbon,Vector3.ZERO,Vector3(0.099*s,-0.194,0.086),Vector3(-0.037*s,-0.592,0.398),
			end,0.031,0.006,JADE,ICE,cloth_mat,Vector3.BACK,0.16)
		sweep(ribbon,Vector3.ZERO,Vector3(0.118*s,-0.199,0.081),Vector3(-0.02*s,-0.596,0.402),
			end,0.007,0.003,GOLD,PEARL,cloth_mat,Vector3.BACK)

func follow(actor):
	super.follow(actor)
	if foe: return
	# Use the same pose as the coat. No wall clock drift in paused frames.
	var sway:Vector3 = actor.strips[4].rotation
	var lift:float = actor.mantle.rotation.x
	pony.rotation = Vector3(0.75*lift,0.64*sway.y,sway.z-0.26)
	for i in 2:
		var side := 2*i-1
		side_locks[i].rotation = Vector3(0.33*lift,0.3*sway.y,-0.12*side*lift)
		streamers[i].rotation = Vector3(0.23*lift,sway.y*0.35,side*0.22*lift)
	var tick:int = actor.get_parent().duel.ticks
	face_paint.set_shader_parameter("blink",maxf(0.0,1.0-absf(tick%201-87)/4.0))
