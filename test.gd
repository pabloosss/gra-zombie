extends SceneTree

const PATH="user://test-camp.json"

func _initialize():
	call_deferred("run")

func run():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	var game=scene.instantiate()
	game.save_path=PATH
	root.add_child(game)
	assert(game.view==2 and game.grip.visible and not game.hero.visible)
	game.builder.begin("camp")
	game.builder.place()
	assert(game.base==null)
	game.wood=8
	game.builder.begin("camp")
	game.builder.place()
	game.command(KEY_F)
	game.command(KEY_Q)
	assert(game.stash==2)
	for i in 100: game.work(.1)
	assert(game.stash>2)
	game.command(KEY_T)
	game.stash+=20
	game.command(KEY_G)
	game.hero.position=game.base.position
	for key in [KEY_1,KEY_2,KEY_3]:
		game.command(key)
		for i in 24:
			game.yaw=i*TAU/24
			game.builder.update()
			if game.builder.reason=="": break
		game.command(KEY_ENTER)
		game.command(KEY_G)
	game.command(KEY_5)
	assert(game.buildings.size()==3)
	game.command(KEY_7)
	assert(game.economy.data.farmer)
	game.economy.tick(80)
	assert(game.economy.data.food==1)
	game.command(KEY_6)
	assert(game.economy.data.caps==18)
	game.command(KEY_P)
	game.command(KEY_1)
	game.family.tick(300)
	game.command(KEY_3)
	game.command(KEY_4)
	for key in [KEY_I,KEY_M,KEY_G,KEY_P]:
		game.command(key)
		game.update_view()
	game.command(KEY_ESCAPE)
	game.hero.position=Vector3(0,0,6)
	for expected in [1,2,1,2]:
		game.command(KEY_V)
		game.update_view()
		assert(game.view==expected)
		assert(game.cam.projection==Camera3D.PROJECTION_PERSPECTIVE)
		assert(game.grip.visible==(expected==2))
		assert(game.hero.visible==(expected==1))
	var amount=game.stash
	game.enemies[0].position=game.hero.position
	game.safe=0
	game.fight(.1)
	assert(game.bite==0)
	game.fight(.65)
	assert(game.bite>0)
	game.command(KEY_X)
	assert(game.bite>0)
	game.inv.bag.saw=1
	game.command(KEY_N)
	game.pack_ui.decide("bandage")
	game.pack_ui.decide("bandage")
	game.treatment_tick(4)
	assert(game.bite==0 and not game.hero.get_node("Left").visible)
	game.safe=0
	game.fight(.1)
	game.fight(.65)
	assert(game.dead and game.wood==0)
	game.free()
	game=scene.instantiate()
	game.save_path=PATH
	root.add_child(game)
	assert(game.base and game.job and game.dead and game.stash==amount)
	game.command(KEY_R)
	assert(not game.dead and game.hero.get_node("Left").visible)
	assert(game.family.data.generation==2 and game.family.data.points==3)
	assert(game.family.speed_bonus()>1.18)
	assert(game.economy.data.caps==18 and game.buildings.size()==3)
	game.command(KEY_P)
	game.update_view()
	game.command(KEY_ESCAPE)
	game.bite=.05
	game.safe=0
	game.fight(.1)
	assert(game.dead)
	game.free()
	DirAccess.remove_absolute(PATH)
	print("PASS camp, worker, stash, infection, death, reload, succession")
	quit()
