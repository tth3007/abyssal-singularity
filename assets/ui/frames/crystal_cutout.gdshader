shader_type canvas_item;
uniform bool use_chroma = true;

// Cut the neutral dark surroundings out of a cropped crystal portrait.
void fragment() {
	vec4 art = COLOR;
	float light = max(max(art.r, art.g), art.b);
	float dark = min(min(art.r, art.g), art.b);
	float crystal = smoothstep(0.16, 0.34, light) * smoothstep(0.10, 0.23, light - dark);
	float highlight = smoothstep(0.57, 0.86, dark);
	COLOR.a = art.a * (use_chroma ? max(crystal, highlight) : smoothstep(0.08, 0.24, light));
}
