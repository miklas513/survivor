shader_type spatial;
stencil_mode write, compare_always, 1;

#include "hero_light.gdshaderinc"
#include "hit_flash.gdshaderinc"
#include "clear_view.gdshaderinc"
#include "pond_shape.gdshaderinc"

uniform sampler2D color_map : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D form_map : repeat_enable, filter_linear_mipmap;
uniform float brightness = 1.12;
uniform float hero_glow = 1.4;
uniform float glow_strength = 1.7;
uniform vec3 damp_color : source_color = vec3(0.42, 0.44, 0.42);
uniform float damp_height = 0.9;
uniform vec3 rim_color : source_color = vec3(0.45, 0.50, 0.66);

instance uniform float flash = 0.0;

varying vec3 place;

const float STONE_FLASH = 0.4;
const float SHORE_PAGE = 8.0;
const float HIDDEN_DEPTH = 1.2;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (UV.x > SHORE_PAGE - 1.0) {
		float depth = get_pond_depth(place.xz);
		float grown = smoothstep(-1.6, -0.9, depth) * smoothstep(0.95, 0.55, depth);
		VERTEX.y -= HIDDEN_DEPTH * (1.0 - grown);
	}
}

void fragment() {
	if (is_hiding_hero(place, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	vec4 look = texture(color_map, UV);
	if (look.a < 0.45) {
		discard;
	}
	vec4 form = texture(form_map, UV);
	float glow = form.z + 1.0 - COLOR.a;
	float metal = form.w;
	vec3 color = look.rgb * COLOR.rgb * brightness;
	color *= mix(damp_color, vec3(1.0), smoothstep(0.0, damp_height, place.y + look.g * 0.4));
	NORMAL_MAP = vec3(form.xy, 1.0);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0) * smoothstep(0.3, 1.0, dot(NORMAL, VIEW_MATRIX[1].xyz));
	ALBEDO = cover_with_flash(color, flash * STONE_FLASH);
	METALLIC = metal * 0.6 * (1.0 - flash);
	ROUGHNESS = mix(0.92, 0.45, metal);
	SPECULAR = 0.25;
	EMISSION = color * (glow * glow_strength + get_hero_light(place) * hero_glow * HERO_LIGHT_COLOR) + rim_color * edge * 0.10
			+ FLASH_COLOR * flash * STONE_FLASH * 0.28;
}
