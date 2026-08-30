extends Control

@onready var slides = [
	$Slide1,
	$Slide2,
	$Slide3,
	$Slide4,
	$Slide5
]
var current_slide = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_next_button_pressed() -> void:
	if current_slide < len(slides) - 1:
		slides[current_slide].visible = false
		current_slide += 1
		slides[current_slide].visible = true
	if current_slide == len(slides) - 1:
		$OkButton.visible = true
		$NextButton.visible = false

func _on_back_button_pressed() -> void:
	if current_slide > 0:
		slides[current_slide].visible = false
		current_slide -= 1
		slides[current_slide].visible = true
	else:
		visible = false
	if current_slide != len(slides) - 1:
		$OkButton.visible = false
		$NextButton.visible = true


func _on_ok_button_pressed() -> void:
	slides[current_slide].visible = false
	current_slide = 0
	slides[current_slide].visible = true
	visible = false
	$OkButton.visible = false
	$NextButton.visible = true


func _on_tutorial_slideshow_button_pressed() -> void:
	visible = true
