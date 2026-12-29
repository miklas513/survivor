shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heart.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.72);
const float FALLOFF = 0.0;
const float ENAMEL = 1.0;
const float IRON = 2.0;
const float BRASS = 3.0;

vec3 to_heart(vec3 p) {
	return turn_y(p, 0.28);
}

float get_strap(vec3 h, float across, float half_width) {
	return max(abs(get_heart(h) - 0.004) - 0.030, abs(across) - half_width);
}

float get_stud(vec3 h, vec2 at) {
	return max(length(vec3(h.xy - at, (get_heart(h) - 0.026) * 1.3)) - 0.040, -h.z);
}

vec2 map(vec3 p) {
	vec3 h = to_heart(p);
	vec2 found = vec2(get_heart(h), ENAMEL);
	float straps = get_strap(h, h.y - 0.06 + abs(h.x) * 0.10, 0.075);
	straps = min(straps, get_strap(h, h.x, 0.075));
	straps = max(straps, -h.z - 0.12);
	found = nearer(found, vec2(straps * 0.8, IRON));
	found = nearer(found, vec2(get_heart_rim(h), IRON));
	vec3 q = mirror(h);
	float studs = min(get_stud(q, vec2(0.27, 0.030)), get_stud(q, vec2(0.47, 0.010)));
	studs = min(studs, get_stud(h, vec2(0.0, -0.26)));
	found = nearer(found, vec2(studs * 0.8, BRASS));
	float boss = max(length(h.xy - vec2(0.0, 0.06)) - 0.150, abs(h.z - 0.21) - 0.070);
	found = nearer(found, vec2(boss, BRASS));
	vec3 c = h - vec3(0.0, 0.06, 0.285);
	float cross = min(block(c, vec3(0.090, 0.030, 0.030), 0.010), block(c, vec3(0.030, 0.090, 0.030), 0.010));
	return nearer(found, vec2(cross, IRON));
}

float relief(vec3 p, float part) {
	return part == ENAMEL ? cloud(p * 3.0) * 0.045 - get_crazing(p) * 0.004 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == ENAMEL) {
		return get_enamel(vec3(0.31, 0.005, 0.010), p, edge);
	}
	return aged_metal(part == BRASS ? vec3(0.72, 0.47, 0.18) : vec3(0.42, 0.42, 0.45), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
