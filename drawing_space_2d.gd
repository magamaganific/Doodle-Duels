extends Control

signal drawing_is_done
signal cancel_drawing
@onready var paint_control := $CanvasLayer/CanvasPaintControl

func _process(_delta):
	if Input.is_action_just_pressed("Enter"):
		#print("Enter")
		if paint_control.points_drawn.size() < 1:
			cancel_drawing.emit()
		else:
			$CanvasLayer2/RasterizeCanvasControl.fill()
			await RenderingServer.frame_post_draw
			drawing_is_done.emit()
