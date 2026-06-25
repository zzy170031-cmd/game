extends SceneTree

const SimScript := preload("res://scripts/sim/frostline_simulation.gd")

func _initialize() -> void:
	var sim = SimScript.new()
	sim.reset()
	while not sim.is_finished() and int(sim.tick_index) < 200:
		sim.step()

	var snapshot: Dictionary = sim.snapshot()
	var deliveries := 0
	var disruptions := 0
	for route in snapshot["routes"]:
		deliveries += int(route["deliveries"])
		disruptions += int(route["disruptions"])

	print("Frostline Godot smoke test")
	print("Victory: %s" % str(snapshot["victory"]))
	print("Failure: %s" % str(snapshot["failure_reason"]))
	print("Tick: %d" % int(snapshot["tick"]))
	print("Fuel: %.1f" % float(snapshot["resources"]["fuel"]))
	print("Food: %.1f" % float(snapshot["resources"]["food"]))
	print("Oxygen: %.1f" % float(snapshot["resources"]["oxygen"]))
	print("Deliveries: %d" % deliveries)
	print("Disruptions: %d" % disruptions)

	if not bool(snapshot["victory"]):
		push_error("Scenario failed before completing the blizzard cycle.")
		quit(1)
		return

	if deliveries < 2:
		push_error("Scenario did not exercise transport-line supply enough.")
		quit(2)
		return

	quit(0)
