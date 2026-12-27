// Laid over the whole creature for a moment when it is hit (material_overlay): light is added, most of it at the outline.
// strength runs from 1 to 0.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_add;

uniform vec3 colour : source_color = vec3(1.0, 0.82, 0.62);
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = colour * strength * (0.2 + 1.6 * edge);
}
