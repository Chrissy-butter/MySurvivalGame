class_name Player
extends CharacterBody2D


@export var max_stamina : int = 50
var cur_stamina: int = max_stamina
@export var exhausted_speed_multiplier : float = 0.5

var is_exhausted : bool = false

signal OnStaminaChange(value: int)

@export var stamina_cost := {
	Global.Tools.HOE: 1,
	Global.Tools.AXE: 2,
	Global.Tools.PICKAXE: 3,
	Global.Tools.WATER: 1,
	Global.Tools.FISH: 3
}

#animation
@onready var move_state_machine: AnimationNodeStateMachinePlayback = $AnimationTree.get("parameters/MoveStateMachine/playback")
@onready var tool_state_machine: AnimationNodeStateMachinePlayback = $AnimationTree.get("parameters/ToolStateMachine/playback")
@onready var inventory : Inventory = $Inventory

const state_names = {
	Global.Tools.HOE: 'hoe',
	Global.Tools.AXE: 'axe',
	Global.Tools.PICKAXE: 'pickaxe',
	Global.Tools.WATER: 'water',
	Global.Tools.FISH: 'fish'
}

#movement
var direction: Vector2
var last_direction: Vector2
@export var speed := 200
@export var tool_offset := 16
var can_move := true
var current_tool: Global.Tools = Global.Tools.HOE
var current_seed: Global.Seeds = Global.Seeds.CORN
var fishing := false

#signals
signal tool_interact(tool: Global.Tools, pos: Vector2)
signal seed_interact(seed: Global.Seeds, pos: Vector2)

func _physics_process(_delta: float) -> void:
	if can_move:
		get_input()
		set_animation()
	elif fishing:
		get_fishing_input()
	
	if direction:
		last_direction = direction
		if not $Timers/WalkTimer.time_left:
			$Timers/WalkTimer.start()
	else:
		$Timers/WalkTimer.stop()
	velocity = direction * speed * int(can_move)
	move_and_slide()

func get_input():
	direction = Input.get_vector("left", "right", "up", "down")
	
	
	if Input.is_action_just_pressed("action"):
		
		if not lose_stamnia(stamina_cost[current_tool]):
			return
		
		tool_state_machine.travel(state_names[current_tool])
		$AnimationTree.set("parameters/OneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		can_move = false
		if current_tool in [Global.Tools.HOE, Global.Tools.WATER]:
			await $AnimationTree.animation_finished
			tool_interact.emit(current_tool, position + last_direction * tool_offset)
		elif current_tool == Global.Tools.FISH:
			if not lose_stamnia(stamina_cost[Global.Tools.FISH]):
				return
			fishing = true
			$Timers/FishDelayTimer.start()
			await $AnimationTree.animation_finished
			tool_interact.emit(current_tool, position + last_direction * tool_offset)
			$FishGameContainer/FishGame.show()
			$FishGameContainer/FishGame.start_fishing()
	if Input.is_action_just_pressed("tool_forward") or Input.is_action_just_pressed("tool_backward"):
		var toggle_dir = int(Input.get_axis("tool_backward", "tool_forward"))
		current_tool = posmod(current_tool + toggle_dir, Global.Tools.size()) as Global.Tools
		$PlayerUI.reveal(current_tool)
	if Input.is_action_just_pressed("seed_toggle"):
		current_seed = posmod(current_seed + 1, Global.Seeds.size()) as Global.Seeds
		$PlayerUI.show_seed(current_seed)
	if Input.is_action_just_pressed("plant"): 
		can_move = false
		direction = Vector2.ZERO
		seed_interact.emit(current_seed, position + last_direction * tool_offset)
		await get_tree().create_timer(0.5).timeout
		can_move = true
	
func get_fishing_input():
	direction = Input.get_vector("left", "right", "up", "down")
	if direction and not $Timers/FishDelayTimer.time_left:
		stop_fishing()
	if Input.is_action_just_pressed("action"):
		if $FishGameContainer/FishGame.attempt_catch():
			stop_fishing()
			
			
		
func set_animation():
	if direction: 
		move_state_machine.travel('run')
		var direction_animation: Vector2 = Vector2(round(direction.x), round(direction.y))
		$AnimationTree.set("parameters/MoveStateMachine/Idle/blend_position", direction_animation)
		$AnimationTree.set("parameters/MoveStateMachine/run/blend_position", direction_animation)
		for state in state_names.values():
			$AnimationTree.set("parameters/ToolStateMachine/" +state+"/blend_position", direction_animation)
		$AnimationTree.set("parameters/FishingBlendSpace/blend_position", direction_animation)
		if direction.x < 0:
			$Sprite2D.flip_h = true
		elif direction.x > 0:
			$Sprite2D.flip_h = false
	else:
		move_state_machine.travel('Idle')


func _on_animation_tree_animation_finished(_anim_name: StringName) -> void:
	if not fishing:
		can_move = true
	else:
		$AnimationTree.set("parameters/FishBlend/blend_amount", 1)
	if current_tool == Global.Tools.HOE:
		$Audio/HoeSound.play()
	if current_tool == Global.Tools.WATER:
		$Audio/WaterSound.play()
	if current_tool == Global.Tools.FISH:
		$Audio/FishSound.play()
		

func axe_minw_swing():
	$Audio/AxeMineSound.play()
	tool_interact.emit(current_tool, position + last_direction * tool_offset)


func _on_walk_timer_timeout() -> void:
	$Audio/WalkSound.play()

func stop_fishing():
	fishing = false
	can_move = true
	$AnimationTree.set("parameters/FishBlend/blend_amount", 0)
	$FishGameContainer/FishGame.hide()


func lose_stamnia (amount : int) -> bool:
	print("---")
	print("PREVIOUS STAMINA: ", cur_stamina)  # Show before deduction
	
	if is_exhausted:
		return false
	
	if cur_stamina < amount:
		is_exhausted = true
		cur_stamina = 0
		print("NEW STAMINA: ", cur_stamina, " (Cost: -", amount, ")")
		return false
		
	cur_stamina -= amount
	cur_stamina = max(cur_stamina, 0)
	OnStaminaChange.emit()
	return true
		

	
func _exhausted ():
	if is_exhausted:
		speed *= exhausted_speed_multiplier
	else:
		speed /= exhausted_speed_multiplier
	
func gain_stamina (amount: int):
	pass
	
