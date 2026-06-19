#
# Unguided missile.
#
# When dropped normally, it is just an inert lootable entity. When launched from
# a rocket launcher, its solid rocket motor is ignited and the missile is then
# propelled in the direction it was aimed.
#
extends Entity

## Delay after which the missile becomes armed
@export var fuse_arm_delay: float = 1.0

## Explosion visual effect
@export var explosion_vfx: PackedScene

## Fire up the missile and propel it in the direction it is pointing
func ignite() -> void:
	assert(Game.is_server())

	# Disable the colliders and the fuse probe during launch, so the missile doesn't
	# detonate near the launcher
	var colliders = [$Collider, $Collider2]
	for collider: CollisionShape3D in colliders:
		collider.disabled = true
	$ProximityArea.monitoring = false

	# Let the propulsion system do the rest
	self.propulsion.throttle_engine(0, 1.0)
	self.propulsion.toggle_engine(0, true, true)

	# Wait for the missile to clear the tube and get away from the launcher, and
	# re-enable collision response
	await get_tree().create_timer(fuse_arm_delay).timeout
	for collider: CollisionShape3D in colliders:
		collider.disabled = false
	$ProximityArea.monitoring = true
	self.body_entered.connect(_on_body_entered, CONNECT_ONE_SHOT)

# -- INTERNALS --

func _ready() -> void:
	super()

	# Wait for the entity and its capabilities to fully initialize
	await created

	# Register the reaction engine within the propulsion system
	self.propulsion.add_engine($Thruster/ReactionEngine)

# Called when either when something was hit, or a vehicle entered the proximity
# area
func _on_body_entered(body: Node3D):
	if not body is Entity or body == self:
		return
	_explode()

# Play the explosion VFX and destroy the missile; called on both server and
# clients
func _explode() -> void:
	if get_status() != Entity.Status.CREATED:
		return

	# NOTE that the explosion is added as a sibling, not as a child, that is because
	# the entity is hidden as soon as it get marked for destruction, but the VFX has
	# to play for some time
	var explosion = explosion_vfx.instantiate()
	add_sibling(explosion)
	explosion.global_position = global_position

	if Game.is_server():
		# Only the server can destroy items
		destroy()
