class_name DrivingControls3D
extends Node3D

signal throttle_changed(new_value: float)
signal turning_speed_changed(new_value: float)

@export_group("Referencess")
@export var steering_wheel_button: DraggableButton3D
@export var throttle_button: DraggableButton3D
@export var throttle_pivot: Node3D
@export var throttle_mesh: Node3D
@export var steering_wheel_pivot: Node3D


func _ready() -> void:
	throttle_button.pressed.connect(func(player: Player3D) -> void:
		player.ignoring_looking = true)
	throttle_button.released.connect(func(player: Player3D) -> void:
		player.ignoring_looking = false)
	steering_wheel_button.pressed.connect(func(player: Player3D) -> void:
		player.ignoring_looking = true)
	steering_wheel_button.released.connect(func(player: Player3D) -> void:
		player.ignoring_looking = false
		steering_wheel_button.reset_position())
		
	steering_wheel_button.moved.connect(func(_movement) -> void:
		steering_wheel_pivot.rotation_degrees.y = -steering_wheel_button.value.x
		turning_speed_changed.emit(steering_wheel_button.value.x))
	# TODO: Handle forward and reverse and switching between the two
	throttle_button.moved.connect(func(movement: Vector2) -> void:
		var EPSILON := 2.0
		if absf(movement.y) > absf(movement.x):
			# TODO: Have the snap to 0 be more sophisticated (if prev version was closer to 0, then don't snap)
			var moving_towards_zero := true
			if moving_towards_zero and absf(throttle_button.value.y) < EPSILON:
				throttle_button.value.y = 0
			throttle_pivot.rotation_degrees.x = throttle_button.value.y
			throttle_changed.emit(throttle_button.value.y)
		elif absf(throttle_button.value.y) < EPSILON: # Only switch when at 0
			if movement.x > 0:
				_switch_to_reverse()
			elif movement.x < 0:
				_switch_to_drive())


func _switch_to_drive() -> void:
	throttle_mesh.position.x = 0.0
	throttle_button.value.y = 0
	throttle_button.max_y = 0
	throttle_button.min_y = -18


func _switch_to_reverse() -> void:
	throttle_mesh.position.x = 0.08
	throttle_button.value.y = 0
	throttle_button.min_y = 0
	throttle_button.max_y = 18
