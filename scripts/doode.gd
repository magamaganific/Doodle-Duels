extends CharacterBody3D

@onready var doode_collision : CollisionShape3D = $DoodeCollision
var collision_size : Vector3


func _ready():
	var box : BoxShape3D = doode_collision.shape as BoxShape3D
	box.size = collision_size

#func _physics_process(_delta: float) -> void:
	#move_and_slide()

func _process(_delta: float):
	pass

func initialize(drawing : ImageTexture, start_position, start_rotation):
	$DoodeSprite.texture = drawing
	position = start_position + Vector3(0, 0, 10)
	rotation =  start_rotation
	collision_size = Vector3($DoodeSprite.texture.get_size().x / 10, $DoodeSprite.texture.get_size().y / 10, 10)
