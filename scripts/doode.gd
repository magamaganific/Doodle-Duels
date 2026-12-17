extends CharacterBody3D

@onready var coll_shape : CollisionShape3D = $DoodeCollision
@onready var det_area : Area3D = $EnemyDetector
@onready var nav_agent : NavigationAgent3D = $NavigationAgent3D

const gravity = 500
const bounce_impulse = 100
var speed = 1000

var collision_size : Vector3
var id : int
var attack = 50
var hp = 100

var target : Node3D = null

func initialize(drawing, start_position, start_rotation, new_id):
	if drawing is ImageTexture:
		$DoodeSprite.texture = drawing
	position = start_position #+ Vector3(0, 0, 10)
	rotation =  start_rotation
	collision_size = Vector3($DoodeSprite.texture.get_size().x / 10, $DoodeSprite.texture.get_size().y / 10 \
					, $DoodeSprite.texture.get_size().y / $DoodeSprite.texture.get_size().x * 10)
	id = new_id

func _ready():
	name += str(id)
	$ID.text = name
	var box : BoxShape3D = coll_shape.shape as BoxShape3D
	var area : CylinderShape3D = $EnemyDetector/DetectionArea.shape as CylinderShape3D
	box.size = collision_size
	area.height = box.size.y / 2
	area.radius = box.size.x + 10
	#speed -= box.size.y * box.size.x # ---  para cambiar la velocidad conforme al tamaño
	#print("box.size.y * box.size.x =", box.size.y * box.size.x )
	coll_shape.disabled = true
	set_physics_process(false)
	await $AnimationPlayer.animation_finished
	$AnimationTree.animation_finished.connect(_death_free)
	det_area.body_entered.connect(_body_detected)
	set_physics_process(true)
	coll_shape.disabled = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = velocity.y - (gravity * delta)
	if is_on_floor() and target != null:
		pass
		#var next_pos = nav_agent.get_next_path_position()
		#var curr_pos = global_transform.origin
		#var next_vel = (next_pos - curr_pos).normalized()
		#
		#velocity = velocity.move_toward(target.global_transform.origin, speed * delta)
		#nav_agent.set_target_position(target.global_transform.origin)
		#print(name, ": chasing ", target.name)
		#$AnimationTree.set("parameters/walk/transition_request", "walk")
		#velocity.x = -speed * delta
	for index in range(get_slide_collision_count()):
		var collision = get_slide_collision(index)
		if collision.get_collider() == null:
			continue
		if collision.get_collider().is_in_group("doode"):
			var doode = collision.get_collider()
			if Vector3.UP.dot(collision.get_normal()) > 0.1:
				doode.hit(attack)
				velocity.y = bounce_impulse
				print(name, ": attack!")
			break
	velocity = velocity
	move_and_slide()


func hit(dmg):
	hp -= dmg
	var tween = create_tween()
	var color = $DoodeSprite.modulate
	tween.tween_property($DoodeSprite, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.1)
	tween.tween_property($DoodeSprite, "modulate", color, 0.1)
	print(name, ": ", hp, " hp")
	if hp < 1:
		set_physics_process(false)
		$AnimationTree.set("parameters/BlendDeath/blend_amount", 1.0)

func _death_free(animation):
	if animation == &"die":
		coll_shape.disabled = true
		queue_free()
		print(name, ": I died!")

func _body_detected(body: Node3D):
	if body == self:
		return
	if body.is_in_group("doode") and target == null:
		target = body
	print(name, ": I detected ", body.name)
