extends StaticBody2D

var soil_grid_cell: Vector2i
var age: float
var max_age: int
var grow_speed: float

var world_item_scene : PackedScene = preload("res://Items/world_item.tscn")
var plant_resource : ItemData

var plant_data = {
	Global.Seeds.CORN: {
		'texture': preload("res://Cute_Fantasy/Crops/corn.png"), 
		'grow speed': 1,
		'max age': 3,
		'plant_resource': preload("res://Items/Consumable/corn.tres")},
	Global.Seeds.TOMATO: {
		'texture': preload("res://Cute_Fantasy/Crops/tomatoes.png"),
		'grow speed': 0.8,
		'max age': 3,
		'plant_resource': preload("res://Items/Consumable/tomato.tres")},
	Global.Seeds.PUMPKIN: {
		'texture': preload("res://Cute_Fantasy/Crops/pumpkin.png"),
		'grow speed': 0.4,
		'max age': 3,
		'plant_resource': preload("res://Items/Consumable/pumpkin.tres")}
} 



func setup(seed_enum: Global.Seeds, grid_coord: Vector2i):
	soil_grid_cell = grid_coord
	$Sprite2D.texture = plant_data[seed_enum]['texture']
	max_age = plant_data[seed_enum]['max age']
	grow_speed = plant_data[seed_enum]['grow speed']
	plant_resource = plant_data[seed_enum]['plant_resource']
	
func grow(watered: bool):
	if watered:
		age = min(age + grow_speed, max_age)
		$Sprite2D.frame = int(age)


func _on_area_2d_body_entered(_body: Node2D) -> void:
	if age == max_age:
		call_deferred("_harvest_crop")
	
func _harvest_crop():
		_drop_item(plant_resource)
		queue_free()
		
func _drop_item(item : ItemData):
	if not item:
		return
	
	var world_item = world_item_scene.instantiate()
	get_parent().add_child(world_item)
		# Small random offset so items don't stack exactly
	world_item.global_position = global_position + Vector2(randf_range(-15, 15), 15)  
	world_item.set_item(item)
