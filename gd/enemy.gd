extends CharacterBody2D

#region New Code Region
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var audio= AudioStreamPlayer2D.new()
const p_bar = preload(g.P_BAR)
const dmg_num = preload(g.DMG_NUM)
const drop = preload(g.DROP)
var sound=[
	preload("res://assets/sounds/sword-sound.mp3"),
	preload("res://assets/sounds/sword-sound_.mp3"),
	preload("res://assets/sounds/sword-stab.mp3"),
	preload("res://assets/sounds/blank.mp3"),
	preload("res://assets/sounds/summon.mp3")
]
var max_atk = 0
var atk = 1
var max_hp = 5
var hp = 0
var max_def = 0
var def = 0
var attacking = false
var bar = p_bar.instantiate()
var z_index_options = [1,-1]
var hurt = false
var hurt_duration = 0.5
var speed = 50#100
var atk_cd = 3#1.6
var level : int = 1
var can_attack = false
var facing_right = false
var can_move = false
var atk_in_cd = false
var can_hurt = true
var move_to_atk = true
var once = true
var patrol_range:int = 200
var follow_range:int = 500
var states = ["idle","patrol","sus","alert","follow","attack","sleep"]
#endregion

var drop_items_type = ["helmet","armour","boot","weapon","pendant","glove"]
var drop_items_rarity = [1,2,3] #luck depends on enemy level


#inc enemy but reduce hit occurences

func base_hp_calculate(enemy_level:int):
	var digit : float = 0.0
	for i in range(100):
		if i==0:
			digit+=5
		elif i<=10:
			digit+=5
		elif i<=20:
			digit+=5
		elif i<=40:
			digit+=10
		elif i<=80:
			digit+=20
		elif i<=90:
			digit+=50
		elif i<=98:
			digit+=100
		else:
			digit+=400
		if i==(enemy_level-1):
			return digit

func base_atk_calculate(enemy_level:int):
	var digit : float = 0.0
	for i in range(100):
		if i==0:
			digit+=2
		elif i<=10:
			digit+=0.2
		elif i<=20:
			digit+=0.5
		elif i<=40:
			digit+=1
		elif i<=80:
			digit+=2
		elif i<=90:
			digit+=3
		elif i<=96:
			digit+=5
		else:
			digit+=10
		if i==(enemy_level-1):
			return digit

func set_enemy_stats(enemy_level: int):
	max_hp = 11*base_hp_calculate(enemy_level)
	max_atk = 22*base_atk_calculate(enemy_level)
	max_def = max_atk*2

var resistance = 10.0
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

func def_multi():
	var ret: float
	ret = (g.player_level+100)/float(g.player_level+200+level)
	return ret

func actual_dmg(raw_dmg):
	var dmg = int(raw_dmg*def_multi()*res_multi())
	return dmg

func despawn():
	drop_items()
	get_parent().get_parent().enemy_killed +=1
	get_parent().get_parent().total_enemy_killed +=1
	g.bones+=1
	await get_tree().process_frame
	queue_free()

func flip():
	anim.flip_h =!anim.flip_h

func drop_chances():
	var drop_chance = [0,1,2]
	if level>70:
		return drop_chance.pick_random()
	elif level>30:
		return drop_chance[randi_range(0,1)]
	else:
		var rn = randi_range(0,100)
		if rn<10:
			return 1
		else:
			return 0

func drop_items():
	#for i in range(randi_range(0,5)):
	for i in range(level):
		var a = drop.instantiate()
		a.position=position
		a.type="coin"
		a.enemy_level=level
		get_parent().add_child(a)
	for i in range(drop_chances()):
		var a = drop.instantiate()
		a.position = position
		a.type = "item"
		a.enemy_level=level
		get_parent().add_child(a)

func spawn_wish():
		var a = drop.instantiate()
		a.position=position
		a.type="wish"
		get_parent().add_child(a)



func move():
	if facing_right:
		velocity.x = speed
	else:
		velocity.x = -speed
	anim.play("walk")

func _ready() -> void:
	add_to_group("enemy")
	set_enemy_stats(level)
	$Label.text="Lv. "+str(level)
	atk = max_atk
	def = max_def
	hp = max_hp
	bar.max_value = max_hp
	bar.value = hp
	bar.for_enemy = true
	add_child.call_deferred(bar)
	get_parent().add_child.call_deferred(audio) #bug
	audio.process_mode=Node.PROCESS_MODE_ALWAYS
	z_index=z_index_options.pick_random()
	if g.sound_on:
		audio.stream=sound[4]
		audio.play()
	facing_right=false
	flip()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += get_gravity().y * delta *4
		velocity.x = 0
		anim.play("idle")
	elif !hurt:
		if g.player.global_position.x>global_position.x:
			if !facing_right:
				flip()
				facing_right = true
		elif g.player.global_position.x<global_position.x:
			if facing_right:
				flip()
				facing_right = false
			
		if abs(g.player.global_position.x-global_position.x)>100:
			can_move = true
			if !move_to_atk:
				move_to_atk=true
			move()
		elif !atk_in_cd and !can_move:
			if move_to_atk:
				$atk_cd.start(0.5)
				move_to_atk=false
				atk_in_cd=true
			else:
				atk_in_cd=true
				$atk_cd.start(atk_cd)
				velocity.x = 0
				can_move = false
				can_attack=true
				attack()
		else:
			if !attacking:
				can_move=false
				can_attack=false
				velocity.x = 0
				anim.play("idle")
	else:
		anim.play("hurt")
	move_and_slide()

func can_hurt_():
	once = true
	can_hurt=false

func attack():
	var dmg = 0
	if !attacking:
		anim.play("atk1")
		dmg = atk
		attacking=true
		$attack_duration.start(0.4)
		await get_tree().create_timer(0.2).timeout
		g.player.hit(dmg,level)

func hit(raw_dmg):
	var dmg = actual_dmg(raw_dmg)
	#$hurt_timer.stop()
	if !hurt:
		hurt = true
		can_hurt=true
		$hurt_timer.start(hurt_duration)
	if g.player:
		if g.player.global_position.x>global_position.x:
			velocity.x=-100
		elif g.player.global_position.x<global_position.x:
			velocity.x = 100
		var tween = get_tree().create_tween()
		tween.tween_property(self,"velocity:x",0,0.5)
	hp = max(0,hp-dmg)
	var dmg_indicator = dmg_num.instantiate()
	dmg_indicator.text=str(dmg)
	dmg_indicator.position.y -= 50
	add_child(dmg_indicator)

	if hp==0:
		dmg_indicator.reparent(get_parent().get_parent())
		if g.sound_on:
			audio.stream = sound[2]
			audio.volume_db = -1
			audio.play()
		despawn()
	else:
		bar.value = hp
		if g.sound_on:
			audio.stream = sound[randi_range(0,1)]
			audio.volume_db = -1
			audio.play()

func _on_hurt_timer_timeout() -> void:
	hurt = false

func _on_attack_duration_timeout() -> void:
	attacking = false

func _on_atk_cd_timeout() -> void:
	atk_in_cd=false
