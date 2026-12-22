extends Control
var world
func point(v:Vector3):
	return Vector2(260+v.x*9,260+v.z*9)

func _draw():
	if not world: return
	draw_rect(Rect2(0,0,520,520),Color("24535d"))
	draw_rect(Rect2(26,26,468,468),Color("657851"))
	draw_rect(Rect2(26,26,468,162),Color("796853"))
	draw_rect(Rect2(26,26,468,468),Color("447a7988"),false,62)
	draw_rect(Rect2(26,26,468,162),Color("796853"))
	draw_rect(Rect2(26,193,468,27),Color("454b48"))
	for t in world.trees:
		if not t.visible: continue
		draw_circle(point(t.position),7,Color("284739"))
	for animal in world.wildlife.herd:
		if animal.body.visible:
			var p=point(animal.body.position)
			draw_line(p-Vector2(4,4),p+Vector2(4,4),Color("fff3db"),3)
			draw_line(p-Vector2(-4,4),p+Vector2(-4,4),Color("fff3db"),3)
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
		draw_rect(Rect2(p-Vector2(27,18),Vector2(54,36)),Color("273841"))
		draw_string(ThemeDB.fallback_font,p+Vector2(-20,5),["MED","SKL","POL"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color(world.district.COLORS[i]))
	for p in world.forest.piles:
		if world.forest.changes[str(p)].logs>0:
			draw_circle(point(world.trees[p].position),5,Color("f7bb73"))
	for site in world.buildings.values():
		draw_rect(Rect2(point(site.position)-Vector2(7,7),Vector2(14,14)),Color("d4d883"))
	for site in world.village.plots.values():
		draw_rect(Rect2(point(site.position)-Vector2(7,7),Vector2(14,14)),Color("f18d54"))
	if world.village.plots.has("depot"):
		var a=point(world.village.plots.depot.position)
		var b=point(world.village.market)
		draw_dashed_line(a,b,Color("ffe5a7"),2,6)
	for npc in world.village.people.values():
		draw_circle(point(npc.body.position),4,Color("83f7e5"))
	if world.net.opened:
		draw_circle(point(world.net.camp_pos),16,Color("a9c5ff"),false,3)
		draw_string(ThemeDB.fallback_font,point(world.net.camp_pos)+Vector2(17,5),"LAN",HORIZONTAL_ALIGNMENT_LEFT,-1,16)
	draw_circle(point(world.hero.position),6,Color("ffdc6b"))
	draw_line(point(world.hero.position),point(world.hero.position-world.hero.basis.z*1.65),Color("ffdc6b"),3)
	draw_rect(Rect2(520,0,234,520),Color("132327f5"))
	var names=["OSADY I TEREN","Ty","Mieszkańcy","Zombie","Twój obóz","Obóz LAN","Rolnictwo","Przemysł","Drewno do zebrania","Szlak dostaw","Zwierzyna (×)"]
	var colors=["ffffff","ffdc6b","83f7e5","ff584e","6df1db","a9c5ff","d4d883","f18d54","f7bb73","ffe5a7","fff3db"]
	for i in names.size():
		if i: draw_circle(Vector2(541,31+34*i),5,Color(colors[i]))
		draw_string(ThemeDB.fallback_font,Vector2(556,37+34*i),names[i],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color(colors[i]))
	for i in 3:
		draw_string(ThemeDB.fallback_font,Vector2(537,394+i*38),["Północ     +1 rudy","Dolina      +1 zboża","Brzeg       młyn wodny"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("d4e4dc"))
