shader_type canvas_item;

// Dark fantasy gradient sky with twinkling stars

uniform vec4 sky_top : source_color = vec4(0.03, 0.02, 0.08, 1.0);
uniform vec4 sky_mid : source_color = vec4(0.06, 0.04, 0.14, 1.0);
uniform vec4 sky_bottom : source_color = vec4(0.12, 0.08, 0.22, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	// Two-stop gradient
	vec4 sky;
	if (UV.y < 0.5) {
		sky = mix(sky_top, sky_mid, UV.y * 2.0);
	} else {
		sky = mix(sky_mid, sky_bottom, (UV.y - 0.5) * 2.0);
	}

	// Stars (upper 70% of sky)
	float star = 0.0;
	if (UV.y < 0.7) {
		vec2 grid = floor(UV * vec2(160.0, 80.0));
		float r = hash(grid);
		if (r > 0.97) {
			float brightness = hash(grid + vec2(42.0, 13.0));
			float twinkle = sin(TIME * (0.5 + brightness * 1.5) + r * 6.28) * 0.3 + 0.7;
			float fade = smoothstep(0.7, 0.0, UV.y);
			star = twinkle * fade * (0.4 + brightness * 0.6);
		}
	}

	COLOR = sky + vec4(star, star, star * 0.85, 0.0);
}
