extends RefCounted

# One real day is one biological year. The world owns the last save timestamp.
const YEAR_SECONDS := 86400.0
const NAMES := ["Jan", "Ada", "Marek", "Iga", "Oskar", "Zofia", "Mikołaj", "Ewa"]
const HOUSES := ["Wilk", "Sokół", "Lis", "Kruk", "Ryś", "Bór"]
var data: Dictionary = {
	"house": 0, "generation": 1, "person": 0, "age": 20.0,
	"child": -1, "child_age": 0.0, "lineage": [],
	"lifetime": 0.0, "points": 0, "training": 0, "stride": 0,
	"meta": 0, "meta_stride": 0, "health": 0,
}

func tick(seconds: float):
	if seconds <= 0 or expired():
		return
	var lived := minf(seconds, (_limit() - data.age) * YEAR_SECONDS)
	data.age += lived / YEAR_SECONDS
	if data.child >= 0:
		data.child_age += lived / YEAR_SECONDS
	# Account rewards are based on cumulative time. Dying cannot reset a reward.
	var previous := float(data.lifetime)
	data.lifetime += lived
	data.meta += floori(data.lifetime / 300.0) - floori(previous / 300.0)
	data.points += floori(data.lifetime / 90.0) - floori(previous / 90.0)

func _limit() -> float:
	return 80.0 + 2.0 * data.health

func expired() -> bool:
	return data.age >= _limit() - 0.0000001

func speed_bonus() -> float:
	var bonus := 0.15 if data.generation > 1 else 0.0
	return 1.0 + bonus + 0.03 * data.stride + 0.04 * data.meta_stride

func _name(id: int) -> String:
	return NAMES[id % NAMES.size()]

func act(key: int) -> String:
	if expired():
		return "Czas na zmianę pokolenia."
	match key:
		KEY_1, KEY_2:
			if data.age < 18:
				return "Wybór następcy po osiągnięciu pełnoletności."
			if data.child >= 0:
				return "Dziedzic jest już wybrany."
			data.child = int(data.person) + 1
			data.child_age = 18.0 if key == KEY_1 else 0.0
			return "Do rodziny dołącza %s." % _name(data.child)
		KEY_3:
			if data.points < 1 or data.stride >= 5:
				return "Brak punktów postaci lub osiągnięto poziom 5."
			data.stride += 1
			data.points -= 1
			return "Trening postaci daje +3% szybkości."
		KEY_4, KEY_5:
			var perk := "meta_stride" if key == KEY_4 else "health"
			if data.meta < 1 or data[perk] >= 5:
				return "Brak punktów konta lub osiągnięto poziom 5."
			data[perk] += 1
			data.meta -= 1
			return "Ulepszenie konta działa na wszystkie postacie."
		KEY_6:
			if data.child < 0 or data.child_age >= 18:
				return "Nauka wymaga niepełnoletniego dziecka."
			if data.points < 1 or data.training >= 5:
				return "Potrzebujesz punktu postaci. Maksymalnie 5 lekcji."
			data.points -= 1
			data.training += 1
			return "Lekcja przyzna następcy dodatkowy punkt."
	return ""

func successor() -> String:
	var old := "%s (%d l.)" % [_name(data.person), int(data.age)]
	if data.child >= 0:
		data.lineage.append(old)
		if data.lineage.size() > 5:
			data.lineage.pop_front()
		data.age = data.child_age
		data.person = data.child
		data.generation += 1
		# Refund all spent character points, plus one extra for each lesson.
		data.points += data.stride + 2 * data.training
	else:
		data.house += 1
		data.lineage = []
		data.generation = 1
		data.age = 20.0
		data.person += 1
		data.points = 0
	data.child = -1
	data.child_age = 0.0
	data.stride = 0
	data.training = 0
	if data.generation == 1:
		return "Nowy ród. Punkty konta pozostają."
	if data.age < 18:
		# No world time skip. A guardian acts until the heir turns 18.
		return "Opiekun prowadzi ród do pełnoletności dziecka."
	return "Dziedzic przejmuje wszystkie punkty i premię rodu."

func panel() -> String:
	var heir := "brak"
	if data.child >= 0:
		heir = "%s • %.1f lat • lekcje %d/5" % [_name(data.child), data.child_age, data.training]
	var parent := "założyciel"
	if not data.lineage.is_empty():
		parent = data.lineage.back()
	var status := "dorosły"
	if data.age < 18:
		status = "działa opiekun"
	elif data.age >= 65:
		status = "choroba wieku starczego"
	return "\n".join([
		"RÓD %s %d    /    Pokolenie %d" % [HOUSES[int(data.house) % HOUSES.size()].to_upper(), int(data.house) + 1, data.generation],
		"%s • %.1f lat • %s • kres życia %d lat" % [_name(data.person), data.age, status, _limit()],
		"Poprzednik: %s    /    Dziedzictwo +%d%% ruchu" % [parent, 15 if data.generation > 1 else 0],
		"Następca: " + heir,
		"1  Przyjmij dorosłego dziedzica     2  Adoptuj niemowlę",
		"6  Nauka dziecka (+1 pkt po sukcesji, koszt 1 pkt postaci)",
		"Postać • %d pkt (+1 co 90 s)    /    Konto • %d pkt (+1 co 5 min)" % [data.points, data.meta],
		"3  Trening ruchu +3%% (%d/5)   •   1 pkt postaci" % data.stride,
		"4  Kondycja +4%% (%d/5)   •   1 pkt konta" % data.meta_stride,
		"5  Długowieczność +2 lata (%d/5)   •   1 pkt konta" % data.health,
		"Szybkość %d%%    /    1 rok życia = 24 h, także poza grą" % roundi(speed_bonus() * 100),
	])
