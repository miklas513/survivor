shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, alpha_to_coverage;
stencil_mode write, compare_always, 1;

global uniform vec3 hero_position;

#include "drawn.gdshaderinc"
#include "hit_flash.gdshaderinc"
#include "clear_view.gdshaderinc"

uniform int variants = 1;
uniform int frames = 1;
uniform float speed = 0.0;
uniform float sway = 0.0;
uniform bool can_mirror = true;

instance uniform float flash = 0.0;

varying flat vec3 root;
varying vec3 spot;

const float TILE = 80.0;

float get_chance(vec3 place, float salt) {
	vec2 home = floor(mod(place.xz + 40.0, TILE) * 4.0 + 0.5);
	return fract(sin(dot(home, vec2(12.9898, 78.233)) + salt) * 43758.5453);
}

void vertex() {
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	root = MODEL_MATRIX[3].xyz;
	float chance = get_chance(root, 0.0);
	float side = can_mirror && get_chance(root, 3.7) > 0.5 ? -1.0 : 1.0;
	vec2 offset = UV2 * size * vec2(side, 1.0);
	offset.x += sin(TIME * 1.3 + chance * TAU) * sway * max(offset.y, 0.0);
	spot = face_camera(root, offset, INV_VIEW_MATRIX);
	POSITION = place_upright(spot, root, VIEW_MATRIX, PROJECTION_MATRIX, INV_VIEW_MATRIX);
	int variant = min(int(chance * float(variants)), variants - 1);
	int frame = int(fract(TIME * speed / float(frames) + chance) * float(frames));
	UV = get_cell_uv(UV, variant * frames + frame);
}

void fragment() {
	if (is_hiding_hero(get_upright_spot(spot, root, CAMERA_POSITION_WORLD), CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	vec4 look = texture(picture, UV);
	ALBEDO = cover_with_flash(look.rgb, flash);
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = EDGE;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(picture, 0));
}
