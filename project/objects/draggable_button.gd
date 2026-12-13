class_name DraggableButton3D
extends Area3D

## How much button motion is scaled by
@export var movement_scale: Vector2 = Vector2.ONE
## How much a joystick's position is scaled by to translate into screen pixels
@export var joystick_scale: Vector2 = Vector2.ONE * 24
@export var min_x: float = -1
@export var max_x: float = 1
@export var min_y: float = -1
@export var max_y: float = 1

signal pressed(presser: Node3D)
signal released(presser: Node3D)
signal moved(motion: Vector2)

var is_down: bool = false
var value: Vector2
var _presser: Node3D


func _input(event: InputEvent) -> void:
	if is_down and event.is_action_released(&"interact"):
		release()
	if is_down and event is InputEventMouseMotion:
		var sensitivity := 1.0 # TODO: Get mouse sensitivity
		var motion := (event as InputEventMouseMotion).relative * sensitivity
		_move(motion)


func _process(_delta: float) -> void:
	if not is_down:
		return
	var motion := Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	if motion:
		_move(motion * joystick_scale)


func _move(motion: Vector2) -> void:
	value += motion * movement_scale
	value.x = clampf(value.x, min_x, max_x)
	value.y = clampf(value.y, min_y, max_y)
	moved.emit(motion * movement_scale)


func press(presser: Node3D) -> void:
	is_down = true
	_presser = presser
	pressed.emit(presser)


func release() -> void:
	is_down = false
	released.emit(_presser)
	_presser = null


func reset_position() -> void:
	value = Vector2.ZERO
	moved.emit(0)
