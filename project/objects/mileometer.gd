class_name Mileometer3D
extends Node3D

var _active_distance: float = 0.0
var _total_distance: float = 0.0

@onready var _reset_button := $Button3D as Button3D
@onready var _active_digit_container := $DigitsActive as Node3D
@onready var _total_digit_container := $DigitsTotal as Node3D


func _ready() -> void:
	_reset_button.pressed.connect(_reset_active_miles)


func increase_distance(amount: float) -> void:
	_active_distance += amount
	_total_distance += amount
	#var digits_changed := ceili(log(amount) / log(10))
	for i in _total_digit_container.get_child_count():
		var wheel_ratio := fmod(_active_distance, pow(10, i+1)) / pow(10, i+1)
		if i < _active_digit_container.get_child_count():
			(_active_digit_container.get_child(i) as Node3D).rotation.y = -TAU * wheel_ratio
		wheel_ratio = fmod(_total_distance, pow(10, i+1)) / pow(10, i+1)
		(_total_digit_container.get_child(i) as Node3D).rotation.y = -TAU * wheel_ratio


func _reset_active_miles(_presser) -> void:
	_active_distance = 0
	for child in _active_digit_container.get_children():
		(child as Node3D).rotation.y = 0
