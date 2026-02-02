extends CharacterBody2D

var speed: int = 400
var target: Vector2 = Vector2(7.5, 0)

var in_range: bool

func _physics_process(_delta: float) -> void:
	if in_range == false:
		queue_free()

func _on_range_area_exited(_area: Area2D) -> void:
	queue_free()

func _on_range_area_entered(_area: Area2D) -> void:
	in_range = true

func _on_hurtbox_area_entered(_area: Area2D) -> void:
	queue_free()
