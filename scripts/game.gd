extends Node3D

var player: CharacterBody3D
var ustadz: Node3D
var camera: Camera3D
var stats_label: Label
var quest_label: Label
var xp := 0
var stars := 0

func _ready() -> void:
    _build_world()
    _build_player()
    _build_ustadz()
    _build_hud()
    _update_stats()

func _process(_delta: float) -> void:
    if camera and player:
        var target := player.global_position + Vector3(0.0, 1.35, 0.0)
        var desired := player.global_position + Vector3(0.0, 4.2, 6.8)
        camera.global_position = camera.global_position.lerp(desired, 0.09)
        camera.look_at(target, Vector3.UP)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.82, 1.0)
    environment.ambient_light_energy = 0.9
    world_env.environment = environment
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -30.0, 0.0)
    sun.light_energy = 1.25
    add_child(sun)

    var ground := StaticBody3D.new()
    var ground_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(90.0, 90.0)
    ground_mesh.mesh = plane
    ground_mesh.material_override = _material(Color(0.32, 0.66, 0.39))
    ground.add_child(ground_mesh)
    var ground_collision := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(90.0, 0.3, 90.0)
    ground_collision.shape = ground_shape
    ground_collision.position.y = -0.15
    ground.add_child(ground_collision)
    add_child(ground)

    _add_path(Vector3(0.0, 0.025, 0.0), Vector3(5.0, 0.05, 54.0))
    _add_path(Vector3(0.0, 0.03, -10.0), Vector3(48.0, 0.06, 4.0))
    _build_mosque(Vector3(-12.0, 0.0, -13.0))
    _build_school(Vector3(13.0, 0.0, -13.0))
    _build_library(Vector3(-13.0, 0.0, 13.0))
    _build_garden(Vector3(13.0, 0.0, 13.0))

    for i in range(9):
        _make_tree(Vector3(-24.0 + float(i) * 6.0, 0.0, 25.0))
        _make_tree(Vector3(-24.0 + float(i) * 6.0, 0.0, -27.0))
    _make_tree(Vector3(-25.0, 0.0, -4.0))
    _make_tree(Vector3(25.0, 0.0, 4.0))
    _make_tree(Vector3(-25.0, 0.0, 12.0))
    _make_tree(Vector3(25.0, 0.0, -12.0))

func _build_mosque(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _add_box(root, Vector3(0.0, 2.0, 0.0), Vector3(10.0, 4.0, 8.0), Color(0.91, 0.95, 1.0), true)
    _add_box(root, Vector3(0.0, 4.15, 0.0), Vector3(10.8, 0.35, 8.8), Color(0.08, 0.35, 0.72))
    _add_sphere(root, Vector3(0.0, 5.4, 0.0), Vector3(2.2, 2.0, 2.2), Color(0.05, 0.48, 0.88))
    for x in [-4.2, 4.2]:
        for z in [-3.2, 3.2]:
            _add_box(root, Vector3(x, 2.1, z), Vector3(0.35, 4.2, 0.35), Color(0.96, 0.78, 0.32))
    for x in [-5.8, 5.8]:
        _add_cylinder(root, Vector3(x, 3.0, 0.0), 0.38, 6.0, Color(0.91, 0.95, 1.0))
        _add_sphere(root, Vector3(x, 6.2, 0.0), Vector3(0.55, 0.7, 0.55), Color(0.05, 0.48, 0.88))
        _add_cylinder(root, Vector3(x, 6.85, 0.0), 0.07, 0.8, Color(1.0, 0.78, 0.2))
    _add_label("MASJID SODI-QOR", pos + Vector3(0.0, 8.0, 0.0))

func _build_school(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _add_box(root, Vector3(0.0, 2.0, 0.0), Vector3(11.0, 4.0, 8.0), Color(1.0, 0.78, 0.35), true)
    _add_box(root, Vector3(0.0, 4.15, 0.0), Vector3(11.6, 0.35, 8.6), Color(0.12, 0.42, 0.78))
    for x in [-3.7, 0.0, 3.7]:
        _add_box(root, Vector3(x, 2.3, -4.08), Vector3(1.6, 1.5, 0.12), Color(0.35, 0.78, 0.98))
    _add_box(root, Vector3(0.0, 1.2, 4.1), Vector3(2.0, 2.4, 0.18), Color(0.42, 0.25, 0.14))
    _add_label("SEKOLAH SODI-QOR", pos + Vector3(0.0, 5.5, 0.0))

func _build_library(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _add_box(root, Vector3(0.0, 1.8, 0.0), Vector3(9.0, 3.6, 7.0), Color(0.55, 0.79, 0.96), true)
    _add_box(root, Vector3(0.0, 3.75, 0.0), Vector3(9.6, 0.3, 7.6), Color(0.12, 0.35, 0.68))
    _add_box(root, Vector3(0.0, 1.5, 3.58), Vector3(2.0, 2.8, 0.15), Color(0.35, 0.22, 0.12))
    _add_label("PERPUSTAKAAN ILMU", pos + Vector3(0.0, 5.2, 0.0))

func _build_garden(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _add_box(root, Vector3(0.0, 0.12, 0.0), Vector3(11.0, 0.24, 9.0), Color(0.48, 0.78, 0.47))
    for x in [-3.5, 3.5]:
        for z in [-2.5, 2.5]:
            _make_tree(pos + Vector3(x, 0.0, z))
    _add_label("TAMAN AKHLAK", pos + Vector3(0.0, 3.5, 0.0))

func _make_tree(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _add_cylinder(root, Vector3(0.0, 1.1, 0.0), 0.28, 2.2, Color(0.38, 0.22, 0.12))
    _add_sphere(root, Vector3(0.0, 2.8, 0.0), Vector3(1.45, 1.5, 1.45), Color(0.12, 0.48, 0.22))

func _add_path(pos: Vector3, dimensions: Vector3) -> void:
    _add_box(self, pos, dimensions, Color(0.82, 0.76, 0.62))

func _add_box(parent: Node, pos: Vector3, dimensions: Vector3, color: Color, solid: bool = false) -> void:
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = dimensions
    mesh_instance.mesh = box
    mesh_instance.position = pos
    mesh_instance.material_override = _material(color)
    parent.add_child(mesh_instance)
    if solid:
        var body := StaticBody3D.new()
        body.position = pos
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = dimensions
        collision.shape = shape
        body.add_child(collision)
        parent.add_child(body)

func _add_sphere(parent: Node, pos: Vector3, dimensions: Vector3, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    mesh_instance.mesh = sphere
    mesh_instance.position = pos
    mesh_instance.scale = dimensions
    mesh_instance.material_override = _material(color)
    parent.add_child(mesh_instance)

func _add_cylinder(parent: Node, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = radius
    cylinder.bottom_radius = radius
    cylinder.height = height
    mesh_instance.mesh = cylinder
    mesh_instance.position = pos
    mesh_instance.material_override = _material(color)
    parent.add_child(mesh_instance)

func _add_label(text_value: String, pos: Vector3) -> void:
    var marker := Label3D.new()
    marker.text = text_value
    marker.position = pos
    marker.font_size = 40
    marker.pixel_size = 0.012
    marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    marker.modulate = Color(0.06, 0.14, 0.25)
    add_child(marker)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Aisyah_Player"
    player.position = Vector3(0.0, 0.1, 4.0)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.65
    collision.shape = shape
    collision.position.y = 0.82
    player.add_child(collision)

    # Aisyah: hijab peach, gaun biru muda, gelang warna-warni dan sepatu putih.
    # Wajah dan hijab berlapis dengan bagian kain yang turun ke bahu.
    _add_sphere(player, Vector3(0.0, 1.48, 0.12), Vector3(0.39, 0.43, 0.36), Color(0.96, 0.68, 0.53))
    _add_sphere(player, Vector3(0.0, 1.68, -0.10), Vector3(0.48, 0.48, 0.43), Color(0.96, 0.57, 0.45))
    _add_sphere(player, Vector3(-0.34, 1.23, -0.02), Vector3(0.22, 0.48, 0.30), Color(0.96, 0.57, 0.45))
    _add_sphere(player, Vector3(0.34, 1.23, -0.02), Vector3(0.22, 0.48, 0.30), Color(0.96, 0.57, 0.45))
    _add_sphere(player, Vector3(0.0, 1.12, 0.25), Vector3(0.37, 0.38, 0.22), Color(0.96, 0.57, 0.45))
    _add_box(player, Vector3(0.0, 0.79, 0.0), Vector3(0.90, 1.10, 0.62), Color(0.42, 0.70, 0.96))
    _add_sphere(player, Vector3(-0.15, 1.49, 0.445), Vector3(0.085, 0.105, 0.045), Color(0.99, 0.98, 0.94))
    _add_sphere(player, Vector3(0.15, 1.49, 0.445), Vector3(0.085, 0.105, 0.045), Color(0.99, 0.98, 0.94))
    _add_sphere(player, Vector3(-0.15, 1.49, 0.482), Vector3(0.043, 0.065, 0.025), Color(0.12, 0.07, 0.05))
    _add_sphere(player, Vector3(0.15, 1.49, 0.482), Vector3(0.043, 0.065, 0.025), Color(0.12, 0.07, 0.05))
    _add_sphere(player, Vector3(-0.15, 1.49, 0.505), Vector3(0.018, 0.028, 0.012), Color(1.0, 1.0, 1.0))
    _add_sphere(player, Vector3(0.15, 1.49, 0.505), Vector3(0.018, 0.028, 0.012), Color(1.0, 1.0, 1.0))
    _add_sphere(player, Vector3(0.0, 1.37, 0.49), Vector3(0.035, 0.045, 0.025), Color(0.88, 0.53, 0.42))
    _add_box(player, Vector3(-0.53, 0.82, 0.0), Vector3(0.18, 0.86, 0.20), Color(0.42, 0.70, 0.96))
    _add_box(player, Vector3(0.53, 0.82, 0.0), Vector3(0.18, 0.86, 0.20), Color(0.42, 0.70, 0.96))
    _add_sphere(player, Vector3(-0.54, 0.35, 0.08), Vector3(0.13, 0.14, 0.13), Color(0.96, 0.68, 0.53))
    _add_sphere(player, Vector3(0.54, 0.35, 0.08), Vector3(0.13, 0.14, 0.13), Color(0.96, 0.68, 0.53))
    _add_box(player, Vector3(-0.22, 0.16, 0.02), Vector3(0.28, 0.25, 0.30), Color(0.96, 0.68, 0.53))
    _add_box(player, Vector3(0.22, 0.16, 0.02), Vector3(0.28, 0.25, 0.30), Color(0.96, 0.68, 0.53))
    _add_box(player, Vector3(-0.22, 0.04, 0.12), Vector3(0.34, 0.12, 0.48), Color(0.97, 0.97, 0.94))
    _add_box(player, Vector3(0.22, 0.04, 0.12), Vector3(0.34, 0.12, 0.48), Color(0.97, 0.97, 0.94))
    # Mata dan senyum menghadap ke arah depan (+Z).
    _add_sphere(player, Vector3(-0.15, 1.48, 0.445), Vector3(0.055, 0.075, 0.035), Color(0.12, 0.08, 0.06))
    _add_sphere(player, Vector3(0.15, 1.48, 0.445), Vector3(0.055, 0.075, 0.035), Color(0.12, 0.08, 0.06))
    _add_box(player, Vector3(0.0, 1.32, 0.445), Vector3(0.12, 0.025, 0.025), Color(0.65, 0.20, 0.18))

    player.set_script(load("res://scripts/player.gd"))
    add_child(player)

    camera = Camera3D.new()
    camera.current = true
    camera.position = Vector3(0.0, 4.2, 6.8)
    camera.fov = 58.0
    add_child(camera)

func _build_ustadz() -> void:
    ustadz = Node3D.new()
    ustadz.name = "Ustadz_Pembimbing"
    ustadz.position = Vector3(2.5, 0.0, -3.0)
    add_child(ustadz)
    # Ustadz: peci putih bermotif sederhana, jaket merah, baju putih, sarung gelap, sandal.
    _add_box(ustadz, Vector3(0.0, 0.96, 0.0), Vector3(0.82, 0.94, 0.48), Color(0.82, 0.06, 0.10))
    _add_box(ustadz, Vector3(0.0, 0.98, 0.26), Vector3(0.30, 0.78, 0.035), Color(0.96, 0.96, 0.92))
    _add_box(ustadz, Vector3(0.0, 0.38, 0.0), Vector3(0.76, 0.78, 0.50), Color(0.13, 0.12, 0.16))
    # Motif sarung geometris sederhana.
    for y in [0.12, 0.30, 0.48, 0.66]:
        _add_box(ustadz, Vector3(0.0, y, 0.258), Vector3(0.72, 0.025, 0.025), Color(0.72, 0.66, 0.58))
    for x in [-0.24, 0.0, 0.24]:
        _add_box(ustadz, Vector3(x, 0.40, 0.267), Vector3(0.025, 0.48, 0.025), Color(0.72, 0.66, 0.58))
    _add_sphere(ustadz, Vector3(0.0, 1.78, 0.05), Vector3(0.36, 0.40, 0.34), Color(0.70, 0.43, 0.30))
    _add_cylinder(ustadz, Vector3(0.0, 2.04, -0.01), 0.34, 0.16, Color(0.96, 0.96, 0.92))
    # Garis silang pada peci putih sebagai motif kain.
    for x in [-0.20, -0.10, 0.0, 0.10, 0.20]:
        _add_box(ustadz, Vector3(x, 2.125, 0.0), Vector3(0.018, 0.012, 0.58), Color(0.55, 0.48, 0.62))
    for z in [-0.20, -0.10, 0.0, 0.10, 0.20]:
        _add_box(ustadz, Vector3(0.0, 2.126, z), Vector3(0.58, 0.012, 0.018), Color(0.55, 0.48, 0.62))
    _add_box(ustadz, Vector3(-0.48, 1.00, 0.0), Vector3(0.20, 0.88, 0.24), Color(0.82, 0.06, 0.10))
    _add_box(ustadz, Vector3(0.48, 1.00, 0.0), Vector3(0.20, 0.88, 0.24), Color(0.82, 0.06, 0.10))
    _add_sphere(ustadz, Vector3(-0.48, 0.50, 0.08), Vector3(0.13, 0.14, 0.13), Color(0.70, 0.43, 0.30))
    _add_sphere(ustadz, Vector3(0.48, 0.50, 0.08), Vector3(0.13, 0.14, 0.13), Color(0.70, 0.43, 0.30))
    _add_box(ustadz, Vector3(-0.20, 0.10, 0.12), Vector3(0.28, 0.18, 0.40), Color(0.70, 0.43, 0.30))
    _add_box(ustadz, Vector3(0.20, 0.10, 0.12), Vector3(0.28, 0.18, 0.40), Color(0.70, 0.43, 0.30))
    _add_box(ustadz, Vector3(-0.20, 0.035, 0.20), Vector3(0.34, 0.08, 0.46), Color(0.20, 0.12, 0.08))
    _add_box(ustadz, Vector3(0.20, 0.035, 0.20), Vector3(0.34, 0.08, 0.46), Color(0.20, 0.12, 0.08))
    _add_sphere(ustadz, Vector3(-0.13, 1.80, 0.355), Vector3(0.045, 0.065, 0.025), Color(0.10, 0.07, 0.05))
    _add_sphere(ustadz, Vector3(0.13, 1.80, 0.355), Vector3(0.045, 0.065, 0.025), Color(0.10, 0.07, 0.05))
    _add_box(ustadz, Vector3(0.0, 1.66, 0.37), Vector3(0.12, 0.025, 0.025), Color(0.28, 0.10, 0.08))
    _add_label("USTADZ - DEKATI UNTUK BELAJAR", ustadz.position + Vector3(0.0, 2.55, 0.0))

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(14.0, 12.0)
    panel.custom_minimum_size = Vector2(270.0, 76.0)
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

    var joystick := Control.new()
    joystick.set_script(load("res://scripts/virtual_joystick.gd"))
    joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    joystick.offset_left = 24.0
    joystick.offset_top = -174.0
    joystick.offset_right = 174.0
    joystick.offset_bottom = -24.0
    joystick.direction_changed.connect(_on_joystick_changed)
    layer.add_child(joystick)

    var jump_button := Button.new()
    jump_button.text = "LOMPAT"
    jump_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    jump_button.offset_left = -154.0
    jump_button.offset_top = -92.0
    jump_button.offset_right = -24.0
    jump_button.offset_bottom = -24.0
    jump_button.pressed.connect(_on_jump_pressed)
    layer.add_child(jump_button)

    var explore_button := Button.new()
    explore_button.text = "INTERAKSI"
    explore_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    explore_button.offset_left = -154.0
    explore_button.offset_top = -170.0
    explore_button.offset_right = -24.0
    explore_button.offset_bottom = -102.0
    explore_button.pressed.connect(_on_interact_pressed)
    layer.add_child(explore_button)

func _on_joystick_changed(value: Vector2) -> void:
    if player:
        player.move_input = value

func _on_jump_pressed() -> void:
    if player and player.is_on_floor():
        player.velocity.y = player.jump_velocity

func _on_interact_pressed() -> void:
    if player and ustadz and player.global_position.distance_to(ustadz.global_position) < 5.0:
        quest_label.text = "USTADZ: Assalamu'alaikum! Ayo belajar doa harian dan adab."
        xp += 10
        stars += 1
        _update_stats()
    else:
        quest_label.text = "Dekati Ustadz berjaket merah untuk memulai pelajaran."

func _update_stats() -> void:
    if stats_label:
        stats_label.text = "XP: %d     Bintang: %d" % [xp, stars]

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.85
    return material
