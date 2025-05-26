extends Node2D

var base_hp = 21.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#for i in range(10):
		#print(randi_range(1,3))
	#for i in range(51,150):
		#print(str(i)+"   "+str(i*abs(50-i)))
		pass
#enemy
func base_hp_calculate(level:int):
	var digit : float = 0.0
	for i in range(100):
		if i==0:
			digit+=5
		elif i<=10:
			digit+=2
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
		if i==(level-1):
			return digit

func base_atk_calculate(level:int):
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
		if i==(level-1):
			return digit
		#print(str(i+1)+" "+str(digit))
#player
func calculate(level:int):
	var digit : float = 0.0
	for i in range(100):
		if i==0:
			digit+=5
		elif i<=10:
			digit+=2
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
		#if i==(level-1):
			#return digit
		print(str(i+1)+" "+str(digit))

func level_multi_calculate(level:int):
	var digit : float = 1.0
	for i in range(100):
		if i==0:
			digit=1.0
		else:
			digit+=0.1
		#if i==(level-1):
			#return digit
		
		print(str(i+1)+" "+str(digit))
			
func _on_button_pressed() -> void:
	var level = randi_range(1,100)
	var multiplier = level_multi_calculate(level)
	#var hp = base_hp * multiplier
	#print(str(level)+" "+str(hp))
