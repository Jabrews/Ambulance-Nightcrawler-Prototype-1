shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec2 pixel_resolution = vec2(24.0, 32.0);
uniform float animation_speed = 3.0;
uniform float emission_strength = 0.5;

uniform vec4 outer_color : source_color = vec4(0.85, 0.12, 0.02, 1.0);
uniform vec4 middle_color : source_color = vec4(1.0, 0.45, 0.03, 1.0);
uniform vec4 inner_color : source_color = vec4(1.0, 0.9, 0.35, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);

	f = f * f * (3.0 - 2.0 * f);

	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void vertex() {
	// Billboard while preserving mesh scale
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz),
		INV_VIEW_MATRIX[2] * length(MODEL_MATRIX[2].xyz),
		MODEL_MATRIX[3]
	);
}

void fragment() {
	// Pixelate UV coordinates
	vec2 uv = (floor(UV * pixel_resolution) + 0.5)
		/ pixel_resolution;

	float time = TIME * animation_speed;
	float height = 1.0 - uv.y;
	float x = uv.x - 0.5;

	// Flame movement
	float swaying = sin(height * 6.0 + time) * height * 0.1;

	float turbulence = noise(
		vec2(uv.x * 8.0, height * 5.0 - time)
	);

	// Taper flame towards the top
	float width = 0.42 * pow(1.0 - height, 0.75) + 0.01;

	float heat = 1.0 - abs(x + swaying) / width;
	heat += (turbulence - 0.5) * 0.85;
	heat -= height * 0.3;

	// Transparent background
	if (heat < 0.0) {
		discard;
	}

	// Discrete pixel-art colors
	vec3 fire_color = outer_color.rgb;

	if (heat > 0.3) {
		fire_color = middle_color.rgb;
	}

	if (heat > 0.65) {
		fire_color = inner_color.rgb;
	}

	ALBEDO = fire_color;
	EMISSION = fire_color * emission_strength;
}
