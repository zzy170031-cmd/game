extends RefCounted
class_name FrostlineSimulation

signal state_changed(snapshot: Dictionary)
signal event_logged(message: String)

const RESOURCES := [&"fuel", &"food", &"metal", &"parts", &"power", &"oxygen", &"water_ice"]
const PHASES := [
	{"name": "Warning", "ticks": 20, "cold": 0.2, "route_risk": 0.00},
	{"name": "Escalation", "ticks": 35, "cold": 0.7, "route_risk": 0.12},
	{"name": "Peak", "ticks": 35, "cold": 1.45, "route_risk": 0.32},
	{"name": "Recovery", "ticks": 20, "cold": 0.25, "route_risk": 0.04},
	{"name": "Complete", "ticks": 0, "cold": 0.0, "route_risk": 0.00},
]

var tick_index := 0
var phase_index := 0
var phase_ticks_left := 20
var heat_core_online := true
var failure_reason := ""
var victory := false
var rng := RandomNumberGenerator.new()

var resources := {
	"fuel": 170.0,
	"food": 115.0,
	"metal": 30.0,
	"parts": 14.0,
	"power": 60.0,
	"oxygen": 105.0,
	"water_ice": 25.0,
}

var regions: Array[Dictionary] = [
	{"name": "Core Hall", "temperature": 14.0, "oxygen": 85.0, "residents": 8, "power": true, "reachable": true},
	{"name": "Workshop", "temperature": 9.0, "oxygen": 80.0, "residents": 4, "power": true, "reachable": true},
	{"name": "Depot", "temperature": 6.0, "oxygen": 74.0, "residents": 2, "power": false, "reachable": true},
]

var routes: Array[Dictionary] = [
	{"name": "Ice Road Alpha", "resource": "fuel", "amount": 34.0, "trip_ticks": 8, "eta": 0, "fuel_cost": 5.0, "risk": 0.08, "deliveries": 0, "disruptions": 0},
	{"name": "Depot Run Beta", "resource": "food", "amount": 22.0, "trip_ticks": 10, "eta": 0, "fuel_cost": 4.0, "risk": 0.12, "deliveries": 0, "disruptions": 0},
]

func _init() -> void:
	rng.seed = 7

func reset() -> void:
	tick_index = 0
	phase_index = 0
	phase_ticks_left = int(PHASES[0].ticks)
	heat_core_online = true
	failure_reason = ""
	victory = false
	resources = {
		"fuel": 170.0,
		"food": 115.0,
		"metal": 30.0,
		"parts": 14.0,
		"power": 60.0,
		"oxygen": 105.0,
		"water_ice": 25.0,
	}
	regions = [
		{"name": "Core Hall", "temperature": 14.0, "oxygen": 85.0, "residents": 8, "power": true, "reachable": true},
		{"name": "Workshop", "temperature": 9.0, "oxygen": 80.0, "residents": 4, "power": true, "reachable": true},
		{"name": "Depot", "temperature": 6.0, "oxygen": 74.0, "residents": 2, "power": false, "reachable": true},
	]
	for route in routes:
		route.eta = 0
		route.deliveries = 0
		route.disruptions = 0
	rng.seed = 7
	event_logged.emit("Scenario reset. Blizzard warning begins.")
	state_changed.emit(snapshot())

func step() -> void:
	if is_finished():
		return

	tick_index += 1
	_tick_heat_core()
	_tick_routes()
	_tick_regions()
	_tick_consumption()
	_check_failure()
	_tick_crisis()
	state_changed.emit(snapshot())

func is_finished() -> bool:
	return failure_reason != "" or victory

func current_phase() -> Dictionary:
	return PHASES[phase_index]

func _tick_heat_core() -> void:
	if _consume("fuel", 2.0):
		heat_core_online = true
		for region in regions:
			if bool(region.reachable):
				region.temperature += 1.6
	else:
		heat_core_online = false
		event_logged.emit("Heat core failed: fuel unavailable.")

func _tick_routes() -> void:
	var phase := current_phase()
	for route in routes:
		if int(route.eta) > 0:
			route.eta = int(route.eta) - 1
			if int(route.eta) == 0:
				var risk: float = clamp(float(route.risk) + float(phase.route_risk), 0.0, 0.95)
				if rng.randf() < risk:
					route.disruptions = int(route.disruptions) + 1
					event_logged.emit("Transport disrupted: %s hit weather risk." % route.name)
				else:
					_add(String(route.resource), float(route.amount))
					route.deliveries = int(route.deliveries) + 1
					event_logged.emit("Transport delivered: %s brought %.0f %s." % [route.name, route.amount, route.resource])
			continue

		if _consume("fuel", float(route.fuel_cost)):
			route.eta = int(route.trip_ticks)
		else:
			event_logged.emit("Transport waiting: %s lacks fuel to depart." % route.name)

func _tick_regions() -> void:
	var phase := current_phase()
	for region in regions:
		region.temperature -= 0.6 + float(phase.cold)
		region.oxygen = clamp(float(region.oxygen) - int(region.residents) * 0.03, 0.0, 100.0)

func _tick_consumption() -> void:
	var residents := 0
	for region in regions:
		residents += int(region.residents)
	if not _consume("food", residents * 0.13):
		failure_reason = "Food shortage cascaded into colony collapse."
	if not _consume("oxygen", residents * 0.025):
		failure_reason = "Oxygen reserve depleted before the storm ended."

func _check_failure() -> void:
	if failure_reason != "":
		return
	if not heat_core_online:
		failure_reason = "Heat core offline. Fuel logistics failed."
		return
	for region in regions:
		if int(region.residents) > 0 and float(region.temperature) < -8.0:
			failure_reason = "Critical cold in %s. Heat coverage failed." % region.name
			return
		if int(region.residents) > 0 and float(region.oxygen) < 45.0:
			failure_reason = "Oxygen collapse in %s. Air system failed." % region.name
			return

func _tick_crisis() -> void:
	if failure_reason != "":
		return
	phase_ticks_left -= 1
	if phase_ticks_left > 0:
		return
	phase_index += 1
	if String(PHASES[phase_index].name) == "Complete":
		victory = true
		event_logged.emit("Blizzard cycle complete. Settlement survived.")
		return
	phase_ticks_left = int(PHASES[phase_index].ticks)
	event_logged.emit("Blizzard phase changed: %s." % String(PHASES[phase_index].name))

func _add(resource: String, amount: float) -> void:
	resources[resource] = max(0.0, float(resources.get(resource, 0.0)) + amount)

func _consume(resource: String, amount: float) -> bool:
	var current := float(resources.get(resource, 0.0))
	if current < amount:
		return false
	resources[resource] = current - amount
	return true

func snapshot() -> Dictionary:
	return {
		"tick": tick_index,
		"phase": String(current_phase().name),
		"phase_ticks_left": phase_ticks_left,
		"heat_core_online": heat_core_online,
		"failure_reason": failure_reason,
		"victory": victory,
		"resources": resources.duplicate(true),
		"regions": regions.duplicate(true),
		"routes": routes.duplicate(true),
	}

