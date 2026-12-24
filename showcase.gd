extends RefCounted

# A separate scene instance with no save writer or restored campaign state.
static func populate(g):
	g.build(Vector3(0,0,4))
	# Keep the approach clear and the workshops on either side of the road.
	g.settlement.data.sites={"mine":[6,0],"forge":[6,4],"depot":[1,0],"cans":[10,0]}
	for i in g.trees.size():
		var p=g.trees[i].position
		if p.x>=-10 and p.x<=12 and p.z>=-3 and p.z<=13:
			g.trees[i].hide()
			g.forest.pose(i,Basis.from_scale(Vector3.ONE*.0001))
	for id in ["field","pen","smokehouse"]:
		var p={"field":Vector3(-4,0,4),"pen":Vector3(-8,0,4),"smokehouse":Vector3(-5,0,0)}[id]
		g.buildings[id]=g.Structures.build(g,id,p)
		g.economy.data[id]=true
	# Worn ground under the work lanes, clear of the main road.
	for lane in [[0,6.8,20,1.8],[1,1.8,1.45,11],[8,2,6,1.4],[-5,2,4,1.25]]:
		g.Art.block(g,Vector3(lane[0],.014 if lane[2]<3 else .006,lane[1]),Vector3(lane[2],.009,lane[3]),"887454")
	for n in 30:
		var stone=g.Art.block(g,Vector3(sin(n*1.8)*9,.022,6.8+.65*cos(n*4)),Vector3(.13+.09*absf(sin(n)),.045,.12),"a18e6b")
		stone.rotation.y=n
	var home=g.builder.home
	var center=Vector3(-6,0,9)
	home.add("floor",center,0)
	for i in 4:
		var rot=i*PI/2
		home.add(["door","panel","window","window"][i],center+Vector3.FORWARD.rotated(Vector3.UP,rot)*1.5,rot)
	home.add("roof",center,0)
	home.add("bed",center+Vector3(-.75,0,.1),0)
	home.add("chest",center+Vector3(.68,0,.81),PI)
	home.add("lamp",Vector3(-4,0,7.8),0)
	home.add("well",Vector3(3.5,0,8.5),0)
	home.rebuild()
	g.stash=40
	g.economy.data.caps=160
	g.economy.data.crops=8
	g.economy.data.rows=[4,3,0,4,2]
	g.economy.data.growth=[0,24,0,0,0]
	g.economy.data.farmer=true
	g.economy.data.meat=5
	g.economy.data.food=9
	g.economy.data.auto=true
	g.economy.data.time=8
	g.job=true
	g.settlement.data.metal=10
	g.settlement.data.ore=8
	for key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_8,KEY_C,KEY_C]:
		g.settlement.act(key)

	g.hero.position=g.base.position+Vector3(0,0,3.7)
	g.yaw=0
	g.hero.rotation.y=0
	g.pitch=-.22
	g.view=1
	g.inv.bag.saw=1
	g.inv.bag.kit=2
	g.inv.bag.vest=1
	g.inv.bag.blade=1
	g.inv.bag.boots=1
	g.sidearm=true
	g.magazine=8
	g.reserve=12
	g.inv.bag.scrap=3
	g.family.act(KEY_1)
	g.family.act(KEY_2)
	g.safe=180
	g.work(.02)
	g.notify("Osada pokazowa   •   Tab   Widok z góry   /   F4   Powrót")
	var c=g.community
	for id in ["field","pen"]: c.pay(id,14)
	for i in 2: c.befriend("field","pen")
	g.life.meeting("field","pen")
	var family=g.life.family("field")
	family.home=[center.x,center.z]
	family.happy=3
	g.life.household(family)
