shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.68, 0.24);
uniform float strength = 0.20;

varying float flicker;

void vertex() {
	float seed = NODE_POSITION_WORLD.x * 1.7 + NODE_POSITION_WORLD.z;
	flicker = 0.86 + 0.09 * sin(TIME * 7.3 + seed) + 0.05 * sin(TIME * 17.1 + seed * 2.0);
}

void fragment() {
	float away = length(UV * 2.0 - 1.0);
	ALBEDO = color;
	ALPHA = pow(clamp(1.0 - away, 0.0, 1.0), 2.0) * strength * flicker;
}
