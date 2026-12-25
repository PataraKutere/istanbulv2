extends RefCounted
var graph := AStar3D.new()
var ids: Dictionary = {}

func load_roads(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not data.has("points") or not data.has("edges"):
		return false
	graph.clear()
	ids.clear()
	for key in data.points:
		var p = data.points[key]
		var id := ids.size()
		ids[key] = id
		graph.add_point(id, Vector3(float(p[0]), 0, float(p[1])))
	for edge in data.edges:
		if ids.has(edge[0]) and ids.has(edge[1]):
			var a: int = ids[edge[0]]
			var b: int = ids[edge[1]]
			if a != b:
				graph.connect_points(a, b, false)
	return graph.get_point_count() > 0

func route(start: Vector3, target: Vector3) -> PackedVector3Array:
	if graph.get_point_count() == 0:
		return PackedVector3Array()
	return graph.get_point_path(graph.get_closest_point(start), graph.get_closest_point(target))
