extends RefCounted
const NAMES=["P8","Ryś 15","Kruk 6"]
const CAP=[8,15,6]
const RANGE=[32.0,23.0,32.0]
const DELAY=[.48,.29,.68]
const LENGTH=[1.0,.8,1.42]
var g
var data={"active":0,"spare":{}}

func index():
	return int(data.active)

func style(model,i):
	model.scale=Vector3(1,1.16 if i==1 else 1.0,LENGTH[i])
	if not model.has_node("Extension"):
		var a=preload("res://art.gd")
		a.block(model,Vector3(0,-.116,0),Vector3(.06,.085,.081),"384656").name="Extension"
		a.block(model,Vector3(0,.037,-.09),Vector3(.079,.067,.088),"a97a40").name="Cylinder"
	model.get_node("Extension").visible=i==1
	model.get_node("Cylinder").visible=i==2

func refresh():
	style(g.gun,index())
	style(g.gun_tpp,index())

func acquire(i):
	if not g.sidearm:
		g.magazine=int(data.spare.get(str(i),0))
		data.spare.erase(str(i))
		data.active=i
		g.sidearm=true
		refresh()
	elif index()!=i and not data.spare.has(str(i)):
		data.spare[str(i)]=0

func cycle():
	for offset in range(1,4):
		var next=(index()+offset)%3
		var key=str(next)
		if not data.spare.has(key): continue
		if g.sidearm: data.spare[str(index())]=g.magazine
		g.magazine=int(data.spare[key])
		data.spare.erase(key)
		data.active=next
		g.sidearm=true
		g.firing=true
		refresh()
		g.notify("%s • %d / %d • R przeładuj"%[NAMES[next],g.magazine,CAP[next]])
		return
	g.notify("Szukaj broni • POL, Arsenał, Strażnica")
