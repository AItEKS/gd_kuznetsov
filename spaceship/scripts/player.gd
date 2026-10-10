extends Node2D

var speed: float = 0
var max_speed: float = 1000
var velocity: Vector2 = Vector2.ZERO
var shield_restoration: float = 0
var lifetime: float = 0
@onready var speedlabel: Label = get_node("Speedometer")
@onready var sprite: Sprite2D = get_node("ShipSprite/ShieldSprite")


func _physics_process(delta: float) -> void:
	lifetime += delta
	if Input.is_action_pressed("ui_up"):
		speed += 100 * delta
		if speed > max_speed:
			speed = max_speed
	if Input.is_action_pressed("ui_down"):
		speed -= 100 * delta
		if speed < 0:
			speed = 0
	if Input.is_action_pressed("ui_left"):
		rotation -= 5 * delta
	if Input.is_action_pressed("ui_right"):
		rotation += 5 * delta

	velocity = speed * Vector2.from_angle(rotation + PI / 2)
	speedlabel.text = "%d" % speed
	speedlabel.rotation = -rotation
	position += velocity * delta

	var screen_size = get_viewport_rect().size
	position.x = wrapf(position.x, 0, screen_size.x)
	position.y = wrapf(position.y, 0, screen_size.y)

	shield_restoration = maxf(shield_restoration - delta, 0.0)
	sprite.visible = shield_restoration <= 0


func damaged() -> void:
	lifetime = 0.0
	sprite.visible = false
	shield_restoration = 1.0


func _on_ship_area_area_entered(_area: Area2D) -> void:
	damaged()
