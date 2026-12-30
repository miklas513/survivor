shader_type spatial;

#include "hero_light.gdshaderinc"

uniform sampler2D sheet : repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform bool is_toxic = false;
uniform float sheet_size = 5.0;
uniform vec3 deep_color : source_color = vec3(0.15, 0.10, 0.06);
uniform vec3 pale_color : source_color = vec3(0.46, 0.33, 0.20);
uniform vec3 crust_color : source_color = vec3(0.42, 0.34, 0.23);
uniform vec3 glow_color : source_color = vec3(0.60, 0.85, 0.14);
uniform float glow = 0.0;
uniform float hero_glow = 1.2;
uniform vec3 sky_color : source_color = vec3(0.60, 0.64, 0.42);

const float POOL_RADIUS = 2.0;
const float SAFE_SHORE = 1.0;
const float MAX_BULGE = 0.10;
const float RIM_WIDTH = 0.075;
const float BUBBLE_CELLS = 1.9;

varying vec3 place;
varying vec2 inside;

float get_chance(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

vec3 get_bubble(vec2 spot, float cells, float speed) {
	vec2 cell = floor(spot * cells);
	float chance = get_chance(cell);
	float age = fract(TIME * speed * (0.6 + chance) + chance * 7.0);
	vec2 middle = vec2(0.3) + 0.4 * vec2(get_chance(cell + 5.0), get_chance(cell + 9.0));
	vec2 off = fract(spot * cells) - middle;
	float size = mix(0.08, 0.28, chance) * smoothstep(0.0, 0.75, age);
	float away = length(off) / max(size, 0.001);
	float alive = step(age, 0.86) * step(get_chance(cell + 21.0), 0.55);
	float dome = sqrt(clamp(1.0 - away * away, 0.0, 1.0)) * alive;
	float ring = smoothstep(0.30, 0.0, abs(away - mix(1.0, 1.9, clamp((age - 0.86) / 0.14, 0.0, 1.0)))) * (alive + (1.0 - alive) * step(0.86, age) * (1.0 - age) * 7.0 * step(get_chance(cell + 21.0), 0.55));
	return vec3(off / max(size, 0.001) * step(away, 1.0) * alive, max(dome * 0.55, ring));
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	inside = VERTEX.xz / POOL_RADIUS;
}

void fragment() {
	float away = length(inside);
	float around = atan(inside.y, inside.x) / TAU;
	float bulge = (texture(noise, vec2(around * 2.0, 0.31)).r - 0.30) * 0.20 + (texture(noise, place.xz / 4.5).r - 0.35) * 0.08;
	float shore = SAFE_SHORE + clamp(bulge, 0.0, MAX_BULGE);
	float outer = shore + RIM_WIDTH;
	float crumbs = texture(sheet, place.xz / (sheet_size * 0.3)).g;
	if (away > outer - (1.0 - crumbs) * 0.035) {
		discard;
	}
	vec2 out_way = inside / max(away, 0.001);
	float bank = smoothstep(shore - 0.012, shore + 0.020, away);
	vec2 creep = is_toxic ? vec2(TIME * 0.030, TIME * -0.021) : vec2(0.0);
	vec2 spot = place.xz / sheet_size + creep;
	vec4 look = texture(sheet, spot);
	float right = texture(sheet, spot + vec2(0.006, 0.0)).g;
	float down = texture(sheet, spot + vec2(0.0, 0.006)).g;
	vec2 slope = vec2(look.g - right, look.g - down) * 3.4;
	vec3 bubble = get_bubble(place.xz, is_toxic ? BUBBLE_CELLS : 1.1, is_toxic ? 0.55 : 0.16);
	float undercut = smoothstep(shore - 0.07, shore, away) * (1.0 - bank);
	vec3 color;
	float wet;
	float light = 0.0;
	if (is_toxic) {
		vec4 second = texture(sheet, place.xz / (sheet_size * 1.7) - creep * 1.6 + 0.3);
		float scum = clamp(max(look.b, second.b * 0.75), 0.0, 1.0);
		float swirl = smoothstep(0.30, 0.75, look.a * 0.6 + second.a * 0.5);
		float depth = smoothstep(shore, shore * 0.35, away);
		float clumps = look.a * 0.6 + second.a * 0.6 + scum * 0.14 + (1.0 - depth) * 0.10;
		float crusted = smoothstep(0.64, 0.88, clumps) * mix(0.55, 1.0, look.r);
		color = deep_color * mix(1.35, 0.35, depth) * (0.65 + swirl * 0.9);
		color = mix(color, pale_color * (0.45 + look.r * 0.8), crusted * 0.65);
		float rim = smoothstep(shore - 0.075, shore - 0.015, away) * (1.0 - bank);
		rim *= 0.35 + 0.65 * smoothstep(0.42, 0.62, texture(noise, vec2(around * 3.0, 0.77)).r);
		float boiling = smoothstep(0.58, 0.75, second.a) * swirl * (1.0 - crusted);
		light = glow * clamp(rim + bubble.z * 0.8 + boiling * 0.10, 0.0, 1.0) * (1.0 - bank);
		color = mix(color, glow_color, clamp(light, 0.0, 1.0) * 0.75);
		slope = slope * mix(0.15, 0.9, crusted) + bubble.xy * 0.8;
		wet = mix(0.90, 0.35, crusted);
	} else {
		float rings = 0.5 + 0.5 * sin((away * 9.0 + look.a * 3.0 - TIME * 0.10) * TAU * 0.5);
		color = mix(deep_color, pale_color, clamp(look.r * 0.95 + rings * 0.14 - 0.05 + bubble.z * 0.25, 0.0, 1.0));
		color *= mix(1.0, 0.55, undercut);
		slope += bubble.xy * 0.6 + out_way * (rings - 0.5) * 0.16;
		wet = smoothstep(0.70, 0.25, look.g) * 0.95;
	}
	float crest = smoothstep(shore, shore + 0.035, away) * smoothstep(outer, outer - 0.05, away);
	vec3 crust = crust_color * mix(0.35, 1.15, crest) * mix(0.55, 1.25, crumbs);
	color = mix(color, crust, bank);
	slope = mix(slope, slope * 0.8 + out_way * mix(-0.9, 0.9, smoothstep(shore, outer, away)), bank);
	wet *= 1.0 - bank;
	vec3 normal = normalize(mat3(VIEW_MATRIX) * normalize(vec3(slope.x, 1.2, slope.y)));
	float mirrored = pow(1.0 - clamp(dot(normal, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = color * (1.0 - light * 0.4);
	EMISSION = color * light + sky_color * mirrored * wet * (is_toxic ? 0.5 : 0.22) + color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow * (1.0 - light);
	NORMAL = normal;
	ROUGHNESS = mix(0.95, 0.30, wet);
	SPECULAR = mix(0.15, 0.6, wet);
}
