class_name Tracks
extends CommonsStonework
## The prints of everybody who has taken one of the [Trail]s through the lands for a long time.


func _raise(m: Masonry) -> void:
	m.up_close(func() -> void:
		for land in LandDefinition.all():
			for trail in land.trails:
				if trail.visit == 0:
					TrackLayer.lay(m, land.emblem, trail))
