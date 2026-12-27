extends Control
## The health of the creature that gets hit: one pip per hit it can take. enemy_demo.gd moves it above the creature.


func _draw() -> void:
	var target: CreatureEnemy = owner.target
	if target == null:
		return
	var wide := target.max_health * 30.0 - 6.0
	for i in target.max_health:
		var box := Rect2(-wide / 2.0 + i * 30.0, 0, 24, 9)
		draw_rect(box.grow(2), Color("22303a"))
		draw_rect(box, Color("e0452b") if i < target.health else Color("5d6a70"))
