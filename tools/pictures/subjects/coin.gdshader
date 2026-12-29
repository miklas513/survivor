shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.76);
const float FALLOFF = 0.0;
const float GOLD = 1.0;

vec3 to_coin(vec3 p) {
	return turn_y(turn_x(p, -0.16), 0.34);
}

float get_crown(vec2 c) {
	vec2 q = vec2(abs(c.x), c.y);
	float band = max(q.x - 0.29, abs(c.y + 0.23) - 0.050);
	float teeth = abs(fract(c.x / 0.29 + 0.5) - 0.5) * 2.0;
	float points = max(-c.y - 0.14, (c.y - 0.20 + teeth * 0.24) * 0.62);
	points = max(points, q.x - 0.29 - max(c.y + 0.1, 0.0) * 0.20);
	float beads = min(length(vec2(q.x - 0.34, c.y - 0.25)), length(vec2(q.x, c.y - 0.27))) - 0.062;
	return min(min(band, points), beads);
}

vec2 map(vec3 p) {
	vec3 c = to_coin(p);
	float radius = 0.70 + 0.012 * (cloud(vec3(normalize(c.xy) * 2.5, 1.0)) - 0.5) * 2.0;
	float disc = max(length(c.xy) - radius, abs(c.z) - 0.085);
	disc = max(disc, -max(length(c.xy) - 0.575, 0.058 - c.z));
	float beading = 0.012 * cos(atan(c.y, c.x) * 34.0) * smoothstep(0.03, 0.0, abs(length(c.xy) - 0.635));
	float crown = max(get_crown(c.xy), abs(c.z) - 0.125);
	return vec2(min(disc - beading, crown) * 0.75, GOLD);
}

float relief(vec3 p, float part) {
	return cloud(p * 5.0) * 0.010;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	float wear = cloud(p * 5.0 + 3.0);
	Look look = metal(vec3(1.25, 0.66, 0.11) * mix(0.42, 1.08, smoothstep(0.32, 0.56, wear)), 0.36);
	look.color = mix(look.color, vec3(1.15, 0.82, 0.36), edge * 0.7);
	look.metal = 0.70;
	look.glow = look.color * vec3(0.09, 0.06, 0.02);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
