shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled;

#include "town_noise.gdshaderinc"

uniform float seed_value = 3.0;
uniform float strength = 1.0;

void fragment() {
	vec2 at = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float sway = (fbm(vec3(at.x * 1.4, at.y * 1.6, seed_value)) - 0.48) * 1.1 * at.y;
	float licks = fbm(vec3((at.x + sway) * 5.5, at.y * 1.7, seed_value + 7.0));
	float reach = (1.0 - pow(abs(at.x), 2.2)) * (0.25 + licks * 1.15);
	float body = smoothstep(0.0, 0.42, reach - at.y);
	float veins = smoothstep(0.3, 0.75, fbm(vec3((at.x + sway) * 9.0, at.y * 3.2, seed_value + 19.0)));
	float heat = body * mix(0.45, 1.0, veins) * smoothstep(0.0, 0.08, at.y);
	vec3 color = mix(vec3(0.75, 0.09, 0.01), vec3(1.0, 0.42, 0.08), heat);
	color = mix(color, vec3(1.0, 0.8, 0.38), smoothstep(0.55, 1.0, heat) * (1.0 - at.y));
	ALBEDO = color * heat * strength;
}
