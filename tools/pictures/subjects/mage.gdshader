shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heads.gdshaderinc"

const vec3 FRAME = vec3(-0.02, 0.075, 0.66);
const float FALLOFF = 0.55;
const float HAT = 1.0;
const float BAND = 2.0;
const float GEM = 3.0;
const float BEARD = 4.0;
const float ROBE = 5.0;
const float WOOD = 6.0;
const float BROW = 7.0;
const float CRYSTAL = 8.0;
const float STRAP = 9.0;

vec3 to_head(vec3 p) {
	return turn_x(turn_y(p - vec3(-0.06, -0.06, 0.12), 0.42), -0.08) / 0.80;
}

float get_brim_height(vec3 h) {
	float around = atan(h.x, h.z);
	return 0.155 + 0.05 * cos(around * 2.0 + 0.5) + 0.018 * sin(around * 5.0) - 0.05 * length(h.xz);
}

vec2 get_hat(vec3 h) {
	vec3 b = vec3(h.x, h.y - get_brim_height(h), h.z + 0.04);
	float reach = length(b.xz * vec2(0.94, 1.0)) - 0.60 - 0.02 * sin(atan(b.x, b.z) * 3.0 + 1.0);
	float brim = length(max(vec2(reach, abs(b.y) - 0.008), 0.0)) + min(max(reach, abs(b.y) - 0.008), 0.0) - 0.014;
	vec2 spine = bow(h, vec3(0.0, 0.10, -0.04), vec3(-0.10, 0.86, -0.10), vec3(0.42, 0.70, -0.14));
	float radius = mix(0.385, 0.035, pow(spine.y, 0.72));
	radius += 0.018 * sin(spine.y * 34.0 + h.x * 5.0) * smoothstep(0.12, 0.35, spine.y);
	float cone = max(spine.x - radius, get_brim_height(h) - h.y);
	vec2 found = vec2(blend(brim * 0.7, cone * 0.7, 0.05), HAT);
	float band = max(abs(cone) - 0.022, abs(h.y - 0.245 + h.z * 0.04) - 0.042);
	found = nearer(found, vec2(band * 0.7, abs(h.y - 0.245 + h.z * 0.04) > 0.030 ? BAND : STRAP));
	vec3 g = h - vec3(0.0, 0.245, 0.375);
	found = nearer(found, vec2(egg(g, vec3(0.075, 0.085, 0.03)), BAND));
	return nearer(found, vec2(jewel(g - vec3(0.0, 0.0, 0.02), vec3(0.062, 0.078, 0.05)), GEM));
}

float get_beard(vec3 h) {
	vec3 q = vec3(abs(h.x), h.yz);
	float d = egg(h - vec3(0.0, -0.50, 0.22), vec3(0.235, 0.27, 0.17));
	d = blend(d, limb(h, vec3(0.0, -0.62, 0.24), vec3(0.05, -1.14, 0.25), 0.17, 0.02), 0.12);
	d = blend(d, limb(q, vec3(0.265, -0.12, 0.04), vec3(0.17, -0.42, 0.17), 0.045, 0.11), 0.08);
	d = carve(d, -egg(h - vec3(0.0, -0.245, 0.42), vec3(0.15, 0.075, 0.16)), 0.05);
	float moustache = limb(q, vec3(0.015, -0.225, 0.405), vec3(0.13, -0.32, 0.36), 0.036, 0.034);
	moustache = blend(moustache, limb(q, vec3(0.13, -0.32, 0.36), vec3(0.185, -0.50, 0.32), 0.034, 0.008), 0.03);
	d = min(d, moustache);
	float wave = sin(h.y * 13.0 + h.x * 9.0) * 0.03;
	return (d + grain(vec3((h.x + wave) * 34.0, h.y * 3.5, h.z * 14.0)) * 0.035) * 0.65;
}

vec2 get_robe(vec3 p) {
	vec3 b = turn_y(p - vec3(0.0, -0.95, -0.08), 0.2);
	float body = egg(b, vec3(0.80, 0.52, 0.42));
	float around = atan(b.x, b.z + 0.1);
	body += 0.030 * sin(around * 15.0 + b.y * 4.0) * smoothstep(0.45, 0.1, b.y);
	float collar = length(vec2(length(b.xz * vec2(1.0, 1.1)) - 0.36, (b.y - 0.40 - b.z * -0.18) * 0.6)) - 0.075;
	collar += 0.012 * sin(around * 9.0);
	vec2 found = vec2(blend(body, collar, 0.05) * 0.65, ROBE);
	float hem = length(vec2(length(b.xz * vec2(1.0, 1.1)) - 0.40, b.y - 0.495 + b.z * 0.18)) - 0.026;
	return nearer(found, vec2(hem * 0.8, BAND));
}

vec2 get_staff(vec3 p) {
	vec3 s = turn_z((p - vec3(0.545, -0.10, -0.30)) / 0.72, 0.03);
	float knots = 0.014 * sin(s.y * 14.0) + 0.02 * grain(s * vec3(9.0, 4.0, 9.0));
	float d = limb(s, vec3(0.0, -1.0, 0.0), vec3(0.0, 0.28, 0.0), 0.05, 0.052) - knots;
	vec3 q = s - vec3(0.0, 0.28, 0.0);
	vec2 left = bow(q, vec3(0.0, 0.0, 0.0), vec3(-0.24, 0.10, 0.02), vec3(-0.05, 0.46, 0.02));
	vec2 right = bow(q, vec3(0.0, 0.0, 0.0), vec3(0.24, 0.08, -0.02), vec3(0.09, 0.38, -0.02));
	d = blend(d, left.x - mix(0.045, 0.012, left.y), 0.04);
	d = blend(d, right.x - mix(0.045, 0.012, right.y), 0.04);
	vec2 found = vec2(d * 0.8, WOOD);
	return nearer(found, vec2(jewel(turn_y(q - vec3(0.0, 0.21, 0.0), 0.4), vec3(0.085, 0.16, 0.085)), CRYSTAL)) * vec2(0.72, 1.0);
}

vec2 map(vec3 p) {
	vec3 h = to_head(p);
	vec2 found = get_head(h, 0.8, 0.030, 0.40);
	found.x = max(found.x, h.y - get_brim_height(h) - 0.02);
	vec3 q = vec3(abs(h.x), h.yz);
	float brow = limb(q, vec3(0.045, 0.075, 0.385), vec3(0.225, 0.115, 0.285), 0.030, 0.012);
	brow += grain(vec3(h.x * 60.0, h.y * 20.0, h.z * 20.0)) * 0.018;
	found = nearer(found, vec2(brow * 0.8, BROW));
	found = nearer(found, vec2(get_beard(h), BEARD));
	found = nearer(found, get_hat(h));
	found.x *= 0.80;
	found = nearer(found, get_robe(p));
	return nearer(found, get_staff(p));
}

float relief(vec3 p, float part) {
	vec3 h = to_head(p);
	if (part == SKIN) {
		return get_skin_relief(h, 1.0);
	}
	if (part == BEARD || part == BROW) {
		float wave = sin(h.y * 13.0 + h.x * 9.0) * 0.03;
		return grain(vec3((h.x + wave) * 85.0, h.y * 7.0, h.z * 40.0)) * 0.014;
	}
	if (part == HAT || part == ROBE) {
		return get_cloth_relief(p);
	}
	if (part == WOOD) {
		return cloud(p * vec3(30.0, 4.0, 30.0)) * 0.03;
	}
	return cloud(p * 12.0) * 0.006;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 h = to_head(p);
	if (part == SKIN || part == LIPS) {
		return get_skin(h, vec3(0.50, 0.32, 0.23));
	}
	if (part == EYE) {
		return get_eye(h, vec3(0.10, 0.32, 0.40), vec2(0.0));
	}
	if (part == BEARD || part == BROW) {
		float strand = grain(vec3(h.x * 70.0, h.y * 6.0, h.z * 30.0));
		Look look = matte(mix(vec3(0.20, 0.19, 0.19), vec3(0.62, 0.60, 0.57), strand), 0.6);
		look.fuzz = 0.5;
		return look;
	}
	if (part == GEM || part == CRYSTAL) {
		return get_gem(vec3(0.05, 0.52, 0.72), p, n, part == CRYSTAL ? 0.85 : 0.6);
	}
	if (part == STRAP) {
		return aged_leather(vec3(0.10, 0.052, 0.028), p, edge);
	}
	if (part == BAND) {
		return aged_metal(vec3(0.60, 0.38, 0.15), p, edge);
	}
	if (part == WOOD) {
		return matte(vec3(0.20, 0.125, 0.07) * mix(0.4, 1.4, cloud(p * vec3(24.0, 4.0, 24.0))) + edge * 0.06, 0.7);
	}
	vec3 violet = part == HAT ? vec3(0.115, 0.045, 0.30) : vec3(0.075, 0.032, 0.20);
	return get_cloth(violet, p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
