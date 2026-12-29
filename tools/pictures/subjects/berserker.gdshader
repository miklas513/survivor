shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heads.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.14, 0.80);
const float FALLOFF = 0.45;
const float IRON = 1.0;
const float HORN = 2.0;
const float BEARD = 3.0;
const float FUR = 4.0;
const float BROW = 5.0;
const float RING = 6.0;

vec3 to_head(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, 0.12, 0.10), 0.34), -0.06) / 0.94;
}

vec2 get_helmet(vec3 h) {
	vec3 q = mirror(h);
	float shell = egg(h - vec3(0.0, 0.14, -0.06), vec3(0.375, 0.40, 0.455));
	float rim = h.y - 0.155 + h.z * 0.06;
	float d = max(shell, -rim);
	float band = max(shell - 0.028, abs(rim - 0.045) - 0.050);
	float comb = max(shell - 0.030, max(abs(h.x) - 0.045, -rim));
	float nasal = block(h - vec3(0.0, 0.055, 0.435), vec3(0.036, 0.15, 0.022), 0.015);
	vec2 found = vec2(min(min(d, band), min(comb, nasal)), IRON);
	vec3 rivet = vec3(abs(atan(h.x, h.z + 0.06)), rim - 0.045, shell - 0.030);
	rivet.x -= (clamp(round(rivet.x / 0.42 - 0.5), 0.0, 3.0) + 0.5) * 0.42;
	found = nearer(found, vec2(length(rivet * vec3(0.42, 1.0, 1.0)) - 0.020, IRON));
	vec2 horn = bow(q, vec3(0.30, 0.27, -0.04), vec3(0.76, 0.24, -0.02), vec3(0.62, 0.80, 0.10));
	float rings = 0.008 * sin(horn.y * 60.0) * smoothstep(0.7, 0.2, horn.y);
	found = nearer(found, vec2((horn.x - mix(0.125, 0.008, pow(horn.y, 0.9)) + rings) * 0.85, HORN));
	float socket = limb(q, vec3(0.30, 0.27, -0.04), vec3(0.40, 0.265, -0.035), 0.150, 0.138);
	return nearer(found, vec2(socket, IRON));
}

float get_beard(vec3 h) {
	vec3 q = mirror(h);
	float d = egg(h - vec3(0.0, -0.46, 0.20), vec3(0.32, 0.27, 0.20));
	d = blend(d, limb(q, vec3(0.30, -0.05, 0.04), vec3(0.25, -0.40, 0.14), 0.055, 0.14), 0.08);
	vec2 braid = vec2(limb(q, vec3(0.11, -0.62, 0.30), vec3(0.13, -1.05, 0.34), 0.105, 0.055), 0.0);
	braid.x += 0.022 * sin(h.y * 42.0 + sign(h.x) * q.x * 26.0);
	d = blend(d, braid.x, 0.06);
	d = carve(d, -egg(h - vec3(0.0, -0.265, 0.42), vec3(0.13, 0.055, 0.14)), 0.04);
	float moustache = limb(q, vec3(0.015, -0.225, 0.415), vec3(0.17, -0.30, 0.36), 0.048, 0.050);
	moustache = blend(moustache, limb(q, vec3(0.17, -0.30, 0.36), vec3(0.24, -0.56, 0.34), 0.050, 0.012), 0.03);
	d = min(d, moustache);
	return (d + get_strands(h, 30.0, 4.0) * 0.045 - 0.01) * 0.6;
}

vec2 map(vec3 p) {
	vec3 h = to_head(p);
	vec2 found = get_head(h, 0.25, 0.012, 0.50);
	vec3 q = mirror(h);
	float brow = limb(q, vec3(0.045, 0.060, 0.390), vec3(0.225, 0.130, 0.285), 0.036, 0.018);
	found = nearer(found, vec2((brow + get_strands(h, 60.0, 1.0) * 0.02) * 0.8, BROW));
	found = nearer(found, vec2(get_beard(h), BEARD));
	found = nearer(found, vec2(hoop(turn_x(q - vec3(0.125, -0.86, 0.325), 0.0), 0.070, 0.022), RING));
	found = nearer(found, get_helmet(h));
	found.x *= 0.94;
	vec3 b = p - vec3(0.0, -0.86, -0.10);
	float fur = blend(egg(b, vec3(0.88, 0.42, 0.44)), egg(mirror(b) - vec3(0.52, 0.12, 0.0), vec3(0.34, 0.28, 0.34)), 0.15);
	if (fur < 0.15) {
		fur += (get_comb(p - vec3(0.0, 0.1, 0.0), 15.0, 0.0) * 0.5 + get_comb(p - vec3(0.0, 0.1, 0.0), 38.0, 4.0) * 0.5 - 0.5) * 0.12;
	}
	return nearer(found, vec2(fur * 0.55, FUR));
}

float relief(vec3 p, float part) {
	vec3 h = to_head(p);
	if (part == SKIN) {
		return get_skin_relief(h, 0.8);
	}
	if (part == BEARD || part == BROW) {
		return get_strands(h, 85.0, 4.0) * 0.014;
	}
	if (part == FUR) {
		return get_comb(p - vec3(0.0, 0.1, 0.0), 95.0, 2.0) * 0.014;
	}
	if (part == HORN) {
		return cloud(h * vec3(16.0, 16.0, 16.0)) * 0.010;
	}
	return get_metal_relief(p) * 1.6;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 h = to_head(p);
	if (part == SKIN || part == LIPS) {
		Look look = get_skin(h, vec3(0.50, 0.30, 0.20));
		float smear = cloud(vec3(h.x * 26.0, h.y * 7.0, 2.0));
		float paint_band = smoothstep(0.075, 0.045, abs(h.y - 0.0) + (smear - 0.5) * 0.10);
		float drip = smoothstep(0.030, 0.018, abs(abs(h.x) - 0.150) + (smear - 0.5) * 0.02) * step(-0.24, h.y) * step(h.y, 0.0);
		look.color = mix(look.color, vec3(0.42, 0.018, 0.012), max(paint_band, drip) * 0.88);
		return look;
	}
	if (part == EYE) {
		return get_eye(h, vec3(0.42, 0.55, 0.62), vec2(0.0));
	}
	if (part == BEARD || part == BROW) {
		return get_hair(vec3(0.20, 0.035, 0.008), vec3(0.78, 0.24, 0.045), h, 4.0);
	}
	if (part == FUR) {
		float strand = get_comb(p - vec3(0.0, 0.1, 0.0), 80.0, 2.0);
		Look look = matte(mix(vec3(0.045, 0.028, 0.020), vec3(0.30, 0.195, 0.125), strand), 0.7);
		look.fuzz = 0.8;
		return look;
	}
	if (part == HORN) {
		float far = smoothstep(0.35, 0.75, h.y);
		return matte(mix(vec3(0.62, 0.52, 0.36), vec3(0.17, 0.115, 0.075), far * 0.85) * mix(0.6, 1.15, cloud(h * 11.0)), 0.36);
	}
	return aged_metal(part == RING ? vec3(0.60, 0.40, 0.16) : vec3(0.40, 0.40, 0.42), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
