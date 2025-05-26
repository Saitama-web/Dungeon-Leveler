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
var clicked_item_count:int = -1
var inv_limit=g.inv_capacity
var equ_limit=3
var items_total=[]
var offset:Vector2
var temp_texture : Texture2D
var icon
var done=false
@onready var inv: VBoxContainer = $inv/Container/VBoxContainer
@onready var equ: Node2D = $equ/container
var clicked_item_pos = -1
var weapon_equipped = false
var artifact_equipped = false
var armour_equipped = false
var equipped_item_pos = -1
#var armour_pos = Vector2(256,176)
#var weapon_pos = Vector2(256,368)
#var artifact_pos = Vector2(96,272)
@onready var armour_pos = $equ/armour.position-Vector2(48,48)
@onready var weapon_pos = $equ/weapon.position-Vector2(48,48)
@onready var pendant_pos = $equ/pendant.position-Vector2(48,48)
@onready var helmet_pos = $equ/helmet.position-Vector2(48,48)
@onready var boot_pos = $equ/boot.position-Vector2(48,48)
@onready var glove_pos = $equ/glove.position-Vector2(48,48)
var conf_clicked_item_pos =-1
var button_pressed = false
var ok = false

#endregion

func update_label2():
	if g.bag.size()<=0:
		$inv/Label.show()
	else:
		$inv/Label.hide()

func _ready() -> void:
	$item_stats/Control/remove.hide()
	$item_stats/Panel.hide()
	if OS.get_name()=="Android":
		get_tree().root.connect("go_back_requested",_on_back_pressed)
		get_tree().quit_on_go_back = false
	$item_stats.hide()
	update_inventory()
	update_equipped()
	
	call_deferred("set_rect")
	update_label2()

func set_rect():
	equ_rect = Rect2($equ.global_position,$equ.size)
	inv_rect = Rect2($inv.global_position,$inv.size)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("click"):
		clicked_item_count=-1
		click_pos=get_global_mouse_position()
		if inv_rect.has_point(click_pos):
			$item_stats/Control/remove.hide()
			var breaked= false
			for child in inv.get_children():
				for child2 in child.get_children():
					clicked_item_count+=1
					if child2.clicked:
						if $item_stats/Control/equip.disabled:
							$item_stats/Control/equip.disabled=false
						if $item_stats/Control/enhance.disabled:
							$item_stats/Control/enhance.disabled=false
						clicked_item_pos=clicked_item_count
						clicked=true
						update_label(child2.details)
						breaked=true
						break
				if breaked:
					break

		elif equ_rect.has_point(click_pos):
			if $item_stats/Control/equip.disabled==false:
				$item_stats/Control/equip.disabled = true
			for child in equ.get_children():
				clicked_item_count+=1
				if child.clicked:
					equipped_item_pos=clicked_item_count
					update_label(child.details)
					$item_stats/Control/remove.show()
					if child.details["type"]!="weapon":
						$item_stats/Control/remove.disabled=false
					else:
						$item_stats/Control/remove.disabled=true
					if $item_stats/Control/enhance.disabled:
						$item_stats/Control/enhance.disabled=false
					break
		else:
			if!button_pressed:
				$item_stats.hide()

	elif Input.is_action_just_released("click"):
		button_pressed=false

func _on_back_pressed() -> void:
	g.save=true
	get_tree().change_scene_to_file(g.MAIN)

func update_inventory1():
	if inv.get_child_count()>0:
		for ch in inv.get_children():
			ch.queue_free()

func update_inventory():
	if g.bag.size()>0:
		$inv/Label.hide()
		var hcon 
		var hbox_init = false
		for i in range(g.bag.size()):
			var items = inv_item.instantiate()
			items.details=g.bag[i]
			if i%4==0 or !hbox_init:
				hbox_init=true
				hcon = HBoxContainer.new()
				hcon.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				hcon.size_flags_vertical=Control.SIZE_FILL
				inv.add_child(hcon)
			items.equipped=false
			hcon.add_child(items)
	else:
		$inv/Label.show()

func update_equipped1():
	if equ.get_child_count()>0:
		for ch in equ.get_children():
			ch.queue_free()

func update_equipped():
	if g.equipped.size()>0:
		for i in range(g.equipped.size()):
			var items = inv_item.instantiate()
			items.details= g.equipped[i]
			items.equipped=true
			if g.equipped[i]["type"]=="weapon":
				items.position = weapon_pos
			elif g.equipped[i]["type"]=="helmet":
				items.position = helmet_pos
			elif g.equipped[i]["type"]=="glove":
				items.position = glove_pos
			elif g.equipped[i]["type"]=="armour":
				items.position = armour_pos
			elif g.equipped[i]["type"]=="pendant":
				items.position = pendant_pos
			elif g.equipped[i]["type"]=="boot":
				items.position = boot_pos
			equ.add_child(items)

func update_label(dict:Dictionary):#here
	$item_stats.show()
	$item_stats/Label.text=" type   :  "+dict["type"]+"\n rarity :  "+dict["rarity"]+"\n level  :  "+str(dict["level"])
	$item_stats/Label.text +="\n stat   :  "+dict["main_stat"]+"  "+str(dict["main_stat_value"])
	$item_stats/Label.scale= Vector2.ONE*0.8
	var tween = get_tree().create_tween()
	tween.tween_property($item_stats/Label,"scale",Vector2.ONE,0.1)
	await tween.finished

func _on_equip_pressed() -> void:
	if clicked_item_pos<0:
		return
	for i in g.equipped.size():
		if g.equipped[i]["type"] == g.bag[clicked_item_pos]["type"]:
			conf_clicked_item_pos=i
			$item_stats/Panel.show()
			get_tree().paused=true
			return
	g.equipped.append(g.bag.pop_at(clicked_item_pos))
	
	update_inventory1()
	update_equipped1()
	update_inventory()
	update_equipped()
	$item_stats/Control/equip.disabled=true
	$item_stats/Control/enhance.disabled=true
	$item_stats/Control/remove.hide()

func _on_equip_button_down() -> void:
	button_pressed=true

func _on_enhance_button_down() -> void:
	button_pressed=true

func _on_ok_pressed() -> void:
	get_tree().paused=false
	ok = true
	g.bag.append(g.equipped.pop_at(conf_clicked_item_pos))
	g.equipped.append(g.bag.pop_at(clicked_item_pos))
	
	update_inventory1()
	update_equipped1()
	update_inventory()
	update_equipped()
	$item_stats/Panel.hide()
	$item_stats/Control/equip.disabled=true
	$item_stats/Control/enhance.disabled=true
	$item_stats/Control/remove.hide()

func _on_cancel_pressed() -> void:
	get_tree().paused=false
	ok = false
	$item_stats/Panel.hide()
	$item_stats/Control/equip.disabled=true
	$item_stats/Control/enhance.disabled=true
	$item_stats/Control/remove.hide()

func _on_remove_pressed() -> void:
	if equipped_item_pos<0:
		return
	g.bag.append(g.equipped.pop_at(equipped_item_pos))
	update_inventory1()
	update_equipped1()
	update_inventory()
	update_equipped()
	$item_stats/Control/equip.disabled=true
	$item_stats/Control/enhance.disabled=true
	$item_stats/Control/remove.hide()

func _on_remove_button_down() -> void:
	button_pressed=true
