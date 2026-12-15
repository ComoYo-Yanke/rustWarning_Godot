extends Node2D

## Draws a lightweight RTS build grid over the terrain placeholder.
## This is pure _draw() code, so no shader or external resource is required.

@export var grid_size: Vector2 = Vector2(1280.0, 720.0)
@export var cell_size: float = 64.0
@export var line_color: Color = Color(0.45, 0.85, 0.72, 0.14)
@export var border_color: Color = Color(0.45, 0.95, 0.78, 0.5)


func _draw() -> void:
	var x := 0.0
	while x <= grid_size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, grid_size.y), line_color, 1.0)
		x += cell_size

	var y := 0.0
	while y <= grid_size.y:
		draw_line(Vector2(0.0, y), Vector2(grid_size.x, y), line_color, 1.0)
		y += cell_size

	draw_rect(Rect2(Vector2.ZERO, grid_size), border_color, false, 2.0)