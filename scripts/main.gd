extends Node
@onready var tree = $Tree
@onready var messageButton = %MessageButton
@onready var messagePanel = %Panel
@onready var messageText = %Message
@onready var messageSender = %Sender

var notebook: FirebaseDatabaseReference
var gifts: Array[FirebaseResource]
var giftIndex: int = 1
var textSender: String = ""

var textMessage: String = "":
	set(value):
		textMessage = value
		updateMessageButton()

var messageOpen: bool = false:
	set(value):
		messageOpen = value
		toggleMessage()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Firebase.Auth.signup_succeeded.connect(_on_FirebaseAuth_succeeded)
	Firebase.Auth.login_anonymous()
	
	for ornament in get_tree().get_nodes_in_group("Ornaments"):
		ornament.main = self

func _on_FirebaseAuth_succeeded(_auth):
	notebook = Firebase.Database.get_database_reference("gifts", {})
	notebook.new_data_update.connect(_on_db_data_update)

func _on_db_data_update(resource):
	if !gifts.has(resource):
		gifts.append(resource)
		loadOrnaments()
	return

func loadOrnaments() -> void:
	giftIndex = 0
	if get_tree().get_node_count_in_group("Ornaments") > 0:
		for gift in gifts:
			var ornaments = get_tree().get_nodes_in_group("Ornaments")
			if giftIndex <= ornaments.size():
				ornaments[giftIndex - 1].loadGift(gift)
				giftIndex += 1

func updateMessageButton() -> void:
	if messageButton != null:
		messageButton.visible = !textMessage.is_empty()

func _on_message_button_toggled(toggled_on: bool) -> void:
	if messageButton != null:
		messageOpen = toggled_on
		messageButton.text = "[E] Close Message" if messageOpen else "[E] Open Message"

func toggleMessage() -> void:
	if messagePanel != null:
		messageText.text = textMessage
		messageSender.text = "—" + textSender
		messagePanel.visible = messageOpen
