#include "creature_motion.gdshaderinc"
#include "hero_light.gdshaderinc"
#include "hit_flash.gdshaderinc"
#include "clear_view.gdshaderinc"

uniform sampler2D color_map : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D form_map : filter_linear_mipmap, repeat_disable;
uniform float brightness = 1.3;
uniform float flash_glow = 0.28;
uniform float eye_glow = 1.0;
uniform vec3 rim_color : source_color = vec3(0.52, 0.66, 0.92);
uniform float rim_strength = 0.55;
uniform float hero_glow = 0.65;
uniform vec3 sky_color : source_color = vec3(0.62, 0.72, 0.92);

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float flash = 0.0;
instance uniform float bare_head = 0.0;
instance uniform float strike = 0.0;
uniform float strike_angle = 0.0;
uniform vec2 strike_height = vec2(1.0, 3.2);

varying vec2 atlas;
varying mat3 pose;
varying float hero_light;
varying vec3 paint;
varying vec3 place;

#ifdef SPIRIT
uniform float fade_top = 0.80;
uniform float fade_bottom = 0.12;
uniform float strands = 5.0;
uniform vec3 veil_color : source_color = vec3(0.45, 0.72, 0.86);
uniform float veil_strength = 0.9;

varying vec3 cloth;

float get_spot(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

float get_tatters(vec2 spot) {
	vec2 cell = floor(spot);
	vec2 inside = fract(spot);
	inside = inside * inside * (3.0 - 2.0 * inside);
	return mix(
			mix(get_spot(cell), get_spot(cell + vec2(1.0, 0.0)), inside.x),
			mix(get_spot(cell + vec2(0.0, 1.0)), get_spot(cell + vec2(1.0)), inside.x), inside.y);
}
#endif

void vertex() {
#ifdef SPIRIT
	cloth = VERTEX;
#endif
	atlas = CUSTOM0.xy;
	paint = pow(COLOR.rgb, vec3(2.2));
	hero_light = get_hero_light(NODE_POSITION_WORLD);
	float swing_wave = sin(walk_phase);
	mat3 bend = around_side_axis(abs(CUSTOM0.z) * max(0.0, swing_wave * sign(CUSTOM0.z)));
	mat3 swing = around_front_axis(sign(VERTEX.x) * UV.y * sin(walk_phase * flaps_per_stride))
			* around_side_axis(UV2.x * swing_wave);
	vec3 knee = vec3(0.0, CUSTOM0.w, 0.0);
	vec2 step_data = unpack_step(UV.x);
	vec3 hip = vec3(0.0, UV2.y, step_data.y);
	VERTEX = bend * (VERTEX - knee) + knee;
	VERTEX = swing * (VERTEX - hip) + hip;
	VERTEX.y += step_data.x * bob_height * abs(cos(walk_phase));
	float reach = smoothstep(strike_height.x, strike_height.y, VERTEX.y);
	mat3 lunge = around_side_axis(strike * strike_angle * reach * (1.0 + 0.25 * sin(VERTEX.x * 4.0 + 1.0)));
	VERTEX = lunge * (VERTEX - vec3(0.0, strike_height.x, 0.0)) + vec3(0.0, strike_height.x, 0.0);
	if (bare_head > 0.5 && CUSTOM0.w < -0.5) {
		VERTEX = vec3(0.0);
	}
	mat3 turn = lunge * swing * bend;
	NORMAL = turn * NORMAL;
	pose = mat3(VIEW_MATRIX) * MODEL_NORMAL_MATRIX * turn;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
#ifdef SPIRIT
	VERTEX.xz += vec2(sin(TIME * 2.1 + place.y * 5.0 + place.x), cos(TIME * 1.7 + place.y * 4.0 + place.z)) * 0.07 * smoothstep(fade_top, 0.0, VERTEX.y);
#endif
}

void fragment() {
#ifdef SCENERY
	if (is_hiding_hero(place, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
#endif
#ifdef SPIRIT
	float around = atan(cloth.z, cloth.x) * strands;
	float tatters = get_tatters(vec2(around, cloth.y * 2.2 / fade_top)) * 0.65
			+ get_tatters(vec2(around * 2.7 + 9.0, cloth.y * 5.0 / fade_top - TIME * 0.5)) * 0.35;
	float torn = tatters - smoothstep(fade_bottom, fade_top, cloth.y);
	if (torn > 0.0) {
		discard;
	}
#endif
	vec4 look = texture(color_map, atlas);
	vec4 form = texture(form_map, atlas);
	float metal = look.a;
	vec3 color = look.rgb * paint * tint.rgb * brightness;
	NORMAL = normalize(pose * (form.rgb * 2.0 - 1.0));
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 up = VIEW_MATRIX[1].xyz;
	float mirrored_sky = smoothstep(-0.1, 0.95, dot(reflect(-VIEW, NORMAL), up));
	float rim = pow(1.0 - facing, 3.0) * smoothstep(-0.4, 0.8, dot(NORMAL, up));
	ALBEDO = cover_with_flash(color, flash);
	METALLIC = metal * 0.65 * (1.0 - flash);
	ROUGHNESS = mix(0.92, 0.36, metal);
	SPECULAR = 0.3;
	EMISSION = color * (form.a * eye_glow + (1.0 - COLOR.a) * 1.4 + hero_light * hero_glow * HERO_LIGHT_COLOR)
			+ rim_color * rim * rim_strength * mix(0.35, 1.0, metal)
			+ sky_color * color * metal * mirrored_sky * 1.1
			+ FLASH_COLOR * flash * flash_glow;
#ifdef SPIRIT
	EMISSION += veil_color * smoothstep(0.002, 0.012, dot(look.rgb, vec3(0.3333))) * (pow(1.0 - facing, 2.0) * veil_strength + 0.10 + smoothstep(-0.10, 0.0, torn) * 0.35) * (1.0 - flash);
#endif
}
