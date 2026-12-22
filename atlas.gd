extends Control
var world
func point(v:Vector3):
	return Vector2(260+v.x*9,260+v.z*9)

func _draw():
	if not world: return
	draw_rect(Rect2(0,0,520,520),Color("24535d"))
	draw_rect(Rect2(26,26,468,468),Color("657851"))
	draw_rect(Rect2(26,193,468,27),Color("454b48"))
	for t in world.trees:
		if not t.visible: continue
		draw_circle(point(t.position),7,Color("284739"))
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
