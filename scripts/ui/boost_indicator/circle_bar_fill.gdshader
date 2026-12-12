shader_type canvas_item;

// fill config
group_uniforms fill;

uniform float fill_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec2 fill_center = vec2(0.5, 0.5);

uniform float start_angle = 105.0;
uniform float sweep_angle = 330.0;

// pixelation config
uniform float pixel_size : hint_range(1.0, 8.0, 1.0) = 1.0;

// color masking
group_uniforms color_mask;

uniform vec4 mask_color_1 : source_color = vec4(0.37, 0.37, 0.42, 1.0);
uniform vec4 mask_color_2 : source_color = vec4(0.41, 0.41, 0.46, 1.0);

uniform float mask_tolerance : hint_range(0.001, 0.5) = 0.08;

// stripe config
group_uniforms stripes;

uniform vec4 fill_color : source_color = vec4(0.05, 0.35, 0.85, 1.0);
uniform vec4 stripe_color : source_color = vec4(0.2, 0.75, 1.0, 1.0);

uniform float stripe_spacing : hint_range(1.0, 32.0) = 8.0;
uniform float stripe_width : hint_range(0.0, 1.0) = 0.4;
uniform float stripe_speed = 8.0;
uniform float stripe_angle = 45.0;

// flash config
group_uniforms flashing;

uniform bool flash = false;
uniform float flash_speed : hint_range(0.1, 3.0) = 2.0;
uniform float flash_strength : hint_range(0.0, 1.0) = 1.0;

group_uniforms;


void fragment() {
	vec4 tex = COLOR;
	vec4 source_tex = texture(TEXTURE, UV);

	// match the two target colors
	float mask_1 = 1.0 - step(
		mask_tolerance,
		distance(source_tex.rgb, mask_color_1.rgb)
	);

	float mask_2 = 1.0 - step(
		mask_tolerance,
		distance(source_tex.rgb, mask_color_2.rgb)
	);

	float color_mask = max(mask_1, mask_2);

	// pixelated texture coordinates
	vec2 pixel_pos = UV / TEXTURE_PIXEL_SIZE;

	pixel_pos = (
		floor(pixel_pos / pixel_size) + 0.5
	) * pixel_size;

	vec2 pixel_uv = pixel_pos * TEXTURE_PIXEL_SIZE;

	// pixelated radial fill
	vec2 p = pixel_uv - fill_center;

	float angle = degrees(atan(p.y, p.x));

	float radial_angle = mod(
		angle - start_angle + 360.0,
		360.0
	);

	float radial_progress = radial_angle / sweep_angle;
	float fill_mask = step(radial_progress, fill_amount);

	if (fill_amount <= 0.0) {
		fill_mask = 0.0;
	}

	if (fill_amount >= 1.0) {
		fill_mask = 1.0;
	}

	// pixelated diagonal stripes
	float rotation = radians(stripe_angle);

	vec2 stripe_direction = vec2(
		cos(rotation),
		sin(rotation)
	);

	float stripe_position = dot(
		pixel_pos,
		stripe_direction
	);

	// stepped animation
	float movement = floor(TIME * stripe_speed);

	stripe_position -= movement;

	float stripe = 1.0 - step(
		stripe_width,
		fract(stripe_position / stripe_spacing)
	);

	// flash stripe opacity
	float stripe_opacity = 1.0;

	if (flash) {
		float pulse = sin(TIME * flash_speed * TAU) * 0.5 + 0.5;
		stripe_opacity = 1.0 - pulse * flash_strength;
	}

	// combine fill and flashing stripes
	vec3 striped_color = mix(
		fill_color.rgb,
		stripe_color.rgb,
		stripe * stripe_opacity
	);

	// preserve original outlines and transparency
	vec3 final_color = mix(
		tex.rgb,
		striped_color,
		fill_mask * color_mask
	);

	COLOR = vec4(final_color, tex.a);
}
