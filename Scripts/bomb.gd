extends RigidBody2D

@export var explosion_range := 3
@export var fire_scene: PackedScene
@onready var timer: Timer = $Timer
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	timer.start()


func _on_timer_timeout() -> void:
	self.visible = false
	spawn_fire()
	queue_free()
	
func spawn_fire():
	spawn_fire_at(global_position, "center", Vector2.ZERO)
	
	var step_size = 16.0
	var directions = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	var space_state = get_world_2d().direct_space_state
	
	for dir in directions:
		for i in range(1, explosion_range + 1):
			var fire_pos = global_position + dir * i * step_size
			
			var query = PhysicsPointQueryParameters2D.new()
			query.position = fire_pos
			query.collision_mask = 1
			query.collide_with_bodies = true
			query.collide_with_areas = true
			
			var result = space_state.intersect_point(query)
			
			
			if result.size() > 0:
				var collider = result[0].collider
				
				if collider.is_in_group("quebravel"):
					spawn_fire_at(fire_pos, "end", dir)
					collider.queue_free()
				break
			else:
				var fire_type = "end" if i == explosion_range else "middle"
				spawn_fire_at(fire_pos, fire_type, dir)
				

func spawn_fire_at(pos: Vector2, type: String, dir: Vector2):
	var fire_node = fire_scene.instantiate()
	var animimation = fire_node.get_node("AnimatedSprite2D")
	get_parent().add_child(fire_node)
	fire_node.global_position = pos
	
	var animation_name = ""
	
	match type.to_lower():
		"center":
			animation_name = "center"
		"middle":
			if dir == Vector2.LEFT or dir == Vector2.RIGHT:
				animation_name = "horizontal"
			else:
				animation_name = "vertical"
		"end":
			if dir == Vector2.UP:
				animation_name = "end_up"
			elif dir == Vector2.DOWN:
				animation_name = "end_down"
			elif dir == Vector2.LEFT:
				animation_name = "end_left"
			elif dir == Vector2.RIGHT:
				animation_name = "end_right"
			
	animimation.play(animation_name)
	
