#
# Missiles mod entry script.
#
extends Mod

var res_dir: String

func init():
	# The directory the `mod.tres` file is located in; avoid hardcoded absolute
	# paths whenever possible.
	res_dir = resource_path.get_base_dir()

	# Add mod-specific translation once
	TranslationServer.add_translation(load(res_dir + "/en.po"))

	# Every time the game re-initializes (i.e the main menu scene is loaded),
	# register all mod-specific entities and definitions.
	Game.initing.connect(_on_game_initing)

func _on_game_initing():
	# -- Fire extinguisher item registration --
	var extinguisher := Definitions.ItemDef.new()
	extinguisher.type = "fire_extinguisher"
	extinguisher.container_type = ResourceContainer.Type.BOX
	extinguisher.density = 4
	extinguisher.short_name = tr(&"FIRE_EXTINGUISHER_SHORT_NAME")
	extinguisher.description = tr(&"FIRE_EXTINGUISHER_DESCRIPTION")
	extinguisher.icon = load(res_dir + "/entities/fire_extinguisher/icon.png")
	extinguisher.item_scene = load(res_dir + "/entities/fire_extinguisher/entity.tscn")
	extinguisher.item_size = ResourceContainer.STACK_CAPACITY
	Definitions.add_definition(extinguisher)

	# -- Rocket launcher part item registration --
	var launcher := Definitions.PartDef.new()
	launcher.type = &"rocket_launcher"
	launcher.short_name = tr(&"ROCKET_LAUNCHER_SHORT_NAME")
	launcher.description = tr(&"ROCKET_LAUNCHER_DESCRIPTION")
	launcher.density = 4
	launcher.container_type = ResourceContainer.Type.BOX
	launcher.icon = load(res_dir + "/entities/rocket_launcher/icon.png")
	launcher.item_size = ResourceContainer.STACK_CAPACITY
	launcher.item_scene = load(res_dir + "/entities/rocket_launcher/entity.tscn")
	launcher.item_script = load("res://items/part_item.gd").new({
		part_scene=res_dir + "/parts/rocket_launcher/part.tscn",
	})
	Definitions.add_definition(launcher)

	# -- Rocket launcher blueprint registration --
	var launcher_bp := Definitions.Blueprint.new()
	launcher_bp.type = "bp_rocket_launcher"
	launcher_bp.short_name = launcher.short_name
	launcher_bp.description = launcher.description
	launcher_bp.drawing = load(res_dir + "/parts/rocket_launcher/drawing.png")
	launcher_bp.inputs.assign({
		"scrap_metal": 8,
		"tech_trash": 2,
	})
	launcher_bp.outputs.assign({
		"rocket_launcher": 1,
	})
	launcher_bp.time = 12.0
	Definitions.add_definition(launcher_bp)

	# -- Missile item registration --
	var missile := Definitions.PartDef.new()
	missile.type = &"missile"
	missile.short_name = tr(&"MISSILE_SHORT_NAME")
	missile.description = tr(&"MISSILE_DESCRIPTION")
	missile.density = 4
	missile.container_type = ResourceContainer.Type.BOX
	missile.icon = load(res_dir + "/entities/missile/icon.png")
	missile.item_size = ResourceContainer.STACK_CAPACITY
	missile.item_scene = load(res_dir + "/entities/missile/entity.tscn")
	missile.item_script = load(res_dir + "/entities/missile/item.gd").new()
	Definitions.add_definition(missile)

	# -- Missile blueprint registration --
	var missile_bp := Definitions.Blueprint.new()
	missile_bp.type = "bp_missile"
	missile_bp.short_name = missile.short_name
	missile_bp.description = missile.description
	missile_bp.drawing = load(res_dir + "/entities/missile/drawing.png")
	missile_bp.inputs.assign({
		"fire_extinguisher": 1,
		"scrap_metal": 1,
		"tech_trash": 1,
	})
	missile_bp.outputs.assign({
		"missile": 1,
	})
	missile_bp.time = 4.0
	Definitions.add_definition(missile_bp)
