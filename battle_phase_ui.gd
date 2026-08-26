extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for i in range(1, 4):
		get_node("Heart" + str(i)).visible = get_parent().health >= i
	$ScoreLabel.text = str(get_parent().score)
