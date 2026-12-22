extends SceneTree
var net=preload("res://network.gd").new()
var host="host" in OS.get_cmdline_user_args()
var enemies:Array[Node3D]=[]
var hero=Node3D.new()
var t=0.0
var state=0
func spawn(p:Vector3):
	var z=Node3D.new()
	root.add_child(z)
	z.position=p
	z.set_meta("hp",2)
	enemies.append(z)
func _initialize():
	net.name="Net"
	root.add_child(net)
	root.add_child(hero)
	net.setup(self)
	call_deferred("connect_test")
func connect_test():
	spawn(Vector3(2 if host else 10,0,0))
	print(net.host() if host else net.join("127.0.0.1"))
func _process(dt):
	t+=dt
	net.sync(Vector3(8 if host else 1,0,0),0.,true)
	if host and state==0 and enemies[0].get_meta("hp")==1:
		print("PASS guest hit, target ",net.nearest_target(enemies[0].position,Vector3(8,0,0)))
		state=1
	if host and state==1 and t>1.5:
		net.strike(enemies[0],1)
		state=2
	if not host and net.is_guest():
		if state==0 and t>.7 and enemies[0].position.x==2:
			net.strike(enemies[0],1)
			state=1
		if state==1 and enemies.size()==1 and enemies[0].get_meta("hp")==1:
			print("PASS synced HP")
			state=2
		if state==2 and enemies.is_empty():
			net.leave()
			assert(enemies[0].visible and enemies[0].position.x==10)
			print("PASS synced kill and restored local")
			quit()
	if host and state==2 and t>2.4: quit()
	if t>4: quit(1)
	return false
