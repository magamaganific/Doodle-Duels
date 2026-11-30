extends Node

var color = Color(0.0, 0.0, 0.0, 1.0)

@export var doode_scene : PackedScene
const PAINT_SCENE = preload("res://painting_space_3d.tscn")

func _on_doode_spawn_space_size_is_set(space_size: Variant, offset: Variant) -> void:
	#print("hi from main (size_is_set)")
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_DISABLED
	var painting = PAINT_SCENE.instantiate()
	painting.initialize($DoodeSpawnSpace.position, $DoodeSpawnSpace.rotation, space_size, offset)
	add_child(painting)
	painting.drawing_is_done.connect(_on_drawing_is_done)

func _on_drawing_is_done():
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_ALWAYS
