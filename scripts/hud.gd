extends Node

signal start_game
@onready var message_label: Label = $MessageLabel
@onready var start_button: Button = $StartButton
@onready var message_timer: Timer = $MessageTimer
@onready var score_label: Label = $ScoreLabel
@onready var health_bar: ProgressBar = $HealthBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func show_message(msg):
	message_label.text = msg
	message_label.show()
	message_timer.start()

func show_game_over():
	show_message("Sua nave foi destruída!")
	await message_timer.timeout
	
	message_label.text = "Space Shooter"
	message_label.show()

	await get_tree().create_timer(1.0).timeout
	start_button.show()

func update_score(score):
	score_label.text = str(score)

func update_hp(hp):
	health_bar.value = hp

func _on_start_button_pressed() -> void:
	start_button.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	message_label.hide()
