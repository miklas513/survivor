shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../flame.gdshaderinc"
#include "../skull.gdshaderinc"
#include "../spirit.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.07, 0.94);
const float FALLOFF = 0.0;
const float IRON = 1.0;
const float SPIRIT = 2.0;
const float BRASS = 3.0;

vec3 to_lantern(vec3 p) {
	return turn_y(turn_x(p, -0.16), 0.55);
}

vec2 map(vec3 p) {
	vec3 l = to_lantern(p);
	vec3 q = vec3(abs(l.x), l.y, abs(l.z));
	float taper = 0.34 + 0.05 * (l.y + 0.1);
	float iron = block(q - vec3(taper, -0.12, taper), vec3(0.045, 0.46, 0.045), 0.015);
	iron = min(iron, block(l - vec3(0.0, -0.60, 0.0), vec3(0.42, 0.055, 0.42), 0.02));
	iron = min(iron, block(l - vec3(0.0, -0.69, 0.0), vec3(0.48, 0.045, 0.48), 0.02));
	iron = min(iron, block(l - vec3(0.0, 0.35, 0.0), vec3(0.45, 0.040, 0.45), 0.02));
	float roof = max((max(q.x, q.z) - 0.46 + (l.y - 0.38) * 1.25) * 0.62, max(0.36 - l.y, l.y - 0.66));
	iron = min(iron, roof);
	iron = min(iron, block(l - vec3(0.0, 0.67, 0.0), vec3(0.135, 0.035, 0.135), 0.015));
	float bar = min(length(vec2(q.x, q.z - taper)), length(vec2(q.z, q.x - taper))) - 0.020;
	iron = min(iron, max(bar, abs(l.y + 0.12) - 0.46));
	vec2 found = vec2(iron, IRON);
	found = nearer(found, vec2(hoop(turn_x(turn_y(p - vec3(0.0, 0.84, 0.0), -0.5), 1.5708), 0.110, 0.026), BRASS));
	found = nearer(found, vec2(ball(q - vec3(0.46, -0.60, 0.46), 0.055), BRASS));
	vec3 f = (p - vec3(0.0, -0.30, 0.0)) / 0.52;
	return nearer(found, vec2(get_spirit_flames(f) * 0.52, SPIRIT));
}

float relief(vec3 p, float part) {
	return part == SPIRIT ? cloud(p * vec3(16.0, 6.0, 12.0)) * 0.03 : get_metal_relief(p) * 1.5;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == SPIRIT) {
		Look look = get_spirit((p - vec3(0.0, -0.30, 0.0)) / 0.52, n);
		look.glow *= 1.6;
		return look;
	}
	Look look = aged_metal(part == BRASS ? vec3(0.72, 0.47, 0.18) : vec3(0.40, 0.37, 0.34), p, edge);
	vec3 to_light = vec3(0.0, -0.12, 0.0) - p;
	look.glow = vec3(0.02, 0.42, 0.28) * max(dot(n, normalize(to_light)), 0.0) * 0.9;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
