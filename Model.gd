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
	var type: Model.PieceType;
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
			
func is_in_board(pos: Vector2i):
	if pos.x < 0:
		return false
	if pos.x > 10:
		return false
	if pos.y < 0:
		return false
	if pos.y > 10:
		return false
	return true
			
func get_legal_positions_for_piece_at(x: int, y: int):
	var type = board[y][x].piece.type
	var positions = []
	match type:
		PieceType.Rook:
			for dir in [Vector2i.UP, Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				for i in range(1, 11):
					var pos = Vector2i(x, y) + i*dir
					if !is_in_board(pos):
						break
					if pos.x == 5 && pos.y == 5:
						break
					if !board[pos.y][pos.x].empty:
						if (board[y][x].piece.color == \
						board[pos.y][pos.x].piece.color):
							break
						else:
							positions.append(pos)
							break
					positions.append(pos)
		PieceType.Bishop:
			for dir in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				for i in range(1, 11):
					var pos = Vector2i(x, y) + i*dir
					if !is_in_board(pos):
						break
					if pos.x == 5 && pos.y == 5:
						break
					if !board[pos.y][pos.x].empty:
						if (board[y][x].piece.color == \
						board[pos.y][pos.x].piece.color):
							break
						else:
							positions.append(pos)
							break
					positions.append(pos)
		PieceType.Queen:
			for dir in [Vector2i.UP, Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				for i in range(1, 11):
					var pos = Vector2i(x, y) + i*dir
					#print(pos)
					if !is_in_board(pos):
						break
					if pos.x == 5 && pos.y == 5:
						break
					if !board[pos.y][pos.x].empty:
						if (board[y][x].piece.color == \
						board[pos.y][pos.x].piece.color):
							break
						else:
							positions.append(pos)
							break
					positions.append(pos)
					
		PieceType.Knight:
			for pos in [
				Vector2i(2, 1),
				Vector2i(-2, 1),
				Vector2i(2, -1),
				Vector2i(-2, -1),
				Vector2i(1, 2),
				Vector2i(-1, 2),
				Vector2i(1, -2),
				Vector2i(-1, -2),
			]:
				pos = Vector2i(x, y) + pos
				if is_in_board(pos) && \
				(board[pos.y][pos.x].empty || \
				(board[pos.y][pos.x].piece.color != \
				board[y][x].piece.color)):
					positions.append(pos)
	return positions
	
func reset_board():
	for row in board:
		for square in row:
			square.empty = true
			square.piece = null
					

func _ready():
	for y in range(11):
		board.append([])
		for x in range(11):
			var square: Square = Square.new()
			square.empty = true
			square.empty = !(x == 5 && y == 5)
			square.piece = null
			
			for piece in [PieceType.Rook, PieceType.Bishop, PieceType.Queen, PieceType.Knight]:
				square.inherent_ai_value.set(piece, 0)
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
							
			#print(square.inherent_ai_value)
			if x >= 4 && x <= 6 && y >= 4 && y <= 6:	
				for key in square.inherent_ai_value.keys():
					square.inherent_ai_value.set(key, square.inherent_ai_value.get(key) + 10)
			board[y].append(square)
			
func get_all_white_pieces():
	var white_piece_positions = []
	for y in range(11):
		for x in range(11):
			if board[y][x].empty:
				continue
			if board[y][x].piece.color == PieceColor.White:
				white_piece_positions.append(Vector2i(x, y))
	return white_piece_positions
	
func get_position_of_random_white_piece():
	var white_piece_positions  = get_all_white_pieces()
	return white_piece_positions.pick_random()
