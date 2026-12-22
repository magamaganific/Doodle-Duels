extends CharacterBody3D

@onready var coll_shape : CollisionShape3D = $DoodeCollision
@onready var det_area : Area3D = $EnemyDetector
#@onready 
#------------------------------

signal get_random_target_position(doode)

var target_doode : Node3D
var target_position : Vector3
var last_difference : Vector3
var doodes_in_area = []

#------------------------------

const gravity = 500
const bounce_impulse = 5
var movement_speed = 20.0

var collision_size : Vector2
var id = 0
var atk = 50
var hp = 100

func initialize(drawing):
	if drawing is ImageTexture:
		$DoodeSprite.texture = drawing
	#position = start_position #+ Vector3(0, 0, 10)
	$Data.atk = atk
	$Data.speed = movement_speed
	$Data.set_hp(hp)
	collision_size = Vector2($DoodeSprite.texture.get_size().x / 10, $DoodeSprite.texture.get_size().y / 10)

func _ready():
	name += str(id)
	$ID.text = name
	var capsule : CapsuleShape3D = coll_shape.shape as CapsuleShape3D
	var area : CylinderShape3D = $EnemyDetector/DetectionArea.shape as CylinderShape3D
	capsule.radius = collision_size.x/2
	capsule.height = collision_size.y
	area.height = collision_size.y / 3 + 5
	area.radius = collision_size.x / 2 + 10
	coll_shape.disabled = true
	set_physics_process(false)
	await $AnimationPlayer.animation_finished
	$AnimationTree.animation_finished.connect(_death_free)
	det_area.body_entered.connect(_body_detected)
	det_area.body_exited.connect(_body_left)
	set_physics_process(true)
	coll_shape.disabled = false
	$Timer.wait_time = randf_range(1, 5)

func _physics_process(delta: float) -> void:
	if global_position.y < -10:
		print(name,": --------------------------I FELL------------------------")
		queue_free()
	if not is_on_floor():
		velocity.y -= (gravity * delta)
	for index in range(get_slide_collision_count()):
		var collision = get_slide_collision(index)
		if collision.get_collider() == null:
			continue
		if collision.get_collider().is_in_group("doode"):
			var doode : Node3D = collision.get_collider()
			if Vector3.UP.dot(collision.get_normal()) > 0.1:
				velocity = Vector3(randf_range(-50,50),0,randf_range(-50,50))
			else:
				velocity = (doode.global_position - global_position).normalized() * (randf_range(1, 100)) * -1
			if doode == target_doode or target_doode == null:
				doode.hit(atk)
				velocity.y = randf_range(1, 100)
				#print(name, ": attack ", doode.name, "!")
			break
	if target_doode != null and is_on_floor():
		velocity = (target_doode.global_position - global_position).normalized() * (bounce_impulse * movement_speed)
		velocity.y = bounce_impulse * movement_speed
	else:
		if is_on_floor():
			velocity.x = 0
			velocity.z = 0
			if target_position:
				var difference = (target_position - global_position).normalized()
				if difference.is_equal_approx(Vector3.ZERO - last_difference):
					print("Found it")
					target_position = Vector3.ZERO
					if $AnimationTree.get("parameters/State/current_state") != "Idle":
						$AnimationTree.set("parameters/State/transition_request", "Idle")
				else:
					var y_vel = velocity.y
					velocity = difference * movement_speed
					velocity.y = y_vel
					last_difference = difference
					if $AnimationTree.get("parameters/State/current_state") != "walk":
						$AnimationTree.set("parameters/State/transition_request", "walk")
				#print("speed =", velocity)
				#print("(target_position - global_position).normalized() =", (target_position - global_position).normalized())
				#print("(target_position - global_position).is_zero_approx() =", (target_position - global_position).is_zero_approx())
				#print("(target_position - global_position).is_zero_approx() =", target_position," ", global_position)
				#print("(target_position - global_position).normalized().is_equal_approx(-1) =", (target_position - global_position).normalized().is_equal_approx(Vector3(-1,-1,-1)))
				#print(velocity.x)
				#print("(target_position - global_position).normalized() =")
				#print("= (", target_position, " - ", global_position, ").normalized() =")
				#print("= ", (target_position - global_position).normalized())
				#print("last_difference: ", last_difference)
				#print("Vector3.ZERO - last_difference: ", Vector3.ZERO - last_difference)
				#if $AnimationTree.get("parameters/State/current_state") != "walk":
					#$AnimationTree.set("parameters/State/transition_request", "walk")
	move_and_slide()

func bounce_back_to_play_area():
	velocity = (Vector3.ZERO - global_position).normalized() * (bounce_impulse * movement_speed)
	velocity.y = bounce_impulse * movement_speed
	print(name, ": I'm falling!")

func hit(dmg):
	if hp < 1:
		return
	hp -= dmg
	$Data.set_hp(hp)
	var tween = create_tween()
	tween.tween_property($DoodeSprite, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.1)
	tween.tween_property($DoodeSprite, "modulate", Color.WHITE, 0.1)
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
			doodes_in_area.erase(body)
	if !doodes_in_area.is_empty():
		_set_target_doode(doodes_in_area.pick_random())

func _set_target_doode(doode):
	if target_doode == null and doode != null:
		target_doode = doode
	doodes_in_area.append(doode)


func _on_timer_timeout() -> void:
	if global_position == target_position:
		print("change here")
	get_random_target_position.emit(self)
	print("Target y = ", target_position.y)
	target_position.y = global_position.y
	print("Target y after = ", target_position.y)
	#$Timer.stop()
	$Timer.wait_time = randf_range(5, 10)
