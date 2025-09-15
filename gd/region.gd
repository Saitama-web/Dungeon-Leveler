extends Control

#region New Code Region
const player_ = preload(g.PLAYER)
const dummy_ = preload(g.DUMMY)
const enemy_ = preload(g.ENEMY)
const boss_ = preload(g.BOSS)
const chest_ = preload(g.CHEST)
@onready var choice_panel: Panel = $CanvasLayer2/choice_panel

var total_enemy = []
var remaining_enemy = 0
var enemy_killed = 0  #wave
var total_enemy_killed = 0 #floor
var wave_cd = 2
var enemy_spawned = 0
var can_begin_wave =false
var wave_counter = 0
var wave_cleared = false
var player
var current_camera_pos=0
var total_enemy_count = 0
var cam_pos = [570,1650]
#var camera_in_boss_area = false
var once_=false
var can_spawn_wave = true
var boss_killed = false
var is_mini_boss = false
var is_main_boss = false
var is_super_boss = false
var music_playing = false
@onready var music = preload("res://assets/sounds/music.mp3")
#endregion

func _ready() -> void:
	if OS.get_name()=="Android":
		get_tree().root.connect("go_back_requested",_on_back_pressed)
		get_tree().quit_on_go_back = false
	randomize()
	spawn_player()
	#$Camera2D.global_position.x = 570
	$CanvasLayer2/popup.hide()
	choice_panel.scale = Vector2.ONE*1.5
	choice_panel.modulate.a = 0
	choice_panel.hide()
	$go_prompted.hide()
	$CanvasLayer2/back.show()
	$CanvasLayer2/Panel/Label.text = "sub-region "+str(g.current_floor)
	#camera_in_boss_area=false
	$CanvasLayer2/choice_panel/store_choice.hide()

func spawn_player():
	var a = player_.instantiate()
	a.position = $Marker2D.position
	player = a
	$spawns.add_child(a)
	$Camera2D.reparent(a)
	g.player=player

func _on_menu_pressed() -> void:
	g.save=true
	get_tree().change_scene_to_file(g.MAIN)

#func _on_next_pressed() -> void:
	#update_floor()

func _on_back_pressed() -> void:
	if get_tree().paused:
		get_tree().paused=false
	g.save = true
	get_tree().change_scene_to_file(g.MAIN)

func _on_revive_pressed() -> void:
	if g.gem>0:
		g.gem-=1
		get_tree().paused=false
		player.reset_hp()
		toggle_choice_panel("off")
		player.show()
	else:
		#save gameplay
		$CanvasLayer2/choice_panel/store_choice.show()

func toggle_choice_panel(switch:String):
	if switch=="on":
		choice_panel.show()
		var tween = choice_panel.create_tween()
		tween.parallel().tween_property(choice_panel,"modulate:a",1,0.5)
		tween.parallel().tween_property(choice_panel,"scale",Vector2.ONE,0.2)
	else:
		var tween = choice_panel.create_tween()
		tween.parallel().tween_property(choice_panel,"modulate:a",0,0.2)
		tween.parallel().tween_property(choice_panel,"scale",Vector2.ONE*1.5,0.2)
		tween.tween_callback(hide_choice_panel)

func hide_choice_panel():
	choice_panel.hide()

func _on_die_pressed() -> void:
	get_tree().paused=false
	_on_back_pressed()

func _on_store_pressed() -> void:
	g.last_scene = g.FLOOR
	get_tree().change_scene_to_file(g.STORE)


func _on_spawn_reward_pressed() -> void:
	for i in range(10):
		var b = preload("res://tscn/objects/drop.tscn").instantiate()
		b.position=player.position+Vector2(100,25)
		b.type="item"
		add_child(b)
		await get_tree().create_timer(0.05).timeout
