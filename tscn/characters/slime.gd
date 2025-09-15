extends CharacterBody2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

# state = calm
# if calm: patrol
# patrol-> if enemy detect-> state = aggressive -> timer.stop -> go to attack_range -> attack
# if player !visible and aggressive : start timer and go to attack range for 5 sec
# after 5 sec , state = calm , return to it's own post

var max_hp = 10
var hp :int
var atk = 10

@onready var audio= AudioStreamPlayer2D.new()
var bar = preload(g.P_BAR).instantiate()
const dmg_num = preload(g.DMG_NUM)
const drop = preload(g.DROP)
var speed = 30
var high_speed = 50
var states=["calm","aggressive"]
var state: String
var player_visible = false
var player_in_atk_range = false
var original_pos: int
var patrol_pos = []
var facing_right = true
var patrol_range = 200
var in_patrol_area: bool
var player = null
var direction = 0
var can_attack : bool
var invinsible = false
var animation_override = false
var charging=false
var accumulated_dmg:int=0
var charge_break_threshold : int
var dmg_multiplier =1
var staggering=false

func _ready() -> void:
	add_to_group("enemy")
	hp = max_hp
	charge_break_threshold=max_hp/5
	original_pos = global_position.x
	patrol_pos.append(original_pos-patrol_range)
	patrol_pos.append(original_pos+patrol_range)
	state = states[0]
	in_patrol_area = true
	can_attack=true
	bar.global_position.y+=20
	bar.max_value = max_hp
	bar.value = hp
	bar.for_enemy = true
	add_child(bar)

func _physics_process(delta: float) -> void:
	if hp<=0:
		direction=0
		anim.play("down")
	elif state==states[0]:
		if in_patrol_area:
			patrol()
		else:
			return_to_patrol_area()
	elif state==states[1]:
		if staggering:
			direction=0
			anim.play("idle") #staggering sprite
		else:
			if player_visible:
				if !player_in_atk_range:
					go_to_attack_range()
				else:
					if direction!=0:
						direction=0
					if can_attack:
						can_attack=false
						attack()
	if !animation_override:
		if direction==0:
			$AnimatedSprite2D.play("idle")
		else:
			$AnimatedSprite2D.play("walk")
		
	velocity.x = speed*direction
	move_and_slide()

func hit(raw_dmg):
	if invinsible:
		return
	#if dmg is high enough, charge will break, and will stagger
	var dmg = raw_dmg
	hp = max(0,hp-dmg)
	bar.value = hp
	var dmg_indicator = dmg_num.instantiate()
	dmg_indicator.text=str(dmg)
	#dmg_indicator.global_position.y -= 50
	dmg_indicator.global_position = global_position-Vector2(100,100)
	get_parent().add_child(dmg_indicator)
	if charging:
		accumulated_dmg+=dmg
		if accumulated_dmg>=charge_break_threshold:
			break_charge()
			push(1)
			stagger()
			accumulated_dmg=0
	else:
		push(0)

	if hp<=0:
		$Label.hide()
		bar.hide()
		break_charge()
		anim.play("down")
		animation_override=true
		$CollisionShape2D.disabled=true
		$detection_area.monitoring=false
		$attack_area.monitoring=false
		$remove_timer.start(0.5)
		
func break_charge():
	if charging:
		$charge_timer.stop()
		charging=false

func stagger():
	staggering=true
	dmg_multiplier=2
	$stagger_timer.start(5)

func unstagger():
	staggering = false
	dmg_multiplier=1

func push(num):
	var dir: int
	var value
	var duration
	if num==0:
		value = 10
		duration= 0.1
	else:
		value = 50
		duration = 0.1
	
	if g.player.global_position.x>global_position.x:
		dir=-1
	elif g.player.global_position.x<global_position.x:
		dir = 1
	var tween = get_tree().create_tween()
	tween.tween_property(self,"global_position:x",value*dir,duration).set_trans(Tween.TRANS_SINE).as_relative()
	if !player:
		tween.tween_callback(flip_direction)
		direction=0
	anim.play("hurt")

func attack():
	charge()
	#move_back()
	
func charge():
	if !player_visible:
		return
	charging=true
	$charge_timer.start(3)
	anim.play("charge")
	print("charge")

func move_back():
	player.hit(10,2)
	if !player_visible:
		return
	anim.play("run")
	print("moveback")
	var dir: int
	if facing_right:
		dir = -1
	else:
		dir = 1
	var tween = get_tree().create_tween()
	tween.tween_property(self,"global_position:x",50*dir,0.3).as_relative()
	tween.tween_callback(move_back_callback)

func move_back_callback():
	invinsible=false
	$atk_cd.start(2)

func jump_and_hit_player():
	if !player_visible:
		return
	invinsible=true
	print("hit")
	anim.play("hit")
	var dir: int
	if facing_right:
		dir = 1
	else:
		dir = -1
	var tween = get_tree().create_tween()
	tween.tween_property(self,"global_position:x",50*dir,0.3).as_relative()
	tween.tween_property(self,"global_position:x",-50*(dir),0.4).as_relative()
	tween.tween_callback(move_back)

func go_to_attack_range():
	if !player_visible:
		return
	anim.play("run")
	if player.global_position.x>global_position.x:
		direction = 2
		if !facing_right:
			flip_direction()
	else:
		direction = -2
		if facing_right:
			flip_direction()

func return_to_patrol_area():
	print("returnto partol area")
	if abs(original_pos-global_position.x)>=patrol_range:
		if in_patrol_area:
			in_patrol_area=false
		if original_pos<global_position.x:
			direction = 1
			if !facing_right:
				flip_direction()
		elif original_pos>global_position.x:
			direction=-1
			if facing_right:
				flip_direction()
	else:
		if ! in_patrol_area:
			in_patrol_area = true

func check_distance_from_patrol_area():
	if abs(original_pos-global_position.x)>=patrol_range:
		if in_patrol_area:
			in_patrol_area=false
	else:
		if ! in_patrol_area:
			in_patrol_area = true

func patrol():
	if facing_right:
		if abs(patrol_pos[1]-global_position.x)>5:
			direction = 1
		else:
			direction=0
			if $in_patrol_wait_timer.is_stopped():
				$in_patrol_wait_timer.start(5)
	else:
		if abs(global_position.x-patrol_pos[0])>5:
			direction=-1
		else:
			direction=0
			if $in_patrol_wait_timer.is_stopped():
				$in_patrol_wait_timer.start(5)

func flip_direction():
	facing_right=!facing_right
	$AnimatedSprite2D.flip_h=!$AnimatedSprite2D.flip_h
	$detection_area.rotate(PI)
	$attack_area.rotate(PI)

func _on_in_patrol_wait_timer_timeout() -> void:
	if facing_right:
		flip_direction()
		direction = -1
	else:
		flip_direction()
		direction = 1

func _on_hurt_timer_timeout() -> void:
	pass # Replace with function body.

func _on_atk_cd_timeout() -> void:
	can_attack=true

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body
		player_visible=true
		state = states[1]
		animation_override=true
		if !$aggressive_timer.is_stopped():
			$aggressive_timer.stop()

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body==player:
		player = null
		player_visible=false
		$aggressive_timer.start(5)
		break_charge()

func _on_attack_area_body_entered(body: Node2D) -> void:
	if player and body==player:
		player_in_atk_range = true

func _on_attack_area_body_exited(body: Node2D) -> void:
	if player and body==player:
		player_in_atk_range= false

func _on_aggressive_timer_timeout() -> void:
	if !player_visible:
		state = states[0]
		check_distance_from_patrol_area()
		animation_override=false

func _on_charge_timer_timeout() -> void:
	charging=false
	jump_and_hit_player()

func _on_stagger_timer_timeout() -> void:
	unstagger()
	can_attack=true

func _on_remove_timer_timeout() -> void:
	queue_free()
