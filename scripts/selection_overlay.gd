extends Control

## Screen-space green selection rectangle.

var _active := false
var _rect := Rect2()


func show_rect(rect: Rect2) -> void:
	_rect = rect
	_active = true
	queue_redraw()


func clear() -> void:
	_active = false
	queue_redraw()


func _draw() -> void:
	if not _active:
		return
	draw_rect(_rect, Color(0.2, 1.0, 0.45, 0.1), true)
	draw_rect(_rect, Color(0.3, 1.0, 0.5, 0.75), false, 2.0)