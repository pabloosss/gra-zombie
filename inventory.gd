extends RefCounted

# Label, mass in grams, effect. Each kind has a fixed stack position.
const ITEMS={
	"wood":["Drewno",1000,"Materiał na obóz i palisady."],
	"scrap":["Złom",450,"Metal z wraków. Potrzebny do ulepszeń."],
	"cloth":["Tkanina",120,"Materiał na bandaże, torby i odzież."],
	"water":["Woda",500,"Przywraca 60 pkt nawodnienia."],
	"food":["Racja",350,"Przywraca 65 pkt sytości."],
	"bandage":["Bandaż",80,"Tamuje krwawienie i przywraca 25 HP."],
	"kit":["Apteczka",400,"Tamuje krwawienie i przywraca 70 HP."],
	"pack":["Plecak",1000,"Po założeniu zwiększa udźwig o 12 kg."],
	"vest":["Kamizelka",2200,"Zmniejsza stratę HP po ugryzieniu o 12."],
	"boots":["Buty",800,"Sprint zużywa o 40% mniej kondycji."],
	"blade":["Ostrze",500,"Wzmocniona siekiera zadaje 2 obrażenia."],
	"filter":["Filtr",250,"Nad brzegiem zbiera 2 wody. Jednorazowy."],
	"can":["Konserwa",400,"Przywraca 100 pkt sytości."],
	"saw":["Piła",700,"Narzędzie do amputacji. N otwiera kartę zdrowia."]
}
const GEAR=["pack","vest","boots","blade"]
const RECIPES={
	"bandage":{"cloth":1},
	"kit":{"bandage":2,"cloth":1},
	"pack":{"cloth":3,"scrap":1},
	"vest":{"cloth":2,"scrap":4},
	"boots":{"cloth":2,"scrap":1},
	"blade":{"wood":2,"scrap":3},
	"filter":{"cloth":1,"scrap":1},
	"saw":{"wood":1,"scrap":2}
}
const PRICE={"water":4,"food":12,"cloth":5,"scrap":6,"kit":22,"saw":8}
var bag={"water":2,"bandage":2,"food":1}
var equipped={}
var chest={}
var bleeding=false

func count(id):
	return int(bag.get(id,0))

func mass(items):
	var total=0
	for k in items: total+=int(items[k])*ITEMS[k][1]
	return total

func capacity():
	return 24000 if equipped.has("pack") else 12000

func receive(items):
	if mass(bag)+mass(items)>capacity(): return false
	for k in items: bag[k]=count(k)+items[k]
	return true

func craft(id):
	var next=bag.duplicate()
	for k in RECIPES[id]:
		var need=RECIPES[id][k]
		if count(k)<need: return "Brakuje materiału • "+ITEMS[k][0]
		next[k]-=need
	next[id]=count(id)+1
	if mass(next)>capacity(): return "Przekroczony udźwig"
	bag=next
	return "Wykonano • "+ITEMS[id][0]

func wear(id):
	if equipped.has(id):
		var limit=12000 if id=="pack" else capacity()
		if mass(bag)+ITEMS[id][1]>limit: return "Najpierw odłóż część ładunku"
		equipped.erase(id)
		bag[id]=count(id)+1
		return "Zdjęto • "+ITEMS[id][0]
	if count(id)<1: return "Najpierw wykonaj ten przedmiot"
	bag[id]-=1
	equipped[id]=true
	return "Założono • "+ITEMS[id][0]

func use(g,id):
	if id in GEAR: return wear(id)
	if count(id)<1: return "Brak przedmiotu w plecaku"
	match id:
		"water":
			if g.thirst>=100: return "Nie chce Ci się pić"
			g.thirst=minf(100,g.thirst+60)
		"can","food":
			if g.hunger>=100: return "Nie czujesz głodu"
			g.hunger=minf(100,g.hunger+(100 if id=="can" else 65))
		"bandage","kit":
			if g.hp>=100 and not bleeding: return "Nie masz ran"
			g.hp=minf(100,g.hp+(70 if id=="kit" else 25))
			bleeding=false
		"filter":
			if maxf(absf(g.hero.position.x),absf(g.hero.position.z))<23: return "Podejdź do brzegu na skraju mapy"
			if mass(bag)+750>capacity(): return "Za ciężko"
			bag.water=count("water")+2
		_: return "Materiał do wytwarzania"
	bag[id]-=1
	return "Użyto • "+ITEMS[id][0]

func stored(g,id):
	if id in ["wood","food"]: return int(g.economy.data[id])
	return int(chest.get(id,0))

func transfer(g,id,deposit,all=false):
	if not g.near_base(): return "Podejdź do namiotu"
	var n=stored(g,id)
	var amount=count(id) if deposit else n
	if not all: amount=mini(amount,1)
	if amount<=0: return "Brak przedmiotu"
	if deposit:
		if id=="food" and n+amount>40: return "Magazyn mieści 40 racji"
		bag[id]-=amount
		n+=amount
	else:
		if not receive({id:amount}): return "Za ciężko. Pobierz mniej sztuk"
		n-=amount
	if id in ["wood","food"]: g.economy.data[id]=n
	else: chest[id]=n
	return ("Odłożono " if deposit else "Pobrano ")+str(amount)+" × "+ITEMS[id][0]

func buy(g,id):
	if not g.can_trade(): return "Wejdź do sklepu SKL lub podejdź do obozu"
	if g.economy.data.caps<PRICE[id]: return "Brakuje kapsli"
	if not receive({id:1}): return "Przekroczony udźwig"
	g.economy.data.caps-=PRICE[id]
	g.economy.data.budget=mini(100,g.economy.data.budget+PRICE[id])
	return "Kupiono • "+ITEMS[id][0]

func serialize():
	return {"bag":bag,"gear":equipped,"chest":chest,"bleeding":bleeding}

func restore(data):
	bag=data.bag
	equipped=data.gear
	chest=data.chest
	bleeding=data.bleeding

const OFFERS={"wood":1,"scrap":3,"cloth":2,"water":2,"food":10,"bandage":3,"kit":12,"pack":7,"vest":10,"boots":5,"blade":6,"filter":3,"saw":4,"can":19}

func sell(g,id):
	if not g.can_trade(): return "Wejdź do sklepu SKL lub podejdź do obozu"
	if count(id)<1: return "Nie masz tego przedmiotu"
	var price=OFFERS[id]
	if g.economy.data.budget<price: return "Kupiec nie ma tylu kapsli"
	bag[id]-=1
	g.economy.data.budget-=price
	g.economy.data.caps+=price
	return "Sprzedano • %s   +%d kapsli"%[ITEMS[id][0],price]
