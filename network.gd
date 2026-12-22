extends Node

# Host owns zombies. Inventory, injury and settlement simulation stay local.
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
	return "LAN • %s • Gracze %d/8 • Wspólne zombie" % [role, multiplayer.get_peers().size() + 1]

func sync(pos: Vector3, angle: float, alive: bool) -> void:
	if not _peer or _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var now := Time.get_ticks_msec()
	if now >= _next_packet:
		_next_packet = now + PERIOD_MS
		if not multiplayer.get_peers().is_empty():
			_presence.rpc(pos, angle, alive)
			if multiplayer.is_server() and _world:
				_publish_horde()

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
	_last_strike.erase(id)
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
	_restore_horde()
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

var _world
var _last_strike := {}
var _remote := {}
var _locals: Array[Node3D] = []
var _following := false

func setup(world) -> void:
	_world = world

func hosting()->bool:
	return _peer!=null and _peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()

func is_guest() -> bool:
	return _following

func nearest_target(pos: Vector3, local_pos: Vector3) -> Vector3:
	var best := local_pos
	var distance := pos.distance_squared_to(best)
	for id in _avatars:
		if not _avatars[id].visible:
			continue
		var point: Vector4 = _targets[id]
		var candidate := Vector3(point.x, point.y, point.z)
		var d := pos.distance_squared_to(candidate)
		if d < distance:
			distance = d
			best = candidate
	return best

func strike(z: Node3D, damage: int) -> void:
	if _following:
		if _peer and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			_hit.rpc_id(1, int(z.get_meta("host_id", -1)), damage)
	elif _world:
		_apply_hit(z, damage, _world.hero.position)

func _apply_hit(z: Node3D, damage: int, origin: Vector3) -> void:
	z.set_meta("hp", int(z.get_meta("hp")) - damage)
	var next=z.position+origin.direction_to(z.position)*.9
	if not _world.has_method("clear_path") or _world.clear_path(z.position,next): z.position=next
	if z.get_meta("hp") <= 0:
		_world.enemies.erase(z)
		z.queue_free()

@rpc("any_peer", "call_remote", "reliable")
func _hit(zid: int, damage: int) -> void:
	if not _world or not _peer or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _avatars.has(id) or not _avatars[id].visible or damage not in [1, 2]:
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_strike.get(id, -1000)) < 400:
		return
	var point: Vector4 = _targets[id]
	var origin := Vector3(point.x, point.y, point.z)
	for z in _world.enemies:
		if z.get_instance_id() == zid and z.position.distance_to(origin) <= (32.0 if damage == 2 else 3.2):
			if _world.has_method("clear_path") and not _world.clear_path(origin, z.position):
				return
			_last_strike[id] = now
			_apply_hit(z, damage, origin)
			return

func _publish_horde() -> void:
	var rows := []
	for z in _world.enemies:
		rows.append([z.get_instance_id(), z.position, z.rotation.y, z.get_meta("hp")])
	_horde.rpc(rows)

@rpc("authority", "call_remote", "unreliable_ordered", 1)
func _horde(rows: Array) -> void:
	if not _world or not _peer or multiplayer.is_server() or rows.size() > 64:
		return
	if not _following:
		_following = true
		_locals.assign(_world.enemies)
		for z in _locals:
			z.hide()
		_world.enemies.clear()
	var keep := {}
	for row in rows:
		var id: int = row[0]
		keep[id] = true
		if not _remote.has(id):
			_world.spawn(row[1])
			_remote[id] = _world.enemies.back()
			_remote[id].set_meta("host_id", id)
		var enemy: Node3D = _remote[id]
		enemy.position = row[1]
		enemy.rotation.y = row[2]
		enemy.set_meta("hp", row[3])
	for id in _remote.keys():
		if not keep.has(id):
			_world.enemies.erase(_remote[id])
			_remote[id].queue_free()
			_remote.erase(id)

func _restore_horde() -> void:
	if not _following:
		return
	_following = false
	if is_instance_valid(_world):
		for z in _remote.values():
			if is_instance_valid(z):
				z.queue_free()
		_world.enemies.assign(_locals)
		for z in _locals:
			if is_instance_valid(z):
				z.show()
	_remote.clear()
	_locals.clear()
