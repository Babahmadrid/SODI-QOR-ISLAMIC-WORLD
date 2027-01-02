extends Node3D
## Drives imported GLB character animations from its CharacterBody3D parent.

@export var walk_speed_threshold: float = 0.18
@export var playback_speed: float = 1.0
@export var reference_walk_speed: float = 3.2
@export var min_walk_animation_speed: float = 0.65
@export var max_walk_animation_speed: float = 1.8

var animation_player: AnimationPlayer
var idle_animation: StringName = &""
var walk_animation: StringName = &""
var current_animation: StringName = &""

func _ready() -> void:
	animation_player = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		push_warning("Character animation driver: AnimationPlayer tidak ditemukan.")
		return

	var names := animation_player.get_animation_list()
	for raw_name in names:
		var clip := String(raw_name).to_lower()
		if walk_animation == &"" and (clip.contains("walk") or clip.contains("walking") or clip.contains("run") or clip.contains("move")):
			walk_animation = StringName(raw_name)
		if idle_animation == &"" and (clip.contains("idle") or clip.contains("stand") or clip.contains("breath")):
			idle_animation = StringName(raw_name)

	if idle_animation == &"" and names.size() > 0:
		idle_animation = StringName(names[0])

	if walk_animation != &"":
		var walk_clip := animation_player.get_animation(walk_animation)
		if walk_clip != null:
			walk_clip.loop_mode = Animation.LOOP_LINEAR
			_correct_walk_arm_pose(walk_clip)

	if idle_animation != &"" and idle_animation != walk_animation:
		var idle_clip := animation_player.get_animation(idle_animation)
		if idle_clip != null:
			idle_clip.loop_mode = Animation.LOOP_LINEAR

	if idle_animation != &"":
		_play(idle_animation)
	else:
		push_warning("Animasi idle tidak ditemukan. Daftar animasi: " + ", ".join(names))

	if walk_animation == &"":
		push_warning("Animasi berjalan tidak ditemukan. Daftar animasi: " + ", ".join(names))

func _correct_walk_arm_pose(clip: Animation) -> void:
	# The imported walk clip holds Aisyah's upper arms too far behind her torso.
	# Apply a stronger forward shoulder correction to every keyed pose while preserving
	# the original left/right swing, elbow motion, and timing.
	for track_index in range(clip.get_track_count()):
		if clip.track_get_type(track_index) != Animation.TYPE_ROTATION_3D:
			continue
		var track_path := String(clip.track_get_path(track_index))
		var is_upper_arm := track_path.contains("LeftUpperArm") or track_path.contains("RightUpperArm")
		if not is_upper_arm:
			continue
		for key_index in range(clip.track_get_key_count(track_index)):
			var key_value: Variant = clip.track_get_key_value(track_index, key_index)
			if key_value is Quaternion:
				var original := key_value as Quaternion
				var forward_bias := Quaternion(Vector3.RIGHT, 0.55)
				clip.track_set_key_value(track_index, key_index, forward_bias * original)

func _process(_delta: float) -> void:
	if animation_player == null or not is_instance_valid(animation_player):
		return

	var ancestor: Node = get_parent()
	while ancestor != null and not (ancestor is CharacterBody3D):
		ancestor = ancestor.get_parent()
	var actor := ancestor as CharacterBody3D
	if actor == null:
		return

	var horizontal_speed := Vector2(actor.velocity.x, actor.velocity.z).length()
	if horizontal_speed >= walk_speed_threshold and walk_animation != &"":
		_play(walk_animation)
		# Match the cadence of the imported arm-and-leg cycle to actual travel
		# speed. All limbs remain in the same authored clip and phase.
		var speed_ratio := horizontal_speed / maxf(reference_walk_speed, 0.01)
		animation_player.speed_scale = playback_speed * clampf(
			speed_ratio,
			min_walk_animation_speed,
			max_walk_animation_speed
		)
	elif idle_animation != &"":
		_play(idle_animation)
		animation_player.speed_scale = 1.0

func _play(clip: StringName) -> void:
	if clip == current_animation:
		return
	current_animation = clip
	animation_player.play(clip, 0.18, playback_speed)
