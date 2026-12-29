shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../heads.gdshaderinc"

const vec3 FRAME = vec3(0.02, 0.02, 0.74);
const float FALLOFF = 0.5;
const float HOOD = 1.0;
const float MASK = 2.0;
const float HAIR = 3.0;
const float STEEL = 4.0;
const float GRIP = 5.0;
const float BRASS = 6.0;

vec3 to_head(vec3 p) {
	return turn_x(turn_y(p - vec3(-0.04, 0.10, 0.05), 0.38), -0.10) / 0.92;
}

vec3 to_dagger(vec3 p) {
	return turn_z(turn_y(p - vec3(0.46, -0.32, 0.55), 0.35), 0.42);
}

vec2 get_dagger(vec3 s) {
	float up = clamp(s.y / 0.66, 0.0, 1.0);
	float width = 0.082 * (1.0 - pow(up, 3.0));
	float blade = max(abs(s.x) * 0.45 + abs(s.z) - width * 0.45, max(-s.y, s.y - 0.66));
	vec2 found = vec2(blade * 0.8, STEEL);
	vec2 guard = bow(s, vec3(-0.17, 0.05, 0.0), vec3(0.0, -0.06, 0.0), vec3(0.17, 0.05, 0.0));
	found = nearer(found, vec2(guard.x - 0.030, BRASS));
	float twist = 0.006 * sin(s.y * 90.0 + atan(s.x, s.z));
	found = nearer(found, vec2(limb(s, vec3(0.0, -0.04, 0.0), vec3(0.0, -0.30, 0.0), 0.036, 0.040) - twist, GRIP));
	return nearer(found, vec2(ball(s - vec3(0.0, -0.34, 0.0), 0.052), BRASS));
}

vec2 map(vec3 p) {
	vec3 h = to_head(p);
	vec2 found = get_soft_head(h, 0.38);
	float mask = found.x - 0.022 - 0.010 * sin(h.y * 38.0 + h.x * h.x * 60.0);
	mask = max(mask, h.y + 0.105 - 0.10 * smoothstep(0.12, 0.0, abs(h.x)) - abs(h.x) * 0.12);
	found = nearer(found, vec2(mask, MASK));
	vec3 lock = h - vec3(0.0, 0.0, 0.0);
	float hair = limb(lock, vec3(-0.03, 0.34, 0.30), vec3(-0.24, 0.02, 0.35), 0.065, 0.045);
	hair = min(hair, limb(lock, vec3(-0.24, 0.02, 0.35), vec3(-0.27, -0.42, 0.36), 0.045, 0.012));
	hair = min(hair, limb(lock, vec3(0.02, 0.34, 0.30), vec3(0.24, 0.10, 0.30), 0.060, 0.030));
	found = nearer(found, vec2((hair + get_strands(h, 40.0, 2.0) * 0.03) * 0.7, HAIR));
	found = nearer(found, vec2(get_hood(h, 0.10), HOOD));
	found.x *= 0.92;
	found = nearer(found, vec2(get_shoulders(p - vec3(0.0, -0.92, -0.10), vec3(0.80, 0.42, 0.42)), HOOD));
	return nearer(found, get_dagger(to_dagger(p)));
}

float relief(vec3 p, float part) {
	if (part == SKIN) {
		return get_skin_relief(to_head(p), 0.0);
	}
	if (part == HAIR) {
		return get_strands(to_head(p), 90.0, 2.0) * 0.012;
	}
	if (part == STEEL || part == BRASS) {
		return get_metal_relief(p);
	}
	return get_cloth_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 h = to_head(p);
	if (part == SKIN || part == LIPS) {
		return get_soft_skin(h, vec3(0.42, 0.265, 0.19));
	}
	if (part == EYE) {
		return get_eye(h, vec3(0.12, 0.42, 0.20), vec2(-0.006, 0.0));
	}
	if (part == HAIR) {
		return get_hair(vec3(0.10, 0.025, 0.010), vec3(0.50, 0.15, 0.05), h, 2.0);
	}
	if (part == MASK) {
		return get_cloth(vec3(0.045, 0.040, 0.045), p, edge);
	}
	if (part == STEEL) {
		return aged_metal(vec3(0.62, 0.65, 0.68), p, edge);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.60, 0.37, 0.14), p, edge);
	}
	if (part == GRIP) {
		return aged_leather(vec3(0.14, 0.065, 0.035), p, edge);
	}
	return get_cloth(vec3(0.019, 0.100, 0.052), p, edge);
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
