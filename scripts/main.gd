extends Node

var doodes = []
var enemies = []
const DOODE_SCENE = preload("res://doode.tscn")
const PAINT_SCENE = preload("res://painting_space_3d.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("SpawnEnemy"):
		var enemy : Node3D = DOODE_SCENE.instantiate()
		var location = get_node("SpawnPath/SpawnLocation")
		location.progress_ratio = randf()
		var pos = location.position
		enemy.initialize(0, pos, Vector3.ZERO, doodes.size())
		add_child(enemy)
		enemies.append(enemy)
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

func _on_drawing_is_done(drawing : ImageTexture, rot):
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_ALWAYS
	var doode : Node3D = DOODE_SCENE.instantiate()
	var location = get_node("SpawnPath/SpawnLocation")
	location.progress_ratio = randf()
	var pos = location.position
	doode.initialize(drawing, pos, rot, doodes.size())
	add_child(doode)
	doodes.append(doode)
	#var spawn = 
	#doode.position =

func _drawing_canceled():
	print("drawing canceled")
	$DoodeSpawnSpace.process_mode = Node.PROCESS_MODE_ALWAYS
	$DoodeSpawnSpace.find_child("SpawnSpaceControl").clear_area()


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
