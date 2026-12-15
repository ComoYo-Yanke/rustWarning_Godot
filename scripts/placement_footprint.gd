extends Node2D

## Square footprint outline for the building placement preview.

const TILE_SIZE := 40.0

var _side := TILE_SIZE
var _valid := true


func set_footprint(cells: int) -> void:
	_side = TILE_SIZE * maxi(cells, 1)
	queue_redraw()


func set_valid(value: bool) -> void:
	if _valid == value:
		return
	_valid = value
	queue_redraw()


func _draw() -> void:
	var color := Color(0.3, 1.0, 0.5, 0.8) if _valid else Color(1.0, 0.25, 0.2, 0.9)
	var half := _side * 0.5
	var rect := Rect2(-half, -half, _side, _side)
	draw_rect(rect, Color(color.r, color.g, color.b, 0.08), true)
	draw_rect(rect, color, false, 2.0)