extends CharacterBody3D

@onready var coll_shape : CollisionShape3D = $DoodeCollision
@onready var det_area : Area3D = $EnemyDetector
#@onready 
#------------------------------

var target_doode : Node3D
var doodes_in_area = []

#------------------------------

const gravity = 500
const bounce_impulse = 100
var movement_speed = 20.0

var collision_size : Vector2
var id = 0
var atk = 50
var hp = 100

func initialize(drawing):
	if drawing is ImageTexture:
		$DoodeSprite.texture = drawing
	#position = start_position #+ Vector3(0, 0, 10)
	collision_size = Vector2($DoodeSprite.texture.get_size().x / 10, $DoodeSprite.texture.get_size().y / 10)

func _ready():
	name += str(id)
	$ID.text = name
	var capsule : CapsuleShape3D = coll_shape.shape as CapsuleShape3D
	var area : CylinderShape3D = $EnemyDetector/DetectionArea.shape as CylinderShape3D
	capsule.radius = collision_size.x/2
	capsule.height = collision_size.y
	area.height = collision_size.y / 3
	area.radius = collision_size.x + 10
	coll_shape.disabled = true
	set_physics_process(false)
	await $AnimationPlayer.animation_finished
	$AnimationTree.animation_finished.connect(_death_free)
	det_area.body_entered.connect(_body_detected)
	det_area.body_exited.connect(_body_left)
	set_physics_process(true)
	coll_shape.disabled = false

func _physics_process(delta: float) -> void:
	if global_position.y < 0:
		print(name,": --------------------------I FELL------------------------")
		queue_free()
	if not is_on_floor():
		velocity.y -= (gravity * delta)
	for index in range(get_slide_collision_count()):
		var collision = get_slide_collision(index)
		if collision.get_collider() == null:
			continue
		if collision.get_collider().is_in_group("doode"):
			var doode = collision.get_collider()
			#if Vector3.UP.dot(collision.get_normal()) > 0.1:
			if doode == target_doode or target_doode == null:
				doode.hit(atk)
				velocity.y = bounce_impulse
				#print(name, ": attack ", doode.name, "!")
			break
	if target_doode != null and  is_on_floor():
		velocity = (target_doode.global_position - global_position).normalized() * (movement_speed + bounce_impulse)
		velocity.y = bounce_impulse
	else:
		if is_on_floor():
			velocity.x *= 0
			velocity.z *= 0
	move_and_slide()

func bounce_back_to_play_area():
	velocity = (Vector3.ZERO - global_position).normalized() * (movement_speed + bounce_impulse) * 1.1
	velocity.y = bounce_impulse
	print(name, ": I'm falling!")

func hit(dmg):
	if hp < 1:
		return
	hp -= dmg
	#$Label3D.hit(dmg)
	var tween = create_tween()
	var color = $DoodeSprite.modulate
	tween.tween_property($DoodeSprite, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.1)
	tween.tween_property($DoodeSprite, "modulate", color, 0.1)
	#print(name, ": ", hp, " hp")
	if hp < 1:
		set_physics_process(false)
		$AnimationTree.set("parameters/BlendDeath/blend_amount", 1.0)

func _death_free(animation):
	if animation == &"die":
		coll_shape.disabled = true
		queue_free()
		#print(name, ": I died!")

func _body_detected(body: Node3D):
	if body == self:
		return
	if body.is_in_group("doode") and target_doode == null:
		_set_target_doode(body)
	#print(name, ": I detected ", body.name)

func _body_left(body: Node3D):
	if body != target_doode:
		var i = doodes_in_area.find(body)
		if i > 0:
			doodes_in_area[i] = null
	if !doodes_in_area.is_empty():
		_set_target_doode(doodes_in_area.pick_random())

func _set_target_doode(doode):
	if target_doode == null and doode != null:
		target_doode = doode
	doodes_in_area.append(doode)
