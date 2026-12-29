shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../flame.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.92);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float FIRE = 2.0;
const float IRON = 3.0;
const vec2 MIDDLE = vec2(0.0, 0.16);

vec3 to_gate(vec3 p) {
	return turn_y(p, 0.24);
}

float get_arch(vec2 a) {
	a -= MIDDLE;
	return a.y > 0.0 ? length(a) : abs(a.x);
}

vec2 map(vec3 p) {
	vec3 g = to_gate(p);
	float arch = get_arch(g.xy);
	vec2 a = g.xy - MIDDLE;
	float along = a.y > 0.0 ? atan(abs(a.x), a.y) * 0.60 : 0.942 - a.y;
	float joint = smoothstep(0.030, 0.0, abs(fract(along * 4.4) - 0.5) / 4.4);
	float stones = max(abs(arch - 0.58) - 0.135 + 0.020 * joint, max(abs(g.z) - 0.170 + 0.022 * joint, -g.y - 0.84));
	stones += 0.030 * (cloud(g * 6.0) - 0.5);
	stones = min(stones, block(g - vec3(0.0, -0.86, 0.02), vec3(0.80, 0.060, 0.28), 0.02));
	vec2 found = vec2(stones * 0.8, STONE);
	vec3 q = mirror(g);
	float spikes = limb(g, vec3(0.0, 0.80, 0.0), vec3(0.0, 0.99, 0.0), 0.085, 0.006);
	spikes = min(spikes, limb(q, vec3(0.40, 0.70, 0.0), vec3(0.54, 0.90, 0.0), 0.075, 0.006));
	spikes = min(spikes, limb(q, vec3(0.62, 0.44, 0.0), vec3(0.82, 0.56, 0.0), 0.075, 0.006));
	found = nearer(found, vec2(spikes, IRON));
	return nearer(found, vec2(max(max(arch - 0.47, -g.y - 0.82), abs(g.z + 0.03) - 0.02), FIRE));
}

float relief(vec3 p, float part) {
	if (part == FIRE) {
		return 0.0;
	}
	return part == STONE ? cloud(p * 10.0) * 0.035 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 g = to_gate(p);
	float arch = get_arch(g.xy);
	if (part == FIRE) {
		float swirl = cloud(vec3(g.xy * 3.4 + 1.5 * cloud(vec3(g.xy * 3.0, 4.0)), 2.0));
		Look look = matte(vec3(0.0), 1.0);
		look.glow = get_fire(clamp(1.05 - arch * 1.9 + (swirl - 0.5) * 1.3, 0.0, 1.0));
		return look;
	}
	if (part == IRON) {
		return aged_metal(vec3(0.46, 0.42, 0.40), p, edge);
	}
	Look look = matte(mix(vec3(0.075, 0.065, 0.085), vec3(0.28, 0.25, 0.29), smoothstep(0.30, 0.66, cloud(p * 4.0))), 0.85);
	look.color += edge * 0.07;
	look.glow = vec3(0.60, 0.13, 0.008) * smoothstep(0.58, 0.44, arch) * step(-0.82, g.y);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
