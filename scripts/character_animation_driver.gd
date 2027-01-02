extends Node3D
## Drives imported GLB character animations from its CharacterBody3D parent.

@export var walk_speed_threshold: float = 0.18
@export var playback_speed: float = 1.0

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
	if idle_animation != &"":
		_play(idle_animation)

	if walk_animation != &"":
		# GLB tertentu mengimpor klip berjalan sebagai sekali putar.
		# Paksa loop agar langkah terus berulang selama joystick ditekan.
		var walk_clip := animation_player.get_animation(walk_animation)
		if walk_clip != null:
			walk_clip.loop_mode = Animation.LOOP_LINEAR

	if idle_animation != &"" and idle_animation != walk_animation:
		var idle_clip := animation_player.get_animation(idle_animation)
		if idle_clip != null:
			idle_clip.loop_mode = Animation.LOOP_LINEAR

	if walk_animation == &"":
		push_warning("Animasi berjalan tidak ditemukan. Daftar animasi: " + ", ".join(names))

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
	elif idle_animation != &"":
		_play(idle_animation)

func _play(clip: StringName) -> void:
	if clip == current_animation:
		return
	current_animation = clip
	animation_player.play(clip, 0.18, playback_speed)
