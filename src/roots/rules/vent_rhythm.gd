class_name VentRhythm
## When the vents of a row spit fire. The rows take turns.

const PERIOD := 4.2
const WARNING := 0.9
const BURNING := 1.3
const ROWS := "abc"

enum Phase { RESTING, WARNING, BURNING }


static func phase(row: String, seconds: float) -> Phase:
	var at := fposmod(seconds - PERIOD * ROWS.find(row) / ROWS.length(), PERIOD)
	if at < WARNING:
		return Phase.WARNING
	return Phase.BURNING if at < WARNING + BURNING else Phase.RESTING
