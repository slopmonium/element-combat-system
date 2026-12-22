class_name ResourceFolder
## Loads every resource in a folder, so adding content means adding a file.


static func load_all(folder: String) -> Array[Resource]:
	var result: Array[Resource] = []
	# list_directory also works in exported builds, where files are renamed.
	var files := ResourceLoader.list_directory(folder)
	files.sort()
	for file in files:
		if file.ends_with(".tres"):
			result.append(load(folder.path_join(file)))
	return result
