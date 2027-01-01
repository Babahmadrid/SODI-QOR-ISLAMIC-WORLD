extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 5.0
var gravity: float = 18.0
var move_input: Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    var direction := Vector3(move_input.x, 0.0, move_input.y)
    if direction.length() > 1.0:
        direction = direction.normalized()

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    move_and_slide()
