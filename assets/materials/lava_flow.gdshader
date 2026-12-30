shader_type spatial;

#include "hero_light.gdshaderinc"

uniform sampler2D sheet : repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float sheet_size = 4.4;
uniform float flow_speed = 0.24;
uniform float heat_strength = 1.15;
uniform vec3 crust_color : source_color = vec3(0.10, 0.085, 0.085);
uniform vec3 deep_heat : source_color = vec3(0.80, 0.20, 0.015);
uniform vec3 bright_heat : source_color = vec3(1.0, 0.60, 0.08);
uniform vec3 white_heat : source_color = vec3(1.0, 0.90, 0.48);
uniform float hero_glow = 1.2;

const float LAVA_HALF_WIDTH = 1.24;
const float MAX_BULGE = 0.16;
const float BANK_WIDTH = 0.42;

varying vec3 place;
varying vec2 along;

vec3 get_heat_color(float heat) {
	vec3 color = mix(vec3(0.0), deep_heat, smoothstep(0.12, 0.46, heat));
	color = mix(color, bright_heat, smoothstep(0.35, 0.75, heat));
	return mix(color, white_heat, smoothstep(0.78, 1.0, heat));
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	along = VERTEX.xz;
}

void fragment() {
	float away = abs(along.y);
	float bulge = (texture(noise, place.xz / 9.0).r - 0.32) * 0.42 + (texture(noise, place.xz / 3.1).r - 0.4) * 0.12;
	float shore = LAVA_HALF_WIDTH + clamp(bulge, 0.0, MAX_BULGE);
	float crumbs = texture(sheet, place.xz / 1.5).g;
	float outer = shore + BANK_WIDTH * (0.45 + 0.55 * texture(noise, place.zx / 2.3 + 0.4).r) - (1.0 - crumbs) * 0.12;
	if (away > outer) {
		discard;
	}
	float bank = smoothstep(shore - 0.015, shore + 0.025, away);
	vec2 start = MODEL_MATRIX[3].xz * 0.37;
	vec2 spot = (along + start - vec2(TIME * flow_speed, 0.0)) / sheet_size;
	vec2 fast = (along + start - vec2(TIME * flow_speed * 1.7, 0.0)) / (sheet_size * 1.9) + 0.4;
	vec4 plates = texture(sheet, spot);
	vec4 under = texture(sheet, fast);
	float right = texture(sheet, spot + vec2(0.005, 0.0)).g;
	float down = texture(sheet, spot + vec2(0.0, 0.005)).g;
	vec2 slope = vec2(plates.g - right, plates.g - down) * 3.2;
	float middle = smoothstep(shore, shore * 0.25, away);
	float open = smoothstep(0.46, 0.60, under.a * 0.75 + middle * 0.24);
	float pulse = 0.90 + 0.10 * sin(TIME * 1.1 + place.x * 0.7 + under.a * 5.0);
	float heat = plates.b * 0.88;
	heat = max(heat, open * (0.44 + under.b * 0.42 + (1.0 - plates.r) * 0.22));
	heat = max(heat, smoothstep(shore - 0.13, shore - 0.02, away) * (0.62 + 0.3 * plates.r));
	heat = clamp(heat * pulse, 0.0, 1.0) * (1.0 - bank);
	float seep = smoothstep(0.34, 0.16, crumbs) * smoothstep(shore + 0.20, shore, away) * bank;
	vec3 plate = crust_color * (0.25 + plates.r * 0.9);
	vec3 rim = crust_color * mix(0.30, 1.5, crumbs) * mix(0.8, 1.25, smoothstep(shore, outer, away));
	vec3 color = mix(plate, rim, bank);
	vec3 light = get_heat_color(max(heat, seep * 0.55)) * heat_strength;
	light += deep_heat * 0.030 * (1.0 - bank) + bright_heat * 0.10 * bank * smoothstep(outer, shore, away);
	vec2 bank_slope = vec2(0.0, sign(along.y) * mix(-0.9, 0.8, smoothstep(shore, outer, away))) + (crumbs - 0.5) * 0.4;
	slope = mix(slope, bank_slope, bank);
	ALBEDO = color * (1.0 - smoothstep(0.2, 0.6, heat));
	EMISSION = light + color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow * (1.0 - heat);
	NORMAL = normalize(mat3(VIEW_MATRIX) * normalize(mat3(MODEL_MATRIX) * vec3(slope.x, 1.2, slope.y)));
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
