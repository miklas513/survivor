shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.86);
const float FALLOFF = 0.0;
const float ICE = 1.0;

float get_flying_shard(vec3 p, vec3 at, float roll, float size) {
	vec3 s = turn_y(turn_z(p - at, 0.7854 + roll), 0.35) / size;
	return get_shard(s, 0.86, 0.50, 0.200) * size;
}

vec2 map(vec3 p) {
	float d = get_flying_shard(p, vec3(-0.08, -0.08, 0.12), 0.0, 1.06);
	d = min(d, get_flying_shard(p, vec3(-0.48, 0.38, -0.10), 0.12, 0.56));
	d = min(d, get_flying_shard(p, vec3(0.42, -0.50, -0.05), -0.12, 0.56));
	d = min(d, get_flying_shard(p, vec3(-0.62, -0.10, 0.05), 0.05, 0.26));
	d = min(d, get_flying_shard(p, vec3(0.02, -0.74, 0.05), -0.05, 0.24));
	return vec2(d, ICE);
}

float relief(vec3 p, float part) {
	return cloud(p * 7.0) * 0.012;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	Look look = get_crystal(vec3(0.022, 0.17, 0.62), p, n, edge);
	look.color = mix(look.color, vec3(0.55, 0.74, 0.86), smoothstep(0.54, 0.66, cloud(p * 5.0 + 8.0)) * 0.6);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
