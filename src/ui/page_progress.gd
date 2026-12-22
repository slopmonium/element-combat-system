class_name PageProgress
## How far the web page's loading bar got before the game took over. See web/loading.js.


static var _asked := false


## Only the first loading screen goes on where the page stopped.
static func share() -> float:
	if _asked or not OS.has_feature("web"):
		return 0.0
	_asked = true
	var answer: Variant = JavaScriptBridge.eval("window.loadingShare ? window.loadingShare() : 0", true)
	return clampf(answer, 0.0, 1.0) if answer is float or answer is int else 0.0
