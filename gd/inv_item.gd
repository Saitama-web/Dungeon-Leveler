extends ColorRect

#region New Code Region
var details:Dictionary
var level:int
var show_level : bool
var equipped = false
var index : int
#endregion

func _ready() -> void:
	$item.texture=load(details["icon"])
	$Panel/level.text=str(details["level"])
	if !equipped:
		color.a=1.0
		if details["rarity"]=="5star":
			color=Color.GOLD
		elif details["rarity"]=="4star":
			color=Color.BLUE_VIOLET
		elif details["rarity"]=="3star":
			color=Color.GREEN_YELLOW
		elif details["rarity"]=="2star":
			color=Color.SKY_BLUE
		elif details["rarity"]=="1star":
			color=Color.LINEN
		if details["type"]=="weapon":
			$item.rotation_degrees=45.0
	else:
		color.a = 0.0
		if details["type"]=="weapon":
			$item.rotation_degrees=180.0
			$item.scale=Vector2.ONE*3
			$Button.scale.y=$item.scale.y

func _on_button_pressed() -> void:
	if equipped:
		get_parent().get_parent().get_parent().item_clicked(details,index,equipped)
	else:
		get_parent().get_parent().get_parent().get_parent().get_parent().item_clicked(details,index,equipped)
