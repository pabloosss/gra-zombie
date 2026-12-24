extends SceneTree
const PATH="user://community19.json"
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
	g.stash=19
	var balance=g.economy.data.caps
	var budget=g.economy.data.budget
	c.service("wood",6)
	c.service("scout0",6)
	assert(g.economy.data.budget==budget-12)
	c.data.timer=0
	g.work(.05)
	assert(c.data.plan.kind=="well")
	for i in 500:
		g.work(.05)
		if c.data.plan.get("phase",0)==1: break
	assert(c.data.plan.phase==1)
	g.watch.alert=true
	var old=c.data.plan.work
	c.tick(8)
	assert(c.data.plan.work==old)
	g.watch.alert=false
	g.save_game()
	g.free()
	g=load_game()
	c=g.community
	assert(c.data.plan.phase==1)
	g.safe=900
	for i in 600:
		g.work(.05)
		if c.has_building("well"): break
	assert(c.has_building("well") and c.bond("wood","scout0")==1)
	assert(c.account("wood").spent+c.account("scout0").spent==10)
	assert(g.stash==19 and g.economy.data.caps==balance)
	g.hero.position=g.builder.home.units.back().position+Vector3.BACK
	var bottles=g.inv.count("water")
	g.builder.home.use(g.builder.home.units.back())
	assert(g.inv.count("water")==bottles+1)
	g.recruit.switch_job("scout0","wood")
	assert(c.account("wood").earned>=6 and c.bond("wood","scout0")==1)
	c.data.auto=false
	c.data.timer=0
	c.service("wood",6)
	for i in 450: g.work(.05)
	assert(c.bond("wood","scout0")==2 and g.builder.home.units.size()==1)
	g.hero.position=g.base.position
	g.command(KEY_Y)
	g.command(KEY_S)
	g.update_view()
	await process_frame
	await process_frame
	assert(g.modal==KEY_S and g.council.visible and g.council.hits.size()>=2)
	g.command(KEY_1)
	assert(c.data.auto)
	g.command(KEY_ESCAPE)
	g.command(KEY_ESCAPE)
	c.service("wood",22)
	var wallet=c.account("wood")
	var before=wallet.cash
	c.personal("wood")
	assert(wallet.cash==before-12 and g.survivors.state("wood").boots)
	var mood=wallet.mood
	g.survivors.die("scout0")
	assert(wallet.mood==mood-20)
	assert(g.economy.data.caps==balance)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS autonomous construction, shared costs, alert, saved project, usable well, social ties")
	quit()
