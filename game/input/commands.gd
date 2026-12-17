extends RefCounted

const Bindings = preload("res://game/input/bindings.gd")
const STICKS = [JOY_AXIS_LEFT_X,JOY_AXIS_RIGHT_X]
const HISTORY_LIMIT = 300
var bindings := Bindings.new()
var pad_id := -1
var held_keys := {}
var held_guard := false
var mouse_guard := false
var pending := []
var wait_neutral := {}
var history := []

func select_pad(device:int):
	if pad_id==device: return
	pad_id = device
	held_guard = false
	if device>=0 and not wait_neutral.has(device): wait_neutral[device] = []

func require_neutral(device:int):
	wait_neutral[device] = []
	for x in STICKS:
		if axis_value(device,x)!=Vector2.ZERO: wait_neutral[device].append(x)

func connection(device:int,connected:bool):
	if connected: require_neutral(device)
	else: wait_neutral.erase(device)

func clear(resuming:bool):
	pending = []
	held_keys.clear()
	held_guard = false
	mouse_guard = false
	if not resuming: return
	# A second pad may resume play while the original pad is still tilted.
	for device in Input.get_connected_joypads(): wait_neutral[device] = []
	for device in wait_neutral: require_neutral(device)

func axis_value(device:int,x:JoyAxis) -> Vector2:
	var left := x==JOY_AXIS_LEFT_X
	var y := JOY_AXIS_LEFT_Y if left else JOY_AXIS_RIGHT_Y
	var v := Vector2(Input.get_joy_axis(device,x),Input.get_joy_axis(device,y))
	var threshold:float = bindings.zones[0 if left else 1]*0.01
	var length := v.length()
	if length<=threshold+0.000001: return Vector2.ZERO
	# Duel uses 0.2 for walking and dash direction. Preserve the default response.
	if left and threshold!=0.2:
		return v.normalized()*remap(minf(length,1.0),threshold,1.0,0.2,1.0)
	return v

func stick(device:int,x:JoyAxis) -> Vector2:
	if device<0: return Vector2.ZERO
	var v := axis_value(device,x)
	if not wait_neutral.has(device): wait_neutral[device] = []
	if v==Vector2.ZERO: wait_neutral[device].erase(x)
	return Vector2.ZERO if x in wait_neutral[device] else v

func moved(event:InputEventJoypadMotion) -> bool:
	match event.axis:
		JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y: return stick(event.device,JOY_AXIS_LEFT_X)!=Vector2.ZERO
		JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y: return stick(event.device,JOY_AXIS_RIGHT_X)!=Vector2.ZERO
	return false

func action_for(event:InputEvent,active:Array=[]) -> String:
	if event is InputEventKey: return bindings.combat_action(Bindings.KEYBOARD,event.keycode,active)
	if event is InputEventMouseButton: return bindings.action_for(Bindings.MOUSE,event.button_index)
	if event is InputEventJoypadButton: return bindings.combat_action(Bindings.PAD,event.button_index,active)
	return ""

func button(event:InputEvent,action:String):
	if event is InputEventJoypadButton and event.pressed: select_pad(event.device)
	if event is InputEventKey:
		if action in ["forward","left","back","right","parry"]: held_keys[event.keycode] = event.pressed
	elif action=="parry":
		if event is InputEventMouseButton: mouse_guard = event.pressed
		elif event.device==pad_id: held_guard = event.pressed
	if event.pressed: press(action)

func press(action:String):
	if action!="" and action not in ["forward","back","left","right","lock"]: pending.append(action)

func latest() -> String:
	return "" if pending.is_empty() else pending.back()

func input_frame(tick:int,cam,locked:bool,record:bool) -> Dictionary:
	var keys:Dictionary = bindings.maps[Bindings.KEYBOARD]
	var axes := stick(pad_id,JOY_AXIS_LEFT_X)
	axes.x += float(held_keys.get(keys.right,false))-float(held_keys.get(keys.left,false))
	axes.y += float(held_keys.get(keys.back,false))-float(held_keys.get(keys.forward,false))
	var view := stick(pad_id,JOY_AXIS_RIGHT_X)*0.054
	if locked: view.x = 0
	cam.rotate_view(view)
	var frame := {"tick":tick,"move_world":cam.relative(axes.x,axes.y),"pressed_edges":pending,
		"held":held_keys.get(keys.parry,false) or held_guard or mouse_guard,"lock":locked,"press":latest()}
	pending = []
	if record:
		if history.size()==HISTORY_LIMIT: history.pop_front()
		history.append(frame)
	return frame
