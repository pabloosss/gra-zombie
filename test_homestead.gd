extends SceneTree
const PATH="user://homestead-test.json"
var g
func _initialize(): call_deferred("go")
func click(x,y):
	await process_frame
	await process_frame
	for state in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=Vector2(x,y)
		event.pressed=state
		root.push_input(event,true)
	await process_frame

func go():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.yaw=PI/2
	g.hero.rotation.y=g.yaw
	for i in 4: g.melee()
	g.forest.tick(1.3)
	g.command(KEY_E)
	assert(g.wood==8)
	g.yaw=0
	g.hero.rotation.y=0
	g.command(KEY_B)
	await click(820,205)
	g.command(KEY_ENTER)
	assert(g.base and g.wood==2)
	g.hero.position=g.base.position
	g.command(KEY_E)
	assert(g.modal==KEY_Y)
	await click(232,326)
	assert(g.modal==KEY_I and g.pack_ui.tab==2)
	g.command(KEY_ESCAPE)
	g.stash=44
	g.builder.begin("field")
	for i in 48:
		g.yaw=TAU*i/48
		g.builder.update()
		if g.builder.reason=="": break
	g.builder.place()
	assert(g.buildings.has("field") and not g.economy.data.farmer)
	var field=g.buildings.field
	g.hero.position=field.position
	g.hero.rotation.y=field.rotation.y
	for i in 3:
		g.command(KEY_E)
		g.farm.refresh(.45)
	assert(g.economy.data.rows[2]==3 and g.inv.count("water")==1)
	g.command(KEY_X)
	await click(146,487)
	assert(g.economy.data.rows[0]==1)
	g.command(KEY_ESCAPE)
	g.economy.tick(30)
	assert(g.economy.data.crops==0)
	g.save_game()
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(g.economy.data.rows[2]==3 and g.economy.data.growth[2]<=30)
	g.economy.tick(31)
	assert(g.economy.data.rows[2]==4)
	g.command(KEY_E)
	assert(g.economy.data.crops==3)
	g.hero.position=g.base.position
	g.command(KEY_Y)
	g.command(KEY_7)
	assert(g.economy.data.food==1 and g.economy.data.crops==1)
	g.hunger=20
	g.command(KEY_5)
	assert(g.hunger==85 and g.economy.data.food==0)
	g.command(KEY_ESCAPE)
	g.inv.chest.cloth=2
	g.inv.craft("bandage",g)
	assert(g.inv.chest.cloth==1 and g.inv.count("bandage")==3)
	g.inv.drop(g,"bandage",true)
	g.save_game()
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.command(KEY_E)
	assert(g.inv.count("bandage")==3 and g.inv.drops.is_empty())
	g.free()
	var legacy=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	legacy.version=8
	legacy.erase("modules")
	legacy.inventory.erase("slots")
	legacy.inventory.erase("drops")
	for id in ["rows","growth","next_row","farmer","rest_ready","fire_ready"]: legacy.economy.erase(id)
	legacy.time=Time.get_unix_time_from_system()-21
	var file=FileAccess.open(PATH,FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(g.economy.data.farmer and g.economy.data.crops>=3 and g.inv.shortcuts.size()==4)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS axe to camp, camp UI, farming by hand and click, saved growth, cooking, stash and ground loot")
	quit()
