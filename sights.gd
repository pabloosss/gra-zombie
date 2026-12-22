extends Control
var game
func _draw():
	if game.modal or game.dead: return
	var center=Vector2(640,360)
	draw_circle(center,3.8,Color("141a1a"))
	draw_circle(center,2.4,Color("fff3db"))
	if game.stamina<99:
		draw_rect(Rect2(30,687,314,4),Color("142023"))
		draw_rect(Rect2(30,687,game.stamina*3.14,4),Color("acd891"))
	var bars=[game.hp,game.hunger,game.thirst]
	var colors=["e47659","e6bd69","7fcbce"]
	for i in 3:
		var pos=Vector2(30+i*108,673)
		draw_rect(Rect2(pos,Vector2(98,6)),Color("192727"))
		draw_rect(Rect2(pos,Vector2(clampf(bars[i],0,100)*.98,6)),Color(colors[i]))
		draw_string(ThemeDB.fallback_font,pos+Vector2(0,-8),["ZDROWIE","SYTOŚĆ","WODA"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,13)
	for z in game.enemies:
		var d=z.position-game.hero.position
		if d.length()<5:
			var a=Vector2(d.x,d.z).rotated(game.yaw).angle()
			draw_arc(center,68,a-.13,a+.13,10,Color("f06046"),4,true)
