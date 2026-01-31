extends Area2D

@export var MAX_HP = 2
@export var speed = 400
@export var bullet_speed = 1000
@export var fire_rate = 0.2
@export var bullet: PackedScene
var is_dead = true
var screen_size
var can_fire = true
var current_hp
var damage
signal hit
signal dead
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var bullet_starting_point: Marker2D = $BulletStartingPoint
@onready var audio_stream_player: AudioStreamPlayer2D = $AudioShoot
@onready var audio_death: AudioStreamPlayer2D = $AudioDeath
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var progress_bar: ProgressBar = $ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not is_dead:
		look_at(get_global_mouse_position())
		
		var velocity = Vector2.ZERO
		if Input.is_action_pressed("move_up"):
			velocity.y -= 1
		if Input.is_action_pressed("move_down"):
			velocity.y += 1
		if Input.is_action_pressed("move_left"):
			velocity.x -= 1
		if Input.is_action_pressed("move_right"):
			velocity.x += 1
		
		if Input.is_action_pressed("shoot") and can_fire:
			var bullet_instance: RigidBody2D = bullet.instantiate()
			bullet_instance.position = bullet_starting_point.get_global_position()
			bullet_instance.rotation_degrees = rotation_degrees
			bullet_instance.apply_impulse(Vector2(bullet_speed, 0).rotated(rotation), Vector2())
			bullet_instance.damage = damage
			get_tree().get_root().add_child(bullet_instance)
			audio_stream_player.play()
			can_fire = false
			await get_tree().create_timer(fire_rate).timeout
			can_fire = true
		
		if velocity.length() > 0:
			velocity = velocity.normalized() * speed
		
		position += velocity * delta
		position = position.clamp(Vector2.ZERO, screen_size)

func start(pos):
	position = pos
	is_dead = false
	show()
	collision_shape.disabled = false

func _on_body_entered(body: Node2D) -> void:
	audio_death.play()
	current_hp -= 1
	body.explode("hit player")
	animation_player.play("blink")
	hit.emit()
	if current_hp == 0:
		is_dead = true
		hide()
		dead.emit()
		collision_shape.set_deferred("disabled", true)
