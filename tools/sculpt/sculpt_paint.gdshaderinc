uniform float grain_scale = 2.6;

const float SCALE_WIDTH = 0.150;
const float FIRE_COOLING = 0.34;
const vec3 SNOW_COLOR = vec3(0.190, 0.212, 0.240);

float get_strand_noise(vec3 q, float fineness, float seed) {
	float bend = sin(q.y * 14.0 + seed) * 0.02 + cloud(q * 6.0 + seed) * 0.05;
	return grain(vec3((q.x + bend) * fineness, q.y * fineness * 0.16, (q.z - bend) * fineness) + seed);
}

float get_rings(vec3 q) {
	float angle = atan(q.z, q.x) * max(length(q.xz), 0.02) * 95.0;
	float row = q.y * 95.0;
	vec2 cell = vec2(angle + step(1.0, mod(row, 2.0)) * 0.5, row);
	vec2 inside = fract(cell) - 0.5;
	return smoothstep(0.16, 0.0, abs(length(inside) - 0.33));
}

float get_wing_veins(vec3 q) {
	float fan = atan(q.x, q.y + 0.32) * 9.0;
	float across = length(vec2(q.x, q.y + 0.32)) * 16.0;
	return max(smoothstep(0.14, 0.03, abs(fract(fan) - 0.5)), smoothstep(0.10, 0.02, abs(fract(across + sin(fan * 3.0) * 0.2) - 0.5)) * 0.6);
}

float get_rock_split(vec3 s, float seed) {
	float wide = abs(cloud(s * vec3(1.5, 2.1, 1.5) + seed * 1.3) - 0.5);
	float thin = abs(cloud(s * 3.6 + seed + 17.0) - 0.5);
	return max(smoothstep(0.026, 0.006, wide), smoothstep(0.012, 0.002, thin) * 0.6);
}

float get_layers(vec3 q, float seed) {
	return cloud(vec3(q.x * 2.5, q.y * 20.0 + cloud(q * 6.0 + seed) * 1.6, q.z * 2.5) + seed);
}

float get_flaw(vec3 s, float seed) {
	return smoothstep(0.020, 0.0, abs(cloud(s * vec3(2.6, 1.5, 2.6) + seed) - 0.5));
}

struct Scale {
	float height;
	float chance;
	float tip;
};

Scale get_scale(vec3 q, Piece piece) {
	float count = clamp(floor(6.2831853 * piece.size.x / SCALE_WIDTH), 7.0, 40.0);
	vec2 grid = vec2((atan(q.x, q.z) / 6.2831853 + 0.5) * count, q.y / (SCALE_WIDTH * 0.80));
	float row = floor(grid.y);
	float along = grid.y - row;
	float shift = mod(row, 2.0) * 0.5;
	float across = fract(grid.x + shift) - 0.5;
	float inside = across * across * 3.6 + along * along;
	if (inside < 1.0) {
		float ridge = smoothstep(0.16, 0.0, abs(across));
		return Scale(0.35 + along * 0.65 + ridge * 0.12, hash11(mod(floor(grid.x + shift), count) * 1.7 + row * 5.3), smoothstep(0.62, 0.98, inside));
	}
	float next = row + 1.0;
	float other = grid.x + mod(next, 2.0) * 0.5;
	return Scale(0.10 * along, hash11(mod(floor(other), count) * 1.7 + next * 5.3), -smoothstep(1.35, 1.0, inside));
}

float relief(vec3 p, Piece piece) {
	vec3 q = get_local(piece, p);
	vec3 s = p * grain_scale;
	float seed = piece.center.x * 7.0 + piece.center.y * 3.0;
	float height = 0.0;
	if (piece.surface == SKIN) {
		height = cloud(s * 7.0) * 0.006 + smoothstep(0.08, 0.0, abs(cloud(s * vec3(5.0, 9.0, 5.0)) - 0.47)) * -0.005;
	} else if (piece.surface == METAL) {
		height = cloud(s * 5.0) * 0.006;
	} else if (piece.surface == CLOTH) {
		float hang = cloud(s * vec3(1.2, 0.5, 1.2) + seed);
		float folds = sin(q.x * 52.0 + 9.0 * hang) * 0.5 + sin(q.x * 24.0 + 7.0 * hang + 1.0);
		height = folds * 0.0060 + cloud(s * 4.0) * 0.010;
	} else if (piece.surface == LEATHER) {
		height = cloud(s * 6.0) * 0.008 - smoothstep(0.10, 0.0, abs(cloud(s * vec3(3.0, 7.0, 3.0)) - 0.48)) * 0.005;
	} else if (piece.surface == FUR) {
		height = (get_strand_noise(q, 95.0, seed) * 0.6 + get_strand_noise(q, 42.0, seed + 4.0)) * 0.016;
	} else if (piece.surface == BONE) {
		height = cloud(s * 6.0) * 0.007 - smoothstep(0.05, 0.0, abs(cloud(s * 4.0 + 9.0) - 0.5)) * 0.006;
	} else if (piece.surface == BARK) {
		float groove = abs(grain(vec3(q.x * 34.0, q.y * 6.0, q.z * 34.0) + seed + cloud(s * 2.0) * 2.0) - 0.5) * 2.0;
		height = groove * 0.022 + cloud(s * 6.0) * 0.012;
	} else if (piece.surface == STONE) {
		height = cloud(s * 2.2) * 0.035 + cloud(s * 8.0) * 0.010;
	} else if (piece.surface == CRAG || piece.surface == FROSTED) {
		height = cloud(s * 5.0) * 0.010 + get_layers(q, seed) * 0.016 - get_rock_split(s, seed) * 0.022;
		return height * min(piece.relief, 1.0);
	} else if (piece.surface == MINERAL) {
		height = (get_chance(int(get_spar(q, piece.size, piece.folds).y), 2.0) * 0.004 + sin(q.y * 150.0) * 0.0006) - get_flaw(s, seed) * 0.004;
	} else if (piece.surface == MAIL) {
		height = get_rings(q) * 0.007;
	} else if (piece.surface == MOSS) {
		height = cloud(s * 11.0) * 0.028 + grain(s * 40.0) * 0.006;
	} else if (piece.surface == FLAME) {
		height = cloud(s * vec3(9.0, 9.0, 5.0)) * 0.02;
	} else if (piece.surface == FIRE) {
		return cloud(s * vec3(9.0, 3.0, 9.0) + seed) * 0.016;
	} else if (piece.surface == WING) {
		height = get_wing_veins(q) * 0.003;
	} else if (piece.surface == SCALES) {
		height = get_scale(q, piece).height * 0.020 + cloud(s * 6.0) * 0.004;
	} else if (piece.surface == MEMBRANE) {
		height = smoothstep(0.05, 0.0, abs(cloud(s * 2.2 + seed) - 0.5)) * 0.007 + cloud(s * 5.0) * 0.012;
	} else if (piece.surface == SNOW) {
		height = cloud(s * vec3(2.0, 6.0, 3.6)) * 0.030 + grain(s * 34.0) * 0.004;
	}
	return height * piece.relief;
}

Look paint(vec3 p, vec3 n, Piece piece, float edge) {
	vec3 q = get_local(piece, p);
	vec3 s = p * grain_scale;
	vec3 color = piece.color;
	float seed = piece.center.x * 7.0 + piece.center.y * 3.0;
	float stain = smoothstep(0.28, 0.66, cloud(s * 3.0 + seed));
	if (piece.surface == METAL) {
		return aged_metal(color, s, edge);
	}
	if (piece.surface == MAIL) {
		Look look = metal(color * mix(0.16, 1.1, get_rings(q)) * mix(0.55, 1.1, stain), 0.5);
		look.metal = 0.7;
		return look;
	}
	if (piece.surface == CLOTH) {
		float hang = cloud(s * vec3(1.2, 0.5, 1.2) + seed);
		float folds = sin(q.x * 52.0 + 9.0 * hang) * 0.35 + sin(q.x * 24.0 + 7.0 * hang + 1.0) * 0.65;
		vec3 tone = color * mix(0.72, 1.12, stain) * mix(0.55, 1.15, smoothstep(-0.9, 0.7, folds));
		float rags = clamp(piece.relief - 1.0, 0.0, 1.0);
		tone = mix(tone, vec3(0.030, 0.021, 0.015), rags * smoothstep(0.46, 0.62, cloud(s * 2.3 + 41.0)) * 0.85);
		tone = mix(tone, vec3(0.085, 0.012, 0.010), rags * smoothstep(0.57, 0.66, cloud(s * 1.9 + 77.0)) * 0.8);
		Look look = matte(tone + color * edge * 0.6, 0.95);
		look.fuzz = 0.4;
		return look;
	}
	if (piece.surface == LEATHER) {
		Look look = aged_leather(color, s, edge);
		look.metal = 0.12;
		return look;
	}
	if (piece.surface == FUR) {
		float strand = get_strand_noise(q, 95.0, seed) * 0.55 + get_strand_noise(q, 42.0, seed + 4.0) * 0.45;
		vec3 coat = color * mix(0.25, 1.65, smoothstep(0.2, 0.8, strand)) * mix(0.75, 1.1, stain);
		float matted = clamp(piece.relief - 1.0, 0.0, 1.0) * smoothstep(0.44, 0.60, cloud(s * 2.1 + 23.0));
		return matte(mix(coat, vec3(0.040, 0.027, 0.018) * mix(0.5, 1.5, strand), matted * 0.85), 0.9);
	}
	if (piece.surface == BONE) {
		float crack = smoothstep(0.05, 0.0, abs(cloud(s * 4.0 + 9.0) - 0.5));
		vec3 tone = mix(color * vec3(0.42, 0.33, 0.22), color, smoothstep(0.24, 0.56, cloud(s * 4.0 + seed)));
		return matte(tone * mix(1.0, 0.45, crack) + color * edge * 0.25, 0.7);
	}
	if (piece.surface == BARK) {
		float groove = abs(grain(vec3(q.x * 34.0, q.y * 6.0, q.z * 34.0) + seed + cloud(s * 2.0) * 2.0) - 0.5) * 2.0;
		vec3 tone = color * mix(0.35, 1.35, groove) * mix(0.7, 1.15, stain);
		float moss = smoothstep(0.50, 0.62, cloud(s * 2.4 + 5.0)) * smoothstep(-0.1, 0.7, n.y) * smoothstep(0.35, 0.5, piece.relief);
		return matte(mix(tone, vec3(0.055, 0.085, 0.024), moss * 0.85) + color * edge * 0.3, 0.95);
	}
	if (piece.surface == GLOW) {
		Look look = matte(color, 0.4);
		look.glow = color;
		return look;
	}
	if (piece.surface == STONE) {
		vec3 tone = color * mix(0.45, 1.2, stain) * mix(0.8, 1.15, cloud(s * 14.0));
		float moss = smoothstep(0.44, 0.58, cloud(s * 1.7 + 5.0)) * smoothstep(0.1, 0.75, n.y) * smoothstep(0.35, 0.8, piece.relief);
		return matte(mix(tone + color * edge * 0.35, vec3(0.06, 0.095, 0.026) * mix(0.6, 1.4, grain(s * 50.0)), moss), 0.9);
	}
	if (piece.surface == MOSS) {
		return matte(color * mix(0.35, 1.7, cloud(s * 11.0)) * mix(0.7, 1.2, grain(s * 45.0)), 1.0);
	}
	if (piece.surface == CRYSTAL) {
		float facet = 0.5 + 0.5 * dot(n, normalize(vec3(0.45, 0.8, 0.4)));
		float flaw = smoothstep(0.10, 0.0, abs(cloud(s * vec3(3.0, 1.6, 3.0) + seed) - 0.5));
		Look look = matte(color * mix(0.32, 1.25, facet * facet) + color * edge * 0.7 + flaw * color * 0.35, 0.2);
		look.metal = 0.3;
		look.glow = color * 0.5;
		return look;
	}
	if (piece.surface == CRAG || piece.surface == FROSTED) {
		float own = hash11(seed * 3.7);
		float layers = get_layers(q, seed);
		float split = get_rock_split(s, seed);
		vec3 tone = color * mix(0.62, 1.35, own) * mix(vec3(1.10, 0.96, 0.84), vec3(0.88, 0.98, 1.08), hash11(seed * 5.1));
		tone *= mix(0.50, 1.35, smoothstep(0.25, 0.75, layers)) * mix(0.90, 1.08, grain(s * 26.0)) * mix(0.62, 1.12, 0.5 + 0.5 * dot(n, normalize(vec3(0.5, 0.7, 0.35))));
		float dust = smoothstep(0.45, 0.95, n.y) * smoothstep(0.30, 0.62, cloud(s * 4.0 + 3.0));
		tone = mix(tone, vec3(dot(color, vec3(0.45))) * vec3(1.35, 1.18, 0.95) + 0.035, dust * 0.55);
		tone += color * edge * mix(0.25, 1.1, cloud(s * 6.0));
		if (piece.surface == FROSTED) {
			float lying = smoothstep(0.52, 0.80, n.y + (cloud(s * 1.1 + 11.0) - 0.5) * 0.7);
			vec3 frost = SNOW_COLOR * mix(0.55, 1.10, cloud(s * 5.0 + 2.0)) * mix(0.85, 1.1, grain(s * 40.0));
			return matte(mix(tone * (1.0 - split * 0.88), frost, lying * piece.relief), 0.92);
		}
		float moss = clamp(piece.relief - 1.0, 0.0, 1.0) * smoothstep(0.47, 0.57, cloud(s * 1.8 + 5.0)) * smoothstep(-0.25, 0.45, n.y);
		tone = mix(tone, vec3(0.050, 0.075, 0.022) * mix(0.5, 1.6, grain(s * 50.0)), moss * 0.9);
		return matte(tone * (1.0 - split * 0.88), 0.95);
	}
	if (piece.surface == MINERAL) {
		float up = clamp(q.y / piece.size.y * 0.5 + 0.5, 0.0, 1.0);
		float face = get_chance(int(get_spar(q, piece.size, piece.folds).y), piece.folds.x + 3.0);
		float haze = cloud(s * 3.4 + seed);
		float clear = smoothstep(0.18, 0.92, up + (haze - 0.5) * 0.7);
		vec3 pale = mix(color, vec3(dot(color, vec3(0.3333))), 0.30) * 2.3 + 0.03;
		vec3 tone = mix(color * 0.16 + vec3(0.010, 0.009, 0.008), color, clear) * mix(0.14, 2.0, face * face);
		tone = mix(tone, pale, clamp(edge * mix(0.25, 0.75, up) + smoothstep(0.66, 1.02, up) * mix(0.15, 0.65, face), 0.0, 0.9));
		float flaw = get_flaw(s, seed);
		tone = mix(tone, mix(color * 0.10, pale, step(0.5, face)), flaw * 0.65);
		tone *= mix(0.72, 1.12, cloud(s * 11.0));
		Look look = matte(tone, 0.25);
		look.metal = mix(0.05, 0.60, face);
		look.glow = vec3(flaw * smoothstep(0.55, 0.62, haze) * smoothstep(0.7, 0.2, up));
		return look;
	}
	if (piece.surface == FLAME) {
		float heat = smoothstep(0.36, 0.62, cloud(s * vec3(7.0, 7.0, 4.0) + seed) + edge * 0.12);
		vec3 crust = color * vec3(0.22, 0.10, 0.08);
		Look look = matte(mix(crust, color * 1.25 + vec3(0.12, 0.08, 0.0) * heat, heat), 0.9);
		look.glow = vec3(heat);
		return look;
	}
	if (piece.surface == FIRE) {
		float along = clamp(q.y / piece.size.y * 0.5 + 0.5, 0.0, 1.0);
		float licks = cloud(s * vec3(8.0, 2.6, 8.0) + seed) - 0.5;
		float heat = clamp(piece.relief - along * FIRE_COOLING + licks * 1.1, 0.0, 1.0);
		vec3 ash = vec3(dot(color, vec3(0.3333)));
		vec3 tone = mix(mix(ash, color, 0.5) * 0.10, color, smoothstep(0.12, 0.55, heat));
		tone = mix(tone, mix(color, vec3(0.80, 0.84, 0.86), 0.80), smoothstep(0.52, 0.95, heat));
		Look look = matte(tone, 0.9);
		look.glow = vec3(smoothstep(0.05, 0.60, heat));
		return look;
	}
	if (piece.surface == WING) {
		float vein = get_wing_veins(q);
		float rim = smoothstep(0.80, 1.0, length(q.xy / piece.size.xy));
		float spot = smoothstep(0.09, 0.06, length(q.xy / piece.size.xy - vec2(0.0, 0.55)) * 0.35);
		vec3 tone = color * mix(0.7, 1.2, cloud(s * 6.0));
		tone = mix(tone, vec3(0.045, 0.040, 0.030), max(vein * 0.75, max(rim * 0.8, spot * 0.9)));
		return matte(tone, 0.6);
	}
	if (piece.surface == MEMBRANE) {
		float vein = smoothstep(0.038, 0.0, abs(cloud(s * 2.2 + seed) - 0.5));
		float branch = smoothstep(0.025, 0.0, abs(cloud(s * 6.5 + seed + 31.0) - 0.5));
		vec3 tone = color * mix(0.50, 1.30, stain) * mix(0.80, 1.15, cloud(s * 9.0));
		tone = mix(tone, color * vec3(0.42, 0.24, 0.26), max(vein * 0.9, branch * 0.5));
		tone = mix(tone, vec3(0.20, 0.165, 0.150), smoothstep(0.62, 0.74, cloud(s * 1.9 + 71.0)) * 0.45 * min(piece.relief, 1.0));
		return matte(tone + color * edge * 0.3, 0.7);
	}
	if (piece.surface == SNOW) {
		float drift = cloud(s * vec3(2.0, 6.0, 3.6));
		vec3 tone = color * mix(0.60, 1.15, drift) * mix(0.88, 1.08, grain(s * 34.0)) * mix(0.60, 1.05, smoothstep(-0.3, 0.8, n.y));
		tone = mix(tone, vec3(0.085, 0.070, 0.055), smoothstep(0.55, 0.70, cloud(s * 2.7 + 19.0)) * 0.55);
		return matte(tone, 0.95);
	}
	if (piece.surface == VOID) {
		return matte(color, 1.0);
	}
	if (piece.surface == SCALES) {
		Scale plate = get_scale(q, piece);
		vec3 tone = color * mix(0.72, 1.25, plate.chance * plate.chance) * mix(0.55, 1.15, stain) * mix(0.38, 1.15, plate.height);
		tone += vec3(dot(color, vec3(0.3333))) * 0.8 * max(plate.tip, 0.0) * mix(0.35, 1.0, plate.chance);
		tone *= 1.0 - 0.72 * max(-plate.tip, 0.0);
		tone = mix(tone, vec3(0.105, 0.080, 0.068) * mix(0.6, 1.2, plate.height), smoothstep(0.60, 0.68, cloud(s * 1.7 + 57.0)) * 0.75);
		Look look = matte(tone + color * edge * 0.25, 0.5);
		look.metal = 0.30 * plate.height;
		return look;
	}
	float vein = smoothstep(0.045, 0.0, abs(cloud(s * 2.6 + 31.0) - 0.5));
	vec3 tone = color * mix(0.52, 1.12, stain) * mix(1.0, 0.72, vein);
	tone = mix(tone, color * vec3(0.72, 0.42, 0.36), smoothstep(0.54, 0.68, cloud(s * 3.6 + 13.0)) * 0.6);
	return matte(tone + color * edge * 0.25, 0.8);
}
