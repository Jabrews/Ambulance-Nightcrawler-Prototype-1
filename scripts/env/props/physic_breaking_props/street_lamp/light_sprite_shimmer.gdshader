shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform vec4 light_color : source_color = vec4(1.0, 0.9, 0.6, 1.0);

uniform float brightness : hint_range(0.0, 20.0) = 4.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.8;

uniform float core_size : hint_range(0.01, 0.5) = 0.08;
uniform float halo_falloff : hint_range(1.0, 10.0) = 3.5;

uniform float flicker_speed = 8.0;
uniform float flicker_strength : hint_range(0.0, 1.0) = 0.05;


void vertex() {
	// Preserve global scale, including inherited parent scale
	vec3 object_scale = vec3(
		length(MODEL_MATRIX[0].xyz),
		length(MODEL_MATRIX[1].xyz),
		length(MODEL_MATRIX[2].xyz)
	);

	// Billboard towards camera while preserving scale
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * object_scale.x,
		INV_VIEW_MATRIX[1] * object_scale.y,
		INV_VIEW_MATRIX[2] * object_scale.z,
		MODEL_MATRIX[3]
	);
}


void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float dist = length(uv);

	// Irregular flickering
	float t = TIME * flicker_speed;

	float flicker = 1.0 + flicker_strength * (
		sin(t) * 0.5 +
		sin(t * 2.37) * 0.3 +
		sin(t * 4.13) * 0.2
	);

	// Central light core
	float core = exp(-pow(dist / core_size, 2.0));

	// Surrounding light halo
	float halo = pow(
		max(1.0 - dist, 0.0),
		halo_falloff
	);

	float glare = core + halo * 0.65;

	vec3 color = mix(light_color.rgb, vec3(1.0), core);

	ALBEDO = color * brightness * flicker;
	ALPHA = clamp(glare * opacity, 0.0, 1.0);
}
