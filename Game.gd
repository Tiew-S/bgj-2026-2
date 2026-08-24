extends Control

enum Phase {
	Placement,
	Battle
}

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
	if Model.board[y][x].empty && len(court):
		Model.board[y][x].empty = false
		Model.board[y][x].piece = Model.Piece.new()
		Model.board[y][x].piece.color = Model.PieceColor.White
		Model.board[y][x].piece.type = court.pop_front()
		$PlacementPhaseUI/Piece.scale *= 0.95
		
func battle(x: int, y: int):
	if turn == Model.PieceColor.White:
		selection = Vector2i(x, y)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	court.shuffle()
	
var selection = null
var turn = Model.PieceColor.White
	
func white_turn():
	turn = Model.PieceColor.White
	
func black_turn():
	selection = null
	turn = Model.PieceColor.Black

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match phase:
		Phase.Placement:
			$BattlePhaseUI.visible = false
			$PlacementPhaseUI.visible = true
			if len(court) > 0:
				$PlacementPhaseUI/Piece.texture = Model.get_white_piece_asset(court.front())
			else:
				$PlacementPhaseUI/Piece.texture = null
				$BattlePhaseAnnounce.visible = true
				await get_tree().create_timer(2).timeout
				$BattlePhaseAnnounce.visible = false
				phase = Phase.Battle
				click.disconnect(placement)
			
			if !click.is_connected(placement):
				click.connect(placement)
			
		Phase.Battle:
			
			$BattlePhaseUI.visible = true
			$PlacementPhaseUI.visible = false
			if !click.is_connected(battle):
				click.connect(battle)
			
