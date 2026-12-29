shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heads.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.20, 0.79);
const float FALLOFF = 0.5;
const float HAIR = 1.0;
const float ANTLER = 2.0;
const float LEAF = 3.0;
const float FUR = 4.0;
const float ROBE = 5.0;
const float GEM = 6.0;
const float VINE = 7.0;

vec3 to_head(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, -0.02, 0.10), 0.40), -0.05) / 0.92;
}

float get_antler(vec3 h) {
	vec3 q = mirror(h);
	vec2 beam = bow(q, vec3(0.17, 0.40, 0.0), vec3(0.72, 0.62, -0.10), vec3(0.52, 1.04, 0.08));
	float d = beam.x - mix(0.066, 0.012, beam.y);
	d = blend(d, limb(q, vec3(0.33, 0.52, -0.03), vec3(0.24, 0.80, 0.12), 0.046, 0.008), 0.04);
	d = blend(d, limb(q, vec3(0.50, 0.68, -0.05), vec3(0.80, 0.90, 0.04), 0.044, 0.008), 0.04);
	d = blend(d, limb(q, vec3(0.55, 0.88, -0.03), vec3(0.36, 1.00, 0.08), 0.034, 0.007), 0.03);
	return d;
}

float get_leaf(vec3 h, vec3 place, float turn, float size) {
	vec3 l = turn_x(turn_z(h - place, turn), -0.25) / size;
	l.z += abs(l.x) * -0.40 + l.y * l.y * 0.30;
	float outline = length(vec2(abs(l.x) + 0.62, l.y)) - 1.15;
	return max(outline, abs(l.z) - 0.05) * size * 0.65;
}

vec2 map(vec3 p) {
	vec3 h = to_head(p);
	vec3 q = mirror(h);
	vec2 found = get_soft_head(h, 0.46);
	float brow = limb(q, vec3(0.055, 0.082, 0.362), vec3(0.215, 0.115, 0.275), 0.014, 0.007);
	found = nearer(found, vec2(brow, HAIR));
	found = nearer(found, vec2(get_long_hair(h), HAIR));
	found = nearer(found, vec2(get_antler(h) * 0.9, ANTLER));
	float around = atan(h.x, h.z + 0.08);
	float crown = length(vec2(length((h.xz + vec2(0.0, 0.08)) * vec2(1.12, 0.96)) - 0.405, h.y - 0.225 - h.z * 0.04 + 0.014 * sin(around * 9.0))) - 0.030;
	found = nearer(found, vec2(crown * 0.8, VINE));
	found = nearer(found, vec2(get_leaf(h, vec3(-0.12, 0.28, 0.375), 1.0, 0.150), LEAF));
	found = nearer(found, vec2(get_leaf(h, vec3(0.12, 0.28, 0.375), -1.0, 0.150), LEAF));
	found = nearer(found, vec2(get_leaf(h, vec3(-0.27, 0.26, 0.27), 1.5, 0.160), LEAF));
	found = nearer(found, vec2(get_leaf(h, vec3(0.27, 0.26, 0.27), -1.5, 0.160), LEAF));
	found = nearer(found, vec2(get_leaf(h, vec3(-0.17, 0.20, 0.36), 2.0, 0.125), LEAF));
	found = nearer(found, vec2(get_leaf(h, vec3(0.18, 0.20, 0.36), -2.0, 0.125), LEAF));
	found = nearer(found, vec2(jewel(h - vec3(0.0, 0.255, 0.42), vec3(0.052, 0.075, 0.045)), GEM));
	found.x *= 0.92;
	vec3 b = p - vec3(0.0, -0.98, -0.10);
	found = nearer(found, vec2(get_shoulders(b, vec3(0.76, 0.46, 0.42)), ROBE));
	float fur = length(vec2(length(b.xz * vec2(0.80, 1.1)) - 0.40, (b.y - 0.36 + b.z * 0.25) * 0.8)) - 0.135;
	if (fur < 0.12) {
		fur += (get_comb(p - vec3(0.0, -0.35, 0.0), 14.0, 0.0) * 0.5 + get_comb(p - vec3(0.0, -0.35, 0.0), 36.0, 4.0) * 0.5 - 0.5) * 0.10;
	}
	return nearer(found, vec2(fur * 0.55, FUR));
}

float relief(vec3 p, float part) {
	vec3 h = to_head(p);
	if (part == SKIN) {
		return get_skin_relief(h, 0.0);
	}
	if (part == HAIR) {
		return get_strands(h, 80.0, 3.0) * 0.014;
	}
	if (part == FUR) {
		return get_comb(p - vec3(0.0, -0.35, 0.0), 90.0, 2.0) * 0.014;
	}
	if (part == ANTLER || part == VINE) {
		return cloud(h * vec3(22.0, 8.0, 22.0)) * 0.016;
	}
	return part == GEM ? 0.0 : get_cloth_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 h = to_head(p);
	if (part == SKIN || part == LIPS) {
		Look look = get_soft_skin(h, vec3(0.50, 0.315, 0.215));
		float stripes = smoothstep(0.013, 0.007, abs(abs(h.x) - 0.120 - (h.y + 0.12) * 0.10)) + smoothstep(0.011, 0.006, abs(abs(h.x) - 0.168 - (h.y + 0.12) * 0.12));
		stripes *= step(-0.21, h.y) * step(h.y, -0.055);
		stripes = max(stripes, smoothstep(0.015, 0.008, abs(h.x)) * step(-0.44, h.y) * step(h.y, -0.33));
		look.color = mix(look.color, vec3(0.035, 0.13, 0.045), clamp(stripes, 0.0, 1.0) * 0.85);
		if (part == LIPS) {
			look.color *= vec3(0.80, 0.50, 0.50);
		}
		return look;
	}
	if (part == EYE) {
		return get_eye(h, vec3(0.16, 0.44, 0.12), vec2(0.0));
	}
	if (part == HAIR) {
		return get_hair(vec3(0.115, 0.050, 0.022), vec3(0.46, 0.255, 0.115), h, 3.0);
	}
	if (part == ANTLER) {
		return get_bone(h, edge);
	}
	if (part == LEAF) {
		Look look = matte(mix(vec3(0.045, 0.17, 0.030), vec3(0.17, 0.38, 0.065), cloud(p * 11.0)), 0.5);
		look.skin = 0.4;
		return look;
	}
	if (part == GEM) {
		return get_gem(vec3(0.95, 0.50, 0.05), p, n, 0.9);
	}
	if (part == VINE) {
		return matte(vec3(0.15, 0.095, 0.05) * mix(0.5, 1.4, cloud(h * 16.0)), 0.7);
	}
	if (part == FUR) {
		float strand = get_comb(p - vec3(0.0, -0.35, 0.0), 80.0, 2.0);
		Look look = matte(mix(vec3(0.10, 0.065, 0.040), vec3(0.50, 0.37, 0.25), strand), 0.7);
		look.fuzz = 0.8;
		return look;
	}
	return get_cloth(vec3(0.040, 0.175, 0.045), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
