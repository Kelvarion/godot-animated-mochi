# Recolours one creature (a Kelvarion creature GLB) in Godot 4.
#
#   RegionRecolor.apply($Mochi, preload("res://addons/kelvarion_creatures/mochi_regions.png"),
#       {"body": Color("4f7fd0"), "accent": Color("1d2440")})
#
# Regions: body, belly, accent, eye, mouth. Leave one out and it keeps its paint.
# The alpha of a colour says how much of it is used: Color(0.3, 0.5, 0.8, 0.6) is 60 %.
class_name RegionRecolor

const SHADER := preload("region_recolor.gdshader")

const REGIONS := {
	"body": Color(1, 0, 0),
	"belly": Color(0, 1, 0),
	"accent": Color(0, 0, 1),
	"eye": Color(1, 1, 0),
	"mouth": Color(1, 0, 1),
}


static func apply(creature: Node, mask: Texture2D, colours: Dictionary, glow := 1.0) -> void:
	for part: MeshInstance3D in creature.find_children("*", "MeshInstance3D", true, false):
		if part.name == "NutPropMesh":
			continue  # the nut of Pip has its own pictures
		for i in part.mesh.get_surface_count():
			var old := part.mesh.surface_get_material(i) as BaseMaterial3D
			if old == null or old.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue  # wings and gills stay as they are
			var mat := ShaderMaterial.new()
			mat.shader = SHADER
			mat.set_shader_parameter("albedo_tex", old.albedo_texture)
			mat.set_shader_parameter("normal_tex", old.normal_texture)
			mat.set_shader_parameter("orm_tex", old.roughness_texture)
			if old.emission_enabled:
				mat.set_shader_parameter("emission_tex", old.emission_texture)
				mat.set_shader_parameter("glow", glow)
			mat.set_shader_parameter("mask_tex", mask)
			var levels := _levels(old.albedo_texture.get_image(), mask.get_image())
			for region: String in REGIONS:
				mat.set_shader_parameter(region + "_level", levels[region])
				if colours.has(region):
					mat.set_shader_parameter(region + "_tint", colours[region])
			part.set_surface_override_material(i, mat)


# The mean brightness of the paint in every region, from a coarse grid of pixels.
static func _levels(paint: Image, mask: Image) -> Dictionary:
	if paint.is_compressed():
		paint.decompress()
	if mask.is_compressed():
		mask.decompress()
	var total := {}
	var count := {}
	for region: String in REGIONS:
		total[region] = 0.0
		count[region] = 0
	for y in range(0, mask.get_height(), 8):
		for x in range(0, mask.get_width(), 8):
			var m := mask.get_pixel(x, y)
			for region: String in REGIONS:
				var r: Color = REGIONS[region]
				if absf(m.r - r.r) + absf(m.g - r.g) + absf(m.b - r.b) < 0.3:
					var u := x * paint.get_width() / mask.get_width()
					var v := y * paint.get_height() / mask.get_height()
					total[region] += paint.get_pixel(u, v).srgb_to_linear().get_luminance()
					count[region] += 1
	var out := {}
	for region: String in REGIONS:
		out[region] = total[region] / count[region] if count[region] > 0 else 0.2
	return out
