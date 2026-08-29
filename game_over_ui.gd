extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$GoAgain.pressed.connect(get_tree().root.get_node("Main").restart_game)
	$Menu.pressed.connect(get_tree().root.get_node("Main").to_menu)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$ScoreLabel.text = str(get_parent().score)
