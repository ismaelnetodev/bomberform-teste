extends Camera2D


@export var player1: CharacterBody2D
@export var player2: CharacterBody2D
@export var min_zoom := 1.0
@export var max_zoom := 2.5
@export var zoom_distance := 400.0
@export var smooth_factor := 0.1


func _process(delta: float) -> void:
	if not player1 or not player2:
		return
		
	var center = (player1.global_position + player2.global_position) / 2.0
	global_position = global_position.lerp(center, smooth_factor)
	
	var dist = player1.global_position.distance_to(player2.global_position)
	
	var zoom_factor = clamp(zoom_distance / max(dist, 1.0), min_zoom, max_zoom)
	var target_zoom = Vector2(zoom_factor, zoom_factor)
	zoom = zoom.lerp(target_zoom, smooth_factor)
