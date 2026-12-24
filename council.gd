extends Control
const PAPER=Color("f1efda")
const SUB=Color("abc2bb")
const GOLD=Color("f5c27b")
const GREEN=Color("87d9b2")
const BASE=Color("142427")
const TILE=Color("213639")
var g
var hits=[]
var current=0

func sync():
	visible=g.modal in [KEY_S,KEY_R,KEY_T,KEY_G,KEY_O,KEY_P,KEY_U,KEY_Y,KEY_X]
	if not visible: return
	if current!=g.modal:
		current=g.modal
		hits.clear()
	queue_redraw()

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for pair in hits:
			if pair[0].has_point(event.position):
				accept_event()
				g.command(pair[1])
				sync()
				return

func txt(x,y,s,c=PAPER,size=16,width=-1):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,width,size,c)

func btn(x,y,w,s,key,on=false):
	var r=Rect2(x,y,w,42)
	draw_rect(r,Color("3c5654") if r.has_point(get_local_mouse_position()) else TILE)
	if on: draw_rect(Rect2(x,y,4,42),GREEN)
	txt(x+13,y+27,"Esc" if key==KEY_ESCAPE else OS.get_keycode_string(key),GOLD,15)
	txt(x+52,y+27,s,GREEN if on else PAPER,15,w-56)
	hits.append([r,key])

func face(x,y,color):
	var p=Vector2(x,y)
	draw_circle(p,30,Color("101c1d"))
	draw_arc(p,26,PI*.22,PI*.78,18,Color(color),12)
	draw_circle(p+Vector2.UP*4,14,Color("c39370"))
	draw_arc(p+Vector2.UP*5,12,PI,TAU,18,Color(color),9)
	draw_line(p+Vector2(-16,-9),p+Vector2(18,-9),Color(color),5)
	for dx in [-5,5]: draw_circle(p+Vector2(dx,-3),1.6,BASE)

func meter(x,y,w,f):
	draw_rect(Rect2(x,y,w,5),Color("354a48"))
	draw_rect(Rect2(x,y,w*clampf(f,0,1),5),GREEN)

func _draw():
	hits.clear()
	if not g: return
	draw_rect(Rect2(0,0,1280,720),Color("081416cc"))
	if current==KEY_S:
		g.community.draw(self)
		return
	if current==KEY_R:
		g.recruit.roster(self)
		return
	if current==KEY_T:
		g.talk.draw(self)
		return
	draw_rect(Rect2(64,46,1152,618),BASE)
	draw_rect(Rect2(64,46,1152,4),GOLD)
	var e=g.economy.data
	var d=g.settlement.data
	txt(98,97,{KEY_G:"Zagroda",KEY_O:"Działki przemysłowe",KEY_P:"Księga rodu",KEY_U:"Targ graczy",KEY_Y:"Twój obóz",KEY_X:"Pole uprawne"}.get(current,""),PAPER,29)
	txt(564,93,"SCHOWEK    %d drewna      /      %d racji      /      %d kapsli"%[e.wood,e.food,e.caps],GOLD)
	btn(1065,63,121,"Wróć",KEY_ESCAPE)
	draw_line(Vector2(98,118),Vector2(1182,118),TILE,2)
	if current==KEY_Y:
		campsite(e)
	elif current==KEY_X:
		cultivation(e)
	elif current==KEY_U:
		var n=g.net
		txt(98,152,n.status(),GREEN,18)
		btn(98,175,438,("Zamknij obóz" if n.opened else "Otwórz obóz dla graczy") if n.hosting() else ("Opuść obóz" if n.joined else "Dołącz do otwartego obozu"),KEY_1,n.opened)
		btn(552,175,622,"Zmień interes   /   "+n.SHOPS[n.offer][0],KEY_2,n.offer!=0)
		txt(98,246,"Sprzedaż ze schowka po stałej cenie. Wybierz Zamknięte, aby wstrzymać sprzedaż.",SUB)
		if n.offer:
			var row=n.SHOPS[n.offer]
			txt(98,279,"Twój towar   /   %s   ×%d    •    %d kapsli za sztukę"%[g.inv.ITEMS[row[1]][0],g.inv.stored(g,row[1]),row[2]],GOLD)
		elif n.opened: txt(98,279,"Obóz gospodarza    /    %d m    •    Mapa pod M"%g.hero.position.distance_to(n.camp_pos),GOLD)
		else: txt(98,279,"F7   Host     /     J   Połącz z IP ze schowka     /     F9   Wyjdź     •     poza panelem",GOLD)
		var ids=n.offers.keys()
		ids.sort()
		txt(98,327,"OFERTY INNYCH GRACZY    /    ZAKUP 1 SZTUKI PRZY NAMIOCIE LAN",SUB)
		if ids.is_empty(): txt(98,383,"Brak ofert. Sprzedawca musi mieć zapasy w schowku.",PAPER,19)
		for i in mini(7,ids.size()):
			var r=n.offers[ids[i]]
			var item=n.SHOPS[r[0]]
			btn(98+(i%2)*544,350+floori(i/2.0)*53,532,"%s    /    %s ×%d    •    %d kapsli"%[item[0],g.inv.ITEMS[item[1]][0],r[1],item[2]],KEY_3+i)
	elif current==KEY_P:
		family()
	elif current==KEY_G:
		txt(98,153,"OD POLA DO SPIŻARNI     /     Zamknij panel, żeby wznowić pracę osady",SUB)
		for i in 3:
			var id=["field","pen","smokehouse"][i]
			var row=g.village.JOBS[id]
			var x=98+i*364
			draw_rect(Rect2(x,178,348,192),Color("192e30"))
			face(x+48,227,row[1])
			txt(x+93,220,row[0],PAPER,21)
			txt(x+93,247,g.village.people[id].state if g.village.people.has(id) else "Brak stanowiska",SUB,15,243)
			txt(x+20,294,["Zboże","Mięso","Racje"][i]+"    %d / 40"%[e.crops,e.meat,e.food][i],GOLD,21)
			txt(x+20,328,["%d zboża z rzędu • wzrost 60 s"%g.economy.yield_size(),"1 zboże daje 1 mięso","1 mięso i 1 drewno dają 1 rację"][i],SUB)
			meter(x+20,348,304,[e.crops,e.meat,e.food][i]/40.0)
			var spec=g.economy.BUILDINGS[KEY_1+i]
			if not e[id]: btn(x,385,348,"%s  /  %d drewna"%[spec[1],spec[2]],KEY_1+i)
			elif id=="field": btn(x,385,348,g.village.JOBS.field[0]+"   /   "+("Przejmij uprawę" if e.farmer else "Przydziel do pola"),KEY_7,e.farmer)
			elif id=="pen": btn(x,385,348,g.village.JOBS.pen[0]+"   /   "+("Wstrzymaj" if e.keeper else "Przydziel do kurnika"),KEY_9,e.keeper)
			else: txt(x+16,413,spec[1]+"   /   zbudowano",GREEN)
		btn(98,446,348,"Wędź jedną rację",KEY_4)
		btn(462,446,348,g.village.JOBS.smokehouse[0]+"   /   "+("Zwolnij" if e.auto else "Zatrudnij za 2 kapsle"),KEY_5,e.auto)
		btn(826,446,348,"Sprzedaj rację za 10 kapsli",KEY_6)
		btn(98,509,348,g.village.JOBS.wood[0]+"   /   "+("Odpoczynek" if g.job else "Zbieraj drewno"),KEY_F,g.job)
		btn(462,509,348,"Uprawiaj pole",KEY_8)
		btn(826,509,348,"Przejdź do przemysłu",KEY_O)
		txt(98,578,g.economy._blocked() if g.economy._blocked()!="" else "Wędzarnia gotowa",SUB,14)
	elif current==KEY_O:
		txt(98,150,g.settlement.region(),GREEN,18)
		txt(655,150,"Ruda  %d     Metal  %d     Konserwy  %d     Stan  %d/30"%[d.ore,d.metal,g.inv.chest.get("can",0),d.condition],SUB)
		for i in 4:
			var id=["mine","forge","depot","cans"][i]
			var row=g.village.JOBS[id]
			var y=174+i*85
			face(135,y+29,row[1])
			txt(183,y+22,row[0]+"   /   "+row[2],PAPER,18)
			txt(183,y+48,["1 kapsel za cykl","2 rudy i %d drewna"%g.settlement._fuel(),"3 sztuki za 15 lub 30 kapsli","1 racja i 1 metal na puszkę"][i],SUB,14)
			if not d[id]:
				var price=[4,5,6,5][i]
				btn(474,y+8,394,["Kopalnia","Huta","Skład","Zakład konserw"][i]+"   /   %d drewna + %d kapsli"%[price,price],[KEY_1,KEY_2,KEY_3,KEY_C][i])
			else:
				var active=[d.miner,d.smith,d.contract,d.packer][i]
				btn(474,y+8,230,("Wstrzymaj" if active else "Uruchom")+" pracę",[KEY_4,KEY_5,KEY_8,KEY_C][i],active)
				btn(715,y+8,250,["Wydobądź ręcznie","Wytop ręcznie","Towar • "+g.settlement._product(),"Zapakuj ręcznie"][i],[KEY_M,KEY_H,KEY_7,KEY_R][i])
				txt(982,y+34,g.village.people[id].state if g.village.people.has(id) else "Gotowe",GOLD,14,200)
		btn(98,524,326,"Serwis za 1 złom",KEY_6)
		btn(436,524,322,"1 metal do schowka",KEY_9)
		txt(782,549,"Dostawy  %d   /   "%d.delivered+("w drodze" if d.eta>0 else "oczekiwanie"),SUB)
	draw_line(Vector2(98,585),Vector2(1182,585),TILE,2)
	txt(98,627,g.toast if g.ttl>0 else "Gra lokalna wstrzymana    /    Kliknij wybraną czynność lub użyj klawisza.",GOLD,17,1076)

func family():
	var f=g.family
	var d=f.data
	var lines=f.panel().split("\n")
	face(140,184,"ad7346")
	txt(190,166,lines[0],GOLD,18)
	txt(190,201,lines[1],PAPER,17)
	if d.child>=0:
		var kids=[f._selected()]+d.others
		draw_line(Vector2(140,217),Vector2(140,249),SUB,2)
		draw_line(Vector2(140,249),Vector2(140+kids.size()*346-230,249),SUB,2)
		for i in kids.size():
			var kid=kids[i]
			var x=100+346*i
			draw_line(Vector2(x+156,249),Vector2(x+156,267),SUB,2)
			draw_rect(Rect2(x,267,322,76),TILE)
			face(x+43,305,"408c83" if i==0 else "846955")
			txt(x+89,295,f._name(kid.id)+"    %.1f lat"%kid.age,PAPER,18)
			txt(x+89,323,("Dziedzic" if i==0 else "Dziecko")+"    /    Nauka %d/5"%kid.lessons,GREEN)
	else: txt(100,289,"Przyjmij dziecko do rodu, aby wyznaczyć następcę.",SUB,19)
	var titles=["Przyjmij dorosłego","Adoptuj niemowlę","Zmień dziedzica","Nauka dziedzica • 1 pkt","Oddaj władzę po 40. roku","Kronika • poprzedni wpis","Ruch +3%%  %d/5"%d.stride,"Kondycja +4%%  %d/5"%d.meta_stride,"Długowieczność +2 lata  %d/5"%d.health]
	for i in 9:
		btn(98+(i%3)*364,355+floori(i/3.0)*53,348,titles[i],[KEY_1,KEY_2,KEY_7,KEY_6,KEY_9,KEY_8,KEY_3,KEY_4,KEY_5][i])
	txt(98,536,lines[7],GOLD)
	txt(98,566,lines[6],SUB,15,1080)

func campsite(e):
	var names=["NAMIOT","OGNISKO","OSADA"]
	var buttons=[["Schowek rodu","Wytwarzanie","Handel"],["Usmaż mięso • 1 drewno","Zjedz rację • +65 sytości","Odpocznij • 1 racja"],["Ugotuj kaszę • 2 zboża","Buduj i rozbieraj","Zagroda i pracownicy"]]
	for i in 3:
		var x=98+i*364
		draw_rect(Rect2(x,147,348,139),Color("192e30"))
		var p=Vector2(x+174,208)
		if i==0:
			draw_colored_polygon(PackedVector2Array([p+Vector2(-66,26),p+Vector2(0,-54),p+Vector2(66,26)]),GOLD)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-22,26),p+Vector2(0,-28),p+Vector2(22,26)]),BASE)
		elif i==1:
			for n in [-1,1]:
				draw_line(p+Vector2(-37,18+n*6),p+Vector2(37,18-n*6),Color("b07a4d"),8)
			for n in 3:
				var pos=p+Vector2((n-1)*15,0)
				draw_colored_polygon(PackedVector2Array([pos+Vector2(-16,9),pos+Vector2(6,-31-(n%2)*23),pos+Vector2(16,9)]),Color("ed884a") if n!=1 else GOLD)
		else:
			for dx in [-42,42,0]:
				var pos=p+Vector2(dx,0 if dx else -14)
				draw_rect(Rect2(pos-Vector2(17,9),Vector2(34,36)),Color("a97446"))
				draw_colored_polygon(PackedVector2Array([pos+Vector2(-23,-9),pos+Vector2(0,-30),pos+Vector2(23,-9)]),GREEN)
				draw_rect(Rect2(pos+Vector2(-5,5),Vector2(10,22)),BASE)
		txt(x+120,271,names[i],GOLD,16)
		for j in 3: btn(x,306+j*57,348,buttons[i][j],KEY_1+i*3+j)
	btn(826,482,348,"Mieszkańcy i przydziały",KEY_R,true)
	btn(826,532,348,"Życie osady • finanse",KEY_S)
	txt(98,515,"Spiżarnia     •     %d zboża      %d mięsa      %d racji"%[e.crops,e.meat,e.food],PAPER,19)
	txt(98,557,"Zdrowie   %d / 100       Kondycja   %d / 100       Sytość   %d / 100       Woda   %d / 100"%[g.hp,g.stamina,g.hunger,g.thirst],SUB)

func cultivation(e):
	txt(98,160,"Zboże  %d / 40      •      Woda  %d przy sobie, %d w schowku"%[e.crops,g.inv.count("water"),g.inv.stored(g,"water")],PAPER,19)
	btn(814,130,360,g.village.JOBS.field[0]+"   /   "+("Przejmij uprawę" if e.farmer else "Przydziel do pola"),KEY_7,e.farmer)
	for i in 5:
		var stage=int(e.rows[i])
		var x=98+i*218
		draw_rect(Rect2(x,202,204,256),Color("192e30"))
		txt(x+18,236,"RZĄD   0%d"%(i+1),SUB,15)
		draw_rect(Rect2(x+17,257,170,113),Color("513829" if stage>=3 else "7d5439"))
		for j in 4:
			var p=Vector2(x+40+j*41,345)
			if stage>=1: draw_line(p+Vector2(0,14),p-Vector2(0,76),Color("3e3024"),15)
			if stage==2: draw_circle(p-Vector2(0,12),6,GOLD)
			if stage>=3:
				var top=p+Vector2.UP*(72 if stage==4 else 25+42*(1-e.growth[i]/60.0))
				draw_line(p,top,GREEN,4)
				for k in [-1,1]: draw_line(p-Vector2(0,10),p+Vector2(k*13,-24),GREEN,6)
				if stage==4: draw_circle(top,8,GOLD)
		txt(x+17,405,g.farm.STAGE[stage],GOLD if stage==4 else PAPER,19)
		if stage==3: meter(x+17,431,170,1-e.growth[i]/60.0)
		var action=g.farm.TASK[stage] if stage!=3 else "%d s"%ceili(e.growth[i])
		btn(x,470,204,action if not e.farmer else "Praca Mai",KEY_1+i,stage==4)
	txt(98,553,"Spulchnij ziemię, zasiej i podlej. Zamknij panel na 60 s. Nasiona się odnawiają. Zboże rośnie też poza grą.",SUB,16)
