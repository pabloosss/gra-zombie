extends Node
var clips=[]
var timer=0.0
var damage=0
var kill=false
var freeze=0.0

func _ready():
	var rng=RandomNumberGenerator.new()
	rng.seed=58
	for mode in 6:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var bytes=PackedByteArray()
		bytes.resize(15000)
		var smooth=0.0
		for i in 7500:
			var t=i/22050.0
			var noise=rng.randf_range(-1,1)
			smooth=lerpf(smooth,noise,.24)
			var sample=0.0
			match mode:
				0: sample=smooth*exp(-190*pow(t-.085,2))*.55
				1,2:
					sample=.52*sin(TAU*(145*t-182*t*t))*exp(-19*t)+noise*.42*exp(-65*t)
					if mode==2: sample+=smooth*.65*exp(-10*t)
				3: sample=(noise*.55+smooth*.55+sin(TAU*74*t)*.38)*exp(-17*t)
				4: sample=(.48*sin(TAU*305*t)+.3*sin(TAU*545*t)+.4*noise)*exp(-29*t)
				5: sample=(.5*sin(TAU*57*t)+smooth*.74)*exp(-13*t)
			bytes.encode_s16(i*2,int(clampf(sample,-1,1)*29000))
		wav.data=bytes
		var channel=AudioStreamPlayer.new()
		channel.stream=wav
		add_child(channel)
		clips.append(channel)

func sound(id):
	if DisplayServer.get_name()=="headless": return
	clips[id].play()

func contact(target,amount,gun):
	damage=mini(amount,int(target.get_meta("hp")))
	kill=damage>=int(target.get_meta("hp"))
	timer=.38
	freeze=.045 if not gun else 0
	sound(2 if kill else 1)
	target.set_meta("stun",.24)
