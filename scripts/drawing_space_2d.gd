extends Control

signal drawing_is_done
signal cancel_drawing
@onready var p_contr := $CanvasLayer/CanvasPaintControl

func _ready():
	if get_local_mouse_position() != Vector2.ZERO:
		$CanvasLayer/CanvasPaintControl.is_mouse_inside = true

func _process(_delta):
	if Input.is_action_just_pressed("Erase"):
		cancel_drawing.emit()
	if Input.is_action_just_pressed("Enter"):
		#print("Enter")
		if p_contr.points_drawn.size() < 1:
			cancel_drawing.emit()
		else:
			var vars = [p_contr.points_drawn, p_contr.strokes,\
						 p_contr.interpolate, p_contr.prevpoint]
			$CanvasLayer2/RasterizeCanvasControl.fill(vars)
			#print("Points drawn: ",p_contr.points_drawn.size(), "\nStrokes: ", vars[1], "\nInterpolate: ", vars[2])
			await RenderingServer.frame_post_draw
			drawing_is_done.emit()
	if Input.is_action_just_pressed("RightClick"):
		p_contr.fill_is_active = !p_contr.fill_is_active
