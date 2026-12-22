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
	confirm=""
	dragging=false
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
	if tab in [5,6]: page(0)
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
	confirm=""
	queue_redraw()
	tab=i
	note=""

func action(kind,id):
	if kind=="use" and id=="saw":
		page(5)
		return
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
	if event is InputEventMouseMotion:
		if dragging: rotate_model(-event.relative.x*.015)
		queue_redraw()
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging=event.pressed and Rect2(30,104,266,345).has_point(event.position)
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
		"saw":
			draw_rect(Rect2(-21,-7,11,15),GOLD,false,3)
			draw_rect(Rect2(-10,-6,30,10),c)
			for i in 6: draw_line(Vector2(-9+i*5,4),Vector2(-7+i*5,8),c,2)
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

var portrait=preload("res://portrait.gd").new()
var confirm=""
var dragging=false

func _ready():
	add_child(portrait)

func rotate_model(angle):
	portrait.model.rotation.y+=angle
	portrait.refresh(game)

func consult(key):
	game.medical(key)
	note=game.toast
	game.save_game()
	queue_redraw()

func decide(method):
	if confirm==method:
		note=game.start_procedure(method)
		confirm=""
	else:
		confirm=method
		note="Decyzja jest trwała. Sprawdź konsekwencje i potwierdź lub anuluj."
	queue_redraw()

func limb(id,missing):
	if missing: return "proteza" if game.prosthesis else "utrata kończyny"
	if game.bite>0 and game.wound==id: return "zakażenie"
	return "bez obrażeń"

func health():
	var g=game
	line(746,174,"STAN ZDROWIA",GOLD,20)
	var rows=[["Lewa ręka",limb("ręka",not g.hero.get_node("Left").visible)],["Lewa noga",limb("noga",g.leg_lost)],["Tułów",limb("tułów",false)]]
	for i in 3:
		line(746,211+i*29,rows[i][0])
		line(946,211+i*29,rows[i][1],MINT if rows[i][1]=="bez obrażeń" else GOLD)
	line(746,306,"Krwawienie • użyj 3 lub 4" if inv.bleeding else "Brak krwawienia",GOLD if inv.bleeding else MUTED)
	if g.bite>0:
		line(746,347,"Zakażenie po ugryzieniu   /   %d s • pauza"%ceili(g.bite),Color("ff8979"),19)
		if g.wound=="tułów":
			line(746,396,"Zakażenie tułowia jest śmiertelne.")
			line(746,433,"Możesz jeszcze odłożyć przedmioty w obozie.",MUTED)
			return
		line(746,378,"Amputacja piłą • trwała utrata lewej "+("nogi" if g.wound=="noga" else "ręki"))
		line(746,407,"Bez protezy ruch wolniejszy o 48%." if g.wound=="noga" else "Bez protezy wolniejsze ataki i ścinanie drzew.",MUTED,16)
		if not inv.count("saw"):
			line(746,454,"Brak piły w plecaku",GOLD,20)
			line(746,488,"Ambulatorium lub sklep • 8 kapsli u kupca.")
			line(746,522,"Wytwarzanie • 1 drewno i 2 złomu.",MUTED)
			return

		if confirm!="":
			line(746,448,{"saw":"Sama piła • 4 s • −35 HP i krwawienie","doctor":"Medyk • 8 kapsli • 2 s • −10 HP","bandage":"Bandaż • 4 s • −20 HP i krwawienie","kit":"Apteczka • 4 s • −10 HP"}[confirm],GOLD)
			line(746,479,"Postać pozostanie na miejscu. Zombie nadal się ruszają.",MUTED,15)
			button(746,503,270,"E   Potwierdź amputację",decide.bind(confirm),true)
			button(1030,503,160,"Anuluj",page.bind(5))
		else:
			button(746,426,464,"Medyk w obozie   /   8 kapsli   •   2 s",decide.bind("doctor"))
			button(746,475,464,"Apteczka   ×%d   /   4 s"%inv.count("kit"),decide.bind("kit"))
			button(746,524,464,"Bandaż   ×%d   /   4 s   •   krwawienie"%inv.count("bandage"),decide.bind("bandage"))
			button(746,573,464,"Sama piła   /   4 s   •   −35 HP i krwawienie",decide.bind("saw"))
	else:
		line(746,357,"LECZENIE W OBOZIE",MINT,15)
		button(746,382,455,"Medyk   /   8 kapsli   •   +45 HP i opatrunek",consult.bind(KEY_2))
		button(746,433,455,"Proteza   /   3 złomu i 2 drewna",consult.bind(KEY_1))
		line(746,514,"Proteza przywraca sprawność utraconej kończyny.",MUTED,16)

func statistics():
	var g=game
	var stats=g.record_stats
	var arm=g.hero.get_node("Left").visible or g.prosthesis
	var speed=g.family.speed_bonus()*(.52 if g.leg_lost and not g.prosthesis else 1.0)
	var rows=[
		["Siekiera","%d obrażeń / %.2f s"%[2 if inv.equipped.has("blade") else 1,.48 if arm else .85]],
		["Pistolet","%d + %d nabojów"%[g.magazine,g.reserve] if g.sidearm else "brak"],
		["Ruch / sprint","%.1f / %.1f m/s"%[5*speed,7.5*speed]],
		["Koszt sprintu","%d pkt/s"%(12 if inv.equipped.has("boots") else 20)],
		["Ugryzienie","−%d HP"%(3 if inv.equipped.has("vest") else 15)],
		["Zbieranie drewna","%.2f s / szt."%(.65 if arm else 1.2)],
		["Punkty postaci / konta","%d / %d"%[g.family.data.points,g.family.data.meta]],
		["Czas życia w grze","%d min %02d s"%[int(stats.seconds/60),int(stats.seconds)%60]],
		["Przebyty dystans","%d m"%stats.distance],
		["Pokonane zombie","%d"%stats.kills],
		["Oddane strzały","%d"%stats.shots]]
	line(746,170,"PARAMETRY I WYNIKI",GOLD,19)
	for i in rows.size():
		var y=204+i*34
		line(746,y,rows[i][0],MUTED)
		line(993,y,rows[i][1],TEXT,16)

func _draw():
	hits.clear()
	portrait.refresh(game)
	draw_rect(Rect2(0,0,1280,720),Color("0c1519f9"))
	var family=game.family
	line(35,51,family._name(family.data.person)+"  /  "+family.HOUSES[int(family.data.house)%family.HOUSES.size()],TEXT,25)
	line(35,81,"%d lat   •   Pokolenie %d"%[family.data.age,family.data.generation],MINT,16)
	line(332,51,"PLECAK",TEXT,22)
	line(470,51,"%.1f / %d kg"%[inv.mass(inv.bag)/1000.0,inv.capacity()/1000],GOLD)
	line(332,81,"%d kapsli"%game.economy.data.caps,MINT,16)
	line(749,46,"DORZECZE    /    POSTAĆ",MUTED,15)
	button(1090,19,152,"Zamknij   Esc",game.command.bind(KEY_ESCAPE))
	draw_rect(Rect2(30,104,266,405),INK)
	for n in 9:
		draw_line(Vector2(43,130+n*43),Vector2(282,130+n*43),CARD)
	draw_texture_rect(portrait.get_texture(),Rect2(34,107,258,392),false)
	button(38,455,47,"‹",rotate_model.bind(-.65))
	button(239,455,47,"›",rotate_model.bind(.65))
	line(93,490,"Obróć myszą",MUTED,14)
	var values=[game.hp,game.stamina,game.hunger,game.thirst]
	for i in 4:
		var y=535+i*29
		line(33,y,["Zdrowie","Kondycja","Sytość","Woda"][i],TEXT,14)
		draw_rect(Rect2(121,y-10,125,7),CARD)
		draw_rect(Rect2(121,y-10,clampf(values[i],0,100)*1.25,7),Color(["e47f67","a9cc7d","efbf75","7cbfcf"][i]))
		line(258,y,str(ceili(values[i])),TEXT,14)
	line(332,128,"PPM   /   "+["Użyj lub załóż","Wybierz","Przenieś","Sprzedaj","Wybierz","Wybierz","Wybierz"][tab],MUTED,14)
	for n in 15:
		draw_rect(Rect2(330+(n%3)*128,145+floori(n/3.0)*70,121,65),Color("192a30"))
	var j=0
	for k in inv.ITEMS:
		if inv.count(k)==0 and (tab!=2 or inv.stored(game,k)==0): continue
		var x=330+(j%3)*128
		var y=145+floori(j/3.0)*70
		tile(x,y,121,65,select.bind(k),item==k)
		hits.back().append(k)
		glyph(k,Vector2(x+29,y+22),TEXT if inv.count(k)>0 else MUTED)
		line(x+56,y+33,str(inv.count(k)) if tab!=2 else "%d/%d"%[inv.count(k),inv.stored(game,k)],GOLD,15)
		line(x+10,y+56,inv.ITEMS[k][0],TEXT,14)
		j+=1
	line(332,515,"SPRZĘT    /    KLIKNIJ, ABY ZDJĄĆ",MUTED,14)
	for i in 4:
		var k=inv.GEAR[i]
		var worn=inv.equipped.has(k)
		button(330+(i%2)*192,528+floori(i/2.0)*47,184,inv.ITEMS[k][0] if worn else ["Plecy —","Tułów —","Stopy —","Ostrze —"][i],action.bind("use",k) if worn else select.bind(k),worn)
	var x=737
	for i in [0,5,6,1,2,3,4]:
		var label=["Opis","Wyrób","Schowek","Sklep","Buduj","Zdrowie","Staty"][i]
		var w=[53,69,85,59,61,83,60][i]
		tile(x,88,w,40,page.bind(i),i==tab)
		line(x+7,114,label,GOLD if i==tab else TEXT,14)
		x+=w+4
	match tab:
		5: health()
		6: statistics()
		0:
			line(746,213,inv.ITEMS[item][0],GOLD,24)
			line(746,251,inv.ITEMS[item][2],TEXT,16)
			line(746,286,"%d g / szt.     •     W schowku  %d"%[inv.ITEMS[item][1],inv.stored(game,item)],MUTED)
			if item not in ["wood","cloth","scrap"]:
				button(746,315,200,("Zdejmij" if inv.equipped.has(item) else "Załóż") if item in inv.GEAR else "Użyj",action.bind("use",item),true)
			if inv.count(item)>0: button(987,315,195,"Usuń 1 szt.",action.bind("discard",item))
			line(746,383,"Broń • siekiera"+("   /   Pistolet %d + %d"%[game.magazine,game.reserve] if game.sidearm else ""),MINT,16)
			button(746,430,210,"Zdrowie i rany",page.bind(5))
			button(978,430,210,"Statystyki",page.bind(6))
			if game.bite>0: line(746,518,"Zakażenie  •  otwórz Zdrowie",GOLD)
		1:
			var y=181
			for k in inv.RECIPES:
				var parts=[]
				for id in inv.RECIPES[k]: parts.append("%d × %s"%[inv.RECIPES[k][id],inv.ITEMS[id][0]])
				button(746,y,148,inv.ITEMS[k][0],action.bind("make",k))
				line(911,y+25,", ".join(parts),MUTED,15)
				y+=53
		2:
			line(746,219,inv.ITEMS[item][0],GOLD,23)
			line(746,271,"Przy sobie  %d     /     W obozie  %d"%[inv.count(item),inv.stored(game,item)])
			button(746,307,187,"Odłóż",action.bind("in",item))
			button(947,307,187,"Pobierz",action.bind("out",item))
			line(746,389,"Shift + kliknięcie przenosi cały stos.",MUTED)
			line(746,440,"Schowek dostępny" if game.near_base() else "Podejdź do namiotu.",GOLD)
		3:
			line(746,196,"Kupiec • %d kapsli"%game.economy.data.budget if game.can_trade() else "Wejdź do SKL lub podejdź do obozu",MINT)
			var y=212
			for k in inv.PRICE:
				button(746,y,390,"Kup   %s    /    %d kapsli"%[inv.ITEMS[k][0],inv.PRICE[k]],action.bind("buy",k))
				y+=43
			line(746,489,"Wybierz przedmiot z plecaka, aby sprzedać",MUTED,16)
			if inv.count(item)>0:
				button(746,504,450,"Sprzedaj  %s   /   +%d kapsli"%[inv.ITEMS[item][0],inv.OFFERS[item]],action.bind("sell",item),true)
		4:
			line(746,198,"Dostępne drewno • %d"%game.builder.available(),MINT)
			var y=219
			for id in game.builder.LIST:
				var spec=game.builder.LIST[id]
				var built=game.base!=null if id=="camp" else game.buildings.has(id)
				if built: line(757,y+27,spec[0]+"   •   gotowe",MUTED)
				else: button(746,y,405,"%s    /    %d drewna"%[spec[0],spec[1]],choose_building.bind(id))
				y+=55
			line(746,529,"LPM  Postaw    R  Obróć    Esc  Anuluj",MINT,16)
			line(746,555,"Przy obozie użyjesz też drewna ze schowka.",MUTED,15)
	draw_line(Vector2(32,651),Vector2(1240,651),CARD,2)
	line(34,688,note if note else "1   Woda      2   Racja      3   Bandaż      4   Apteczka       /       N   Zdrowie      Esc   Powrót",MINT)
