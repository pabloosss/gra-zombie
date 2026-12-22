extends SceneTree
const PATH="user://test-district.json"
func _initialize(): call_deferred("go")
func go():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	var g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	for i in 3:
		var p=g.district.HOUSES[i]
		assert(g.clear_path(p,p+Vector3.BACK*4))
		assert(not g.clear_path(p,p+Vector3.RIGHT*4))
		g.hero.position=p
		g.command(KEY_L)
		assert(g.district.ready_at[i]>0)
		g.command(KEY_L)
	assert(g.reserve==12 and g.sidearm)
	g.command(KEY_R)
	g.command(KEY_Z)
	assert(g.magazine==8 and g.reserve==4)
	g.hero.position=Vector3.ZERO
	g.update_view()
	g.enemies[0].position=Vector3(0,0,-6)
	g.shoot()
	assert(g.enemies.size()==2 and g.magazine==7)
	var z=g.enemies[0]
	z.position=g.district.HOUSES[0]+Vector3.RIGHT*5
	var target=g.district.HOUSES[0]
	for i in 300: g.walk(z,g.district.steer(z,target),.08)
	assert(z.position.distance_to(target)<.3)
	g.wood=6
	g.builder.begin("camp")
	g.builder.place()
	g.stash=60
	g.economy.data.caps=60
	g.command(KEY_O)
	for key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_8]: g.command(key)
	g.settlement.tick(120)
	assert(g.settlement.data.delivered==1)
	g.command(KEY_P)
	g.command(KEY_1)
	g.command(KEY_2)
	g.command(KEY_7)
	assert(g.family.data.child_age==0)
	g.command(KEY_7)
	g.family.data.age=42
	g.command(KEY_9)
	assert(g.family.data.generation==2)
	g.command(KEY_ESCAPE)
	z.position=Vector3.RIGHT*.7
	g.infected(z)
	assert(g.wound=="noga")
	g.command(KEY_N)
	g.pack_ui.decide("bandage")
	g.pack_ui.decide("bandage")
	g.treatment_tick(4)
	assert(g.leg_lost)
	g.wood=2
	g.inv.bag.scrap=3
	g.command(KEY_N)
	g.pack_ui.consult(KEY_2)
	g.pack_ui.consult(KEY_1)
	assert(g.prosthesis and not g.inv.bleeding)
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(g.leg_lost and g.prosthesis and g.magazine==7 and g.settlement.data.delivered==1)
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS buildings, combat, navigation, delivery, family, prosthesis, persistence")
	quit()
