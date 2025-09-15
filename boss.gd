extends CharacterBody2D
var attack_interval = 5.0
@onready var anim: AnimationPlayer = $animation/AnimationPlayer
@onready var bar: ProgressBar = $Node2D/CanvasLayer/hp_bar
const dmg_num = preload("res://tscn/gui/dmg_num.tscn")
@export var attacks:bool = true


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var max_hp := 1000
var hp:int
var atk = 2
var player = null
var in_attack_range = false

func _ready() -> void:
	hp=max_hp
	bar.max_value=max_hp
	update_bar()
	add_to_group("enemy")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()

func _on_detect_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		in_attack_range=true
		if player==null:
			$Node2D/CanvasLayer/hp_bar.show()
			$shock_timeer.start(1.5)
			player = body
		else:
			attack()

var dmg_num_range=[[-50,50],[0,100]]

func hit(a:int):
	await get_tree().create_timer(0.1).timeout
	hp-=a
	show_dmg(a,dmg_num_range)
	update_bar()
	if hp<=0:
		queue_free()
	if g.player.global_position>global_position:
		$hit.position.x = 50
	else:
		$hit.position.x = -50
	$hit.play("hit")
	var tween = get_tree().create_tween()
	tween.tween_property($Sprite2D,"material:shader_parameter/flash_strength",1.0,0.05)
	tween.tween_property($Sprite2D,"material:shader_parameter/flash_strength",0.0,0.05).set_delay(0.05)

func show_dmg(num:int,abc:Array):
	var dmg = dmg_num.instantiate()
	dmg.text=str(num)
	dmg.position = Vector2(randi_range(abc[0][0],abc[0][1])-50,randi_range(abc[1][0],abc[1][1])-25)
	$Node2D.add_child(dmg)

func update_bar():
	if hp>(max_hp-(99.6*max_hp/100.0)):
		bar.value=99.6*hp/100.0
	else:
		bar.value=hp

func attack():
	if in_attack_range and attacks:
		if $attack_interval.is_stopped():
			anim.play("attack")
			$Timer.start(0.78)
			$attack_interval.start(attack_interval)
			$hit_timer.start(0.9)

func _on_detect_area_body_exited(body: Node2D) -> void:
	if body == player:
		in_attack_range = false

func _on_timer_timeout() -> void:
	$effects/explosion.play("explode")

func _on_attack_interval_timeout() -> void:
	attack()

func _on_shock_timeer_timeout() -> void:
	attack()

func _on_hit_timer_timeout() -> void:
	if player:
		if in_attack_range:
			player.hit(atk,2)
			player.camera_shake(2)
