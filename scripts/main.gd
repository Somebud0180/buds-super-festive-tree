extends Node
@onready var tree = $Tree
@onready var messageButton = %MessageButton
@onready var messagePanel = %Panel
@onready var messageText = %Message
@onready var messageSender = %Sender
@onready var audioPlayer = %AudioStreamPlayer
@onready var virtualJoystick = %VirtualJoystick

var acc
var prev_mag = 0.0
var notebook: FirebaseDatabaseReference
var gifts: Array[FirebaseResource]
var giftIndex: int = 1
var textSender: String = ""
var controllerConnected: bool = false
var joyID: int = 0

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
	updateMessageButton()
	
	for ornament in get_tree().get_nodes_in_group("Ornaments"):
		ornament.main = self
	
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_update_Controller()
	
	virtualJoystick.visible = Sensors.is_touchscreen()

func _on_joy_connection_changed() -> void:
	_update_Controller()

func _update_Controller() -> void:
	if Input.get_connected_joypads().size() > 0:
		controllerConnected = true
		joyID = Input.get_connected_joypads()[0]
		Input.set_joy_motion_sensors_enabled(joyID, true)
	else:
		controllerConnected = false

func _process(_delta):
	if controllerConnected:
		acc = Input.get_joy_accelerometer(joyID)
	else:
		acc = Sensors.get_accelerometer()
	
	var mag = acc.length()
	if mag > prev_mag + 0.1:
		var giftsCount = gifts.size() - 1
		if giftsCount > 0:
			var randInt = randi_range(1, giftsCount.size())
			textMessage = gifts[randInt].data.message
			textSender = gifts[randInt].data.name
			toggleMessage()
	
	prev_mag = mag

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
		if textMessage.is_empty() && !messagePanel.visible:
			messageButton.self_modulate = Color("ffffff00")
			messageButton.disabled = true
		else:
			messageButton.self_modulate = Color("ffffffff")
			messageButton.disabled = false

func _on_message_button_toggled(toggled_on: bool) -> void:
	if messageButton != null:
		messageOpen = toggled_on
		messageButton.text = "[E] Close Message" if messageOpen else "[E] Open Message"

func toggleMessage() -> void:
	updateMessageButton()
	if messagePanel != null:
		messageText.text = textMessage
		messageSender.text = "—" + textSender
		messagePanel.visible = messageOpen


func _on_mute_button_toggled(toggled_on: bool) -> void:
	var tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	if toggled_on:
		tween.tween_property(audioPlayer, "volume_db", -80.0, 0.5)
		return
	else:
		tween.tween_property(audioPlayer, "volume_db", -4.0, 0.5)
		return
