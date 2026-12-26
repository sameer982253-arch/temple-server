extends Node

var peer = WebSocketMultiplayerPeer.new()
var players = {} # Connected players ka data

func _ready():
	# Cloud server port (Render/Railway automatically PORT env variable deta hai)
	var port = int(OS.get_environment("PORT")) if OS.has_environment("PORT") else 8910
	var err = peer.create_server(port)
	if err == OK:
		multiplayer.multiplayer_peer = peer
		print("Temple Parkour Online Server Started on Port: ", port)
		multiplayer.peer_connected.connect(_on_peer_connected)
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	else:
		print("Server Error: ", err)

func _on_peer_connected(id):
	print("Player Joined: ", id)
	players[id] = {"pos": Vector3.ZERO, "rot": 0.0, "name": "Player"}

func _on_peer_disconnected(id):
	print("Player Left: ", id)
	players.erase(id)
	rpc("remove_player_node", id)

# World Chat ko sabhi players tak bhejne ke liye
@rpc("any_peer", "call_local", "reliable")
func broadcast_world_chat(sender_name: String, message: String):
	rpc("receive_world_chat", sender_name, message)

# Player position sync karne ke liye
@rpc("any_peer", "unreliable")
func sync_player_transform(pos: Vector3, rot_y: float, anim_state: String):
	var sender_id = multiplayer.get_remote_sender_id()
	rpc("update_remote_player", sender_id, pos, rot_y, anim_state)

@rpc("authority", "call_remote", "reliable")
func receive_world_chat(_sender: String, _msg: String): pass

@rpc("authority", "call_remote", "unreliable")
func update_remote_player(_id: int, _pos: Vector3, _rot: float, _anim: String): pass

@rpc("authority", "call_remote", "reliable")
func remove_player_node(_id: int): pass
