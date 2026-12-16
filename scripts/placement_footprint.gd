extends Node2D

## Footprint outline for the building placement preview.
## Uses the building's displayFootprint (left, top, right, bottom cell offsets),
## the same visible frame drawn when the building is selected.

const TILE_SIZE := 40.0

var _cells: Array = [0, 0, 0, 0]
var _valid := true


func set_footprint_cells(cells) -> void:
	if cells is Array and cells.size() >= 4:
		_cells = [int(cells[0]), int(cells[1]), int(cells[2]), int(cells[3])]
	else:
		_cells = [0, 0, 0, 0]
	queue_redraw()


func set_footprint(cells: int) -> void:
	var side := maxi(cells, 1)
	var half := int((side - 1) / 2)
	set_footprint_cells([-half, -half, side - 1 - half, side - 1 - half])


func set_valid(value: bool) -> void:
	if _valid == value:
		return
	_valid = value
	queue_redraw()


func _draw() -> void:
	var rect := UnitDB.footprint_local_rect(_cells)
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var color := Color(0.3, 1.0, 0.5, 0.8) if _valid else Color(1.0, 0.25, 0.2, 0.9)
	draw_rect(rect, Color(color.r, color.g, color.b, 0.08), true)
	draw_rect(rect, color, false, 2.0)