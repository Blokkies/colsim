shader_type canvas_item;

uniform float mood : hint_range(0.0, 100.0) = 50.0;
uniform float time_val : hint_range(0.0, 1000.0) = 0.0;
uniform float night_factor : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;

	// Mood ranges
	float despair = smoothstep(30.0, 0.0, mood);
	float euphoria = smoothstep(70.0, 100.0, mood);

	// Night amplifies dream effects
	float night_amp = 1.0 + night_factor * 0.8;

	// UV distortion in despair (dream waviness) - amplified at night
	float wave = sin(uv.y * 15.0 + time_val * 2.0) * despair * 0.005 * night_amp;
	float wave2 = cos(uv.x * 10.0 + time_val * 1.5) * despair * 0.003 * night_amp;
	uv += vec2(wave, wave2);

	// Base color overlay
	vec4 color = vec4(0.0, 0.0, 0.0, 0.0);

	// Despair: dark red/desaturated overlay
	color.r += despair * 0.14 * night_amp;
	color.g -= despair * 0.04;
	color.b -= despair * 0.06;
	color.a += despair * 0.18;

	// Euphoria: warm golden glow
	color.r += euphoria * 0.10;
	color.g += euphoria * 0.08;
	color.b -= euphoria * 0.02;
	color.a += euphoria * 0.10;

	// Night overlay: subtle blue-purple tint
	color.r -= night_factor * 0.03;
	color.g -= night_factor * 0.02;
	color.b += night_factor * 0.05;
	color.a += night_factor * 0.08;

	// Vignette - intensifies with despair and night
	float vignette_strength = (despair * 0.4 + night_factor * 0.2);
	vec2 center = uv - vec2(0.5);
	float vignette = 1.0 - dot(center, center) * vignette_strength * 4.0;
	vignette = clamp(vignette, 0.3, 1.0);
	color.a += (1.0 - vignette) * 0.3;

	// Chromatic aberration at very low mood
	float aberration = smoothstep(15.0, 0.0, mood) * 0.004 * night_amp;
	if (aberration > 0.001) {
		// This overlay is a ColorRect so we can't sample the scene texture
		// Instead, create RGB offset on the overlay color
		color.r += sin(uv.y * 30.0 + time_val * 4.0) * aberration * 10.0;
		color.b -= sin(uv.y * 30.0 + time_val * 4.0) * aberration * 10.0;
	}

	// Scanlines at very low mood + night
	float scanline_intensity = despair * night_factor * 0.08;
	float scanline = sin(uv.y * 400.0) * 0.5 + 0.5;
	color.a += scanline * scanline_intensity;

	// Pulsing effect scales with mood extremity
	float pulse = sin(time_val * 3.0) * 0.02;
	color.a += pulse * (despair + euphoria);

	COLOR = color;
}
