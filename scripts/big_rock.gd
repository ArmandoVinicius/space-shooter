extends RigidBody2D

@onready var main: Node = $"/root/Main"
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var health_bar: ProgressBar = $HealthBar
@onready var sprite_2d: Sprite2D = $Sprite2D
const MAX_HP = 3
@export var current_hp: int
@export var destroy_score = 2
@export var small_rock: PackedScene

func _ready() -> void:
	current_hp = MAX_HP
	health_bar.max_value = MAX_HP
	health_bar.value = current_hp
	health_bar.visible = false
	animated_sprite.stop()
	animated_sprite.hide()
	animated_sprite.set_frame_and_progress(0, 0)

func _process(delta: float) -> void:
	pass

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func on_take_hit(damage_taken):
	current_hp -= damage_taken
	health_bar.visible = true
	health_bar.value = current_hp
	if current_hp <= 0:
		explode("bullet")

func explode(cause):
	if cause == "bullet":
		main._on_rock_destroyed(destroy_score)
		var small_rock_instance = small_rock.instantiate()
		small_rock_instance.z_index = -1
		small_rock_instance.position = position
		small_rock_instance.rotation = rotation
		small_rock_instance.set_linear_velocity(get_linear_velocity())
		get_tree().get_root().add_child(small_rock_instance)
	animated_sprite.show()
	animation_player.play("destroyed")
	await animated_sprite.animation_finished
	queue_free()
