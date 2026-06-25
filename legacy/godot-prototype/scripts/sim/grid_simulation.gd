extends RefCounted
class_name FrostlineGridSimulation

signal event_logged(message: String)

const WIDTH = 40
const HEIGHT = 24
const EMPTY_TASK = {"type": "idle"}

var tick_index: int = 0
var failure_reason: String = ""
var rng = RandomNumberGenerator.new()

var tiles: Array = []
var workers: Array = []
var errands: Array = []
var refugee_candidates: Array = []

var resources = {}
var tech_progress = {}
var tech_unlocked = {}
var completed = {}
var completed_by_profession = {}
var smoke_exhausted: float = 0.0

func _init() -> void:
	rng.seed = 1701

func reset() -> void:
	tick_index = 0
	failure_reason = ""
	smoke_exhausted = 0.0
	rng.seed = 1701
	resources = {
		"coal": 42,
		"grain": 64,
		"timber": 54,
		"stone": 38,
		"iron": 14,
		"tools": 12,
		"medicine": 5,
		"clean_water": 28,
		"dirty_water": 0,
		"ice": 16,
	}
	tech_progress = {"firecraft": 0.0, "waterworks": 0.0, "civil_engineering": 0.0}
	tech_unlocked = {"firecraft": false, "waterworks": false, "civil_engineering": false}
	completed = {}
	completed_by_profession = {}
	errands = []
	refugee_candidates = []
	_build_initial_tiles()
	_build_initial_workers()
	event_logged.emit("Grid scenario reset: Yuan frontier relay settlement ready.")

func step() -> void:
	if failure_reason != "":
		return
	tick_index += 1
	_generate_automatic_errands()
	_assign_idle_workers()
	_process_workers()
	_operate_passive_buildings()
	_diffuse_temperature()
	_diffuse_air_and_smoke()
	_tick_worker_needs()
	_check_failure()

func mark_dig(pos: Vector2i, priority: int = 5) -> bool:
	if not _is_valid(pos):
		return false
	var tile: Dictionary = _tile(pos)
	if not bool(tile["solid"]):
		return false
	if bool(tile["dig_order"]):
		return true
	tile["dig_order"] = true
	_add_errand({
		"type": "dig",
		"target": pos,
		"priority": priority,
		"progress": 0.0,
		"required_skill": "digging",
	})
	return true

func mark_dig_rect(from_pos: Vector2i, to_pos: Vector2i, priority: int = 5) -> int:
	var count = 0
	for y in range(min(from_pos.y, to_pos.y), max(from_pos.y, to_pos.y) + 1):
		for x in range(min(from_pos.x, to_pos.x), max(from_pos.x, to_pos.x) + 1):
			if mark_dig(Vector2i(x, y), priority):
				count += 1
	return count

func place_blueprint(pos: Vector2i, build_type: String, priority: int = 5) -> bool:
	if not _is_valid(pos):
		return false
	var tile: Dictionary = _tile(pos)
	if bool(tile["solid"]):
		return false
	if String(tile["blueprint"]) != "":
		return false
	if String(tile["building"]) != "" and not _is_floor_like(build_type):
		return false
	tile["blueprint"] = build_type
	_add_errand({
		"type": "build",
		"target": pos,
		"priority": priority,
		"progress": 0.0,
		"required_skill": "building",
		"build_type": build_type,
	})
	return true

func request_haul_resource(resource: String, amount: int, target: Vector2i, priority: int = 5) -> bool:
	if not _is_valid(target):
		return false
	if int(resources.get(resource, 0)) < amount:
		return false
	var tile: Dictionary = _tile(target)
	if String(tile["building"]) == "":
		return false
	_add_errand({
		"type": "haul",
		"target": target,
		"priority": priority,
		"progress": 0.0,
		"required_skill": "hauling",
		"resource": resource,
		"amount": amount,
	})
	return true

func request_research(branch: String, priority: int = 5) -> bool:
	if not tech_progress.has(branch):
		return false
	if bool(tech_unlocked.get(branch, false)):
		return true
	var desk = _find_building("research_desk")
	if desk == Vector2i(-1, -1):
		return false
	_add_errand({
		"type": "research",
		"target": desk,
		"priority": priority,
		"progress": 0.0,
		"required_skill": "research",
		"branch": branch,
	})
	return true

func request_upgrade_building(pos: Vector2i, upgrade_id: String, priority: int = 5) -> bool:
	if not _is_valid(pos):
		return false
	var tile: Dictionary = _tile(pos)
	if String(tile["building"]) == "":
		return false
	if not _can_upgrade(tile, upgrade_id):
		return false
	_add_errand({
		"type": "upgrade",
		"target": pos,
		"priority": priority,
		"progress": 0.0,
		"required_skill": "building",
		"upgrade_id": upgrade_id,
	})
	return true

func population_capacity() -> Dictionary:
	var beds = _count_buildings("dormitory_bed")
	var warm_rooms = 0
	var breathable_rooms = 0
	for tile in tiles:
		if not bool(tile["solid"]):
			if float(tile["temperature"]) >= -8.0:
				warm_rooms += 1
			if float(tile["air"]) >= 45.0 and float(tile["smoke"]) < 35.0:
				breathable_rooms += 1
	var food_capacity = int(floor(float(resources.get("grain", 0)) / 5.0))
	var heat_capacity = int(floor(float(warm_rooms) / 5.0))
	var air_capacity = int(floor(float(breathable_rooms) / 5.0))
	var hygiene_capacity = 12 + _count_buildings("latrine") * 4
	var medical_capacity = 8 + int(resources.get("medicine", 0))
	var supported = min(beds, food_capacity, heat_capacity, air_capacity, hygiene_capacity, medical_capacity)
	return {
		"beds": beds,
		"food": food_capacity,
		"heat": heat_capacity,
		"air": air_capacity,
		"hygiene": hygiene_capacity,
		"medicine": medical_capacity,
		"supported": supported,
		"population": workers.size(),
	}

func trigger_refugee_event() -> bool:
	if refugee_candidates.size() > 0:
		return true
	var capacity: Dictionary = population_capacity()
	if int(capacity["supported"]) <= workers.size():
		return false
	if int(resources.get("grain", 0)) < workers.size() * 4:
		return false
	refugee_candidates = [
		_make_worker("Altan", "hauler", Vector2i(3, 16), ["fast_foot", "cold_shy"], false),
		_make_worker("Mergen", "digger", Vector2i(3, 16), ["ore_sense", "reckless"], false),
		_make_worker("Saran", "medic", Vector2i(3, 16), ["steady_heart", "frail"], false),
	]
	event_logged.emit("Refugees reached the relay gate: choose who the settlement can support.")
	return true

func accept_refugee(index: int) -> bool:
	if index < 0 or index >= refugee_candidates.size():
		return false
	var capacity: Dictionary = population_capacity()
	if int(capacity["supported"]) <= workers.size():
		return false
	var worker: Dictionary = refugee_candidates[index].duplicate(true)
	worker["id"] = workers.size()
	worker["pos"] = _find_spawn_position()
	workers.append(worker)
	refugee_candidates.remove_at(index)
	event_logged.emit("New resident accepted: %s." % String(worker["name"]))
	return true

func is_tech_unlocked(branch: String) -> bool:
	return bool(tech_unlocked.get(branch, false))

func get_tile(pos: Vector2i) -> Dictionary:
	if not _is_valid(pos):
		return {}
	return _tile(pos).duplicate(true)

func find_building(building_type: String) -> Vector2i:
	return _find_building(building_type)

func total_smoke() -> float:
	var total = 0.0
	for tile in tiles:
		total += float(tile["smoke"])
	return total

func snapshot() -> Dictionary:
	return {
		"tick": tick_index,
		"failure_reason": failure_reason,
		"resources": resources.duplicate(true),
		"tiles": tiles.duplicate(true),
		"workers": workers.duplicate(true),
		"errands": errands.duplicate(true),
		"completed": completed.duplicate(true),
		"completed_by_profession": completed_by_profession.duplicate(true),
		"tech_progress": tech_progress.duplicate(true),
		"tech_unlocked": tech_unlocked.duplicate(true),
		"capacity": population_capacity(),
		"refugee_candidates": refugee_candidates.duplicate(true),
		"smoke_exhausted": smoke_exhausted,
	}

func _build_initial_tiles() -> void:
	tiles = []
	for y in range(HEIGHT):
		for x in range(WIDTH):
			var open_air = y < 5
			var tile = {
				"x": x,
				"y": y,
				"terrain": "sky" if open_air else "frozen_earth",
				"hardness": 1.0,
				"solid": not open_air,
				"construction": "",
				"building": "",
				"building_level": 0,
				"stored": {},
				"temperature": -12.0 if open_air else -6.0,
				"air": 100.0 if open_air else 0.0,
				"smoke": 0.0,
				"water": 0.0,
				"item": {},
				"dig_order": false,
				"blueprint": "",
				"priority": 0,
			}
			tiles.append(tile)

	for y in range(10, 18):
		for x in range(2, 17):
			_open_tile(Vector2i(x, y), 2.0)
	for y in range(5, 11):
		_open_tile(Vector2i(12, y), -3.0)

	for x in range(17, 22):
		var coal_tile: Dictionary = _tile(Vector2i(x, 14))
		coal_tile["terrain"] = "coal_vein"
		coal_tile["hardness"] = 1.2

	_set_building(Vector2i(4, 16), "storage", 1)
	_set_building(Vector2i(8, 16), "earth_furnace", 1)
	_tile(Vector2i(8, 16))["stored"] = {"coal": 0}
	_set_building(Vector2i(14, 16), "research_desk", 1)
	for x in range(3, 13):
		_set_building(Vector2i(x, 10), "dormitory_bed", 1)

func _build_initial_workers() -> void:
	workers = [
		_make_worker("Batu", "digger", Vector2i(3, 16), ["rock_veteran", "reckless"], true),
		_make_worker("Qulan", "digger", Vector2i(4, 16), ["ore_sense", "dark_fear"], true),
		_make_worker("Liang", "builder", Vector2i(5, 16), ["steady_hand", "woodcraft"], true),
		_make_worker("Naran", "researcher", Vector2i(6, 16), ["patient_scholar", "paper_planner"], true),
		_make_worker("Temur", "hauler", Vector2i(7, 16), ["fast_foot", "strong_back"], true),
		_make_worker("Hada", "furnace_tender", Vector2i(8, 16), ["heat_tolerant", "coal_saver"], true),
		_make_worker("Bao", "cook", Vector2i(9, 16), ["good_cook", "slow_worker"], true),
		_make_worker("Sude", "medic", Vector2i(10, 16), ["herbalist", "frail"], true),
	]

func _make_worker(name: String, profession: String, pos: Vector2i, traits: Array, assign_id: bool) -> Dictionary:
	var skills = _base_skills_for_profession(profession)
	return {
		"id": workers.size() if assign_id else -1,
		"name": name,
		"profession": profession,
		"skills": skills,
		"traits": traits.duplicate(true),
		"pos": pos,
		"task": EMPTY_TASK.duplicate(true),
		"carry": {},
		"hunger": 0.0,
		"fatigue": 0.0,
		"body_temperature": 37.0,
		"breath": 100.0,
		"alive": true,
	}

func _base_skills_for_profession(profession: String) -> Dictionary:
	var skills = {
		"digging": 0,
		"building": 0,
		"hauling": 0,
		"furnace": 0,
		"research": 0,
		"medicine": 0,
		"guard": 0,
		"cooking": 0,
		"husbandry": 0,
	}
	match profession:
		"digger":
			skills["digging"] = 3
			skills["hauling"] = 1
		"builder":
			skills["building"] = 3
			skills["digging"] = 1
		"hauler":
			skills["hauling"] = 3
			skills["guard"] = 1
		"furnace_tender":
			skills["furnace"] = 3
			skills["building"] = 1
		"researcher":
			skills["research"] = 3
			skills["building"] = 1
		"medic":
			skills["medicine"] = 3
			skills["cooking"] = 1
		"guard":
			skills["guard"] = 3
			skills["hauling"] = 1
		"cook":
			skills["cooking"] = 3
			skills["hauling"] = 1
	return skills

func _generate_automatic_errands() -> void:
	var furnace_pos = _find_building("earth_furnace")
	if furnace_pos != Vector2i(-1, -1):
		var furnace: Dictionary = _tile(furnace_pos)
		var stored: Dictionary = furnace["stored"]
		if int(stored.get("coal", 0)) > 0 and not _has_pending_or_active("operate_furnace", furnace_pos):
			_add_errand({
				"type": "operate_furnace",
				"target": furnace_pos,
				"priority": 6,
				"progress": 0.0,
				"required_skill": "furnace",
			})

	if not bool(tech_unlocked.get("firecraft", false)) and _has_pending_or_active("research", _find_building("research_desk")) == false:
		if float(tech_progress.get("firecraft", 0.0)) > 0.0:
			request_research("firecraft", 4)

func _assign_idle_workers() -> void:
	for worker in workers:
		if not bool(worker["alive"]):
			continue
		if String(worker["task"].get("type", "idle")) != "idle":
			continue
		var best_index = -1
		var best_score = -99999.0
		for i in range(errands.size()):
			var errand: Dictionary = errands[i]
			if not _worker_can_do(worker, errand):
				continue
			var targets = _target_positions_for_errand(errand)
			if targets.is_empty():
				continue
			var distance = _path_distance(Vector2i(worker["pos"]), targets)
			if distance < 0:
				continue
			var skill_name = String(errand.get("required_skill", "hauling"))
			var skill = int(worker["skills"].get(skill_name, 0))
			var score = float(errand.get("priority", 0)) * 10.0 + float(skill) * 5.0 - float(distance)
			if score > best_score:
				best_score = score
				best_index = i
		if best_index >= 0:
			worker["task"] = errands[best_index].duplicate(true)
			errands.remove_at(best_index)

func _process_workers() -> void:
	for worker in workers:
		if not bool(worker["alive"]):
			continue
		var task: Dictionary = worker["task"]
		if String(task.get("type", "idle")) == "idle":
			continue
		var targets = _target_positions_for_errand(task)
		if targets.is_empty():
			worker["task"] = EMPTY_TASK.duplicate(true)
			continue
		var pos = Vector2i(worker["pos"])
		if not _pos_in_array(pos, targets):
			var next = _next_step_toward(pos, targets)
			if next != pos:
				worker["pos"] = next
			continue
		_apply_task_progress(worker)

func _apply_task_progress(worker: Dictionary) -> void:
	var task: Dictionary = worker["task"]
	var skill_name = String(task.get("required_skill", "hauling"))
	var speed = _worker_speed(worker, skill_name)
	task["progress"] = float(task.get("progress", 0.0)) + speed
	worker["task"] = task
	if float(task["progress"]) < _task_required_progress(task):
		return
	var completed_type = String(task["type"])
	var target = Vector2i(task["target"])
	match completed_type:
		"dig":
			_complete_dig(target)
		"build":
			_complete_build(target, String(task["build_type"]))
		"haul":
			_complete_haul(target, String(task["resource"]), int(task["amount"]))
		"operate_furnace":
			_complete_operate_furnace(target)
		"research":
			_complete_research(String(task["branch"]), worker)
		"upgrade":
			_complete_upgrade(target, String(task["upgrade_id"]))
	_record_completion(completed_type, String(worker["profession"]))
	worker["task"] = EMPTY_TASK.duplicate(true)

func _complete_dig(pos: Vector2i) -> void:
	var tile: Dictionary = _tile(pos)
	var terrain = String(tile["terrain"])
	_open_tile(pos, -4.0)
	tile["dig_order"] = false
	if terrain == "coal_vein":
		resources["coal"] = int(resources.get("coal", 0)) + 6
	else:
		resources["stone"] = int(resources.get("stone", 0)) + 2
	event_logged.emit("Dug tile %s and recovered %s." % [str(pos), terrain])

func _complete_build(pos: Vector2i, build_type: String) -> void:
	var tile: Dictionary = _tile(pos)
	var required = _build_requirements(build_type)
	if not _consume_resources(required):
		tile["blueprint"] = ""
		event_logged.emit("Build cancelled for %s: missing resources." % build_type)
		return
	if _is_floor_like(build_type):
		tile["construction"] = build_type
	else:
		_set_building(pos, build_type, 1)
	tile["blueprint"] = ""
	event_logged.emit("Built %s at %s." % [build_type, str(pos)])

func _complete_haul(pos: Vector2i, resource: String, amount: int) -> void:
	if int(resources.get(resource, 0)) < amount:
		return
	resources[resource] = int(resources[resource]) - amount
	var tile: Dictionary = _tile(pos)
	var stored: Dictionary = tile.get("stored", {})
	stored[resource] = int(stored.get(resource, 0)) + amount
	tile["stored"] = stored
	event_logged.emit("Hauled %d %s to %s." % [amount, resource, String(tile["building"])])

func _complete_operate_furnace(pos: Vector2i) -> void:
	var tile: Dictionary = _tile(pos)
	var stored: Dictionary = tile.get("stored", {})
	if int(stored.get("coal", 0)) <= 0:
		return
	stored["coal"] = int(stored["coal"]) - 1
	tile["stored"] = stored
	var level = int(tile.get("building_level", 1))
	var heat = 7.0 if level >= 2 else 4.5
	var smoke = 3.0 if level >= 2 else 5.0
	tile["temperature"] = float(tile["temperature"]) + heat
	tile["smoke"] = float(tile["smoke"]) + smoke
	tile["air"] = max(0.0, float(tile["air"]) - smoke * 0.25)
	event_logged.emit("Furnace tended: heat %.1f, smoke %.1f." % [heat, smoke])

func _complete_research(branch: String, worker: Dictionary) -> void:
	var amount = 2.0 + float(worker["skills"].get("research", 0))
	tech_progress[branch] = float(tech_progress.get(branch, 0.0)) + amount
	if float(tech_progress[branch]) >= 12.0:
		tech_unlocked[branch] = true
		event_logged.emit("Tech unlocked: %s." % branch)

func _complete_upgrade(pos: Vector2i, upgrade_id: String) -> void:
	var tile: Dictionary = _tile(pos)
	var required = _upgrade_requirements(upgrade_id)
	if not _consume_resources(required):
		event_logged.emit("Upgrade cancelled for %s: missing resources." % upgrade_id)
		return
	if upgrade_id == "rammed_earth_furnace":
		tile["building_level"] = 2
		tile["building"] = "earth_furnace"
		event_logged.emit("Earth furnace upgraded to rammed-earth furnace.")

func _operate_passive_buildings() -> void:
	for tile in tiles:
		if String(tile["building"]) == "flue_vent":
			var removed = min(float(tile["smoke"]), 9.0)
			tile["smoke"] = float(tile["smoke"]) - removed
			smoke_exhausted += removed
			for n in _neighbors(Vector2i(int(tile["x"]), int(tile["y"]))):
				var other: Dictionary = _tile(n)
				var pull = min(float(other["smoke"]), 1.8)
				other["smoke"] = float(other["smoke"]) - pull
				tile["smoke"] = float(tile["smoke"]) + pull * 0.25
				smoke_exhausted += pull * 0.75

func _diffuse_temperature() -> void:
	var next_values = []
	for tile in tiles:
		next_values.append(float(tile["temperature"]))
	for tile in tiles:
		if bool(tile["solid"]):
			continue
		var pos = Vector2i(int(tile["x"]), int(tile["y"]))
		var idx = _idx(pos)
		var current = float(tile["temperature"])
		var total = current
		var count = 1.0
		for n in _neighbors(pos):
			var other: Dictionary = _tile(n)
			if bool(other["solid"]):
				continue
			total += float(other["temperature"])
			count += 1.0
		var outside_loss = -0.12 if pos.y <= 5 else -0.03
		next_values[idx] = lerp(current, total / count, 0.18) + outside_loss
	for i in range(tiles.size()):
		tiles[i]["temperature"] = next_values[i]

func _diffuse_air_and_smoke() -> void:
	var next_air = []
	var next_smoke = []
	for tile in tiles:
		next_air.append(float(tile["air"]))
		next_smoke.append(float(tile["smoke"]))
	for tile in tiles:
		if bool(tile["solid"]):
			continue
		var pos = Vector2i(int(tile["x"]), int(tile["y"]))
		var idx = _idx(pos)
		for n in _neighbors(pos):
			var other: Dictionary = _tile(n)
			if bool(other["solid"]):
				continue
			var n_idx = _idx(n)
			var smoke_delta = (float(tile["smoke"]) - float(other["smoke"])) * 0.08
			next_smoke[idx] -= smoke_delta
			next_smoke[n_idx] += smoke_delta
			var air_delta = (float(tile["air"]) - float(other["air"])) * 0.04
			next_air[idx] -= air_delta
			next_air[n_idx] += air_delta
	for i in range(tiles.size()):
		tiles[i]["air"] = clamp(next_air[i], 0.0, 120.0)
		tiles[i]["smoke"] = clamp(next_smoke[i], 0.0, 120.0)

func _tick_worker_needs() -> void:
	for worker in workers:
		if not bool(worker["alive"]):
			continue
		var tile: Dictionary = _tile(Vector2i(worker["pos"]))
		var ambient_temperature = float(tile["temperature"])
		var traits: Array = worker["traits"]
		worker["hunger"] = float(worker["hunger"]) + 0.08
		worker["fatigue"] = float(worker["fatigue"]) + 0.05
		if ambient_temperature < -10.0:
			var cold_loss = 0.05
			if traits.has("cold_shy"):
				cold_loss += 0.02
			if traits.has("heat_tolerant"):
				cold_loss -= 0.02
			worker["body_temperature"] = float(worker["body_temperature"]) - max(0.01, cold_loss)
		elif ambient_temperature >= -4.0:
			worker["body_temperature"] = min(37.0, float(worker["body_temperature"]) + 0.08)
		elif ambient_temperature >= -8.0:
			worker["body_temperature"] = min(37.0, float(worker["body_temperature"]) + 0.02)
		if float(tile["smoke"]) > 45.0 or float(tile["air"]) < 35.0:
			worker["breath"] = float(worker["breath"]) - 0.35
		else:
			worker["breath"] = min(100.0, float(worker["breath"]) + 0.08)

func _check_failure() -> void:
	for worker in workers:
		if float(worker["body_temperature"]) < 30.0:
			failure_reason = "%s collapsed from cold exposure." % String(worker["name"])
			return
		if float(worker["breath"]) <= 0.0:
			failure_reason = "%s suffocated in smoke or stale air." % String(worker["name"])
			return
	if int(resources.get("grain", 0)) <= 0:
		failure_reason = "Grain reserve depleted."

func _worker_can_do(worker: Dictionary, errand: Dictionary) -> bool:
	var skill_name = String(errand.get("required_skill", "hauling"))
	if int(worker["skills"].get(skill_name, 0)) <= 0:
		if skill_name != "hauling":
			return false
	if String(errand["type"]) == "upgrade" and not _can_upgrade(_tile(Vector2i(errand["target"])), String(errand["upgrade_id"])):
		return false
	if String(errand["type"]) == "build" and not _has_resources(_build_requirements(String(errand["build_type"]))):
		return false
	return true

func _worker_speed(worker: Dictionary, skill_name: String) -> float:
	var speed = 1.0 + float(worker["skills"].get(skill_name, 0)) * 0.35
	var traits: Array = worker["traits"]
	if traits.has("fast_foot") and skill_name == "hauling":
		speed += 0.4
	if traits.has("strong_back") and skill_name == "hauling":
		speed += 0.35
	if traits.has("rock_veteran") and skill_name == "digging":
		speed += 0.35
	if traits.has("steady_hand") and skill_name == "building":
		speed += 0.25
	if traits.has("coal_saver") and skill_name == "furnace":
		speed += 0.15
	if traits.has("slow_worker"):
		speed -= 0.2
	if traits.has("frail") and (skill_name == "hauling" or skill_name == "digging"):
		speed -= 0.25
	return max(0.35, speed)

func _task_required_progress(task: Dictionary) -> float:
	match String(task["type"]):
		"dig":
			var tile: Dictionary = _tile(Vector2i(task["target"]))
			return 3.0 + float(tile["hardness"])
		"build":
			return 4.0
		"haul":
			return 2.0
		"operate_furnace":
			return 2.5
		"research":
			return 1.0
		"upgrade":
			return 6.0
	return 2.0

func _target_positions_for_errand(errand: Dictionary) -> Array:
	var target = Vector2i(errand["target"])
	if not _is_valid(target):
		return []
	if String(errand["type"]) == "dig":
		var result = []
		for n in _neighbors(target):
			if _is_walkable(n):
				result.append(n)
		return result
	if _is_walkable(target):
		return [target]
	var adjacent = []
	for n in _neighbors(target):
		if _is_walkable(n):
			adjacent.append(n)
	return adjacent

func _path_distance(start: Vector2i, targets: Array) -> int:
	if _pos_in_array(start, targets):
		return 0
	var queue = [start]
	var distance = {_pos_key(start): 0}
	var cursor = 0
	while cursor < queue.size():
		var pos: Vector2i = queue[cursor]
		cursor += 1
		var current_dist = int(distance[_pos_key(pos)])
		for n in _neighbors(pos):
			if not _is_walkable(n):
				continue
			var key = _pos_key(n)
			if distance.has(key):
				continue
			if _pos_in_array(n, targets):
				return current_dist + 1
			distance[key] = current_dist + 1
			queue.append(n)
	return -1

func _next_step_toward(start: Vector2i, targets: Array) -> Vector2i:
	if _pos_in_array(start, targets):
		return start
	var queue = [start]
	var came_from = {_pos_key(start): start}
	var cursor = 0
	var found = Vector2i(-1, -1)
	while cursor < queue.size():
		var pos: Vector2i = queue[cursor]
		cursor += 1
		for n in _neighbors(pos):
			if not _is_walkable(n):
				continue
			var key = _pos_key(n)
			if came_from.has(key):
				continue
			came_from[key] = pos
			if _pos_in_array(n, targets):
				found = n
				cursor = queue.size()
				break
			queue.append(n)
	if found == Vector2i(-1, -1):
		return start
	var step = found
	while Vector2i(came_from[_pos_key(step)]) != start:
		step = Vector2i(came_from[_pos_key(step)])
	return step

func _add_errand(errand: Dictionary) -> void:
	if _has_pending_or_active(String(errand["type"]), Vector2i(errand["target"])):
		return
	errands.append(errand)

func _has_pending_or_active(errand_type: String, target: Vector2i) -> bool:
	if target == Vector2i(-1, -1):
		return false
	for errand in errands:
		if String(errand["type"]) == errand_type and Vector2i(errand["target"]) == target:
			return true
	for worker in workers:
		var task: Dictionary = worker["task"]
		if String(task.get("type", "idle")) == errand_type and task.has("target") and Vector2i(task["target"]) == target:
			return true
	return false

func _record_completion(errand_type: String, profession: String) -> void:
	completed[errand_type] = int(completed.get(errand_type, 0)) + 1
	if not completed_by_profession.has(profession):
		completed_by_profession[profession] = {}
	var bucket: Dictionary = completed_by_profession[profession]
	bucket[errand_type] = int(bucket.get(errand_type, 0)) + 1
	completed_by_profession[profession] = bucket

func _build_requirements(build_type: String) -> Dictionary:
	match build_type:
		"timber_floor":
			return {"timber": 1}
		"wood_door":
			return {"timber": 2}
		"ladder":
			return {"timber": 2}
		"flue_vent":
			return {"stone": 2, "timber": 1}
		"dormitory_bed":
			return {"timber": 3}
		"storage":
			return {"timber": 2}
		"research_desk":
			return {"timber": 3, "tools": 1}
		"earth_furnace":
			return {"stone": 4, "iron": 1}
	return {}

func _upgrade_requirements(upgrade_id: String) -> Dictionary:
	if upgrade_id == "rammed_earth_furnace":
		return {"stone": 8, "iron": 2, "tools": 1}
	return {}

func _can_upgrade(tile: Dictionary, upgrade_id: String) -> bool:
	if upgrade_id == "rammed_earth_furnace":
		return String(tile["building"]) == "earth_furnace" and int(tile["building_level"]) == 1 and bool(tech_unlocked.get("firecraft", false))
	return false

func _has_resources(required: Dictionary) -> bool:
	for key in required.keys():
		if int(resources.get(String(key), 0)) < int(required[key]):
			return false
	return true

func _consume_resources(required: Dictionary) -> bool:
	if not _has_resources(required):
		return false
	for key in required.keys():
		resources[String(key)] = int(resources[String(key)]) - int(required[key])
	return true

func _is_floor_like(build_type: String) -> bool:
	return build_type == "timber_floor" or build_type == "ladder" or build_type == "wood_door"

func _open_tile(pos: Vector2i, temperature: float) -> void:
	var tile: Dictionary = _tile(pos)
	tile["solid"] = false
	tile["terrain"] = "empty"
	tile["temperature"] = temperature
	tile["air"] = 95.0
	tile["smoke"] = 0.0

func _set_building(pos: Vector2i, building_type: String, level: int) -> void:
	var tile: Dictionary = _tile(pos)
	tile["building"] = building_type
	tile["building_level"] = level
	if not tile.has("stored") or typeof(tile["stored"]) != TYPE_DICTIONARY:
		tile["stored"] = {}

func _find_building(building_type: String) -> Vector2i:
	for tile in tiles:
		if String(tile["building"]) == building_type:
			return Vector2i(int(tile["x"]), int(tile["y"]))
	return Vector2i(-1, -1)

func _count_buildings(building_type: String) -> int:
	var count = 0
	for tile in tiles:
		if String(tile["building"]) == building_type:
			count += 1
	return count

func _find_spawn_position() -> Vector2i:
	for pos in [Vector2i(3, 16), Vector2i(4, 16), Vector2i(5, 16), Vector2i(6, 16)]:
		if _is_walkable(pos):
			return pos
	return Vector2i(2, 16)

func _is_walkable(pos: Vector2i) -> bool:
	if not _is_valid(pos):
		return false
	var tile: Dictionary = _tile(pos)
	if bool(tile["solid"]):
		return false
	if String(tile["construction"]) == "wall":
		return false
	return true

func _neighbors(pos: Vector2i) -> Array:
	var result = []
	for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n = pos + offset
		if _is_valid(n):
			result.append(n)
	return result

func _pos_in_array(pos: Vector2i, values: Array) -> bool:
	for value in values:
		if Vector2i(value) == pos:
			return true
	return false

func _idx(pos: Vector2i) -> int:
	return pos.y * WIDTH + pos.x

func _tile(pos: Vector2i) -> Dictionary:
	return tiles[_idx(pos)]

func _is_valid(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.y >= 0 and pos.x < WIDTH and pos.y < HEIGHT

func _pos_key(pos: Vector2i) -> String:
	return "%d,%d" % [pos.x, pos.y]

