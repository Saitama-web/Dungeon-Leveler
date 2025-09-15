extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tweener()
var n:int
func printer(num:int):
	if n!=num and (num%100==0):
		print(num)
		n=num

func tweener():
	var tween = create_tween()
	tween.tween_method(printer,30,100,1)
	tween.parallel().tween_method(printer,230,300,1)
	tween.tween_method(printer,430,500,1)
