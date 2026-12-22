class_name ScreenInsets
## How much of each edge of the screen a phone's notch, rounded corners and home bar take up.
## Only the web page knows, and only when it covers the whole screen (viewport-fit=cover).

const _PROBE := """
(() => {
	let probe = document.getElementById('safe-area-probe');
	if (!probe) {
		probe = document.createElement('div');
		probe.id = 'safe-area-probe';
		probe.style.cssText = 'position:fixed;visibility:hidden;pointer-events:none;'
			+ 'padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)';
		document.body.appendChild(probe);
	}
	const edge = getComputedStyle(probe);
	return [
		parseFloat(edge.paddingLeft) / innerWidth, parseFloat(edge.paddingTop) / innerHeight,
		parseFloat(edge.paddingRight) / innerWidth, parseFloat(edge.paddingBottom) / innerHeight,
	].join(',');
})()
"""


## Left, top, right and bottom, as shares of the screen's width and height.
static func shares() -> Vector4:
	if not OS.has_feature("web"):
		return Vector4.ZERO
	var edges := str(JavaScriptBridge.eval(_PROBE, true)).split_floats(",")
	return Vector4(edges[0], edges[1], edges[2], edges[3]) if edges.size() == 4 else Vector4.ZERO
