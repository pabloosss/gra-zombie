extends SceneTree
const PATH="user://test-inventory.json"

func _initialize():
	call_deferred("run")

func run():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	var g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.wood=6
	g.builder.begin("camp")
	g.builder.place()
	g.wood=10
	g.hero.position=g.cars[0]
	g.command(KEY_L)
	assert(g.refill[0]==0 and g.inv.count("scrap")==0)
	g.hero.position=Vector3.ZERO
	g.command(KEY_Q)
	assert(g.stash==10)
	for p in g.cars:
		g.hero.position=p
		g.command(KEY_L)
	assert(g.inv.count("scrap")==5 and g.inv.count("cloth")==5)
	g.hero.position=Vector3.ZERO
	g.command(KEY_I)
	var ui=g.pack_ui
	assert(ui.visible)
	for tab in 4:
		ui.page(tab)
		await process_frame
	ui.action("make","pack")
	ui.action("use","pack")
	assert(g.inv.capacity()==24000)
	ui.action("make","vest")
	ui.action("use","vest")
	assert(g.inv.equipped.has("vest"))
	ui.action("buy","cloth")
	assert(g.economy.data.caps==5)
	ui.action("make","bandage")
	ui.action("in","bandage")
	assert(g.inv.stored(g,"bandage")==1)
	ui.action("out","water")
	assert(g.inv.count("water")==3)
	ui.action("in","water")
	assert(g.inv.count("water")==2)
	g.command(KEY_I)
	g.wood=12
	g.inv.wear("pack")
	assert(g.inv.equipped.has("pack"))
	g.save_game()
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(g.inv.equipped.has("pack") and g.inv.count("wood")==12)
	g.enemies[0].position=g.hero.position
	g.safe=0
	g.fight(.1)
	g.fight(.65)
	assert(g.hp==97)
	g.inv.bag.saw=1
	g.command(KEY_N)
	g.pack_ui.decide("bandage")
	g.pack_ui.decide("bandage")
	g.treatment_tick(4)
	assert(g.inv.bleeding)
	g.command(KEY_3)
	assert(not g.inv.bleeding and g.hp==100)
	g.die()
	g.command(KEY_R)
	assert(g.inv.equipped.is_empty() and g.inv.count("wood")==0)
	assert(g.stash==10 and g.inv.stored(g,"water")==1)
	g.inv.transfer(g,"water",false)
	assert(g.inv.count("water")==3 and g.inv.stored(g,"water")==0)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS inventory, loot, crafting, gear, trade, bleeding, save and death")
	quit()
