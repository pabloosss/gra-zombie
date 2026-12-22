extends RefCounted
const Art=preload("res://art.gd")

static func build(root:Node3D,kind:String,p:Vector3):
	var unit=Node3D.new()
	root.add_child(unit)
	unit.position=p
	match kind:
		"field":
			Art.block(unit,Vector3.UP*.06,Vector3(3,.1,3),"735137")
			for i in 5:
				for j in 5:
					Art.block(unit,Vector3(i*.55-1.1,.3,j*.55-1.1),Vector3(.32,.44,.32),"bcc850",true)
		"pen":
			for i in [-1,1]:
				Art.block(unit,Vector3(i*1.5,.48,0),Vector3(.12,.45,3),"ae8454")
				Art.block(unit,Vector3(0,.48,i*1.5),Vector3(3,.45,.12),"ae8454")
				Art.block(unit,Vector3(i*.65,.22,.1),Vector3(.45,.4,.5),"fff3da")
				Art.block(unit,Vector3(i*.65,.47,-.15),Vector3(.19,.28,.21),"e66739")
		"smokehouse":
			Art.block(unit,Vector3.UP*1.1,Vector3(2,2.2,2),"8f4936")
			Art.block(unit,Vector3.UP*2.35,Vector3(2.4,.33,2.4),"384251")
			Art.block(unit,Vector3(.63,2.7,.3),Vector3(.4,1.4,.4),"4d4342")
			Art.block(unit,Vector3(0,.8,1.02),Vector3(.9,1.6,.1),"483635")
		"wall":
			for i in range(-2,3):
				Art.block(unit,Vector3(i*.45,.68,0),Vector3(.42,1.36,.42),"79482e")
				Art.block(unit,Vector3(i*.45,1.51,0),Vector3(.45,.3,.45),"dbab6d",true)
	return unit
