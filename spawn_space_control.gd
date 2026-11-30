extends Control

signal size_is_set(space_size, origin) #Para mandarselo a main y crear un espacio de dibujo con tamaño personalizado

@export var is_mouse_inside := true
var space_size : Vector2 = Vector2.ZERO
var origin : Vector2 = Vector2.ZERO
var end : Vector2 = Vector2.ZERO

func _process(_delta):
	if Input.is_action_just_pressed("LeftClick") and is_mouse_inside:
		origin = get_local_mouse_position()
		#print("doode space origin set to:", origin)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and origin > Vector2.ZERO\
			and end != get_local_mouse_position() and is_mouse_inside:
		queue_redraw()
	if Input.is_action_just_released("LeftClick") and origin != Vector2.ZERO: # and space_size > Vector2(100, 100)
		#print("FINAL calculation = ", space_size)
		size_is_set.emit(space_size, origin)

func _draw() -> void:
	end = get_local_mouse_position()
	if origin > Vector2.ZERO:
		draw_rect(Rect2(origin, end - origin), Color(0.0, 1.0, 0.767, 1.0), false, 1, false)
		space_size = end - origin
	#print("calculation = ", end - origin)
