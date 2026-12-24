class_name FigureDefinition
extends Resource
## How the built-in figure looks.

enum Hair { NONE, SHORT, LONG, BUN, WILD, HOOD, HELM }
enum Outfit { TUNIC, COAT, ROBE, PLATE }
enum Collar { NONE, SCARF, FUR }
enum Weapon { GREATSWORD, SHIELD, CLAWS, HAMMER, SPEAR, TOME, CLUB, STAFF, MAUL, FANGS }
## The columns of assets/textures/faces.png.
enum Gaze { CALM, SHARP, GENTLE, BRIGHT, COOL }

@export var hair: Hair = Hair.SHORT
@export var outfit: Outfit = Outfit.TUNIC
@export var collar: Collar = Collar.NONE
@export var weapon: Weapon = Weapon.CLUB
@export var gaze: Gaze = Gaze.CALM
@export var masked := false
@export var cape := false
## Overall size, and how broad it is for its size.
@export var size := 1.0
@export var bulk := 1.0
@export_group("Colours")
@export var skin := Color("d9a884")
@export var eyes := Color("8a6a4a")
@export var hair_color := Color("3a2a26")
@export var cloth := Color("5a5266")
@export var under := Color("2c2733")
@export var metal := Color("b9b4ad")
@export var trim := Color("c9a25a")


## The same for equal looks, and different as soon as anything about them differs.
func fingerprint() -> String:
	var choices := []
	for property in get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			choices.append(get(property.name))
	return var_to_str(choices).md5_text().left(12)
