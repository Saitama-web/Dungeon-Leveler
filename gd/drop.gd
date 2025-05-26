extends Node2D
@onready var anim: AnimationPlayer = $AnimationPlayer
var audio = AudioStreamPlayer2D.new()
var sound=[
	preload("res://assets/sounds/coin0.mp3"),
	preload("res://assets/sounds/coin1.mp3"),
	preload("res://assets/sounds/coin2.mp3"),
	preload("res://assets/sounds/coin3.mp3"),
	preload("res://assets/sounds/wish1.mp3"),
	preload("res://assets/sounds/treasurefound.mp3")
	]
var type = "coin"
var drop_items_type = ["helmet","armour","boot","weapon","pendant","glove"]
var drop_items_rarity = [2,3,4] #luck depends on enemy level
var enemy_level:int

func get_main_stat_value(rn):
	if rn == 0:
		return 32
	elif rn == 1:
		return 28
	else:
		return 23

func create_item(it,ir):
	var aquired: Dictionary={}
	aquired["type"]=it
	aquired["main_stat"]=g.main_stat.pick_random()
	aquired["main_stat_value"]=get_main_stat_value(ir)
	aquired["rarity"]=g.rarity[ir]
	if it == "weapon":
		aquired["icon"]=g.item_type[it][ir].pick_random()
	else:
		aquired["icon"]=g.item_type[it][ir]
	aquired["level"]=1
	g.bag.append(aquired)
	return aquired["icon"]
	
func _ready() -> void:
	get_parent().add_child(audio)
	audio.stream=sound[1]
	if type=="coin":
		$Sprite2d.texture=load("res://assets/ingame_items/icons/coin_01d.png")
		audio.stream=sound[1]
	elif type=="wish":
		$Sprite2d.texture=load("res://assets/ingame_items/icons/gem_01d.png")
		audio.stream=sound[5]
		audio.volume_db = -6
		if g.sound_on:
			audio.play()
	elif type=="item":
		var rn_item_type = drop_items_type.pick_random()
		var pick = 2
		if enemy_level>90:
			pick = drop_items_rarity.pick_random()
		elif enemy_level>50:
			pick = randi_range(1,2)
		var item_rarity = drop_items_rarity[pick]
		$Sprite2d.scale=Vector2.ONE*2
		$Sprite2d.texture=load(create_item(rn_item_type,item_rarity))
		audio.stream=sound[4]
		audio.volume_db = -6
		if g.sound_on:
			audio.play()
	
	anim.play("spawn")
	
	var tween = get_parent().create_tween()
	tween.parallel().tween_property(self,"position:x",randi_range(-100,100),0.8).set_ease(Tween.EASE_IN_OUT).as_relative()
	tween.finished.connect(Callable(self,"start_timer"))

func pickup():
	var tween = get_parent().create_tween()
	tween.parallel().tween_property(self,"modulate:a",0,0.3)
	tween.parallel().tween_property(self,"position:y",-200,0.3).set_ease(Tween.EASE_IN_OUT).as_relative()
	tween.finished.connect(Callable(self,"something"))

func something():
	if type=="coin":
		g.total_gold+=1
		if get_parent().name=="spawns":
			get_parent().get_parent().coin_anim()
		else:
			get_parent().coin_anim()
	elif type=="wish":
		g.wish_count+=1

	queue_free()

#func _on_body_entered(body: Node2D) -> void:
	#if body.is_in_group("player"):
		#pickup()

func start_timer():
	$pickup_timer.start(0.5)

func _on_pickup_timer_timeout() -> void:
	pickup()
