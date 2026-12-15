extends CharacterBody3D

@onready var doode_collision : CollisionShape3D = $DoodeCollision
@onready var doode_detection : CollisionShape3D = $EnemyDetector/DetectionArea
@onready var nav_agent : NavigationAgent3D = $NavigationAgent3D
var target = null
var collision_size : Vector3

@export var attack = 50
@export var hp = 100

@export var gravity = 500
@export var bounce_impulse = 100
var speed = 4000
var target_velocity = Vector3.ZERO

func hit(dmg):
	hp -= dmg
	var tween = create_tween()
	tween.tween_property($DoodeSprite, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.1)
	tween.tween_property($DoodeSprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.1)
	if hp < 1:
		set_physics_process(false)
		$AnimationTree.set("parameters/BlendDeath/blend_amount", 1.0)

func _death_free(animation):
	if animation == &"die":
		doode_collision.disabled = true
		queue_free()

func _ready():
	doode_collision.disabled = true
	set_physics_process(false)
	var box : BoxShape3D = doode_collision.shape as BoxShape3D
	var area : CylinderShape3D = doode_detection.shape as CylinderShape3D
	box.size = collision_size
	area.height = box.size.y / 2
	area.radius = box.size.x / 2 + 10
	speed -= box.size.y * box.size.x 
	print("box.size.y * box.size.x =", box.size.y * box.size.x )
	await $AnimationPlayer.animation_finished
	$AnimationTree.animation_finished.connect(_death_free)
	set_physics_process(true)
	doode_collision.disabled = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		target_velocity.y = target_velocity.y - (gravity * delta)
	if is_on_floor():
		var currloc = global_transform.origin
		var nextloc = nav_agent.get_next_path_position()
		var nextvel = (nextloc - currloc).normalized() * speed
		#$AnimationTree.set("parameters/walk/transition_request", "walk")
		#target_velocity.x = -speed * delta
	for index in range(get_slide_collision_count()):
		var collision = get_slide_collision(index)
		if collision.get_collider() == null:
			continue
		if collision.get_collider().is_in_group("doode"):
			var doode = collision.get_collider()
			if Vector3.UP.dot(collision.get_normal()) > 0.1:
				doode.hit(attack)
				target_velocity.y = bounce_impulse
				break
	velocity = target_velocity
	move_and_slide()

func _process(_delta: float):
	pass

func initialize(drawing, start_position, start_rotation):
	if drawing is ImageTexture:
		$DoodeSprite.texture = drawing
	position = start_position #+ Vector3(0, 0, 10)
	rotation =  start_rotation
	collision_size = Vector3($DoodeSprite.texture.get_size().x / 10, $DoodeSprite.texture.get_size().y / 10, 20)
