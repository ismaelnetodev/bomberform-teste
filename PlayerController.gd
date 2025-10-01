extends CharacterBody2D

@export var player_id: int = 1 
@export var bomb_scene: PackedScene
@export var tilemaps: Array[TileMapLayer]

var facing_right: bool = false

const SPEED = 250.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump_p" + str(player_id)) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left_p" + str(player_id), "right_p" + str(player_id))
	if direction:
		velocity.x = direction * SPEED
		facing_right = direction > 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	
	if Input.is_action_just_pressed("place_bomb_p" + str(player_id)):
		place_bomb()

func place_bomb() -> void:
	var bomb_pos = facing_right if $BombSpawnRight.global_position else $BombSpawnLeft.global_position
	
	for tmap in tilemaps:
		var cell = tmap.local_to_map(bomb_pos)
		var tile_id = tmap.get_cell_source_id(cell)
		
		if tile_id != -1:
			return

	for child in get_tree().current_scene.get_children():
		if child is RigidBody2D and child.name == "Bomb":
			for tmap in tilemaps:
				if tmap.local_to_map(child.global_position) == tmap.local_to_map(bomb_pos):
					return
		
	var bomb = bomb_scene.instantiate()
	if facing_right:
		bomb.global_position = $BombSpawnRight.global_position
	else:
		bomb.global_position = $BombSpawnLeft.global_position
	get_tree().current_scene.add_child(bomb)
