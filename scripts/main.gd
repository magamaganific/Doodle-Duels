extends Node

var doodes = []
var enemies = []
const DOODE_SCENE = preload("res://doode.tscn")
const PAINT_SCENE = preload("res://painting_space_3d.tscn")
@onready var nav_space : NavigationRegion3D = $"3DEnvironment/NavigationRegion3D"

#-------------------------------------------------
func spawn_doode(drawing:ImageTexture, atk, hp) -> Node3D:
	var doode : Node3D = DOODE_SCENE.instantiate()
	var location = get_node("SpawnPath/SpawnLocation")
	location.progress_ratio = randf()
	var pos : Vector3 = location.position
	doode.position = pos
	doode.id = doodes.size()
	doode.atk = atk
	doode.hp = hp
	doode.movement_speed -= hp / 100
	doode.initialize(drawing)
	doode.get_random_target_position.connect(_get_random_target_position)
	add_child(doode)
	return doode

func _get_random_target_position(doode : Node3D):
	if doode.is_in_group("doode"):
		doode.target_position = NavigationServer3D.region_get_random_point(nav_space, 1, false)

#-------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("SpawnEnemy"):
		enemies.append(spawn_doode(null, 50, 100))
	if event.is_action_pressed("EraseEnemies"):
		print("Erased")
		for enemy in enemies:
			if enemy != null:
				enemy.queue_free()
		for doode in doodes:
			if doode != null:
				doode.queue_free()

func _on_doode_spawn_space_size_is_set(space_size: Variant, offset: Variant) -> void:
	#print("hi from main (size_is_set)")
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_DISABLED
	#$DoodeSpawnSpace.find_child("SpawnSpaceControl").clear_area()
	var painting = PAINT_SCENE.instantiate()
	painting.initialize($DoodeSpawnSpace.position, $DoodeSpawnSpace.rotation, space_size, offset)
	add_child(painting)
	painting.cancel_drawing.connect(_drawing_canceled)
	painting.drawing_is_done.connect(_on_drawing_is_done)

func _on_drawing_is_done(drawing : ImageTexture, atk, hp):
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_ALWAYS
	doodes.append(spawn_doode(drawing, atk, hp))
	#var spawn = 
	#doode.position =

func _drawing_canceled():
	print("drawing canceled")
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_ALWAYS
	$DoodeSpawnSpace.find_child("SpawnSpaceControl").clear_area()

func _on_play_area_body_exited(body: Node3D) -> void:
	if body.is_in_group("doode") and body.hp > 0:
		body.bounce_back_to_play_area()
		#print(body.name, " left the play area")


########### probando a hacer multijugador #################

#const PORT = 7777
#const MAX_PLAYERS = 2
#
#func host_game() -> void:
	#var peer = ENetMultiplayerPeer.new()
	#var error = peer.create_server(PORT, MAX_PLAYERS)
	#if error != OK:
		#push_error("No se pudo conectar al servidor: " + str(error))
		#return
	#multiplayer.multiplayer_peer = peer
	#print("servidor escuchando en el puerto ", PORT)
#
#func join_game(address: String)  -> void:
	#var peer = ENetMultiplayerPeer.new()
	#var error = peer.create_client(address, PORT)
	#if error != OK:
		#push_error("No se pudo conectar: " + str(error))
		#return
	#multiplayer.multiplayer_peer = peer
	#print("conectado a ", address)
#
#func _on_peer_connected(_id: int):
	#print("Jugador conectado")
#
#func _on_peer_disconnected(_id: int):
	#print("Jugador desconectado")
#
#func _ready():
	#multiplayer.peer_connected.connect(_on_peer_connected)
	#multiplayer.peer_disconnected.connect(_on_peer_disconnected)

########### probando a hacer multijugador #################
