extends Node3D

# ########################################################################################## #
# NOTE: Este código está en MAYORIA directamente copiado de la demo de gui_panel_3d de godot #
# ########################################################################################## #

signal drawing_is_done(drawing : ImageTexture, attack, health)
signal cancel_drawing

var is_mouse_inside := false
var last_event_pos2D := Vector2()
var last_event_time := -1.0

@export var quad_size : Vector2
@export var offset : Vector3

@onready var node_viewport: SubViewport = $DrawingGUI
@onready var node_quad: MeshInstance3D = $CanvasArea
@onready var node_area: Area3D = $CanvasArea/Area3D
@onready var node_coll: CollisionShape3D = $CanvasArea/Area3D/CollisionShape3D

func _ready() -> void:
	node_area.mouse_entered.connect(_mouse_entered_area)
	node_area.mouse_exited.connect(_mouse_exited_area)
	node_area.input_event.connect(_mouse_input_event)
	if node_quad.get_surface_override_material(0).billboard_mode == BaseMaterial3D.BillboardMode.BILLBOARD_DISABLED:
		set_process(false)
	#de acá para abajo lo he añadido yo para poder crear los espacios de dibujo con tamaño personalizados
	if node_quad.mesh is QuadMesh and quad_size != Vector2.ZERO:
		var quad : QuadMesh = node_quad.mesh as QuadMesh
		if (quad.size != quad_size):
			quad.size = quad_size
	#Añadido para controlar que la resolución y la forma del viewport coincidan
	var view : SubViewport = node_viewport as SubViewport
	view.size = Vector2(node_quad.mesh.get_aabb().size.x * 10, node_quad.mesh.get_aabb().size.y * 10)
	#Control de posición del nuevo viewport en el lienzo aplicando un offset desde el origen del nodo
	#(editar el quad lo mueve independientemente del Nodo3D original)
	node_quad.position += offset
	var col_shape : BoxShape3D = node_coll.shape as BoxShape3D
	col_shape.size = Vector3(quad_size.x, 2, quad_size.y)
	#print(node_quad.mesh.get_aabb().size)
	#print(node_viewport.size)

func initialize(given_position, given_rotation, given_size, new_offset:Vector3):
	position = given_position #+ Vector3(0, 0, 1)
	offset = new_offset
	rotation = given_rotation
	#print("given size: ", given_size)
	quad_size = given_size

func _process(_delta: float) -> void:
	rotate_area_to_billboard()

func _mouse_entered_area() -> void:
	node_viewport.notification(NOTIFICATION_VP_MOUSE_ENTER)
	is_mouse_inside = true

func _mouse_exited_area() -> void:
	node_viewport.notification(NOTIFICATION_VP_MOUSE_EXIT)
	is_mouse_inside = false

func _unhandled_input(input_event: InputEvent) -> void:
	for mouse_event in [InputEventMouseButton, InputEventMouseMotion, InputEventScreenDrag, InputEventScreenTouch]:
		if is_instance_of(input_event, mouse_event):
			return
	node_viewport.push_input(input_event)



func _mouse_input_event(_camera: Camera3D, input_event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void: 
	var quad_mesh_size: Vector2 = node_quad.mesh.size
	var event_pos3D := event_position
	var now := Time.get_ticks_msec() / 1000.0
	event_pos3D = node_quad.global_transform.affine_inverse() * event_pos3D
	
	var event_pos2D := Vector2()
	if is_mouse_inside:
		event_pos2D = Vector2(event_pos3D.x, -event_pos3D.y)
		event_pos2D.x = event_pos2D.x / quad_mesh_size.x
		event_pos2D.y = event_pos2D.y / quad_mesh_size.y
		event_pos2D.x += 0.5
		event_pos2D.y += 0.5
		event_pos2D.x *= node_viewport.size.x
		event_pos2D.y *= node_viewport.size.y

	elif last_event_pos2D != null:
		event_pos2D = last_event_pos2D

	input_event.position = event_pos2D
	if input_event is InputEventMouse:
		input_event.global_position = event_pos2D

	if input_event is InputEventMouseMotion or input_event is InputEventScreenDrag:
		if last_event_pos2D == null:
			input_event.relative = Vector2(0, 0)
		else:
			input_event.relative = event_pos2D - last_event_pos2D
			input_event.velocity = input_event.relative / (now - last_event_time)
	last_event_pos2D = event_pos2D
	last_event_time = now
	node_viewport.push_input(input_event)


func rotate_area_to_billboard() -> void:
	var billboard_mode: BaseMaterial3D.BillboardMode = node_quad.get_surface_override_material(0).billboard_mode
	if billboard_mode > 0:
		var camera := get_viewport().get_camera_3d()
		var look := camera.to_global(Vector3(0, 0, -100)) - camera.global_transform.origin
		look = node_area.position + look
		if billboard_mode == 2:
			look = Vector3(look.x, 0, look.z)
		node_area.look_at(look, Vector3.UP)
		node_area.rotate_object_local(Vector3.BACK, camera.rotation.z)

func _on_drawing_space_2d_drawing_is_done() -> void:
	#var drawing : ImageTexture = ImageTexture.create_from_image(node_viewport.get_texture().get_image())
	var used : Rect2i = node_viewport.get_texture().get_image().get_used_rect()
	var img : Image = node_viewport.get_texture().get_image().get_region(used)
	var drawing : ImageTexture = ImageTexture.create_from_image(img)
	var tween = create_tween().set_parallel(true)
	#tween.tween_property(node_quad.mesh as QuadMesh, "size" , Vector2.ZERO, 0.3)
	tween.tween_property(node_quad, "scale", Vector3.ONE / 100 , 0.5)
	tween.tween_property(node_quad, "rotation", Vector3(0,0,1) , 0.5)
	await tween.finished
	var atk : int = node_viewport.get_texture().get_image().get_size().x * node_viewport.get_texture().get_image().get_size().x 
	var hp : int = used.size.x * used.size.y
	drawing_is_done.emit(drawing, atk, hp)
	queue_free()


func _on_drawing_space_2d_cancel_drawing() -> void:
	cancel_drawing.emit()
	queue_free()
