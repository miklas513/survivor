shader_type spatial;
render_mode cull_disabled, diffuse_burley;

#include "town_noise.gdshaderinc"

uniform int bake_pass = 0;
uniform float noise_scale = 2.5;
uniform float contrast = 0.6;
uniform float bump = 0.5;
uniform float base_roughness = 0.9;
uniform float base_metallic = 0.0;
uniform float grain = 0.0;
uniform float cracks = 0.55;
uniform bool has_exact_normals = false;
uniform float edge_wear = 0.0;
uniform float streaks = 0.0;
uniform float moss = 0.0;
uniform float wetness = 0.0;
uniform float turf = 0.0;
uniform float sheen = 0.0;
uniform vec3 moss_color : source_color = vec3(0.16, 0.19, 0.09);

varying vec3 world;
varying vec3 world_normal;
varying vec3 local;
varying vec3 size;
varying flat vec4 info;

vec3 stretch_along_longest(vec3 p) {
	if (size.x >= size.y && size.x >= size.z) {
		return p * vec3(0.09, 1.0, 1.0);
	}
	return size.y >= size.z ? p * vec3(1.0, 0.09, 1.0) : p * vec3(1.0, 1.0, 0.09);
}

float relief(vec3 p) {
	if (grain > 0.0) {
		vec3 g = stretch_along_longest(p) * noise_scale;
		float rings = fbm(g + info.y * 50.0);
		float splits = smoothstep(0.42, 0.36, fbm(g * 2.3 + info.y * 90.0));
		return rings - splits * cracks;
	}
	vec3 s = p * noise_scale + info.y * 40.0;
	float pits = smoothstep(0.38, 0.3, value_noise(s * 5.0));
	return fbm(s) - pits * 0.12;
}

float edge_distance() {
	vec3 d = (0.5 - abs(local)) * size;
	float nearest = min(d.x, min(d.y, d.z));
	float farthest = max(d.x, max(d.y, d.z));
	return d.x + d.y + d.z - nearest - farthest;
}

void vertex() {
	size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	local = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	if (has_exact_normals) {
		world_normal = normalize(mat3(MODEL_MATRIX) * (NORMAL / (size * size)));
	}
	info = INSTANCE_CUSTOM;
}

void fragment() {
	vec3 metres = local * size;
	float height = relief(metres);
	const float STEP = 0.012;
	vec3 gradient = vec3(
		relief(metres + vec3(STEP, 0.0, 0.0)), relief(metres + vec3(0.0, STEP, 0.0)),
		relief(metres + vec3(0.0, 0.0, STEP))) - height;
	vec3 n = normalize(world_normal);
	vec3 slope = gradient / STEP * 0.06 * bump;
	n = normalize(n - (slope - n * dot(slope, n)));

	vec3 color = COLOR.rgb;
	color *= mix(1.0, 0.35 + height * 1.35, contrast);
	if (turf > 0.0) {
		float green = smoothstep(0.0, 0.05, COLOR.g - COLOR.r) * turf;
		float blades = value_noise(world * vec3(8.5, 1.0, 3.6)) * 0.6 + value_noise(world * vec3(15.0, 1.0, 6.0) + 9.0) * 0.4;
		float grit = value_noise(world * vec3(6.5, 1.0, 7.5) + 5.0);
		color *= mix(0.6 + grit * 0.75, 0.3 + blades * 1.4, green);
	}
	float broad = fbm(world * 0.55);
	color *= 0.62 + broad * 0.78;
	float tint = fbm(world * 0.9 + 31.0);
	color = mix(color, color * vec3(1.16, 0.98, 0.78), smoothstep(0.4, 0.7, tint));
	float run = fbm(vec3(world.x * 5.0, world.y * 0.35, world.z * 5.0));
	color *= mix(1.0, smoothstep(0.25, 0.62, run) * 0.75 + 0.35, streaks);
	float edge = edge_distance();
	float wear = smoothstep(0.05, 0.0, edge + (height - 0.5) * 0.06) * step(-0.1, edge);
	color = mix(color, color * 1.7 + 0.012, wear * edge_wear);
	float growth = smoothstep(0.5, 0.68, fbm(world * 1.7 + 7.0) + max(n.y, 0.0) * 0.16 - 0.06) * moss;
	color = mix(color, moss_color * (0.4 + height), growth * 0.85);
	float film = clamp(max(n.y, 0.0), 0.0, 1.0) * wetness * smoothstep(0.3, 0.6, broad + 0.08);

	ALBEDO = color * mix(1.0, 0.62, film);
	ROUGHNESS = clamp(mix(base_roughness + (height - 0.5) * 0.3, 0.16, film), 0.08, 1.0);
	METALLIC = base_metallic;
	SPECULAR = 0.5;
	EMISSION = vec3(0.1, 0.125, 0.15) * sheen * (0.35 + broad);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (bake_pass > 0) {
		int place = int(info.x * 8.0 + 0.5);
		vec3 place_bits = vec3(float(place & 1), float((place >> 1) & 1), float((place >> 2) & 1));
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
		ROUGHNESS = 1.0;
		METALLIC = 0.0;
		EMISSION = place_bits;
	}
}
