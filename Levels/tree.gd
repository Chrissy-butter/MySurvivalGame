extends StaticBody2D

const apple_texture = preload("res://Cute_Fantasy/Icons/No Outline/apple.png")
var health := 3:
	set(value):
		health = value
		if health <= 0 and alive:
			$Sprite2D.hide()
			$Stump.show()
			var shape = RectangleShape2D.new()
			shape.size = Vector2(12,6)
			$CollisionShape2D.shape = shape
			alive = false
			
@export var wood : ItemData
@export var apple : ItemData

var alive : bool = true

var world_item_scene : PackedScene = preload("res://Items/world_item.tscn")


func _ready() -> void:
	create_apples(randi_range(0,3))

func flash():
	var tween = get_tree().create_tween()
	tween.tween_property($Sprite2D.material, 'shader_parameter/progress', 1.0,0.2)
	tween.tween_property($Sprite2D.material, 'shader_parameter/progress', 0.0,0.4)
	
func create_apples(num: int):
	if health > 0:
		var apple_markers = $ApplePositions.get_children().duplicate(true)
		for i in num:
			var pos_marker = apple_markers.pop_at(randi_range(0, apple_markers.size()-1))
			var sprite = Sprite2D.new()
			sprite.texture = apple_texture
			$Apples.add_child(sprite)
			sprite.position = pos_marker.position

func get_apple():
	if alive:
		_drop_item(wood)
	
	if $Apples.get_children():
		_drop_item(apple)
		$Apples.get_children().pick_random().queue_free()

func reset():
	for apple in $Apples.get_children():
		apple.queue_free()
	create_apples(randi_range(0,3))
	
	
func _drop_item(item : ItemData):
	if not item:
		return
	
	var world_item = world_item_scene.instantiate()
	get_parent().add_child(world_item)
		# Small random offset so items don't stack exactly
	world_item.global_position = global_position + Vector2(randf_range(-15, 15), 15)  
	world_item.set_item(item)
