shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heads.gdshaderinc"

const vec3 FRAME = vec3(0.03, 0.05, 0.76);
const float FALLOFF = 0.4;
const float HOOD = 1.0;
const float SKULL = 2.0;
const float SOUL = 3.0;
const float SPIKE = 4.0;
const float BLADE = 5.0;
const float WOOD = 6.0;
const float VOID = 7.0;

vec3 to_head(vec3 p) {
	return turn_x(turn_y(p - vec3(-0.08, 0.06, 0.08), 0.34), -0.12) / 0.92;
}

vec2 get_skull(vec3 h) {
	vec3 q = mirror(h);
	float d = egg(h - vec3(0.0, 0.12, -0.06), vec3(0.32, 0.36, 0.40));
	d = blend(d, egg(h - vec3(0.0, -0.13, 0.10), vec3(0.20, 0.20, 0.27)), 0.10);
	d = blend(d, limb(q, vec3(0.13, -0.085, 0.315), vec3(0.27, -0.055, 0.08), 0.040, 0.036), 0.05);
	d = blend(d, limb(q, vec3(0.04, 0.085, 0.345), vec3(0.22, 0.100, 0.265), 0.034, 0.030), 0.05);
	float jaw = blend(limb(q, vec3(0.0, -0.425, 0.270), vec3(0.13, -0.385, 0.195), 0.055, 0.050), limb(q, vec3(0.13, -0.385, 0.195), vec3(0.205, -0.18, 0.02), 0.048, 0.040), 0.05);
	d = min(d, jaw);
	float teeth = max(egg(h - vec3(0.0, -0.295, 0.16), vec3(0.145, 0.085, 0.205)), 0.22 - h.z);
	teeth += 0.014 * pow(abs(cos(h.x * 66.0)), 6.0) * -1.0 + 0.010 + 0.016 * smoothstep(0.012, 0.0, abs(h.y + 0.300));
	d = min(d, teeth);
	d = carve(d, -egg(q - vec3(0.138, -0.002, 0.355), vec3(0.082, 0.070, 0.13)), 0.025);
	d = carve(d, -limb(q, vec3(0.010, -0.090, 0.42), vec3(0.030, -0.165, 0.42), 0.012, 0.024), 0.02);
	d = carve(d, -egg(q - vec3(0.21, -0.215, 0.24), vec3(0.055, 0.085, 0.10)), 0.05);
	vec2 found = vec2(d, SKULL);
	return nearer(found, vec2(ball(q - vec3(0.138, -0.002, 0.275), 0.036), SOUL));
}

vec2 get_scythe(vec3 p) {
	vec3 s = turn_z(p - vec3(0.56, -0.20, -0.34), -0.05);
	vec2 found = vec2(limb(s, vec3(0.0, -1.0, 0.0), vec3(0.0, 0.92, 0.0), 0.034, 0.034) - 0.012 * grain(s * vec3(20.0, 6.0, 20.0)), WOOD);
	vec3 c = s - vec3(-0.30, 0.42, 0.0);
	float outer = length(c.xy * vec2(0.72, 1.0)) - 0.50;
	float inner = length(c.xy - vec2(-0.02, -0.17)) - 0.52;
	float blade = max(max(outer, -inner), abs(c.z) - 0.020);
	blade = max(blade, c.x - 0.36);
	return nearer(found, vec2(blade * 0.7, BLADE));
}

vec2 map(vec3 p) {
	vec3 h = to_head(p);
	vec2 found = get_skull(h);
	found = nearer(found, vec2(get_hood(h, 0.16), HOOD));
	found.x *= 0.92;
	vec3 b = p - vec3(-0.02, -0.92, -0.10);
	found = nearer(found, vec2(get_shoulders(b, vec3(0.80, 0.42, 0.42)), HOOD));
	vec3 q = mirror(b);
	vec2 rib = bow(q, vec3(0.42, 0.28, 0.12), vec3(0.80, 0.48, 0.16), vec3(0.60, 0.86, 0.16));
	float spikes = rib.x - mix(0.062, 0.006, rib.y);
	rib = bow(q, vec3(0.54, 0.20, 0.18), vec3(0.94, 0.30, 0.22), vec3(0.80, 0.62, 0.24));
	spikes = min(spikes, rib.x - mix(0.056, 0.006, rib.y));
	rib = bow(q, vec3(0.27, 0.33, 0.24), vec3(0.18, 0.22, 0.46), vec3(0.02, 0.10, 0.46));
	spikes = min(spikes, rib.x - mix(0.040, 0.030, rib.y));
	found = nearer(found, vec2(spikes, SPIKE));
	found = nearer(found, vec2(jewel(b - vec3(0.0, 0.10, 0.50), vec3(0.085, 0.115, 0.06)), SOUL));
	return nearer(found, get_scythe(p));
}

float relief(vec3 p, float part) {
	if (part == SKULL || part == SPIKE) {
		vec3 h = to_head(p);
		float crack = smoothstep(0.035, 0.0, abs(cloud(h * 5.0 + 4.0) - 0.5)) * 0.007;
		return cloud(h * 10.0) * 0.014 - crack;
	}
	if (part == BLADE) {
		return get_metal_relief(p) * 1.5;
	}
	return part == SOUL ? 0.0 : get_cloth_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == SOUL) {
		Look look = matte(vec3(0.02, 0.25, 0.08), 0.2);
		look.glow = vec3(0.14, 1.15, 0.36) * mix(0.35, 1.0, pow(max(n.z, 0.0), 2.0));
		return look;
	}
	if (part == SKULL) {
		vec3 h = to_head(p);
		Look look = get_bone(h, edge);
		look.color *= vec3(1.0, 1.02, 0.95);
		float socket = smoothstep(0.125, 0.05, length(mirror(h) - vec3(0.138, -0.002, 0.29)));
		look.color *= mix(1.0, 0.06, smoothstep(0.330, 0.285, h.z + abs(h.x) * 0.10) * step(-0.09, h.y) * step(h.y, 0.08) * step(abs(h.x), 0.21));
		look.glow = vec3(0.02, 0.20, 0.06) * socket;
		return look;
	}
	if (part == SPIKE) {
		return get_bone(p, edge);
	}
	if (part == BLADE) {
		return aged_metal(vec3(0.48, 0.54, 0.54), p, edge);
	}
	if (part == WOOD) {
		return matte(vec3(0.13, 0.085, 0.07) * mix(0.5, 1.4, cloud(p * vec3(24.0, 4.0, 24.0))), 0.7);
	}
	vec3 h = to_head(p);
	float hem = egg(h - vec3(0.0, -0.05, 0.60), vec3(0.265, 0.41, 0.56));
	if (part == HOOD && hem < 0.075 && h.z > 0.0 && h.y > -0.6) {
		return get_cloth(vec3(0.020, 0.13, 0.050), p, edge);
	}
	return get_cloth(vec3(0.022, 0.019, 0.036), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
