class_name ReadyMade
## Things that take long to build in code. Exporting the game builds them once and packs them
## along, so that players do not wait for it. Where none are packed, as in the editor, they
## are built on the spot and can never be out of date.

const FOLDER := "res://ready_made"

static var _collection: Dictionary[String, Resource] = {}
static var _collecting := false


## [param title] names one thing for good: the same title always means the same shape.
static func take(title: String, build: Callable) -> Resource:
	var path := FOLDER.path_join(title + ".res")
	if ResourceLoader.exists(path):
		return load(path)
	var made: Resource = build.call()
	if _collecting:
		assert(not _collection.has(title), "Two things are called %s" % title)
		_collection[title] = made
	return made


## From here on, remembers everything that gets built.
static func start_collecting() -> void:
	_collecting = true


static func collection() -> Dictionary[String, Resource]:
	return _collection
