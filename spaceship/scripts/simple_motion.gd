extends Node2D

@export var min_speed: float = 50.0
@export var max_speed: float = 150.0
@export var radius: float = 19.0

var velocity: Vector2 = Vector2.ZERO
var rotation_speed: float = 0.0


func _ready() -> void:
	var random_angle = randf_range(0, TAU)
	var speed = randf_range(min_speed, max_speed)
	velocity = Vector2.from_angle(random_angle) * speed

	rotation_speed = randf_range(-2.0, 2.0)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	rotation += rotation_speed * delta

	var screen_size = get_viewport_rect().size

	if position.x <= radius:
		position.x = radius
		velocity.x = abs(velocity.x)
	elif position.x >= screen_size.x - radius:
		position.x = screen_size.x - radius
		velocity.x = -abs(velocity.x)

	if position.y <= radius:
		position.y = radius
		velocity.y = abs(velocity.y)
	elif position.y >= screen_size.y - radius:
		position.y = screen_size.y - radius
		velocity.y = -abs(velocity.y)
