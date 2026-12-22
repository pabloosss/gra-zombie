extends RefCounted
const S=preload("res://structures.gd")
const Art=preload("res://art.gd")
const LIST={"camp":["Obóz",6,2.7],"wall":["Palisada",3,1.1],"field":["Pole",3,1.5],"pen":["Kurnik",4,1.5],"smokehouse":["Wędzarnia",6,1.2]}
var g
var kind=""
var ghost
var tint=StandardMaterial3D.new()
var turn=0
var reason=""

func available():
	return g.wood+(g.stash if g.near_base() else 0)

func stop():
	if is_instance_valid(ghost):
		ghost.hide()
		ghost.queue_free()
	ghost=null
	kind=""

func begin(id):
	stop()
	kind=id
	turn=0
	if id=="camp":
		ghost=Node3D.new()
		g.add_child(ghost)
		Art.camp(ghost)
		ghost.get_child(0).position.z=-1.6
		ghost.get_child(1).position.z=-1.6
		ghost.get_child(-1).visible=false
	else: ghost=S.build(g,id,Vector3.ZERO)
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for m in ghost.find_children("*","MeshInstance3D",true,false): m.material_override=tint
	update()

func update():
	if kind=="": return
	ghost.position=(g.hero.position+Vector3.FORWARD.rotated(Vector3.UP,g.yaw)*(3.5 if kind=="camp" else 5.5)).snapped(Vector3(.5,1,.5))
	ghost.rotation.y=turn*PI/2
	reason=check()
	tint.albedo_color=Color("69e2af98") if reason=="" else Color("ef665f99")

func check():
	if kind=="camp" and g.base: return "Obóz już stoi"
	if kind!="camp" and not g.base: return "Najpierw postaw obóz"
	if g.buildings.has(kind): return "Ten budynek już stoi"
	if available()<LIST[kind][1]: return "Brakuje drewna • zbieraj E lub podejdź do schowka"
	var p=ghost.position
	var r=LIST[kind][2]
	if abs(p.x)+r>25 or abs(p.z)+r>25: return "Poza lądem"
	if g.base and p.distance_to(g.base.position)>15: return "Za daleko od obozu"
	if g.base and p.distance_to(g.base.position)<2.65+r: return "Za blisko namiotu"
	for h in g.district.HOUSES:
		if abs(h.x-p.x)<3+r and abs(h.z-p.z)<2.6+r: return "Budynek na drodze"
	for car in g.cars:
		if abs(car.x-p.x)<1.9+r and abs(car.z-p.z)<1+r: return "Wrak na drodze"
	for tree in g.trees:
		if not tree.visible: continue
		if abs(tree.position.x-p.x)<r+.15 and abs(tree.position.z-p.z)<r+.15: return "Przeszkadza drzewo"
	if p.distance_to(g.village.market)<r+1.6: return "Stoisko kupca"
	for plot in g.village.plots.values():
		if plot.position.distance_to(p)<r+2: return "Działka przemysłowa"
	for id in g.buildings:
		if g.buildings[id].position.distance_to(p)<r+LIST[id][2]: return "Zajęty teren"
	for wall in g.walls:
		if wall.position.distance_to(p)<r+1.05: return "Zajęty teren"
	return ""

func place():
	update()
	if kind=="" or reason!="": return
	var cost=LIST[kind][1]
	var carried=mini(cost,g.wood)
	g.wood-=carried
	g.stash-=cost-carried
	var p=ghost.position
	if kind=="camp":
		g.build(p)
		g.base.rotation.y=ghost.rotation.y
		g.worker.position=g.base.to_global(Vector3.RIGHT*2)
	else:
		var obj=S.build(g,kind,p)
		obj.rotation.y=ghost.rotation.y
		if kind=="wall": g.walls.append(obj)
		else:
			g.buildings[kind]=obj
			g.economy.data[kind]=true
	g.notify("Zbudowano • "+LIST[kind][0])
	stop()
	g.save_game()

func snapshot():
	var saved={}
	for id in g.buildings:
		var b=g.buildings[id]
		saved[id]=[b.position.x,b.position.z,b.rotation.y]
	return saved

func restore(saved):
	for id in saved:
		if id not in ["field","pen","smokehouse"]: continue
		var row=saved[id]
		var obj=S.build(g,id,Vector3(row[0],0,row[1]))
		obj.rotation.y=row[2]
		g.buildings[id]=obj
