shader_type spatial;
stencil_mode write, compare_always, 1;
render_mode cull_disabled;

#include "hero_light.gdshaderinc"

uniform sampler2D plants : source_color, filter_linear_mipmap, repeat_disable;
uniform float brightness = 2.0;
uniform float sway_reach = 0.05;
uniform float hero_glow = 1.1;
uniform float cut = 0.42;

#include "hit_flash.gdshaderinc"
#include "clear_view.gdshaderinc"

instance uniform float flash = 0.0;

varying vec3 place;
varying vec3 soft_normal;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	soft_normal = (MODELVIEW_NORMAL_MATRIX * NORMAL);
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
	ALBEDO = cover_with_flash(color, flash);
	EMISSION = color * HERO_LIGHT_COLOR * get_hero_light(place) * hero_glow + FLASH_COLOR * flash * 0.28;
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = cut;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
