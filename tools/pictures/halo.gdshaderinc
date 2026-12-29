const float HALO_BLADES = 12.0;

vec2 to_halo_blade(vec3 p) {
	float around = atan(p.x, p.y) / 6.2831853 * HALO_BLADES;
	float side = (fract(around + 0.5) - 0.5) / HALO_BLADES * 6.2831853 * length(p.xy);
	return vec2(side, length(p.xy));
}

float get_halo(vec3 p, float radius) {
	vec2 at = to_halo_blade(p);
	float rim = max(abs(at.y - radius) - 0.045, abs(p.z) - 0.045);
	float is_long = step(0.5, fract(floor(atan(p.x, p.y) / 6.2831853 * HALO_BLADES + 0.5) * 0.5));
	float reach = mix(0.15, 0.25, is_long);
	float up = clamp((at.y - radius) / reach, 0.0, 1.0);
	float blade = max(abs(at.x) * 0.55 + abs(p.z) - 0.062 * (1.0 - up), max(radius - at.y, at.y - radius - reach));
	return min(rim, blade * 0.75) * 0.8;
}

Look get_halo_look(vec3 p, float edge) {
	Look look = aged_metal(vec3(0.62, 0.37, 0.11), p, edge);
	look.glow = vec3(0.34, 0.10, 0.01) * edge;
	return look;
}
