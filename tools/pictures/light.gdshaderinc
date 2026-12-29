const vec3 KEY_LIGHT = vec3(-0.56, 0.62, 0.55);
const vec3 KEY_COLOR = vec3(3.7, 2.8, 1.9);
const vec3 RIM_LIGHT = vec3(0.80, 0.30, -0.52);
const vec3 RIM_COLOR = vec3(2.3, 3.3, 4.8);
const vec3 LEFT_RIM_LIGHT = vec3(-0.82, 0.25, -0.5);
const vec3 LEFT_RIM_COLOR = vec3(1.5, 1.1, 0.75);
const float EYE_DISTANCE = 6.0;

vec3 surroundings(vec3 r, float rough) {
	float soft = mix(0.05, 0.5, rough);
	float window = smoothstep(0.80 - soft, 0.92 + soft * 0.2, dot(r, normalize(vec3(-0.6, 0.6, 0.55))));
	float cold = smoothstep(0.72 - soft, 0.95 + soft * 0.2, dot(r, normalize(vec3(0.95, 0.15, 0.05))));
	vec3 dim = mix(vec3(0.030, 0.026, 0.024), vec3(0.075, 0.09, 0.12), smoothstep(-0.4, 0.7, r.y));
	return dim + vec3(1.9, 1.4, 0.9) * window + vec3(0.6, 0.85, 1.2) * cold;
}

vec3 get_normal(vec3 p, float part) {
	const vec2 SIDE = vec2(1.0, -1.0);
	const float REACH = 0.0022;
	return normalize(
		SIDE.xyy * (map(p + SIDE.xyy * REACH).x + relief(p + SIDE.xyy * REACH, part))
		+ SIDE.yyx * (map(p + SIDE.yyx * REACH).x + relief(p + SIDE.yyx * REACH, part))
		+ SIDE.yxy * (map(p + SIDE.yxy * REACH).x + relief(p + SIDE.yxy * REACH, part))
		+ SIDE.xxx * (map(p + SIDE.xxx * REACH).x + relief(p + SIDE.xxx * REACH, part)));
}

float get_shadow(vec3 p, vec3 direction, float softness) {
	float lit = 1.0;
	float t = 0.02;
	for (int i = 0; i < 44; i++) {
		float d = map(p + direction * t).x;
		lit = min(lit, 0.5 + 0.5 * d * softness / t);
		if (lit < 0.0 || t > 2.6) {
			break;
		}
		t += clamp(d * 0.8, 0.012, 0.12);
	}
	lit = clamp(lit, 0.0, 1.0);
	return lit * lit * (3.0 - 2.0 * lit);
}

float get_openness(vec3 p, vec3 n) {
	float covered = 0.0;
	float weight = 1.0;
	for (int i = 1; i <= 6; i++) {
		float h = 0.012 + 0.035 * float(i);
		covered += max(h - map(p + n * h).x, 0.0) * weight;
		weight *= 0.78;
	}
	return clamp(1.0 - covered * 2.6, 0.0, 1.0);
}

float get_edge(vec3 p, vec3 n) {
	const float DEPTH = 0.022;
	return clamp((map(p - n * DEPTH).x + DEPTH) / DEPTH * 1.6 - 0.15, 0.0, 1.0);
}

float get_highlight(vec3 n, vec3 v, vec3 l, float rough) {
	vec3 h = normalize(v + l);
	float a = rough * rough;
	float nh = max(dot(n, h), 0.0);
	float d = nh * nh * (a * a - 1.0) + 1.0;
	float k = a * 0.5 + 0.02;
	float nl = max(dot(n, l), 0.0);
	float nv = max(dot(n, v), 0.03);
	return a * a / (3.14159 * d * d) * 0.25 / ((nl * (1.0 - k) + k) * (nv * (1.0 - k) + k)) * nl;
}

vec3 get_light(Look look, vec3 n, vec3 v, vec3 l, vec3 color, float lit) {
	float facing = dot(n, l);
	vec3 wrap = look.skin * vec3(0.32, 0.12, 0.07) + look.fuzz * 0.22;
	vec3 diffuse = max((facing + wrap) / (1.0 + wrap), 0.0) * look.color * (1.0 - look.metal);
	vec3 mirror = mix(vec3(0.04 + 0.22 * look.gem), look.color, look.metal);
	vec3 shine = mirror * get_highlight(n, v, l, look.rough) * (1.0 - look.fuzz * 0.8);
	return (diffuse * 0.5 + shine) * color * lit;
}

vec3 grade(vec3 color) {
	color *= 1.18;
	color = color * (2.51 * color + 0.03) / (color * (2.43 * color + 0.59) + 0.14);
	color = pow(clamp(color, 0.0, 1.0), vec3(1.0 / 2.2));
	float gray = dot(color, vec3(0.3, 0.59, 0.11));
	return mix(vec3(gray), color, 0.90);
}

vec3 shade(vec3 p, float part, vec3 v) {
	vec3 n = get_normal(p, part);

	float edge = get_edge(p, n);
	float open = get_openness(p, n);
	Look look = paint(p, n, part, edge);
	open = mix(open, 1.0, look.fuzz * 0.35);
	float lift = 0.006 + 0.022 * look.fuzz;
	vec3 key = normalize(KEY_LIGHT);
	vec3 rim = normalize(RIM_LIGHT);
	vec3 left_rim = normalize(LEFT_RIM_LIGHT);
	float key_lit = get_shadow(p + n * lift, key, 9.0);
	float rim_lit = get_shadow(p + n * lift, rim, 7.0);
	vec3 color = get_light(look, n, v, key, KEY_COLOR, key_lit);
	color += get_light(look, n, v, rim, RIM_COLOR, rim_lit);
	color += get_light(look, n, v, left_rim, LEFT_RIM_COLOR, open);
	vec3 sky = mix(vec3(0.15, 0.115, 0.095), vec3(0.28, 0.32, 0.41), n.y * 0.5 + 0.5);
	color += look.color * (1.0 - look.metal) * sky * open * 0.9;
	vec3 r = reflect(-v, n);
	float fresnel = pow(1.0 - max(dot(n, v), 0.0), 5.0);
	vec3 mirror = mix(vec3(0.04 + 0.22 * look.gem), look.color, look.metal);
	mirror += (1.0 - mirror) * fresnel * (1.0 - look.rough) * 0.6;
	color += surroundings(r, look.rough) * mirror * open * mix(0.45, 1.0, key_lit) * (1.0 - look.fuzz);
	color += look.fuzz * look.color * pow(1.0 - max(dot(n, v), 0.0), 3.0) * vec3(0.5, 0.6, 0.8) * open;
	return color * mix(0.55, 1.0, open) + look.glow;
}

vec4 render(vec2 uv) {
	vec2 screen = (uv * 2.0 - 1.0) * vec2(1.0, -1.0);
	vec3 eye = vec3(FRAME.xy, EYE_DISTANCE);
	vec3 ray = normalize(vec3(screen * FRAME.z, -EYE_DISTANCE));
	float t = EYE_DISTANCE - 1.7;
	vec2 found = vec2(1.0, 0.0);
	for (int i = 0; i < 200; i++) {
		found = map(eye + ray * t);
		if (found.x < 0.0008 || t > EYE_DISTANCE + 1.9) {
			break;
		}
		t += found.x * 0.7;
	}
	if (found.x > 0.004) {
		return vec4(0.0);
	}
	float fall = mix(1.0, smoothstep(-1.25, -0.15, screen.y), FALLOFF);
	return vec4(grade(shade(eye + ray * t, found.y, -ray) * fall), 1.0);
}
