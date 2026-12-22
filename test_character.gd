extends SceneTree
var g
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
	g=load("res://world.tscn").instantiate()
	g.save_path="user://character-qa.json"
	DirAccess.remove_absolute(g.save_path)
	root.add_child(g)
	g.command(KEY_I)
	await process_frame
	await process_frame
	var ui=g.pack_ui
	var model=ui.portrait.model
	assert(model.get_viewport()==ui.portrait)
	var angle=model.rotation.y
	await click(249,468)
	assert(model.rotation.y!=angle)
	await click(907,107)
	assert(ui.tab==6)
	g.inv.bag.pack=1
	ui.action("use","pack")
	await process_frame
	await process_frame
	assert(model.get_node("Bag").visible)
	g.command(KEY_I)
	g.enemies[0].position=g.hero.position
	g.infected(g.enemies[0])
	g.inv.bag.saw=1
	g.command(KEY_N)
	await process_frame
	await process_frame
	await click(800,540)
	assert(ui.confirm=="bandage" and g.procedure==0)
	await click(1080,524)
	assert(ui.confirm=="")
	await click(800,540)
	await click(820,520)
	assert(g.procedure>0)
	g.command(KEY_ESCAPE)
	assert(g.bite>0 and g.inv.count("bandage")==2)
	g.inv.bag.kit=1
	g.command(KEY_N)
	await process_frame
	await process_frame
	await click(795,495)
	await click(810,521)
	assert(g.procedure>0)
	g.treatment_tick(4)
	assert(not g.inv.bleeding and g.bite==0 and g.inv.count("kit")==0)
	g.command(KEY_N)
	await process_frame
	await process_frame
	assert(not model.get_node("Left").visible)
	g.command(KEY_ESCAPE)
	g.record_stats.distance=150
	g.save_game()
	g.free()
	g=load("res://world.tscn").instantiate()
	g.save_path="user://character-qa.json"
	root.add_child(g)
	assert(g.record_stats.distance==150)
	g.die()
	g.command(KEY_R)
	assert(g.record_stats.distance==0)
	g.free()
	DirAccess.remove_absolute("user://character-qa.json")
	print("PASS portrait, stats, equipment, cancel and confirm, saved distance and reset")
	quit()
