shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.88, 0.56);
uniform float strength = 0.18;

const float REDRAWS = 6.0;
const float POOL = 0.52;
const float HEART = 0.27;

varying flat float seed;

void vertex() {
	seed = NODE_POSITION_WORLD.x * 1.7 + NODE_POSITION_WORLD.z;
}

void fragment() {
	vec2 inside = UV * 2.0 - 1.0;
	float away = length(inside);
	float around = atan(inside.y, inside.x);
	float redraw = floor(TIME * REDRAWS + seed);
	float wave = sin(around * 3.0 + seed) * 0.045 + sin(around * 7.0 - seed * 2.0 + redraw * 1.9) * 0.018;
	float soft = max(fwidth(away), 0.001);
	float flicker = 0.03 * sin(redraw * 2.3 + seed);
	float pool = smoothstep(POOL + soft, POOL, away + wave);
	float heart = smoothstep(HEART + soft, HEART, away + wave * 1.6 + flicker);
	ALBEDO = mix(color, vec3(1.0), heart * 0.25);
	ALPHA = clamp(strength * (pool * 0.6 + heart * 0.5), 0.0, 0.8);
}
