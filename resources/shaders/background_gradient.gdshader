shader_type canvas_item;

uniform vec4 sky_top_color : source_color = vec4(0.15, 0.12, 0.18, 1.0);
uniform vec4 sky_bottom_color : source_color = vec4(0.35, 0.25, 0.2, 1.0);
uniform float horizon_y : hint_range(0.0, 1.0) = 0.8;
uniform float time_blend : hint_range(0.0, 1.0) = 0.5;

// Night colors
const vec4 NIGHT_TOP = vec4(0.05, 0.04, 0.08, 1.0);
const vec4 NIGHT_BOTTOM = vec4(0.12, 0.08, 0.15, 1.0);

// Dawn/dusk colors
const vec4 DAWN_TOP = vec4(0.2, 0.12, 0.15, 1.0);
const vec4 DAWN_BOTTOM = vec4(0.5, 0.3, 0.15, 1.0);

void fragment() {
	float t = smoothstep(0.0, horizon_y, UV.y);

	// Blend between day/night based on time_blend (0=midnight, 0.5=noon, 1.0=midnight)
	float day_factor = sin(time_blend * PI);
	float dawn_factor = sin(time_blend * PI * 2.0) * 0.5 + 0.5;
	dawn_factor = smoothstep(0.3, 0.5, dawn_factor) * (1.0 - smoothstep(0.5, 0.7, dawn_factor));

	vec4 top = mix(NIGHT_TOP, sky_top_color, day_factor);
	vec4 bottom = mix(NIGHT_BOTTOM, sky_bottom_color, day_factor);

	// Add dawn/dusk warmth
	top = mix(top, DAWN_TOP, dawn_factor * 0.5);
	bottom = mix(bottom, DAWN_BOTTOM, dawn_factor * 0.7);

	COLOR = mix(top, bottom, t);
}
