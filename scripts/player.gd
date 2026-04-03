extends CharacterBody3D

@export var walk_speed: float = 10.0
@export var sprint_speed: float = 16.0
@export var crouch_speed: float = 5.0
@export var acceleration: float = 5.0
@export var gravity: float = 9.8
@export var jump_power: float = 5.0
@export var mouse_sensitivity: float = 0.3

@export var crouch_height_reduction: float = 1.0
@export var crouch_transition_speed: float = 10.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var camera_x_rotation: float = 0.0

var current_speed: float = walk_speed
var original_head_y: float = 0.0

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	original_head_y = head.position.y

func _input(event):
	if Input.is_action_just_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))

		var x_delta = event.relative.y * mouse_sensitivity
		camera_x_rotation = clamp(camera_x_rotation + x_delta, -90.0, 90.0)
		camera.rotation_degrees.x = -camera_x_rotation

func _physics_process(delta):
	# --- BEGIN: Logika Sprinting & Crouching ---
	var is_crouching = Input.is_action_pressed("crouch")
	var is_sprinting = Input.is_action_pressed("sprint")
	
	if is_crouching:
		current_speed = crouch_speed
		# Bergerak turun (animasi sederhana menggunakan lerp)
		head.position.y = lerp(head.position.y, original_head_y - crouch_height_reduction, crouch_transition_speed * delta)
	else:
		if is_sprinting:
			current_speed = sprint_speed
		else:
			current_speed = walk_speed
		
		# Bergerak naik mengembalikan posisi kepala saat berdiri berjalan/lari
		head.position.y = lerp(head.position.y, original_head_y, crouch_transition_speed * delta)
	# --- END: Logika Sprinting & Crouching ---

	var movement_vector = Vector3.ZERO

	if Input.is_action_pressed("movement_forward"):
		movement_vector -= head.basis.z
	if Input.is_action_pressed("movement_backward"):
		movement_vector += head.basis.z
	if Input.is_action_pressed("movement_left"):
		movement_vector -= head.basis.x
	if Input.is_action_pressed("movement_right"):
		movement_vector += head.basis.x

	movement_vector = movement_vector.normalized()

	velocity.x = lerp(velocity.x, movement_vector.x * current_speed, acceleration * delta)
	velocity.z = lerp(velocity.z, movement_vector.z * current_speed, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_power

	move_and_slide()
