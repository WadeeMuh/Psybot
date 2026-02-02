extends CharacterBody2D

var can_drag: bool = false
var platform_move: bool = false
var mouse_pos: Vector2
var speed: int = 300
var target: Vector2 = Vector2(7.5, 0)
var flipped: bool = false
var in_range = false

@onready var light: PointLight2D = $PointLight2D

func _physics_process(_delta: float) -> void:
	mouse_pos = get_global_mouse_position()
	if in_range:
		light.visible = true
	else:
		light.visible = false
	if can_drag and not global.dead and in_range:
		if Input.is_action_pressed("drag") and not global.dragging:
			platform_move = true
			global.dragging = true
			$"interact area/CollisionShape2D".scale = Vector2(500, 500)
		elif not Input.is_action_pressed("drag"):
			platform_move = false
			global.dragging = false
			$"interact area/CollisionShape2D".scale = Vector2(1, 1)
	else:
		platform_move = false
		global.dragging = false
		$"interact area/CollisionShape2D".scale = Vector2(1, 1)

	if can_drag and not global.dead and in_range and Input.is_action_just_pressed("flip"):
		flipped = !flipped
		rotation_degrees = 90 if flipped else 0
	
	if platform_move and not global.dead and in_range:
		var target_pos = mouse_pos + target
		var direction = (target_pos - global_position).normalized()
		var distance = (target_pos - global_position).length()
		
		if distance > 5:
			velocity = direction * speed
		else:
			velocity = Vector2.ZERO
		
		move_and_slide()
		
		set_collision_layer_value(2, false)
		set_collision_mask_value(2, false)
		$wall_hitbox.set_collision_layer_value(32, false)
		$wall_hitbox.set_collision_mask_value(32, false)

	else:
		velocity = Vector2.ZERO
		set_collision_layer_value(2, true)
		set_collision_mask_value(2, true)
		$wall_hitbox.set_collision_layer_value(32, true)
		$wall_hitbox.set_collision_mask_value(32, true)

func _on_interact_area_entered(area: Area2D) -> void:
	if area.has_method("interact_method") and not global.dead:
		can_drag = true

func _on_interact_area_exited(area: Area2D) -> void:
	if area.has_method("interact_method") and not global.dead:
		can_drag = false

func _on_player_area_entered(area: Area2D) -> void:
	if area.has_method('player_platform_method'):
		in_range = true

func _on_player_area_exited(area: Area2D) -> void:
	if area.has_method('player_platform_method'):
		in_range = false
