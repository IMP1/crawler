class_name Player3D
extends CharacterBody3D

@export var footstep_sound: Array[AudioStream]

@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var run_speed: float = 5.5
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var walk_speed: float = 3
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var crouch_speed: float = 1.8
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var jump_velocity: float = 7
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var footstep_distance: float = 2.1

var ignoring_movement: bool = false
var ignoring_looking: bool = false
var ignoring_inputs: bool = false
var ignoring_physics: bool = false

var speed: float = walk_speed
var landing_velocity: float
var distance_since_last_step: float = 0

@onready var _camera_pivot := $CameraPivot as Node3D
@onready var _interaction_ray := $CameraPivot/InteractionRay as RayCast3D
@onready var _helmet := $CanvasLayer/Helmet as Control


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_hide_helmet()


func _unhandled_input(event: InputEvent) -> void:
	# TODO: Handle input actions rather than raw InputEventMouseMotion
	if event is InputEventMouseMotion and not ignoring_looking:
		var sensitivity := 1.0 # TODO: Get sensitivity
		var motion := (event as InputEventMouseMotion).relative * sensitivity
		rotation_degrees.y -= motion.x / 10
		_camera_pivot.rotation_degrees.x -= motion.y / 10
		_camera_pivot.rotation_degrees.x = clampf(_camera_pivot.rotation_degrees.x, -80, 90)
	if event.is_action_pressed(&"interact") and not ignoring_inputs:
		_try_interact()


func _process(_delta: float) -> void:
	if not ignoring_looking:
		var camera_motion := Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
		var sensitivity := 1.0
		rotation_degrees.y -= camera_motion.x * sensitivity
		_camera_pivot.rotation_degrees.x -= camera_motion.y * sensitivity
		_camera_pivot.rotation_degrees.x = clampf(_camera_pivot.rotation_degrees.x, -80, 90)
	if _interaction_ray.is_colliding():
		pass # TODO: Highlight interactable


func _physics_process(delta: float) -> void:
	if ignoring_physics:
		return
	
	if not is_on_floor():
		velocity += get_gravity() * 2 * delta
		landing_velocity = -velocity.y
		distance_since_last_step = 0
		
	if not ignoring_movement:
		var input_dir := Vector2.ZERO
		if Input.is_action_pressed(&"move_forward"):
			input_dir.y -= 1
		if Input.is_action_pressed(&"move_backward"):
			input_dir.y += 1
		if Input.is_action_pressed(&"move_left"):
			input_dir.x -= 1
		if Input.is_action_pressed(&"move_right"):
			input_dir.x += 1
		var direction := (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
	move_and_slide()


func _try_interact() -> void:
	if not _interaction_ray.is_colliding():
		return
	var collider := _interaction_ray.get_collider()
	if collider is Button3D:
		(collider as Button3D).press(self)
	if collider is DraggableButton3D:
		(collider as DraggableButton3D).press(self)


func _show_helmet() -> void:
	_helmet.show()


func _hide_helmet() -> void:
	_helmet.hide()
