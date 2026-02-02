extends Node2D

@onready var player: CharacterBody2D = $player
@onready var camera: Camera2D = $Camera2D
@onready var cursor: CharacterBody2D = $cursor

var fireball_path = preload("res://fireball.tscn")
var can_fire = false
var lava_detected = false

var fireball = null
var fireball_speed: int = 400
var fireball_target: Vector2 = Vector2(7.5, 0)

var mouse_pos: Vector2

func _ready() -> void:
	global.restart = false

	
	if global.checkpoint == 1:
		player.global_position = $checkpoint1.global_position
		camera.global_position = $camera1.global_position
		cursor.global_position = $checkpoint1.global_position
	elif global.checkpoint == 2:
		player.global_position = $checkpoint2.global_position
		camera.global_position = $camera2.global_position
		cursor.global_position = $checkpoint2.global_position
	elif global.checkpoint == 3:
		player.global_position = $checkpoint3.global_position
		camera.global_position = $camera3.global_position
		cursor.global_position = $checkpoint3.global_position
	elif global.checkpoint == 4:
		player.global_position = $checkpoint4.global_position
		camera.global_position = $camera4.global_position
		cursor.global_position = $checkpoint4.global_position
	elif global.checkpoint == 5:
		player.global_position = $checkpoint5.global_position
		camera.global_position = $camera5.global_position
		cursor.global_position = $checkpoint5.global_position
	elif global.checkpoint == 6:
		player.global_position = $checkpoint6.global_position
		camera.global_position = $camera6.global_position
		cursor.global_position = $checkpoint6.global_position

func _physics_process(_delta: float) -> void:
	mouse_pos = get_global_mouse_position()
	if player.position.x <= -1768:
		camera.global_position = player.global_position
	elif player.position.x > -1768 and player.position.x < -1736:
		player.global_position = $checkpoint1.global_position
		camera.global_position = $camera1.global_position
		global.checkpoint = 1
	elif player.position.x > -504 and player.position.x < -480:
		player.global_position = $checkpoint2.global_position
		camera.global_position = $camera2.global_position
		global.checkpoint = 2
	elif player.position.x > 416 and player.position.x < 448:
		player.global_position = $checkpoint3.global_position
		camera.global_position = $camera3.global_position
		global.checkpoint = 3
	elif player.position.x > 1355 and player.position.x < 1384:
		player.global_position = $checkpoint4.global_position
		camera.global_position = $camera4.global_position
		global.checkpoint = 4
	elif player.position.x > 2256 and player.position.x < 2280:
		player.global_position = $checkpoint5.global_position
		camera.global_position = $camera5.global_position
		global.checkpoint = 5
	elif player.position.x > 3064 and player.position.x < 3104:
		player.global_position = $checkpoint6.global_position
		camera.global_position = $camera6.global_position
		global.checkpoint = 6
	elif player.position.x > 3928 and player.position.x < 3960:
		player.global_position = $checkpoint7.global_position
		camera.global_position = $camera7.global_position
	
	if fireball and is_instance_valid(fireball):
		var target_pos = mouse_pos + fireball_target
		var direction = (target_pos - fireball.global_position).normalized()
		var distance = (target_pos - fireball.global_position).length()
		
		if distance > 5:
			fireball.velocity = direction * fireball_speed
		else:
			fireball.velocity = Vector2.ZERO
		
		fireball.move_and_slide()
	
	if Input.is_action_pressed('drag') and can_fire and lava_detected and not global.dead and not global.dragging:
		call_deferred("_spawn_fireball")
		can_fire = false
		global.dragging = true
	if not Input.is_action_pressed('drag') and fireball:
		fireball.queue_free()
		global.dragging = false
		
	if global.restart == true:
		global.restart = false
		global.dragging = false
		global.dead = false
		get_tree().reload_current_scene()

func _on_lava_area_entered(area: Area2D) -> void:
	if area.has_method('interact_method') and fireball == null:
		can_fire = true
	if area.has_method('player_platform_method'):
		lava_detected = true

func _on_lava_area_exited(area: Area2D) -> void:
	if area.has_method('interact_method'):
		can_fire = false
	if area.has_method('player_platform_method'):
		lava_detected = false

func _spawn_fireball() -> void:
	fireball = fireball_path.instantiate()
	get_parent().add_child(fireball)
	fireball.global_position = mouse_pos

func _on_music_finished() -> void:
	$player/music.play()
