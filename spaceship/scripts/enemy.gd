extends Node2D

@export var orbit_radius: float = 140.0
@export var orbit_speed: float = 1.2
@export var attack_radius: float = 300.0

var acceleration: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var max_force: float = 600
var max_speed: float = 300
var max_distance: int = 300
var min_distance: int = 40


func _physics_process(delta: float) -> void:
	velocity += acceleration.limit_length(max_force) * delta
	velocity = velocity.limit_length(max_speed)
	position += velocity * delta
	acceleration = Vector2.ZERO

	if velocity.length() > 0.1:
		rotation = velocity.angle()

	var screen_size = get_viewport_rect().size
	position.x = wrapf(position.x, 0, screen_size.x)
	position.y = wrapf(position.y, 0, screen_size.y)


func direction_to(target: Vector2) -> Vector2:
	var direction = target - position
	var screen_size = get_viewport_rect().size
	direction.x = wrapf(direction.x, -screen_size.x / 2, screen_size.x / 2)
	direction.y = wrapf(direction.y, -screen_size.y / 2, screen_size.y / 2)
	return direction


func orbit(target: Vector2, target_velocity: Vector2) -> void:
	var offset = -direction_to(target)
	var radial = offset.normalized()
	if offset.is_zero_approx():
		radial = Vector2.RIGHT
	var tangent = Vector2(-radial.y, radial.x)
	var correction = (offset.length() - orbit_radius) * 3.0
	var desired_velocity = target_velocity + tangent * orbit_radius * orbit_speed
	desired_velocity -= radial * correction
	desired_velocity = desired_velocity.limit_length(max_speed)
	var centripetal_force = -radial * orbit_radius * orbit_speed * orbit_speed
	apply_force((desired_velocity - velocity) * 5.0 + centripetal_force)


func apply_force(force: Vector2) -> void:
	acceleration += force


func seek(target: Vector2) -> void:
	var direction = direction_to(target)
	var des_velocity = direction.normalized() * minf(max_speed, direction.length() * 4.0)
	var steering = ((des_velocity - velocity) * 4.0).limit_length(max_force)
	apply_force(steering)


func flee(target: Vector2) -> void:
	var direction = -direction_to(target)
	if direction.length() > max_distance / 2:
		return
	var des_velocity = direction.normalized() * max_speed
	var steering = (des_velocity - velocity).limit_length(max_force)
	apply_force(steering)


func pursue(target: Vector2, target_velocity: Vector2) -> void:
	var direction = direction_to(target)
	if direction.length() > attack_radius:
		return
	var ahead_time: float = minf(direction.length() / max_speed, 0.35)
	var predict = target + target_velocity * ahead_time
	seek(predict)


func evade(target: Vector2, target_velocity: Vector2) -> void:
	var direction = direction_to(target)
	var speed: float = velocity.length()
	if direction.length() > max_distance:
		return
	if speed == 0:
		speed = max_speed
	var ahead_time: float = direction.length() / speed
	var predict = target + target_velocity * ahead_time
	flee(predict)


func separate(group: Node2D) -> void:
	var steering: Vector2 = Vector2.ZERO
	var count: int = 0

	for child in group.get_children():
		if self == child:
			continue

		var direction: Vector2 = direction_to(child.position)
		var distance: float = direction.length()

		if distance > 0 and distance < min_distance:
			var away: Vector2 = -direction.normalized()
			away *= (1.0 / distance)
			steering += away
			count += 1

	if count > 0:
		steering /= count
		steering = steering.normalized() * max_speed
		steering -= velocity
		steering = (steering * 2.0).limit_length(max_force * 0.5)
		apply_force(steering)


func cohesion(group: Node2D) -> void:
	var com: Vector2 = Vector2.ZERO
	var count: int = 0
	for child in group.get_children():
		if self == child:
			continue
		var direction: Vector2 = direction_to(child.position)
		var distance: float = direction.length()
		if distance >= 0 and distance < max_distance:
			com += position + direction
			count += 1

	if count > 0:
		com /= count
		seek(com)


func alignment(group: Node2D) -> void:
	var mean_vel: Vector2 = Vector2.ZERO
	var count: int = 0
	for child in group.get_children():
		if self == child:
			continue
		var direction: Vector2 = direction_to(child.position)
		var distance: float = direction.length()
		if distance >= 0 and distance < max_distance:
			mean_vel += child.velocity
			count += 1

	if count > 0:
		mean_vel /= count
		mean_vel = mean_vel.normalized() * max_speed
		var steering = mean_vel - velocity
		apply_force(steering.limit_length(max_force))
