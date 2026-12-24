extends SceneTree
func _initialize(): call_deferred("go")
func go():
	set_meta("village_demo",true)
	var g=load("res://world.tscn").instantiate()
	root.add_child(g)
	var d=g.settlement.data
	var e=g.economy.data
	var v=g.village
	g.economy.tick(60,true)
	g.settlement.tick(60,true)
	assert(d.ore==8 and d.delivered==0 and e.meat==5)
	for i in 900:
		g.economy.tick(.05,true)
		g.settlement.tick(.05,true)
		g.work(.05)
	for id in v.LANES: assert(v.people[id].delivered>=2,id)
	assert(d.delivered>=1)
	g.hero.position=v.people.mine.body.position
	g.command(KEY_E)
	assert(g.modal==KEY_T and g.talk.who=="mine")
	g.command(KEY_2)
	var purse=e.caps
	g.inv.bag.bandage=2
	g.command(KEY_2)
	g.command(KEY_2)
	assert(e.caps==purse+8 and g.inv.count("bandage")==0)
	g.command(KEY_1)
	assert(not d.miner)
	g.command(KEY_E)
	g.command(KEY_4)
	assert(v.follower=="mine")
	var start=g.hero.position
	g.hero.position+=Vector3.BACK*4
	for i in 60: g.work(.05)
	assert(v.people.mine.body.position.distance_to(start)>2)
	g.talk.open("mine")
	g.command(KEY_4)
	assert(v.follower=="")
	var ore=d.ore
	for i in 300: g.work(.05)
	assert(d.ore<=ore)
	g.hero.position=g.roadside.nodes[0].position
	var count=g.inv.count("pack")
	g.command(KEY_E)
	assert(g.inv.count("pack")==count+1 and not g.roadside.nodes[0].visible)
	g.command(KEY_E)
	assert(g.inv.count("pack")==count+1)
	g.clock+=181
	g.roadside.sync()
	assert(g.roadside.nodes[0].visible)
	# Isolate Ola and block access, then reopen the route.
	d.smith=false
	d.contract=false
	d.packer=false
	d.eta=0
	d.ore=0
	d.condition=30
	e.auto=false
	d.miner=true
	var balance=e.caps
	var point=v.plots.mine.to_global(Vector3(0,0,1.84))
	v.people.mine.body.position=g.base.position
	g.district.obstacle(point,2,2)
	g.district.rebuild()
	for i in 420: g.work(.05)
	assert(d.ore==0 and e.caps==balance and v.people.mine.state=="Brak drogi")
	g.district.blockers.pop_back()
	g.district.rebuild()
	for i in 440:
		g.work(.05)
		if d.ore>0: break
	assert(d.ore==2 and e.caps==balance-1)
	g.free()
	print("PASS physical deliveries, trade, E assignment, loot and renewal")
	quit()
