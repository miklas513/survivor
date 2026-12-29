float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float value_noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float bottom = mix(
		mix(hash31(cell), hash31(cell + vec3(1.0, 0.0, 0.0)), f.x),
		mix(hash31(cell + vec3(0.0, 1.0, 0.0)), hash31(cell + vec3(1.0, 1.0, 0.0)), f.x), f.y);
	float top = mix(
		mix(hash31(cell + vec3(0.0, 0.0, 1.0)), hash31(cell + vec3(1.0, 0.0, 1.0)), f.x),
		mix(hash31(cell + vec3(0.0, 1.0, 1.0)), hash31(cell + vec3(1.0)), f.x), f.y);
	return mix(bottom, top, f.z);
}

float fbm(vec3 p) {
	float total = 0.0;
	float weight = 0.5;
	for (int octave = 0; octave < 5; octave++) {
		total += value_noise(p) * weight;
		p = p * 2.03 + vec3(17.1, 9.2, 5.7);
		weight *= 0.5;
	}
	return total;
}
