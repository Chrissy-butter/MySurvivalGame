@tool
extends StaticBody2D

var size: int
var style: int

func _ready() -> void:
	size = randi_range(0, $Decornowater.hframes - 1)
	style = randi_range(0, $Decornowater.vframes - 1)
	$Decornowater.frame_coords = Vector2(size, style)
	$CollisionShape2D.disabled = true
	z_index = -1
	
