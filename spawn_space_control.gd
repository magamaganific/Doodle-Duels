extends Control

signal size_is_set(space_size, center) #Para mandarselo a main y crear un espacio de dibujo con tamaño personalizado

@export var is_mouse_inside := true
var space_size : Vector2 = Vector2.ZERO
var origin : Vector2 = Vector2.ZERO
var end : Vector2 = Vector2.ZERO
@export var size_min := -100
@export var size_max := 100

func _process(_delta):
	if Input.is_action_just_pressed("LeftClick") and is_mouse_inside:
		origin = get_local_mouse_position()
		#print("doode space origin set to:", origin)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and origin > Vector2.ZERO\
			and end != get_local_mouse_position() and is_mouse_inside:
		end = get_local_mouse_position()
		queue_redraw()
	if Input.is_action_just_released("LeftClick") and origin != Vector2.ZERO: 	# and space_size > Vector2(100, 100)
		#print("FINAL calculation = ", space_size)
		var center = origin + space_size / 2 									#aquí se guarda la posición original del cuadrado
		#print("center = ", center)
		#print("size = ", space_size)
		if space_size.x < 0: 													#estos dos "ifs" afectan a la posición original del cuadrado
			space_size.x = -space_size.x
		if space_size.y < 0:
			space_size.y = -space_size.y
		size_is_set.emit(space_size, center)

func _draw() -> void:
	if origin > Vector2.ZERO:
		space_size = end - origin
		space_size = Vector2(clamp(space_size.x, size_min, size_max), clamp(space_size.y, size_min, size_max))
		#if space_size > min_size and space_size < max_size:
		draw_rect(Rect2(origin, space_size), Color(0.75, 0.75, 0.75, 0.341), false, 1 , false)
		#draw_circle(origin + space_size/2, 1, Color(1.0, 0.0, 0.0, 1.0)) #Me permite controlar la posición del recuadro gracias a ver el centro que se usa de origen al crear el mesh3D
	#print("calculation = ", end - origin)

func clear_area():
	origin = Vector2.ZERO
	queue_redraw()
