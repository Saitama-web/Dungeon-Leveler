extends Control

#region New Code Region
const inv_item = preload(g.INV_ITEM)
var equ_rect
var inv_rect
var click_pos:Vector2
var mouse_pos:Vector2
var item
var clicked=false
var aclicked=false
#var clicked_item_count:int = -1
var inv_limit=g.inv_capacity
var equ_limit=3
var items_total=[]
var offset:Vector2
var temp_texture : Texture2D
var icon
var done=false
@onready var inv: = $HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inv/Container/VBoxContainer
@onready var equ: = $HBoxContainer/equ
var clicked_item_pos = -1
var weapon_equipped = false
var artifact_equipped = false
var armour_equipped = false
var equipped_item_pos = -1
#@onready var armour_pos = $equ/armour.position-Vector2(48,48)
#@onready var weapon_pos = $equ/weapon.position-Vector2(48,48)
#@onready var pendant_pos = $equ/pendant.position-Vector2(48,48)
#@onready var helmet_pos = $equ/helmet.position-Vector2(48,48)
#@onready var boot_pos = $equ/boot.position-Vector2(48,48)
#@onready var glove_pos = $equ/glove.position-Vector2(48,48)
var conf_clicked_item_pos =-1
var button_pressed = false
var ok = false
var inv_size: int
var equ_size:int
#endregion

#func update_label2():
	#if g.bag.size()<=0:
		#$inv/Label.show()
	#else:
		#$inv/Label.hide()

func _ready() -> void:
	filler.custom_minimum_size=Vector2(96,96)
	#$item_stats/Control/remove.hide()
	#$item_stats/Panel.hide()
	if OS.get_name()=="Android":
		get_tree().root.connect("go_back_requested",_on_back_pressed)
		get_tree().quit_on_go_back = false
	#$item_stats.hide()
	update_inventory()
	update_equipped()
	$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/weapons.grab_focus()
	$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/artifacts.modulate.a=0.5
	#call_deferred("set_rect")
	#update_label2()

#func set_rect():
	#equ_rect = Rect2($equ.global_position,$equ.size)
	#inv_rect = Rect2($inv.global_position,$inv.size)

#func item_clicked(data,index,status):
	#if !status:
		#clicked_item_pos=index
		#$item_stats/Control/remove.hide()
		#$item_stats/Control/equip.disabled=false
		#$item_stats/Control/enhance.disabled=false
		#update_label(data)
	#else:
		#equipped_item_pos=index
		##$item_stats/Control/equip.disabled = true
		#update_label(data)
		#$item_stats/Control/remove.show()
		#if data["type"]!="weapon":
			#$item_stats/Control/remove.disabled=false
		#else:
			#$item_stats/Control/remove.disabled=true
		#$item_stats/Control/enhance.disabled=false

func _on_back_pressed() -> void:
	g.save=true
	get_tree().change_scene_to_file(g.MAIN)

var filler = Control.new()
var int_view_changed:= false
func update_inventory():
	#if inv_view==0 and !int_view_changed:
		#$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/artifacts.modulate.a = 100
		#$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/weapons.modulate.a = 255
		#int_view_changed=true
	#elif !int_view_changed:
		#$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/artifacts.modulate.a = 255
		#$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/weapons.modulate.a = 100
		#int_view_changed=true
	for ch in inv.get_children():
		ch.queue_free()
	await get_tree().create_timer(0.1).timeout
	if g.bag.size()>0:
		$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inv/Container/VBoxContainer.add_theme_constant_override("separation",10)
		#$inv/Label.hide()
		var hcon 
		var hbox_init = false
		var j =0
		for i in range(g.bag.size()):
			if g.bag[i]["type"]=="weapon" and inv_view==1:
				continue
			elif g.bag[i]["type"]!="weapon" and inv_view==0:
				continue
			var items = inv_item.instantiate()
			items.details=g.bag[i]
			if j%4==0 or !hbox_init:
				hbox_init=true
				hcon = HBoxContainer.new()
				hcon.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				hcon.size_flags_vertical=Control.SIZE_FILL
				hcon.add_theme_constant_override("separation",10)
				inv.add_child(hcon)
			items.equipped=false
			items.index=j
			hcon.add_child(items)
			j+=1
		while j%4!=0:
			hcon.add_child(filler.duplicate())
			j+=1
	else:
		#if g.equipped.size()<=0:
			#create_basic_sword()
		$new_UI/MarginContainer/inv/Label.show()

#func invtoequ(item_pos):
	#for child in inv.get_children():
		#for child2 in child.get_children():
			#if child2.has_method("index"):
				#if child2.index==item_pos:
					#child2.equipped=true
					#if child2.details["type"]=="weapon":
						#child2.position = weapon_pos
					#elif child2.details["type"]=="helmet":
						#child2.position = helmet_pos
					#elif child2.details["type"]=="glove":
						#child2.position = glove_pos
					#elif child2.details["type"]=="armour":
						#child2.position = armour_pos
					#elif child2.details["type"]=="pendant":
						#child2.position = pendant_pos
					#elif child2.details["type"]=="boot":
						#child2.position = boot_pos
					#child2.reparent(equ)

func update_equipped():
	for ch in equ.get_children():
		ch.queue_free()
	#if g.equipped.size()<=0:
		#if inv_size==0:
			#create_basic_sword()
	if g.equipped.size()>0:
		for i in range(g.equipped.size()):
			if g.equipped[i]["type"]=="weapon":
				continue
			elif g.equipped[i]["type"]=="pendant":
				continue
			var items = inv_item.instantiate()
			items.details= g.equipped[i]
			items.equipped=true
			items.index=i
			#if g.equipped[i]["type"]=="weapon":
				#items.position = weapon_pos
			#if g.equipped[i]["type"]=="helmet":
				#items.position = helmet_pos
			#elif g.equipped[i]["type"]=="glove":
				#items.position = glove_pos
			#elif g.equipped[i]["type"]=="armour":
				#items.position = armour_pos
			##elif g.equipped[i]["type"]=="pendant":
				##items.position = pendant_pos
			#elif g.equipped[i]["type"]=="boot":
				#items.position = boot_pos
			equ.add_child(items)
			#equ.add_child(items)

func create_basic_sword():
	var aquired: Dictionary={}
	var rn = 4
	var rand_rarity = g.rarity[rn]
	aquired["type"]="weapon"
	aquired["main_stat"]="atk"
	aquired["main_stat_value"]=1
	aquired["rarity"]=rand_rarity
	aquired["icon"]=g.item_type["weapon"][rn][0]
	aquired["level"]=1
	g.equipped.append(aquired)

#func update_label(dict:Dictionary):#here
	##$item_stats.show()
	##$item_stats/Label.text=" type   :  "+dict["type"]+"\n rarity :  "+dict["rarity"]+"\n level  :  "+str(dict["level"])
	##$item_stats/Label.text +="\n stat   :  "+dict["main_stat"]+"  "+str(dict["main_stat_value"])
	##$item_stats/Label.scale= Vector2.ONE*0.8
	#var tween = get_tree().create_tween()
	#tween.tween_property($item_stats/Label,"scale",Vector2.ONE,0.1)
	#await tween.finished

func _on_equip_pressed() -> void:
	if clicked_item_pos<0:
		return
	for i in g.equipped.size():
		if g.equipped[i]["type"] == g.bag[clicked_item_pos]["type"]:
			conf_clicked_item_pos=i
			#$item_stats/Panel.show()
			get_tree().paused=true
			return
	g.equipped.append(g.bag.pop_at(clicked_item_pos))
	
	update_inventory()
	update_equipped()
	#invtoequ(clicked_item_pos)
	#$item_stats/Control/equip.disabled=true
	#$item_stats/Control/enhance.disabled=true
	#$item_stats/Control/remove.hide()

func _on_ok_pressed() -> void:
	get_tree().paused=false
	ok = true
	g.bag.append(g.equipped.pop_at(conf_clicked_item_pos))
	g.equipped.append(g.bag.pop_at(clicked_item_pos))
	
	update_inventory()
	update_equipped()
	#$item_stats/Panel.hide()
	#$item_stats/Control/equip.disabled=true
	#$item_stats/Control/enhance.disabled=true
	#$item_stats/Control/remove.hide()

#func _on_cancel_pressed() -> void:
	#get_tree().paused=false
	#ok = false
	#$item_stats/Panel.hide()
	#$item_stats/Control/equip.disabled=true
	#$item_stats/Control/enhance.disabled=true
	#$item_stats/Control/remove.hide()

func _on_remove_pressed() -> void:
	if equipped_item_pos<0:
		return
	g.bag.append(g.equipped.pop_at(equipped_item_pos))

	update_inventory()
	update_equipped()
	#$item_stats/Control/equip.disabled=true
	#$item_stats/Control/enhance.disabled=true
	#$item_stats/Control/remove.hide()

var inv_view := 0



func _on_weapons_pressed() -> void:
	inv_view=0
	#int_view_changed=false
	update_inventory()
	$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/weapons.modulate.a=1.0
	$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/artifacts.modulate.a=0.5


func _on_artifacts_pressed() -> void:
	#int_view_changed=false
	inv_view=1
	update_inventory()
	$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/weapons.modulate.a=0.5
	$HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/inventory_button/artifacts.modulate.a=1.0
