extends Node2D

@export var width = 12
@export var height = 8

@onready var walls = $Walls

func _ready():
	$Camera2D.position = Vector2(width * 16 + 8, height * 16 + 8)
	for x in range(width * 2 + 1):
		for y in range(height * 2 + 1):
			var cell = Vector2i(x, y)
			$Grass.set_cell(cell, 0, Vector2i(1, 1))
			walls.set_cell(cell, 0, Vector2i(0, 3))

	var groups = []
	var edges = []

	# Каждая комната сначала в своей группе.
	for y in range(height):
		for x in range(width):
			var room = y * width + x
			var cell = Vector2i(x * 2 + 1, y * 2 + 1)
			groups.append(room)
			walls.erase_cell(cell)

			# Запоминаем две комнаты и стену между ними.
			if x < width - 1:
				edges.append([room, room + 1, cell + Vector2i.RIGHT])
			if y < height - 1:
				edges.append([room, room + width, cell + Vector2i.DOWN])

	edges.shuffle()
	for edge in edges:
		var a = groups[edge[0]]
		var b = groups[edge[1]]
		if a != b:
			walls.erase_cell(edge[2])
			# Теперь все комнаты группы b входят в группу a.
			for i in range(groups.size()):
				if groups[i] == b:
					groups[i] = a

	$Chest.position = walls.map_to_local(Vector2i(width * 2 - 1, height * 2 - 1))

func _place_character(character):
	character.get_node("Camera2D").enabled = false
	character.global_position = walls.to_global(walls.map_to_local(Vector2i(1, 1)))
