extends Control

var current_fish_item: ItemData
var world_item_scene: PackedScene = preload("res://Items/world_item.tscn")
var active_tween: Tween
var fish_active := false

# Array of possible fish items (set these in the inspector)
@export var possible_fish: Array[ItemData] = []

func start_fishing():
	fish_active = true
	start_new_fish()
	show()

func end_fishing():
	fish_active = false
	if active_tween:
		active_tween.kill()
		active_tween = null
	current_fish_item = null
	hide()

func start_new_fish():
	if active_tween:
		active_tween.kill()

# Select random fish based on probability weights
	var total_weight = possible_fish.reduce(func(acc, fish): return acc + fish.probability_weight, 0.0)
	var roll = randf_range(0, total_weight)
	var cumulative_weight = 0.0
 
	for fish in possible_fish:
		cumulative_weight += fish.probability_weight
		if roll <= cumulative_weight:
			current_fish_item = fish
			break
 
 # Use the speed from the ItemData resource
	active_tween = get_tree().create_tween()
	active_tween.set_loops()
	active_tween.tween_property($FishRect, "offset_left", 100, 1.0/current_fish_item.fish_speed)
	active_tween.tween_property($FishRect, "offset_left", -60, 1.0/current_fish_item.fish_speed)

func attempt_catch() -> bool:
	if not fish_active:
		return false
# Use catch_window from the ItemData resource
	var caught = abs($FishRect.offset_left) < current_fish_item.catch_window
	if caught:
		_drop_item(current_fish_item)
   
	end_fishing()
	return caught

# ... rest of your existing functions ...
		
func _drop_item(item : FishData):
	if not item:
		return
	
	var world_item = world_item_scene.instantiate()
	
	var game_world = get_tree().root.get_node("Game/Objects")
	game_world.add_child(world_item)
		# Small random offset so items don't stack exactly
	var player = get_tree().get_first_node_in_group("Player")
	world_item.global_position = player.global_position + Vector2(randf_range(-15, 15), 15)
	world_item.set_item(item)
