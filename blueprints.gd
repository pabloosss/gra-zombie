extends SubViewport
const A=preload("res://art.gd")
const S=preload("res://structures.gd")
const House=preload("res://housing.gd")
var subject
var key=""
var camera=Camera3D.new()

func _ready():
	size=Vector2i(820,636)
	own_world_3d=true
	transparent_bg=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.current=true
	for i in 2:
		var light=DirectionalLight3D.new()
		add_child(light)
		light.rotation_degrees=Vector3(-48,30 if i==0 else -138,0)
		light.light_energy=1.6 if i==0 else .76
		light.light_color=Color("ffe8be" if i==0 else "93dad7")

func show_part(id):
	if key==id: return
	key=id
	if subject:
		subject.hide()
		subject.queue_free()
	var stage=Node3D.new()
	add_child(stage)
	subject=stage
	var obj
	if id=="camp":
		obj=A.joint(stage,Vector3.ZERO,"Tent")
		A.camp(obj)
		for i in 2: obj.get_child(i).position.z=-1.6
	elif id in House.KITS: obj=House.kit_preview(stage,id)
	elif id in House.PARTS: obj=House.model(stage,id,true)
	elif id=="remove":
		obj=A.joint(stage,Vector3.ZERO,"Hammer")
		A.block(obj,Vector3.UP*.94,Vector3(.17,2,.17),"b17a44")
		A.block(obj,Vector3.UP*1.85,Vector3(1,.41,.42),"819295")
		obj.rotation.z=-.49
	else: obj=S.build(stage,id,Vector3.ZERO)
	var target=Vector3.UP*{"camp":.7,"field":.28,"floor":.06,"roof":2.65,"chest":.44,"bed":.32,"wall":.76,"pen":.32,"smokehouse":1.58}.get(id,1.18)
	camera.size={"cabin":5.3,"storehouse":5.3,"shelter":5.3,"camp":5.95,"chest":2.0,"bed":3.0,"lamp":3.1,"wall":2.9,"remove":3.0}.get(id,4.35)
	camera.position=target+Vector3(3.6,3.8,7.3)
	camera.look_at(target)
	render_target_update_mode=SubViewport.UPDATE_ONCE
