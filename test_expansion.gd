extends SceneTree
const PATH="user://expansion21.json"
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
	g.safe=900
	var d=g.district
	assert(d.HOUSES.size()==19)
	for i in range(3,19):
		var p=d.HOUSES[i]
		assert(not d.grid.get_id_path(d.cell(Vector3.ZERO),d.cell(p)).is_empty())
		g.hero.position=p
		g.inv.bag.clear()
		g.command(KEY_E)
		assert(d.ready_at[i]>g.clock and not g.inv.bag.is_empty(),str(i))
	g.hero.position=d.HOUSES[2]
	g.command(KEY_L)
	g.command(KEY_R)
	assert(g.magazine==8)
	for i in [3,4]:
		g.hero.position=g.frontier.sites[str(i)]+Vector3.BACK*1.7
		g.command(KEY_E)
		assert(not g.frontier.chests[i].visible)
		g.command(KEY_5)
		g.command(KEY_R)
		assert(g.magazine==g.arsenal.CAP[i-2])
	g.command(KEY_5)
	assert(g.magazine==8)
	g.command(KEY_5)
	assert(g.magazine==15)
	g.survivors.action("wood",KEY_4)
	assert(g.survivors.state("wood").model==1 and not g.sidearm)
	g.survivors.action("wood",KEY_4)
	g.command(KEY_R)
	assert(g.arsenal.index()==1 and g.magazine==15)
	g.hero.position=g.base.position
	g.atlas.set_pin(Vector3(35,0,3))
	for key in [KEY_Y,KEY_S,KEY_3,KEY_1,KEY_P,KEY_F]: g.command(key)
	var id=g.community.members()[0]
	var s=g.survivors.state(id)
	assert(s.order==2 and s.rule==1)
	g.update_view()
	await process_frame
	await process_frame
	assert(g.council.hits.size()>=9)
	g.atlas.set_pin(null)
	for i in 800:
		g.work(.05)
		if s.returning: break
	assert(s.returning)
	g.save_game()
	g.free()
	g=load_game()
	assert(g.survivors.state(id).order==2 and g.arsenal.index()==1 and g.magazine==15)
	assert(g.district.ready_at[18]>0 and not g.frontier.chests[4].visible)
	g.orders.issue(id,3)
	for i in 1300: g.work(.05)
	assert(not g.orders.assigned(id))
	for z in g.enemies: z.free()
	g.enemies.clear()
	g.hero.position=Vector3(10,0,34)
	g.cam.position=g.hero.position+Vector3.UP
	g.cam.rotation=Vector3.ZERO
	g.spawn(Vector3(10,0,30))
	g.spawn(Vector3(10,0,28))
	g.command(KEY_5)
	assert(g.arsenal.index()==2)
	g.shoot()
	assert(g.enemies.is_empty() and g.magazine==5)
	g.hero.position=g.base.position
	g.stash=60
	var b=g.builder
	for kind in b.home.KITS:
		g.pack_ui.plans.show_part(kind)
		b.begin(kind)
		b.turn=1
		for i in 48:
			g.yaw=i*TAU/48
			b.update()
			if b.reason=="": break
		assert(b.reason=="",b.reason)
		var count=b.home.units.size()
		b.place()
		assert(b.home.units.size()==count+b.home.layout(kind).size())
	assert(g.stash==12)
	g.save_game()
	g.free()
	g=load_game()
	assert(g.builder.home.units.size()==19)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS 16 interiors, caches, weapon capacities, orders UI, patrol beyond old map, reload, rest, penetration, prefabs")
	quit()
