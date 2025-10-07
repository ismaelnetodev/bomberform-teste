extends Node2D

@export var player1: CharacterBody2D
@export var player2: CharacterBody2D

@export var player1_ui: Control
@export var player2_ui: Control


func _ready() -> void:
	player1.cooldown_updated.connect(player1_ui.update_cooldown)
	player2.cooldown_updated.connect(player2_ui.update_cooldown)
	
	player1.health_changed.connect(player1_ui.update_health)
	player2.health_changed.connect(player2_ui.update_health)
