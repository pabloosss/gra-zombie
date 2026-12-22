extends RefCounted

## Merge a JSON save into data with overwrite=true. child/child_age/training
## always describe the selected heir, including for single-child legacy saves.
## Call tick(real_seconds) while alive, then check expired(). The world calls
## successor() once at respawn. KEY_9 transfers immediately on valid retirement.
const YEAR_SECONDS := 86400.0
const NAMES := ["Jan", "Ada", "Marek", "Iga", "Oskar", "Zofia", "Mikołaj", "Ewa"]
const HOUSES := ["Wilk", "Sokół", "Lis", "Kruk", "Ryś", "Bór"]
var data: Dictionary = {
	"house": 0, "generation": 1, "person": 0, "age": 20.0,
	"child": -1, "child_age": 0.0, "lineage": [],
	"lifetime": 0.0, "points": 0, "training": 0, "stride": 0,
	"meta": 0, "meta_stride": 0, "health": 0,
	"others": [], "last_id": 0, "history": [], "page": 0
}

func tick(seconds: float):
	if seconds <= 0 or expired():
		return
	var lived := minf(seconds, (_limit() - data.age) * YEAR_SECONDS)
	data.age += lived / YEAR_SECONDS
	if data.child >= 0:
		data.child_age += lived / YEAR_SECONDS
	for sibling in data.others:
		sibling.age += lived / YEAR_SECONDS
	var previous := float(data.lifetime)
	data.lifetime += lived
	data.meta += floori(data.lifetime / 300.0) - floori(previous / 300.0)
	data.points += floori(data.lifetime / 90.0) - floori(previous / 90.0)

func _limit() -> float:
	return 80.0 + 2.0 * data.health

func expired() -> bool:
	return data.age >= _limit() - 0.0000001

func _penalty() -> float:
	# Longevity postpones both frailty stages and the terminal illness.
	var years_left: float = _limit() - data.age
	if years_left <= 5: return 0.30
	if years_left <= 15: return 0.12
	return 0.0

func speed_bonus() -> float:
	var bonus := 0.15 if data.generation > 1 else 0.0
	return 1.0 + bonus + 0.03 * data.stride + 0.04 * data.meta_stride - _penalty()

func _name(id: int) -> String:
	return NAMES[id % NAMES.size()]

func _next_id() -> int:
	data.last_id = maxi(int(data.last_id), maxi(int(data.person), int(data.child))) + 1
	return int(data.last_id)

func _select(kid: Dictionary):
	data.child = int(kid.id)
	data.child_age = float(kid.age)
	data.training = int(kid.lessons)

func _selected() -> Dictionary:
	return {"id": data.child, "age": data.child_age, "lessons": data.training}

func act(key: int) -> String:
	if expired():
		return "Czas na zmianę pokolenia."
	match key:
		KEY_1, KEY_2:
			if data.age < 18:
				return "Wybór następcy po osiągnięciu pełnoletności."
			if data.others.size() >= 2:
				return "W rodzinie jest już troje dzieci."
			var kid := {"id": _next_id(), "age": 18.0 if key == KEY_1 else 0.0, "lessons": 0}
			if data.child < 0:
				_select(kid)
			else:
				data.others.append(kid)
			return "Do rodziny dołącza %s." % _name(kid.id)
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
		KEY_7:
			if data.others.is_empty():
				return "Potrzebujesz co najmniej dwojga dzieci."
			data.others.append(_selected())
			_select(data.others.pop_front())
			return "Nowy dziedzic rodu: " + _name(data.child)
		KEY_8:
			if data.lineage.is_empty():
				return "Kronika powstanie po pierwszej sukcesji."
			data.page = (int(data.page) + 1) % data.lineage.size()
			return "Kronika rodu"
		KEY_9:
			if data.age < 40 or data.child < 0 or data.child_age < 18:
				return "Wymagany wiek 40 lat i dorosły następca."
			return successor(true)
	return ""

func successor(retirement: bool = false) -> String:
	if data.child >= 0:
		var record := {"parent": data.person, "age": data.age, "heir": data.child,
			"generation": data.generation, "retired": retirement,
			"children": [_selected()] + data.others.duplicate(true)}
		data.history.append(record)
		var descendants: Array[String] = []
		for child in record.children:
			descendants.append(_name(child.id) + ("*" if child.id == data.child else ""))
			data.points += child.lessons
		data.lineage.append("G%d %s (%d l.) %s → %s" % [data.generation,
			_name(data.person), data.age, "emerytura" if retirement else "zgon",
			", ".join(descendants)])
		data.page = 0
		data.age = data.child_age
		data.person = data.child
		data.generation += 1
		# Return all spent points. Only the appointed heir gets lesson bonuses.
		data.points += data.stride + data.training
	else:
		data.house += 1
		data.lineage = []
		data.history = []
		data.page = 0
		data.generation = 1
		data.age = 20.0
		data.person = _next_id()
		data.points = 0
	data.child = -1
	data.child_age = 0.0
	data.others = []
	data.stride = 0
	data.training = 0
	if data.generation == 1:
		return "Nowy ród. Punkty konta pozostają."
	if data.age < 18:
		return "Opiekun prowadzi ród do pełnoletności dziecka."
	return "Dziedzic przejmuje wszystkie punkty i premię rodu."

func panel() -> String:
	var heirs: Array[String] = []
	if data.child >= 0:
		for kid in [_selected()] + data.others:
			heirs.append("%s%s %.1f l." % ["*" if kid.id == data.child else "", _name(kid.id), kid.age])
	var record := "brak poprzedników"
	if not data.lineage.is_empty():
		record = data.lineage[-1 - int(data.page)]
	var status := "dorosły"
	if data.age < 18: status = "działa opiekun"
	elif _penalty() >= 0.30: status = "niewydolność serca (-30%)"
	elif _penalty() > 0: status = "choroba stawów (-12%)"
	return "\n".join([
		"RÓD %s %d    /    Pokolenie %d    /    Dziedzictwo +%d%% ruchu" % [HOUSES[int(data.house) % HOUSES.size()].to_upper(), int(data.house) + 1, data.generation, 15 if data.generation > 1 else 0],
		"%s • %.1f lat • %s • kres życia %d lat" % [_name(data.person), data.age, status, _limit()],
		"Dzieci (*dziedzic)    " + ("   ".join(heirs) if heirs else "brak"),
		"1  Przyjmij dorosłego   2  Adoptuj niemowlę   7  Zmień następcę",
		"6  Nauka dziedzica (%d/5) • 1 pkt postaci, +1 pkt po sukcesji" % data.training,
		"9  Oddaj władzę dorosłemu dziedzicowi po 40. roku życia",
		"8  Kronika  /  " + record,
		"Postać • %d pkt (+1 co 90 s)    /    Konto • %d pkt (+1 co 5 min)" % [data.points, data.meta],
		"3  Trening ruchu +3%% (%d/5)   •   1 pkt postaci" % data.stride,
		"4  Kondycja +4%% (%d/5)   •   1 pkt konta" % data.meta_stride,
		"5  Długowieczność (%d/5)   •   opóźnia choroby i zgon o 2 lata" % data.health,
		"Szybkość %d%%    /    1 rok życia = 24 h, także poza grą" % roundi(speed_bonus() * 100),
	])
