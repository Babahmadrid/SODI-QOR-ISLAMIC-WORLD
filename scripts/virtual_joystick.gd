extends Control

signal direction_changed(value: Vector2)

@export var radius: float = 58.0
var active := false
var direction := Vector2.ZERO
var knob_position := Vector2.ZERO

func _ready() -> void:
    custom_minimum_size = Vector2(150, 150)
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        active = event.pressed
        if active:
            _update_direction(event.position)
        else:
            direction = Vector2.ZERO
            knob_position = Vector2.ZERO
            direction_changed.emit(direction)
            queue_redraw()
    elif event is InputEventScreenDrag and active:
        _update_direction(event.position)

func _update_direction(pos: Vector2) -> void:
    var center := size * 0.5
    var offset := pos - center
    if offset.length() > radius:
        offset = offset.normalized() * radius
    knob_position = offset
    direction = Vector2(offset.x / radius, offset.y / radius)
    direction_changed.emit(direction)
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, radius, Color(0.08, 0.25, 0.48, 0.45))
    draw_arc(center, radius, 0.0, TAU, 48, Color(0.55, 0.85, 1.0, 0.9), 3.0)
    draw_circle(center + knob_position, 25.0, Color(0.15, 0.65, 1.0, 0.9))
