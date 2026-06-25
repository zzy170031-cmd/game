extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		push_error("Failed to load main scene.")
		quit(1)
		return

	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	var simulation = scene.get("simulation")
	var tile_textures: Dictionary = scene.get("tile_textures")
	var facility_textures: Dictionary = scene.get("facility_textures")
	var worker_textures: Dictionary = scene.get("worker_textures")
	var latest_snapshot: Dictionary = scene.get("latest_snapshot")

	if simulation == null:
		push_error("Main scene did not create grid simulation.")
		quit(2)
		return
	if tile_textures.is_empty() or facility_textures.is_empty() or worker_textures.is_empty():
		push_error("Main scene did not load grid runtime textures.")
		quit(3)
		return
	if int(latest_snapshot.get("tick", 0)) < 1:
		push_error("Main scene did not advance the opening grid scenario.")
		quit(4)
		return
	if latest_snapshot.get("tiles", []).is_empty() or latest_snapshot.get("workers", []).is_empty():
		push_error("Main scene snapshot is missing tiles or workers.")
		quit(5)
		return

	scene.queue_redraw()
	await process_frame

	print("Frostline scene smoke test")
	print("Mode: Yuan frontier grid colony")
	print("Tick: %d" % int(latest_snapshot["tick"]))
	print("Tiles: %d" % int(latest_snapshot["tiles"].size()))
	print("Workers: %d" % int(latest_snapshot["workers"].size()))
	print("Runtime textures: loaded")

	quit(0)
