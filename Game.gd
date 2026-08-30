extends Control

enum Phase {
	Placement,
	Battle
}

var health = 3
var score = 0
var game_over = false
var time_since_game_over = 0.0

var phase = Phase.Placement;
var court = [
	Model.PieceType.Rook,
	Model.PieceType.Knight,
	Model.PieceType.Bishop,
	Model.PieceType.Queen,
	Model.PieceType.Bishop,
	Model.PieceType.Knight,
	Model.PieceType.Rook,
	Model.PieceType.Knight,
	Model.PieceType.Rook,
	Model.PieceType.Bishop,
]

signal click(x, y)

func placement(x: int, y: int):
	if len(court) && !(x == 5 && y == 5):
		if Model.board[y][x].empty:
			$Sounds/PlacePiece.play()
			Model.board[y][x].empty = false
			Model.board[y][x].piece = Model.Piece.new()
			Model.board[y][x].piece.color = Model.PieceColor.White
			Model.board[y][x].piece.type = court.pop_front()
			get_square_at(x, y).pulse()
			$PlacementPhaseUI/Piece.scale -= Vector2(0.05, 0.05)
		else:   
			$Sounds/PickUpPiece.play()
			Model.board[y][x].empty = true
			court.push_back(Model.board[y][x].piece.type)
			Model.board[y][x].piece = null
			$PlacementPhaseUI/Piece.scale += Vector2(0.05, 0.05)
		
func get_square_at(x: int, y: int):
	return $Board.get_node("Square" + str(y*11 + x + 1))
		
		
	
func battle(x: int, y: int):
	if game_over:
		return
	match turn:
		Model.PieceColor.White:
			if selection != null && legal_positions_for_selection.has(Vector2i(x, y)):
				if !Model.board[y][x].empty && Model.board[y][x].piece.color == Model.PieceColor.Black:
					enemy_pos = null
				Model.board[y][x].empty = false
				Model.board[selection.y][selection.x].empty = true
				Model.board[y][x].piece = Model.board[selection.y][selection.x].piece
				Model.board[selection.y][selection.x].piece = null
				get_square_at(x, y).animate_from_tile_at(selection.x, selection.y)
				selection = null
				score += 1
				$Sounds/PlacePiece.play()
				black_turn()
			else:
				if !Model.board[y][x].empty && Model.board[y][x].piece.color == Model.PieceColor.White && Vector2i(x, y) != selection:
					$Sounds/PickUpPiece.play()
					selection = Vector2i(x, y)
				else:
					selection = null
			
	if selection != null:
		legal_positions_for_selection = Model.get_legal_positions_for_piece_at(selection.x, selection.y)
	else:
		legal_positions_for_selection = []
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	court.shuffle()
	
var selection = null
var legal_positions_for_selection = []
var turn = Model.PieceColor.White
	
func white_turn():
	turn = Model.PieceColor.White
	
func black_turn():
	selection = null
	turn = Model.PieceColor.Black
	
var stop = false
var enemy_pos = null

func ai_move_piece_on_enemy_pos():
	var type = Model.board[enemy_pos.y][enemy_pos.x].piece.type
	var values = []
	var positions = Model.get_legal_positions_for_piece_at(enemy_pos.x, enemy_pos.y)
	positions.shuffle()
	for pos in positions:
		#print(Model.board[pos.y][pos.x].inherent_ai_value)
		var value = Model.board[pos.y][pos.x].inherent_ai_value[type]
		if Model.board[pos.y][pos.x].piece != null:
			match Model.board[pos.y][pos.x].piece.type:
				Model.PieceType.Knight | Model.PieceType.Bishop:
					value += 3
				Model.PieceType.Rook:
					value += 7
				Model.PieceType.Queen:
					value += 9
		values.append(value)
		
	var max_value_i = 0
	for value_i in range(len(values)):
		if values[value_i] > values[max_value_i]:
			max_value_i = value_i
		
	#print(values)
	var target = positions[max_value_i]
	Model.board[target.y][target.x].empty = false
	Model.board[target.y][target.x].piece = Model.board[enemy_pos.y][enemy_pos.x].piece
	Model.board[enemy_pos.y][enemy_pos.x].empty = true
	Model.board[enemy_pos.y][enemy_pos.x].piece = null
	get_square_at(target.x, target.y).animate_from_tile_at(enemy_pos.x, enemy_pos.y)
	enemy_pos = target
	$Sounds/Slide.play()


func replace_enemy():
	var r_pos = Model.get_position_of_random_white_piece()
	
	enemy_pos = r_pos
	black_turn()
	Model.board[r_pos.y][r_pos.x].piece.color = Model.PieceColor.Black
	$Sounds/Change.play()
	get_square_at(r_pos.x, r_pos.y).spin()
	
func show_ui(ui: Control):
	ui.visible = true
	#ui.process_mode = Node.PROCESS_MODE_INHERIT

func hide_ui(ui: Control):
	ui.visible = false
	#ui.process_mode = Node.PROCESS_MODE_DISABLED

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#print(Model.board[0][0].empty)
	if game_over:
		hide_ui($BattlePhaseUI)
		show_ui($GameOverUI)
		AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Music"), 0, true)
		time_since_game_over += delta
		$KingImage.position = Vector2(529, 529 - 250) + Vector2(time_since_game_over * 500, ((time_since_game_over - 0.5)**2) * 1000)
		$KingImage.rotation = time_since_game_over * 20
		$KingImage/Smoke.emitting = true
		return
		
	if stop:
		return
	match phase:
		Phase.Placement:
			if !click.is_connected(placement):
				click.connect(placement)
			hide_ui($BattlePhaseUI)
			show_ui($PlacementPhaseUI)
			if len(court) > 0:
				$PlacementPhaseUI/Piece.texture = Model.get_white_piece_asset(court.front())
			else:
				hide_ui($PlacementPhaseUI)
				$PlacementPhaseUI/Piece.texture = null
				$BattlePhaseAnnounce.visible = true
				stop = true
				await get_tree().create_timer(1).timeout
				stop = false
				$BattlePhaseAnnounce.visible = false
				phase = Phase.Battle
				replace_enemy()
				click.disconnect(placement)
			

			
		Phase.Battle:
			show_ui($BattlePhaseUI)
			hide_ui($PlacementPhaseUI)
			if !click.is_connected(battle):
				click.connect(battle)
			if turn == Model.PieceColor.Black:
				stop = true
				await get_tree().create_timer(0.7).timeout
				stop = false
				if enemy_pos != null:
					ai_move_piece_on_enemy_pos()
					if enemy_pos.x >= 4 && enemy_pos.y >= 4 && enemy_pos.x <= 6 && enemy_pos.y <= 6:
						health -= 1
						$Camera2D.trauma = 3
						if health == 0:
							$Camera2D.trauma = 5
							game_over = true
							$Sounds/GameOver.play()
						else:
							$Sounds/Hit.play()
					white_turn()
				else:
					replace_enemy()
					
			if turn == Model.PieceColor.White:
				if !Model.get_all_white_pieces():
					black_turn()
				
func _exit_tree() -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Music"), 0, false)
