extends SceneTree

const GridSimScript := preload("res://scripts/sim/grid_simulation.gd")

func _initialize() -> void:
	var sim = GridSimScript.new()
	sim.reset()

	var required_assets := [
		"res://assets/tiles/tile_frozen_earth.png",
		"res://assets/tiles/tile_timber_floor.png",
		"res://assets/facilities/facility_earth_furnace.png",
		"res://assets/facilities/facility_flue_vent.png",
		"res://assets/workers/worker_digger.png",
		"res://assets/workers/worker_builder.png",
		"res://assets/workers/worker_hauler.png",
		"res://assets/workers/worker_furnace_tender.png",
		"res://assets/workers/worker_researcher.png",
		"res://assets/workers/worker_guard.png",
		"res://assets/overlays/overlay_heat.png",
		"res://assets/overlays/overlay_smoke.png",
		"res://assets/ui/ui_tool_population.png",
	]
	for path in required_assets:
		if not FileAccess.file_exists(path):
			push_error("Missing required grid runtime asset: %s" % path)
			quit(10)
			return
		var image := Image.new()
		if image.load(path) != OK:
			push_error("Failed to load required grid runtime asset: %s" % path)
			quit(11)
			return

	sim.mark_dig_rect(Vector2i(17, 14), Vector2i(20, 14), 8)
	sim.place_blueprint(Vector2i(18, 16), "timber_floor", 7)
	sim.place_blueprint(Vector2i(12, 6), "flue_vent", 8)
	sim.request_haul_resource("coal", 8, sim.find_building("earth_furnace"), 9)
	sim.request_research("firecraft", 7)

	for _i in range(160):
		sim.step()
		if String(sim.failure_reason) != "":
			break

	var furnace_pos: Vector2i = sim.find_building("earth_furnace")
	var furnace_before: Dictionary = sim.get_tile(furnace_pos)
	var smoke_before := sim.total_smoke()
	if not sim.is_tech_unlocked("firecraft"):
		push_error("Firecraft tech did not unlock.")
		quit(1)
		return

	if not sim.request_upgrade_building(furnace_pos, "rammed_earth_furnace", 9):
		push_error("Could not request furnace upgrade after firecraft unlock.")
		quit(2)
		return

	for _i in range(80):
		sim.step()
		if int(sim.get_tile(furnace_pos)["building_level"]) >= 2:
			break

	if int(sim.get_tile(furnace_pos)["building_level"]) < 2:
		push_error("Furnace upgrade did not complete.")
		quit(3)
		return

	if not sim.request_haul_resource("coal", 4, furnace_pos, 9):
		push_error("Could not refuel upgraded furnace.")
		quit(16)
		return

	for _i in range(60):
		sim.step()
		if int(sim.get_tile(furnace_pos)["stored"].get("coal", 0)) == 0 and not sim._has_pending_or_active("operate_furnace", furnace_pos):
			break

	if not sim.trigger_refugee_event():
		push_error("Refugee event did not trigger despite stable capacity.")
		quit(4)
		return
	if not sim.accept_refugee(0):
		push_error("Could not accept refugee candidate.")
		quit(5)
		return

	for _i in range(40):
		sim.step()

	var snapshot: Dictionary = sim.snapshot()
	var completed: Dictionary = snapshot["completed"]
	var by_profession: Dictionary = snapshot["completed_by_profession"]
	var capacity: Dictionary = snapshot["capacity"]
	var furnace_after: Dictionary = sim.get_tile(furnace_pos)

	print("Frostline grid smoke test")
	print("Tick: %d" % int(snapshot["tick"]))
	print("Population: %d / supported %d" % [int(capacity["population"]), int(capacity["supported"])])
	print("Completed: %s" % str(completed))
	print("Completed by profession: %s" % str(by_profession))
	print("Firecraft unlocked: %s" % str(snapshot["tech_unlocked"]["firecraft"]))
	print("Furnace level: %d" % int(furnace_after["building_level"]))
	print("Smoke before/after: %.2f / %.2f" % [smoke_before, sim.total_smoke()])
	print("Smoke exhausted: %.2f" % float(snapshot["smoke_exhausted"]))
	print("Failure: %s" % String(snapshot["failure_reason"]))

	if String(snapshot["failure_reason"]) != "":
		push_error("Grid scenario failed: %s" % String(snapshot["failure_reason"]))
		quit(6)
		return
	if int(completed.get("dig", 0)) < 2:
		push_error("Dig errands did not complete.")
		quit(7)
		return
	if int(completed.get("build", 0)) < 1:
		push_error("Build errands did not complete.")
		quit(8)
		return
	if int(completed.get("operate_furnace", 0)) < 3:
		push_error("Furnace operation did not run enough.")
		quit(9)
		return
	if not by_profession.has("digger") or int(by_profession["digger"].get("dig", 0)) < 1:
		push_error("Profession-driven dig completion missing.")
		quit(12)
		return
	if int(capacity["population"]) < 9:
		push_error("Population event did not add a resident.")
		quit(13)
		return
	if float(snapshot["smoke_exhausted"]) <= 0.0:
		push_error("Vent/flue did not exhaust smoke.")
		quit(14)
		return
	if float(furnace_after["temperature"]) <= float(furnace_before["temperature"]):
		push_error("Furnace did not produce heat.")
		quit(15)
		return

	quit(0)
