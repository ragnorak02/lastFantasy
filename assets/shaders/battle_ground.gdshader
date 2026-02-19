shader_type canvas_item;

// Subtle textured ground with gradient

uniform vec4 ground_near : source_color = vec4(0.14, 0.11, 0.2, 1.0);
uniform vec4 ground_far : source_color = vec4(0.1, 0.08, 0.16, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	// Gradient: top = far (horizon), bottom = near (camera)
	vec4 base = mix(ground_far, ground_near, UV.y);

	// Subtle noise texture
	vec2 grid = floor(UV * vec2(100.0, 30.0));
	float noise = hash(grid) * 0.04;
	float noise2 = hash(grid * 0.5 + vec2(99.0, 77.0)) * 0.02;
	float n = noise + noise2;

	COLOR = base + vec4(n, n * 0.7, n * 1.3, 0.0);
}
