shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heart.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.01, 0.80);
const float FALLOFF = 0.0;
const float BLOOD = 1.0;
const float IRON = 2.0;
const float BRASS = 3.0;

vec3 to_heart(vec3 p) {
	return turn_y(p, 0.28);
}

float get_strap(vec3 h, float across, float half_width) {
	return max(abs(get_heart(h) - 0.004) - 0.030, abs(across) - half_width);
}

vec2 map(vec3 p) {
	vec3 h = to_heart(p);
	float shell = get_heart(h);
	vec2 found = vec2(shell, BLOOD);
	float straps = get_strap(h, h.y - 0.06 + abs(h.x) * 0.10, 0.075);
	straps = min(straps, get_strap(h, h.x, 0.075));
	straps = max(straps, -h.z - 0.12);
	found = nearer(found, vec2(straps * 0.8, IRON));
	float rim = max(abs(shell - 0.016) - 0.044, abs(h.z + 0.02) - 0.052);
	found = nearer(found, vec2(rim * 0.8, IRON));
	vec3 q = mirror(h);
	float studs = ball(q - vec3(0.27, 0.030, 0.325), 0.042);
	studs = min(studs, ball(q - vec3(0.49, 0.005, 0.215), 0.038));
	studs = min(studs, ball(h - vec3(0.0, -0.25, 0.225), 0.040));
	found = nearer(found, vec2(studs, BRASS));
	float boss = max(length(h.xy - vec2(0.0, 0.06)) - 0.145, abs(h.z - 0.27) - 0.075);
	found = nearer(found, vec2(boss, BRASS));
	vec3 c = h - vec3(0.0, 0.06, 0.352);
	float cross = min(block(c, vec3(0.085, 0.028, 0.030), 0.010), block(c, vec3(0.028, 0.085, 0.030), 0.010));
	return nearer(found, vec2(cross, IRON));
}

float relief(vec3 p, float part) {
	return part == BLOOD ? cloud(p * 3.5) * 0.030 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BLOOD) {
		return get_flesh(p, n);
	}
	return aged_metal(part == BRASS ? vec3(0.72, 0.47, 0.18) : vec3(0.42, 0.42, 0.45), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
