#
# Rocket launcher inventory item.
#
# Has no use whatsoever, except for showing an error hint to the player if they
# try to activate it.
#
extends InventoryItem

func activate(_avatar: Avatar, _container: ResourceContainer, _slot: int) -> StringName:
	return &"ERR_USE_ROCKET_LAUNCHER"

func deactivate(_avatar: Avatar, _container: ResourceContainer, _slot: int) -> void:
	pass

func drop(_avatar: Avatar, _container: ResourceContainer, _slot: int) -> StringName:
	return &""
