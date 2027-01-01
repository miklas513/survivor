shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.90);
const float FALLOFF = 0.0;
const float BARK = 1.0;
const float CUT = 2.0;
const float LOG_RADIUS = 0.30;
const float LOG_REACH = 0.62;

vec3 to_pile(vec3 p) {
	return turn_y(turn_x(p, -0.42), 0.72);
}

float get_log(vec3 s, vec2 at, float shift) {
	vec3 q = s - vec3(at, shift);
	float around = atan(q.y, q.x);
	float bark = 0.018 * sin(around * 11.0 + q.z * 2.0) * smoothstep(LOG_REACH, LOG_REACH - 0.05, abs(q.z));
	return max(length(q.xy) - LOG_RADIUS - bark, abs(q.z) - LOG_REACH) * 0.8;
}

vec2 get_nearest_center(vec3 s) {
	vec2 center = vec2(-0.31, -0.26);
	center = length(s.xy - vec2(0.31, -0.26)) < length(s.xy - center) ? vec2(0.31, -0.26) : center;
	return length(s.xy - vec2(0.0, 0.27)) < length(s.xy - center) ? vec2(0.0, 0.27) : center;
}

vec2 map(vec3 p) {
	vec3 s = to_pile(p);
	float d = get_log(s, vec2(-0.31, -0.26), 0.05);
	d = min(d, get_log(s, vec2(0.31, -0.26), -0.04));
	d = min(d, get_log(s, vec2(0.0, 0.27), 0.0));
	float away = length(s.xy - get_nearest_center(s));
	bool is_cut = away < LOG_RADIUS - 0.045 && abs(s.z) > LOG_REACH - 0.08;
	return vec2(d, is_cut ? CUT : BARK);
}

float relief(vec3 p, float part) {
	vec3 s = to_pile(p);
	if (part == CUT) {
		return 0.006 * sin(length(s.xy - get_nearest_center(s)) * 95.0);
	}
	return grain(s * vec3(26.0, 26.0, 5.0)) * 0.030 + cloud(s * 9.0) * 0.02;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 s = to_pile(p);
	if (part == CUT) {
		float away = length(s.xy - get_nearest_center(s)) + 0.02 * cloud(s * 6.0);
		float ring = 0.5 + 0.5 * sin(away * 95.0);
		return matte(mix(vec3(0.40, 0.21, 0.075), vec3(0.78, 0.50, 0.23), ring) * mix(0.75, 1.1, cloud(s * 5.0)), 0.75);
	}
	Look look = matte(mix(vec3(0.085, 0.045, 0.024), vec3(0.30, 0.17, 0.085), grain(s * vec3(26.0, 26.0, 5.0))), 0.9);
	look.color += edge * vec3(0.16, 0.09, 0.04);
	look.color = mix(look.color, vec3(0.085, 0.15, 0.035), smoothstep(0.54, 0.64, cloud(s * 4.0 + 7.0)) * smoothstep(0.1, 0.8, n.y));
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
