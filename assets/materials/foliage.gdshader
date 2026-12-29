shader_type spatial;
stencil_mode write, compare_always, 1;
render_mode cull_disabled;

#include "hero_light.gdshaderinc"

uniform sampler2D plants : source_color, filter_linear_mipmap, repeat_disable;
uniform float brightness = 2.0;
uniform float sway_reach = 0.05;
uniform float hero_glow = 1.1;
uniform float cut = 0.42;
uniform float snow = 0.0;
uniform vec3 snow_color : source_color = vec3(0.60, 0.64, 0.68);

#include "hit_flash.gdshaderinc"
#include "clear_view.gdshaderinc"

instance uniform float flash = 0.0;

varying vec3 place;
varying vec3 soft_normal;
varying float upward;

float get_spot(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

float get_flakes(vec2 spot) {
	vec2 cell = floor(spot);
	vec2 inside = fract(spot);
	inside = inside * inside * (3.0 - 2.0 * inside);
	return mix(
			mix(get_spot(cell), get_spot(cell + vec2(1.0, 0.0)), inside.x),
			mix(get_spot(cell + vec2(0.0, 1.0)), get_spot(cell + vec2(1.0)), inside.x), inside.y);
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	soft_normal = (MODELVIEW_NORMAL_MATRIX * NORMAL);
	upward = NORMAL.y;
	float wind = sin(TIME * 1.1 + place.x * 0.7 + place.z * 0.5) + 0.5 * sin(TIME * 2.3 + place.x * 1.9);
	VERTEX.x += wind * sway_reach * COLOR.a;
}

void fragment() {
	if (is_hiding_hero(place, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	vec4 look = texture(plants, UV);
	NORMAL = normalize(soft_normal);
	vec3 color = look.rgb * COLOR.rgb * brightness;
	if (snow > 0.0) {
		float lying = get_flakes(place.xz * 5.0 + place.y * 3.0) * 0.55 + get_flakes(place.xz * 17.0 + place.y * 9.0) * 0.45;
		color = mix(color, snow_color * COLOR.g * 1.6, smoothstep(0.62, 0.40, lying / snow) * smoothstep(0.30, 0.75, upward));
	}
	ALBEDO = cover_with_flash(color, flash);
	EMISSION = color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow + FLASH_COLOR * flash * 0.28;
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = cut;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
