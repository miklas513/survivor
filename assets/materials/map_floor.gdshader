shader_type spatial;

#include "hero_light.gdshaderinc"
#include "pond_shape.gdshaderinc"

uniform sampler2D litter : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D moss : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D form : repeat_enable, filter_linear_mipmap;
uniform float sheet_size = 7.0;
uniform float patch_size = 46.0;
uniform float detail_size = 13.0;
uniform float brightness = 1.3;
uniform float saturation = 0.86;
uniform vec3 mist_color : source_color = vec3(0.33, 0.37, 0.38);
uniform float mist_strength = 0.16;
uniform float hero_glow = 2.1;
uniform float growth_from = 0.40;
uniform float growth_to = 0.60;
uniform float growth_edge = 0.10;
uniform float shade = 0.42;
uniform float shine = 1.30;
uniform vec3 stain_color : source_color = vec3(0.11, 0.006, 0.008);
uniform float stain_strength = 0.0;
uniform vec3 vein_color : source_color = vec3(0.58, 0.20, 1.0);
uniform float vein_strength = 0.0;
uniform vec3 water_sky : source_color = vec3(0.60, 0.63, 0.38);
uniform vec3 weed_color : source_color = vec3(0.20, 0.23, 0.10);

const vec3 DEEP_WATER = vec3(0.0055, 0.0075, 0.0060);
const vec3 SHALLOW_TINT = vec3(0.40, 0.42, 0.33);
const vec3 MUD_TINT = vec3(0.52, 0.48, 0.44);

varying vec3 place;

float get_sky_mirror(vec2 spot) {
	float sway = texture(noise, spot / vec2(9.0, 4.5) + vec2(TIME * 0.010, TIME * 0.007)).r - 0.5;
	float cloud = texture(noise, spot / vec2(38.0, 24.0) + vec2(sway * 0.05 + TIME * 0.002, 0.0)).r;
	float gleam = smoothstep(0.42, 0.75, cloud);
	float ripple = smoothstep(-0.10, 0.25, sway) * gleam;
	return 0.004 + gleam * 0.030 + ripple * 0.014;
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 sheet = place.xz / sheet_size;
	vec4 ground = texture(litter, sheet);
	vec4 green = texture(moss, sheet * 1.13 + 0.37);
	vec4 slopes = texture(form, sheet) * 2.0 - 1.0;
	float patches = texture(noise, place.xz / patch_size).r;
	float detail = texture(noise, place.zx / detail_size + 0.21).r;

	float growth = smoothstep(growth_from, growth_to, patches * 0.55 + detail * 0.45 + (green.a - ground.a) * growth_edge);
	float wet = smoothstep(0.62, 0.72, detail) * (1.0 - growth) * smoothstep(0.75, 0.35, ground.a);
	float surface = mix(ground.a, green.a, growth);
	float depth = get_pond_depth(place.xz) + (0.45 - surface) * 0.35;
	float mud = smoothstep(-1.7, 0.0, depth);
	float shallow = smoothstep(-0.55, 0.45, depth);
	float water = smoothstep(0.10, 1.10, depth);
	float canopy = smoothstep(0.36, 0.62, mix(patches, detail, 0.45));
	float moonlight = mix(shade, shine, canopy);
	vec3 color = mix(ground.rgb, green.rgb, growth) * moonlight * brightness;
	color *= 1.0 - wet * 0.45;
	color *= mix(vec3(1.0), MUD_TINT, mud);
	color *= mix(vec3(1.0), SHALLOW_TINT, shallow);
	color = mix(color, DEEP_WATER, water);
	float specks = texture(moss, place.zx / 1.1).a;
	float film = smoothstep(-0.20, 0.25, depth) * smoothstep(0.95, 0.35, depth) * smoothstep(0.42, 0.62, specks);
	color = mix(color, weed_color * (0.4 + green.a), film * 0.32);
	color = mix(vec3(dot(color, vec3(0.3, 0.55, 0.15))), color, saturation);
	float spill = texture(noise, place.xz / 19.0 + 0.63).r;
	float stain = smoothstep(0.735, 0.77, spill + (ground.a - 0.5) * -0.05 + (detail - 0.5) * 0.10) * stain_strength;
	color = mix(color, stain_color * (0.35 + ground.a), stain);
	wet = max(wet, stain * 0.8);

	float drift = texture(noise, (place.xz + vec2(TIME * 0.35, TIME * 0.16)) / 31.0).r;
	float mist = smoothstep(0.35, 0.85, drift + (detail - 0.5) * 0.25) * mist_strength * (1.0 - shallow * 0.8);
	vec2 slope = mix(slopes.xy, slopes.zw, growth) * (1.0 - mist) * (1.0 - shallow * 0.45 - water * 0.5);

	ALBEDO = mix(color, mist_color, mist);
	EMISSION = color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow;
	float vein = smoothstep(0.16, 0.02, ground.a) * (1.0 - growth) * smoothstep(0.56, 0.68, spill + (detail - 0.5) * 0.25);
	EMISSION += vein_color * vein * vein_strength * (0.8 + 0.2 * sin(TIME * 1.3 + place.x * 0.4));
	NORMAL = normalize(mat3(VIEW_MATRIX) * normalize(vec3(slope.x, 1.3, slope.y)));
	if (shallow > 0.0) {
		EMISSION += water_sky * get_sky_mirror(place.xz) * shallow * (0.25 + water * 0.75) * (1.0 - film) * (1.0 - mist);
	}
	wet = max(wet, max(mud * 0.55, shallow));
	ROUGHNESS = mix(0.95, 0.35, wet);
	SPECULAR = mix(0.15, 0.6, wet);
}
