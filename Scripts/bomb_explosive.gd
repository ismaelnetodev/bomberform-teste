extends RigidBody2D

var time: float = 0.0

@export var throw_angle := 45.0
@export var throw_force := 350.0
const HORIZONTAL_MARGIN = 40.0

func _ready() -> void:
	$Timer.timeout.connect(_on_timer_timeout)
	$AnimationPlayer.play("default")
	$AnimationPlayer.animation_finished.connect(_on_animation_finished)
	self.freeze = false
	$CollisionShape2D.disabled = false

func _process(delta: float) -> void:
	wrap_position()

func _on_timer_timeout():
	self.freeze = true
	$CollisionShape2D.disabled = true
	$AudioStreamPlayer2D.play()
	$AnimationPlayer.play("explode")
	
func _on_animation_finished(anim_name):
	if anim_name == "explode":
		queue_free()
	
func LaunchBomb(direction: Vector2):
	var angle = deg_to_rad(throw_angle)
	var launch_sector = Vector2(cos(angle), -sin(angle)) * throw_force
	
	if direction.x < 0:
		launch_sector.x *= -1
	
	apply_impulse(launch_sector)
	
func wrap_position() -> void:
	var screen_size = get_viewport_rect().size
	
	if global_position.y > screen_size.y + 50:
		global_position.y = 25
		linear_velocity = Vector2.ZERO
		
		var push = randf_range(-50.0, 50.0)
		global_position.x = clamp(global_position.x + push, 0.0, screen_size.x)
	
	if global_position.x > screen_size.x + HORIZONTAL_MARGIN:
		global_position.x = -HORIZONTAL_MARGIN
	elif global_position.x < -HORIZONTAL_MARGIN:
		global_position.x = screen_size.x + HORIZONTAL_MARGIN
