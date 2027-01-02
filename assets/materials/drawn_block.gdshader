shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, alpha_to_coverage;
stencil_mode write, compare_always, 1;

global uniform vec3 hero_position;

#include "hit_flash.gdshaderinc"
#include "clear_view.gdshaderinc"

uniform sampler2D picture : source_color, repeat_disable, filter_linear_mipmap;
uniform vec3 side_shade : source_color = vec3(0.80, 0.80, 0.92);

instance uniform float flash = 0.0;

varying vec3 place;
varying float shade;

const float BLOCK_FLASH = 0.5;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 outside = normalize(mat3(MODEL_MATRIX) * NORMAL);
	shade = clamp(1.0 - max(outside.y, max(outside.z, 0.0)), 0.0, 1.0);
}

void fragment() {
	if (is_hiding_hero(place, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	vec4 look = texture(picture, UV);
	vec3 color = look.rgb * mix(vec3(1.0), side_shade, shade);
	ALBEDO = cover_with_flash(color, flash * BLOCK_FLASH);
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(picture, 0));
}
