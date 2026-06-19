#
# Rocket launcher part.
#
@tool
extends Part

## Entity scene to spawn when firing a missile
@export var missile_entity: PackedScene

## Visual-only scene to show when the tube is loaded
@export var missile_model: PackedScene

# Called both on server and clients by the interaction system whenever a player
# interacts with the part
func interactable_activate(by: Avatar, interactable: Node3D, action: int, _point: Vector3, _normal: Vector3, _userdata: Variant=null) -> void:
	if by.player.is_local:
		if action & Interactables.Action.USE:
			Gui.get_hud().show_item_transfer($Container, interactable)
		elif action & Interactables.Action.CONFIGURE and not _configuring:
			_configure(by)

# Called on server when the part receives a configuraton update from a client
func configure(...args) -> bool:
	var tag: int = args[0]
	if not Utils.is_tag_valid(tag):
		push_warning("Invalid tag %d" % tag)
		return false

	assembly.set_config($Trigger, &"tag", args[0])
	return true

# Called both on server and clients when the part is installed and removed
func set_assembly(new_assembly: Assembly) -> void:

	# -- Part installed --
	if new_assembly:
		var entity := new_assembly.get_vehicle()
		entity.storage.add_container($Container)
		entity.storage.add_converter($Launcher)
		entity.devctl.add_device($Trigger)

	# -- Part removed --
	elif assembly:
		if Game.is_server():
			assembly.remove_config($Trigger, &"tag")

		var entity := assembly.get_vehicle()
		entity.storage.remove_container($Container)
		# NOTE: Converters remove themselves, no need to call remove_converter()
		# explicitly
		# entity.storage.remove_converter($Launcher)
		entity.devctl.remove_device($Trigger)

	super(new_assembly)

# -- INTERNALS --

var _configuring: bool
var _model: Node3D

func _ready() -> void:
	super()

	if Engine.is_editor_hint():
		# In-editor @tool script execution; stop here
		return

	_model = missile_model.instantiate()
	$Model/Tube/MissileSpawn.add_child(_model)
	_model.visible = false

	$Launcher.active_changed.connect(_on_active_changed)

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		# In-editor @tool script execution; stop here
		return

	# Toggle the visibility of the anchored model inside the tube, based on missile
	# container contents
	_model.visible = $Container.contents.size() > 0

# Called only on local player's game instance as a result of handling the
# CONFIGURE interaction
func _configure(avatar: Avatar):
	_configuring = true

	# Using the engine configuration dialog without any of the engine-specific
	# widgets, need just to assign a tag, which is enough
	var dialog = load("uid://cwjioei1ubhcr").instantiate()
	dialog.show_tag_block = true
	dialog.tag = assembly.get_config($Trigger, &"tag", 0)

	var result := await Gui.show_dialog(dialog)
	if result == Gui.DialogResult.OK:
		# Send the new configuration to the server through the avatar
		avatar.configure_part(self, dialog.tag)

	# Click debounce
	await get_tree().create_timer(.5).timeout
	_configuring = false

# Called when the ResourceConverter ("Launcher" node) was activated, i.e started
# converting a missile into nothing; see the `ResourceConveter` class.
func _on_active_changed(active: bool):
	if not Game.is_server():
		# Server-only logic; clients stop here
		return

	if not active:
		# Interested only in the transition from non-active to active, i.e when a
		# missile is fired
		return

	# Spawn the missile entity in the same relative location as the "MissileSpawn"
	# node, which acts as an anchor.
	var rel_xform := Utils.get_relative_transform($Model/Tube/MissileSpawn, assembly.get_vehicle())
	var missile := await Game.get_world().spawn_entity(missile_entity.resource_path)

	# Disable any collision and match the missile transform and velocity with the
	# launch vehicle (entity), with a relative transform to match the tube spawn
	# location
	missile.collision_layer = 0
	await missile.motion.match_with(assembly.get_vehicle(), rel_xform)

	# Let the missile handle itself from now on
	missile.ignite()
	missile.collision_layer = Game.VEHICLES_PHYSICS_LAYER
