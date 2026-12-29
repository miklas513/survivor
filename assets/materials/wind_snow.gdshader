shader_type spatial;
render_mode unshaded, world_vertex_coords, depth_draw_never, shadows_disabled, cull_disabled;

global uniform vec3 hero_position;

uniform vec3 color : source_color = vec3(0.74, 0.79, 0.85);
uniform vec3 wind = vec3(9.0, -1.5, -4.2);
uniform vec3 room = vec3(38.0, 7.5, 30.0);
uniform float streak = 0.055;
uniform float strength = 0.42;

varying float fade;

float get_chance(int index, float seed) {
	return fract(sin(float(index) * 12.9898 + seed * 78.233) * 43758.5453);
}

void vertex() {
	vec3 start = vec3(get_chance(INSTANCE_ID, 1.0), get_chance(INSTANCE_ID, 2.0), get_chance(INSTANCE_ID, 3.0)) * room;
	float hurry = mix(0.65, 1.35, get_chance(INSTANCE_ID, 4.0));
	vec3 flight = wind * hurry;
	flight.yz += vec2(sin(TIME * 1.7 + start.x), cos(TIME * 1.3 + start.x)) * 1.2;
	vec3 low = vec3(hero_position.x - room.x * 0.5, 0.0, hero_position.z - room.z * 0.5);
	vec3 inside = mod(start + wind * hurry * TIME - low, room);
	vec3 view_way = normalize(CAMERA_POSITION_WORLD - low - inside);
	vec3 along = normalize(flight) * length(flight) * streak * mix(0.5, 1.3, get_chance(INSTANCE_ID, 5.0));
	vec3 across = normalize(cross(along, view_way)) * mix(0.010, 0.026, get_chance(INSTANCE_ID, 6.0));
	vec3 share = inside / room;
	fade = smoothstep(0.0, 0.12, share.x) * smoothstep(1.0, 0.88, share.x) * smoothstep(0.0, 0.10, share.z) * smoothstep(1.0, 0.90, share.z) * smoothstep(1.0, 0.8, share.y);
	VERTEX = low + inside + along * (UV.x - 0.5) + across * (UV.y - 0.5) * 2.0;
}

void fragment() {
	vec2 away = abs(UV * 2.0 - 1.0);
	ALBEDO = color;
	ALPHA = strength * fade * (1.0 - away.x * away.x) * (1.0 - away.y);
}
