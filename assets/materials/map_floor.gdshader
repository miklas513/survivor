shader_type spatial;

#include "hero_light.gdshaderinc"

uniform sampler2D litter : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D moss : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D form : repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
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
uniform float shade = 0.42;
uniform float shine = 1.30;
uniform vec3 stain_color : source_color = vec3(0.11, 0.006, 0.008);
uniform float stain_strength = 0.0;
uniform vec3 vein_color : source_color = vec3(0.58, 0.20, 1.0);
uniform float vein_strength = 0.0;
uniform float water_line = 0.0;
uniform float water_spread = 0.0;
uniform vec3 water_sky : source_color = vec3(0.60, 0.63, 0.38);

varying vec3 place;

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

	float growth = smoothstep(growth_from, growth_to, patches * 0.55 + detail * 0.45 + (green.a - ground.a) * 0.10);
	float wet = smoothstep(0.62, 0.72, detail) * (1.0 - growth) * smoothstep(0.75, 0.35, ground.a);
	float surface = mix(ground.a, green.a, growth);
	float bog = smoothstep(0.53, 0.41, mix(patches, detail, 0.55));
	float flood = bog * bog * water_spread;
	float has_water = step(0.001, water_line);
	float puddle = smoothstep(water_line, water_line * 0.6, surface) * has_water;
	float water = max(puddle, smoothstep(flood, flood - 0.05, surface + 0.10) * has_water);
	float shore = smoothstep(flood + 0.16, flood, surface + 0.10) * has_water;
	float canopy = smoothstep(0.36, 0.62, mix(patches, detail, 0.45));
	float moonlight = mix(shade, shine, canopy);
	vec3 color = mix(ground.rgb, green.rgb, growth) * moonlight * brightness;
	color *= 1.0 - wet * 0.45;
	color *= mix(1.0 - shore * 0.35, 0.16, water * (1.0 - puddle));
	float scum = smoothstep(0.035, 0.0, abs(surface + 0.10 - flood)) * has_water * (1.0 - puddle);
	color = mix(color, water_sky * 0.20, scum * 0.65);
	color = mix(vec3(dot(color, vec3(0.3, 0.55, 0.15))), color, saturation);
	float spill = texture(noise, place.xz / 19.0 + 0.63).r;
	float stain = smoothstep(0.735, 0.77, spill + (ground.a - 0.5) * -0.05 + (detail - 0.5) * 0.10) * stain_strength;
	color = mix(color, stain_color * (0.35 + ground.a), stain);
	wet = max(wet, stain * 0.8);

	float drift = texture(noise, (place.xz + vec2(TIME * 0.35, TIME * 0.16)) / 31.0).r;
	float mist = smoothstep(0.35, 0.85, drift + (detail - 0.5) * 0.25) * mist_strength * (1.0 - water * 0.55);
	vec2 slope = mix(slopes.xy, slopes.zw, growth) * (1.0 - mist) * (1.0 - water * 0.9);

	ALBEDO = mix(color, mist_color, mist);
	EMISSION = color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow;
	float vein = smoothstep(0.16, 0.02, ground.a) * (1.0 - growth) * smoothstep(0.56, 0.68, spill + (detail - 0.5) * 0.25);
	EMISSION += vein_color * vein * vein_strength * (0.8 + 0.2 * sin(TIME * 1.3 + place.x * 0.4));
	NORMAL = normalize(mat3(VIEW_MATRIX) * normalize(vec3(slope.x, 1.3, slope.y)));
	vec2 drifting = place.xz / vec2(8.0, 5.0) + vec2(TIME * 0.006, TIME * 0.004);
	float swell = texture(noise, drifting).r;
	float ripple = smoothstep(0.012, 0.0, abs(fract(swell * 6.0 + TIME * 0.05) - 0.5) * 0.16) * smoothstep(0.42, 0.62, texture(noise, place.xz / 11.0 + 0.7).r);
	EMISSION += water_sky * water * (0.006 + swell * 0.016 + ripple * 0.075) * (1.0 - mist);
	wet = max(wet, water);
	ROUGHNESS = mix(0.95, 0.35, wet);
	SPECULAR = mix(0.15, 0.6, wet);
}
