class_name FigurePaint
## Vertex colours that also say what a surface is made of, for the figure shader.
## Tinted surfaces hold only a brightness, so one mesh serves every emblem.


static func cloth(color: Color) -> Color:
	return Color(color, 1.0)


static func skin(color: Color) -> Color:
	return Color(color, 0.8)


static func hair(color: Color) -> Color:
	return Color(color, 0.6)


static func metal(color: Color) -> Color:
	return Color(color, 0.4)


## Cloth in the emblem's colour.
static func tint(brightness := 1.0) -> Color:
	return Color(brightness, brightness, brightness, 0.2)


## Shines in the emblem's colour.
static func glow(brightness := 1.0) -> Color:
	return Color(brightness, brightness, brightness, 0.0)
