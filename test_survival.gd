extends SceneTree
const PATH="user://survival-check.json"
var g
func _initialize(): call_deferred("go")
func click(x,y):
	await process_frame
	await process_frame
	for state in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=Vector2(x,y)
		e.pressed=state
		root.push_input(e,true)
	await process_frame

func go():
	DirAccess.remove_absolute(PATH)
	var scene=load("res://world.tscn")
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	g.command(KEY_ESCAPE)
	var frozen=g.clock
	await click(834,265)
	assert(g.clock==frozen and g.pause_menu.sensitivity==110)
	await click(561,203)
	assert(not g.modal)
	g.command(KEY_M)
	await click(613,380)
	assert(g.atlas.marker!=null and not g.atlas.route.is_empty())
	g.command(KEY_ESCAPE)
	g.yaw=PI/2
	g.hero.rotation.y=g.yaw
	g.buffer=.1
	g.fight(.02)
	g.fight(.16)
	assert(g.forest.changes["0"].hp==3 and g.safe>0)
	g.yaw=0
	g.hero.rotation.y=0
	g.safe=0
	var z=g.enemies[0]
	z.position=Vector3(0,0,-.85)
	g.fight(.36)
	assert(g.encounters.danger>.4 and g.bite==0)
	g.encounters.shove()
	assert(g.stamina==75 and g.bite==0 and z.position.z< -3 and z.get_meta("hp")==2)
	g.encounters.shove()
	assert(g.stamina==75)
	g.fight(1)
	z.position=Vector3(0,0,-1)
	g.fight(.4)
	g.hero.position.z=2
	g.fight(.36)
	assert(g.bite==0 and g.encounters.danger==0)
	g.hero.position=Vector3.ZERO
	g.build(Vector3(0,0,3))
	var wall=g.Structures.build(g,"wall",Vector3(0,0,-.5))
	g.walls.append(wall)
	z.position=Vector3(0,0,-1)
	for i in 16: g.fight(.1)
	assert(wall.get_meta("strength")==7 and g.bite==0)
	assert(g.interact.hint().contains("Palisada"))
	g.interact.cycle(1)
	assert(g.interact.hint().contains("Obóz"))
	g.save_game()
	g.free()
	g=scene.instantiate()
	g.save_path=PATH
	root.add_child(g)
	assert(g.walls[0].get_meta("strength")==7 and g.pause_menu.sensitivity==110 and g.atlas.marker!=null)
	assert(g.safe==0)
	g.wood=1
	g.command(KEY_E)
	assert(g.walls[0].get_meta("strength")==8 and g.wood==0)
	z=g.enemies[0]
	z.position=Vector3(0,0,-1)
	for i in 102: g.fight(.1)
	assert(g.walls.is_empty())
	g.fight(.8)
	assert(g.bite>0)
	g.set_physics_process(false)
	await create_timer(.48).timeout
	g.free()
	DirAccess.remove_absolute(PATH)
	print("PASS map click, pause, harvesting under protection, shove, evasion, palisade damage/repair, interaction and saves")
	quit()
