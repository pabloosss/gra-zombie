extends Control
const INK=Color("101c20")
const CARD=Color("203237")
const GOLD=Color("efbf75")
const MINT=Color("89dbc1")
const TEXT=Color("e2e8de")
const MUTED=Color("91a6a4")
var game
var tab=0
var item="water"
var note=""
var hits=[]
var inv

func open():
	inv=game.inv
	tab=0
	for k in inv.ITEMS:
		if inv.count(k)>0:
			item=k
			break
	visible=true
	note=""
	queue_redraw()

func line(x,y,s,c=TEXT,sz=17):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func tile(x,y,w,h,fn,selected=false):
	var rect=Rect2(x,y,w,h)
	draw_rect(rect,Color("344c50") if rect.has_point(get_local_mouse_position()) else CARD)
	if selected: draw_rect(rect,GOLD,false,2)
	hits.append([rect,fn])

func button(x,y,w,s,fn,active=false):
	tile(x,y,w,40,fn,active)
	line(x+13,y+26,s,GOLD if active else TEXT,16)

func select(k):
	item=k
	note=""

func choose_building(id):
	game.command(KEY_I)
	game.builder.begin(id)

func quick(k):
	item=k
	match tab:
		0: action("use",k)
		2: action("in" if inv.count(k)>0 else "out",k)
		3: action("sell",k)

func page(i):
	tab=i
	note=""

func action(kind,id):
	match kind:
		"use": note=inv.use(game,id)
		"discard":
			if inv.count(id)>0:
				inv.bag[id]-=1
				note="Usunięto sztukę • "+inv.ITEMS[id][0]
		"make": note=inv.craft(id)
		"buy": note=inv.buy(game,id)
		"sell": note=inv.sell(game,id)
		"in","out": note=inv.transfer(game,id,kind=="in",Input.is_key_pressed(KEY_SHIFT))
	game.save_game()
	queue_redraw()

func _gui_input(event):
	if event is InputEventMouseMotion: queue_redraw()
	if event is InputEventMouseButton and event.pressed:
		for pair in hits:
			if pair[0].has_point(event.position):
				if event.button_index==MOUSE_BUTTON_LEFT: pair[1].call()
				elif event.button_index==MOUSE_BUTTON_RIGHT and pair.size()>2: quick(pair[2])
				accept_event()
				queue_redraw()
				return

func glyph(k,p,c):
	draw_set_transform(p)
	match k:
		"bandage","kit":
			draw_rect(Rect2(-4,-13,8,26),c)
			draw_rect(Rect2(-13,-4,26,8),c)
			if k=="kit": draw_rect(Rect2(-20,-16,40,32),c,false,2)
		"water","filter":
			draw_rect(Rect2(-9,-10,18,24),c,false,2)
			draw_rect(Rect2(-5,-16,10,5),c)
			draw_rect(Rect2(-6,0,12,11),Color("77c8df"))
		"food":
			draw_rect(Rect2(-13,-12,26,25),c)
			for y in [-9,7]: draw_line(Vector2(-13,y),Vector2(13,y),INK,2)
		"wood","scrap","cloth":
			for i in 3:
				draw_line(Vector2(-15,1+i*6),Vector2(14,-12+i*6),c,4)
		"pack","vest":
			draw_rect(Rect2(-14,-12,28,28),c,false,3)
			draw_rect(Rect2(-9,2,18,9),c)
			draw_rect(Rect2(-7,-17,14,6),c,false,2)
			if k=="vest": draw_line(Vector2(0,-12),Vector2(0,16),INK,3)
		"boots":
			draw_rect(Rect2(-11,-15,14,27),c)
			draw_rect(Rect2(-11,4,27,9),c)
		"blade":
			draw_line(Vector2(-10,14),Vector2(6,-15),c,4)
			draw_rect(Rect2(1,-13,16,11),c)
	draw_set_transform(Vector2.ZERO)

func _draw():
	hits.clear()
	draw_rect(Rect2(0,0,1280,720),Color(0,0,0,.62))
	draw_rect(Rect2(80,48,1120,624),INK)
	line(112,98,"EKWIPUNEK",TEXT,27)
	line(353,96,"%.1f / %d kg"%[inv.mass(inv.bag)/1000.0,inv.capacity()/1000],GOLD)
	line(536,96,"%d kapsli"%game.economy.data.caps,MINT)
	button(1040,69,130,"Zamknij   I",game.command.bind(KEY_I))
	line(112,144,"PLECAK   /   PPM  "+["UŻYJ","WYBIERZ","PRZENIEŚ","SPRZEDAJ","WYBIERZ"][tab],MUTED,14)
	for n in 12:
		draw_rect(Rect2(112+(n%4)*132,160+floori(n/4.0)*105,124,96),Color("192a30"))
	var j=0
	for k in inv.ITEMS:
		if inv.count(k)==0 and (tab!=2 or inv.stored(game,k)==0): continue
		var x=112+(j%4)*132
		var y=160+floori(j/4.0)*105
		tile(x,y,124,96,select.bind(k),item==k)
		hits.back().append(k)
		var c=TEXT if inv.count(k)>0 else MUTED
		glyph(k,Vector2(x+34,y+33),c)
		line(x+62,y+39,str(inv.count(k)) if tab!=2 else "%d/%d"%[inv.count(k),inv.stored(game,k)],GOLD if inv.count(k)>0 else MUTED,19)
		line(x+11,y+80,inv.ITEMS[k][0],c,15)
		j+=1
	line(112,504,"ZAŁOŻONE     /     KLIKNIJ, ABY ZDJĄĆ",MUTED,14)
	for i in 4:
		var k=inv.GEAR[i]
		var worn=inv.equipped.has(k)
		button(112+132*i,520,124,inv.ITEMS[k][0] if worn else ["Plecy","Tułów","Stopy","Siekiera"][i],action.bind("use",k) if worn else select.bind(k),worn)
	for i in 5:
		button(650+105*i,120,101,["Opis","Crafting","Schowek","Sklep","Buduj"][i],page.bind(i),i==tab)
	match tab:
		0:
			line(665,213,inv.ITEMS[item][0],GOLD,24)
			line(665,251,inv.ITEMS[item][2],TEXT,16)
			line(665,286,"%d g / szt.     •     W schowku  %d"%[inv.ITEMS[item][1],inv.stored(game,item)],MUTED)
			if item not in ["wood","cloth","scrap"]:
				button(665,315,200,("Zdejmij" if inv.equipped.has(item) else "Załóż") if item in inv.GEAR else "Użyj",action.bind("use",item),true)
			if inv.count(item)>0: button(906,315,195,"Usuń 1 szt.",action.bind("discard",item))
			line(665,383,"Broń • siekiera"+("   /   Pistolet %d + %d"%[game.magazine,game.reserve] if game.sidearm else ""),MINT,16)
			line(665,419,"STAN POSTACI",MUTED,14)
			line(665,454,"Zdrowie %d     Sytość %d     Woda %d"%[game.hp,game.hunger,game.thirst])
			line(665,493,"Krwawienie • użyj bandaża" if inv.bleeding else "Brak krwawienia",GOLD if inv.bleeding else MINT)
			line(665,530,"Ugryzienie • zamknij panel i wciśnij X" if game.bite>0 else ("Lewa ręka utracona" if not game.hero.get_node("Left").visible else "Obie ręce sprawne"))
		1:
			var y=181
			for k in inv.RECIPES:
				var parts=[]
				for id in inv.RECIPES[k]: parts.append("%d × %s"%[inv.RECIPES[k][id],inv.ITEMS[id][0]])
				button(665,y,148,inv.ITEMS[k][0],action.bind("make",k))
				line(830,y+25,", ".join(parts),MUTED,15)
				y+=53
		2:
			line(665,219,inv.ITEMS[item][0],GOLD,23)
			line(665,271,"Przy sobie  %d     /     W obozie  %d"%[inv.count(item),inv.stored(game,item)])
			button(665,307,187,"Odłóż",action.bind("in",item))
			button(866,307,187,"Pobierz",action.bind("out",item))
			line(665,389,"Shift + kliknięcie przenosi cały stos.",MUTED)
			line(665,440,"Schowek dostępny" if game.near_base() else "Podejdź do namiotu.",GOLD)
		3:
			line(665,196,"Kupiec • %d kapsli"%game.economy.data.budget if game.can_trade() else "Wejdź do SKL lub podejdź do obozu",MINT)
			var y=212
			for k in inv.PRICE:
				button(665,y,390,"Kup   %s    /    %d kapsli"%[inv.ITEMS[k][0],inv.PRICE[k]],action.bind("buy",k))
				y+=49
			line(665,489,"Wybierz przedmiot z plecaka, aby sprzedać",MUTED,16)
			if inv.count(item)>0:
				button(665,504,450,"Sprzedaj  %s   /   +%d kapsli"%[inv.ITEMS[item][0],inv.OFFERS[item]],action.bind("sell",item),true)
		4:
			line(665,198,"Dostępne drewno • %d"%game.builder.available(),MINT)
			var y=219
			for id in game.builder.LIST:
				var spec=game.builder.LIST[id]
				var built=game.base!=null if id=="camp" else game.buildings.has(id)
				if built: line(676,y+27,spec[0]+"   •   gotowe",MUTED)
				else: button(665,y,405,"%s    /    %d drewna"%[spec[0],spec[1]],choose_building.bind(id))
				y+=55
			line(665,529,"LPM  Postaw    R  Obróć    Esc  Anuluj",MINT,16)
			line(665,555,"Przy obozie użyjesz też drewna ze schowka.",MUTED,15)
	draw_line(Vector2(112,590),Vector2(1164,590),CARD,2)
	line(112,632,note if note else "1   Woda      2   Racja      3   Bandaż      4   Apteczka      •      Esc   Powrót",MINT)
