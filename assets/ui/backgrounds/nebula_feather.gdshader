shader_type canvas_item;

uniform vec2 draw_size;
uniform vec2 feather;
varying vec2 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec2 distance_to_edge = min(local_position, draw_size - local_position);
	vec2 blend = smoothstep(vec2(0.0), feather, distance_to_edge);
	COLOR.a *= blend.x * blend.y;
}
