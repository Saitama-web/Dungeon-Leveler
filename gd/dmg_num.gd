extends Label

var duration = 0.4
var pause_at_end = false

func _ready() -> void:
	var tween = get_tree().create_tween().parallel()
	tween.tween_property(self,"scale",Vector2(1,1),0.15).from(Vector2(2,2))
	tween.tween_property(self,"global_position:y",-60,duration).as_relative().set_delay(0.1)#-20
	#tween.tween_property(self,"modulate:a",0,duration/4)
	tween.finished.connect(Callable(self,"remove"))

func remove():
	if pause_at_end:
		await get_tree().create_timer(0.8).timeout
		queue_free()
	queue_free()
