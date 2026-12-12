shader_type canvas_item;

// fill config
uniform float fill_amount : hint_range(0.0, 1.0) = 1.0;
uniform vec4 fill_color : source_color = vec4(1.0, 0.0, 0.0, 1.0);

// black exclusion config
uniform float black_threshold : hint_range(0.0, 1.0) = 0.05;

// flash config
uniform bool flash = false;
uniform float flash_speed = 3.0;
uniform float flash_strength : hint_range(0.0, 1.0) = 1.0;


void fragment() {
	vec4 tex = COLOR;

	// exclude black pixels
	float brightness = max(tex.r, max(tex.g, tex.b));
	float color_mask = step(black_threshold, brightness);

	// red fill recedes from top to bottom
	float fill_mask = step(1.0 - fill_amount, UV.y);

	if (fill_amount <= 0.0) {
		fill_mask = 0.0;
	}

	// flash red opacity
	float opacity = 1.0;

	if (flash) {
		float pulse = sin(TIME * flash_speed * TAU) * 0.5 + 0.5;
		opacity = 1.0 - pulse * flash_strength;
	}

	// apply red while preserving black pixels
	vec3 final_color = mix(
		tex.rgb,
		fill_color.rgb,
		fill_mask * color_mask * opacity * fill_color.a
	);

	COLOR = vec4(final_color, tex.a);
}
