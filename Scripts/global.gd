extends Node

enum Seeds {CORN, TOMATO, PUMPKIN}
enum Tools {PICKAXE, AXE, HOE, WATER, FISH}
enum Resources {APPLE, WOOD, STONE, FISH, CORN, TOMATO, PUMPKIN}
const resource_seed_connection = {
	Global.Seeds.CORN: Global.Resources.CORN,
	Global.Seeds.TOMATO: Global.Resources.TOMATO,
	Global.Seeds.PUMPKIN: Global.Resources.PUMPKIN,
}

const TILE_SIZE = 16
