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
			market_tick(now)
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
		var moving=avatar.position.distance_to(Vector3(target.x,target.y,target.z))>.065
		var step=sin(Time.get_ticks_msec()*.011)*.58 if moving else 0.0
		avatar.get_node("LegL").rotation.x=step
		avatar.get_node("LegR").rotation.x=-step
		avatar.get_node("Left").rotation.x=.17-step
		avatar.get_node("Right").rotation.x=.17+step
		avatar.position = avatar.position.lerp(Vector3(target.x, target.y, target.z), weight)
		avatar.rotation.y = lerp_angle(avatar.rotation.y, target.w, weight)

func _remove_avatar(id: int) -> void:
	offers.erase(id)
	if pending_sale.get("id")==id: finish_sale(false)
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
	finish_sale(false)
	opened=false
	joined=false
	offer=0
	offers.clear()
	if is_instance_valid(landmark): landmark.queue_free()
	landmark=null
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
	var axis=origin.direction_to(z.position)
	if axis.is_zero_approx(): axis=-_world.hero.basis.z
	z.set_meta("stun",.95 if damage==0 else .24)
	z.set_meta("windup",0.0)
	for i in (10 if damage==0 else 3):
		var next=z.position+axis*(.24 if damage==0 else .3)
		if _world.has_method("clear_path") and (not _world.clear_path(z.position,next) or _world.district.blocked(next) or _world.encounters.between(z.position,next)): break
		z.position=next.clamp(Vector3(-24,0,-24),Vector3(24,0,24))
	if z.get_meta("hp") <= 0:
		_world.enemies.erase(z)
		if _world.has_method("clear_path"):
			var fall=z.create_tween().set_parallel()
			fall.tween_property(z,"rotation:x",1.48,.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			fall.tween_property(z,"position:y",.21,.34)
			fall.chain().tween_property(z,"scale",Vector3.ONE*.01,.36).set_delay(1.3)
			fall.chain().tween_callback(z.queue_free)
		else: z.queue_free()

@rpc("any_peer", "call_remote", "reliable")
func _hit(zid: int, damage: int) -> void:
	if not _world or not _peer or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _avatars.has(id) or not _avatars[id].visible or damage not in [0, 1, 2]:
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_strike.get(id, -1000)) < 400:
		return
	var point: Vector4 = _targets[id]
	var origin := Vector3(point.x, point.y, point.z)
	for z in _world.enemies:
		if z.get_instance_id() == zid and z.position.distance_to(origin) <= (32.0 if damage == 2 else (2.65 if damage==0 else 3.2)):
			if _world.has_method("clear_path") and not _world.clear_path(origin, z.position):
				return
			_last_strike[id] = now
			_apply_hit(z, damage, origin)
			return

func _publish_horde() -> void:
	var rows := []
	for z in _world.enemies:
		rows.append([z.get_instance_id(), z.position, z.rotation.y, z.get_meta("hp"),z.get_meta("stun",0.0)])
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
		enemy.set_meta("moving",enemy.position.distance_to(row[1])>.005)
		enemy.position = row[1]
		enemy.rotation.y = row[2]
		enemy.set_meta("hp", row[3])
		enemy.set_meta("stun",row[4])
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

# Trusted LAN only. Offers are opt-in per session and come from the seller's chest.
const SHOPS=[["Zamknięte","",0],["Drwal","wood",2],["Rolnik","food",7],["Medyk","kit",14],["Kowal","blade",9],["Przetwórnia","can",16]]
var opened=false
var joined=false
var offer=0
var offers={}
var landmark
var camp_pos=Vector3.ZERO
var next_market=0
var pending_sale={}
var serial=0

func connected():
	return _peer and _peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED

func market_tick(now):
	if not _world.has_method("can_trade") or now<next_market: return
	next_market=now+400
	if hosting():
		if not _world.base: opened=false
		if opened: camp_pos=_world.base.position
		_camp.rpc(opened,camp_pos,_world.base.rotation.y if opened else 0.0)
	var row=SHOPS[offer]
	var count=_world.inv.stored(_world,row[1]) if offer else 0
	_list.rpc(offer,count,hosting() or joined)

@rpc("authority","call_remote","unreliable_ordered",2)
func _camp(active:bool,p:Vector3,angle:float):
	if not connected() or hosting() or not p.is_finite() or not is_finite(angle): return
	opened=active
	camp_pos=p
	if not active:
		joined=false
		offer=0
	if active and not landmark:
		landmark=Art.joint(_room,p,"HostCamp")
		Art.camp(landmark)
		for i in 2: landmark.get_child(i).position.z=-1.6
		var title=Label3D.new()
		landmark.add_child(title)
		title.text="OBÓZ LAN    /    U"
		title.position.y=2.8
		title.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	if landmark:
		landmark.visible=active
		landmark.position=p
		landmark.rotation.y=angle

@rpc("any_peer","call_remote","unreliable_ordered",3)
func _list(kind:int,count:int,member:bool):
	var id=multiplayer.get_remote_sender_id()
	if not connected() or id not in multiplayer.get_peers(): return
	if member and kind>0 and kind<SHOPS.size() and count>0:
		offers[id]=[kind,count]
	else: offers.erase(id)

func near_market():
	return opened and (hosting() or joined) and _world.hero.position.distance_to(camp_pos)<5

func action(key):
	if not connected(): return "Najpierw połącz grę przez LAN • F7 lub J"
	if key==KEY_1:
		if hosting():
			if not _world.base: return "Najpierw rozbij obóz."
			opened=not opened
			camp_pos=_world.base.position
			if not opened: offer=0
			return "Obóz otwarty dla graczy LAN" if opened else "Obóz zamknięty"
		if not opened: return "Gospodarz nie otworzył obozu"
		joined=not joined
		if not joined: offer=0
		return "Dołączono do obozu" if joined else "Opuszczono obóz"
	if not near_market(): return "Dołącz do otwartego obozu i podejdź do namiotu LAN."
	if key==KEY_2:
		if not _world.base: return "Do sprzedaży potrzebujesz własnego schowka."
		offer=(offer+1)%SHOPS.size()
		return "Twój interes • "+SHOPS[offer][0]
	var ids=offers.keys()
	ids.sort()
	var k=key-KEY_3
	if k<0 or k>=ids.size(): return "Brak tej oferty"
	if not pending_sale.is_empty(): return "Poczekaj na rozliczenie"
	var id=ids[k]
	var kind=offers[id][0]
	var row=SHOPS[kind]
	if _world.economy.data.caps<row[2]: return "Brak kapsli"
	if _world.inv.mass(_world.inv.bag)+_world.inv.ITEMS[row[1]][1]>_world.inv.capacity(): return "Pełny plecak"
	serial+=1
	_world.economy.data.caps-=row[2]
	pending_sale={"id":id,"kind":kind,"serial":serial}
	_purchase.rpc_id(id,kind,serial)
	return "Oczekiwanie na sprzedawcę"

@rpc("any_peer","call_remote","reliable")
func _purchase(kind:int,number:int):
	var id=multiplayer.get_remote_sender_id()
	if not connected() or id not in multiplayer.get_peers(): return
	var ok=opened and (joined or hosting()) and kind==offer and offer>0 and _targets.has(id)
	if ok:
		var t=_targets[id]
		ok=Vector3(t.x,t.y,t.z).distance_to(camp_pos)<5.5 and _avatars[id].visible
	if ok:
		var row=SHOPS[kind]
		var item=row[1]
		ok=_world.inv.stored(_world,item)>0
		if ok:
			if item in ["food","wood"]: _world.economy.data[item]-=1
			else: _world.inv.chest[item]-=1
			_world.economy.data.caps+=row[2]
			_world.notify("Sprzedano • "+_world.inv.ITEMS[item][0])
			_world.save_game()
	_receipt.rpc_id(id,number,ok)

@rpc("any_peer","call_remote","reliable")
func _receipt(number:int,ok:bool):
	if pending_sale.get("id")!=multiplayer.get_remote_sender_id() or pending_sale.get("serial")!=number: return
	finish_sale(ok)

func finish_sale(ok):
	if pending_sale.is_empty(): return
	var row=SHOPS[pending_sale.kind]
	pending_sale.clear()
	if not is_instance_valid(_world) or not _world.is_inside_tree(): return
	if ok:
		var item=row[1]
		if not _world.dead and _world.inv.receive({item:1}):
			_world.notify("Kupiono • "+_world.inv.ITEMS[item][0])
		else:
			if item in ["food","wood"]: _world.economy.data[item]+=1
			else: _world.inv.chest[item]=_world.inv.stored(_world,item)+1
			_world.notify("Zakup trafił do schowka")
	else:
		_world.economy.data.caps+=row[2]
		_world.notify("Oferta wygasła • zwrot kapsli")
	_world.save_game()
