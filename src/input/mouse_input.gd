class_name MouseInput
extends Node
## Mouse on desktop: captures the cursor, turns the camera, clicks to attack.
## Attack is not bound to the mouse in the input map, because touches also arrive
## as emulated mouse clicks.

signal capture_changed(captured: bool)

const SENSITIVITY := 0.0024
## Browsers can report one huge movement around the moment the cursor is captured.
const SETTLE_TIME_MS := 150
const LARGEST_STEP := 260.0

@export var look: LookInput

var _was_captured := false
var _captured_at := 0


func _process(_delta: float) -> void:
	var captured := is_captured()
	if captured != _was_captured:
		_was_captured = captured
		_captured_at = Time.get_ticks_msec()
		if not captured:
			Input.action_release(&"attack")
		capture_changed.emit(captured)


static func is_captured() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func release() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseMotion and is_captured():
		_turn((event as InputEventMouseMotion).screen_relative)
	elif event is InputEventMouseButton:
		_on_button(event as InputEventMouseButton)


func _turn(step: Vector2) -> void:
	var settled := Time.get_ticks_msec() - _captured_at > SETTLE_TIME_MS
	if settled and step.length() < LARGEST_STEP:
		look.add(step * SENSITIVITY)


func _on_button(event: InputEventMouseButton) -> void:
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if not is_captured():
		if event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.pressed:
		Input.action_press(&"attack")
	else:
		Input.action_release(&"attack")
