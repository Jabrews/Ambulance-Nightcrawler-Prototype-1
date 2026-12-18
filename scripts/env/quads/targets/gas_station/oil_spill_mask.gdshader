shader_type spatial;
render_mode cull_disabled;

uniform sampler2D mask_texture : filter_nearest, repeat_disable;
uniform sampler2D moving_texture : source_color, filter_nearest, repeat_disable;

// movement config
uniform vec2 texture_scale = vec2(0.25);
uniform float movement_speed = 1.0;
uniform float random_seed = 0.0;

// opacity config
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

// emission config
uniform float emission_strength : hint_range(0.0, 5.0) = 0.5;
uniform vec4 emission_color : source_color = vec4(1.0);

// surface config
uniform float metallic : hint_range(0.0, 1.0) = 0.6;
uniform float roughness : hint_range(0.0, 1.0) = 0.2;


vec2 random_position(float value) {
	return fract(sin(vec2(
		value * 127.1 + 311.7,
		value * 269.5 + 183.3
	)) * 43758.5453);
}


void fragment() {
	float time = TIME * movement_speed + random_seed;

	float index = floor(time);
	float progress = smoothstep(0.0, 1.0, fract(time));

	vec2 position = mix(
		random_position(index),
		random_position(index + 1.0),
		progress
	);

	vec2 offset = position * (1.0 - texture_scale);
	vec2 moving_uv = UV * texture_scale + offset;

	vec4 moving_color = texture(moving_texture, moving_uv);
	vec4 mask_color = texture(mask_texture, UV);

	ALBEDO = moving_color.rgb;
	ALPHA = moving_color.a * mask_color.a * opacity;

	EMISSION = moving_color.rgb * emission_color.rgb * emission_strength;

	METALLIC = metallic;
	ROUGHNESS = roughness;
}
