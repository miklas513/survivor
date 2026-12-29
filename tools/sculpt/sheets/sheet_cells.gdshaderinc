const vec3 BONE = vec3(0.300, 0.255, 0.175);

struct Look {
	vec3 color;
	float height;
	float glow;
	float metal;
	float cover;
};

Look get_crack(vec2 p, vec3 fire) {
	Look look = Look(vec3(0.05, 0.02, 0.01), 0.0, 0.0, 0.0, 0.0);
	float away = 9.0;
	vec2 from = vec2(0.52, 0.02);
	for (int piece = 0; piece < 7; piece++) {
		float share = float(piece + 1) / 7.0;
		vec2 to = vec2(0.5 + (hash21(vec2(float(piece), 5.0)) - 0.5) * 0.34, share * 0.94 + 0.02);
		away = min(away, stroke(p, from, to, 0.026 * sin(share * 3.0) + 0.006, 0.026 * sin(share * 3.0) + 0.004));
		vec2 off = to + vec2((hash21(vec2(float(piece), 8.0)) - 0.5) * 0.75, 0.10);
		away = min(away, stroke(p, to, off, 0.013, 0.001));
		from = to;
	}
	away += (wrapped_cloud(p, 24.0, 91.0) - 0.5) * 0.020;
	look.cover = step(away, 0.022);
	float heat = smoothstep(0.010, -0.012, away);
	look.color = mix(vec3(0.030, 0.022, 0.020), fire, heat);
	look.glow = heat;
	look.height = smoothstep(-0.02, 0.02, away) * 0.03;
	return look;
}

void add_bone(inout Look look, vec2 p, vec2 a, vec2 b, float width) {
	float away = stroke(p, a, b, width, width * 0.8);
	vec2 side = normalize(vec2(a.y - b.y, b.x - a.x)) * width * 0.9;
	away = min(away, min(length(p - a - side), length(p - a + side)) - width * 1.25);
	away = min(away, min(length(p - b - side), length(p - b + side)) - width * 1.15);
	if (away < 0.0) {
		float dome = sqrt(clamp(-away / width, 0.0, 1.0));
		look = Look(BONE * mix(0.35, 1.0, dome) * mix(0.55, 1.15, wrapped_cloud(p, 40.0, 7.0)), 0.02 + dome * 0.05, 0.0, 0.0, 1.0);
	}
}

void add_skull(inout Look look, vec2 p, vec2 place, float turn) {
	vec2 q = turned(turn) * (p - place);
	float away = min(length(q / vec2(1.0, 1.08)) - 0.115, max(abs(q.x) - 0.062, abs(q.y - 0.125) - 0.055));
	if (away < 0.0) {
		float dome = sqrt(clamp(-away / 0.09, 0.0, 1.0));
		look = Look(BONE * mix(0.40, 1.1, dome) * mix(0.6, 1.15, wrapped_cloud(p, 32.0, 7.0)), 0.03 + dome * 0.09, 0.0, 0.0, 1.0);
		float sockets = min(length(vec2(abs(q.x) - 0.045, q.y - 0.035)) - 0.031, length((q - vec2(0.0, 0.088)) * vec2(1.6, 1.0)) - 0.016);
		float teeth = max(abs(q.y - 0.150) - 0.020, abs(fract(q.x * 38.0) - 0.5) * 0.026 - 0.004);
		look.color *= 1.0 - 0.92 * smoothstep(0.008, -0.006, min(sockets, teeth));
	}
}

Look get_bones(vec2 p) {
	Look look = Look(vec3(0.02), 0.0, 0.0, 0.0, 0.0);
	add_bone(look, p, vec2(0.12, 0.20), vec2(0.44, 0.34), 0.019);
	add_bone(look, p, vec2(0.52, 0.80), vec2(0.88, 0.62), 0.021);
	add_bone(look, p, vec2(0.18, 0.76), vec2(0.36, 0.90), 0.014);
	for (int rib = 0; rib < 5; rib++) {
		float share = float(rib) / 4.0;
		vec2 root = vec2(0.40 + share * 0.24, 0.40 + share * 0.10);
		add_bone(look, p, root, root + vec2(-0.09, 0.17 - share * 0.04), 0.009);
		add_bone(look, p, root, root + vec2(0.08, -0.16 + share * 0.05), 0.009);
	}
	add_bone(look, p, vec2(0.36, 0.38), vec2(0.70, 0.53), 0.016);
	add_skull(look, p, vec2(0.80, 0.26), 0.7);
	return look;
}

Look get_iron(vec2 p) {
	float rust = wrapped_cloud(p, 10.0, 131.0);
	return Look(mix(vec3(0.060, 0.060, 0.068), vec3(0.120, 0.050, 0.024), smoothstep(0.45, 0.65, rust)), rust * 0.03, 0.0, 1.0 - smoothstep(0.45, 0.65, rust), 1.0);
}

Look get_wax(vec2 p) {
	float drip = wrapped_cloud(vec2(p.x, p.y * 0.2), 12.0, 141.0);
	return Look(vec3(0.42, 0.33, 0.20) * mix(0.55, 1.1, drip), drip * 0.05, 0.0, 0.0, 1.0);
}

vec3 to_srgb(vec3 color) {
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
}
