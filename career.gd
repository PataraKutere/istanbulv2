extends RefCounted

enum Job { COURIER, CARGO, PASSENGER }
enum Phase { IDLE, PICKUP, CARRY, LOADED, DELIVERY }
var money: int = 1500
var xp: int = 0
var fuel: float = 30.0
var job: int = Job.COURIER
var phase: int = Phase.IDLE
var weight: float = 0.0
var damage: float = 0.0

func accept(kind: int) -> bool:
	if phase != Phase.IDLE or kind < 0 or kind > 2:
		return false
	job = kind
	phase = Phase.PICKUP
	damage = 0.0
	weight = 0.0
	return true

func pickup() -> bool:
	if phase != Phase.PICKUP:
		return false
	phase = Phase.LOADED if job == Job.PASSENGER else Phase.CARRY
	weight = [2.0, 45.0, 75.0][job]
	return true

func load_cargo(capacity: float, trunk_open: bool) -> bool:
	if phase != Phase.CARRY or not trunk_open or weight > capacity:
		return false
	phase = Phase.LOADED
	return true

func arrive() -> bool:
	if phase != Phase.LOADED:
		return false
	phase = Phase.DELIVERY
	return true

func finish() -> int:
	if phase != Phase.DELIVERY:
		return 0
	var reward := int([120, 240, 180][job] * (1.0 - clampf(damage, 0.0, 0.8)))
	money += reward
	xp += 10
	phase = Phase.IDLE
	weight = 0.0
	return reward

func save_game(path: String = "user://career.json") -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"version":1,"money":money,"xp":xp,"fuel":fuel,"job":job,"phase":phase,"weight":weight,"damage":damage}))
	return true

func load_game(path: String = "user://career.json") -> bool:
	if not FileAccess.file_exists(path):
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not d is Dictionary or d.get("version") != 1:
		return false
	money = maxi(0, int(d.get("money", 1500)))
	xp = maxi(0, int(d.get("xp", 0)))
	fuel = clampf(float(d.get("fuel", 30)), 0, 60)
	job = clampi(int(d.get("job", 0)), 0, 2)
	phase = clampi(int(d.get("phase", 0)), 0, 4)
	weight = maxf(0, float(d.get("weight", 0)))
	damage = clampf(float(d.get("damage", 0)), 0, 1)
	return true
