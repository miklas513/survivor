shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../hand.gdshaderinc"

const vec3 FRAME = vec3(-0.06, 0.10, 0.98);
const float FALLOFF = 0.0;
const float SCALES = 1.0;
const float BRONZE = 2.0;
const float CLAW = 3.0;
const float EYE = 4.0;
const float LID = 5.0;

vec3 to_glove(vec3 p) {
	return turn_z(turn_y(p - vec3(0.02, -0.06, 0.0), 0.30), 0.14);
}

vec2 get_scale(vec3 g) {
	vec2 at = vec2(g.x * 1.0 + g.z * 0.6, g.y) * 17.0;
	float row = floor(at.y);
	at.x += mod(row, 2.0) * 0.5;
	vec2 cell = vec2(fract(at.x) - 0.5, fract(at.y));
	float shield = clamp(1.0 - length(vec2(cell.x * 1.5, cell.y - 0.62)) * 1.25, 0.0, 1.0);
	return vec2(shield, hash13(vec3(floor(at.x), row, 3.0)));
}

vec2 map(vec3 p) {
	vec3 g = to_glove(p);
	vec2 found = vec2(get_hand(g), SCALES);
	for (int i = 0; i < 5; i++) {
		Finger finger = FINGERS[i];
		vec3 start = get_upper_joint(finger);
		vec3 way = normalize(finger.lean);
		vec2 claw = bow(g, start, start + way * 0.24 + vec3(0.0, 0.0, 0.16), start + way * 0.40 + vec3(-0.09, 0.0, 0.10));
		found = nearer(found, vec2((claw.x - mix(finger.thickness * 0.98, 0.004, claw.y)) * 0.8, CLAW));
	}
	vec3 e = turn_z(g - vec3(0.0, 0.02, 0.10), 0.2);
	found.x = blend(found.x, egg(e, vec3(0.175, 0.125, 0.07)), 0.05);
	float gap = max(abs(e.y) - 0.066 * (1.0 - pow(clamp(abs(e.x) / 0.13, 0.0, 1.0), 2.0)), -e.z);
	found.x = carve(found.x, -gap, 0.02);
	found = nearer(found, vec2(egg(e, vec3(0.135, 0.095, 0.060)), EYE));
	found = nearer(found, vec2(get_cuff(g, -0.64, 0.28, 0.018), SCALES));
	found = nearer(found, vec2(min(get_cuff(g, -0.885, 0.048, 0.036), get_cuff(g, -0.40, 0.040, 0.034)), BRONZE));
	return found;
}

float relief(vec3 p, float part) {
	if (part == SCALES) {
		return get_scale(to_glove(p)).x * -0.022 + grain(p * 60.0) * 0.002;
	}
	return part == BRONZE ? get_metal_relief(p) : 0.0;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 g = to_glove(p);
	if (part == EYE) {
		vec3 e = turn_z(g - vec3(0.0, 0.02, 0.10), 0.2);
		float slit = smoothstep(0.010, 0.018, abs(e.x) + abs(e.y) * 0.16);
		vec3 color = mix(vec3(0.95, 0.72, 0.06), vec3(0.45, 0.22, 0.01), smoothstep(0.02, 0.11, length(e.xy)));
		Look look = matte(color * slit, 0.1);
		look.gem = 0.6;
		look.glow = color * slit * 0.45;
		return look;
	}
	if (part == CLAW) {
		Look look = matte(mix(vec3(0.12, 0.10, 0.04), vec3(0.72, 0.70, 0.38), smoothstep(0.42, 0.85, g.y + abs(g.x) * 0.6) * mix(0.7, 1.1, cloud(p * 12.0))), 0.25);
		look.skin = 0.3;
		return look;
	}
	if (part == BRONZE) {
		return aged_metal(vec3(0.46, 0.33, 0.15), p, edge);
	}
	vec2 shield = get_scale(g);
	vec3 color = mix(vec3(0.018, 0.055, 0.030), vec3(0.095, 0.235, 0.080), shield.x * 1.1) * mix(0.7, 1.4, shield.y);
	Look look = matte(color, 0.32);
	look.gem = 0.15;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
