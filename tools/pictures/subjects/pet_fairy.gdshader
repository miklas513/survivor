shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.10, 0.75);
const float FALLOFF = 0.0;
const float SKIN = 1.0;
const float EYE = 2.0;
const float WING = 3.0;
const float VEIN = 4.0;
const float LAMP = 5.0;
const float BARK = 6.0;
const float HAIR = 7.0;

vec3 to_fairy(vec3 p) {
	return turn_y(p - vec3(0.0, 0.0, 0.0), 0.16);
}

float get_wing_shape(vec2 w, float lobe) {
	float along = clamp(w.x, 0.0, 1.0);
	float half_width = lobe * pow(along, 0.62) * sqrt(max(1.0 - along, 0.0)) * 1.55;
	half_width += 0.020 * sin(along * 38.0) * along + 0.014 * sin(along * 77.0 + 2.0) * along;
	return max(abs(w.y) - half_width, max(-w.x, w.x - 1.0));
}

vec3 get_wing(vec3 f, float turn, float size, float lobe) {
	vec3 q = mirror(f) - vec3(0.045, 0.02, -0.10);
	q = turn_y(q, -0.30);
	q = turn_z(q, -turn) / size;
	q.z += q.y * q.y * 0.35 - q.x * 0.08;
	float shape = get_wing_shape(q.xy, lobe);
	float veins = 10.0;
	for (int i = 0; i < 5; i++) {
		float lane = (float(i) - 2.0) * 0.42;
		veins = min(veins, abs(q.y - lane * lobe * 1.4 * pow(clamp(q.x, 0.0, 1.0), 0.8)));
	}
	float hole = length((q.xy - vec2(0.72, 0.05)) * vec2(1.0, 1.3)) - 0.055;
	shape = max(shape, -hole);
	float thickness = 0.008 + 0.012 * smoothstep(0.016, 0.004, min(veins, abs(shape)));
	return vec3(max(shape, abs(q.z) - thickness) * size * 0.55, veins, shape);
}

vec2 map(vec3 p) {
	vec3 f = to_fairy(p);
	vec3 q = mirror(f);
	vec3 h = turn_x(turn_z(f - vec3(0.0, 0.33, 0.10), 0.10), -0.10);
	vec3 qh = mirror(h);
	float head = egg(h - vec3(0.0, 0.05, -0.02), vec3(0.150, 0.165, 0.165));
	head = blend(head, egg(h - vec3(0.0, -0.10, 0.05), vec3(0.075, 0.095, 0.085)), 0.09);
	head = blend(head, limb(h, vec3(0.0, 0.0, 0.135), vec3(0.0, -0.065, 0.150), 0.012, 0.015), 0.03);
	head = carve(head, -egg(turn_z(qh - vec3(0.070, -0.005, 0.150), 0.45), vec3(0.048, 0.028, 0.050)), 0.02);
	float mouth = max(abs(h.y + 0.128) - 0.003, abs(h.x) - 0.026);
	head = carve(head, -max(mouth, -h.z), 0.008);
	float torso = blend(egg(f - vec3(0.0, 0.03, 0.0), vec3(0.105, 0.135, 0.075)), limb(f, vec3(0.0, 0.10, 0.0), vec3(0.0, 0.24, 0.05), 0.034, 0.032), 0.05);
	torso = blend(torso, limb(q, vec3(0.0, 0.115, 0.0), vec3(0.115, 0.100, 0.0), 0.030, 0.034), 0.04);
	torso = blend(torso, limb(q, vec3(0.115, 0.100, 0.0), vec3(0.185, -0.085, 0.07), 0.027, 0.020), 0.02);
	torso = blend(torso, limb(q, vec3(0.185, -0.085, 0.07), vec3(0.085, -0.180, 0.24), 0.020, 0.015), 0.015);
	for (int i = 0; i < 3; i++) {
		float spread = float(i) * 0.03;
		torso = blend(torso, limb(q, vec3(0.085, -0.180, 0.24), vec3(0.055 - spread * 0.2, -0.150 - spread * 2.0, 0.335), 0.011, 0.006), 0.008);
	}
	vec2 found = vec2(min(head, torso), SKIN);
	found = nearer(found, vec2(egg(turn_z(qh - vec3(0.068, -0.006, 0.118), 0.45), vec3(0.042, 0.022, 0.038)), EYE));
	vec2 feeler = bow(qh, vec3(0.045, 0.19, 0.06), vec3(0.09, 0.42, 0.08), vec3(0.25, 0.40, 0.12));
	found = nearer(found, vec2(min(feeler.x - 0.009, ball(qh - vec3(0.25, 0.40, 0.12), 0.024)), BARK));
	float hair = egg(h - vec3(0.0, 0.085, -0.055), vec3(0.170, 0.160, 0.170));
	hair = blend(hair, limb(qh, vec3(0.135, 0.03, -0.03), vec3(0.175, -0.42, -0.04), 0.050, 0.010), 0.03);
	hair = max(hair, -egg(h - vec3(0.0, -0.03, 0.20), vec3(0.125, 0.155, 0.19)));
	found = nearer(found, vec2((hair + get_strands(h, 60.0, 1.0) * 0.022 - 0.008) * 0.6, HAIR));
	float skirt = limb(f, vec3(0.0, -0.06, 0.0), vec3(0.0, -0.52, -0.06), 0.085, 0.155);
	float around = atan(f.x, f.z);
	skirt = max(skirt + 0.020 * sin(around * 9.0 + f.y * 5.0), -f.y - 0.46 - 0.10 * sin(around * 6.0 + 1.0) - 0.04 * sin(around * 17.0));
	found = nearer(found, vec2(skirt * 0.6, BARK));
	found = nearer(found, vec2(ball(f - vec3(0.0, -0.205, 0.300), 0.082), LAMP));
	vec3 wing = get_wing(f, 0.62, 0.86, 0.36);
	found = nearer(found, vec2(wing.x, min(wing.y, abs(wing.z)) < 0.012 ? VEIN : WING));
	wing = get_wing(f, -0.42, 0.62, 0.38);
	return nearer(found, vec2(wing.x, min(wing.y, abs(wing.z)) < 0.014 ? VEIN : WING));
}

float relief(vec3 p, float part) {
	if (part == HAIR || part == BARK) {
		return get_strands(p, 70.0, 1.0) * 0.012;
	}
	return part == WING ? cloud(p * 14.0) * 0.006 : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 f = to_fairy(p);
	float near_light = 1.0 / (1.0 + 26.0 * dot(f - vec3(0.0, -0.205, 0.30), f - vec3(0.0, -0.205, 0.30)));
	vec3 lamp = vec3(0.62, 0.95, 0.20);
	if (part == LAMP) {
		Look look = matte(lamp, 0.3);
		look.glow = mix(vec3(0.75, 1.10, 0.18), vec3(1.7, 1.9, 0.75), pow(max(n.z, 0.0), 2.0));
		return look;
	}
	if (part == EYE) {
		Look look = matte(vec3(0.004), 0.06);
		look.gem = 0.4;
		look.glow = lamp * smoothstep(0.010, 0.004, length(vec2(abs(f.x) - 0.060, f.y - 0.325))) * 0.6;
		return look;
	}
	Look look;
	if (part == WING || part == VEIN) {
		float far = length(f.xy);
		vec3 film = mix(vec3(0.20, 0.30, 0.14), vec3(0.07, 0.24, 0.30), smoothstep(0.1, 0.8, far)) * mix(0.55, 1.2, cloud(p * 8.0));
		float spots = smoothstep(0.62, 0.70, grain(p * 13.0));
		film = mix(film, vec3(0.62, 0.62, 0.42), spots * 0.5);
		look = matte(part == VEIN ? vec3(0.060, 0.070, 0.055) : film, 0.28);
		look.skin = 0.8;
		look.gem = 0.25;
		look.glow = part == VEIN ? vec3(0.0) : film * (0.35 + lamp * near_light * 0.9);
		return look;
	}
	if (part == HAIR) {
		look = get_hair(vec3(0.12, 0.030, 0.012), vec3(0.50, 0.17, 0.05), p, 1.0);
	} else if (part == BARK) {
		look = matte(mix(vec3(0.050, 0.085, 0.035), vec3(0.19, 0.25, 0.09), get_strands(p, 50.0, 1.0)), 0.7);
	} else {
		look = matte(vec3(0.30, 0.31, 0.25) * mix(0.75, 1.1, cloud(p * 14.0)), 0.4);
		look.skin = 0.7;
	}
	float facing = max(dot(n, normalize(to_fairy(vec3(0.0, -0.205, 0.30)) - f)), 0.0);
	look.glow = look.color * lamp * near_light * (0.25 + facing) * 2.4;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
