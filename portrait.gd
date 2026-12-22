extends SubViewport
const Art=preload("res://art.gd")
var model
var tool
var gun

func _ready():
	size=Vector2i(516,784)
	own_world_3d=true
	transparent_bg=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	var camera=Camera3D.new()
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.16
	camera.position=Vector3(0,1.14,4)
	camera.look_at(Vector3(0,.94,0))
	camera.current=true
	for i in [0,1]:
		var light=DirectionalLight3D.new()
		add_child(light)
		light.rotation_degrees=Vector3(-32,-32 if i==0 else 144,0)
		light.light_energy=1.65 if i==0 else 2.2
		light.light_color=Color("ffebd4") if i==0 else Color("96dcd5")
	var stage=Node3D.new()
	add_child(stage)
	model=Art.person(stage,"ffb43e")
	model.rotation.y=PI-.36
	model.get_node("Right").rotation.x=.55
	model.get_node("Right").rotation.z=.15
	model.get_node("Left").rotation.z=-.15
	tool=Art.hatchet(model.get_node("Right"))
	gun=Art.pistol(model.get_node("Right"))
	tool.position=Vector3(0,-.58,-.16)
	gun.position=tool.position
	gun.rotation.x=-.64
	tool.rotation.x=-1.52

func refresh(g):
	Art.outfit(model,g)
	model.get_node("Left").visible=g.hero.get_node("Left").visible
	model.get_node("LegL").visible=not g.leg_lost
	tool.visible=not g.firing
	gun.visible=g.firing
	tool.scale=Vector3.ONE*(1.16 if g.inv.equipped.has("blade") else 1.0)
	render_target_update_mode=SubViewport.UPDATE_ONCE
