extends Node2D
@onready var area2d = $Area2D
@onready var sprite2d = $Sprite2D

const giftImgPath = "res://assets/"
var textContent = ""

func _ready() -> void:
	visible = false
	area2d.monitoring = false

func loadGift(gift: FirebaseResource):
	sprite2d.texture = load(giftImgPath + gift.data.picture)
	visible = true
	area2d.monitoring = true

func _on_area_2d_area_entered(_area: Area2D) -> void:
	if !textContent.is_empty():
		return
