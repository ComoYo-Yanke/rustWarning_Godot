extends Button

## Compact preview tile for one unit type in a multi-selection.

@onready var preview: TextureRect = %Preview
@onready var name_label: Label = %NameLabel
@onready var count_label: Label = %CountLabel


func setup(texture: Texture2D, title: String, count: int) -> void:
	preview.texture = texture
	name_label.text = title
	count_label.text = "×%d" % count