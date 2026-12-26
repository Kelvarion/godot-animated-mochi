extends Node3D
## Three bunnies from one GLB file. 1, 2 and 3 change the loop, Space gives them new coats.

const MOCHI := preload("res://addons/kelvarion_creatures/mochi.glb")
const MASK := preload("res://addons/kelvarion_creatures/mochi_regions.png")
const LOOPS: Array[String] = ["idle", "move", "happy"]
const COATS: Array[Dictionary] = [
	{},
	{"body": Color("8a5a3c"), "accent": Color("c9483a")},
	{"body": Color("6b7f9e"), "accent": Color("e9b23f")},
	{"body": Color("4c4650"), "accent": Color("4fa08b")},
	{"body": Color("d9a35f"), "accent": Color("5a4a78")},
]

var bunnies: Array[Node3D] = []
var shift := 0


func _ready() -> void:
	_stage()
	for i in 3:
		var bunny: Node3D = MOCHI.instantiate()
		bunny.position.x = (i - 1) * 3.9
		bunny.rotation_degrees.y = 18.0 - i * 18.0
		add_child(bunny)
		bunnies.append(bunny)
	_coats()
	_play("idle")


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match (event as InputEventKey).keycode:
		KEY_1, KEY_2, KEY_3:
			_play(LOOPS[(event as InputEventKey).keycode - KEY_1])
		KEY_SPACE:
			shift += 1
			_coats()


func _play(loop: String) -> void:
	for i in 3:
		var player: AnimationPlayer = bunnies[i].get_node("AnimationPlayer")
		player.play(loop, 0.2)
		player.seek(player.current_animation_length * i / 3.0)


func _coats() -> void:
	for i in 3:
		RegionRecolor.apply(bunnies[i], MASK, COATS[(i + shift) % COATS.size()])


func _stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("e4e6e0")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("dfe6ee")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.0
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -38, 0)
	sun.light_energy = 1.3
	sun.light_color = Color("ffeeda")
	sun.shadow_enabled = true
	sun.shadow_normal_bias = 3.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(200, 200)
	ground.mesh = plane
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("bccbc6")
	paint.roughness = 1.0
	ground.material_override = paint
	add_child(ground)

	var camera := Camera3D.new()
	camera.fov = 26
	add_child(camera)
	camera.look_at_from_position(Vector3(0, 5.8, 15.6), Vector3(0, 1.3, 0))

	var help := Label.new()
	help.text = "1  idle     2  move     3  happy     Space  new coats"
	help.add_theme_font_size_override("font_size", 22)
	help.add_theme_color_override("font_color", Color("2b383a"))
	help.position = Vector2(36, 656)
	add_child(help)
