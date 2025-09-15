extends Control

#region New Code Region
#var biased_rand=[2,2,2,2,2,2,2,1,1,0]
var pulls=10
var items_total =[]
var wish_scale = 1.6#1.656
@onready var grid = GridContainer.new()
var can_pulls = true
var can_pull = true
var label_position = Vector2(419,442)
@export var horizontal_spacing := 108
@export var vertical_spacing := 108
@export var start_position := Vector2(1152/2.0-horizontal_spacing*5/2.0, 648/2.0-vertical_spacing*2/2.0)

#endregion

func get_random_number():
	var prob5 = 2
	var prob4 = 10
	var rn :float = randi_range(0,1000)/10.0
	if rn<=prob5:
		return 0
	elif rn <= prob4:
		return 1
	return 2

func _ready() -> void:
	if OS.get_name()=="Android":
		get_tree().root.connect("go_back_requested",_on_back_pressed)
		get_tree().quit_on_go_back = false
	#items_total=[g.swords,g.armours,g.artifacts]
	$prev/wish_animation.hide()
	$prev/Label.hide()
	randomize()
	update_wish_count()
	$Label.hide()
	grid.columns=5
	#grid.scale=Vector2(1,1)*2.8
	add_child(grid)
	grid.custom_minimum_size=Vector2(96*5,96*2)
	grid.global_position = $ColorRect.size/2-Vector2(250,100)#-(grid.size/2 * grid.scale.x)

func _on_back_pressed() -> void:
	g.save=true
	get_tree().change_scene_to_file(g.MAIN)

func _on_pull_pressed() -> void:
	if can_pull:
		hide_pulls()
		if g.bag.size()<g.inv_capacity:
			if g.wish_count>0:
				g.wish_count-=1
				can_pull = false
				can_pulls = false
				await create_item()
				await get_tree().create_timer(0.2).timeout
				can_pull = true
				can_pulls = true
			else:
				$Label.show()
				$"Label/error print timer".start(2)
		else:
			print("inventory full")

func get_main_stat_value(rn):
	if rn == 0:
		return 46
	elif rn == 1:
		return 38
	else:
		return 32

func create_item():
	#{
		#"id": "helmet_003",
		#"name": "Heavy Helm",
		#"type": "helmet",
		#"rarity": 3,
		#"icon": "res://assets/icon/helmets/3.png",
		#"level": 1
	#}
	var aquired: Dictionary={}
	var rn = get_random_number()
	var rand_rarity = g.rarity[rn]
	aquired["type"]="weapon"
	aquired["main_stat"]="atk"
	aquired["main_stat_value"]=get_main_stat_value(rn)
	aquired["rarity"]=rand_rarity
	aquired["icon"]=g.item_type["weapon"][rn].pick_random()
	aquired["level"]=1
	g.bag.append(aquired)
	
	$prev/wish_animation.texture=load(aquired["icon"])
	$prev/wish_animation.rotation_degrees=45.0
	$prev/wish_animation.scale = Vector2.ONE
	$prev/Label.text="get name"
	$prev/Label.position.y = label_position.y-50
	$prev/Label.modulate.a = 0.0
	update_wish_count()
	$prev/wish_animation.show()
	$prev/Label.show()
	var tween = get_tree().create_tween()
	tween.tween_property($prev/wish_animation,"scale",Vector2.ONE*5,0.2)
	tween.set_parallel(true)
	tween.tween_property($prev/Label,"modulate:a",1.0,0.2)
	tween.set_parallel(true)
	tween.tween_property($prev/Label,"position:y",label_position.y,0.2)
	await tween.finished
	await get_tree().process_frame

func create_items():
	var columns = 5  # Items per row
	var all=[]
	for i in range(pulls):
		var aquired:Dictionary={}
		var rn = get_random_number()
		var rand_rarity = g.rarity[rn]
		aquired["type"]="weapon"
		aquired["main_stat"]="atk"
		aquired["main_stat_value"]=get_main_stat_value(rn)
		aquired["rarity"]=rand_rarity
		aquired["icon"]=g.item_type["weapon"][rn].pick_random()
		aquired["level"]=1
		g.bag.append(aquired)
		all.append(aquired)

	for i in range(pulls):
		var img = TextureRect.new()
		img.texture=load(all[i]["icon"])
		img.rotation_degrees=45.0
		img.custom_minimum_size= Vector2.ONE*96
		img.pivot_offset=Vector2.ONE*img.custom_minimum_size/2
		img.scale = Vector2.ZERO
		var row:int = i / int(columns)
		var col = i % columns

		var pos_x = start_position.x + col * horizontal_spacing
		var pos_y = start_position.y + row * vertical_spacing
		img.position = Vector2(pos_x, pos_y)
		$holder.add_child(img)
		await get_tree().process_frame
		var tween = get_tree().create_tween()
		tween.tween_property(img,"scale",Vector2.ONE*1,0.2)
		
		update_wish_count()
		await tween.finished

func update_wish_count():
	$Button2/Panel/Label.text=str(g.wish_count)

func _on_error_print_timer_timeout() -> void:
	$Label.hide()

func _on_button_2_pressed() -> void:
	g.last_scene=g.WISHTREE
	get_tree().change_scene_to_file(g.STORE)

func _on_pulls_pressed() -> void:
	if can_pulls:
		hide_pulls()
		if g.bag.size()+10 <= g.inv_capacity:
			if g.wish_count>=pulls:
				print("g.wish_count : "+str(g.wish_count) +", pulls : "+ str(pulls))
				g.wish_count-=10
				can_pulls=false
				can_pull =false
				await create_items()
				await get_tree().process_frame
				can_pulls=true
				can_pull =true
			else:
				if ! $Label.visible:
					$Label.show()
					$"Label/error print timer".start(2)
		else:
			print("inventory full")

func hide_pulls():
	for child in $holder.get_children():
		child.queue_free()
	$prev/wish_animation.visible = false
	$prev/Label.hide()
