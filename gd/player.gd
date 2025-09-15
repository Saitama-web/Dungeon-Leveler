extends CharacterBody2D

#region New Code Region
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var bar_pos: Node2D = $bar_position
@onready var bar: ProgressBar = $CanvasLayer/Control/hp_bar
var na = ["atk1","atk2"]
const dmg_num = preload(g.DMG_NUM)
var sound=[
	preload("res://assets/sounds/sword-sound.mp3"),
	preload("res://assets/sounds/sword-sound_.mp3"),
	preload("res://assets/sounds/sword-stab.mp3"),
	preload("res://assets/sounds/blank.mp3"),
	preload("res://sounds/MonsterHit_Punch.ogg")
	
]
var enemies =[]
var normal_dmg : =0.0
var total_dmg:=0.0
var skill_dmg :=0.0
var burst_dmg :=0.0
var won=false
var lost= false
var total_def:int
var skill_cd = 1.0
var burst_cd = 0.5
var max_hp : =0
var hp : =0
#var def:=0.0
var attacking = false
var constant = 0.2
var can_skill = true
var can_burst = true
var facing_right = true
var speed = 200
var moving = false
var dash_cd = 2.0
var dashing = false
var can_dash = true
var chest = null
var push = false
var crit_rate = 0.0
var crit_dmg = 50.0
var critical_hit = false
#var ready_=false
var impact_pause = 0.2+0.15
var can_stop = true
var down = false
var resistance = 0.0
var na_multi = 44.0
#var base_hp = 0
#var base_atk = 0
#var base_def = 0
#endregion

func _ready() -> void:
	max_hp = roundi(g.base_hp+g.added_hp)
	hp=max_hp
	total_def=roundi(g.base_def+g.added_def)
	normal_dmg=g.base_atk+g.added_atk
	#print(g.base_atk)
	#print(g.added_atk)
	total_dmg=normal_dmg
	skill_dmg=normal_dmg*2.0
	burst_dmg=normal_dmg*5.0
	
	add_to_group("player")
	if bar.has_theme_stylebox_override("fill"):
		bar.remove_theme_stylebox_override("fill")
		var a = StyleBoxFlat.new()
		bar.add_theme_stylebox_override("fill",a)
		a.bg_color=bar.p_color
		a.corner_detail=8
		a.border_width_bottom=5
		a.border_width_top=5
		a.border_width_left=5
		a.border_width_right=0
		a.border_color=Color(0,0,0,1)
		a.border_blend=false
		a.corner_radius_bottom_left=5
		a.corner_radius_bottom_right=5
		a.corner_radius_top_left=5
		a.corner_radius_top_right=5
		a.anti_aliasing=false
	bar.max_value=hp
	bar.value=bar.max_value
	bar.position.x += bar.size.x/2*scale.x
	$CanvasLayer/Control/hp.text = str(hp)+"/"+str(max_hp)
	$CanvasLayer/Control/level.text = "Lv "+str(g.player_level)
	
	z_index=0
	$CanvasLayer/buttons/skill_node/skill_time.hide()
	$CanvasLayer/buttons/burst_node/burst_time.hide()
	$CanvasLayer/buttons/dash_node/dash_time.hide()
	$CanvasLayer/buttons/skill_node/skill/TextureProgressBar.max_value = skill_cd
	$CanvasLayer/buttons/burst_node/burst/TextureProgressBar.max_value = burst_cd
	$CanvasLayer/buttons/dash_node/dash/TextureProgressBar.max_value = dash_cd
	#$CanvasLayer/buttons/attack/TextureProgressBar.max_value = 10.0
	#$CanvasLayer/buttons/attack/TextureProgressBar.value = 0
	$CanvasLayer/buttons/skill_node/skill/TextureProgressBar.value = 0
	$CanvasLayer/buttons/burst_node/burst/TextureProgressBar.value = 0
	$CanvasLayer/buttons/dash_node/dash/TextureProgressBar.value = 0
	toggle_hud(g.hud)

func _on_unpauser_timeout() -> void:
	get_tree().paused=false
	can_stop=true
	critical_hit=false

var repeats = 2
var burst_repeats = 5
var loop = 5
func skill_display():
	if g.sound_on:
		$AudioStreamPlayer2D.volume_db = -1
	repeats = 2
	repeat()
	$Node2D/skill.rotate(-PI/4)

func skill_visual(jnlk):
	if int(jnlk*10.0)%10==0:
		if int(jnlk*10)%20!=0:
			$Node2D/skill.rotate(PI/4)
		$Node2D/skill.play("slash1")
	if !enemies.is_empty():
		$AudioStreamPlayer2D.stream=sound[4]
		if randi_range(0,100)<crit_rate:
			dmg = dmg*int(crit_dmg/50.0)
			critical_hit=true
		for enemy in enemies:
			enemy.hit(dmg)
	else:
		$AudioStreamPlayer2D.stream=sound[3]
	if g.sound_on:
		$AudioStreamPlayer2D.play()

func repeat():
	if repeats>0:
		skill_visual(repeats)
	else:
		attacking=false
		$timer/repeat_timer.stop()
	repeats-=0.5
	$timer/repeat_timer.start(0.1)

func repeat2():
	if enemy1:
		$AudioStreamPlayer2D.stream=sound[4]
		if randi_range(0,100)<crit_rate:
			dmg = dmg*int(crit_dmg/50.0)
			critical_hit=true
		enemy1.hit(2)
		loop-=1
		if loop>0:
			$timer/repeat_timer2.start(0.1)
		else:
			$projectile/CollisionShape2D.disabled=true
			$timer/repeat_timer2.stop()
	else:
		if !$timer/repeat_timer2.is_stopped():
			$timer/repeat_timer2.stop()
		$AudioStreamPlayer2D.stream=sound[3]
	if g.sound_on:
		$AudioStreamPlayer2D.play()

var dmg = 0

func reset_pos():
	$projectile.position.x = 100
	$Node2D/skill.position.x = 100

func burst_visual():
	loop = burst_repeats
	repeat2()

func attack():
	if Input.is_action_just_pressed("normal"):
		animate_tbutton_press($CanvasLayer/buttons/attack_node)
		if !attacking:
			#$AudioStreamPlayer2D.volume_db = -1
			critical_hit=false
			if facing_right:
				velocity.x = 200
			else:
				velocity.x = -200
			var tween = get_tree().create_tween()
			tween.tween_property(self,"velocity:x",0,0.1)
			attacking=true
			$attack_duration.start(0.5)
			anim.play(na[0])
			if total_dmg<10:
				var cr = int(int(abs(total_dmg)*100)%100)
				if randi_range(0,100)<cr:
					dmg = ceili(total_dmg)
				else:
					dmg = floori(total_dmg)
			else:
				dmg = roundi(total_dmg)
			#dmg = int(total_dmg) #44%
			#dmg = total_dmg
			if !enemies.is_empty():
				if randi_range(0,100)<crit_rate:
					print("crit")
					dmg = dmg*int(crit_dmg/50.0)
					critical_hit=true
				else:
					critical_hit=false
				$AudioStreamPlayer2D.stream=sound[4]
				for enemy in enemies:
					enemy.hit(dmg)
			elif chest:
				await get_tree().create_timer(0.1).timeout
				chest.open()
			else:
				$AudioStreamPlayer2D.stream=sound[3]
			if g.sound_on:
				$AudioStreamPlayer2D.play()
	elif Input.is_action_just_pressed("skill"):
		animate_tbutton_press($CanvasLayer/buttons/skill_node)
		if can_skill:
			critical_hit=false
			$CanvasLayer/buttons/skill_node/skill_time.show()
			$CanvasLayer/buttons/skill_node/skill/TextureProgressBar.value=skill_cd
			$skill_timer.start(skill_cd)
			can_skill=false
			attacking=true
			anim.play("atk1")
			dmg = 1#roundi(skill_dmg)
			skill_display()
			$attack_duration.start(0.5)
	elif Input.is_action_just_pressed("burst"):
		animate_tbutton_press($CanvasLayer/buttons/burst_node)
		if can_burst:
			$projectile/CollisionShape2D.disabled=false
			critical_hit=false
			$CanvasLayer/buttons/burst_node/burst_time.show()
			$CanvasLayer/buttons/burst_node/burst/TextureProgressBar.value=burst_cd
			$burst_timer.start(burst_cd)
			can_burst=false
			anim.play("atk4")
			$Node2D/skill.play("slash3")
			
			var tween = get_tree().create_tween()
			tween.tween_property($Node2D/skill,"rotation",1000,1.5).from(0)
			tween.parallel().tween_property($Node2D/skill,"position:x",500,1.5).from(100)
			tween.parallel().tween_property($projectile,"position:x",500,1.5).from(100)
			tween.tween_callback(reset_pos)
			attacking=true
			$attack_duration.start(0.4)

func movement():
	if Input.is_action_pressed("left") and !freeze:
		if facing_right:
			flip()
			facing_right = false
		velocity.x = -speed
		moving = true
		anim.play("walk")
	elif Input.is_action_pressed("right") and !freeze:
		if !facing_right:
			flip()
			facing_right=true
		velocity.x = speed
		moving = true
		anim.play("walk")
	elif (Input.is_action_just_released("left") or Input.is_action_just_released("right")) and !freeze:
		moving = false
		anim.play("idle")
		velocity.x = 0
	elif !attacking or !hurt:
		anim.play("idle")

#func movement():
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = -800.0
	#
	#var direction := Input.get_axis("left", "right")
	#dir = direction
	#if direction:
		#anim.play("walk")
		#velocity.x = direction * speed
		#if direction>0:
			#moving=2
			#if anim.flip_h:
				#anim.flip_h=false
				#$Node2D/Area2D.rotate(PI)
				#$Node2D/attack_area.rotate(PI)
				#$Node2D/skill.position.x = 10
				#$Node2D/skill2.position.x = 20
		#else:
			#moving=1
			#if !anim.flip_h:
				#anim.flip_h=true
				#$Node2D/Area2D.rotate(PI)
				#$Node2D/attack_area.rotate(PI)
				#$Node2D/skill.position.x = -20
				#$Node2D/skill2.position.x = -10
	#elif !hurt:
		#anim.play("idle")
		#if moving!=0:
			#moving=0
			#velocity.x = 0
	#move_and_slide()

func end_dashing():
	dashing=false

func update_icon():
	if !can_skill:
		$CanvasLayer/buttons/skill_node/skill_time.text=str(snapped($skill_timer.time_left,0.1))
		$CanvasLayer/buttons/skill_node/skill/TextureProgressBar.value = snapped($skill_timer.time_left,0.01)
	if !can_burst:
		$CanvasLayer/buttons/burst_node/burst_time.text=str(snapped($burst_timer.time_left,0.1))
		$CanvasLayer/buttons/burst_node/burst/TextureProgressBar.value = snapped($burst_timer.time_left,0.01)
	if !can_dash:
		$CanvasLayer/buttons/dash_node/dash_time.text=str(snapped($dash_cd.time_left,0.1))
		$CanvasLayer/buttons/dash_node/dash/TextureProgressBar.value = snapped($dash_cd.time_left,0.01)

func _physics_process(delta: float) -> void:
	if !is_on_floor():
		velocity.y += get_gravity().y *5 * delta
	else:
		if !freeze:
			attack()
		if !attacking:
			movement()
	move_and_slide()
	update_icon()
	if !attacking and !moving and !hurt:
		anim.play("idle")

func defence_dmg_filter(raw_dmg,enemy_level):
	var dmgs = int(raw_dmg*def_multi(enemy_level)*res_multi())
	return dmgs

func push_back(force):
	var tween = get_tree().create_tween()
	if force ==1:
		tween.tween_property(self,"velocity",Vector2(-500,0),0.1)
	else:
		tween.tween_property(self,"velocity",Vector2(-500,0),0.15)
	tween.tween_property(self,"velocity",Vector2(0,0),0.2)

func res_multi():
	var res = resistance/100.0
	var ret:float
	if res<0:
		ret = 1+(res/2.0)
	elif res<0.75:
		ret = 1-res
	elif res>=0.75:
		ret = 1.0/(4.0*res+1)
	return ret

func def_multi(enemy_level):
	var ret: float
	ret = (enemy_level+100)/float(enemy_level+200+g.player_level)
	return ret
var hurt :=false
var freeze = false

func toggle_hud(on:bool):
	if on:
		$CanvasLayer/buttons.visible = true
	else:
		$CanvasLayer/buttons.visible = false

func hit(raw_dmg,force):
	var dmgs = raw_dmg
	anim.play("hurt")
	hurt=true
	freeze = true
	$timer/hurt_duration.start(0.20)
	$timer/freeze_timer.start(0.50)
	var tween = get_tree().create_tween()
	tween.tween_property($AnimatedSprite2D,"material:shader_parameter/flash_strength",1.0,0.05).set_delay(0.25)
	tween.tween_property($AnimatedSprite2D,"material:shader_parameter/flash_strength",0.0,0.05).set_delay(0.05)
	tween.tween_property($AnimatedSprite2D,"material:shader_parameter/flash_strength",1.0,0.05).set_delay(0.15)
	tween.tween_property($AnimatedSprite2D,"material:shader_parameter/flash_strength",0.0,0.05).set_delay(0.05)
	if force>0:
		push_back(force)
	if dmgs<=0:
		return
	hp-=dmgs
	if hp<=0:
		if g.sound_on:
			$AudioStreamPlayer2D.stream=sound[2]
			$AudioStreamPlayer2D.volume_db = -1
			
			$AudioStreamPlayer2D.play()
		handle_lost()
	else:
		if g.sound_on:
			$AudioStreamPlayer2D.stream=sound[randi_range(0,1)]
			$AudioStreamPlayer2D.volume_db = -1
			$AudioStreamPlayer2D.play()
	
	var dmg_indicator = dmg_num.instantiate()
	dmg_indicator.text=str(dmgs)
	bar_pos.add_child(dmg_indicator)
	bar.value-=dmgs
	$CanvasLayer/Control/hp.text = str(hp)+"/"+str(max_hp)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		enemies.append(body)
	if body.is_in_group("chest"):
		chest = body

func _on_area_2d_body_exited(body: Node2D) -> void:
	if enemies.has(body):
		enemies.erase(body)
	if chest == body:
		chest = null

func reset_atk_timer():
	$attack_timer.stop()
	$skill_timer.stop()
	$burst_timer.stop()
	can_skill=true
	can_burst=true

func handle_lost():
	get_parent().get_parent().toggle_choice_panel("on")
	hide()
	get_tree().paused=true

func reset_hp():
	hp = roundi(g.base_hp+g.added_hp)
	bar.value=bar.max_value

func _on_attack_duration_timeout() -> void:
	attacking=false

func flip():
	anim.flip_h =!anim.flip_h
	$Area2D.rotate(PI)
	$Node2D.rotate(PI)

func _on_skill_timer_timeout() -> void:
	can_skill = true
	attacking= false
	$CanvasLayer/buttons/skill_node/skill_time.hide()
	$CanvasLayer/buttons/skill_node/skill/TextureProgressBar.value = 0

func _on_burst_timer_timeout() -> void:
	can_burst = true
	attacking=false
	$CanvasLayer/buttons/burst_node/burst_time.hide()
	$CanvasLayer/buttons/burst_node/burst/TextureProgressBar.value = 0

func _on_dash_cd_timeout() -> void:
	can_dash=true
	$CanvasLayer/buttons/dash_node/dash_time.hide()
	$CanvasLayer/buttons/dash_node/dash/TextureProgressBar.value = 0

func _on_delay_timeout() -> void:
	get_tree().paused=true

func animate_button_press(button : Node2D):
	var tween = get_tree().create_tween()
	tween.tween_property(button,"scale",Vector2.ONE*0.8,0.1)

func animate_button_rel(button : Node2D):
	var tween = get_tree().create_tween()
	tween.tween_property(button,"scale",Vector2.ONE,0.1)

func animate_tbutton_press(button : Node2D):
	var tween = get_tree().create_tween()
	tween.tween_property(button,"scale",Vector2.ONE*0.8,0.1)
	tween.tween_property(button,"scale",Vector2.ONE,0.1)

#func animate_tbutton_rel(button : TextureButton):
	#var tween = get_tree().create_tween()
	#tween.tween_property(button,"scale",Vector2.ONE,0.1)

func _on_right_pressed() -> void:
	animate_button_press($CanvasLayer/buttons/right_node)

func _on_right_released() -> void:
	animate_button_rel($CanvasLayer/buttons/right_node)

func _on_left_pressed() -> void:
	animate_button_press($CanvasLayer/buttons/left_node)

func _on_left_released() -> void:
	animate_button_rel($CanvasLayer/buttons/left_node)

@warning_ignore("unused_parameter")
func camera_shake(num:int):
	pass

func _on_hurt_duration_timeout() -> void:
	hurt = false

func _on_freeze_timer_timeout() -> void:
	freeze=false

func _on_repeat_timer_timeout() -> void:
	repeat()

var enemy1 = null
func _on_projectile_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		enemy1 = body
		burst_visual()

func _on_repeat_timer_2_timeout() -> void:
	repeat2()
