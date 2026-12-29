shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heads.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.17, 0.80);
const float FALLOFF = 0.4;
const float HAIR = 1.0;
const float ICE = 2.0;
const float FUR = 3.0;
const float ROBE = 4.0;
const float SILVER = 5.0;

vec3 to_head(vec3 p) {
	return turn_x(turn_y(p - vec3(0.0, -0.02, 0.10), -0.36), -0.04) / 0.92;
}

float get_spire(vec3 h, float turn, float height, float width) {
	vec3 s = turn_y(h - vec3(0.0, 0.0, -0.08), -turn);
	s -= vec3(0.0, 0.25, 0.385);
	s = turn_x(s, 0.20);
	float hex = max(abs(s.x) * 0.866 + abs(s.z) * 0.9, abs(s.z) * 1.6);
	float taper = width * (1.0 - clamp(s.y / height, 0.0, 1.0));
	return max(hex - taper, max(-s.y, s.y - height)) * 0.62;
}

vec2 map(vec3 p) {
	vec3 h = to_head(p);
	vec3 q = mirror(h);
	vec2 found = get_soft_head(h, 0.46);
	float brow = limb(q, vec3(0.050, 0.070, 0.365), vec3(0.220, 0.130, 0.275), 0.014, 0.006);
	found = nearer(found, vec2(brow, HAIR));
	found = nearer(found, vec2(get_long_hair(h), HAIR));
	float spires = get_spire(h, 0.0, 0.70, 0.105);
	spires = min(spires, min(get_spire(h, 0.42, 0.52, 0.085), get_spire(h, -0.42, 0.52, 0.085)));
	spires = min(spires, min(get_spire(h, 0.86, 0.62, 0.095), get_spire(h, -0.86, 0.62, 0.095)));
	spires = min(spires, min(get_spire(h, 1.36, 0.44, 0.085), get_spire(h, -1.36, 0.44, 0.085)));
	found = nearer(found, vec2(spires, ICE));
	float ring = max(abs(length((h.xz + vec2(0.0, 0.08)) * vec2(1.10, 0.97)) - 0.405) - 0.026, abs(h.y - 0.225 - h.z * 0.03) - 0.040);
	found = nearer(found, vec2(ring * 0.8, SILVER));
	found = nearer(found, vec2(jewel(h - vec3(0.0, 0.215, 0.375), vec3(0.055, 0.095, 0.045)), ICE));
	found.x *= 0.92;
	vec3 b = p - vec3(0.0, -0.98, -0.10);
	found = nearer(found, vec2(get_shoulders(b, vec3(0.78, 0.48, 0.42)), ROBE));
	float fur = length(vec2(length(b.xz * vec2(0.74, 1.05)) - 0.44, (b.y - 0.27 + b.z * 0.30) * 0.75)) - 0.140;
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
		return get_strands(h, 80.0, 6.0) * 0.012;
	}
	if (part == FUR) {
		return get_comb(p - vec3(0.0, -0.35, 0.0), 90.0, 2.0) * 0.014;
	}
	if (part == ICE) {
		return cloud(h * vec3(9.0, 3.0, 9.0)) * 0.006;
	}
	return part == SILVER ? get_metal_relief(p) : get_cloth_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 h = to_head(p);
	if (part == SKIN || part == LIPS) {
		Look look = get_soft_skin(h, vec3(0.42, 0.45, 0.56));
		look.color = mix(look.color, vec3(dot(look.color, vec3(0.33))) * vec3(0.86, 0.98, 1.22), 0.75);
		look.skin = 0.5;
		float lids = smoothstep(0.095, 0.05, length((mirror(h).xy - vec2(0.150, 0.012)) * vec2(0.8, 1.5)));
		look.color = mix(look.color, vec3(0.030, 0.060, 0.14), lids * 0.75);
		if (part == LIPS) {
			look.color = vec3(0.085, 0.085, 0.20);
		}
		return look;
	}
	if (part == EYE) {
		Look look = get_eye(h, vec3(0.30, 0.80, 1.0), vec2(0.0));
		look.glow += look.color * vec3(0.3, 0.8, 1.0) * 0.7;
		return look;
	}
	if (part == HAIR) {
		return get_hair(vec3(0.08, 0.15, 0.30), vec3(0.44, 0.60, 0.82), h, 6.0);
	}
	if (part == ICE) {
		Look look = get_gem(vec3(0.05, 0.40, 0.92), p, n, 0.80);
		look.glow += vec3(0.25, 0.42, 0.52) * edge * 0.5;
		return look;
	}
	if (part == FUR) {
		float strand = get_comb(p - vec3(0.0, -0.35, 0.0), 80.0, 2.0);
		Look look = matte(mix(vec3(0.15, 0.18, 0.25), vec3(0.66, 0.72, 0.82), strand), 0.7);
		look.fuzz = 0.8;
		return look;
	}
	if (part == SILVER) {
		return aged_metal(vec3(0.60, 0.65, 0.72), p, edge);
	}
	return get_cloth(vec3(0.025, 0.095, 0.34), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
