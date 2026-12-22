extends SceneTree
const PATH="user://test-start.json"
var g
var elapsed=0.0
var restored=false
var saves=0
var last=0.0

func _initialize():
	call_deferred("start")

func start():
	DirAccess.remove_absolute(PATH)
	g=load("res://world.tscn").instantiate()
	g.save_path=PATH
	root.add_child(g)

func _process(dt):
	if not g: return false
	elapsed+=dt
	if g.autosave<last: saves+=1
	last=g.autosave
	if g.dead and g.banner.visible and not restored:
		print("Death prompt at ",elapsed)
		g.command(KEY_R)
		restored=true
	if elapsed>100:
		assert(restored and not g.dead and g.clock>97 and saves>=6)
		g.free()
		var snapshot=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		assert(not snapshot.core[5])
		DirAccess.remove_absolute(PATH)
		print("PASS startup, saves, death prompt and respawn")
		quit()
	return false
