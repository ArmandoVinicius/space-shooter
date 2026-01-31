extends RigidBody2D

var damage = 1

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("rock"):
		body.on_take_hit(damage)
		queue_free()
