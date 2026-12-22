extends SceneTree
var g
const PATH="user://pack-controls.json"
func _initialize(): call_deferred("go")
func drag(start,finish):
	await process_frame
	await process_frame
	var e=InputEventMouseButton.new()
	e.position=start
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	root.push_input(e,true)
	var m=InputEventMouseMotion.new()
	m.position=finish
	m.relative=finish-start
	m.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(m,true)
	await process_frame
	e.position=finish
	e.pressed=false
	root.push_input(e,true)
	await process_frame

func go():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.inv.bag.pack=1
	g.command(KEY_I)
	await drag(Vector2(366,240),Vector2(145,260))
	assert(g.inv.equipped.has("pack"))
	await drag(Vector2(370,178),Vector2(1020,554))
	assert(g.inv.shortcuts[2]=="water" and g.inv.shortcuts[0]=="bandage")
	g.command(KEY_ESCAPE)
	g.thirst=21
	g.command(KEY_3)
	assert(g.thirst==81 and g.inv.count("water")==1)
	g.save_game()
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(g.inv.shortcuts[2]=="water")
	g.command(KEY_B)
	for id in g.builder.LIST:
		g.pack_ui.plans.show_part(id)
		await process_frame
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS drag to equip, assigned shortcuts, saves and 3D catalogue")
	quit()
