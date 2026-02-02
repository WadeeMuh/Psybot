extends CharacterBody2D

var speed = 1000
var mouse_pos: Vector2

func _physics_process(_delta: float) -> void:
	mouse_pos = get_global_mouse_position()
	var direction = (mouse_pos - global_position).normalized()
	var distance = (mouse_pos - global_position).length()

	if distance > 8:
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
