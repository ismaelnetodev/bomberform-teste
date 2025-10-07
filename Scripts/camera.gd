extends Camera2D


@export var arena_tilemap: Node2D

func _ready() -> void:
	if arena_tilemap:
		var used_rect: Rect2i = arena_tilemap.get_used_rect()
		var tile_size: Vector2i = arena_tilemap.tile_set.tile_size

		# Converte para Vector2 e calcula o centro
		var map_center: Vector2 = Vector2(used_rect.position) + Vector2(used_rect.size) / 2.0
		var center_in_pixels: Vector2 = map_center * Vector2(tile_size)

		global_position = center_in_pixels
		print("Camera centrada em:", center_in_pixels)
	else:
		print("⚠️ Nenhum TileMap atribuído à câmera.")
