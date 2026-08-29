extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$FadeScreen.visible = true
	$FadeScreen.modulate.a = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func restart_game() -> void:
	await create_tween().bind_node($FadeScreen)\
		.tween_property($FadeScreen, "modulate", Color.WHITE, 0.3).finished
	var game = $Game
	remove_child(game)
	game.queue_free()
	Model.reset_board()
	add_child(load("res://game.tscn").instantiate())
	await create_tween().bind_node($FadeScreen)\
		.tween_property($FadeScreen, "modulate", Color.TRANSPARENT, 0.3).finished
	
func to_game() -> void:
	await create_tween().bind_node($FadeScreen)\
		.tween_property($FadeScreen, "modulate", Color.WHITE, 0.3).finished
	var menu = $Menu
	if menu != null:
		remove_child(menu)
		menu.queue_free()
	Model.reset_board()
	add_child(load("res://game.tscn").instantiate())
	await create_tween().bind_node($FadeScreen)\
		.tween_property($FadeScreen, "modulate", Color.TRANSPARENT, 0.3).finished
	
func to_menu() -> void:
	await create_tween().bind_node($FadeScreen)\
		.tween_property($FadeScreen, "modulate", Color.WHITE, 0.3).finished
	var game = $Game
	if game != null:
		remove_child(game)
		game.queue_free()
	Model.reset_board()
	add_child(load("res://menu.tscn").instantiate())
	await create_tween().bind_node($FadeScreen)\
		.tween_property($FadeScreen, "modulate", Color.TRANSPARENT, 0.3).finished
