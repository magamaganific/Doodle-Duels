extends Control

signal drawing_is_done

func _process(_delta):
	if Input.is_action_just_pressed("Enter"):
		print("Enter")
		$CanvasLayer2/RasterizeCanvasControl.fill()
		drawing_is_done.emit()
