shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;

uniform float pixel_size : hint_range(1.0, 32.0, 0.1) = 1.5;
uniform bool enabled = true;

void fragment() {
	vec2 uv = SCREEN_UV;

	if (enabled) {
		vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;

		vec2 pixel = floor(uv * resolution / pixel_size);

		uv = (pixel + 0.5) * pixel_size / resolution;
	}

	COLOR = texture(screen_tex, uv);
}
