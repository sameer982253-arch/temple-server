extends SceneTree

var peer = WebSocketMultiplayerPeer.new()
var players = {}

func _init():
	var port = int(OS.get_environment("PORT")) if OS.has_environment("PORT") else 10000
	var err = peer.create_server(port)
	if err == OK:
		get_multiplayer().multiplayer_peer = peer
		print("Temple Parkour Online Server Live on Port: ", port)
		get_multiplayer().peer_connected.connect(_on_peer_connected)
		get_multiplayer().peer_disconnected.connect(_on_peer_disconnected)
	else:
		print("Server Error: ", err)

func _on_peer_connected(id):
	print("Player Joined: ", id)
	players[id] = {"pos": Vector3.ZERO, "rot": 0.0}

func _on_peer_disconnected(id):
	print("Player Left: ", id)
	players.erase(id)
	root.rpc("remove_player_node", id)

@rpc("any_peer", "call_local", "reliable")
func broadcast_world_chat(sender_name: String, message: String):
	root.rpc("receive_world_chat", sender_name, message)

@rpc("any_peer", "unreliable")
func sync_player_transform(pos: Vector3, rot_y: float, anim_state: String):
	var sender_id = get_multiplayer().get_remote_sender_id()
	root.rpc("update_remote_player", sender_id, pos, rot_y, anim_state)

