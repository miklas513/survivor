shader_type spatial;
render_mode unshaded, world_vertex_coords, depth_draw_never, shadows_disabled, cull_disabled;

global uniform vec3 hero_position;

uniform vec3 color : source_color = vec3(1.0);
uniform vec3 rim_color : source_color = vec3(0.62, 0.74, 0.88);
uniform vec3 wind = vec3(5.0, -1.6, -2.2);
uniform vec3 room = vec3(38.0, 7.5, 30.0);
uniform vec2 size = vec2(0.05, 0.11);
uniform float stretch = 1.6;
uniform float strength = 0.95;

varying float fade;
varying float shape;

float get_chance(int index, float seed) {
	return fract(sin(float(index) * 12.9898 + seed * 78.233) * 43758.5453);
}

void vertex() {
	vec3 start = vec3(get_chance(INSTANCE_ID, 1.0), get_chance(INSTANCE_ID, 2.0), get_chance(INSTANCE_ID, 3.0)) * room;
	float hurry = mix(0.65, 1.35, get_chance(INSTANCE_ID, 4.0));
	vec3 flight = wind * hurry;
	vec3 low = vec3(hero_position.x - room.x * 0.5, 0.0, hero_position.z - room.z * 0.5);
	vec3 inside = mod(start + flight * TIME - low, room);
	inside.xy += vec2(sin(TIME * 1.1 + start.x * 3.0), cos(TIME * 0.9 + start.z * 3.0)) * 0.25;
	vec3 share = inside / room;
	fade = smoothstep(0.0, 0.08, share.x) * smoothstep(1.0, 0.92, share.x) * smoothstep(0.0, 0.08, share.z) * smoothstep(1.0, 0.92, share.z);
	shape = get_chance(INSTANCE_ID, 7.0) * TAU;
	vec3 along = normalize(INV_VIEW_MATRIX[0].xyz * dot(flight, INV_VIEW_MATRIX[0].xyz) + INV_VIEW_MATRIX[1].xyz * dot(flight, INV_VIEW_MATRIX[1].xyz));
	vec3 across = cross(along, INV_VIEW_MATRIX[2].xyz);
	float reach = mix(size.x, size.y, get_chance(INSTANCE_ID, 6.0)) * step(0.001, fade);
	VERTEX = low + inside + (along * (UV.x - 0.5) * stretch + across * (UV.y - 0.5)) * 2.0 * reach;
}

void fragment() {
	vec2 away = UV * 2.0 - 1.0;
	float angle = atan(away.y, away.x);
	float edge = 0.8 + sin(angle * 2.0 + shape) * 0.10 + sin(angle * 3.0 + shape * 2.0) * 0.08;
	float reach = length(away) / edge;
	float blur = max(fwidth(reach), 0.02);
	ALBEDO = mix(color, rim_color, smoothstep(0.62 - blur, 0.62 + blur, reach));
	ALPHA = strength * fade * smoothstep(1.0, 1.0 - blur * 1.5, reach);
}
