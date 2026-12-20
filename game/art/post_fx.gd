extends ColorRect

# Wave-4A (Direction M) Lightweight Anime Post-Process Controller!
# - Mounted directly before HUD so 3D scene gets Chromatic Aberration, Radial Speedlines
#   and Photo-Mode DoF while 2D HUD text & buttons remain 100% razor-sharp!
# - Auto-hides (0.00 ms GPU cost) whenever idle OR when low/reduced/calm/non-live!

const SHADER = preload("res://game/art/post_fx.gdshader")

var mat:ShaderMaterial
var enabled := true
var chromatic := 0.0
var speedlines := 0.0
var speed_tint := Color("5ef4ff")
var dof := 0.0
var dof_target := 0.0
var flash := 0.0
var flash_col := Color("ffd670")
var matrix_amt := 0.0
var matrix_target := 0.0
var impact_frame := 0.0
var impact_tint := Color("fff2d6")

func _ready():
	name = "PostFXOverlay"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(1,1,1,1)
	mat = ShaderMaterial.new()
	mat.shader = SHADER
	material = mat
	visible = false

func pulse_chromatic(amount:=0.72,tint:=Color("ffd670"),flash_amt:=0.28):
	if not enabled: return
	chromatic = maxf(chromatic,clampf(amount,0.0,1.25))
	flash = maxf(flash,clampf(flash_amt,0.0,1.0))
	flash_col = tint

func pulse_speedlines(amount:=0.85,tint:=Color("5ef4ff")):
	if not enabled: return
	speedlines = maxf(speedlines,clampf(amount,0.0,1.1))
	speed_tint = tint

func pulse_impact_frame(amount:=0.85,tint:=Color("fff2d6")):
	if not enabled: return
	impact_frame = maxf(impact_frame,clampf(amount,0.0,1.0))
	impact_tint = tint

func set_dof_target(v:float):
	dof_target = clampf(v,0.0,1.0) if enabled else 0.0

func set_matrix_target(v:float):
	matrix_target = clampf(v,0.0,1.0) if enabled else 0.0

func reset_fx():
	chromatic = 0.0
	speedlines = 0.0
	dof = 0.0
	dof_target = 0.0
	flash = 0.0
	matrix_amt = 0.0
	matrix_target = 0.0
	impact_frame = 0.0
	visible = false

func advance(dt:float,allow_fx:bool):
	enabled = allow_fx
	if not enabled:
		reset_fx()
		return
	chromatic = maxf(0.0,chromatic - dt * 3.8)
	speedlines = maxf(0.0,speedlines - dt * 3.1)
	flash = maxf(0.0,flash - dt * 4.5)
	impact_frame = maxf(0.0,impact_frame - dt * 14.5)
	var a := 1.0 - exp(-dt * 8.5) if dt > 0.0 else 1.0
	dof = lerpf(dof,dof_target,a)
	matrix_amt = lerpf(matrix_amt,matrix_target,a)
	var active_now := chromatic > 0.005 or speedlines > 0.005 or dof > 0.008 or flash > 0.005 or matrix_amt > 0.008 or impact_frame > 0.005
	visible = active_now
	if active_now and mat:
		mat.set_shader_parameter("chromatic",chromatic)
		mat.set_shader_parameter("speedlines",speedlines)
		mat.set_shader_parameter("speed_tint",Vector3(speed_tint.r,speed_tint.g,speed_tint.b))
		mat.set_shader_parameter("dof_strength",dof)
		mat.set_shader_parameter("flash_tint",flash)
		mat.set_shader_parameter("flash_col",Vector3(flash_col.r,flash_col.g,flash_col.b))
		mat.set_shader_parameter("matrix_mode",matrix_amt)
		mat.set_shader_parameter("impact_frame",impact_frame)
		mat.set_shader_parameter("impact_tint",Vector3(impact_tint.r,impact_tint.g,impact_tint.b))
