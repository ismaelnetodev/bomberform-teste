extends Node2D

const WAIT_DURATION := 1.0

@onready var column := $AnimatableBody2D as AnimatableBody2D
@export var move_speed := 3.0
@export var distance := 65
@export var move_vertical := true

var follow := Vector2.ZERO
var column_center := 16
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var random_initial_delay = randf_range(0.0, 2.0)
	await get_tree().create_timer(random_initial_delay).timeout
	move_platform() # Replace with function body.


func move_platform():
	var move_to = Vector2.UP * distance if move_vertical else Vector2.RIGHT * distance
	var duration = distance / (move_speed * 16.0)
	
	var column_tween = create_tween().set_loops()
	column_tween.tween_property(column, "position", move_to, duration)
	column_tween.tween_interval(WAIT_DURATION)
	column_tween.tween_property(column, "position", Vector2.ZERO, duration)
	column_tween.tween_interval(WAIT_DURATION)
	
	
	
