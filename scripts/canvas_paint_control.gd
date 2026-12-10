extends Node2D

@export var points_drawn = []
@export var fill_is_active : bool
var colors_used = []
var strokes = 0
var fill_stroke = []
var interpolate = [Rect2(Vector2(-1, -1), Vector2(-1, -1))]
var prevpoint = interpolate[0].position
var active = false
@export var is_mouse_inside = false

func _process(_delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and is_mouse_inside and get_global_mouse_position() != prevpoint: # and Globals.is_mouse_inside 
		if interpolate[strokes].position == Vector2(-1, -1):
			interpolate[strokes].position = get_global_mouse_position()
			interpolate.append(Rect2(Vector2(-1, -1), Vector2(-1, -1)))
			fill_stroke.append(fill_is_active)
			#print("Start position[",strokes,"]", interpolate[strokes].position)
		points_drawn.append(get_global_mouse_position())
		colors_used.append(Globals.color)
		prevpoint = get_global_mouse_position()
		queue_redraw()
	if (Input.is_action_just_released("LeftClick") and interpolate[strokes].position != Vector2(-1, -1)): # \
		#or (!is_mouse_inside and interpolate[strokes].position != Vector2(-1, -1)):
		interpolate[strokes].size = prevpoint
		queue_redraw()
		#print("-End:  position[",strokes,"]", prevpoint)
		strokes += 1

func _draw():
	var i = 0
	var nstroke = 0
	var polygon = []
	for point in points_drawn:
		if nstroke <= strokes and point == interpolate[nstroke].position:
			active = true
			prevpoint = point
		if active == true:
			draw_line(prevpoint, point, colors_used[i], 10)
			polygon.append(point)
		if nstroke < strokes and point == interpolate[nstroke].size:
			active = false
			if !Geometry2D.triangulate_polygon(polygon).is_empty() and fill_stroke[nstroke]:
				if (polygon.size() > 2):
					draw_line(polygon.front(), polygon.back(), colors_used[i], 10)
					polygon.append(interpolate[nstroke].position)
					draw_polygon(polygon, [colors_used[i]])
			polygon.clear()
			nstroke += 1
		draw_circle(point, 5, colors_used[i])
		prevpoint = point
		i += 1
	active = false
