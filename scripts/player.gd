extends CharacterBody3D

# Sensitivity
@export var look_sensitivity : float = 0.0004

# Player Settings
@export var auto_bhop : bool = true

# Gravity
@export var jump_velocity : float = 7.1

# Movement Speed
@export var walk_speed : float = 7.0
@export var sprint_speed : float = 8.5

# Movement Vector
var wish_dir := Vector3.ZERO

# Lerp
var lerp_speed : float = 15.0

# Headbob
var headbob_time : float = 0.0
const HEADBOB_AMPLITUDE : float = 0.06
const HEADBOB_FREQUENCY : float = 2.4

# Godot Nodes
@onready var camera_3d: Camera3D = $Head/Camera3D


# Set Movement Speed
func get_move_speed() -> float:
	return sprint_speed if Input.is_action_pressed("sprint") else walk_speed


# Handle Mouse Capture + Mouse Movement
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			rotate_y(-event.relative.x * look_sensitivity)
			camera_3d.rotate_x(-event.relative.y * look_sensitivity)
			camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-90), deg_to_rad(90))


# Headbob handling
func _headbob_effect(delta):
	headbob_time += self.velocity.length() * delta

	if wish_dir != Vector3.ZERO:
		camera_3d.position.x = lerp(camera_3d.position.x, HEADBOB_AMPLITUDE * sin(headbob_time * HEADBOB_FREQUENCY * 0.5), lerp_speed * delta)
		camera_3d.position.y = lerp(camera_3d.position.y, HEADBOB_AMPLITUDE * sin(headbob_time * HEADBOB_FREQUENCY), lerp_speed * delta)
	else:
		camera_3d.position.x = lerp(camera_3d.position.x, 0.0, lerp_speed * delta)
		camera_3d.position.y = lerp(camera_3d.position.y, 0.0, lerp_speed * delta)


# Handling Ground Movement
func _handle_ground_physics(delta) -> void:
	var target_speed = get_move_speed()
	self.velocity.x = wish_dir.x * target_speed
	self.velocity.z = wish_dir.z * target_speed
		
	_headbob_effect(delta)


# Handling Air Movement
func _handle_air_physics(delta) -> void:
	self.velocity += get_gravity() * delta


# Handling Player Movement
func _physics_process(delta: float) -> void:
	# Get player movement vector based on input vector
	var input_dir = Input.get_vector("left", "right", "forward", "backward").normalized()

	if input_dir != Vector2.ZERO:
		wish_dir = lerp(wish_dir, (self.transform.basis * Vector3(input_dir.x, 0, input_dir.y)), lerp_speed * delta)
	else:
		wish_dir = Vector3.ZERO

	# Ground Movement
	if is_on_floor():
		# Jump
		if Input.is_action_just_pressed("jump") or (auto_bhop and Input.is_action_pressed(("jump"))):
			self.velocity.y = jump_velocity
		_handle_ground_physics(delta)

	# Air Movement
	else:
		_handle_air_physics(delta)

	# Update body with current velocity and slides along collisions
	move_and_slide()
