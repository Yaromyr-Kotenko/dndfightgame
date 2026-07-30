extends WebSocketServer

@onready var websocket: WebSocketServer = $servernode

var waiting_players: Array[WebSocketPeer] = []
var rooms: Dictionary = {}
var next_room_id: int = 1


func _ready() -> void:
	websocket.client_connected.connect(_on_client_connected)
	websocket.client_disconnected.connect(_on_client_disconnected)
	websocket.text_received.connect(_on_text_received)
	websocket.server_listen.connect(_on_server_listen)

	print("Запуск игрового сервера...")


func _on_server_listen() -> void:
	print("=== СЕРВЕР ЗАПУЩЕН ===")


func _on_client_connected(
	peer: WebSocketPeer,
	id: int,
	protocol: String
) -> void:
	print("Игрок подключился. ID: ", id)
	print("Protocol: ", protocol)

	waiting_players.append(peer)

	if waiting_players.size() >= 2:
		_create_room()


func _on_client_disconnected(
	peer: WebSocketPeer,
	id: int,
	was_clean_close: bool
) -> void:
	print("Игрок отключился. ID: ", id)

	waiting_players.erase(peer)


func _on_text_received(
	peer: WebSocketPeer,
	id: int,
	message: String
) -> void:
	print("Сообщение от ", id, ": ", message)

	var data = JSON.parse_string(message)

	if data == null:
		print("Ошибка JSON")
		return

	print("JSON: ", data)


func _create_room() -> void:
	var player_1: WebSocketPeer = waiting_players.pop_front()
	var player_2: WebSocketPeer = waiting_players.pop_front()

	var room_id: int = next_room_id
	next_room_id += 1

	rooms[room_id] = {
		"player_1": player_1,
		"player_2": player_2
	}

	print("=== СОЗДАНА КОМНАТА №", room_id, " ===")

	_send_json(player_1, {
		"type": "match_started",
		"room_id": room_id,
		"player_number": 1
	})

	_send_json(player_2, {
		"type": "match_started",
		"room_id": room_id,
		"player_number": 2
	})


func _send_json(
	peer: WebSocketPeer,
	data: Dictionary
) -> void:
	peer.send_text(JSON.stringify(data))
