extends SceneTree
func _initialize(): call_deferred("go")
func go():
	set_meta("village_demo",true)
	var g=load("res://world.tscn").instantiate()
	root.add_child(g)
	for id in g.talk.TASKS:
		g.hero.position=g.village.people[id].body.position
		g.talk.open(id)
		await process_frame
		await process_frame
		assert(g.council.visible and g.council.hits.size()==6)
		g.command(KEY_2)
		assert(g.talk.quests[id]==1)
		g.command(KEY_ESCAPE)
		await process_frame
	g.command(KEY_I)
	for k in g.inv.ITEMS: g.inv.bag[k]=1
	for page in [0,1,2,3]:
		g.pack_ui.page(page)
		await process_frame
		await process_frame
	g.free()
	print("PASS ten dialogues, quests, icon grids")
	quit()
