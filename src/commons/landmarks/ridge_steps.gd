class_name RidgeSteps
extends CommonsStonework
## Ledges to climb onto every ridge: flat blocks that stick out of its flank, by turns a
## little further along and a little less.

const ALONG := Ridge.LEDGES
## How high one is above the one before at most. Everyone can still take hold of that.
const STEP := 1.55
const ASIDE := 1.35
const BLOCK := Vector3(2.7, 2.6, 3.6)
## How far they stick out at least, so that each leaves room below the one over it.
const OUT := 0.9


## Where one stands on every ledge of a ridge, from the ground to the crest.
static func ledges(land: Emblem.Id) -> Array[Vector3]:
	var foot := CommonsRelief.height(Ridge.spot(land, ALONG, Ridge.WIDTH + 1.5))
	var top := CommonsRelief.height(Ridge.spot(land, ALONG, 0.0))
	var result: Array[Vector3] = [on_ground(Ridge.spot(land, ALONG + ASIDE, Ridge.WIDTH + 2.5))]
	var count := ceili((top - foot) / STEP)
	for number in range(1, count):
		var share := float(number) / count
		var along := ALONG + (ASIDE if number % 2 == 1 else -ASIDE)
		var at := Ridge.spot(land, along, lerpf(Ridge.WIDTH, Ridge.CREST, share) + OUT)
		result.append(Vector3(at.x, lerpf(foot, top, share), at.y))
	result.append(on_ground(Ridge.spot(land, ALONG, 0.5)))
	return result


static func is_near(at: Vector2) -> bool:
	var place := Ridge.along_and_beside(at)
	return absf(place.x - ALONG) < 5.0 and place.y > -1.0 and place.y < Ridge.WIDTH + 5.0


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 8
	for land in Emblem.ALL:
		var steps := ledges(land)
		var outward := Ridge.direction(land)
		var turned := rad_to_deg(atan2(-outward.y, outward.x)) # its length lies along the ridge
		for step in steps.slice(1, -1):
			m.at(step, turned, func() -> void:
				var tone := WorldMaterial.PALE.lerp(WorldMaterial.WORN, chance.randf())
				m.block(BLOCK, tone, Vector3(0, -BLOCK.y / 2.0, -BLOCK.z / 2.0 + 0.95), Vector3(0, chance.randf_range(-5, 5), 0)))
