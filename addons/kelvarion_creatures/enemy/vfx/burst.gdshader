// A flat comic star that faces the camera, opens fast and is eaten away from the middle. Hard edges, no texture.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;

uniform vec3 inner : source_color = vec3(1.0, 1.0, 0.94);
uniform vec3 outer : source_color = vec3(1.0, 0.72, 0.16);
varying flat float age;

void vertex() {
	age = INSTANCE_CUSTOM.y;
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
	MODELVIEW_MATRIX[3].z += 1.3; // in front of the body it hits
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) + 0.2;
	float rays = abs(fract(a / TAU * 9.0) * 2.0 - 1.0);
	float uneven = 0.82 + 0.18 * sin(a * 3.0 + 1.0);
	float grown = 1.0 - pow(1.0 - clamp(age * 2.5, 0.0, 1.0), 3.0);
	float rim = mix(0.40, 1.0, rays * rays) * uneven * grown;
	float hole = smoothstep(0.25, 1.0, age) * 1.05;
	if (r > rim || r < hole) {
		discard;
	}
	ALBEDO = mix(inner * 2.5, outer * 1.4, step(rim * 0.66, r)); // brighter than white, so tone mapping leaves it clean
}
