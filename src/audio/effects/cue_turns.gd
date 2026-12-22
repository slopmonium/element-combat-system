class_name CueTurns
extends RefCounted
## Decides whether a cue may sound now, and picks its variation: never the same one twice in
## a row.

var _began: Dictionary[SoundCue, float] = {}
var _endings: Dictionary[SoundCue, PackedFloat32Array] = {}
var _picks: Dictionary[SoundCue, int] = {}


## Null if it has to stay silent. [param now] is any clock in seconds.
func take(cue: SoundCue, now: float) -> AudioStream:
	if cue.variations.is_empty() or now - _began.get(cue, -INF) < cue.gap:
		return null
	var endings := _still_sounding(cue, now)
	if endings.size() >= cue.voices:
		return null
	var stream := cue.variations[_pick(cue)]
	endings.append(now + stream.get_length())
	_endings[cue] = endings
	_began[cue] = now
	return stream


func _still_sounding(cue: SoundCue, now: float) -> PackedFloat32Array:
	var result: PackedFloat32Array = []
	for ending in _endings.get(cue, PackedFloat32Array()):
		if ending > now:
			result.append(ending)
	return result


func _pick(cue: SoundCue) -> int:
	var count := cue.variations.size()
	var pick := randi() % count
	if cue in _picks and count > 1 and pick == _picks[cue]:
		pick = (pick + 1 + randi() % (count - 1)) % count
	_picks[cue] = pick
	return pick
