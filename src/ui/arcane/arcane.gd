class_name Arcane
## The design tokens of Arcane UI (github.com/slopmonium/arcane-ui), under the same names.
## Every colour and font of the interface comes from here.

const BACKGROUND := Color("0e0d12") # Obsidian
const FOREGROUND := Color("ece6da") # Parchment
const CARD := Color("15131b") # Slate
const MUTED := Color("1b1822")
const MUTED_FOREGROUND := Color("9c95a8")
const SECONDARY := Color("221f2a")
const BORDER := Color("2a2633") # Iron
const INPUT := Color("332e3d")
const PRIMARY := Color("d6ae5c") # Gilded
const PRIMARY_FOREGROUND := Color("1b1407")

const MANA := Color("9b8cf7")
const HEALTH := Color("e5484d")
const SUCCESS := Color("4cc38a")
const WARNING := Color("e8a33d")
const RARE := Color("72a9f2")

const RADIUS_SMALL := 6
const RADIUS_MEDIUM := 8
const RADIUS_LARGE := 10
const RADIUS_CARD := 14

## Titles and short labels only.
const DISPLAY: Font = preload("res://assets/fonts/display.tres")
const SANS: Font = preload("res://assets/fonts/sans.tres")
const SANS_STRONG: Font = preload("res://assets/fonts/sans_strong.tres")
## Numbers, timers and keys.
const MONO: Font = preload("res://assets/fonts/mono.tres")
## Small spaced capitals above a title.
const EYEBROW: Font = preload("res://assets/fonts/eyebrow.tres")

## How solid a panel is when the arena shows through it.
const OVER_WORLD := 0.78


## Highlights are tinted, never solid: a faint fill with a stronger edge of the same colour.
static func tint(color: Color, strength := 0.1) -> Color:
	return Color(color, strength)


static func edge(color: Color) -> Color:
	return Color(color, 0.35)
