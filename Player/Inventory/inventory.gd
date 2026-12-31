class_name Inventory
extends Node

class ItemSlot:
	var item : ItemData
	var quantity : int
	
signal UpdatedInventory
signal UpdatedSlot (slot : ItemSlot)

var item_slots : Array[ItemSlot]

@export var size : int = 16
@export var start_items : Dictionary[ItemData, int]


func _ready ():
	# create slots
	for i in range(size):
		item_slots.append(ItemSlot.new())
	
	# add start items
	for key in start_items:
		for i in range(start_items[key]):
			add_item(key)
	
# adds items to inventory
func add_item (item : ItemData) -> bool:
	var slot : ItemSlot = get_item_slot(item)
	
	if slot and slot.quantity < item.max_stack_size:
		slot.quantity += 1
	else:
		slot = get_empty_item_slot()
		
		if not slot:
			return false
			
		slot.item = item
		slot.quantity = 1
		
	UpdatedInventory.emit()
	UpdatedSlot.emit()
	
	return true
# removes item from the inventory
func remove_item (item : ItemData):
	if not has_item(item):
		return
		
	var slot : ItemSlot = get_item_slot(item)
	remove_item_from_slot(slot)
	
# remove an item from a specified slot
func remove_item_from_slot (slot: ItemSlot):
	if not slot.item:
		return
		
	if slot.quantity == 1:
		slot.item = null
	else: 
		slot.quantity -= 1
		
	UpdatedInventory.emit()
	UpdatedSlot.emit()
	
	
# returns an item slot containing the specific item
func get_item_slot (item: ItemData) -> ItemSlot:
	for slot in item_slots:
		if slot.item == item:
			return slot
			
	return null
	
	
func get_empty_item_slot ():
	for slot in item_slots:
		if slot.item == null:
			return slot
			
	return null
	
	
# is the item in the inventory?
func has_item (item : ItemData) -> bool:
	for slot in item_slots:
		if slot.item == item:
			return true
			
	return false
	
