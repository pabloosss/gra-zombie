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
var drag_item=""
var drag_start=Vector2.ZERO
var cursor=Vector2.ZERO
var moving_item=false
var sort_mass=false
var pile=false

func open():
	inv=game.inv
	confirm=""
	dragging=false
	drag_item=""
	moving_item=false
	pile=false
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
	plan=id
	if id!="camp" and not game.base:
		note="Najpierw postaw obóz za 6 drewna."
		return
	if (id=="camp" and game.base) or game.buildings.has(id):
		note="Ten budynek już stoi."
		return
	if id in game.builder.home.SIDES+["roof"] and not game.builder.home.units.any(func(b): return b.get_meta("part")=="floor"):
		note="Zacznij od podłogi. Na jej krawędziach postawisz ściany."
		return
	game.command(KEY_I)
	game.builder.begin(id)

func quick(k):
	item=k
	match tab:
		0: action("use",k)
		2: action("in" if inv.count(k)>0 else "out",k)
		3: action("sell",k)

func page(i):
	if i==4: plan="field" if game.base else "camp"
	confirm=""
	queue_redraw()
	tab=i
	pile=false
	note=""

func action(kind,id):
	if kind=="use" and id=="saw":
		page(5)
		return
	match kind:
		"use": note=inv.use(game,id)
		"discard": note=inv.drop(game,id,Input.is_key_pressed(KEY_SHIFT))
		"make":
			note=inv.craft(id,game)
			if inv.count(id)>0: item=id
		"buy": note=inv.buy(game,id)
		"sell": note=inv.sell(game,id)
		"in","out": note=inv.transfer(game,id,kind=="in",pile or Input.is_key_pressed(KEY_SHIFT))
	game.save_game()
	queue_redraw()

func _gui_input(event):
	if event is InputEventMouseMotion or event is InputEventMouseButton: cursor=event.position
	if event is InputEventMouseMotion:
		if drag_item!="" and cursor.distance_to(drag_start)>6: moving_item=true
		if dragging: rotate_model(-event.relative.x*.015)
		queue_redraw()
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if not event.pressed:
			if moving_item: finish_drag()
			drag_item=""
			moving_item=false
			queue_redraw()
		dragging=tab!=4 and event.pressed and Rect2(30,104,266,345).has_point(event.position)
	if event is InputEventMouseButton and event.pressed:
		for pair in hits:
			if pair[0].has_point(event.position):
				if event.button_index==MOUSE_BUTTON_LEFT:
					if pair.size()>2:
						drag_item=pair[2]
						drag_start=event.position
					pair[1].call()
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
		"food","can":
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
	add_child(plans)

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
	line(746,306,"Krwawienie • użyj bandaża lub apteczki" if inv.bleeding else "Brak krwawienia",GOLD if inv.bleeding else MUTED)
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
	draw_rect(Rect2(0,0,1280,720),Color("0c1519f9"))
	if tab==4:
		catalogue()
		return
	portrait.refresh(game)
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
	draw_rect(Rect2(332,92,373,5),CARD)
	draw_rect(Rect2(332,92,373*clampf(float(inv.mass(inv.bag))/inv.capacity(),0,1),5),GOLD if inv.mass(inv.bag)>.85*inv.capacity() else MINT)
	button(574,103,133,"Masa" if sort_mass else "Kategoria",sort_toggle)
	line(332,128,["PPM   Użyj lub załóż","Składniki w plecaku","Plecak   /   Schowek","PPM   Sprzedaj","Budowa","Obrażenia","Parametry"][tab],MUTED,14)
	for n in 15:
		draw_rect(Rect2(330+(n%3)*128,145+floori(n/3.0)*70,121,65),Color("192a30"))
	var j=0
	var keys=inv.ITEMS.keys()
	if sort_mass: keys.sort_custom(func(a,b): return inv.count(a)*inv.ITEMS[a][1]>inv.count(b)*inv.ITEMS[b][1])
	for k in keys:
		if inv.count(k)==0 and (tab!=2 or inv.stored(game,k)==0): continue
		var x=330+(j%3)*128
		var y=145+floori(j/3.0)*70
		tile(x,y,121,65,select.bind(k),item==k)
		hits.back().append(k)
		var hue=Color("78c4e6") if k in ["water","filter"] else (Color("e68871") if k in ["kit","bandage"] else (MINT if k in inv.GEAR else GOLD))
		glyph(k,Vector2(x+29,y+22),hue if inv.count(k)>0 else MUTED)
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
			if inv.count(item)>0: button(987,315,195,"Upuść 1 szt.",action.bind("discard",item))
			line(746,383,"Broń • siekiera"+("   /   Pistolet %d + %d"%[game.magazine,game.reserve] if game.sidearm else ""),MINT,16)
			button(746,430,210,"Zdrowie i rany",page.bind(5))
			button(978,430,210,"Statystyki",page.bind(6))
			line(746,506,"SKRÓTY    /    PRZECIĄGNIJ PRZEDMIOT NA POLE",MUTED,14)
			for i in 4:
				var k=inv.shortcuts[i]
				var q=746+i*122
				tile(q,519,114,86,action.bind("use",k))
				glyph(k,Vector2(q+55,546),MINT if inv.count(k) else MUTED)
				line(q+9,544,str(i+1),GOLD,16)
				line(q+85,544,str(inv.count(k)),TEXT,14)
				line(q+9,592,inv.ITEMS[k][0],TEXT,14)
			if game.bite>0: line(746,634,"Zakażenie • otwórz Zdrowie",GOLD)
		1:
			line(746,161,"Składniki • dostępne / wymagane",MUTED,15)
			var y=181
			for k in inv.RECIPES:
				var parts=[]
				for id in inv.RECIPES[k]: parts.append("%s %d/%d"%[inv.ITEMS[id][0],inv.count(id)+(inv.stored(game,id) if game.near_storage() else 0),inv.RECIPES[k][id]])
				button(746,y,148,inv.ITEMS[k][0],action.bind("make",k))
				line(911,y+25,", ".join(parts),MINT if inv.ingredients(k,game) else Color("ee9975"),14)
				y+=53
		2:
			line(746,219,inv.ITEMS[item][0],GOLD,23)
			line(746,271,"Przy sobie  %d     /     W obozie  %d"%[inv.count(item),inv.stored(game,item)])
			button(746,307,187,"Odłóż",action.bind("in",item))
			button(947,307,187,"Pobierz",action.bind("out",item))
			button(746,365,388,"Ilość   /   "+("Ile się zmieści" if pile else "Jedna sztuka"),pile_toggle,pile)
			button(746,484,388,"Odłóż materiały budowlane",store_materials)
			line(746,440,"Schowek dostępny" if game.near_storage() else "Podejdź do namiotu lub skrzyni.",GOLD)
		3:
			line(746,196,"Kupiec • %d kapsli"%game.economy.data.budget if game.can_trade() else "Wejdź do SKL lub podejdź do obozu",MINT)
			var y=212
			for k in inv.PRICE:
				button(746,y,390,"Kup   %s    /    %d kapsli"%[inv.ITEMS[k][0],inv.PRICE[k]],action.bind("buy",k))
				y+=43
			line(746,489,"Wybierz przedmiot z plecaka, aby sprzedać",MUTED,16)
			if inv.count(item)>0:
				button(746,504,450,"Sprzedaj  %s   /   +%d kapsli"%[inv.ITEMS[item][0],inv.OFFERS[item]],action.bind("sell",item),true)
	draw_line(Vector2(32,651),Vector2(1240,651),CARD,2)
	line(34,688,note if note else "Przeciągnij sprzęt na postać    /    Shift + Upuść   Cały stos    /    N   Zdrowie    /    Esc   Powrót",MINT)
	if moving_item:
		draw_rect(Rect2(cursor+Vector2(7,7),Vector2(156,44)),INK)
		glyph(drag_item,cursor+Vector2(32,29),GOLD)
		line(cursor.x+57,cursor.y+35,inv.ITEMS[drag_item][0],TEXT,15)

var plans=preload("res://blueprints.gd").new()
var plan="camp"

func catalogue():
	var b=game.builder
	draw_rect(Rect2(24,22,1232,674),INK)
	line(58,72,"Budowa osady",TEXT,32)
	line(58,109,"Drewno przy sobie   %d     /     Schowek   %d"%[game.wood,game.stash],MINT,17)
	button(1074,42,150,"Zamknij   Esc",game.command.bind(KEY_ESCAPE))
	line(550,82,"Dostępne drewno   %d"%b.available(),GOLD,21)
	line(550,114,"Najedź na projekt, żeby obejrzeć model. Kliknij, żeby ustawić.",MUTED,16)
	draw_rect(Rect2(55,152,456,322),Color("162b30"))
	for i in 15:
		draw_line(Vector2(55+32*i,152),Vector2(55+32*i,474),CARD)
	for i in 11:
		draw_line(Vector2(55,153+32*i),Vector2(511,153+32*i),CARD)
	var ids=["floor","camp","wall","panel","window","door","roof","chest","bed","field","pen","smokehouse","well","lamp","remove"]
	for i in ids.size():
		var id=ids[i]
		var row=b.LIST[id]
		var x=550+(i%3)*229
		var y=163+floori(i/3.0)*90
		var rect=Rect2(x,y,217,79)
		if rect.has_point(get_local_mouse_position()): plan=id
		var built=game.base!=null if id=="camp" else game.buildings.has(id)
		var enough=b.available()>=row[1]
		var locked=not game.base and id!="camp"
		var color=MUTED if built or locked else (MINT if enough else GOLD)
		tile(x,y,217,79,choose_building.bind(id),plan==id)
		draw_rect(Rect2(x,y+15,4,48),color)
		line(x+16,y+31,row[0],TEXT,19)
		var cost="Zbudowano" if built else ("Wymaga obozu" if locked else ("Zwrot do schowka" if id=="remove" else "%d drewna"%row[1]))
		line(x+16,y+60,cost,color,15)
	plans.show_part(plan)
	draw_texture_rect(plans.get_texture(),Rect2(78,154,410,318),false)
	line(59,522,b.LIST[plan][0],GOLD,25)
	line(59,555,b.HELP[plan],TEXT,18)
	var missing=b.LIST[plan][1]-b.available()
	line(59,594,"Brakuje %d drewna"%missing if missing>0 else ("Dostęp do schowka" if game.near_storage() else "Korzystasz z plecaka"),MUTED,16)
	draw_line(Vector2(58,626),Vector2(1221,626),CARD,2)
	line(58,663,note if note else "Kółko   Zasięg       R   Obrót       Shift + LPM   Buduj serię       B   Wróć do projektów       PPM   Anuluj",MINT,16)

func sort_toggle():
	sort_mass=not sort_mass

func pile_toggle():
	pile=not pile

func store_materials():
	if not game.near_storage():
		note="Podejdź do skrzyni lub namiotu."
		return
	var n=0
	for k in ["wood","scrap","cloth"]:
		n+=inv.count(k)
		inv.transfer(game,k,true,true)
	note="Odłożono materiały • %d szt."%n
	game.save_game()

func finish_drag():
	if inv.count(drag_item)<1: return
	if tab==0 and Rect2(746,519,488,86).has_point(cursor):
		if drag_item not in inv.QUICK:
			note="Na pasek możesz przenieść żywność, wodę, leki lub filtr."
			return
		var index=floori((cursor.x-746)/122)
		var prev=inv.shortcuts.find(drag_item)
		if prev>=0: inv.shortcuts[prev]=inv.shortcuts[index]
		inv.shortcuts[index]=drag_item
		note="Skrót %d • %s"%[index+1,inv.ITEMS[drag_item][0]]
		game.save_game()
	elif Rect2(30,104,266,405).has_point(cursor) or Rect2(330,528,380,88).has_point(cursor):
		if drag_item not in inv.GEAR or inv.equipped.has(drag_item):
			note="Przeciągnij sprzęt, którego jeszcze nie nosisz."
			return
		action("use",drag_item)
