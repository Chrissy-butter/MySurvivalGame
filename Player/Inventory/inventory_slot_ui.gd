class_name InventorySlotUI
extends GameButton

@onready var item_icon : TextureRect = $ItemIcon
@onready var quantity_text : Label = $QuantityText

var item_slot : Inventory.ItemSlot
var player : Player

func set_item_slot (item_slot : Inventory.ItemSlot, player : Player):
	self.item_slot = item_slot
	self.player = player
	
	# set icon
	if item_slot.item:
		item_icon.texture = item_slot.item.icon
	else:
		item_icon.texture = null
		quantity_text.text = ""
		return
		
	# set quantity
	if item_slot.quantity > 1:
		quantity_text.text = str(item_slot.quantity)
	else:
		quantity_text.text = ""
		

func _on_pressed ():
	super._on_pressed()
	
	if not item_slot or not item_slot.item:
		return
		
	# click on item - trigger effect
