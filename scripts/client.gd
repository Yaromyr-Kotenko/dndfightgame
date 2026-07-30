extends WebSocketClient

@onready var websocket: WebSocketClient = $client


func _ready() -> void:
	websocket.connection_established.connect(_on_connected)
	websocket.connection_error.connect(_on_error)
	websocket.connection_closed.connect(_on_closed)
	websocket.text_received.connect(_on_message)

	websocket.connect_to_server()


func _on_connected(peer: WebSocketPeer, protocol: String) -> void:
	print("Подключение успешно!")

	websocket.send_text(JSON.stringify({
		"type": "hello",
		"name": "Player"
	}))


func _on_error(error: Error) -> void:
	print("Ошибка подключения: ", error)


func _on_closed(was_clean_close: bool) -> void:
	print("Соединение закрыто")


func _on_message(peer: WebSocketPeer, message: Variant) -> void:
	print("Сервер отправил: ", message)
