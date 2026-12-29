shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../shard.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.02, 0.92);
const float FALLOFF = 0.0;
const float STONE = 1.0;
const float CRYSTAL = 2.0;
const float BRASS = 3.0;

vec3 to_shrine(vec3 p) {
	return turn_y(turn_x(p, -0.20), 0.50);
}

vec2 map(vec3 p) {
	vec3 s = to_shrine(p);
	float rough = 0.022 * (cloud(s * 6.0) - 0.5) * 2.0;
	float stone = block(s - vec3(0.0, -0.80, 0.0), vec3(0.54, 0.085, 0.54), 0.03);
	stone = min(stone, block(s - vec3(0.0, -0.64, 0.0), vec3(0.42, 0.085, 0.42), 0.03));
	float up = clamp((s.y + 0.56) / 0.44, 0.0, 1.0);
	stone = min(stone, block(s - vec3(0.0, -0.34, 0.0), vec3(mix(0.28, 0.22, up), 0.24, mix(0.28, 0.22, up)), 0.02));
	stone = min(stone, block(s - vec3(0.0, -0.09, 0.0), vec3(0.34, 0.055, 0.34), 0.02));
	vec2 found = vec2((stone + rough) * 0.85, STONE);
	vec3 q = vec3(abs(s.x), s.y, abs(s.z));
	vec2 claw = bow(q, vec3(0.20, -0.04, 0.20), vec3(0.42, 0.14, 0.42), vec3(0.17, 0.32, 0.17));
	float brass = claw.x - mix(0.055, 0.008, claw.y);
	brass = min(brass, block(s - vec3(0.0, -0.02, 0.0), vec3(0.28, 0.030, 0.28), 0.01));
	found = nearer(found, vec2(brass * 0.9, BRASS));
	return nearer(found, vec2(get_shard(s - vec3(0.0, 0.42, 0.0), 0.52, 0.36, 0.260), CRYSTAL));
}

float relief(vec3 p, float part) {
	if (part == CRYSTAL) {
		return 0.0;
	}
	return part == STONE ? cloud(p * 10.0) * 0.035 : get_metal_relief(p);
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	if (part == CRYSTAL) {
		Look look = get_crystal(vec3(0.02, 0.56, 0.40), p, n, edge);
		look.glow = look.glow * 1.3 + vec3(0.01, 0.16, 0.11);
		return look;
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.82, 0.53, 0.18), p, edge);
	}
	Look look = matte(mix(vec3(0.10, 0.10, 0.115), vec3(0.38, 0.37, 0.38), smoothstep(0.30, 0.66, cloud(p * 4.0))), 0.85);
	look.color += edge * 0.10;
	look.glow = vec3(0.02, 0.32, 0.22) * exp(-length(p - vec3(0.0, 0.35, 0.0)) * 3.2) * 1.4;
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
