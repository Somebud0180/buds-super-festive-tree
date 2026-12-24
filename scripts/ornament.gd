extends Node2D
@onready var area2d = $Area2D
@onready var sprite2d = $Sprite2D

const giftImgPath: String = "res://assets/"
var textContent: String = ""
var textAuthor: String = ""
var main: Node

func _ready() -> void:
	get_tree().get_first_node_in_group("Main")
	visible = false
	area2d.monitoring = false

func loadGift(gift: FirebaseResource):
	sprite2d.texture = load(giftImgPath + gift.data.picture)
	textContent = gift.data.message
	textAuthor = gift.data.name
	visible = true
	area2d.monitoring = true

func _on_area_2d_body_entered(body: Node2D) -> void:
	if main == null || textContent.is_empty() || body is not CharacterBody2D:
		return
	
	main.textMessage = textContent
	main.textSender = textAuthor

func _on_area_2d_body_exited(body: Node2D) -> void:
	if main == null:
		return
	
	if body is CharacterBody2D:
		if main.textMessage == textContent:
			main.textMessage = ""
		if main.textSender == textAuthor:
			main.textSender = "Lorem Ipsum"
