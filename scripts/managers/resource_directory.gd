extends RefCounted
class_name ResourceDirectory

const RESOURCE_EXTENSION := "tres"


static func load_of_type(directory: String, type: Script) -> Array[Resource]:
	var resources: Array[Resource] = []
	var file_names := ResourceLoader.list_directory(directory)
	file_names.sort()
	for file_name in file_names:
		if file_name.get_extension() != RESOURCE_EXTENSION:
			continue
		var path := directory.path_join(file_name)
		var resource := load(path)
		if is_instance_of(resource, type):
			resources.append(resource)
		else:
			push_error("ResourceDirectory: %s is not a %s" % [path, type.get_global_name()])
	if resources.is_empty():
		push_error("ResourceDirectory: no %s found in %s" % [type.get_global_name(), directory])
	return resources
