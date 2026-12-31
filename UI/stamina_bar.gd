extends Panel


@onready var character : Player = $"../.."
@onready var fill : Control = $Fill
@onready var max_width : float = fill.size.x


func _ready():
	character.OnStaminaChange.connect(_update_ui)
	_update_ui()
	
func _update_ui ():
	var percent = clampf(
		float(character.cur_stamina) / float(character.max_stamina),
		0.0,
		1.0)
	fill.custom_minimum_size.x = max_width * percent
	fill.size.x = max_width * percent  # Double update for safety
