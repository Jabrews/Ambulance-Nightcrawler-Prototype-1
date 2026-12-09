shader_type sky;
render_mode use_debanding;

// original sky config
uniform vec4 sky_top_color : source_color = vec4(0.385, 0.454, 0.55, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.646, 0.656, 0.67, 1.0);
uniform float inv_sky_curve : hint_range(1, 100) = 4.0;

uniform vec4 ground_bottom_color : source_color = vec4(0.2, 0.169, 0.133, 1.0);
uniform vec4 ground_horizon_color : source_color = vec4(0.646, 0.656, 0.67, 1.0);
uniform float inv_ground_curve : hint_range(1, 100) = 30.0;

uniform float sun_angle_max = 0.877;
uniform float inv_sun_curve : hint_range(1, 100) = 22.78;
uniform float exposure : hint_range(0, 128) = 1.0;

uniform sampler2D sky_cover : filter_linear, source_color, hint_default_black;
uniform vec4 sky_cover_modulate : source_color = vec4(1.0);

// background config
group_uniforms background;

uniform vec4 background_color : source_color = vec4(0.12, 0.11, 0.15, 1.0);
uniform vec4 pattern_color : source_color = vec4(0.17, 0.16, 0.21, 1.0);

uniform float pattern_scale : hint_range(1.0, 500.0) = 80.0;
uniform float pattern_width : hint_range(0.01, 1.0) = 0.15;
uniform float pattern_strength : hint_range(0.0, 1.0) = 1.0;

uniform bool crosshatch = false;
uniform bool use_original_colors = false;

group_uniforms;


void sky() {
	float v_angle = clamp(EYEDIR.y, -1.0, 1.0);

	vec3 sky = mix(
		sky_top_color.rgb,
		sky_horizon_color.rgb,
		clamp(pow(1.0 - v_angle, inv_sky_curve), 0.0, 1.0)
	);

	if (LIGHT0_ENABLED) {
		float sun_angle = dot(LIGHT0_DIRECTION, EYEDIR);
		float sun_size = cos(LIGHT0_SIZE);

		if (sun_angle > sun_size) {
			sky = LIGHT0_COLOR * LIGHT0_ENERGY;
		} else if (sun_angle > sun_angle_max) {
			float c2 = (sun_size - sun_angle) / (sun_size - sun_angle_max);
			sky = mix(sky, LIGHT0_COLOR * LIGHT0_ENERGY, clamp(pow(1.0 - c2, inv_sun_curve), 0.0, 1.0));
		}
	}

	if (LIGHT1_ENABLED) {
		float sun_angle = dot(LIGHT1_DIRECTION, EYEDIR);
		float sun_size = cos(LIGHT1_SIZE);

		if (sun_angle > sun_size) {
			sky = LIGHT1_COLOR * LIGHT1_ENERGY;
		} else if (sun_angle > sun_angle_max) {
			float c2 = (sun_size - sun_angle) / (sun_size - sun_angle_max);
			sky = mix(sky, LIGHT1_COLOR * LIGHT1_ENERGY, clamp(pow(1.0 - c2, inv_sun_curve), 0.0, 1.0));
		}
	}

	if (LIGHT2_ENABLED) {
		float sun_angle = dot(LIGHT2_DIRECTION, EYEDIR);
		float sun_size = cos(LIGHT2_SIZE);

		if (sun_angle > sun_size) {
			sky = LIGHT2_COLOR * LIGHT2_ENERGY;
		} else if (sun_angle > sun_angle_max) {
			float c2 = (sun_size - sun_angle) / (sun_size - sun_angle_max);
			sky = mix(sky, LIGHT2_COLOR * LIGHT2_ENERGY, clamp(pow(1.0 - c2, inv_sun_curve), 0.0, 1.0));
		}
	}

	if (LIGHT3_ENABLED) {
		float sun_angle = dot(LIGHT3_DIRECTION, EYEDIR);
		float sun_size = cos(LIGHT3_SIZE);

		if (sun_angle > sun_size) {
			sky = LIGHT3_COLOR * LIGHT3_ENERGY;
		} else if (sun_angle > sun_angle_max) {
			float c2 = (sun_size - sun_angle) / (sun_size - sun_angle_max);
			sky = mix(sky, LIGHT3_COLOR * LIGHT3_ENERGY, clamp(pow(1.0 - c2, inv_sun_curve), 0.0, 1.0));
		}
	}

	vec3 ground = mix(
		ground_bottom_color.rgb,
		ground_horizon_color.rgb,
		clamp(pow(1.0 + v_angle, inv_ground_curve), 0.0, 1.0)
	);

	// original environmental lighting
	vec3 original_color = mix(
		ground,
		sky,
		step(0.0, EYEDIR.y)
	) * exposure;

	COLOR = original_color;

	// only modify the visible skybox
	if (!AT_CUBEMAP_PASS) {

		vec2 p = EYEDIR.xz * pattern_scale;

		float diag1 = fract(p.x + p.y);
		float diag2 = fract(p.x - p.y);

		float pattern = 1.0 - step(pattern_width, diag1);

		if (crosshatch) {
			pattern = max(
				pattern,
				1.0 - step(pattern_width, diag2)
			);
		}

		vec3 base_color = background_color.rgb;

		if (use_original_colors) {
			base_color = original_color;
		}

		COLOR = mix(
			base_color,
			pattern_color.rgb,
			pattern * pattern_strength
		);
	}
}