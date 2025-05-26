extends Button

@export var cost : int
@export var quantity : int
@export var type : String
var image:String

func update():
	if cost == 0:
		$cost.text = "Ad"
	else:
		$cost.text=str(cost)+"$"
	$qunatity.text=str(quantity)+"x"
	var word:String
	if quantity<=10:
		word="Sum"
	elif quantity<=100:
		word="Pile"
	elif quantity<=1000:
		word="Bag"
	$type.text= word+" of "+type
	icon = load(image)

#func _on_pressed() -> void:
	#if cost==0:
		#get_parent().get_parent().show_ad(quantity,type)
	#else:
		#get_parent().get_parent().grant(quantity,type)

func _on_pressed() -> void:
	get_parent().get_parent().grant(quantity,type)
