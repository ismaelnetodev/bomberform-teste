extends Node2D

const WAIT_DURATION := 1.0

@onready var column := $AnimatableBody2D as AnimatableBody2D
@export var move_speed := 3.0
@export var distance := 192
@export var move_vertical := true

var follow := Vector2.ZERO
var column_center := 16
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	move_platform() # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	column.position = column.position.lerp(follow, 0.5)

func move_platform():
	var move_direction = Vector2.UP * distance if move_vertical else Vector2.RIGHT * distance
	var duration = move_direction.length() / float(move_speed * column_center)
	
	var column_tween = create_tween().set_loops().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
	column_tween.tween_property(self, "follow", move_direction, duration).set_delay(WAIT_DURATION)
	column_tween.tween_property(self, "follow", Vector2.ZERO, duration).set_delay(duration + WAIT_DURATION * 2)
	
	
	
