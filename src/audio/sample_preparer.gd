class_name SamplePreparer
## Browsers play sounds from memory, and unpacking one takes a moment: a third of a second
## for a piece of music. This does it while the game loads instead of in the middle of a fight.


const CAPTION := "Tuning the instruments"
## Milliseconds it takes for each second of sound.
const COST := 3.0


## Nothing where sounds are not played from memory.
static func steps(streams: Array[AudioStream]) -> Array[LoadingStep]:
	var result: Array[LoadingStep] = []
	if OS.has_feature("web"):
		for stream in streams:
			result.append(LoadingStep.new(CAPTION, _prepare.bind(stream), stream.get_length() * COST))
	return result


static func _prepare(stream: AudioStream) -> void:
	if stream.can_be_sampled() and not AudioServer.is_stream_registered_as_sample(stream):
		AudioServer.register_stream_as_sample(stream)
