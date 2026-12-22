extends Control
var game
func _draw():
	if game.modal or game.dead: return
	if game.procedure>0:
		var progress=1.0-game.procedure/(2.0 if game.procedure_cost=="doctor" else 4.0)
		draw_rect(Rect2(480,153,320,5),Color("142023"))
		draw_rect(Rect2(480,153,320*progress,5),Color("e6bd69"))
		return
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
	if game.impact.timer>0:
		var c=Color("f6724f") if game.impact.kill else Color("fff3db")
		c.a=minf(1,game.impact.timer*6)
		for i in 4:
			var unit=Vector2.RIGHT.rotated(PI*.25+i*PI*.5)
			draw_line(center+unit*8,center+unit*18,c,3,true)
		var message="POKONANY" if game.impact.kill else "−%d HP"%game.impact.damage
		draw_string(ThemeDB.fallback_font,center+Vector2(-80,-47+game.impact.timer*50),message,HORIZONTAL_ALIGNMENT_CENTER,160,17,c)
