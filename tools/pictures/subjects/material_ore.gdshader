shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.88);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float METAL = 2.0;

float get_rock(vec3 p) {
	float d = egg(p - vec3(0.0, -0.10, 0.0), vec3(0.82, 0.62, 0.58));
	d = max(d, dot(p, normalize(vec3(0.7, 0.9, 0.6))) - 0.52);
	d = max(d, dot(p, normalize(vec3(-0.8, 0.6, 0.7))) - 0.56);
	d = max(d, dot(p, normalize(vec3(0.3, -0.3, 1.0))) - 0.50);
	d = max(d, dot(p, normalize(vec3(-0.9, -0.5, 0.3))) - 0.66);
	return d + 0.10 * (cloud(p * 3.2 + 5.0) - 0.5);
}

float get_nugget(vec3 p, vec3 at, float size, float roll) {
	return jewel(turn_y(turn_z(p - at, roll), roll * 1.7), vec3(size, size * 0.85, size * 0.9));
}

vec2 map(vec3 p) {
	vec2 found = vec2(get_rock(p) * 0.65, STONE);
	float d = get_nugget(p, vec3(-0.30, 0.16, 0.40), 0.30, 0.5);
	d = min(d, get_nugget(p, vec3(0.30, 0.02, 0.44), 0.34, 1.1));
	d = min(d, get_nugget(p, vec3(-0.06, -0.32, 0.46), 0.25, 0.2));
	d = min(d, get_nugget(p, vec3(0.12, 0.42, 0.26), 0.24, 0.9));
	d = min(d, get_nugget(p, vec3(-0.56, -0.18, 0.28), 0.22, 1.5));
	d = min(d, get_nugget(p, vec3(0.56, -0.32, 0.24), 0.20, 0.7));
	return nearer(found, vec2(d * 0.8, METAL));
}

float relief(vec3 p, float part) {
	return part == METAL ? get_metal_relief(p) : cloud(p * 8.0) * 0.045 + grain(p * 50.0) * 0.004;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == METAL) {
		Look look = metal(vec3(0.86, 0.50, 0.25) * mix(0.55, 1.15, cloud(p * 6.0)), 0.32);
		look.color += edge * vec3(0.30, 0.20, 0.12);
		return look;
	}
	Look look = matte(mix(vec3(0.11, 0.115, 0.13), vec3(0.37, 0.37, 0.40), smoothstep(0.30, 0.66, cloud(p * 4.0))), 0.85);
	look.color += edge * 0.14;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
