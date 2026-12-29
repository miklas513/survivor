float hash21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

vec2 hash22(vec2 p) {
	return vec2(hash21(p + 17.3), hash21(p * 1.7 + 91.7));
}

float wrapped_grain(vec2 p, float period, float seed) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(mod(cell, period) + seed), hash21(mod(cell + vec2(1.0, 0.0), period) + seed), f.x),
		mix(hash21(mod(cell + vec2(0.0, 1.0), period) + seed), hash21(mod(cell + vec2(1.0), period) + seed), f.x), f.y);
}

float wrapped_cloud(vec2 uv, float period, float seed) {
	float sum = 0.0;
	float weight = 0.5;
	for (int octave = 0; octave < 5; octave++) {
		sum += wrapped_grain(uv * period, period, seed + float(octave) * 7.0) * weight;
		period *= 2.0;
		weight *= 0.5;
	}
	return sum;
}

mat2 turned(float angle) {
	return mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
}

float stroke(vec2 p, vec2 a, vec2 b, float width_a, float width_b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) - mix(width_a, width_b, h);
}
