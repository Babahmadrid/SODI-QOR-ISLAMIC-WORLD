extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 5.0
var gravity: float = 18.0
var move_input: Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_dir := move_input
    if input_dir.length() < 0.1:
        input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

    var direction := Vector3(input_dir.x, 0.0, input_dir.y)
    if direction.length() > 1.0:
        direction = direction.normalized()

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    move_and_slide()
