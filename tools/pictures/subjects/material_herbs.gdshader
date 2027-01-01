shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.92);
const float FALLOFF = 0.0;
const float LEAF = 1.0;
const float STEM = 2.0;
const float BLOSSOM = 3.0;
const float CORD = 4.0;

float get_leaf(vec3 p, vec3 at, float roll, float size) {
	vec3 q = turn_x(turn_z(p - at, roll), 0.25);
	q.y -= size;
	q.z += q.x * q.x * 0.9;
	return egg(q, vec3(0.40, 1.0, 0.13) * size);
}

vec2 map(vec3 p) {
	vec2 found = vec2(100.0, LEAF);
	for (int i = 0; i < 5; i++) {
		float side = float(i) - 2.0;
		vec3 tip = vec3(side * 0.30, 0.66 - abs(side) * 0.13, 0.06 * side);
		vec3 root = vec3(side * -0.07, -0.80, 0.03 * side);
		vec3 tie = vec3(side * 0.045, -0.34, 0.05);
		found = nearer(found, vec2(min(limb(p, root, tie, 0.035, 0.035), limb(p, tie, tip, 0.035, 0.025)), STEM));
		vec3 low = mix(tie, tip, 0.35);
		vec3 high = mix(tie, tip, 0.66);
		float lean = -side * 0.30;
		float leaves = get_leaf(p, low, lean + 0.75, 0.20);
		leaves = min(leaves, get_leaf(p, low + vec3(0.0, 0.04, 0.07), lean - 0.75, 0.20));
		leaves = min(leaves, get_leaf(p, high, lean + 0.70, 0.16));
		leaves = min(leaves, get_leaf(p, high + vec3(0.0, 0.03, 0.05), lean - 0.70, 0.16));
		found = nearer(found, vec2(leaves * 0.6, LEAF));
		float blossom = ball(p - tip, 0.085);
		for (int k = 0; k < 5; k++) {
			float angle = float(k) * 1.2566 + side;
			blossom = min(blossom, ball(p - tip - vec3(cos(angle), sin(angle), 0.1) * 0.095, 0.062));
		}
		found = nearer(found, vec2(blossom, BLOSSOM));
	}
	vec3 c = p - vec3(0.0, -0.34, 0.05);
	float cord = max(length(c.xz * vec2(0.8, 1.0)) - 0.15, abs(c.y) - 0.075);
	return nearer(found, vec2(cord * 0.8, CORD));
}

float relief(vec3 p, float part) {
	return part == LEAF ? cloud(p * 12.0) * 0.012 : part == CORD ? 0.010 * sin(p.y * 130.0 + p.x * 20.0) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BLOSSOM) {
		return matte(mix(vec3(0.50, 0.20, 0.72), vec3(0.85, 0.60, 0.95), smoothstep(0.35, 0.65, cloud(p * 11.0))), 0.6);
	}
	if (part == CORD) {
		return matte(vec3(0.66, 0.50, 0.28), 0.9);
	}
	vec3 green = mix(vec3(0.07, 0.20, 0.04), vec3(0.27, 0.48, 0.11), smoothstep(0.3, 0.7, cloud(p * 5.0)));
	return matte(part == STEM ? green * 0.75 : green + edge * vec3(0.10, 0.14, 0.04), 0.7);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
