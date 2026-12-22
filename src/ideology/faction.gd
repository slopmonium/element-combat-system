class_name Faction
## The two parties to an argument.

enum Id { PLAYER, ENEMY }


static func other(faction: Id) -> Id:
	return Id.ENEMY if faction == Id.PLAYER else Id.PLAYER
