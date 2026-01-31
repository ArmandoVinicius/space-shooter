extends Node

@export var big_rock_scene: PackedScene
@export var small_rock_scene: PackedScene
@export var rock_min_speed: float
@export var rock_max_speed: float
@onready var start_timer: Timer = $StartTimer
@onready var rock_timer: Timer = $RockTimer
@onready var hud: Node = $HUD
@onready var player: Area2D = $Player
@onready var start_position: Marker2D = $StartPosition
@onready var rock_spawn_location: PathFollow2D = $RockPath/RockSpawnLocation
@onready var pause_button: Button = $PauseButton
@onready var color_rect: ColorRect = $ColorRect
@onready var pause_message: Label = $PauseMessage
var score
var is_upgraded = false
var score_to_upgrade: int = 25
var is_paused = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("pause_and_resume"):
		if not is_paused:
			pause_message.visible = true
			color_rect.visible = true
			pause_button.visible = true
			is_paused = true
			get_tree().paused = true

func on_player_hit():
	hud.update_hp(player.current_hp)

func new_game():
	get_tree().call_group("rock", "queue_free")
	score = 0
	hud.update_score(score)
	hud.update_hp(player.MAX_HP)
	player.fire_rate = 0.2
	player.damage = 1
	player.MAX_HP = 2
	player.current_hp = player.MAX_HP
	is_upgraded = false
	hud.health_bar.max_value = player.MAX_HP
	hud.health_bar.size.y = 100
	hud.show_message("Consiga %d pontos para melhorar seu canhão!" % score_to_upgrade)
	player.start(start_position.position)
	start_timer.start()

func game_over():
	rock_timer.stop()
	color_rect.visible = true
	hud.show_game_over()

func _on_start_timer_timeout() -> void:
	color_rect.visible = false
	rock_timer.start()

func _on_rock_timer_timeout() -> void:
	var possible_rocks = [big_rock_scene, small_rock_scene]
	var rock = possible_rocks.pick_random().instantiate()
	
	rock_spawn_location.progress_ratio = randf()
	
	rock.position = rock_spawn_location.position
	
	var direction = rock_spawn_location.rotation + PI / 2
	direction += randf_range(-PI / 4, PI / 4)
	
	var velocity = Vector2(randf_range(rock_min_speed, rock_max_speed), 0.0)
	rock.linear_velocity = velocity.rotated(direction)
	
	add_child(rock)
	rock.sprite_2d.rotation = direction

func _on_rock_destroyed(points):
	score += points
	hud.update_score(score)
	if score >= score_to_upgrade and not is_upgraded:
		upgrade_player()

func upgrade_player():
	is_upgraded = true
	hud.show_message("Upgrade adquirido! Canhão melhorado.")
	player.fire_rate = 0.15
	player.damage = 2
	player.MAX_HP = 3
	player.current_hp = player.MAX_HP
	hud.health_bar.max_value = player.MAX_HP
	hud.health_bar.size.y += 50
	hud.update_hp(player.current_hp)
	rock_timer.wait_time = 0.5

func _on_pause_button_pressed() -> void:
	pause_message.visible = false
	pause_button.visible = false
	color_rect.visible = false
	is_paused = false
	get_tree().paused = false
