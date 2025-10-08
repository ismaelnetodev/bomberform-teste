extends CharacterBody2D

signal cooldown_updated(progress)
signal health_changed(current_health)

@export var player_id: int = 1 
@export var tilemaps: Array[TileMapLayer]
@export var animation_frames: SpriteFrames

@onready var cooldown_timer = $Cooldown
@onready var animated_sprite = $AnimatedSprite2D
@onready var hitbox = $HitBox
@onready var collision_shape = $CollisionShape2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const BOMB_SCENE := preload("res://Scenes/bomb_explosive.tscn")
const MAX_THROW_FORCE = 500.0
const MIN_THROW_FORCE = 200.0
const CHARGE_RATE = 300.0
const COOL_DOWN = 2.0

var facing_right: bool = true
var is_charging: bool = false
var current_throw_force := MIN_THROW_FORCE
var can_throw := true
var health = 3
var wrap_margin: float = 0.0
const HORIZONTAL_MARGIN = 1.0 


func _ready() -> void:
	if animation_frames:
		animated_sprite.sprite_frames = animation_frames

	if collision_shape:
		wrap_margin = collision_shape.shape.get_rect().size.x / 2
	
	cooldown_timer.timeout.connect(on_cooldown_finished)
	cooldown_updated.emit(100)
	
	hitbox.Damaged.connect(on_damaged)
	health_changed.emit(health)

func on_damaged(damage_amout: int):
	health -= damage_amout
	if health < 0:
		health = 0
		
	health_changed.emit(health)
	print("Player", player_id, " tomou dano! Vida nova: ", health)
	if health <= 0:
		print("Player ", player_id, " foi derrotado!")
		hide()
		get_tree().reload_current_scene()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("jump_p" + str(player_id)) and is_on_floor():
		$jump_sound.play()
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left_p" + str(player_id), "right_p" + str(player_id))
	update_animation(direction)
	if direction:
		velocity.x = direction * SPEED
		facing_right = direction > 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	var MAX_FALL_SPEED := 800.0
	velocity.y = clamp(velocity.y, -9999.0, MAX_FALL_SPEED)
	
	move_and_slide()
	wrap_position()
	update_cooldown_ui()
	
	if Input.is_action_pressed("place_bomb_p" + str(player_id)) and can_throw:
		is_charging = true
		current_throw_force = clamp(current_throw_force + CHARGE_RATE * delta, MIN_THROW_FORCE, MAX_THROW_FORCE)
		
	elif Input.is_action_just_released("place_bomb_p" + str(player_id)) and can_throw:
		if current_throw_force > MIN_THROW_FORCE + 50:
			throw_bomb()
		else: 
			place_bomb()
		
		is_charging = false
		current_throw_force = MIN_THROW_FORCE
		can_throw = false
		start_cooldown()


		
func update_cooldown_ui():
	if cooldown_timer.is_stopped():
		cooldown_updated.emit(100)
	else:
		var time_elapsed = cooldown_timer.wait_time - cooldown_timer.time_left
		var progress = (time_elapsed / cooldown_timer.wait_time) * 100
		#print("Player ", player_id, " emitido progresso: ", progress)
		cooldown_updated.emit(progress)

func throw_bomb() -> void:
	var bomb := BOMB_SCENE.instantiate()
	var spawn_pos = $BombSpawnRight.global_position if facing_right else $BombSpawnLeft.global_position
	bomb.global_position = spawn_pos
	
	get_tree().current_scene.add_child(bomb)
	
	var direction = Vector2(1 if facing_right else -1, 0)
	bomb.throw_force = current_throw_force
	bomb.LaunchBomb(direction)
	$throw_sound.play()
	
func start_cooldown():
	can_throw = false
	cooldown_timer.start()
	cooldown_updated.emit(0)

func on_cooldown_finished():
	can_throw = true

func place_bomb() -> void:
	var bomb_pos = $BombSpawnRight.global_position if facing_right else $BombSpawnLeft.global_position
	
	
	for tmap in tilemaps:
		var local_bomb_pos_for_tilemap = tmap.to_local(bomb_pos)
		var cell = tmap.local_to_map(local_bomb_pos_for_tilemap)
		#var tile_id = tmap.get_cell_source_id(cell)

		
		#if tile_id != -1:
			#print("!!! BLOQUEADO: Tile encontrado no caminho. A bomba não será criada. !!!")
			#return
	print("--- SUCESSO: Nenhuma parede no caminho. Criando a bomba. ---")

	for child in get_tree().current_scene.get_children():
		if child is RigidBody2D and child.name == "Bomb":
			for tmap in tilemaps:
				var local_existing_bomb_pos = tmap.to_local(child.global_position)
				var local_new_bomb_pos = tmap.to_local(bomb_pos)
				if tmap.local_to_map(local_existing_bomb_pos) == tmap.local_to_map(local_new_bomb_pos):
					return
		
	var bomb = BOMB_SCENE.instantiate()
	if facing_right:
		bomb.global_position = $BombSpawnRight.global_position
	else:
		bomb.global_position = $BombSpawnLeft.global_position
	get_tree().current_scene.add_child(bomb)

func update_animation(direction: float):
	if direction != 0:
		animated_sprite.play("walk")
		animated_sprite.flip_h = (direction < 0)
	else:
		animated_sprite.play("idle")
		animated_sprite.stop()

func wrap_position() -> void:
	var screen_size = get_viewport_rect().size
	
	if global_position.y > screen_size.y + 50:
		global_position.y = 25
		velocity.y = 0
		
		var push = randf_range(-50.0, 50.0)
		global_position.x = clamp(global_position.x + push, 0.0, screen_size.x)
	
	if global_position.x > screen_size.x + HORIZONTAL_MARGIN:
		global_position.x = -HORIZONTAL_MARGIN
	elif global_position.x < -HORIZONTAL_MARGIN:
		global_position.x = screen_size.x + HORIZONTAL_MARGIN
