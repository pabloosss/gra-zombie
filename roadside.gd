extends RefCounted
const A=preload("res://art.gd")
const SPOTS=[
	["pack",1.3,-4.95],["water",-1.3,-5.7],["can",3.7,-6.8],
	["kit",-7.7,-6.9],["water",11,-5.1],["can",-14,-5.25],["kit",17,-7]
]
var ready={}
var nodes=[]
var g

func setup(world):
	g=world
	for row in SPOTS:
		var obj=A.joint(g,Vector3(row[1],.02,row[2]),"Supply")
		nodes.append(obj)
		obj.rotation.y=.36 if row[1]<0 else -.28
		match row[0]:
			"water":
				A.block(obj,Vector3.UP*.17,Vector3(.158,.33,.158),"55aed1")
				A.block(obj,Vector3.UP*.172,Vector3(.163,.123,.163),"e1f4ef")
				A.block(obj,Vector3.UP*.36,Vector3(.095,.064,.095),"244272")
			"kit":
				A.block(obj,Vector3.UP*.164,Vector3(.46,.312,.192),"d6382e")
				A.block(obj,Vector3.UP*.17,Vector3(.182,.049,.202),"fffbea")
				A.block(obj,Vector3.UP*.17,Vector3(.049,.182,.202),"fffbea")
				A.block(obj,Vector3.UP*.34,Vector3(.207,.064,.071),"30383c")
			"pack":
				A.block(obj,Vector3.UP*.28,Vector3(.523,.556,.267),"c86320")
				A.block(obj,Vector3(0,.204,.156),Vector3(.408,.222,.143),"ee8a29")
				A.block(obj,Vector3.UP*.53,Vector3(.546,.128,.31),"f19d38")
				for side in [-1,1]:
					A.block(obj,Vector3(.15*side,.36,.15),Vector3(.054,.39,.047),"473537")
			"can":
				A.block(obj,Vector3.UP*.124,Vector3(.208,.248,.208),"ced7cb")
				A.block(obj,Vector3.UP*.124,Vector3(.214,.191,.214),"b23831")
				A.block(obj,Vector3.UP*.156,Vector3(.217,.044,.217),"fff1c8")
	sync()

func sync():
	for i in nodes.size():
		nodes[i].visible=g.clock>=ready.get(str(i),0)

func nearby():
	var best=1.85
	var found=-1
	for i in nodes.size():
		var obj=nodes[i]
		var distance=obj.position.distance_to(g.hero.position)
		if obj.visible and distance<best and g.clear_path(g.hero.position,obj.position):
			found=i
			best=distance
	return found

func take(i):
	if i!=nearby(): return
	var id=SPOTS[i][0]
	if not g.inv.receive({id:1}):
		g.notify("Za ciężko • zwolnij miejsce w plecaku")
		return
	ready[str(i)]=g.clock+180
	sync()
	g.notify("+1 "+g.inv.ITEMS[id][0]+("   •   I  Załóż plecak" if id=="pack" else ""))
	g.save_game()
