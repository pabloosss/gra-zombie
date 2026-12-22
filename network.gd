extends Node

# Peers exchange presence only. Inventory, combat and simulation stay local.
const Art = preload("res://art.gd")
const PORT = 27841
const MAX_GUESTS = 7
const PERIOD_MS = 66

var _room := Node3D.new()
var _peer: ENetMultiplayerPeer
var _avatars := {}
var _targets := {}
var _next_packet := 0
var _message := "Offline"

func _ready() -> void:
	add_child(_room)
	multiplayer.peer_disconnected.connect(_remove_avatar)
	multiplayer.server_disconnected.connect(_lost_server)
	multiplayer.connection_failed.connect(_failed)

func host() -> String:
	if _peer:
		return status()
	var peer := ENetMultiplayerPeer.new()
	var result := peer.create_server(PORT, MAX_GUESTS)
	if result != OK:
		_message = "Błąd serwera LAN: " + error_string(result)
	else:
		_peer = peer
		multiplayer.multiplayer_peer = peer
	return status()

func join(address: String) -> String:
	if _peer:
		return status()
	address = address.strip_edges()
	if not address.is_valid_ip_address() and address != "localhost":
		return "Wpisz adres IP gospodarza."
	var peer := ENetMultiplayerPeer.new()
	var result := peer.create_client(address, PORT)
	if result != OK:
		_message = "Błąd połączenia LAN: " + error_string(result)
	else:
		_peer = peer
		multiplayer.multiplayer_peer = peer
	return status()

func status() -> String:
	if not _peer:
		return _message
	if _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return "Łączenie z gospodarzem…"
	var role := "Host" if multiplayer.is_server() else "Gość"
	return "LAN • %s • Gracze %d/8 • Tylko pozycje" % [role, multiplayer.get_peers().size() + 1]

func sync(pos: Vector3, angle: float, alive: bool) -> void:
	if not _peer or _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var now := Time.get_ticks_msec()
	if now >= _next_packet:
		_next_packet = now + PERIOD_MS
		if not multiplayer.get_peers().is_empty():
			_presence.rpc(pos, angle, alive)

@rpc("any_peer", "call_remote", "unreliable_ordered")
func _presence(pos: Vector3, angle: float, alive: bool) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not _peer or id not in multiplayer.get_peers():
		return
	if not pos.is_finite() or not is_finite(angle) or pos.length_squared() > 1000000:
		return
	if not _avatars.has(id):
		var body := Art.person(_room, "587cc9")
		body.position = pos
		body.rotation.y = angle
		_avatars[id] = body
	var avatar: Node3D = _avatars[id]
	if not avatar.visible and alive:
		avatar.position = pos
	avatar.visible = alive
	_targets[id] = Vector4(pos.x, pos.y, pos.z, angle)

func _process(delta: float) -> void:
	var weight := 1.0 - exp(-24.0 * delta)
	for id in _targets:
		var avatar: Node3D = _avatars[id]
		var target: Vector4 = _targets[id]
		avatar.position = avatar.position.lerp(Vector3(target.x, target.y, target.z), weight)
		avatar.rotation.y = lerp_angle(avatar.rotation.y, target.w, weight)

func _remove_avatar(id: int) -> void:
	if _avatars.has(id):
		_avatars[id].queue_free()
		_avatars.erase(id)
		_targets.erase(id)

func _lost_server() -> void:
	leave()
	_message = "Gospodarz zakończył sesję."

func _failed() -> void:
	leave()
	_message = "Brak połączenia. Sprawdź adres i port UDP %d." % PORT

func leave() -> void:
	if _peer:
		if multiplayer.multiplayer_peer == _peer:
			multiplayer.multiplayer_peer = null
		_peer.close()
		_peer = null
	for id in _avatars.keys():
		_remove_avatar(id)
	_message = "Offline"

func _exit_tree() -> void:
	leave()
