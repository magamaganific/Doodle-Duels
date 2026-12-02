extends Node2D

signal done

var points_drawn = []
#var colors_used = []
var strokes = 0
var interpolate = [Rect2(Vector2(-1, -1), Vector2(-1, -1))]
var prevpoint = interpolate[0].position
var active = false
@export var is_mouse_inside = true

func _process(_delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and is_mouse_inside and get_global_mouse_position() != prevpoint: # and Main.is_mouse_inside 
		if interpolate[strokes].position == Vector2(-1, -1):
			interpolate[strokes].position = get_global_mouse_position()
			interpolate.append(Rect2(Vector2(-1, -1), Vector2(-1, -1)))
			#print("Start position[",strokes,"]", interpolate[strokes].position)
		points_drawn.append(get_global_mouse_position())
		#colors_used.append(Main.color)
		prevpoint = get_global_mouse_position()
		#queue_redraw()
	if (Input.is_action_just_released("LeftClick") and interpolate[strokes].position != Vector2(-1, -1)) \
		or (!is_mouse_inside and interpolate[strokes].position != Vector2(-1, -1)):
		interpolate[strokes].size = prevpoint
		#print("-End:  position[",strokes,"]", prevpoint)
		strokes += 1

func fill():
	queue_redraw()

func _draw():
	#var i = 0
	var nstroke = 0
	var polygon = []
	var color = Color(0.98, 0.98, 0.98, 1.0)
	for point in points_drawn:
		if nstroke <= strokes and point == interpolate[nstroke].position:
			active = true
			prevpoint = point
		if active == true:
			polygon.append(point)
			#draw_line(prevpoint, point,color, 20)
		if nstroke < strokes and point == interpolate[nstroke].size:
			active = false
			if !Geometry2D.triangulate_polygon(polygon).is_empty():
				polygon.append(interpolate[nstroke].position)
				if (polygon.size() > 2):
					draw_polygon(polygon, [color])
			draw_polyline(polygon,color, 20)
			draw_circle(polygon.front(), 10,color)
			draw_circle(polygon.back(), 10,color)
			polygon.clear()
			nstroke += 1
		#draw_circle(point, 10,color)
		prevpoint = point
		#i += 1
	active = false
	done.emit()
