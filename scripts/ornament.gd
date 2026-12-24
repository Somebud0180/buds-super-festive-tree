extends Node2D
@onready var area2d = $Area2D
var textContent = ""

func _on_area_2d_area_entered(_area: Area2D) -> void:
	if !textContent.is_empty():
		return
