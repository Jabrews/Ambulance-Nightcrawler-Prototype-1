shader_type canvas_item;

uniform vec4 line_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float line_opacity : hint_range(0.0, 1.0) = 0.25;
uniform float line_thickness : hint_range(0.1, 4.0) = 2.0;
uniform float line_spacing : hint_range(2.0, 20.0) = 6.0;
uniform float scroll_speed : hint_range(0.0, 5.0) = 0.2;

void fragment() {
	float texture_alpha = COLOR.a;

	// actual screen pixel coordinates
	float y = FRAGCOORD.y + TIME * scroll_speed * 60.0;

	// repeating horizontal scanlines
	float line = 1.0 - step(
		line_thickness,
		mod(y, line_spacing)
	);

	// only render scanlines within texture shape
	COLOR = vec4(
		line_color.rgb,
		line * line_opacity * line_color.a * texture_alpha
	);
}
