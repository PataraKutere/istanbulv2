extends SceneTree
const Career = preload("res://career.gd")
func _initialize() -> void:
	var c = Career.new()
	var ok: bool = c.accept(0) and not c.accept(1) and c.pickup()
	ok = ok and not c.load_cargo(1, true) and not c.load_cargo(10, false)
	ok = ok and c.load_cargo(10, true) and c.arrive() and c.finish() == 120
	ok = ok and c.finish() == 0 and c.accept(1) and c.pickup()
	ok = ok and not c.load_cargo(20, true) and c.load_cargo(60, true)
	ok = ok and c.arrive() and c.finish() == 240
	ok = ok and c.accept(2) and c.pickup() and c.arrive() and c.finish() == 180
	ok = ok and c.money == 2040 and c.xp == 30
	ok = ok and c.save_game("user://career_test.json")
	var restored = Career.new()
	ok = ok and restored.load_game("user://career_test.json") and restored.money == 2040
	print("Career regression: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
