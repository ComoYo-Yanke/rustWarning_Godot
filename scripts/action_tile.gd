extends Button

## Square action tile used by the build/production panel.

signal hovered
signal unhovered

@onready var preview: TextureRect = %Preview
@onready var name_label: Label = %NameLabel
@onready var cost_label: Label = %CostLabel
@onready var count_badge: Label = %CountBadge


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func _on_mouse_entered() -> void:
	hovered.emit()


func _on_mouse_exited() -> void:
	unhovered.emit()


func setup(texture: Texture2D, title: String, cost_text: String) -> void:
	preview.texture = texture
	name_label.text = title
	cost_label.text = cost_text


func set_affordable(value: bool) -> void:
	if disabled == not value:
		return
	disabled = not value
	modulate = Color(1, 1, 1, 1) if value else Color(0.5, 0.5, 0.5, 0.75)


func set_queue_count(count: int) -> void:
	count_badge.visible = count > 0
	if count > 0:
		count_badge.text = "×%d" % count