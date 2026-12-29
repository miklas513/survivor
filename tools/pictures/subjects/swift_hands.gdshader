shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../hand.gdshaderinc"
#include "../lightning.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.94);
const float FALLOFF = 0.0;
const float SKIN = 1.0;
const float WRAP = 2.0;
const float CLOTH = 3.0;
const float BOLT = 4.0;

vec3 to_hand(vec3 p) {
	return turn_y(turn_z(p - vec3(0.14, 0.10, 0.0), -0.14), -0.30);
}

float get_bolts(vec3 p) {
	vec3 b = p - vec3(0.0, 0.0, 0.10);
	float d = get_segment(b, vec2(-0.50, 0.84), vec2(-0.70, 0.42), 0.050, 0.085);
	d = min(d, get_segment(b, vec2(-0.70, 0.42), vec2(-0.50, 0.38), 0.085, 0.070));
	d = min(d, get_segment(b, vec2(-0.50, 0.38), vec2(-0.80, -0.16), 0.070, 0.004));
	d = min(d, get_segment(b, vec2(0.68, 0.14), vec2(0.58, -0.12), 0.030, 0.052));
	d = min(d, get_segment(b, vec2(0.58, -0.12), vec2(0.70, -0.16), 0.052, 0.044));
	return min(d, get_segment(b, vec2(0.70, -0.16), vec2(0.54, -0.54), 0.044, 0.003)) * 0.72;
}

vec2 map(vec3 p) {
	vec3 g = to_hand(p);
	float hand = blend(get_hand(g), limb(g, vec3(0.0, -0.40, 0.0), vec3(0.0, -0.95, 0.0), 0.165, 0.185), 0.08);
	vec2 found = vec2(hand, SKIN);
	float band = abs(fract((g.y + g.x * 0.35) * 8.0) - 0.5) / 8.0 - 0.052;
	float wrap = max(abs(hand - 0.006) - 0.018, max(band, abs(g.y + 0.22) - 0.36));
	found = nearer(found, vec2(wrap * 0.8, WRAP));
	float cuff = max(abs(length(g.xz * vec2(1.0, 1.2)) - 0.23 - 0.05 * (-g.y - 0.7)) - 0.045, abs(g.y + 0.80) - 0.15);
	found = nearer(found, vec2(cuff * 0.8, CLOTH));
	return nearer(found, vec2(get_bolts(p), BOLT));
}

float relief(vec3 p, float part) {
	if (part == BOLT) {
		return 0.0;
	}
	return part == CLOTH ? get_cloth_relief(p) : get_leather_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == BOLT) {
		return get_lightning(vec3(0.80, 0.26, 0.01), vec3(1.6, 0.85, 0.12), vec3(0.8, 0.9, 0.5), get_bolts(vec3(p.xy, 0.10)));
	}
	if (part == CLOTH) {
		return get_cloth(vec3(0.16, 0.050, 0.24), p, edge);
	}
	if (part == WRAP) {
		return aged_leather(vec3(0.36, 0.25, 0.15), p, edge);
	}
	Look look = matte(vec3(0.50, 0.27, 0.17) * mix(0.75, 1.1, cloud(p * 5.0)), 0.5);
	look.skin = 1.0;
	look.glow = vec3(0.30, 0.13, 0.01) * exp(-max(get_bolts(p), 0.0) * 7.0);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
