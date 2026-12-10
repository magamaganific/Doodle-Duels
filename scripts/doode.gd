extends CharacterBody3D

@onready var doode_collision : CollisionShape3D = $DoodeCollision
@onready var doode_detection : CollisionShape3D = $DetectionArea
var collision_size : Vector3

var attack = 10
var hp = 10

@export var gravity = 500
var target_velocity = Vector3.ZERO

func _ready():
	set_physics_process(false)
	var box : BoxShape3D = doode_collision.shape as BoxShape3D
	var area : CylinderShape3D = doode_detection.shape as CylinderShape3D
	box.size = collision_size
	area.height = box.size.y / 2
	area.radius = box.size.x / 2 + 10
	await $AnimationPlayer.animation_finished
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		target_velocity.y = target_velocity.y - (gravity * delta)
	velocity = target_velocity
	move_and_slide()

func _process(_delta: float):
	pass

func initialize(drawing, start_position, start_rotation):
	if drawing is ImageTexture:
		$DoodeSprite.texture = drawing
	position = start_position #+ Vector3(0, 0, 10)
	rotation =  start_rotation
	collision_size = Vector3($DoodeSprite.texture.get_size().x / 10, $DoodeSprite.texture.get_size().y / 10, 10)
