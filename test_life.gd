extends SceneTree
const PATH="user://life20.json"
func _initialize(): call_deferred("go")
func load_game():
	var g=load("res://world.tscn").instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.set_physics_process(false)
	return g


func go():
	DirAccess.remove_absolute(PATH)
	var g=load_game()
	g.build(Vector3(0,0,3))
	g.recruit.invite("scout0")
	var c=g.community
	g.safe=900
	for id in ["wood","scout0"]: c.pay(id,16)
	c.data.auto=false
	for round_index in 3:
		c.data.timer=0
		g.work(.05)
		if round_index==2: assert(c.data.plan.kind=="house")
		for i in 840:
			g.work(.05)
			if not c.data.plan: break
		c.data.auto=true if round_index>=1 else false
	var f=g.life.family("wood")
	assert(f.home and g.builder.home.units.size()==7)
	for i in 4: g.life.tick(30)
	assert(f.child and f.store and f.stock)
	var owner=g.life.adults(f)[0]
	var cash=c.account(owner).cash
	g.economy.data.caps=30
	g.hero.position=g.life.pos(f)+Vector3.BACK*2
	var menu=load("res://interactions.gd").new()
	menu.g=g
	g.life.offer(menu)
	assert(menu.actions.size()==1)
	menu.actions[0][2].call()
	assert(f.sales==1 and c.account(owner).cash-cash==30-g.economy.data.caps)
	var a=c.account("scout0")
	a.cash=0
	a.trust=22
	a.mood=10
	g.life.social("scout0")
	assert(a.risk==1 and a.reason.begins_with("Spór"))
	g.life.help("scout0")
	assert(a.risk==0 and a.mood>=25)
	a.mood=0
	a.cash=0
	for i in 4: g.life.social("scout0")
	assert(g.survivors.left("scout0"))
	g.save_game()
	g.free()
	g=load_game()
	assert(g.survivors.left("scout0") and not g.village.people.scout0.body.visible)
	assert(g.life.family("wood").sales==1 and g.life.models.size()==1)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS family, house, child, shop, conflict, support, departure, reload")
	quit()
