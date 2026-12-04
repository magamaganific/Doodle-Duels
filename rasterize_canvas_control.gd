extends Node2D

signal done

var p_d = []
#var colors_used = []
var strks = 0
var interp = [Rect2(Vector2(-1, -1), Vector2(-1, -1))]
var prepoi = interp[0].position
var acti = false
@export var is_mouse_inside = true

func fill(vars : Array):
	p_d = vars[0]
	strks = vars[1]
	interp = vars[2]
	prepoi = vars[3]
	queue_redraw()

func _draw():
	#var i = 0
	var nstroke = 0
	var polygon = []
	var color = Color(0.98, 0.98, 0.98, 1.0)
	for point in p_d:
		if nstroke <= strks and point == interp[nstroke].position:
			acti = true
			prepoi = point
		if acti == true:
			polygon.append(point)
			#draw_line(prepoi, point,color, 20)
		if nstroke < strks and point == interp[nstroke].size:
			acti = false
			if !Geometry2D.triangulate_polygon(polygon).is_empty():
				polygon.append(interp[nstroke].position)
				if (polygon.size() > 2):
					draw_polygon(polygon, [color])
			if (polygon.size() > 2):
				draw_polyline(polygon,color, 20)
			draw_circle(polygon.front(), 10,color)
			draw_circle(polygon.back(), 10,color)
			polygon.clear()
			nstroke += 1
		#draw_circle(point, 10,color)
		prepoi = point
		#i += 1
	acti = false
	done.emit()
