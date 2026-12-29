shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heart.gdshaderinc"
#include "../orb.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.05, 0.82);
const float FALLOFF = 0.0;
const float ENAMEL = 1.0;
const float LEAF = 2.0;
const float ROOT = 3.0;
const float BRASS = 4.0;

vec3 to_heart(vec3 p) {
	return turn_y(p + vec3(0.0, 0.12, 0.0), 0.20);
}

float get_vine(vec3 h, vec2 a, vec2 b, vec2 c, float thick) {
	vec2 vine = bow(vec3(h.xy, 0.0), vec3(a, 0.0), vec3(b, 0.0), vec3(c, 0.0));
	return max(length(vec2(vine.x, get_heart(h) - 0.02)) - mix(thick, 0.012, vine.y), -h.z);
}

vec2 map(vec3 p) {
	vec3 h = to_heart(p);
	vec2 found = vec2(get_heart(h), ENAMEL);
	found = nearer(found, vec2(get_heart_rim(h), BRASS));
	float vines = get_vine(h, vec2(0.02, -0.56), vec2(-0.56, -0.10), vec2(0.34, 0.16), 0.052);
	vines = min(vines, get_vine(h, vec2(0.02, -0.56), vec2(0.62, -0.10), vec2(-0.34, 0.28), 0.052));
	vines = min(vines, limb(h, vec3(0.0, 0.26, 0.0), vec3(0.02, 0.62, 0.02), 0.050, 0.030));
	found = nearer(found, vec2(vines * 0.75, ROOT));
	float leaves = get_leaf(h, vec3(0.01, 0.52, 0.02), vec3(0.44, 0.88, 0.06), 0.125);
	leaves = min(leaves, get_leaf(h, vec3(0.01, 0.48, 0.02), vec3(-0.40, 0.80, 0.06), 0.115));
	leaves = min(leaves, get_leaf(h, vec3(0.30, 0.16, 0.24), vec3(0.56, 0.34, 0.24), 0.080));
	leaves = min(leaves, get_leaf(h, vec3(-0.30, 0.26, 0.24), vec3(-0.50, 0.02, 0.26), 0.080));
	return nearer(found, vec2(leaves, LEAF));
}

float relief(vec3 p, float part) {
	if (part == ENAMEL) {
		return cloud(p * 3.0) * 0.045 - get_crazing(p) * 0.004;
	}
	return part == ROOT ? cloud(p * 13.0) * 0.020 : cloud(p * 8.0) * 0.008;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == ENAMEL) {
		return get_enamel(vec3(0.010, 0.20, 0.085), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.62, 0.40, 0.17), p, edge);
	}
	return part == ROOT ? get_bark(p, edge) : get_leaf_look(vec3(0.12, 0.33, 0.045), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
