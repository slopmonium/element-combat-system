class_name Picture
## Applies settings to the viewport and the window.

const SHADOW_SIZES: PackedInt32Array = [1024, 2048, 4096, 8192]
const SHADOW_FILTERS: Array[RenderingServer.ShadowQuality] = [
	RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW,
	RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_ULTRA,
]
const MSAA: Array[Viewport.MSAA] = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_8X, Viewport.MSAA_DISABLED]
const SCALING: Array[Viewport.Scaling3DMode] = [Viewport.SCALING_3D_MODE_BILINEAR, Viewport.SCALING_3D_MODE_FSR, Viewport.SCALING_3D_MODE_FSR2]


static func show_quality(viewport: Viewport, quality: GraphicsQuality) -> void:
	viewport.scaling_3d_scale = quality.render_scale
	viewport.scaling_3d_mode = SCALING[quality.upscaling]
	viewport.msaa_3d = MSAA[quality.antialiasing]
	# FSR 2 smooths over time by itself, and cannot be combined with TAA.
	viewport.use_taa = quality.antialiasing == GraphicsQuality.Antialiasing.TAA and quality.upscaling != GraphicsQuality.Upscaling.FSR2
	viewport.use_debanding = true
	RenderingServer.directional_shadow_atlas_set_size(SHADOW_SIZES[quality.shadow_extent()], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(SHADOW_FILTERS[quality.shadows])


static func show_display(display: DisplayChoices) -> void:
	Engine.max_fps = display.frame_limit
	if not GraphicsHardware.has_window():
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if display.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	var current := DisplayServer.window_get_mode()
	if display.fullscreen != (current == DisplayServer.WINDOW_MODE_FULLSCREEN):
		DisplayServer.window_set_mode(mode)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if display.vsync else DisplayServer.VSYNC_DISABLED)
