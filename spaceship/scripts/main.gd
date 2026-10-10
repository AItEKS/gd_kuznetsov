extends Node2D

@onready var player = $Player
@onready var enemy = $Enemy
@onready var enemies = $Enemies
@onready var lifetime_label: Label = $HUD/LifetimeLabel

var enemy_scene: PackedScene = preload("res://scenes/Enemy.tscn")

var count: int = 10


func _ready() -> void:
	enemy.position = player.position + Vector2(enemy.orbit_radius, 0.0)
	enemy.velocity = Vector2(0.0, enemy.orbit_radius * enemy.orbit_speed)

	var screen_size = get_viewport_rect().size
	var margin = 40.0

	for _i in range(count - 1):
		var enemy_instance = enemy_scene.instantiate()
		enemy_instance.scale = Vector2(0.5, 0.5)
		enemy_instance.velocity = Vector2.from_angle(randf_range(0.0, TAU)) * 150.0
		enemy_instance.rotation = enemy_instance.velocity.angle()

		enemy_instance.position = Vector2(
			randf_range(margin, screen_size.x - margin),
			randf_range(margin, screen_size.y - margin)
		)

		enemies.add_child(enemy_instance)


func _process(_delta: float) -> void:
	lifetime_label.text = "Врмя жизни: %.1f с" % player.lifetime


func _physics_process(_delta: float) -> void:
	enemy.orbit(player.position, player.velocity)
	for e in enemies.get_children():
		e.pursue(player.position, player.velocity)
		if e.direction_to(player.position).length() <= e.attack_radius:
			e.separate(enemies)
