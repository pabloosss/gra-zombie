extends RefCounted

# Outlying production plots are ledger entries. Stock stays at the plot
# until a delivery leaves or metal is transferred to the shared chest.
const CYCLE := 20.0
const PLOTS := {
	KEY_1: ["mine", "Kopalnia", 4, 4],
	KEY_2: ["forge", "Huta", 5, 5],
	KEY_3: ["depot", "Skład", 6, 6]
}
var g
var data: Dictionary = {
	"sites": {}, "cans": false, "packer": false, "packed": 0, "mine": false, "forge": false, "depot": false,
	"miner": false, "smith": false, "contract": false, "meals": false,
	"ore": 0, "metal": 0, "condition": 30, "time": 0.0,
	"order": "", "eta": 0, "delivered": 0, "market": 120
}

func setup(world) -> void:
	g = world

func region() -> String:
	if not g.base: return "Wybierz teren"
	var p: Vector3 = g.base.position
	if p.z < -8: return "Północ • +1 rudy na cykl"
	if maxf(absf(p.x), absf(p.z)) >= 19: return "Brzeg • huta bez opału"
	return "Dolina • +1 zboża z pola na cykl"

func act(key: int) -> String:
	if not g.base: return "Najpierw rozbij obóz."
	var stock: Dictionary = g.economy.data
	if PLOTS.has(key):
		var spec: Array = PLOTS[key]
		if data[spec[0]]: return "Ta działka już pracuje dla rodu."
		if stock.wood < spec[2] or stock.caps < spec[3]:
			return "Potrzebujesz %d drewna w schowku i %d kapsli." % [spec[2], spec[3]]
		if not g.village.place_plot(spec[0]): return "Brak wolnego terenu."
		stock.wood -= spec[2]
		stock.caps -= spec[3]
		data[spec[0]] = true
		return "Działka z zakładem kupiona • " + spec[1]
	match key:
		KEY_C:
			if not data.cans:
				if stock.wood<5 or stock.caps<5: return "Potrzebujesz 5 drewna w schowku i 5 kapsli."
				if not g.village.place_plot("cans"): return "Brak miejsca."
				stock.wood-=5
				stock.caps-=5
				data.cans=true
				return "Zakład konserw gotowy."
			data.packer=not data.packer
			return g.village.JOBS.cans[0]+" produkuje konserwy." if data.packer else "Wstrzymano pakowanie."
		KEY_R: return pack_can(false)
		KEY_M:
			if not data.mine or data.condition<1 or data.ore>=20: return "Sprawdź kopalnię, stan i zapas rudy."
			data.ore+=1
			data.condition-=1
			return "Wydobyto 1 rudę."
		KEY_H:
			if not data.forge or data.condition<1 or data.ore<2 or data.metal>=20 or stock.wood<_fuel(): return "Sprawdź hutę, rudę, opał i stan maszyn."
			data.ore-=2
			data.metal+=1
			stock.wood-=_fuel()
			data.condition-=1
			return "Wytopiono 1 metal."
		KEY_4:
			if not data.mine: return "Kup działkę z kopalnią."
			data.miner = not data.miner
			return g.village.JOBS.mine[0]+" wydobywa rudę." if data.miner else "Kopalnia zatrzymana."
		KEY_5:
			if not data.forge: return "Kup działkę z hutą."
			data.smith = not data.smith
			return g.village.JOBS.forge[0]+" wytapia metal." if data.smith else "Huta zatrzymana."
		KEY_6:
			if data.condition >= 30: return "Maszyny są sprawne."
			if g.inv.chest.get("scrap", 0) < 1:
				return "Wymagany 1 złom w schowku. Odbierz metal klawiszem 9."
			g.inv.chest.scrap -= 1
			data.condition = 30
			return "Serwis zakończony."
		KEY_7:
			data.meals = not data.meals
			return "Kolejny ładunek • " + _product()
		KEY_8:
			if not data.depot: return "Kup działkę ze składem."
			data.contract = not data.contract
			return "Kontrakt aktywny." if data.contract else "Wstrzymano kolejne dostawy."
		KEY_9:
			if data.metal < 1: return "Brak metalu w hucie."
			data.metal -= 1
			g.inv.chest.scrap = int(g.inv.chest.get("scrap", 0)) + 1
			return "Do schowka dodano 1 złom do rzemiosła."
	return ""

func can_reason():
	if not data.cans: return "Brak zakładu"
	if data.metal<1: return "Brak metalu"
	if g.economy.data.food<1: return "Brak racji"
	if g.inv.chest.get("can",0)>=40: return "Pełny magazyn"
	if data.packer and g.economy.data.caps<1: return "Brak wypłaty"
	return ""

func pack_can(auto):
	var reason=can_reason()
	if reason!="": return reason
	if auto:
		g.economy.data.caps-=1
		g.community.pay("cans",1)
	data.metal-=1
	g.economy.data.food-=1
	g.inv.chest["can"]=int(g.inv.chest.get("can",0))+1
	data.packed+=1
	return "Konserwa trafiła do schowka."

func _product() -> String:
	return "racje" if data.meals else "metal"

func _fuel() -> int:
	var p: Vector3 = g.base.position
	return 0 if p.z >= -8 and maxf(absf(p.x), absf(p.z)) >= 19 else 1

func tick(dt: float, live=false) -> void:
	if not g.base or dt <= 0 or not is_finite(dt): return
	var total := float(data.time) + minf(dt, 86400.0)
	data.time = fmod(total, CYCLE)
	for i in range(floori(total / CYCLE)):
		if live: data.market = mini(120, int(data.market) + 2)
		else: _cycle(g.economy.data)

func _cycle(s: Dictionary) -> void:
	for id in ["mine","forge","cans"]: perform(id,s)
	data.market = mini(120, int(data.market) + 2)
	if data.eta == 1: complete(s)
	elif data.eta > 1: data.eta -= 1
	dispatch(s)

func perform(id,s):
	var north: bool = g.base.position.z < -8
	if id=="mine" and data.miner and data.mine and data.condition > 0 and data.ore < 20 and s.caps >= 1:
		data.ore = mini(20, int(data.ore) + (3 if north else 2))
		data.condition -= 1
		s.caps -= 1
		g.community.pay("mine",1)
	if id=="forge" and data.smith and data.forge and data.condition > 0 and data.ore >= 2 and data.metal < 20 and s.caps >= 1 and s.wood >= _fuel():
		data.ore -= 2
		data.metal += 1
		data.condition -= 1
		s.wood -= _fuel()
		s.caps -= 1
		g.community.pay("forge",1)
	if id=="cans" and data.packer: pack_can(true)

func complete(s):
	if data.eta<=0: return
	s.caps += 30 if data.order == "racje" else 15
	data.delivered += 1
	g.community.service("depot",2)
	data.order = ""
	data.eta = 0

func dispatch(s):
	if data.eta > 0 or not data.contract or not data.depot: return
	var price := 30 if data.meals else 15
	if data.market < price: return
	if data.meals:
		if s.food < 5: return
		s.food -= 3
	else:
		if data.metal < 3: return
		data.metal -= 3
	data.market -= price
	data.order = _product()
	data.eta = 3

func panel() -> String:
	var s: Dictionary = g.economy.data
	var rows := PackedStringArray()
	rows.append("DZIAŁKI RODU   /   " + region())
	rows.append("Drewno %d   Kapsle %d   Racje %d   Złom %d   Cykl %d s" %
		[s.wood, s.caps, s.food, g.inv.chest.get("scrap", 0), ceili(CYCLE - data.time)])
	for k in PLOTS:
		var spec: Array = PLOTS[k]
		var status := "własna" if data[spec[0]] else "%d drewna + %d kapsli" % [spec[2], spec[3]]
		rows.append("%s   %s   /   %s" % [OS.get_keycode_string(k), spec[1], status])
	rows.append("4   Ola • kopalnia %s     5   Igor • huta %s     Płaca 1 / cykl pracy" %
		["ON" if data.miner else "OFF", "ON" if data.smith else "OFF"])
	rows.append("Ruda %d/20   Metal %d/20   Huta zużywa 2 rudy i %d drewna" % [data.ore, data.metal, _fuel()])
	rows.append("6   Serwis za 1 złom   /   Stan maszyn %d/30" % data.condition)
	rows.append("7   Towar • %s    8   Kontrakt • %s    Budżet kupca %d" %
		[_product(), "aktywny" if data.contract else "pauza", data.market])
	rows.append("Ładunek 3 szt. • 15 za metal lub 30 za racje. Zostają min. 2 racje.")
	rows.append("9   Przenieś 1 metal do schowka jako złom")
	var route = "oczekuje" if data.eta == 0 else data.order + " • w drodze"
	rows.append("Konwój do Brzegu • %s     Dostawy %d" % [route, data.delivered])
	return "\n".join(rows)
