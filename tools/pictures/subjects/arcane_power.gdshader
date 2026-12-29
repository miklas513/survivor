shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.92);
const float FALLOFF = 0.0;
const float CRYSTAL = 1.0;
const float BRASS = 2.0;
const float WOOD = 3.0;

vec3 to_staff(vec3 p) {
	return turn_y(p, 0.35);
}

vec2 map(vec3 p) {
	vec3 s = to_staff(p);
	vec2 found = vec2(get_shard(s - vec3(0.0, 0.26, 0.0), 0.56, 0.44, 0.255), CRYSTAL);
	vec3 q = vec3(abs(s.x), s.y, s.z);
	vec2 horn = bow(q, vec3(0.03, -0.40, 0.0), vec3(0.78, -0.12, 0.0), vec3(0.40, 0.66, 0.0));
	float brass = horn.x - mix(0.080, 0.008, horn.y);
	horn = bow(q, vec3(0.42, 0.02, 0.0), vec3(0.70, 0.06, 0.0), vec3(0.74, 0.34, 0.0));
	brass = min(brass, horn.x - mix(0.055, 0.006, horn.y));
	horn = bow(s, vec3(0.0, -0.40, 0.02), vec3(0.0, -0.20, 0.44), vec3(0.0, 0.10, 0.30));
	brass = min(brass, horn.x - mix(0.060, 0.008, horn.y));
	brass = min(brass, hoop(s - vec3(0.0, -0.46, 0.0), 0.085, 0.035));
	brass = min(brass, hoop(s - vec3(0.0, -0.62, 0.0), 0.075, 0.028));
	found = nearer(found, vec2(brass, BRASS));
	return nearer(found, vec2(limb(s, vec3(0.0, -0.40, 0.0), vec3(0.0, -1.2, 0.0), 0.085, 0.070), WOOD));
}

float relief(vec3 p, float part) {
	if (part == WOOD) {
		return grain(p * vec3(24.0, 4.0, 24.0)) * 0.014;
	}
	return part == BRASS ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == CRYSTAL) {
		Look look = get_crystal(vec3(0.02, 0.44, 0.62), p, n, edge);
		look.glow += vec3(0.05, 0.40, 0.50) * pow(max(n.z, 0.0), 4.0) * 0.6;
		return look;
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.72, 0.46, 0.17), p, edge);
	}
	return aged_leather(vec3(0.17, 0.090, 0.050), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
