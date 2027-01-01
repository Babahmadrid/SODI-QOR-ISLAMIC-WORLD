extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var stats_label: Label
var quest_label: Label
var xp := 0
var stars := 0

func _ready() -> void:
    _build_world()
    _build_player()
    _build_hud()
    _update_stats()

func _process(_delta: float) -> void:
    if camera and player:
        var target := player.global_position + Vector3(0.0, 1.2, 0.0)
        var desired := player.global_position + Vector3(0.0, 5.0, 8.0)
        camera.global_position = camera.global_position.lerp(desired, 0.08)
        camera.look_at(target, Vector3.UP)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.82, 1.0)
    environment.ambient_light_energy = 0.8
    world_env.environment = environment
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -30.0, 0.0)
    sun.light_energy = 1.2
    add_child(sun)

    var ground := StaticBody3D.new()
    ground.name = "Ground"
    var ground_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(70.0, 70.0)
    ground_mesh.mesh = plane
    ground_mesh.material_override = _material(Color(0.35, 0.68, 0.42))
    ground.add_child(ground_mesh)
    var ground_collision := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(70.0, 0.3, 70.0)
    ground_collision.shape = ground_shape
    ground_collision.position.y = -0.15
    ground.add_child(ground_collision)
    add_child(ground)

    _make_building("MASJID SODI-QOR", Vector3(-10.0, 0.0, -12.0), Color(0.88, 0.93, 1.0), Vector3(8.0, 5.0, 7.0))
    _make_building("SEKOLAH SODI-QOR", Vector3(11.0, 0.0, -10.0), Color(1.0, 0.82, 0.42), Vector3(9.0, 4.0, 7.0))
    _make_building("PERPUSTAKAAN ILMU", Vector3(-12.0, 0.0, 10.0), Color(0.55, 0.78, 0.96), Vector3(8.0, 4.0, 7.0))
    _make_building("TAMAN AKHLAK", Vector3(12.0, 0.0, 11.0), Color(0.52, 0.82, 0.55), Vector3(8.0, 3.0, 7.0))

func _make_building(title_text: String, pos: Vector3, color: Color, dimensions: Vector3) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = dimensions
    mesh_instance.mesh = box
    mesh_instance.position.y = dimensions.y * 0.5
    mesh_instance.material_override = _material(color)
    body.add_child(mesh_instance)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    collision.shape = shape
    collision.position.y = dimensions.y * 0.5
    body.add_child(collision)
    add_child(body)

    var marker := Label3D.new()
    marker.text = title_text
    marker.position = pos + Vector3(0.0, dimensions.y + 1.0, 0.0)
    marker.font_size = 42
    marker.pixel_size = 0.01
    marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    marker.modulate = Color(0.08, 0.16, 0.28)
    add_child(marker)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0.0, 1.2, 4.0)

    var capsule_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    capsule_mesh.mesh = capsule
    capsule_mesh.material_override = _material(Color(0.12, 0.48, 0.95))
    player.add_child(capsule_mesh)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.8
    collision.shape = shape
    player.add_child(collision)

    var controller := load("res://scripts/player.gd")
    player.set_script(controller)
    add_child(player)

    camera = Camera3D.new()
    camera.current = true
    camera.position = Vector3(0.0, 5.0, 8.0)
    add_child(camera)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var panel := PanelContainer.new()
    panel.position = Vector2(14.0, 12.0)
    panel.custom_minimum_size = Vector2(270.0, 88.0)
    layer.add_child(panel)

    var info := VBoxContainer.new()
    panel.add_child(info)
    var heading := Label.new()
    heading.text = "SODI-QOR ISLAMIC WORLD"
    heading.add_theme_font_size_override("font_size", 17)
    info.add_child(heading)
    stats_label = Label.new()
    info.add_child(stats_label)

    quest_label = Label.new()
    quest_label.text = "MISI: Jelajahi dunia dan kunjungi Masjid SODI-QOR!"
    quest_label.position = Vector2(300.0, 18.0)
    quest_label.add_theme_font_size_override("font_size", 16)
    layer.add_child(quest_label)

    var joystick_script = load("res://scripts/virtual_joystick.gd")
    var joystick := Control.new()
    joystick.set_script(joystick_script)
    joystick.position = Vector2(24.0, 350.0)
    joystick.custom_minimum_size = Vector2(150.0, 150.0)
    joystick.size = Vector2(150.0, 150.0)
    joystick.direction_changed.connect(_on_joystick_changed)
    layer.add_child(joystick)

    var jump_button := Button.new()
    jump_button.text = "LOMPAT"
    jump_button.position = Vector2(790.0, 415.0)
    jump_button.custom_minimum_size = Vector2(130.0, 60.0)
    jump_button.pressed.connect(_on_jump_pressed)
    layer.add_child(jump_button)

    var explore_button := Button.new()
    explore_button.text = "INTERAKSI"
    explore_button.position = Vector2(790.0, 340.0)
    explore_button.custom_minimum_size = Vector2(130.0, 60.0)
    explore_button.pressed.connect(_on_interact_pressed)
    layer.add_child(explore_button)

func _on_joystick_changed(value: Vector2) -> void:
    if player:
        player.move_input = value

func _on_jump_pressed() -> void:
    if player and player.is_on_floor():
        player.velocity.y = player.jump_velocity

func _on_interact_pressed() -> void:
    xp += 10
    stars += 1
    quest_label.text = "HEBAT! Kamu mendapat 10 XP dan 1 bintang. Terus belajar!"
    _update_stats()

func _update_stats() -> void:
    if stats_label:
        stats_label.text = "XP: %d     Bintang: %d" % [xp, stars]

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.85
    return material
