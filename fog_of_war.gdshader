shader_type canvas_item;

uniform float radius : hint_range(0.0, 1.0) = 0.35;
// Vertical semi-axis multiplier (1.2 = 20% taller clear oval than horizontal).
uniform float height_scale : hint_range(0.5, 2.0) = 1.2;

void fragment() {
	vec2 center = vec2(0.5, 0.5);
	vec2 delta = UV - center;
	float d = length(vec2(delta.x, delta.y / height_scale));
	if (d < radius) {
		COLOR.a = 0.0;
	} else {
		COLOR = vec4(0.0, 0.0, 0.0, 0.92);
	}
}
