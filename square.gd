extends Area2D


@export var x: int
@export var y: int
@export var kings_neighbor: bool
var data: Model.Square
var piece_position_offset = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = Vector2(x*96, y*96)
	if name != "Square" + str(y*11 + x + 1):
		print(name, "  ", x, " ", y)
	if (x + y) % 2 == 1:
		$Tile.modulate.b = 0.8
		$Tile.modulate.r = 0.8
		$Tile.modulate.g = 0.8
		
	if kings_neighbor:
		$Tile.modulate.g = 0.52
		$Tile.modulate.b = 0.55
		
	#self.pressed.connect(func(): get_parent().get_parent().click.emit(x, y))
	
func spin():
	$Piece.rotation = 2 * PI
	
func pulse():
	$Piece.scale = Vector2(1.3, 1.3)
	
func animate_from_tile_at(x: int, y: int):
	piece_position_offset = get_parent().get_parent().get_square_at(x, y).global_position - global_position
	get_parent().get_parent().get_node("Camera2D").anim_offset = -piece_position_offset / 5


var t = 0.0
func _process(delta: float) -> void:
	t += delta
	self.data = Model.board[y][x]	
	if data.empty:
		$Piece.texture = null
	else:
		$Piece.texture = data.piece.get_asset()
		
	piece_position_offset *= 1 - 30*delta
	
	$Piece.position = piece_position_offset + Vector2(48, 48)
	
	if get_parent().get_parent().selection == Vector2i(x, y):
		$Piece.rotation = move_toward($Piece.rotation, -0.3, delta * 5)
		$Piece.offset.y = move_toward($Piece.offset.y, -20, delta * 300)
		$Piece.scale = Vector2((sin(5*t) / 20 + 1.2), (cos(5*t) / 20 + 1.2))
	else:
		if $Piece.offset.y != 0:
			$Piece.offset.y = move_toward($Piece.offset.y, 0, delta * 300)
			$Piece.rotation = move_toward($Piece.rotation, 0, delta * 5)
			$Piece.scale = Vector2.ONE
		else:
			$Piece.scale.x = move_toward($Piece.scale.x, 1, delta * 10)
			$Piece.scale.y = move_toward($Piece.scale.y, 1, delta * 10)
			$Piece.rotation = move_toward($Piece.rotation, 0, delta * 30)
	$TileMarker.modulate.a = move_toward($TileMarker.modulate.a, float(get_parent().get_parent().legal_positions_for_selection.has(Vector2i(x, y))), 20*delta)
	$DebugData.text = "Empty: " + str(data.empty) + "\n" +\
					  "Piece: " + str(data.piece.type if data.piece != null else "null") + "\n"


func _input(event):
	if event == null:
		return
	if event is InputEventMouseButton:
		event = event as InputEventMouseButton
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			var r = (event.global_position - global_position)

			if r.x < 96 && r.y < 96 && r.x >= 0 && r.y >= 0:
				#print(r, x, y)
				get_parent().get_parent().click.emit(x, y)
