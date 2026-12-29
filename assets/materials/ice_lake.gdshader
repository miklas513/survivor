shader_type spatial;

#include "hero_light.gdshaderinc"

uniform sampler2D ice : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D snow : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D form : repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform bool is_rim = false;
uniform float ice_size = 6.0;
uniform float snow_size = 3.2;
uniform float brightness = 1.25;
uniform vec3 rim_tint : source_color = vec3(0.86, 0.94, 1.0);
uniform float rim_brightness = 2.6;
uniform vec3 sky_color : source_color = vec3(0.44, 0.58, 0.70);
uniform float hero_glow = 1.3;

const float SHORE = 0.965;
const float RIM_END = 1.075;

varying vec3 place;
varying vec2 inside;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	inside = VERTEX.xz / 5.0;
}

void fragment() {
	float away = length(inside);
	float around = atan(inside.y, inside.x) / TAU;
	float ragged = (texture(noise, vec2(around * 3.0, 0.31)).r - 0.5) * 0.050 + (texture(noise, vec2(around * 11.0, 0.77)).r - 0.5) * 0.022;
	float shore = SHORE + ragged;
	float drift = texture(noise, (place.xz + vec2(TIME * 0.55, TIME * -0.28)) / vec2(26.0, 5.0)).r;
	if (is_rim) {
		float outer = RIM_END + ragged * 1.8;
		if (away < shore - 0.03 || away > outer) {
			discard;
		}
		vec4 crust = texture(snow, place.xz / snow_size);
		vec2 slope = texture(form, place.xz / snow_size).xy * 2.0 - 1.0;
		float crest = smoothstep(shore - 0.01, shore + 0.020, away) * smoothstep(outer, outer - 0.045, away);
		vec2 out_way = inside / max(away, 0.001) * mix(-0.9, 0.8, smoothstep(shore, outer, away));
		vec3 color = crust.rgb * rim_tint * rim_brightness * mix(0.40, 1.0, crest);
		ALBEDO = color;
		EMISSION = color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow;
		NORMAL = normalize(mat3(VIEW_MATRIX) * normalize(vec3(slope.x + out_way.x, 1.2, slope.y + out_way.y)));
		ROUGHNESS = 0.9;
		SPECULAR = 0.2;
	} else {
		if (away > shore) {
			discard;
		}
		vec4 sheet = texture(ice, place.xz / ice_size);
		vec4 deeper = texture(ice, place.xz / (ice_size * 1.7) + 0.31 + (VIEW.xy - vec2(0.0, 0.6)) * 0.03);
		vec3 color = max(sheet.rgb, deeper.rgb * 0.40) * brightness;
		float undercut = smoothstep(shore - 0.035, shore, away);
		float powder = smoothstep(0.50, 0.85, drift) * 0.24 + smoothstep(shore - 0.20, shore - 0.02, away) * smoothstep(0.40, 0.66, texture(noise, place.xz / 5.0).r) * 0.5;
		color = mix(color, vec3(0.200, 0.226, 0.255), clamp(powder, 0.0, 1.0));
		color *= 1.0 - undercut * 0.85;
		float grazing = pow(1.0 - clamp(dot(normalize(mat3(VIEW_MATRIX) * vec3(0.0, 1.0, 0.0)), VIEW), 0.0, 1.0), 2.0);
		float gloss = smoothstep(0.38, 0.66, texture(noise, place.xz / 13.0 + 0.4).r);
		ALBEDO = color;
		EMISSION = sky_color * grazing * gloss * 0.12 * (1.0 - powder) * (1.0 - undercut) + color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow;
		NORMAL = normalize(mat3(VIEW_MATRIX) * vec3(sheet.a * 0.05, 1.0, sheet.a * 0.05));
		ROUGHNESS = mix(0.22, 0.85, clamp(powder * 1.6 + sheet.a * 0.4, 0.0, 1.0));
		SPECULAR = 0.65;
	}
}
