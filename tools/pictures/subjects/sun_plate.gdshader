shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../cuirass.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.76);
const float FALLOFF = 0.0;
const float GOLD = 1.0;
const float LAPIS = 2.0;
const float SUN = 3.0;
const float LINING = 4.0;
const float CARNELIAN = 5.0;

vec3 to_cuirass(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, 0.03, 0.0), 0.30), -0.06);
}

vec2 map(vec3 p) {
	vec3 c = to_cuirass(p);
	vec3 q = mirror(c);
	vec2 found = vec2(get_shell(c), GOLD);
	found = nearer(found, vec2(get_opening_trim(c) * 0.8, LAPIS));
	float skirt = get_skirt(c, 5.6);
	float stripe = fract(atan(c.x, c.z) * 3.2 + 0.5);
	found = nearer(found, vec2(skirt - 0.008 * step(0.5, stripe), stripe > 0.5 ? LAPIS : GOLD));
	found = nearer(found, vec2(max(abs(get_torso(c) - 0.012) - 0.026, abs(c.y + 0.335) - 0.050), GOLD));
	float shoulder = get_pauldron(c);
	found = nearer(found, vec2(shoulder, fract(mirror(c).x * 7.0) > 0.6 ? LAPIS : GOLD));
	vec3 s = c - vec3(0.0, 0.10, 0.335);
	float ring = length(s.xy);
	float turn = atan(s.x, s.y);
	float ray = abs(fract(turn / TAU * 12.0) - 0.5) * 2.0;
	float reach = mix(0.31, 0.155, ray);
	float rays = max(max(ring - reach, abs(get_torso(c) - 0.012) - 0.034), -s.z - 0.2);
	found = nearer(found, vec2(rays * 0.6, SUN));
	found = nearer(found, vec2(length(vec2(ring - 0.120, s.z - 0.020)) - 0.026, GOLD));
	found = nearer(found, vec2(egg(s, vec3(0.115, 0.115, 0.075)), CARNELIAN));
	vec2 wing = bow(q, vec3(0.24, 0.12, 0.335), vec3(0.36, 0.14, 0.30), vec3(0.42, 0.34, 0.16));
	float feathers = wing.x - 0.050 + 0.016 * abs(sin(wing.y * 24.0));
	found = nearer(found, vec2(feathers * 0.7, wing.y * 24.0 / PI - floor(wing.y * 24.0 / PI) > 0.5 ? LAPIS : GOLD));
	return nearer(found, vec2(max(get_torso(c) + 0.10, c.y - 0.44), LINING));
}

float relief(vec3 p, float part) {
	return part == CARNELIAN ? 0.0 : get_metal_relief(p) * 1.2;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == LAPIS) {
		float fleck = smoothstep(0.72, 0.80, grain(p * 55.0));
		return matte(mix(vec3(0.020, 0.070, 0.26) * mix(0.6, 1.4, cloud(p * 9.0)), vec3(0.50, 0.36, 0.12), fleck) + edge * vec3(0.05, 0.08, 0.14), 0.25);
	}
	if (part == CARNELIAN) {
		return get_gem(vec3(0.95, 0.17, 0.02), p, n, 1.2);
	}
	if (part == LINING) {
		return matte(vec3(0.030, 0.018, 0.012), 0.9);
	}
	return aged_metal(part == SUN ? vec3(1.0, 0.74, 0.30) : vec3(0.82, 0.52, 0.16), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
