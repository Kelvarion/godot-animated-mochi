extends Node3D
## Play the six clips of Mochi and watch it hit the other bunny. Every sound and effect comes from creature_enemy.gd.

const ENEMY := preload("creature_enemy.tscn")
const CREATURES: Array[String] = ["mochi", "pebble", "pip", "puddle", "glim", "nibble", "bzz", "chomp"]
const CLIPS: Array[String] = ["idle", "move", "happy", "attack", "hit", "death"]
## Body and accent colour of every coat. The first one is the coat as painted.
const COATS: Array[Dictionary] = [
	{},
	{"body": Color("5b83c9"), "accent": Color("f2c14e")},
	{"body": Color("c9563f"), "accent": Color("2f4a78")},
	{"body": Color("5a9a78"), "accent": Color("24454f")},
	{"body": Color("574f66"), "accent": Color("d9694f")},
	{"body": Color("d8a04a"), "accent": Color("5a3f74")},
]

var hero: CreatureEnemy
var target: CreatureEnemy
var here: Array[String] = []
var picked := 0
var coat := 0

@onready var _names: BoxContainer = %Names
@onready var _coats: GridContainer = %Coats
@onready var _clips: BoxContainer = %Clips
@onready var _slow: CheckButton = %Slow
@onready var _boxes: CheckButton = %Boxes
@onready var _pips: Control = %Pips
@onready var _camera: Camera3D = $Camera


func _ready() -> void:
	# Several sounds can fall on one frame. The limiter keeps their sum from clipping.
	if AudioServer.get_bus_effect_count(0) == 0:
		AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	for creature in CREATURES:
		if ResourceLoader.exists(CreatureEnemy.MODEL % creature):
			here.append(creature)
			_button(_names, creature.capitalize(), pick.bind(here.size() - 1))
	%NamesPanel.visible = here.size() > 1
	for i in CLIPS.size():
		_button(_clips, "%d  %s" % [i + 1, CLIPS[i].capitalize()], play.bind(CLIPS[i]))
	for i in COATS.size():
		_swatch(i)
	_slow.toggled.connect(func(on: bool) -> void: Engine.time_scale = 0.25 if on else 1.0)
	_boxes.toggled.connect(func(on: bool) -> void:
		hero.show_hitbox = on)
	pick(0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var key := (event as InputEventKey).keycode
	if key >= KEY_1 and key <= KEY_6:
		play(CLIPS[key - KEY_1])
	match key:
		KEY_LEFT:
			pick(wrapi(picked - 1, 0, here.size()))
		KEY_RIGHT:
			pick(wrapi(picked + 1, 0, here.size()))
		KEY_C:
			wear((coat + 1) % COATS.size())
		KEY_H:
			_boxes.button_pressed = not _boxes.button_pressed
		KEY_S:
			_slow.button_pressed = not _slow.button_pressed


func pick(index: int) -> void:
	picked = index
	coat = 0
	for old: CreatureEnemy in [hero, target]:
		if old:
			old.queue_free()
	hero = _enemy(here[index])
	target = _enemy(here[(index + 1) % here.size()])
	if here.size() == 1:
		target.recolour(COATS[2])
	# Far enough apart that the strike ends inside the other body.
	var gap := hero.strike_reach() + target.body_front() - 0.2
	hero.position.x = -gap / 2.0
	hero.rotation.y = PI / 2.0
	target.position.x = gap / 2.0
	target.rotation.y = -PI / 2.0
	hero.show_hitbox = _boxes.button_pressed
	%Timeline.foe = hero
	_pips.queue_redraw()
	_press(_names, index)
	_press(_coats, 0)


func play(clip: String) -> void:
	if hero.dead:
		hero.revive()
	match clip:
		"idle":
			hero.set_moving(false)
		"move":
			hero.set_moving(true)
		"happy":
			hero.cheer()
		"attack":
			hero.attack()
		"hit":
			# No damage: only the recoil, the flash, the sparks and the sound.
			hero.take_hit(0, hero.to_global(Vector3(0, hero.body_height() * 0.5, hero.body_front())))
		"death":
			hero.die()


func wear(index: int) -> void:
	coat = index
	hero.recolour(COATS[index])
	_press(_coats, index)


func _enemy(creature: String) -> CreatureEnemy:
	var foe: CreatureEnemy = ENEMY.instantiate()
	foe.creature = creature
	add_child(foe)
	foe.removed.connect(_bring_back.bind(foe))
	foe.health_changed.connect(func(_left: int) -> void: _pips.queue_redraw())
	foe.clip_started.connect(func(clip: String) -> void:
		if foe == hero:
			_press(_clips, CLIPS.find(clip)))
	return foe


func _bring_back(foe: CreatureEnemy) -> void:
	await get_tree().create_timer(1.1).timeout
	if is_instance_valid(foe) and foe.dead:
		foe.revive()


func _button(row: BoxContainer, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	row.add_child(button)


func _swatch(index: int) -> void:
	var button := Button.new()
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(56, 40)
	button.tooltip_text = "Painted coat" if index == 0 else "Coat %d" % index
	button.pressed.connect(wear.bind(index))
	button.draw.connect(func() -> void:
		var inner := Rect2(7, 7, button.size.x - 14, button.size.y - 14)
		if index == 0:
			var font := button.get_theme_default_font()
			var ink := Color("f7f2e8") if button.button_pressed else Color("22303a")
			button.draw_string(font, Vector2(0, 26), "own", HORIZONTAL_ALIGNMENT_CENTER, button.size.x, 15, ink)
			return
		button.draw_rect(inner, COATS[index]["body"])
		button.draw_rect(Rect2(inner.position + Vector2(inner.size.x * 0.66, 0), Vector2(inner.size.x * 0.34, inner.size.y)), COATS[index]["accent"]))
	_coats.add_child(button)


# Keeps the button of the running clip, the creature or the coat pressed, however it was chosen.
func _press(row: Container, index: int) -> void:
	for i in row.get_child_count():
		(row.get_child(i) as Button).set_pressed_no_signal(i == index)


func _process(_delta: float) -> void:
	_pips.position = _camera.unproject_position(target.global_position + Vector3(0, target.body_height() + 0.55, 0))
