extends RefCounted
const Art=preload("res://art.gd")

static func build(root:Node3D,kind:String,p:Vector3):
	var unit=Node3D.new()
	root.add_child(unit)
	unit.position=p
	match kind:
		"field":
			Art.block(unit,Vector3.UP*.06,Vector3(3,.1,3),"735137")
			var plants=Art.joint(unit,Vector3.UP*.1,"Plants")
			for i in 5:
				var x=i*.55-1.1
				Art.block(unit,Vector3(x,.13,0),Vector3(.4,.085,2.88),"563a2c").name="Soil"+str(i)
				var row=Art.joint(plants,Vector3.UP*.075,"Row"+str(i))
				for j in 5:
					var z=j*.55-1.1
					var h=.54+.12*sin(2*i+3*j)
					Art.block(row,Vector3(x,h*.5,z),Vector3(.054,h,.054),"8a9e3f")
					Art.oval(row,Vector3(x,h,z),Vector3(.144,.28,.132),"efc45a")
					for side in [-1,1]:
						Art.block(row,Vector3(x+.085*side,h*.52,z),Vector3(.075,.35,.1),"9cb447").rotation.z=-side*.64
			for i in [-1,1]:
				Art.block(unit,Vector3(i*1.48,.13,0),Vector3(.095,.22,3),"ac8049")
				Art.block(unit,Vector3(0,.13,i*1.48),Vector3(3,.22,.095),"ac8049")
		"pen":
			for i in [-1,1]:
				Art.block(unit,Vector3(i*1.5,.48,0),Vector3(.12,.45,3),"ae8454")
				Art.block(unit,Vector3(0,.48,i*1.5),Vector3(3,.45,.12),"ae8454")
				var bird=Art.joint(unit,Vector3(i*.65,0,.1),"Bird"+str(0 if i<0 else 1))
				Art.oval(bird,Vector3.UP*.28,Vector3(.43,.36,.56),"fff3da")
				Art.oval(bird,Vector3(0,.5,-.21),Vector3(.22,.26,.23),"faf0dc")
				Art.block(bird,Vector3(0,.64,-.21),Vector3(.05,.1,.14),"d44f31")
				Art.block(bird,Vector3(0,.49,-.35),Vector3(.11,.06,.12),"f19938")
				for x in [-.09,.09]: Art.block(bird,Vector3(x,.09,0),Vector3(.04,.18,.04),"f19938")
		"smokehouse":
			Art.block(unit,Vector3.UP*1.1,Vector3(2,2.2,2),"8f4936")
			Art.block(unit,Vector3.UP*2.35,Vector3(2.4,.33,2.4),"384251")
			Art.block(unit,Vector3(.63,2.7,.3),Vector3(.4,1.4,.4),"4d4342")
			Art.block(unit,Vector3(0,.8,1.02),Vector3(.9,1.6,.1),"483635")
			for x in [-.95,.95]: Art.block(unit,Vector3(x,1.1,1),Vector3(.12,2.2,.12),"56362b")
			for y in [.28,1.32]: Art.block(unit,Vector3(0,y,1.09),Vector3(.88,.09,.06),"1f2c2d")
			Art.block(unit,Vector3(0,1.81,1.05),Vector3(.87,.15,.1),"d47f3a")
		"mine","forge","depot","cans":
			var color={"mine":"866544","forge":"924638","depot":"477e7c","cans":"699453"}[kind]
			Art.block(unit,Vector3.UP*.08,Vector3(3.4,.15,3.2),"615649")
			Art.block(unit,Vector3(0,1.18,-1.3),Vector3(3,2.25,.18),color)
			for x in [-1.4,1.4]:
				Art.block(unit,Vector3(x,1.15,1.23),Vector3(.16,2.3,.16),"624830")
				Art.block(unit,Vector3(x,.61,0),Vector3(.16,1.1,2.55),color)
			Art.block(unit,Vector3(0,2.4,0),Vector3(3.44,.2,3.32),"37434b").rotation.x=.06
			for x in [-1.4,1.4]:
				Art.block(unit,Vector3(x,1.72,.87),Vector3(.1,1.07,.15),"bd925d").rotation.x=-.8
			for n in range(-3,4):
				Art.block(unit,Vector3(n*.49,2.52,0),Vector3(.049,.04,3.32),"485961").rotation.x=.06
			var label=Label3D.new()
			unit.add_child(label)
			label.text={"mine":"KOPALNIA","forge":"HUTA","depot":"SKŁAD","cans":"KONSERWY"}[kind]
			label.position=Vector3(0,2.08,1.69)
			label.pixel_size=.007
			label.font_size=32
			Art.block(unit,Vector3(0,2.08,1.61),Vector3(2.64,.42,.12),color)
			if kind=="mine":
				for i in 8: Art.oval(unit,Vector3(sin(i)*.78,.44,cos(i)*.67),Vector3(.87,.75,.9),"78787b" if i%2 else "454651")
			elif kind=="forge":
				Art.block(unit,Vector3(0,.89,0),Vector3(1.48,1.7,1.2),"624339")
				Art.block(unit,Vector3(0,.76,.62),Vector3(.88,.64,.05),"fd842e")
				Art.block(unit,Vector3(.63,2.3,.3),Vector3(.45,2.2,.45),"4d4342")
			elif kind=="depot":
				for i in 5:
					var pos=Vector3((i%3)*.84-.84,.48+.68*floori(i/3.0),.18)
					Art.block(unit,pos,Vector3(.8,.66,.85),"b4804b")
					Art.block(unit,pos+Vector3.BACK*.43,Vector3(.8,.12,.04),"66482e")
			else:
				Art.block(unit,Vector3.UP*.54,Vector3(2.2,.87,1.32),"57726b")
				for x in 6:
					Art.block(unit,Vector3(.32*x-.8,1.16,.41),Vector3(.24,.35,.24),"b6c4bd")
					Art.block(unit,Vector3(.32*x-.8,1.15,.41),Vector3(.25,.2,.25),"c15432")
		"wall":
			for i in range(-2,3):
				Art.block(unit,Vector3(i*.45,.68,0),Vector3(.42,1.36,.42),"79482e")
				Art.block(unit,Vector3(i*.45,1.51,0),Vector3(.45,.3,.45),"dbab6d",true)
	if kind in ["forge","smokehouse"]:
		var smoke=Art.joint(unit,Vector3(.63,3.42,.3),"Smoke")
		for i in 4: Art.oval(smoke,Vector3.ZERO,Vector3.ONE,"a19f90")
		smoke.hide()
	return unit
