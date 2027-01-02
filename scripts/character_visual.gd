extends Node3D
## Stylized, rig-like character assembled from reusable 3D parts.
## Replaceable later with a skinned GLB without changing gameplay nodes.

@export_enum("aisyah", "ustadz") var character_kind: String = "aisyah"
@export var animation_enabled: bool = true

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var body: Node3D
var head: Node3D
var walk_clock := 0.0
var idle_clock := 0.0

const SKIN := Color(0.72, 0.43, 0.31)
const PEACH := Color(0.96, 0.57, 0.45)
const BLUE := Color(0.20, 0.53, 0.88)
const RED := Color(0.78, 0.07, 0.13)
const WHITE := Color(0.96, 0.96, 0.92)
const DARK := Color(0.12, 0.10, 0.12)

func _ready() -> void:
	_build_character()

func _process(delta: float) -> void:
	if not animation_enabled:
		return
	idle_clock += delta
	var moving := false
	if get_parent() is CharacterBody3D:
		var actor := get_parent() as CharacterBody3D
		moving = Vector2(actor.velocity.x, actor.velocity.z).length() > 0.25
	if moving:
		walk_clock += delta * 8.0
		var swing := sin(walk_clock) * 0.52
		left_arm.rotation.x = swing
		right_arm.rotation.x = -swing
		left_leg.rotation.x = -swing * 0.82
		right_leg.rotation.x = swing * 0.82
		body.position.y = 0.03 + abs(sin(walk_clock * 2.0)) * 0.045
	else:
		left_arm.rotation.x = lerp_angle(left_arm.rotation.x, 0.0, delta * 7.0)
		right_arm.rotation.x = lerp_angle(right_arm.rotation.x, 0.0, delta * 7.0)
		left_leg.rotation.x = lerp_angle(left_leg.rotation.x, 0.0, delta * 7.0)
		right_leg.rotation.x = lerp_angle(right_leg.rotation.x, 0.0, delta * 7.0)
		body.position.y = 0.025 + sin(idle_clock * 1.7) * 0.018
	if head:
		head.rotation.y = sin(idle_clock * 0.65) * 0.035

func _build_character() -> void:
	body = Node3D.new()
	body.name = "AnimatedBody"
	add_child(body)
	var is_ustadz := character_kind == "ustadz"
	var skin := SKIN if is_ustadz else Color(0.96, 0.68, 0.53)
	var outfit := RED if is_ustadz else BLUE
	var garment := _mat(outfit, 0.88)
	var skin_mat := _mat(skin, 0.72)
	var dark_mat := _mat(DARK, 0.55)
	var white_mat := _mat(WHITE, 0.8)

	# Legs and shoes: pivot nodes allow a simple walk cycle.
	left_leg = _pivot(body, Vector3(-0.20, 0.58, 0.0), "LeftLeg")
	right_leg = _pivot(body, Vector3(0.20, 0.58, 0.0), "RightLeg")
	var leg_mat := _mat(Color(0.22, 0.20, 0.24) if is_ustadz else Color(0.24, 0.48, 0.82))
	_capsule(left_leg, Vector3(0, -0.27, 0), 0.14, 0.62, leg_mat)
	_capsule(right_leg, Vector3(0, -0.27, 0), 0.14, 0.62, leg_mat)
	_sphere(left_leg, Vector3(0, -0.56, 0.10), Vector3(0.17, 0.09, 0.27), dark_mat)
	_sphere(right_leg, Vector3(0, -0.56, 0.10), Vector3(0.17, 0.09, 0.27), dark_mat)

	# Main clothing silhouette.
	if is_ustadz:
		_capsule(body, Vector3(0, 1.12, 0), 0.39, 1.12, garment)
		_capsule(body, Vector3(0, 0.66, 0), 0.39, 0.72, _mat(Color(0.18, 0.17, 0.20)))
		for y in [0.40, 0.58, 0.76, 0.94]:
			_box(body, Vector3(0, y, 0.355), Vector3(0.68, 0.018, 0.018), _mat(Color(0.78, 0.70, 0.53)))
	else:
		_capsule(body, Vector3(0, 0.91, 0), 0.43, 1.34, garment)
		# Hijab shoulder drape, kept separate from the face.
		_sphere(body, Vector3(0, 1.72, -0.06), Vector3(0.48, 0.53, 0.43), _mat(PEACH))
		_capsule(body, Vector3(0, 1.25, -0.10), 0.40, 0.98, _mat(PEACH))
		_sphere(body, Vector3(0, 0.94, 0.02), Vector3(0.46, 0.38, 0.34), _mat(PEACH))

	# Arms, sleeves, palms.
	left_arm = _pivot(body, Vector3(-0.43, 1.40, 0.0), "LeftArm")
	right_arm = _pivot(body, Vector3(0.43, 1.40, 0.0), "RightArm")
	_capsule(left_arm, Vector3(0, -0.30, 0), 0.14, 0.72, garment)
	_capsule(right_arm, Vector3(0, -0.30, 0), 0.14, 0.72, garment)
	_sphere(left_arm, Vector3(0, -0.68, 0.03), Vector3(0.13, 0.14, 0.13), skin_mat)
	_sphere(right_arm, Vector3(0, -0.68, 0.03), Vector3(0.13, 0.14, 0.13), skin_mat)

	# Head, face and facial details.
	head = Node3D.new()
	head.position = Vector3(0, 1.83, 0.06)
	head.name = "Head"
	body.add_child(head)
	_sphere(head, Vector3(0, 0, 0), Vector3(0.34, 0.39, 0.31), skin_mat)
	if is_ustadz:
		_capsule(head, Vector3(0, 0.34, -0.01), 0.31, 0.20, white_mat)
		_box(head, Vector3(0, 0.25, 0), Vector3(0.58, 0.045, 0.48), white_mat)
	else:
		_sphere(head, Vector3(0, 0.06, -0.12), Vector3(0.39, 0.43, 0.36), _mat(PEACH))
		_sphere(head, Vector3(0, -0.25, -0.04), Vector3(0.36, 0.30, 0.34), _mat(PEACH))
	# Eyes, highlights, nose and gentle smile.
	for x in [-0.125, 0.125]:
		_sphere(head, Vector3(x, 0.035, 0.285), Vector3(0.067, 0.085, 0.035), white_mat)
		_sphere(head, Vector3(x, 0.035, 0.315), Vector3(0.036, 0.052, 0.018), dark_mat)
		_sphere(head, Vector3(x - 0.012, 0.055, 0.331), Vector3(0.012, 0.016, 0.008), white_mat)
	_sphere(head, Vector3(0, -0.075, 0.30), Vector3(0.035, 0.026, 0.025), skin_mat)
	_box(head, Vector3(0, -0.17, 0.292), Vector3(0.095, 0.012, 0.012), _mat(Color(0.42, 0.15, 0.14)))
	if is_ustadz:
		# Short beard detail.
		_sphere(head, Vector3(0, -0.30, 0.20), Vector3(0.19, 0.16, 0.14), _mat(Color(0.20, 0.14, 0.11)))

func _pivot(parent: Node3D, pos: Vector3, node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	node.position = pos
	parent.add_child(node)
	return node

func _mat(color: Color, roughness: float = 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _sphere(parent: Node3D, pos: Vector3, scale_value: Vector3, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale_value
	instance.material_override = material
	parent.add_child(instance)

func _capsule(parent: Node3D, pos: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)

func _box(parent: Node3D, pos: Vector3, size_value: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size_value
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)
