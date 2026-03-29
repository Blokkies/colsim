shader_type canvas_item;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.1) {
		discard;
	}

	// Darken edges of each tile for depth/definition
	// UV goes 0-1 within each tile
	float edge_x = min(UV.x, 1.0 - UV.x) * 2.0;
	float edge_y = min(UV.y, 1.0 - UV.y) * 2.0;
	float edge = min(edge_x, edge_y);
	edge = smoothstep(0.0, 0.15, edge);

	// Apply subtle edge darkening
	tex.rgb *= mix(0.75, 1.0, edge);

	COLOR = tex;
}
