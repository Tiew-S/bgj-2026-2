extends Button


@export var x: int
@export var y: int
@export var kings_neighbor: bool
var data: Model.Square

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (x + y) % 2 == 1:
		$Tile.modulate.b = 0.8
		$Tile.modulate.r = 0.8
		$Tile.modulate.g = 0.8
		
	if kings_neighbor:
		$Tile.modulate.g = 0.52
		$Tile.modulate.b = 0.55
		
	self.pressed.connect(func(): get_parent().get_parent().click.emit(x, y))

var t = 0.0
func _process(delta: float) -> void:
	t += delta
	self.data = Model.board[y][x]	
	if data.empty:
		$Piece.texture = null
	else:
		if data.piece != null:
			$Piece.texture = data.piece.get_asset()
		
	if get_parent().get_parent().selection == Vector2i(x, y):
		$Piece.rotation = move_toward($Piece.rotation, -0.3, delta * 5)
		$Piece.offset.y = move_toward($Piece.offset.y, -20, delta * 300)
		$Piece.scale = Vector2((sin(5*t) / 20 + 1.2), (cos(5*t) / 20 + 1.2))
	else:
		$Piece.offset.y = move_toward($Piece.offset.y, 0, delta * 300)
		$Piece.rotation = move_toward($Piece.rotation, 0, delta * 5)
		$Piece.scale = Vector2.ONE
	
	$TileMarker.modulate.a = move_toward($TileMarker.modulate.a, float(get_parent().get_parent().legal_positions_for_selection.has(Vector2i(x, y))), 20*delta)
	$DebugData.text = "Empty: " + str(data.empty) + "\n" +\
					  "Piece: " + str(data.piece.type if data.piece != null else "null") + "\n"
