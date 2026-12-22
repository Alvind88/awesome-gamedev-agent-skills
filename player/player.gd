extends CharacterBody3D

@export var walk_speed: float = 8.0
@export var fly_speed: float = 16.0
@export var acceleration: float = 24.0
@export var air_acceleration: float = 10.0
@export var jump_velocity: float = 9.0
@export var fly_lift: float = 7.0
@export var camera_sensitivity: float = 0.003

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var yaw: float = 0.0
var pitch: float = -0.15
var double_jump_available: bool = true
var flying: bool = false
var captured_mouse: bool = true


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.make_current()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and captured_mouse:
		yaw -= event.screen_relative.x * camera_sensitivity
		pitch = clampf(pitch - event.screen_relative.y * camera_sensitivity, deg_to_rad(-80.0), deg_to_rad(65.0))
		_apply_camera_rotation()
	elif event.is_action_pressed("pause"):
		captured_mouse = not captured_mouse
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured_mouse else Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	_apply_gamepad_camera(delta)
	_apply_camera_rotation()

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (camera_pivot.global_transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	direction.y = 0.0
	direction = direction.normalized() if direction.length_squared() > 0.0 else Vector3.ZERO

	if is_on_floor():
		double_jump_available = true
		flying = false

	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = jump_velocity
			double_jump_available = true
		elif double_jump_available:
			velocity.y = jump_velocity
			double_jump_available = false

	if Input.is_action_pressed("fly"):
		flying = true

	var target_speed := fly_speed if flying else walk_speed
	var target_horizontal := direction * target_speed
	var horizontal_acceleration := air_acceleration if not is_on_floor() else acceleration
	velocity.x = move_toward(velocity.x, target_horizontal.x, horizontal_acceleration * delta)
	velocity.z = move_toward(velocity.z, target_horizontal.z, horizontal_acceleration * delta)

	if flying:
		velocity.y = move_toward(velocity.y, fly_lift, 12.0 * delta)
	elif not is_on_floor():
		velocity.y -= gravity * delta

	move_and_slide()

	if global_position.y < -30.0:
		global_position = Vector3(0.0, 3.0, 18.0)
		velocity = Vector3.ZERO


func _apply_camera_rotation() -> void:
	camera_pivot.rotation = Vector3(pitch, yaw, 0.0)


func _apply_gamepad_camera(delta: float) -> void:
	var camera_input := Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
	if camera_input.length_squared() > 0.0:
		yaw -= camera_input.x * 1.8 * delta
		pitch = clampf(pitch - camera_input.y * 1.8 * delta, deg_to_rad(-80.0), deg_to_rad(65.0))
