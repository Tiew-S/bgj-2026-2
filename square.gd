extends TextureButton

var selected = false
@export var x: int
@export var y: int
@export var kings_neighbor: bool
var data: Model.Square

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (x + y) % 2 == 1:
		modulate.r = 0.8
		modulate.g = 0.8
		modulate.b = 0.8
		
	if kings_neighbor:
		modulate.g = 0.52
		modulate.b = 0.55
