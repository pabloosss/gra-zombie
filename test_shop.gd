extends SceneTree
var g
const PATH="user://shop-test.json"
func _initialize(): call_deferred("go")
func click(x,y,button=MOUSE_BUTTON_LEFT):
	var e=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.button_index=button
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	await process_frame
	await process_frame

func go():
	DirAccess.remove_absolute(PATH)
	g=load("res://world.tscn").instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.hero.position=g.district.HOUSES[1]
	g.command(KEY_K)
	await process_frame
	await process_frame
	print("hits ",g.pack_ui.hits.size())
	await click(800,230)
	print("balance ",g.economy.data.caps," ",g.pack_ui.note)
	assert(g.inv.count("water")==3 and g.economy.data.caps==6)
	await click(360,192,MOUSE_BUTTON_RIGHT)
	print(g.pack_ui.note)
	assert(g.inv.count("water")==2 and g.economy.data.caps==8)
	g.command(KEY_I)
	g.hero.position=Vector3.ZERO
	g.wood=8
	g.command(KEY_B)
	await process_frame
	await process_frame
	await click(800,236)
	assert(g.builder.kind=="camp")
	for i in 16:
		g.yaw=i*TAU/16
		g.builder.update()
		if g.builder.reason=="": break
	print("camp ",g.builder.reason)
	await click(640,360)
	assert(g.base and g.wood==2)
	g.stash=30
	g.hero.position=g.base.position
	for id in ["field","pen","smokehouse","wall"]:
		g.builder.begin(id)
		for i in 24:
			g.yaw=i*TAU/24
			g.builder.update()
			if g.builder.reason=="": break
		print(id," ",g.builder.reason," ",g.base.position)
		g.builder.place()
		assert(g.builder.kind=="")
	var placement=g.builder.snapshot()
	g.free()
	await create_timer(.1).timeout
	g=load("res://world.tscn").instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(g.builder.snapshot()==placement and g.walls.size()==1)
	g.hero.position=Vector3.ZERO
	g.hero.rotation.y=0
	var z=g.enemies[0]
	z.position=Vector3(0,0,-2)
	g.buffer=.1
	g.fight(.02)
	assert(g.pending and g.impact.timer==0)
	g.fight(.15)
	assert(not g.pending and g.impact.timer>0 and z.get_meta("hp")==1)
	z.position=Vector3(0,0,-2)
	g.melee()
	assert(g.impact.kill and not g.enemies.has(z))
	await create_timer(.55).timeout
	g.free()
	await create_timer(.1).timeout
	DirAccess.remove_absolute(PATH)
	print("PASS shop and placement")
	quit()
