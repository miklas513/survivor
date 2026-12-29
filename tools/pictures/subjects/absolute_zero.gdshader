shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"
#include "../halo.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 1.0);
const float FALLOFF = 0.0;
const float ICE = 1.0;
const float HALO = 2.0;
const float SIXTH = 1.04719755;

float get_star(vec3 p, float turn, float reach, float width) {
	vec3 f = turn_z(p, turn);
	vec3 s = turn_z(f, floor(atan(f.x, f.y) / SIXTH + 0.5) * SIXTH);
	return get_shard(s - vec3(0.0, 0.20, 0.0), reach, 0.30, width);
}

vec2 map(vec3 p) {
	vec3 q = p - vec3(0.0, 0.0, 0.10);
	float d = get_star(q, 0.0, 0.76, 0.150);
	d = min(d, get_star(q + vec3(0.0, 0.0, 0.06), SIXTH * 0.5, 0.42, 0.115));
	d = min(d, jewel(q - vec3(0.0, 0.0, 0.10), vec3(0.24, 0.24, 0.20)));
	return nearer(vec2(d * 0.8, ICE), vec2(get_halo(turn_z(p, 0.2618) + vec3(0.0, 0.0, 0.22), 0.68), HALO));
}

float relief(vec3 p, float part) {
	return part == ICE ? cloud(p * 7.0) * 0.012 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == HALO) {
		return get_halo_look(p, edge);
	}
	Look look = get_crystal(vec3(0.04, 0.30, 0.82), p, n, edge);
	look.color = mix(look.color, vec3(0.68, 0.84, 0.92), smoothstep(0.54, 0.66, cloud(p * 5.0 + 8.0)) * 0.6);
	look.glow += vec3(0.35, 0.80, 1.20) * smoothstep(0.34, 0.0, length(p.xy)) * 0.7;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
