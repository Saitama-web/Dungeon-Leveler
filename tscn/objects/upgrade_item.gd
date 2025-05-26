extends TextureRect

#region New Code Region
var icon : Texture2D
var required:int
var total: int
#endregion

func _ready() -> void:
	if icon:
		call_deferred("set_texture",icon)
	$availability.text = str(total)+"/"+str(required)
