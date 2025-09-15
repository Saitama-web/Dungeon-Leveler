extends Panel

#region New Code Region
var details:Dictionary
var level:int
var show_level : bool
var equipped = false
var index : int
var is_empty := false
@onready var color_rect: ColorRect = $MarginContainer/VBoxContainer/ColorRect3
@onready var icon: TextureRect = $MarginContainer/VBoxContainer/ColorRect3/HBoxContainer/Control2/icon

#endregion

func _ready() -> void:
	if details["type"]=="glove":
		icon.scale = Vector2.ONE*0.6
	elif details["type"]=="boots":
		icon.scale = Vector2.ONE*0.6
	else:
		icon.scale = Vector2.ONE*0.7
	icon.texture=load(details["icon"])
	#$Panel/level.text="Lv "+str(details["level"])
	if details["rarity"]=="5star":
		color_rect.color=Color.GOLD
	elif details["rarity"]=="4star":
		color_rect.color=Color.BLUE_VIOLET
	elif details["rarity"]=="3star":
		color_rect.color=Color.GREEN_YELLOW
	elif details["rarity"]=="2star":
		color_rect.color=Color.SKY_BLUE
	elif details["rarity"]=="1star":
		color_rect.color=Color.LINEN
	if !equipped:
		if details["type"]=="weapon":
			icon.rotation_degrees=45.0
	else:
		if is_empty:
			color_rect.color = Color.DIM_GRAY
		#else:
			#if details["type"]=="weapon":
				#icon.rotation_degrees=180.0
				#icon.scale=Vector2.ONE*3
				#$Button.scale.y=icon.scale.y
