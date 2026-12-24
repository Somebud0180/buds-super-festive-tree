extends VirtualJoystick


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if OS.get_name() == "iOS" || OS.get_name() == "Android" || OS.has_feature("mobile"):
		visible = true
