shader_type spatial;

#include "creature_motion.gdshaderinc"
#include "hero_light.gdshaderinc"
#include "hit_flash.gdshaderinc"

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

varying vec2 atlas;
varying mat3 pose;
varying float hero_light;
varying vec3 paint;

void vertex() {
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
	if (bare_head > 0.5 && CUSTOM0.w < -0.5) {
		VERTEX = vec3(0.0);
	}
	mat3 turn = swing * bend;
	NORMAL = turn * NORMAL;
	pose = mat3(VIEW_MATRIX) * MODEL_NORMAL_MATRIX * turn;
}

void fragment() {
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
}
