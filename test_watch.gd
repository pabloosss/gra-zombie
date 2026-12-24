extends SceneTree
func _initialize(): call_deferred("go")
func go():
	set_meta("village_demo",true)
	var g=load("res://world.tscn").instantiate()
	root.add_child(g)
	assert(g.frontier.sites.size()==7)
	for i in 3:
		g.hero.position=g.frontier.sites[str(i)]+Vector3.BACK*1.8
		g.inv.bag.clear()
		g.command(KEY_E)
		assert(not g.frontier.chests[i].visible)
	g.hero.position=Vector3(0,0,20)
	for z in g.enemies: z.free()
	g.enemies.clear()
	g.command(KEY_F6)
	assert(g.enemies.size()==3)
	var defended=false
	for i in 600:
		g.work(.05)
		g.advance_horde(.05)
		defended=defended or g.watch.guards.size()>0
	print(g.watch.kills," kills ",g.enemies.size()," left")
	assert(defended and g.watch.kills==3 and not g.watch.alert)
	assert(g.village.people.mine.delivered>0)
	g.spawn(g.base.position+Vector3.RIGHT*.7)
	g.enemies.back().set_meta("raider",true)
	var food=g.economy.data.food
	for i in 120: g.watch.tick(.05)
	assert(g.economy.data.food==food)
	g.spawn(g.base.position+Vector3.RIGHT*.7)
	g.enemies.back().set_meta("raider",true)
	g.enemies.back().set_meta("raid_time",4.99)
	g.watch.tick(.05)
	assert(g.economy.data.food==food-1)
	g.free()
	print("PASS seven outposts, automatic defense, return to work")
	quit()
