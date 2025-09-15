extends Control

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

@onready var file_path :String = "user://savedata.tres" if OS.get_name()=="Android" else "res://game_save/savedata.tres"

var settings_on = false

func try_exit():
	$exit_window.show()

func level_multi_calculate(level:int):
	var digit : float = 1.0
	for i in range(100):
		if i==0:
			digit=1.0
		else:
			digit+=0.1
		if i==(level-1):
			return digit

func update_player_base():
	g.base_atk=g.player_level
	#g.base_def=0
	#g.base_hp=level+50*level
	g.base_hp = g.player_level*10

func update_global():
	if !g.player_level:
		g.player_level=1
	update_player_base()
	#g.added_atk=0
	#g.added_def=0
	#g.added_hp=0
	var temp_atk := 0.0
	var temp_hp := 0.0
	for i in range(g.equipped.size()):
		var equ = g.equipped[i]
		if equ["main_stat"]=="atk":
			temp_atk+=equ["main_stat_value"]
		elif equ["main_stat"]=="hp":
			temp_hp+=equ["main_stat_value"]
			
		#if g.equipped[i][1]==g.item[0]:
			#if g.equipped[i][0]==g.rarity[0]:
				#g.added_atk+=5
			#if g.equipped[i][0]==g.rarity[1]:
				#g.added_atk+=3
			#if g.equipped[i][0]==g.rarity[2]:
				#g.added_atk+=23
		#elif g.equipped[i][1]==g.item[1]:
			#if g.equipped[i][0]==g.rarity[0]:
				#g.added_def+=0
			#if g.equipped[i][0]==g.rarity[1]:
				#g.added_def+=0
			#if g.equipped[i][0]==g.rarity[2]:
				#g.added_def+=0
		#elif g.equipped[i][1]==g.item[2]:
			#if g.equipped[i][0]==g.rarity[0]:
				#g.added_hp+=10
			#if g.equipped[i][0]==g.rarity[1]:
				#g.added_hp+=5
			#if g.equipped[i][0]==g.rarity[2]:
				#g.added_hp+=2

	g.added_atk = g.base_atk*temp_atk/100.0
	g.added_hp  = g.base_hp*temp_hp/100.0

func _ready() -> void:
	$exit_window.hide()
	$save_hint.modulate.a = 0
	if !g.data_loaded:
		load_data()
		g.data_loaded=true
		update_global()
	if OS.get_name()=="Android":
		#file_path = "user://savedata.tres"
		get_tree().root.connect("quit",try_exit)
		get_tree().root.connect("go_back_requested",try_exit)
		get_tree().quit_on_go_back = false
	#else:
		#file_path = "res://game_save/savedata.tres"
	g.last_scene=g.MAIN
	$coins/Panel/Label.text=str(g.total_gold)
	$Button2/Panel/Label.text=str(g.wish_count)
	if g.save:
		save()
		update_global()
		g.save=false
	anim.play("idle")
	if g.sound_on:
		$settings_menu/Panel/sound.text ="on"
	else:
		$settings_menu/Panel/sound.text ="off"
	if g.music_on:
		$settings_menu/Panel/music.text ="on"
	else:
		$settings_menu/Panel/music.text ="off"
	$settings_menu.hide()

func _on_inv_pressed() -> void:
	g.last_scene=g.INVENTORY
	get_tree().change_scene_to_file(g.INVENTORY)

func _on_bat_pressed() -> void:
	#g.last_scene=g.FLOOR
	#get_tree().change_scene_to_file(g.FLOOR)
	g.last_scene=g.REGION
	get_tree().change_scene_to_file(g.REGION)

func _on_gat_pressed() -> void:
	g.last_scene=g.WISHTREE
	get_tree().change_scene_to_file(g.WISHTREE)

func _on_sta_pressed() -> void:
	g.last_scene=g.STATSVIEWER
	get_tree().change_scene_to_file(g.STATSVIEWER)

func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file(g.STORE)

func _on_coins_pressed() -> void:
	get_tree().change_scene_to_file(g.STORE)

func save_hint(word):
	#$save_hint.show()
	$save_hint.text = word
	var tween = create_tween()
	tween.tween_property($save_hint,"modulate:a",1,0.2).set_delay(0.2)
	tween.tween_property($save_hint,"modulate:a",0,0.5).set_delay(0.5)

func equip_base_weapon():
	var aquired: Dictionary={}
	aquired["type"]="weapon"
	aquired["main_stat"]="atk"
	aquired["main_stat_value"]=50
	aquired["rarity"]=g.rarity[4]
	aquired["icon"]=g.item_type["weapon"][4][0]
	aquired["level"]=1
	g.equipped.append(aquired)

func save():
	var file=saves.new()
	file.from_g()
	ResourceSaver.save(file,file_path)
	var error = ResourceSaver.save(file,file_path)
	if error==OK:
		save_hint("saved")
	else:
		save_hint("error saving")

func load_data():
	if FileAccess.file_exists(file_path):
		var save_data = ResourceLoader.load(file_path) as saves
		if save_data:
			save_data.to_g()
			save_hint("loaded")
			if save_data.bag.size()<=0 and save_data.equipped.size()<=0:
				equip_base_weapon()
		else:
			save_hint("error loading")
			equip_base_weapon()
	else:
		save_hint("file not found")
		equip_base_weapon()

func _on_cancel_pressed() -> void:
	$exit_window.hide()

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_upgrade_pressed() -> void:
	get_tree().change_scene_to_file(g.UPGRADE)

func _on_sound_pressed() -> void:
	g.sound_on =!g.sound_on
	if g.sound_on:
		$settings_menu/Panel/sound.text ="on"
	else:
		$settings_menu/Panel/sound.text ="off"

func _on_music_pressed() -> void:
	g.music_on =!g.music_on
	if g.music_on:
		$settings_menu/Panel/music.text ="on"
	else:
		$settings_menu/Panel/music.text ="off"

func animate_button_pressed(but:Button):
	var tween = create_tween()
	tween.parallel().tween_property(but,"scale",Vector2.ONE*0.85,0.1)
	if but==$settings:
		if !settings_on:
			tween.parallel().tween_property(but,"rotation_degrees",45,0.1)
			settings_on=true
		else:
			tween.parallel().tween_property(but,"rotation_degrees",0,0.1)
			settings_on=false

func animate_button_released(but:Button):
	var tween = create_tween()
	tween.parallel().tween_property(but,"scale",Vector2.ONE,0.1)

func _on_settings_button_up() -> void:
	animate_button_released($settings)
	if settings_on:
		$settings_menu.show()
	else:
		$settings_menu.hide()

func _on_settings_button_down() -> void:
	animate_button_pressed($settings)

func _on_quit_button_down() -> void:
	animate_button_pressed($quit)

func _on_quit_button_up() -> void:
	animate_button_released($quit)
	try_exit()

func _on_hud_pressed() -> void:
	g.hud = !g.hud
	if g.hud :
		$settings_menu/Panel/hud.text = "on"
	else:
		$settings_menu/Panel/hud.text = "off"
