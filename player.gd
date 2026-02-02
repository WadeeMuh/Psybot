extends CharacterBody2D

var can_move = true
var idle_var = 'd'
var moving = false
var speed = 200
var jump_velocity = -400.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var death_animation_played: bool = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		if not global.dead:
			animated_sprite.play('jump')
	
	if Input.is_action_just_pressed("jump") and is_on_floor() and not global.dead:
		velocity.y = jump_velocity
	
	if Input.is_action_pressed('move_left') and not global.dead:
		velocity.x = - speed
		idle_var = 'a'
		moving = true
	if Input.is_action_pressed('move_right') and not global.dead:
		velocity.x = speed
		idle_var = 'd'
		moving = true
		
	if not Input.is_action_pressed('move_left') and not Input.is_action_pressed('move_right')\
	or Input.is_action_pressed('move_left') and Input.is_action_pressed('move_right'):
		velocity.x = move_toward(velocity.x, 0, speed)
		moving = false
	
	move_and_slide()
	
	if idle_var == 'a':
		animated_sprite.flip_h = true
	if idle_var == 'd':
		animated_sprite.flip_h = false
	if not global.dead:
		if not moving and is_on_floor():
			animated_sprite.play("idle")
		elif moving and is_on_floor():
			animated_sprite.play("run")
			if velocity.x < 0:
				animated_sprite.flip_h = true
			elif velocity.x > 0:
				animated_sprite.flip_h = false

func _on_hitbox_area_entered(_area: Area2D) -> void:
	velocity.x = move_toward(velocity.x, 0, speed)
	moving = false
	global.dead = true
	animated_sprite.play('death')
	$hitbox.queue_free()
	$"enemy detection area".queue_free()

func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == 'death':
		global.restart = true
