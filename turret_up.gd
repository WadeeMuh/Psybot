extends CharacterBody2D

var target: Node2D = null
@onready var head: AnimatedSprite2D = $"turret head"

var detected = false

var cooldown: int = 100
var bullet_path = preload("res://bullet.tscn")
@onready var bullet_spawn: Marker2D = $"turret head/bullet spawn"

var health: int = 3
var can_take_dmg: bool = true
var dead: bool = false

func _physics_process(_delta: float) -> void:
	if not dead:
		if cooldown <= 0:
			shoot()
			cooldown = 100
		if detected and target:
			cooldown -= 1
			var direction = (target.global_position - head.global_position).normalized()
			var target_angle = atan2(direction.y, direction.x)
			head.rotation = target_angle

			if head.rotation_degrees > 90 or head.rotation_degrees < -90:
				head.flip_v = true
			else:
				head.flip_v = false
	
		if health >= 3:
			head.play('3')
		elif health == 2:
			head.play('2')
		elif health == 1:
			head.play('1')
		
		if health <= 0:
			dead = true
			head.play('death')

func shoot():
	var bullet = bullet_path.instantiate()
	bullet.dir = head.rotation
	bullet.pos = bullet_spawn.global_position
	bullet.rota = head.global_rotation
	get_parent().add_child(bullet)

func _on_player_detection_area_entered(area: Area2D) -> void:
	if area.has_method("enemy_detection_method") and not dead:
		target = area
		detected = true

func _on_hitbox_area_entered(_area: Area2D) -> void:
	if can_take_dmg and not dead:
		health -= 1
		can_take_dmg = false
func _on_hitbox_exit_area_exited(_area: Area2D) -> void:
	if not can_take_dmg and not dead:
		can_take_dmg = true

func _on_fireball_hitbox_area_entered(_area: Area2D) -> void:
	if can_take_dmg and not dead:
		health -= 3

func _on_turret_head_animation_finished() -> void:
	if head.animation == 'death':
		queue_free()
