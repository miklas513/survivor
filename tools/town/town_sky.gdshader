shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

#include "town_noise.gdshaderinc"

uniform int bake_pass = 0;
uniform vec3 moon_direction = vec3(0.328, 0.09, -1.0);

varying vec3 view_ray;

void vertex() {
	view_ray = VERTEX;
}

void fragment() {
	vec3 ray = normalize(view_ray);
	vec2 sky = ray.xy / max(-ray.z, 0.05);
	vec2 moon = moon_direction.xy / -moon_direction.z;
	float to_moon = length(sky - moon);
	vec3 color = mix(vec3(0.045, 0.062, 0.085), vec3(0.008, 0.012, 0.024), smoothstep(-0.02, 0.32, sky.y));
	vec2 star_cell = floor(sky * 150.0);
	vec2 star_spot = fract(sky * 150.0) - 0.5 - (vec2(hash31(vec3(star_cell, 1.0)), hash31(vec3(star_cell, 2.0))) - 0.5) * 0.6;
	float brightness = pow(hash31(vec3(star_cell, 3.0)), 24.0);
	float stars = smoothstep(0.12, 0.02, length(star_spot)) * brightness * 0.8;
	vec3 flow = vec3(sky.x * 3.2, sky.y * 9.0, 4.0);
	float warp = fbm(flow * 0.7);
	float cloud = smoothstep(0.36, 0.72, fbm(flow + warp * 1.6));
	float ragged = fbm(flow * 2.7 + 11.0);
	float halo = exp(-to_moon * 5.5);
	color += stars * (1.0 - cloud);
	color += vec3(0.16, 0.2, 0.25) * halo * 0.75;
	vec3 lit = mix(vec3(0.02, 0.027, 0.04), vec3(0.42, 0.48, 0.53), halo * (0.35 + ragged));
	color = mix(color, lit, cloud * 0.82);
	float disc = smoothstep(0.0375, 0.0355, to_moon);
	float seas = smoothstep(0.4, 0.62, fbm(vec3((sky - moon) * 48.0, 8.0)));
	color = mix(color, vec3(0.95, 0.93, 0.84) * (1.25 - seas * 0.55), disc * (1.0 - cloud * 0.5));
	ALBEDO = bake_pass == 1 ? vec3(0.0) : bake_pass == 2 ? vec3(1.0, 0.0, 0.0) : color;
}
