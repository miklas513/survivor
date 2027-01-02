shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, alpha_to_coverage;
stencil_mode write, compare_always, 0;

#include "drawn.gdshaderinc"
#include "hit_flash.gdshaderinc"

uniform ivec2 stand = ivec2(0, 0);
uniform ivec2 walk = ivec2(0, 1);
uniform ivec2 swing_clip = ivec2(0, 0);
uniform ivec2 dash = ivec2(0, 0);
uniform ivec2 back_stand = ivec2(0, 0);
uniform ivec2 back_walk = ivec2(0, 0);
uniform ivec2 blow = ivec2(0, 0);
uniform ivec2 charge = ivec2(0, 0);
uniform ivec2 cast = ivec2(0, 0);
uniform float stand_speed = 5.0;
uniform float facing = 1.0;
uniform bool is_hat = false;
uniform bool is_gear = false;

instance uniform float flash = 0.0;
instance uniform float walk_phase = 0.0;
instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float bare_head = 0.0;
instance uniform float strike = 0.0;
instance uniform int strike_kind = 0;
instance uniform float mirror = 1.0;
instance uniform float away = 0.0;
instance uniform float standing = 0.0;
instance uniform float swing = -1.0;
instance uniform float dashing = 0.0;

varying vec4 accent;
varying vec4 trim;

int pick(ivec2 clip, float share) {
	return clip.x + clamp(int(share * float(clip.y)), 0, clip.y - 1);
}

int loop(ivec2 clip, float turns) {
	return clip.x + int(fract(turns) * float(clip.y)) % clip.y;
}

int get_strike_frame(ivec2 clip) {
	if (strike < 0.0) {
		return pick(clip, strike < -0.6 ? 0.26 : 0.0);
	}
	return pick(clip, strike > 0.7 ? 0.51 : 0.76);
}

int get_frame(float time) {
	ivec2 blow_clip = strike_kind == 1 ? charge : (strike_kind == 2 ? cast : blow);
	if (abs(strike) > 0.02 && blow_clip.y > 0) {
		return get_strike_frame(blow_clip);
	}
	bool from_behind = away > 0.5 && back_walk.y > 0;
	if (dashing > 0.5 && dash.y > 0 && !from_behind) {
		return loop(dash, time * 3.0);
	}
	if (swing >= 0.0 && swing_clip.y > 0 && !from_behind) {
		return pick(swing_clip, swing);
	}
	float steps = walk_phase / TAU;
	ivec2 rest = from_behind ? back_stand : stand;
	if (standing > 0.5 && rest.y > 0) {
		return loop(rest, time * stand_speed / float(rest.y));
	}
	return loop(from_behind ? back_walk : walk, steps);
}

void vertex() {
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	vec3 root = MODEL_MATRIX[3].xyz;
	vec2 offset = UV2 * size * vec2(mirror * facing, 1.0);
	vec3 spot = face_camera(root, offset, INV_VIEW_MATRIX);
	POSITION = place_upright(spot, root, VIEW_MATRIX, PROJECTION_MATRIX, INV_VIEW_MATRIX);
	if (is_hat && bare_head > 0.5) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	}
	UV = get_cell_uv(UV, get_frame(TIME));
	accent = COLOR;
	trim = CUSTOM0;
}

vec3 dye(vec3 color) {
	float pink = max(0.0, min(color.r, color.b) - color.g);
	float green = max(0.0, color.g - max(color.r, color.b));
	vec3 plain = color - vec3(pink, green, pink);
	return plain * accent.a * 1.25 + accent.rgb * pink * 1.5 + trim.rgb * green * 1.7;
}

void fragment() {
	vec4 look = texture(picture, UV);
	vec3 color = is_gear ? dye(look.rgb) : look.rgb;
	ALBEDO = cover_with_flash(color * tint.rgb, flash);
	ALPHA = look.a;
	ALPHA_SCISSOR_THRESHOLD = EDGE;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(picture, 0));
}
