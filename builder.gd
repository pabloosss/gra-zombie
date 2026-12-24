extends RefCounted
const S=preload("res://structures.gd")
const Art=preload("res://art.gd")
const H=preload("res://housing.gd")
var home=H.new()
var reach=5.5
var target=null
var confirm=null
const LIST={"cabin":["Dom z łóżkiem",18,1.5],"storehouse":["Magazyn",18,1.5],"shelter":["Wiata",12,1.5],"camp":["Obóz",6,2.7],"wall":["Palisada",3,1.1],"field":["Pole",3,1.5],"pen":["Kurnik",4,1.5],"smokehouse":["Wędzarnia",6,1.2],
	"floor":["Podłoga",3,1.5],"panel":["Ściana",2,1.5],"window":["Okno",2,1.5],"door":["Drzwi",3,1.5],"roof":["Dach",3,1.5],
	"chest":["Skrzynia",3,.75],"well":["Studnia",5,1],"lamp":["Latarnia",2,.36],"bed":["Łóżko",3,1.1],"remove":["Rozbiórka",0,0]}
const HELP={"cabin":"Dom 3 × 3 m z drzwiami i oknem","storehouse":"Zamykany budynek ze schowkiem rodu","shelter":"Otwarty przód, trzy ściany i dach","camp":"Namiot, schowek i Lena","wall":"8 uderzeń • naprawa E","field":"5 rzędów • ręcznie lub z Mają","pen":"Zboże na mięso","smokehouse":"Mięso i opał na racje","floor":"Podstawa domu 3 × 3 m","panel":"Pełna ściana na podłodze","window":"Ściana z oknem","door":"Drzwi przesuwne • E","roof":"Wymaga dwóch ścian","chest":"Dostęp do schowka","well":"Woda co 30 sekund","lamp":"Światło na noc • E","bed":"Odnawia kondycję","remove":"Moduły i palisady"}
var g
var kind=""
var ghost
var tint=StandardMaterial3D.new()
var turn=0
var reason=""

func available():
	return g.wood+(g.stash if g.near_storage() else 0)

func stop():
	if is_instance_valid(ghost):
		ghost.hide()
		ghost.queue_free()
	target=null
	confirm=null
	ghost=null
	kind=""

func begin(id):
	stop()
	kind=id
	turn=0
	reach=3.5 if id=="camp" else (4.5 if id in ["chest","bed","lamp","well","remove"] else 5.5)
	g.buffer=0
	g.pending=false
	g.held=true
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if id in H.KITS: ghost=H.kit_preview(g,id)
	elif id in H.PARTS: ghost=H.model(g,id,true)
	elif id=="remove":
		ghost=Art.joint(g,Vector3.ZERO,"Remove")
		Art.block(ghost,Vector3.UP*.13,Vector3(1,.08,1),"ef665f")
	elif id=="camp":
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
	var p=(g.hero.position+Vector3.FORWARD.rotated(Vector3.UP,g.yaw)*reach).snapped(Vector3(.5,1,.5))
	ghost.position=home.align(kind,p,turn*PI/2)
	if kind=="remove":
		target=null
		var distance=1.48
		for obj in home.units+g.walls:
			var d=obj.position.distance_to(p)
			var id=obj.get_meta("part","wall")
			if id=="roof": d-=.1
			elif id=="floor": d+=.15
			if d<distance:
				distance=d
				target=obj
		if target!=confirm: confirm=null
		if target: ghost.position=target.position+Vector3.UP*(2.76 if target.get_meta("part","wall")=="roof" else 0)
		tint.albedo_color=Color("f24833bc")
		reason=removal_reason()
		return
	ghost.rotation.y=turn*PI/2
	reason=check()
	tint.albedo_color=Color("69e2af98") if reason=="" else Color("ef665f99")

func check():
	if kind=="camp" and g.base: return "Obóz już stoi"
	if kind!="camp" and not g.base: return "Najpierw postaw obóz"
	if g.buildings.has(kind): return "Ten budynek już stoi"
	if available()<LIST[kind][1]: return "Brakuje drewna • zbieraj E lub podejdź do schowka"
	if kind in H.KITS:
		var p=ghost.position
		for body in [g.hero]+g.enemies:
			if p.distance_to(body.position)<2.5: return "Odsuń budynek od postaci"
		for n in g.village.people.values():
			if p.distance_to(n.body.position)<2.5: return "Ktoś stoi na placu budowy"
		if g.district.blocked(p+Vector3.FORWARD.rotated(Vector3.UP,ghost.rotation.y)*2): return "Zablokowane wejście"
		return space_problem("floor",p,ghost.rotation.y)
	return space_problem(kind,ghost.position,ghost.rotation.y)

func space_problem(kind,p,rotation):
	var r=LIST[kind][2]
	if p.distance_to(g.hero.position)<r+.35 and kind not in H.SIDES+["floor","roof"]: return "Odsuń budowlę od siebie"
	var problem=home.check(kind,p,rotation)
	if problem!="": return problem
	if kind in H.SIDES or kind=="roof": return ""
	if abs(p.x)+r>51 or abs(p.z)+r>51: return "Poza lądem"
	if g.base and p.distance_to(g.base.position)>15: return "Za daleko od obozu"
	if g.base and p.distance_to(g.base.position)<2.65+r: return "Za blisko namiotu"
	for site in g.frontier.sites.values():
		if abs(site.x-p.x)<2.5+r and abs(site.z-p.z)<2+r: return "Zajęte przez placówkę"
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
	if kind=="remove":
		remove_part()
		return
	if kind=="" or reason!="": return
	var cost=LIST[kind][1]
	var carried=mini(cost,g.wood)
	g.wood-=carried
	g.stash-=cost-carried
	var p=ghost.position
	if kind in H.KITS: home.assemble(kind,p,ghost.rotation.y)
	elif kind in H.PARTS:
		home.add(kind,p,ghost.rotation.y)
		home.rebuild()
	elif kind=="camp":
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
	if not Input.is_key_pressed(KEY_SHIFT) or kind not in H.PARTS+["wall"]: stop()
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

func removal_reason():
	if not target: return "Wskaż moduł lub palisadę"
	if g.life.private_part(target.position): return "Zamieszkany dom"
	var id=target.get_meta("part","wall")
	for b in home.units:
		if b==target: continue
		var d=target.position.distance_to(b.position)
		if id=="floor" and d<1.6: return "Najpierw usuń ściany, dach i wyposażenie"
		if id in H.SIDES and home.of(b)=="roof" and d<1.6: return "Najpierw usuń dach"
	return ""

func removal_text():
	if reason!="": return reason
	var spec=LIST[target.get_meta("part","wall")]
	return ("Potwierdź LPM • " if confirm else "")+spec[0]+"   /   +%d drewna do schowka"%floori(spec[1]*.5)

func remove_part():
	if reason!="" or not target: return
	if confirm!=target:
		confirm=target
		return
	var id=target.get_meta("part","wall")
	if id=="wall": g.walls.erase(target)
	else: home.units.erase(target)
	target.queue_free()
	g.stash+=floori(LIST[id][1]*.5)
	home.rebuild()
	g.notify("Rozebrano • "+LIST[id][0])
	stop()
	g.save_game()
