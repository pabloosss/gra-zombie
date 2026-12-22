extends SceneTree
var host="host" in OS.get_cmdline_user_args()
var g
var elapsed=0.0
var step=0
func _initialize(): call_deferred("start")
func start():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://market-"+str(host)+".json"
	DirAccess.remove_absolute(g.save_path)
	root.add_child(g)
	if host:
		g.build(Vector3(0,0,-3.5))
		g.stash=5
		print(g.net.host())
		print(g.net.action(KEY_1))
		print(g.net.action(KEY_2))
	else: print(g.net.join("127.0.0.1"))
	g.command(KEY_U)

func _process(dt):
	if not g: return false
	elapsed+=dt
	if not host and g.net.opened and step==0:
		assert(g.net.landmark.visible)
		g.command(KEY_1)
		assert(g.net.joined)
		step=1
	if not host and step==1 and g.net.offers.has(1) and elapsed>1.0:
		g.command(KEY_3)
		step=2
	if host and step==0 and g.stash==4:
		assert(g.economy.data.caps==12)
		step=1
		print("PASS host credited and sold once")
	if not host and step==2 and g.wood==1:
		assert(g.economy.data.caps==8)
		print("PASS guest membership, market, receipt")
		step=3
	if (host and step==1 and elapsed>6) or (not host and step==3):
		g.net.leave()
		assert(g.net.offers.is_empty() and not g.net.joined)
		var path=g.save_path
		g.free()
		DirAccess.remove_absolute(path)
		quit()
	elif elapsed>12:
		print("TIMEOUT ",step,g.toast,g.net.status())
		quit(1)
	return false
