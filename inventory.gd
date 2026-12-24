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
var shortcuts=["water","food","bandage","kit"]
const QUICK=["water","food","can","bandage","kit","filter"]
var drops=[]
var models=[]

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

func ingredients(id,g):
	for k in RECIPES[id]:
		if count(k)+(stored(g,k) if g.near_storage() else 0)<RECIPES[id][k]: return false
	return true

func craft(id,g=null):
	var next=bag.duplicate()
	var take={}
	for k in RECIPES[id]:
		var need=RECIPES[id][k]
		var missing=maxi(0,need-count(k))
		if missing>0:
			if not g or not g.near_storage() or stored(g,k)<missing: return "Brakuje materiału • "+ITEMS[k][0]
			take[k]=missing
		next[k]=count(k)-need+missing
	next[id]=count(id)+1
	if mass(next)>capacity(): return "Przekroczony udźwig"
	for k in take:
		if k=="wood": g.stash-=take[k]
		else: chest[k]-=take[k]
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
			if maxf(absf(g.hero.position.x),absf(g.hero.position.z))<49: return "Podejdź do brzegu na skraju mapy"
			if mass(bag)+750>capacity(): return "Za ciężko"
			bag.water=count("water")+2
		_: return "Materiał do wytwarzania"
	bag[id]-=1
	return "Użyto • "+ITEMS[id][0]

func stored(g,id):
	if id in ["wood","food"]: return int(g.economy.data[id])
	return int(chest.get(id,0))

func transfer(g,id,deposit,all=false):
	if not g.near_storage(): return "Podejdź do namiotu lub skrzyni"
	var n=stored(g,id)
	var amount=count(id) if deposit else n
	if not all: amount=mini(amount,1)
	elif not deposit and amount>0:
		amount=mini(amount,floori((capacity()-mass(bag))/float(ITEMS[id][1])))
		if amount<=0: return "Za ciężko"
	elif deposit and id=="food": amount=mini(amount,40-n)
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
	return {"slots":shortcuts,"drops":drops,"bag":bag,"gear":equipped,"chest":chest,"bleeding":bleeding}

func restore(data):
	shortcuts=data.get("slots",shortcuts)
	drops=data.get("drops",[])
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

func rebuild_drops(g):
	const Art=preload("res://art.gd")
	for m in models: m.queue_free()
	models.clear()
	for row in drops:
		var obj=Art.joint(g,Vector3(row[2],0,row[3]),"Satchel")
		Art.block(obj,Vector3.UP*.17,Vector3(.51,.32,.39),"906543")
		for x in [-.15,.15]: Art.block(obj,Vector3(x,.175,0),Vector3(.049,.34,.41),"e2c481")
		models.append(obj)

func drop(g,id,all):
	if count(id)<1: return "Brak przedmiotu"
	var n=count(id) if all else 1
	var p=g.hero.position-g.hero.basis.z*.95
	if not g.clear_path(g.hero.position,p) or maxf(absf(p.x),absf(p.z))>50: p=g.hero.position
	var merged=false
	for i in drops.size():
		if drops[i][0]==id and models[i].position.distance_to(p)<.7:
			drops[i][1]+=n
			merged=true
			break
	if not merged:
		if drops.size()>=60: return "Podnieś wcześniej upuszczone przedmioty"
		drops.append([id,n,p.x,p.z])
		rebuild_drops(g)
	bag[id]-=n
	return "Na ziemi • %s ×%d    /    E  Podnieś"%[ITEMS[id][0],n]

func near_drop(g):
	var dist=2.0
	var found=-1
	for i in models.size():
		var p=models[i].position
		if p.distance_to(g.hero.position)<dist and g.clear_path(g.hero.position,p):
			found=i
			dist=p.distance_to(g.hero.position)
	return found

func pickup(g):
	var i=near_drop(g)
	if i<0: return ""
	var row=drops[i]
	var id=row[0]
	var n=mini(row[1],floori((capacity()-mass(bag))/float(ITEMS[id][1])))
	if n<=0 or not receive({id:n}): return "Za ciężko • zwolnij miejsce"
	row[1]-=n
	if row[1]<=0:
		drops.remove_at(i)
		models.pop_at(i).queue_free()
	return "+%d × %s"%[n,ITEMS[id][0]]
