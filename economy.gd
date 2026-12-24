extends RefCounted

# One production cycle, in real seconds. Stocks stay local to this camp.
const GROW=60.0
var world
const CYCLE := 20.0
const CAPACITY := 40
const PRICE := 10
const WAGE := 2
const BUILDINGS := {
	KEY_1: ["field", "Pole", 3],
	KEY_2: ["pen", "Kurnik", 4],
	KEY_3: ["smokehouse", "Wędzarnia", 6]
}

var data: Dictionary = {
	"rows":[0,0,0,0,0],"growth":[0.0,0.0,0.0,0.0,0.0],"farmer":false,"next_row":0,
	"rest_ready":0.0,"fire_ready":0.0,
	"wood": 0, "crops": 0, "meat": 0, "food": 0, "caps": 10,
	"field": false, "keeper":true, "pen": false, "smokehouse": false,
	"auto": false, "time": 0.0, "budget": 100
}

func yield_size():
	return 3 if world and world.base and world.base.position.z>=-8 and world.settlement._fuel()>0 else 2

func grow(seconds):
	if not data.field: return
	for i in 5:
		if data.rows[i]==3:
			data.growth[i]=maxf(0,data.growth[i]-seconds)
			if data.growth[i]<=0: data.rows[i]=4

func farm_cycle():
	if not data.field or not data.farmer: return
	var i=int(data.next_row)
	for j in 5:
		var index=(i+j)%5
		if data.rows[index]==4 and data.crops+yield_size()<=40:
			data.crops+=yield_size()
			data.rows[index]=0
			break
	for j in 5:
		var index=(i+j)%5
		if data.rows[index]<3:
			data.rows[index]=3
			data.growth[index]=GROW
			data.next_row=(index+1)%5
			break

func tick(seconds: float, live=false) -> void:
	if seconds <= 0.0 or not is_finite(seconds):
		return
	var first_step=CYCLE-data.time
	var total := float(data.time) + seconds
	data.time = fmod(total, CYCLE)
	# Once the warehouse fills or inputs run out the state cannot change
	# until another delivery or manual action. Bound long offline updates.
	for i in range(mini(floori(total / CYCLE), CAPACITY * 3)):
		data.budget = mini(100, int(data.budget) + 1)
		grow(first_step if i==0 else CYCLE)
		if live: continue
		farm_cycle()
		if data.keeper and data.pen and data.crops >= 1 and data.meat < CAPACITY:
			data.crops -= 1
			data.meat += 1
		if data.auto and _blocked().is_empty():
			data.caps -= WAGE
			if world: world.community.pay("smokehouse",WAGE)
			_smoke()
	grow(data.time if total>=CYCLE else seconds)

func _blocked() -> String:
	if not data.smokehouse:
		return "Brak wędzarni"
	if data.food >= CAPACITY:
		return "Magazyn racji pełny"
	if data.meat < 1:
		return "Brak mięsa"
	if data.wood < 1:
		return "Brak drewna"
	if data.auto and data.caps < WAGE:
		return "Brak kapsli na wypłatę"
	return ""

func _smoke() -> void:
	data.meat -= 1
	data.wood -= 1
	data.food += 1

func act(key: int) -> String:
	if BUILDINGS.has(key):
		var spec: Array = BUILDINGS[key]
		if data[spec[0]]:
			return "Ten budynek już stoi."
		if data.wood < spec[2]:
			return "Brakuje drewna w schowku (%d szt.)." % (spec[2] - data.wood)
		data.wood -= spec[2]
		data[spec[0]] = true
		return "Gotowe • " + spec[1]
	match key:
		KEY_9:
			if not data.pen: return "Najpierw postaw kurnik."
			data.keeper=not data.keeper
			return world.village.JOBS.pen[0]+" obsługuje kurnik." if data.keeper else "Praca w kurniku wstrzymana."
		KEY_4:
			if data.auto:
				return "Zwolnij stanowisko klawiszem 5."
			var problem := _blocked()
			if not problem.is_empty():
				return problem
			_smoke()
			return "Wędzona racja trafiła do magazynu."
		KEY_5:
			if not data.smokehouse:
				return "Najpierw postaw wędzarnię."
			data.auto = not data.auto
			return world.village.JOBS.smokehouse[0]+" obsługuje wędzarnię." if data.auto else "Stanowisko wolne."
		KEY_6:
			if data.food < 1:
				return "Brak racji na sprzedaż."
			if data.budget < PRICE:
				return "Kupiec czeka na wpływy."
			data.food -= 1
			data.caps += PRICE
			data.budget -= PRICE
			return "Sprzedano rację za %d kapsli." % PRICE
	return ""

func panel() -> String:
	var rows := PackedStringArray()
	rows.append("OSADA    /    Schowek  %d drewna     •     Kapsle  %d" % [data.wood, data.caps])
	rows.append("Zboże  %d     Mięso  %d     Racje  %d     •     Cykl za %d s" %
		[data.crops, data.meat, data.food, ceili(CYCLE - data.time)])
	for key in BUILDINGS:
		var spec: Array = BUILDINGS[key]
		var status := "gotowe" if data[spec[0]] else "%d drewna" % spec[2]
		rows.append("%s    %s    /    %s" % [OS.get_keycode_string(key), spec[1], status])
	rows.append("X przy polu • uprawa. Kurnik zamienia 1 zboże na mięso.")
	rows.append("4    Wędź ręcznie    /    1 mięso + 1 drewno → 1 racja")
	rows.append("5    Jan • 2 kapsle za rację    /    " + ("przydzielony" if data.auto else "wyłączony"))
	rows.append("6    Sprzedaj rację za %d kapsli    /    Kupiec ma %d" % [PRICE, data.budget])
	var reason := _blocked()
	if not reason.is_empty():
		rows.append("Postój    /    " + reason)
	return "\n".join(rows)
