class_name CreatureEnemy
extends Node3D
## One creature of the pack as an enemy. The clips, the hitbox, the sounds and the effects follow COMBAT_MANIFEST.json.
##
##   var foe: CreatureEnemy = preload("res://addons/kelvarion_creatures/enemy/creature_enemy.tscn").instantiate()
##   foe.creature = "mochi"
##   add_child(foe)
##   foe.attack()
##
## The hitbox looks for Area3D nodes on HURT_LAYER. If the parent of such an area has a method
## take_hit(damage: int, point: Vector3, heavy: bool), that method is called once per attack.
## Give your player an Area3D on that layer and a take_hit method, and the creatures can hit it.

signal clip_started(clip: String)
signal hitbox_changed(on: bool)
signal struck(target: Node)
signal health_changed(left: int)
signal died
signal removed

## Where the files of the pack lie. If you put them into another folder, change FOLDER.
const FOLDER := "res://addons/kelvarion_creatures/"
const MODEL := FOLDER + "%s.glb"
const MASK := FOLDER + "%s_regions.png"
const SOUND := FOLDER + "audio/ogg/%s.ogg"
const FPS := 30.0
const HURT_LAYER := 1 << 7
const SPARKS := preload("vfx/hit_sparks.tscn")
const POOF := preload("vfx/death_poof.tscn")
const FLASH := preload("vfx/hit_flash.gdshader")

## Second inside each attack sound at which the blow lands (CUE_SHEET.md). The sound starts that much before the strike.
const SOUND_CONTACT := {
	"mochi": 0.10, "pip": 0.12, "nibble": 0.15, "puddle": 0.12, "glim": 0.18, "pebble": 0.14, "bzz": 0.28, "chomp": 0.19,
}
const GLOW := {"glim": 1.6, "chomp": 2.2}
const HEAVY: Array[String] = ["nibble", "chomp"]

@export var creature := "mochi"
@export var max_health := 3
@export var damage := 1
## Shows the hitbox as a ball: faint while it is off, red while it can hit.
@export var show_hitbox := false:
	set(value):
		show_hitbox = value
		for ball in _balls:
			ball.visible = value

var clip := ""
var health := 0
var dead := false
var moving := false
var model: Node3D
var player: AnimationPlayer
var data: Dictionary

var _hitboxes: Array[Area3D] = []
var _balls: Array[MeshInstance3D] = []
var _already_hit: Array[Node] = []
var _hitbox_on := false
var _swing_heard := false
var _flash: ShaderMaterial
var _flash_tween: Tween

@onready var _voice: AudioStreamPlayer3D = $Voice
@onready var _impact: AudioStreamPlayer3D = $Impact
@onready var _hurtbox: Area3D = $Hurtbox


func _ready() -> void:
	var manifest: JSON = load(FOLDER + "COMBAT_MANIFEST.json")
	data = manifest.data["creatures"][creature]["clips"]
	model = (load(MODEL % creature) as PackedScene).instantiate()
	add_child(model)
	player = model.get_node("AnimationPlayer")
	for loop: String in ["idle", "move", "happy"]:
		player.get_animation(loop).loop_mode = Animation.LOOP_LINEAR
	player.animation_finished.connect(_on_clip_finished)
	if GLOW.has(creature):
		for part: MeshInstance3D in _parts():
			for i in part.mesh.get_surface_count():
				(part.mesh.surface_get_material(i) as BaseMaterial3D).emission_energy_multiplier = GLOW[creature]
	_flash = ShaderMaterial.new()
	_flash.shader = FLASH
	_make_hurtbox()
	_make_hitboxes()
	health = max_health
	_play("idle", 0.0)


func attack() -> bool:
	if dead or clip == "attack":
		return false
	_already_hit.clear()
	_swing_heard = false
	_play("attack")
	return true


func take_hit(amount: int, point: Vector3, heavy := false) -> void:
	if dead:
		return
	_spark(point, heavy)
	_sound(_impact, "vfx/vfx_hit_heavy" if heavy else "vfx/vfx_hit_soft")
	_pulse()
	health = maxi(health - amount, 0)
	health_changed.emit(health)
	if health == 0:
		die()
	else:
		_play("hit", 0.05)
		_sound(_voice, "%s/%s_hit" % [creature, creature])


func die() -> void:
	if dead:
		return
	dead = true
	health = 0
	health_changed.emit(0)
	_play("death", 0.05)
	_sound(_voice, "%s/%s_death" % [creature, creature])
	died.emit()


func cheer() -> void:
	if not dead:
		_play("happy")
		_sound(_voice, "%s/%s_happy" % [creature, creature])


func set_moving(on: bool) -> void:
	moving = on
	if not dead and clip != "attack" and clip != "hit":
		_rest()


func revive() -> void:
	dead = false
	health = max_health
	health_changed.emit(health)
	model.show()
	_play("idle", 0.0)


## colours as in region_recolor.gd, for example {"body": Color("5b7fc4"), "accent": Color("f2c14e")}. Empty: the painted coat.
func recolour(colours: Dictionary) -> void:
	for part: MeshInstance3D in _parts():
		for i in part.mesh.get_surface_count():
			part.set_surface_override_material(i, null)
	if not colours.is_empty():
		var mask: Texture2D = load(MASK % creature)
		RegionRecolor.apply(model, mask, colours, GLOW.get(creature, 1.0))
	_sound(_impact, "vfx/vfx_recolor_pop")


## How far the strike reaches in front of the creature, and how far the body does, in metres.
func strike_reach() -> float:
	return data["attack"]["reach_m"]


func body_front() -> float:
	return _box().end.z


func body_height() -> float:
	return _box().end.y


func frame() -> float:
	return player.current_animation_position * FPS if player.is_playing() else float(data[clip]["frames"])


func _physics_process(_delta: float) -> void:
	if clip != "attack":
		_switch_hitbox(false)
		return
	var strike: Dictionary = data["attack"]
	var now := player.current_animation_position
	if not _swing_heard and now >= strike["impact_seconds"] - SOUND_CONTACT[creature]:
		_swing_heard = true
		_sound(_voice, "%s/%s_attack" % [creature, creature])
	# On from the impact frame to the end of the last active frame.
	_switch_hitbox(now * FPS >= strike["impact_frame"] - 0.01 and now * FPS < strike["active_frames"][1] + 1)
	if _hitbox_on:
		for hitbox in _hitboxes:
			for area in hitbox.get_overlapping_areas():
				_strike(area)


func _strike(area: Area3D) -> void:
	var target := area.get_parent()
	if area == _hurtbox or target in _already_hit or not target.has_method("take_hit"):
		return
	_already_hit.append(target)
	var p: Array = data["attack"]["strike_point_m"]
	target.call("take_hit", damage, model.to_global(Vector3(p[0], p[1], p[2])), creature in HEAVY)
	struck.emit(target)


func _switch_hitbox(on: bool) -> void:
	if on == _hitbox_on:
		return
	_hitbox_on = on
	for ball in _balls:
		(ball.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.2, 0.1, 0.5) if on else Color(1, 1, 1, 0.16)
	hitbox_changed.emit(on)


func _play(next: String, blend := 0.1) -> void:
	clip = next
	player.play(next, blend)
	player.seek(0.0)
	clip_started.emit(next)


func _rest() -> void:
	_play("move" if moving else "idle", 0.12)


func _on_clip_finished(_name: StringName) -> void:
	if clip != "death":
		_rest()
		return
	# The body lies still by now. Take it away in a puff.
	var puff: Node3D = POOF.instantiate()
	add_child(puff)
	_sound(_impact, "vfx/vfx_poof_death")
	await get_tree().create_timer(0.12).timeout
	if dead:
		model.hide()
		removed.emit()


func _spark(point: Vector3, heavy: bool) -> void:
	var sparks: Node3D = SPARKS.instantiate()
	add_child(sparks)
	sparks.global_position = point
	sparks.scale = Vector3.ONE * (1.35 if heavy else 1.0)


func _pulse() -> void:
	if _flash_tween:
		_flash_tween.kill()
	for part: MeshInstance3D in _parts():
		part.material_overlay = _flash
	_flash.set_shader_parameter("strength", 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_interval(0.05)
	_flash_tween.tween_property(_flash, "shader_parameter/strength", 0.0, 0.18)
	_flash_tween.tween_callback(func() -> void:
		for part: MeshInstance3D in _parts():
			part.material_overlay = null)


func _sound(from: AudioStreamPlayer3D, cue: String) -> void:
	var path := SOUND % cue
	if ResourceLoader.exists(path):
		from.stream = load(path)
		from.play()


func _make_hurtbox() -> void:
	var box := _box()
	var shape := BoxShape3D.new()
	shape.size = box.size * Vector3(0.8, 1.0, 1.0)
	var holder := CollisionShape3D.new()
	holder.shape = shape
	holder.position = box.get_center()
	_hurtbox.collision_layer = HURT_LAYER
	_hurtbox.collision_mask = 0
	_hurtbox.add_child(holder)


# One ball on every strike bone, large enough to reach the foremost point of the blow.
func _make_hitboxes() -> void:
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	var strike: Dictionary = data["attack"]
	var tip := Vector3(strike["strike_point_m"][0], strike["strike_point_m"][1], strike["strike_point_m"][2])
	var radius := INF
	for bone: String in strike["strike_bones"]:
		var at: Array = strike["strike_bones"][bone]
		radius = minf(radius, tip.distance_to(Vector3(at[0], at[1], at[2])))
	for bone: String in strike["strike_bones"]:
		var holder := BoneAttachment3D.new()
		skeleton.add_child(holder)
		holder.bone_name = bone
		var hitbox := Area3D.new()
		hitbox.collision_layer = 0
		hitbox.collision_mask = HURT_LAYER
		hitbox.monitorable = false
		var shape := CollisionShape3D.new()
		shape.shape = SphereShape3D.new()
		(shape.shape as SphereShape3D).radius = radius
		hitbox.add_child(shape)
		holder.add_child(hitbox)
		_hitboxes.append(hitbox)
		var ball := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		ball.mesh = mesh
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.albedo_color = Color(1, 1, 1, 0.16)
		ball.material_override = paint
		ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ball.visible = show_hitbox
		hitbox.add_child(ball)
		_balls.append(ball)


func _box() -> AABB:
	var box := AABB()
	for part: MeshInstance3D in _parts():
		if part.name != "NutPropMesh":
			box = part.mesh.get_aabb()
	return box


# The meshes that came with the file: owned = true leaves out what this script adds.
func _parts() -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	out.assign(model.find_children("*", "MeshInstance3D", true, true))
	return out
