shader_type canvas_item;
render_mode unshaded;

// color config
group_uniforms colors;

uniform vec4 text_color : source_color = vec4(1.0, 0.42, 0.65, 1.0);
uniform vec4 overlay_color : source_color = vec4(0.35, 0.85, 0.75, 1.0);
uniform float overlay_strength : hint_range(0.0, 1.0) = 0.35;

// shadow config
group_uniforms shadow;

uniform bool shadow_enabled = true;
uniform float shadow_opacity : hint_range(0.0, 1.0) = 0.65;
uniform vec2 shadow_offset = vec2(2.0, 1.0);
uniform float shadow_movement = 1.0;

// movement config
group_uniforms movement;

uniform float movement_strength = 1.0;
uniform float movement_speed = 6.0;
uniform float animation_fps = 12.0;

// scanline config
group_uniforms scanlines;

uniform float scanline_strength : hint_range(0.0, 1.0) = 0.25;
uniform float scanline_spacing = 4.0;
uniform float scanline_thickness = 1.0;
uniform float scanline_speed = 5.0;

group_uniforms;

varying float shadow_mask;
varying vec2 local_pos;


void vertex() {
	local_pos = VERTEX;

	// distinguish black shadow from white text
	shadow_mask = 1.0 - step(
		0.5,
		max(COLOR.r, max(COLOR.g, COLOR.b))
	);

	float fps = max(animation_fps, 1.0);
	float t = floor(TIME * fps) / fps;

	// subtle text jitter
	VERTEX.x += round(sin(t * movement_speed) * movement_strength);
	VERTEX.y += round(cos(t * movement_speed * 0.7) * movement_strength);

	// independently offset and animate shadow
	VERTEX += shadow_offset * shadow_mask;

	VERTEX.x += shadow_mask * round(
		sin(t * movement_speed * 1.5) * shadow_movement
	);
}


void fragment() {
	float texture_alpha = COLOR.a;

	float fps = max(animation_fps, 1.0);
	float t = floor(TIME * fps) / fps;

	// moving scanlines
	float y = local_pos.y + floor(t * scanline_speed);

	float line = 1.0 - step(
		scanline_thickness,
		mod(y, scanline_spacing)
	);

	// colored scanlines inside text
	vec3 final_color = mix(
		text_color.rgb,
		overlay_color.rgb,
		line * overlay_strength
	);

	final_color *= 1.0 - line * scanline_strength;

	// separate blue shadow
	if (shadow_mask > 0.5) {
		final_color = overlay_color.rgb;
		texture_alpha *= shadow_opacity;

		if (!shadow_enabled) {
			texture_alpha = 0.0;
		}
	}

	COLOR = vec4(final_color, texture_alpha);
}
