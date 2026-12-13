class_name Crawler3D
extends Node3D

signal player_exited
signal player_entered

@export var _player: Player3D

var max_turning_speed := 18 # degrees per second
var max_speed := 10 # meters per second
var is_airlock_cycling: bool = false
var is_outer_airlock_open: bool = false
var is_inner_airlock_open: bool = false
var is_ramp_moving: bool = false
var is_ramp_down: bool = false
var is_parked: bool = true
var is_player_sitting: bool = false
var turning_speed: float = 0
var speed: float = 0

@onready var _crawler_model := $Body as Node3D
@onready var _airlock_button_inner_1 := $Buttons/InnerAirlock1/Area3D as Button3D
@onready var _airlock_button_inner_2 := $Buttons/InnerAirlock2/Area3D as Button3D
@onready var _airlock_button_outer_1 := $Buttons/OuterAirlock1/Area3D as Button3D
@onready var _airlock_button_outer_2 := $Buttons/OuterAirlock2/Area3D as Button3D
@onready var _driving_controls := $Controls/DrivingControls as DrivingControls3D
@onready var _mileometer := $Controls/Mileometer as Mileometer3D
@onready var _compass := $Controls/Compass as Compass3D # TODO: Set haywire when in a sandstorm
@onready var _chair_button := $Controls/Chair/Button3D as Button3D
@onready var _exit_raycast := $ExitPoint as RayCast3D
@onready var _entry_point := $EntryPoint as Node3D
@onready var _sitting_point := $SittingPoint as Node3D
@onready var _standing_point := $StandingPoint as Node3D


func _ready() -> void:
	_airlock_button_inner_1.pressed.connect(leave_crawler)
	_airlock_button_inner_2.pressed.connect(leave_crawler)
	_airlock_button_outer_1.pressed.connect(enter_crawler)
	_airlock_button_outer_2.pressed.connect(enter_crawler)
	_chair_button.pressed.connect(sit_down)
	_driving_controls.throttle_changed.connect(func(new_throttle: float) -> void: 
		var minval := -18#_driving_controls.throttle_button.min_y
		var maxval := 18#_driving_controls.throttle_button.max_y
		print("throttle at %.2f (from %.1f to %1.f)" % [new_throttle, minval, maxval])
		speed = -remap(new_throttle, minval, maxval, -max_speed, max_speed) # m/s
		print("speed changed to %.2f" % speed))
	_driving_controls.turning_speed_changed.connect(func(new_turn_speed: float) -> void: 
		var minval := _driving_controls.steering_wheel_button.min_x
		var maxval := _driving_controls.steering_wheel_button.max_x
		turning_speed = -remap(new_turn_speed, minval, maxval, -max_turning_speed, max_turning_speed)
		print("turn speed changed to %.2f" % turning_speed)) # degree/s


func _unhandled_input(event: InputEvent) -> void:
	if is_player_sitting and event.is_action_pressed("cancel"):
		stand_up(_player)


func _physics_process(delta: float) -> void:
	if speed:
		var direction := (global_transform.basis * Vector3.FORWARD).normalized()
		var velocity := Vector3(1, 0, 1) * direction * speed * delta
		_mileometer.increase_distance(velocity.length())
		global_position += velocity
	if turning_speed:
		rotation_degrees.y += turning_speed * delta


func leave_crawler(player: Player3D) -> void:
	if not _exit_raycast.is_colliding():
		push_error("Can't find the ground")
		return
	player._show_helmet()
	var ground_position := _exit_raycast.get_collision_point()
	player.global_position = ground_position
	player_exited.emit()


func enter_crawler(player: Player3D) -> void:
	player.global_position = _entry_point.global_position
	player._camera_pivot.rotation_degrees.x = 0
	player._hide_helmet()
	player_entered.emit()


func sit_down(player: Player3D) -> void:
	is_player_sitting = true
	player.ignoring_movement = true
	player.velocity = Vector3.ZERO
	player.global_position = _sitting_point.global_position
	player.rotation = _sitting_point.rotation


func stand_up(player: Player3D) -> void:
	player.global_position = _standing_point.global_position
	player.ignoring_movement = false
	is_player_sitting = false
