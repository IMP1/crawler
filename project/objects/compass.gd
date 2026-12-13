class_name Compass3D
extends Node3D

const TURN_SPEED := TAU

var is_haywire: bool = false
var is_active: bool = true

@onready var _needle_pivot := $NeedlePivot as Node3D


func _process(delta: float) -> void:
	if not is_active and not is_haywire:
		return
	if is_haywire:
		var random_direction := randf_range(0, TAU)
		_needle_pivot.rotation.y = rotate_toward(_needle_pivot.rotation.y, random_direction, delta * TURN_SPEED)
	elif is_active:
		var difference := rotate_toward(_needle_pivot.global_rotation.y, PI, delta * TURN_SPEED) - _needle_pivot.global_rotation.y
		_needle_pivot.rotation.y += difference
