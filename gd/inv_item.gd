extends Panel

#region New Code Region
var details:Dictionary
var level:int
var show_level : bool
var equipped = false
var index : int
var is_empty := false
#var stylebox = 
#var border_color = self.add_theme_stylebox_override()
#endregion

#func _ready() -> void:
	#if details["type"]=="glove":
		#$item.scale = Vector2.ONE*0.6
	#elif details["type"]=="boots":
		#$item.scale = Vector2.ONE*0.6
	#else:
		#$item.scale = Vector2.ONE*0.7
	#$item.texture=load(details["icon"])
	#$Panel/level.text="Lv "+str(details["level"])
	#if !equipped:
		#color.a=1.0
		#if details["rarity"]=="5star":
			#color=Color.GOLD
		#elif details["rarity"]=="4star":
			#color=Color.BLUE_VIOLET
		#elif details["rarity"]=="3star":
			#color=Color.GREEN_YELLOW
		#elif details["rarity"]=="2star":
			#color=Color.SKY_BLUE
		#elif details["rarity"]=="1star":
			#color=Color.LINEN
		#if details["type"]=="weapon":
			#$item.rotation_degrees=45.0
	#else:
		#if is_empty:
			#color.a = 1.0
			#color = Color.DIM_GRAY
		#else:
			#color.a = 0.0
			#if details["type"]=="weapon":
				#$item.rotation_degrees=180.0
				#$item.scale=Vector2.ONE*3
				#$Button.scale.y=$item.scale.y
func _ready() -> void:
	var stylebox:= get_theme_stylebox("panel").duplicate()
	#var stylebox_item =$item.get_theme_stylebox("panel").duplicate()
	if details["type"]=="glove":
		$item.scale = Vector2.ONE*0.6
	elif details["type"]=="boots":
		$item.scale = Vector2.ONE*0.6
	else:
		$item.scale = Vector2.ONE*0.7
	$item.texture=load(details["icon"])
	$Panel/level.text="Lv "+str(details["level"])
	#if !equipped:
		#color.a=1.0
	if details["rarity"]=="5star":
		stylebox.border_color=Color.GOLD
		#stylebox_item.border_color=Color.GOLD
	elif details["rarity"]=="4star":
		stylebox.border_color=Color.BLUE_VIOLET
		#stylebox_item.border_color=Color.BLUE_VIOLET
	elif details["rarity"]=="3star":
		stylebox.border_color=Color.GREEN_YELLOW
		#stylebox_item.border_color=Color.GREEN_YELLOW
	elif details["rarity"]=="2star":
		stylebox.border_color=Color.SKY_BLUE
		#stylebox_item.border_color=Color.SKY_BLUE
	elif details["rarity"]=="1star":
		stylebox.border_color=Color.LINEN
		#stylebox_item.border_color=Color.LINEN
	if !equipped:
		if details["type"]=="weapon":
			$item.rotation_degrees=45.0
	else:
		if is_empty:
			#color.a = 1.0
			stylebox.border_color = Color.DIM_GRAY
			#stylebox_item.border_color = Color.DIM_GRAY
		else:
			#color.a = 0.0
			if details["type"]=="weapon":
				$item.rotation_degrees=180.0
				$item.scale=Vector2.ONE*3
				$Button.scale.y=$item.scale.y
	add_theme_stylebox_override("panel",stylebox)
	#$item.add_theme_stylebox_override("panel",stylebox_item)

#func _on_button_pressed() -> void:
	#if equipped:
		#if is_empty:
			#pass
		#else:
			#get_parent().get_parent().get_parent().get_parent().item_clicked(details,index,equipped)
	#else:
		#get_parent().get_parent().get_parent().get_parent().get_parent().get_parent().get_parent().item_clicked(details,index,equipped)
