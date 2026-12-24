extends Node
@onready var tree = $Tree
var notebook: FirebaseDatabaseReference
var gifts: Array[FirebaseResource]
var giftIndex: int = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Firebase.Auth.signup_succeeded.connect(_on_FirebaseAuth_succeeded)
	Firebase.Auth.login_anonymous()

func _on_FirebaseAuth_succeeded(_auth):
	notebook = Firebase.Database.get_database_reference("gifts", { FirebaseDatabaseReference.LIMIT_TO_FIRST : 19 })
	notebook.new_data_update.connect(_on_db_data_update)

func _on_db_data_update(resource):
	if !gifts.has(resource):
		gifts.append(resource)
		loadOrnaments()
	return

func loadOrnaments() -> void:
	if get_tree().get_node_count_in_group("Ornaments") > 0:
		for gift in gifts:
			var ornaments = get_tree().get_nodes_in_group("Ornaments")
			if giftIndex <= ornaments.size():
				ornaments[giftIndex - 1].loadGift(gift)
				giftIndex += 1
