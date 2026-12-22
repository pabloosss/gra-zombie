extends SceneTree
const PATH="user://village-qa.json"
var g
func _initialize(): call_deferred("go")
func click(x,y):
	await process_frame
	await process_frame
	var e=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	await process_frame

func go():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.hero.position=g.village.market
	g.command(KEY_E)
	assert(g.pack_ui.tab==3 and g.can_trade())
	g.command(KEY_ESCAPE)
	g.hero.position=Vector3.ZERO
	g.wood=6
	g.builder.begin("camp")
	g.builder.place()
	g.command(KEY_G)
	await click(193,530)
	assert(g.job)
	var moved=false
	var cutting=false
	var carrying=false
	var start=g.worker.position
	for i in 200:
		g.work(.05)
		moved=moved or g.worker.position.distance_to(start)>.6
		cutting=cutting or g.village.people.wood.tool.visible
		carrying=carrying or g.village.people.wood.box.visible
	assert(moved and cutting and carrying and g.stash>0 and not g.forest.piles.is_empty())
	g.stash=70
	g.economy.data.caps=75
	g.command(KEY_O)
	await click(500,206)
	assert(g.settlement.data.mine)
	for key in [KEY_2,KEY_3,KEY_C,KEY_M,KEY_M,KEY_H]: g.command(key)
	g.economy.data.food=4
	g.command(KEY_R)
	assert(g.inv.chest["can"]==1 and g.settlement.data.metal==0)
	for key in [KEY_4,KEY_5,KEY_C]: g.command(key)
	g.settlement.tick(20)
	assert(g.inv.chest["can"]==2)
	g.economy.data.field=true
	g.economy.data.pen=true
	g.economy.data.smokehouse=true
	g.economy.data.auto=true
	g.economy.data.meat=2
	g.refresh_buildings()
	for i in 180: g.work(.05)
	assert(g.village.plots.size()==4 and g.village.people.size()==10)
	assert(g.buildings.smokehouse.get_node("Smoke").visible)
	assert(g.village.people.mine.tool.visible)
	g.command(KEY_P)
	await click(235,379)
	assert(g.family.data.child>=0)
	g.command(KEY_M)
	await process_frame
	await process_frame
	g.command(KEY_ESCAPE)
	g.set_physics_process(false)
	await create_timer(.48).timeout
	g.save_game()
	var sites=g.settlement.data.sites.duplicate(true)
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.work(.01)
	assert(g.village.people.size()==10 and g.village.plots.size()==4)
	for id in sites:
		var old=sites[id]
		assert(g.village.plots[id].position==Vector3(old[0],0,old[1]))
	assert(g.inv.chest["can"]==2 and g.job)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS workers, actual logging, GUI, production, jobs, industry, canning, family and restored sites")
	quit()
