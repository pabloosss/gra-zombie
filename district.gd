extends RefCounted

const Art=preload("res://art.gd")
const HOUSES=[Vector3(-11,0,-15),Vector3(5,0,-14),Vector3(17,0,-18)]
const NAMES=["Ambulatorium","Sklep","Posterunek"]
const COLORS=["e4e6d9","d89d4c","5c93ac"]
const SUPPLIES=[{"saw":1,"kit":1,"cloth":2,"bandage":1},{"food":3,"water":2},{"scrap":2}]
var grid=AStarGrid2D.new()
var blockers=[]
var fixed_count=0
var boxes=[]
var routes={}
var ready_at=[0,0,0]
var world

func obstacle(center:Vector3,w:float,d:float):
	blockers.append(Rect2(center.x-w*.5,center.z-d*.5,w,d))

func setup(g):
	world=g
	for i in HOUSES.size():
		var p=HOUSES[i]
		var color=["eee2c3","d09146","547599"][i]
		for side in [-1,1]:
			var edge=p+Vector3(side*3,0,0)
			var front=p+Vector3(side*1.9,0,2)
			obstacle(edge,.18,4)
			obstacle(front,2.2,.18)
			Art.block(g,edge+Vector3.UP*1.5,Vector3(.18,3,4),color)
			Art.block(g,front+Vector3.UP*1.5,Vector3(2.2,3,.18),color)
		obstacle(p+Vector3(0,0,-2),6,.18)
		Art.block(g,p+Vector3(0,1.5,-2),Vector3(6,3,.18),color)
		Art.block(g,p+Vector3(0,2.66,2),Vector3(1.7,.68,.18),color)
		Art.block(g,p+Vector3(0,2.65,2.13),Vector3(2.65,.5,.1),"203234")
		Art.block(g,p+Vector3.UP*3.12,Vector3(6.45,.21,4.42),"303d46")
		Art.block(g,p+Vector3(0,3.126,2.22),Vector3(6.45,.148,.06),["cc4938","fff1ca","a9ccdb"][i])
		for side in [-1,1]:
			var center=p+Vector3(1.913*side,1.47,2.112)
			Art.block(g,center,Vector3(1.61,1.34,.08),"f5ead2")
			Art.block(g,center+Vector3.BACK*.06,Vector3(1.46,1.19,.06),"295063")
			Art.block(g,center+Vector3.BACK*.1,Vector3(.07,1.24,.037),"fcf2d8")
			Art.block(g,center+Vector3(.34,.22,.11),Vector3(.53,.052,.025),"7397a3")
			Art.block(g,center+Vector3(0,-.73,.09),Vector3(1.78,.11,.34),"46535a")
		var sign=Label3D.new()
		g.add_child(sign)
		sign.text=NAMES[i].to_upper()
		sign.pixel_size=.007
		sign.font_size=35
		sign.modulate=Color(COLORS[i])
		sign.position=p+Vector3(0,2.65,2.2)
		Art.block(g,p+Vector3.UP*.025,Vector3(6,.05,4),"645549")
		Art.block(g,p+Vector3.UP*3,Vector3(6,.12,4),"453e33")
		var chest=Art.joint(g,p+Vector3(0,0,-1.18),"Supply")
		Art.block(chest,Vector3.UP*.41,Vector3(1.52,.8,.68),"483b31")
		boxes.append(Art.block(chest,Vector3.UP*.86,Vector3(1.6,.12,.72),COLORS[i]))
		for x in [-.55,.55]:
			Art.block(chest,Vector3(x,.41,.35),Vector3(.085,.8,.04),COLORS[i])
		var light=OmniLight3D.new()
		g.add_child(light)
		light.position=p+Vector3.UP*2.35
		light.omni_range=4
		light.light_color=Color("ffcf89")
		light.light_energy=1.6
	for car in g.cars: obstacle(car,3.6,1.6)
	grid.region=Rect2i(-50,-50,101,101)
	grid.cell_size=Vector2(.5,.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	fixed_count=blockers.size()
	rebuild()

func rebuild():
	routes.clear()
	if not grid.is_dirty(): grid.fill_solid_region(grid.region,false)
	grid.update()
	for rect in blockers:
		var r=rect.grow(.29)
		for x in range(ceili(r.position.x*2),floori(r.end.x*2)+1):
			for y in range(ceili(r.position.y*2),floori(r.end.y*2)+1):
				grid.set_point_solid(Vector2i(x,y))

func blocked(p:Vector3):
	for rect in blockers:
		if rect.grow(.26).has_point(Vector2(p.x,p.z)): return true
	return false

func clear_path(a:Vector3,b:Vector3,pad=0.0):
	for rect in blockers:
		var r=rect.grow(pad)
		var bounds=AABB(Vector3(r.position.x,-1,r.position.y),Vector3(r.size.x,5,r.size.y))
		if bounds.intersects_segment(a,b)!=null: return false
	return true

func cell(p:Vector3):
	var c=Vector2i(roundi(p.x*2),roundi(p.z*2)).clamp(Vector2i(-49,-49),Vector2i(49,49))
	if not grid.is_point_solid(c): return c
	for offset in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
		if not grid.is_point_solid(c+offset): return c+offset
	return c

func steer(actor:Node3D,target:Vector3):
	if clear_path(actor.position,target,.21): return target
	var key=actor.get_instance_id()
	var goal=cell(target)
	var now=Time.get_ticks_msec()
	if not routes.has(key) or routes[key].until<now or routes[key].goal!=goal:
		if routes.size()>48: routes.clear()
		routes[key]={"until":now+800,"goal":goal,"nodes":grid.get_point_path(cell(actor.position),goal)}
	var pts=routes[key].nodes
	for j in range(pts.size()-1,0,-1):
		var next=Vector3(pts[j].x,0,pts[j].y)
		if clear_path(actor.position,next,.15): return next
	return actor.position

func site(p:Vector3):
	for i in HOUSES.size():
		var d=p-HOUSES[i]
		if abs(d.x)<2.78 and abs(d.z)<1.9: return i
	return -1

func loot(i):
	if ready_at[i]>world.clock: return "Pusta skrzynia"
	if not world.inv.receive(SUPPLIES[i]): return "Za ciężko. Zwolnij miejsce w plecaku."
	ready_at[i]=world.clock+180
	if i==2:
		world.sidearm=true
		world.reserve+=12
	return ["Ambulatorium • piła, apteczka, bandaż, 2 tkaniny","Sklep • 3 racje i 2 wody","Posterunek • pistolet, 12 nabojów, 2 złomu. R przeładuj, Z zmień broń."][i]
