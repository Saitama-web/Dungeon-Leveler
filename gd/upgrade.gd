extends Control
const items = preload("res://tscn/objects/upgrade_item.tscn")
var enemy_bone_required :int=1
var coins_required: int=100

var upgrade_material = []
var icons = [
	preload("res://assets/ingame_items/icons/gem_01d.png"),
	preload("res://assets/ingame_items/icons/gift_01d.png")
]

func bone_calculator():
	var digit = 0
	var player_level = g.player_level
	for i in range(100):
		if i==0:
			digit+=5
		elif i<=5:
			digit+=10
		elif i<=10:
			digit+=20
		elif i<=20:
			digit+=50
		elif i<=40:
			digit+=100
		elif i<=80:
			digit+=1000
		elif i<=90:
			digit+=10000
		else:
			digit+=100000
		if i==(player_level-1):
			return digit

func coins_calculator():
	var digit =0
	var player_level = g.player_level
	for i in range(100):
		if i==0:
			digit+=100
		elif i<=5:
			digit+=1000
		elif i<=10:
			digit+=20000
		elif i<=20:
			digit+=50000
		elif i<=40:
			digit+=10000
		elif i<=80:
			digit+=100000
		elif i<=90:
			digit+=1000000
		else:
			digit+=10000000
		if i==(player_level-1):
			return digit

func update_requirement():
	enemy_bone_required = bone_calculator()
	coins_required = coins_calculator()
	
#func check():
	##update_requirement()
	#if g.bones>= enemy_bone_required and g.total_gold>= coins_required:
		#g.bones-= enemy_bone_required
		#g.total_gold -= coins_required
		#return true
	#return false

func _ready() -> void:
	if OS.get_name()=="Android":
		get_tree().root.connect("go_back_requested",_on_back_pressed)
		get_tree().quit_on_go_back = false
	update_label()
	update_label2()
	$level.text = "Level "+str(g.player_level)
	$AnimatedSprite2D.play("idle")
	update_container()

func update_container():
	update_requirement()
	for child in $upgrade_materials_container.get_children():
		child.queue_free()
	for i in range(2):
		var item = items.instantiate()
		item.icon = icons[i]
		if i==0:
			item.required = coins_required
			item.total = g.total_gold
		if i==1:
			item.required=enemy_bone_required
			item.total=g.bones
		$upgrade_materials_container.add_child(item)

func _on_back_pressed() -> void:
	g.save=true
	get_tree().change_scene_to_file(g.MAIN)

func _on_upgrade_pressed() -> void:
	#print("g.bone"+str(g.bones))
	#print("g.gold"+str(g.total_gold))
	#print("bone"+str(enemy_bone_required))
	#print("gold"+str(coins_required))
	if g.bones>= enemy_bone_required and g.total_gold>= coins_required:
		g.bones-= enemy_bone_required
		g.total_gold -= coins_required
		g.player_level+=1
		$level.text = "Level "+str(g.player_level)
		update_label()
		update_label2()
		update_container()
	else:
		print("insufficient materials")

func base(level):
	var data = []
	var hp = level+50*level
	var def = 0
	var atk = level
	#var hp = roundi(10 * level + pow(level, 2.074))
	#var atk = roundi(1 + 2.5 * (level-1) + pow((level-1), 1.46))
	#var def = roundi(1 + 1.5 * (level-1) + pow((level-1), 1.1))
	data.append(atk)
	data.append(def)
	data.append(hp)
	return data

func update_label():
	var data = base(g.player_level)
	$Panel/Label.text="atk : "+str(data[0])+"\ndef : "+str(data[1])+"\nhp : "+str(data[2])

func update_label2():
	var data = base(g.player_level+1)
	$Panel/Label2.text="--> "+str(data[0])+"\n--> "+str(data[1])+"\n--> "+str(data[2])
