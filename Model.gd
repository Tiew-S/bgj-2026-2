extends Node

enum PieceType {
	Rook,
	Bishop,
	Knight,
	Queen
}

enum PieceColor {
	White,
	Black
}	

class Piece:
	var type: PieceType;
	var color: PieceColor;
	
	func get_asset():
		if color == PieceColor.White:
			return Model.get_white_piece_asset(type)
		else:
			return Model.get_black_piece_asset(type)
	
class Square:
	var inherent_ai_value: Dictionary[PieceType, int];
	var empty: bool;
	var piece: Piece;
	
const BISHOP_B = preload("res://assets/bishop_b.png")
const BISHOP_W = preload("res://assets/bishop_w.png")
const KNIGHT_B = preload("res://assets/knight_b.png")
const KNIGHT_W = preload("res://assets/knight_w.png")
const QUEEN_B = preload("res://assets/queen_b.png")
const QUEEN_W = preload("res://assets/queen_w.png")
const ROOK_B = preload("res://assets/rook_b.png")
const ROOK_W = preload("res://assets/rook_w.png")
		
var board = []

func get_white_piece_asset(type: PieceType):
	match type:
		PieceType.Rook:
			return ROOK_W
		PieceType.Bishop:
			return BISHOP_W
		PieceType.Knight:
			return KNIGHT_W
		PieceType.Queen:
			return QUEEN_W
			
func get_black_piece_asset(type: PieceType):
	match type:
		PieceType.Rook:
			return ROOK_B
		PieceType.Bishop:
			return BISHOP_B
		PieceType.Knight:
			return KNIGHT_B
		PieceType.Queen:
			return QUEEN_B

func _ready():
	for x in range(11):
		board.append([])
		for y in range(11):
			var square: Square = Square.new()
			square.empty = true
			square.piece = null
			
			for piece in PieceType.values():
				match piece:
					PieceType.Rook:
						if x >= 4 && x <= 6 || y >= 4 && y <= 6:
							square.inherent_ai_value.set(PieceType.Rook, 7)
					PieceType.Bishop:
						if abs(abs(x-5) - abs(y-5)) < 2:
							square.inherent_ai_value.set(PieceType.Bishop, 7)
					PieceType.Knight:
						if (x-5) ** 2 + (y-5) ** 2 < 14.5:
							square.inherent_ai_value.set(PieceType.Knight, 7)
					PieceType.Queen:
						if x >= 4 && x <= 6 || y >= 4 && y <= 6 || abs(abs(x-5) - abs(y-5)) < 2:
							square.inherent_ai_value.set(PieceType.Queen, 7)
							
							
			if x >= 4 && x <= 6 && y >= 4 && y <= 6:	
				for key in square.inherent_ai_value.keys():
					square.inherent_ai_value.set(key, square.inherent_ai_value.get(key) + 10)
			board[x].append(square)
