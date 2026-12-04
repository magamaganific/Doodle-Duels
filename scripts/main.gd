extends Node

var color = Color(0.0, 0.0, 0.0, 1.0) #variable global, para que el cambio de color con la paleta afecte al trazo en el espacio de dibujo
var doodes = []
const DOODE_SCENE = preload("res://doode.tscn")
const PAINT_SCENE = preload("res://painting_space_3d.tscn")


func _on_doode_spawn_space_size_is_set(space_size: Variant, offset: Variant) -> void:
	#print("hi from main (size_is_set)")
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_DISABLED
	#$DoodeSpawnSpace.find_child("SpawnSpaceControl").clear_area()
	var painting = PAINT_SCENE.instantiate()
	painting.initialize($DoodeSpawnSpace.position, $DoodeSpawnSpace.rotation, space_size, offset)
	add_child(painting)
	painting.cancel_drawing.connect(_drawing_canceled)
	painting.drawing_is_done.connect(_on_drawing_is_done)

func _on_drawing_is_done(drawing : ImageTexture, pos, rot):
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_ALWAYS
	var doode : Node3D = DOODE_SCENE.instantiate()
	doode.initialize(drawing, pos, rot)
	add_child(doode)
	#var spawn = 
	#doode.position = 

func _drawing_canceled():
	print("drawing canceled")
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_ALWAYS
	$DoodeSpawnSpace.find_child("SpawnSpaceControl").clear_area()
