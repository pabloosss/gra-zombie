extends Control
var world
func point(v:Vector3):
	return Vector2(260+v.x*4.5,260+v.z*4.5)

func _draw():
	if not world: return
	draw_rect(Rect2(0,0,520,520),Color("24535d"))
	draw_rect(Rect2(26,26,468,468),Color("657851"))
	draw_rect(Rect2(26,26,468,198),Color("796853"))
	draw_rect(Rect2(26,26,468,468),Color("447a7988"),false,31)
	draw_rect(Rect2(26,26,468,198),Color("796853"))
	draw_rect(Rect2(26,226,468,14),Color("454b48"))
	for path in world.frontier.paths:
		var pts=PackedVector2Array()
		for p in path: pts.append(point(Vector3(p.x,0,p.y)))
		if pts.size()>1: draw_polyline(pts,Color("d4ae71"),5)
	for t in world.trees:
		if not t.visible: continue
		draw_circle(point(t.position),3,Color("284739"))
	for animal in world.wildlife.herd:
		if animal.body.visible:
			var p=point(animal.body.position)
			draw_line(p-Vector2(4,4),p+Vector2(4,4),Color("fff3db"),3)
			draw_line(p-Vector2(-4,4),p+Vector2(-4,4),Color("fff3db"),3)
	for i in world.frontier.chests:
		var center=point(world.frontier.sites[str(i)])
		draw_rect(Rect2(center-Vector2(45,11),Vector2(90,22)),Color("162b31"))
		draw_string(ThemeDB.fallback_font,center+Vector2(-45,5),world.frontier.NAMES[i],HORIZONTAL_ALIGNMENT_CENTER,90,13,Color("ffda85" if world.frontier.chests[i].visible else "8fa59c"))
	for p in world.cars:
		draw_rect(Rect2(point(p)-Vector2(12,5),Vector2(24,10)),Color("c88055"))
	for z in world.enemies:
		draw_circle(point(z.position),4,Color("ff584e"))
	if world.base:
		draw_circle(point(world.base.position),12,Color("6df1db"),false,3)
	for wall in world.walls:
		draw_circle(point(wall.position),5,Color("cdab85"))
	draw_circle(point(world.hero.position),6,Color("ffdc6b"))
	for i in world.district.HOUSES.size():
		var p=point(world.district.HOUSES[i])
		draw_rect(Rect2(p-Vector2(14,9),Vector2(28,18)),Color("273841"))
		if i>=3:
			draw_rect(Rect2(p-Vector2(9,4),Vector2(18,8)),Color("d9b677" if i%2 else "8ab8b3") if world.district.ready_at[i]<=world.clock else Color("51605e"))
			continue
		draw_string(ThemeDB.fallback_font,p+Vector2(-14,4),["MED","SKL","POL"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color(world.district.COLORS[i]))
	for p in world.forest.piles:
		if world.forest.changes[str(p)].logs>0:
			draw_circle(point(world.trees[p].position),5,Color("f7bb73"))
	for unit in world.builder.home.units:
		var id=unit.get_meta("part")
		if id=="floor": draw_rect(Rect2(point(unit.position)-Vector2(7,7),Vector2(14,14)),Color("ac7858"))
		if id=="well": draw_circle(point(unit.position),6,Color("6cc6ee"))
	for site in world.buildings.values():
		draw_rect(Rect2(point(site.position)-Vector2(7,7),Vector2(14,14)),Color("d4d883"))
	for site in world.village.plots.values():
		draw_rect(Rect2(point(site.position)-Vector2(7,7),Vector2(14,14)),Color("f18d54"))
	if world.village.plots.has("depot"):
		var a=point(world.village.plots.depot.position)
		var b=point(world.village.market)
		draw_dashed_line(a,b,Color("ffe5a7"),2,6)
	for id in world.village.people:
		if world.survivors.left(id): continue
		var npc=world.village.people[id]
		var s=world.survivors.state(id)
		if world.recruit.visitor(id) and s.hp>0:
			var pos=point(npc.body.position)
			draw_circle(pos,10,Color("193039"))
			draw_string(ThemeDB.fallback_font,pos+Vector2(-5,6),"+",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("ffdb68"))
			continue
		draw_circle(point(npc.body.position),5,Color("aaaaaa" if s.hp<=0 else ("ff8822" if s.bite>0 else "83f7e5")))
	if world.net.opened:
		draw_circle(point(world.net.camp_pos),16,Color("a9c5ff"),false,3)
		draw_string(ThemeDB.fallback_font,point(world.net.camp_pos)+Vector2(17,5),"LAN",HORIZONTAL_ALIGNMENT_LEFT,-1,16)
	draw_circle(point(world.hero.position),6,Color("ffdc6b"))
	show_route()
	draw_line(point(world.hero.position),point(world.hero.position-world.hero.basis.z*1.65),Color("ffdc6b"),3)
	draw_rect(Rect2(520,0,234,520),Color("132327f5"))
	var names=["OSADY I TEREN","Ty","Mieszkańcy","Zombie","Twój obóz","Obóz LAN","Rolnictwo","Przemysł","Drewno do zebrania","Szlak dostaw","Zwierzyna (×)"]
	var colors=["ffffff","ffdc6b","83f7e5","ff584e","6df1db","a9c5ff","d4d883","f18d54","f7bb73","ffe5a7","fff3db"]
	for i in names.size():
		if i: draw_circle(Vector2(541,31+34*i),5,Color(colors[i]))
		draw_string(ThemeDB.fallback_font,Vector2(556,37+34*i),names[i],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color(colors[i]))
	draw_string(ThemeDB.fallback_font,Vector2(538,503),"+   Ocalały do rekrutacji",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffdb68"))
	for i in 3:
		draw_string(ThemeDB.fallback_font,Vector2(537,394+i*38),["Północ     +1 rudy","Dolina      +1 zboża","Brzeg       huta bez opału"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("d4e4dc"))

var marker=null
var route=PackedVector2Array()
var start_cell
var changed=true
var checked_at=0.0

func set_pin(p):
	marker=p
	changed=true
	route.clear()
	queue_redraw()

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			set_pin(null)
		elif event.button_index==MOUSE_BUTTON_LEFT and Rect2(26,26,468,468).has_point(event.position):
			var p=(event.position-Vector2(260,260))/4.5
			set_pin(Vector3(clampf(p.x,-50,50),0,clampf(p.y,-50,50)))
		else: return
		accept_event()
		world.save_game()

func navigate():
	if marker==null: return
	if world.hero.position.distance_to(marker)<1.35:
		set_pin(null)
		world.notify("Cel osiągnięty")
		world.save_game()
		return
	var cell=world.district.cell(world.hero.position)
	if not changed and start_cell==cell and world.clock<checked_at: return
	changed=false
	start_cell=cell
	checked_at=world.clock+1
	route=world.district.grid.get_point_path(cell,world.district.cell(marker))

func show_route():
	if marker==null: return
	navigate()
	if marker==null: return
	var old=point(world.hero.position)
	for p in route:
		var next=point(Vector3(p.x,0,p.y))
		draw_line(old,next,Color("ffe5a7"),2.6)
		old=next
	var dest=point(marker)
	draw_circle(dest,10,Color("152633"))
	draw_circle(dest,8,Color("ffc468"),false,3)
	draw_circle(dest,2,Color.WHITE)
