extends Control
var g
var buttons=[]
var result=""
var sensitivity=100
var sway=true

func add_button(text,rect,key):
	var hover=rect.has_point(get_local_mouse_position())
	draw_rect(rect,Color("3a524d") if hover else Color("273e3f"))
	draw_string(ThemeDB.fallback_font,rect.position+Vector2(0,29),text,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,17,Color("f7e6be"))
	buttons.append([rect,key])

func label_at(x,y,text,color=Color("dfede2"),size=17):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw():
	if not g: return
	buttons.clear()
	draw_rect(Rect2(0,0,1280,720),Color("081516ad"))
	draw_rect(Rect2(374,68,532,584),Color("132527fa"))
	draw_rect(Rect2(374,68,532,4),Color("eabf77"))
	label_at(412,125,"Dorzecze",Color("f1debb"),31)
	label_at(412,156,"LAN • przeciwnicy nadal się poruszają" if g.net.connected() else "Gra wstrzymana",Color("95ddbf"))
	add_button("Wróć do gry     Esc",Rect2(412,184,456,46),KEY_ESCAPE)
	for i in 2:
		var y=249+60*i
		label_at(414,y+29,["Czułość myszy","Pole widzenia"][i])
		var value=("%d%%"%sensitivity if i==0 else "%d°"%roundi(g.cam.fov))
		label_at(682,y+29,value,Color("eabf77"))
		add_button("−",Rect2(756,y,51,43),KEY_1+i*2)
		add_button("+",Rect2(817,y,51,43),KEY_2+i*2)
	add_button("Cienie   /   "+("wył." if g.low else "wł."),Rect2(412,370,216,44),KEY_F3)
	add_button("Kołysanie   /   "+("wł." if sway else "wył."),Rect2(640,370,228,44),KEY_5)
	add_button("Sterowanie     H",Rect2(412,428,456,44),KEY_H)
	if not g.showcase: add_button("Zapisz grę",Rect2(412,486,456,44),KEY_6)
	else: label_at(414,515,"Pokaz • postępy nie są zapisywane.")
	if not g.net.connected(): add_button("F4    "+("Wróć do swojej osady" if g.showcase else "Otwórz osadę pokazową"),Rect2(412,544,456,44),KEY_F4)
	label_at(414,625,result,Color("95ddbf"),15)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for pair in buttons:
			if pair[0].has_point(event.position):
				accept_event()
				g.command(pair[1])
				return

func adjust(key):
	match key:
		KEY_1,KEY_2: sensitivity=clampi(sensitivity+(-10 if key==KEY_1 else 10),30,200)
		KEY_3,KEY_4: g.cam.fov=clampf(g.cam.fov+(-2 if key==KEY_3 else 2),55,95)
		KEY_F3:
			g.low=not g.low
			g.sun.shadow_enabled=not g.low
		KEY_5: sway=not sway
		KEY_6:
			if g.showcase: return
			g.save_game()
			g.writer.finish()
			result="Nie udało się zapisać gry" if g.writer.failed else "Gra zapisana"
			return
		_: return
	result=""
	g.save_game()
