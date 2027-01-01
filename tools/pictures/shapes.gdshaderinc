float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float hash11(float p) {
	return hash13(vec3(p, p * 1.7 + 3.1, 7.3));
}

float grain(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash13(cell), hash13(cell + vec3(1, 0, 0)), f.x),
			mix(hash13(cell + vec3(0, 1, 0)), hash13(cell + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash13(cell + vec3(0, 0, 1)), hash13(cell + vec3(1, 0, 1)), f.x),
			mix(hash13(cell + vec3(0, 1, 1)), hash13(cell + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float cloud(vec3 p) {
	float sum = 0.0;
	float weight = 0.5;
	for (int octave = 0; octave < 5; octave++) {
		sum += grain(p) * weight;
		p = p.yzx * 2.03 + 17.1;
		weight *= 0.5;
	}
	return sum;
}

vec3 turn_x(vec3 p, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return vec3(p.x, c * p.y - s * p.z, s * p.y + c * p.z);
}

vec3 turn_y(vec3 p, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return vec3(c * p.x + s * p.z, p.y, -s * p.x + c * p.z);
}

vec3 turn_z(vec3 p, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return vec3(c * p.x - s * p.y, s * p.x + c * p.y, p.z);
}

float blend(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0) / k;
	return min(a, b) - h * h * k * 0.25;
}

float carve(float a, float b, float k) {
	return -blend(-a, -b, k);
}

vec2 nearer(vec2 a, vec2 b) {
	return a.x < b.x ? a : b;
}

float ball(vec3 p, float radius) {
	return length(p) - radius;
}

float egg(vec3 p, vec3 radii) {
	float k0 = length(p / radii);
	float k1 = length(p / (radii * radii));
	return k0 * (k0 - 1.0) / max(k1, 0.0001);
}

float block(vec3 p, vec3 half_size, float roundness) {
	vec3 q = abs(p) - half_size + roundness;
	return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - roundness;
}

float limb(vec3 p, vec3 a, vec3 b, float radius_a, float radius_b) {
	vec3 pa = p - a;
	vec3 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) - mix(radius_a, radius_b, h);
}

float hoop(vec3 p, float radius, float thickness) {
	return length(vec2(length(p.xz) - radius, p.y)) - thickness;
}

float jewel(vec3 p, vec3 size) {
	p = abs(p) / size;
	float facet = max(dot(p, normalize(vec3(1.0, 0.75, 0.55))), dot(p, normalize(vec3(0.35, 0.9, 1.0))));
	return (facet - 0.72) * min(size.x, min(size.y, size.z)) * 0.9;
}

vec2 bow(vec3 p, vec3 start, vec3 handle, vec3 end) {
	vec3 a = handle - start;
	vec3 b = start - 2.0 * handle + end;
	vec3 c = a * 2.0;
	vec3 d = start - p;
	float kk = 1.0 / dot(b, b);
	float kx = kk * dot(a, b);
	float ky = kk * (2.0 * dot(a, a) + dot(d, b)) / 3.0;
	float kz = kk * dot(d, a);
	float m = ky - kx * kx;
	float q = kx * (2.0 * kx * kx - 3.0 * ky) + kz;
	float h = q * q + 4.0 * m * m * m;
	if (h >= 0.0) {
		h = sqrt(h);
		vec2 x = (vec2(h, -h) - q) * 0.5;
		vec2 root = sign(x) * pow(abs(x), vec2(1.0 / 3.0));
		float t = clamp(root.x + root.y - kx, 0.0, 1.0);
		return vec2(length(d + (c + b * t) * t), t);
	}
	float z = sqrt(-m);
	float v = acos(clamp(q / (m * z * 2.0), -1.0, 1.0)) / 3.0;
	float cv = cos(v);
	float sv = sin(v) * 1.732050808;
	vec2 t = clamp(vec2(cv + cv, -sv - cv) * z - kx, 0.0, 1.0);
	vec2 near = vec2(length(d + (c + b * t.x) * t.x), t.x);
	vec2 far = vec2(length(d + (c + b * t.y) * t.y), t.y);
	return near.x < far.x ? near : far;
}

struct Look {
	vec3 color;
	float rough;
	float metal;
	float skin;
	float fuzz;
	float gem;
	vec3 glow;
};

Look matte(vec3 color, float rough) {
	return Look(color, rough, 0.0, 0.0, 0.0, 0.0, vec3(0.0));
}

Look metal(vec3 color, float rough) {
	return Look(color, rough, 1.0, 0.0, 0.0, 0.0, vec3(0.0));
}

Look aged_metal(vec3 color, vec3 p, float edge) {
	float stain = cloud(p * 5.0 + 3.0);
	float scratch = smoothstep(0.62, 0.75, grain(p * vec3(60.0, 9.0, 60.0)));
	float grime = smoothstep(0.60, 0.30, cloud(p * 2.6 + 21.0));
	vec3 tone = color * mix(0.34, 1.05, smoothstep(0.28, 0.60, stain)) * mix(1.0, 0.45, grime);
	tone = mix(tone, vec3(0.19, 0.105, 0.055), smoothstep(0.52, 0.66, cloud(p * 8.0 + 40.0)) * 0.75);
	tone = mix(tone, color * 1.35, clamp(edge, 0.0, 1.0) * 0.8);
	Look look = metal(tone + scratch * 0.07, mix(0.56, 0.34, smoothstep(0.3, 0.6, stain)));
	look.rough = mix(look.rough, 0.24, clamp(edge, 0.0, 1.0));
	return look;
}

Look aged_leather(vec3 color, vec3 p, float edge) {
	float stain = cloud(p * 4.0 + 11.0);
	vec3 tone = color * mix(0.55, 1.25, smoothstep(0.25, 0.65, stain));
	tone = mix(tone, color * 1.9 + 0.03, clamp(edge, 0.0, 1.0) * 0.55);
	return matte(tone, 0.52);
}

float get_cloth_relief(vec3 p) {
	float folds = sin(p.x * 17.0 + 5.0 * cloud(p * 1.7) + p.y * 6.0);
	return folds * 0.013 + cloud(p * 4.0) * 0.016 + grain(p * 150.0) * 0.0011;
}

Look get_cloth(vec3 color, vec3 p, float edge) {
	float stain = smoothstep(0.25, 0.7, cloud(p * 4.0));
	Look look = matte(color * mix(0.30, 1.25, stain) + color * edge * 0.9, 0.9);
	look.fuzz = 0.45;
	return look;
}

Look get_gem(vec3 tint, vec3 p, vec3 n, float strength) {
	Look look = matte(tint * 0.25, 0.08);
	look.gem = 1.0;
	float passing = pow(clamp(dot(n, vec3(0.42, -0.58, 0.70)), 0.0, 1.0), 3.0);
	float flaws = 0.45 + 1.1 * cloud(p * 13.0 + n * 3.0);
	look.glow = tint * (0.10 + passing * 1.5) * flaws * strength;
	return look;
}

float get_comb(vec3 from_root, float fineness, float seed) {
	float away = length(from_root);
	vec3 way = from_root / max(away, 0.001);
	return grain(vec3(way.xy * fineness, away * 3.6 + seed + way.z * 9.0));
}

float get_strands(vec3 p, float fineness, float seed) {
	float wave = sin(p.y * 11.0 + p.x * 7.0 + seed) * 0.03;
	return grain(vec3((p.x + wave) * fineness, p.y * fineness * 0.09, (p.z + wave) * fineness * 0.6) + seed);
}

vec3 mirror(vec3 p) {
	return vec3(abs(p.x), p.yz);
}

float get_leather_relief(vec3 p) {
	float crease = smoothstep(0.10, 0.0, abs(cloud(p * vec3(3.0, 7.0, 3.0)) - 0.48)) * 0.007;
	return grain(p * 85.0) * 0.0022 + cloud(p * 7.0) * 0.012 - crease;
}

float get_metal_relief(vec3 p) {
	return cloud(p * 6.0) * 0.007;
}

Look get_hair(vec3 dark, vec3 light, vec3 p, float seed) {
	Look look = matte(mix(dark, light, get_strands(p, 75.0, seed) * 0.6 + get_strands(p, 24.0, seed + 5.0) * 0.4), 0.45);
	look.fuzz = 0.5;
	return look;
}

Look get_bone(vec3 p, float edge) {
	float stain = cloud(p * 7.0 + 2.0);
	vec3 color = mix(vec3(0.20, 0.13, 0.07), vec3(0.72, 0.62, 0.45), smoothstep(0.30, 0.58, stain));
	return matte(color + edge * 0.10, 0.5);
}

float stroke(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}
