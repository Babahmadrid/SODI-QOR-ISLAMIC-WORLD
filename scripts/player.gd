extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 5.0
@export var turn_speed: float = 10.0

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

    # Putar badan ke arah gerak secara halus, tanpa mengubah sistem joystick.
    if direction.length_squared() > 0.01:
        var target_rotation := atan2(direction.x, direction.z)
        rotation.y = lerp_angle(rotation.y, target_rotation, min(delta * turn_speed, 1.0))

    move_and_slide()
