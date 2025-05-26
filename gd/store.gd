extends Control
#@onready var admob: Admob = $Admob

#var admob_init = false
#var ad_ready = false
#var ad_seen = false
const store_button = preload("res://tscn/objects/store_button.tscn")
var item_list = ["reviven","gems","gold"]
var item_image = ["res://assets/ingame_items/icons/shield_03b.png",
"res://assets/ingame_items/icons/gem_01d.png",
"res://assets/ingame_items/icons/coin_01d.png"]

func _ready() -> void:
	if OS.get_name()=="Android":
		get_tree().root.connect("go_back_requested",_on_back_pressed)
		get_tree().quit_on_go_back = false
	init_store()
	#admob.initialize()
	#await admob.initialization_completed

func _on_back_pressed() -> void:
	g.save=true
	if g.last_scene:
		get_tree().change_scene_to_file(g.last_scene)
	else:
		get_tree().change_scene_to_file(g.MAIN)

func init_store():
	var new_pos = Vector2.ZERO
	for i in range(9):
		var item = store_button.instantiate()
		if i==0:
			new_pos.x = item.size.x
			new_pos.y = item.size.y/6
			item.cost = 10
			item.quantity = 1
		elif i%3==0:
			new_pos.x = item.size.x
			new_pos.y+=item.size.y + item.size.y/6
			if i<3:
				item.cost = 10
				item.quantity = 1
			else:
				item.cost = 10
				item.quantity = 10
		else:
			if i%3==2:
				item.cost = 0
				if i<3:
					item.quantity = 1
				else:
					item.quantity = 10
			else:
				item.cost = pow(10,i%3+1)
				if i<3:
					item.quantity = item.cost/10
				else:
					item.quantity = item.cost
			new_pos.x += item.size.x+ item.size.x/2
		if i<3:
			item.type = item_list[0]
			item.image = item_image[0]
		elif i<6:
			item.type = item_list[1]
			item.image = item_image[1]
		else:
			item.type = item_list[2]
			item.image = item_image[2]
		item.update()
		item.global_position = new_pos
		$item.add_child(item)
	update()

func update():
	$coins/Panel/Label.text = str(g.total_gold)
	$gems/Panel/Label.text = str(g.wish_count)
	$reviven/Panel/Label.text = str(g.gem)
	#if !admob_init:
		#await get_tree().process_frame
		#for child in $item.get_children():
			#if child.cost == 0:
				#child.disabled=true

#var reward = []#amount,type

#func show_ad(quantity,type):
	#if !admob_init:
		#return
	#if ad_ready:
		#reward.append(quantity)
		#reward.append(type)
		#admob.show_rewarded_ad()
	#else:
		#if $Timer.is_stopped():
			#load_ad()

#func _on_timer_timeout() -> void:
	#if !ad_ready:
		#load_ad()

#func load_ad():
	#admob.load_rewarded_ad()

func grant(amount:int,type):
	if type == "gold":
		g.total_gold+=amount
	elif type == "gems":
		g.wish_count+=amount
	elif type == "reviven":
		g.gem+=amount
	update()

#func _on_admob_rewarded_ad_showed_full_screen_content(ad_id: String) -> void:
	#grant(reward[0],reward[1])
	#reward = []
	#ad_ready=false
	#for child in $item.get_children():
		#if child.cost == 0:
			#child.disabled=true
	#load_ad()
#
#func _on_admob_initialization_completed(status_data: InitializationStatus) -> void:
	#admob_init=true
	#print("admob initialised")
	#if !ad_ready:
		#load_ad()
#
#func _on_admob_rewarded_ad_loaded(ad_id: String) -> void:
	#ad_ready=true
	#for child in $item.get_children():
		#if child.cost == 0:
			#child.disabled=false
#
#func _on_admob_rewarded_ad_failed_to_load(ad_id: String, error_data: LoadAdError) -> void:
	#$Timer.start(5)
#
#func _on_admob_interstitial_ad_showed_full_screen_content(ad_id: String) -> void:
	#pass # Replace with function body.
