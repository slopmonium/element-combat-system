class_name SamplePreparer
## Browsers play sounds from memory, and unpacking one takes a moment: a third of a second
## for a piece of music. This does it while the game loads instead of in the middle of a fight.


static func prepare(streams: Array[AudioStream]) -> void:
	if not OS.has_feature("web"):
		return
	for stream in streams:
		if stream.can_be_sampled() and not AudioServer.is_stream_registered_as_sample(stream):
			AudioServer.register_stream_as_sample(stream)
