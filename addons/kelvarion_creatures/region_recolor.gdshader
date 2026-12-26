// Recolours a creature by its region mask. Set by region_recolor.gd, or by hand.
// Mask colours: red = body, green = belly and muzzle, blue = accents,
// yellow = eyes, magenta = nose and mouth.
shader_type spatial;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D emission_tex : source_color, hint_default_black, filter_linear_mipmap_anisotropic;
uniform sampler2D mask_tex : filter_nearest;
uniform float glow = 1.0;
// rgb = the new colour, a = how much of it (0 keeps the painted colour)
uniform vec4 body_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 belly_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 accent_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 eye_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 mouth_tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
// how bright the painted regions are on average, so light and dark paint keep their shading
uniform float body_level = 0.3;
uniform float belly_level = 0.5;
uniform float accent_level = 0.2;
uniform float eye_level = 0.2;
uniform float mouth_level = 0.2;

void fragment() {
	vec3 paint = texture(albedo_tex, UV).rgb;
	vec3 m = step(0.5, texture(mask_tex, UV).rgb);
	vec4 tint = body_tint;
	float level = body_level;
	if (m.r > 0.5 && m.g > 0.5) {
		tint = eye_tint;
		level = eye_level;
	} else if (m.r > 0.5 && m.b > 0.5) {
		tint = mouth_tint;
		level = mouth_level;
	} else if (m.g > 0.5) {
		tint = belly_tint;
		level = belly_level;
	} else if (m.b > 0.5) {
		tint = accent_tint;
		level = accent_level;
	}
	float light = dot(paint, vec3(0.2126, 0.7152, 0.0722)) / max(level, 0.01);
	ALBEDO = mix(paint, clamp(tint.rgb * light, 0.0, 1.0), tint.a);
	vec3 orm = texture(orm_tex, UV).rgb;
	AO = orm.r;
	ROUGHNESS = orm.g;
	METALLIC = 0.0;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	EMISSION = texture(emission_tex, UV).rgb * glow;
}
