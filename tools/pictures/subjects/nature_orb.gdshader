shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../orb.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.90);
const float FALLOFF = 0.0;
const float ORB = 1.0;
const float LEAF = 2.0;
const float ROOT = 3.0;
const float QUARTER = 1.57079633;

float get_root(vec3 p, vec3 a, vec3 b, vec3 c, float thick) {
	vec2 root = bow(p, a, b, c);
	return root.x - mix(thick, 0.010, root.y);
}

vec2 map(vec3 p) {
	vec2 found = vec2(ball(p, 0.44), ORB);
	float roots = get_root(p, vec3(-0.40, -0.52, 0.10), vec3(-0.44, 0.10, 0.86), vec3(0.22, 0.36, 0.34), 0.085);
	roots = min(roots, get_root(p, vec3(0.46, -0.44, 0.0), vec3(0.42, -0.30, 0.95), vec3(-0.34, -0.16, 0.38), 0.080));
	roots = min(roots, get_root(p, vec3(-0.46, -0.40, 0.0), vec3(-0.72, 0.20, 0.10), vec3(-0.18, 0.52, 0.10), 0.075));
	roots = min(roots, get_root(p, vec3(0.42, -0.42, 0.0), vec3(0.76, 0.16, 0.10), vec3(0.24, 0.50, 0.12), 0.070));
	roots = min(roots, get_root(p, vec3(-0.44, -0.44, 0.05), vec3(0.0, -0.78, 0.25), vec3(0.46, -0.42, 0.05), 0.085));
	found = nearer(found, vec2(roots * 0.8, ROOT));
	vec3 q = mirror(p);
	float leaves = get_leaf(p, vec3(0.0, 0.40, -0.05), vec3(0.02, 0.88, -0.02), 0.150);
	leaves = min(leaves, get_leaf(q, vec3(0.28, 0.34, -0.05), vec3(0.74, 0.62, -0.02), 0.140));
	leaves = min(leaves, get_leaf(q, vec3(0.44, -0.02, -0.08), vec3(0.88, 0.02, -0.05), 0.120));
	leaves = min(leaves, get_leaf(q, vec3(0.34, -0.40, -0.05), vec3(0.64, -0.74, 0.0), 0.120));
	return nearer(found, vec2(leaves, LEAF));
}

float relief(vec3 p, float part) {
	if (part == ROOT) {
		return cloud(p * 13.0) * 0.030;
	}
	return part == LEAF ? cloud(p * 8.0) * 0.010 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == ORB) {
		return get_green_orb(p, n, 1.0);
	}
	return part == ROOT ? get_bark(p, edge) : get_leaf_look(vec3(0.075, 0.24, 0.050), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
