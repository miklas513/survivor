#include "../pictures/shapes.gdshaderinc"

uniform sampler2D pieces : filter_nearest, repeat_disable;
uniform int piece_count;

const int EGG = 0;
const int LIMB = 1;
const int BLOCK = 2;
const int HOOP = 3;
const int BLADE = 4;
const int SPAR = 6;

const int SKIN = 0;
const int METAL = 1;
const int CLOTH = 2;
const int LEATHER = 3;
const int FUR = 4;
const int BONE = 5;
const int BARK = 6;
const int GLOW = 7;
const int STONE = 8;
const int MAIL = 9;
const int MOSS = 10;
const int VOID = 11;
const int SCALES = 12;
const int CRYSTAL = 13;
const int FLAME = 14;
const int WING = 15;
const int CRAG = 16;
const int MINERAL = 17;
const int MEMBRANE = 18;
const int SNOW = 19;
const int FROSTED = 20;
const int FIRE = 21;

struct Piece {
	vec3 center;
	int shape;
	vec4 turn;
	vec4 size;
	vec3 color;
	int surface;
	float blend;
	bool is_carving;
	vec2 folds;
	float relief;
	float reach;
};

vec3 unturn(vec4 turn, vec3 v) {
	vec3 t = 2.0 * cross(-turn.xyz, v);
	return v + turn.w * t + cross(-turn.xyz, t);
}

float get_fold(float angle, float height, vec2 folds) {
	return (sin(angle * folds.x + sin(angle * 2.0) * 0.9 + height * 0.8) * 0.65
		+ sin(angle * (folds.x * 0.5 + 1.5) + 1.3) * 0.35) * folds.y;
}

float get_chance(int index, float seed) {
	return fract(sin(float(index) * 4.137 + seed * 1.713) * 17.3);
}

float get_corner_cut(vec3 q, vec3 size, float seed) {
	float cut = -1000.0;
	for (int i = 0; i < 8; i++) {
		vec3 way = vec3(i % 2 == 0 ? 1.0 : -1.0, (i >> 1) % 2 == 0 ? 1.0 : -1.0, i < 4 ? 1.0 : -1.0);
		way = normalize(way * (0.3 + vec3(get_chance(i, seed), get_chance(i + 8, seed), get_chance(i + 16, seed))));
		cut = max(cut, dot(q, way) - dot(size, abs(way)) * mix(0.58, 0.96, get_chance(i + 24, seed)));
	}
	return cut;
}

vec2 get_spar(vec3 q, vec4 size, vec2 folds) {
	float stretch = size.z / size.x;
	q.z /= stretch;
	float height = 2.0 * size.y * size.w;
	vec3 apex = vec3((get_chance(30, folds.x) - 0.5) * size.x, size.y, (get_chance(31, folds.x) - 0.5) * size.x);
	float narrowing = mix(1.0, 0.80, clamp(q.y / size.y * 0.5 + 0.5, 0.0, 1.0));
	vec2 wall = vec2(abs(q.y) - size.y, 0.0);
	for (int i = 0; i < 6; i++) {
		float angle = (float(i) + 0.5 * get_chance(i, folds.x)) * 6.2831853 / 6.0;
		vec3 way = vec3(cos(angle), 0.0, sin(angle));
		float side = dot(q, way) - size.x * mix(0.68, 0.98, get_chance(i + 6, folds.x)) * narrowing;
		wall = side > wall.x ? vec2(side, float(i + 1)) : wall;
		float roof = dot(q - apex, normalize(vec3(way.x * height, size.x, way.z * height)));
		wall = roof > wall.x ? vec2(roof, float(i + 7)) : wall;
	}
	if (folds.y > 0.5) {
		vec3 lean = normalize(vec3(get_chance(20, folds.x) - 0.5, 1.0, get_chance(21, folds.x) - 0.5));
		float broken = dot(q - vec3(0.0, size.y - height * 0.9, 0.0), lean);
		wall = broken > wall.x ? vec2(broken, 13.0) : wall;
	}
	return vec2(wall.x * min(1.0, stretch), wall.y);
}

float measure(int shape, vec3 q, vec4 size, vec2 folds) {
	if (shape == EGG) {
		float near = length(q / size.xyz);
		float far = length(q / (size.xyz * size.xyz));
		return near * (near - 1.0) / max(far, 0.0001);
	}
	if (shape == LIMB) {
		q.z /= size.w;
		float along = clamp(q.y / (2.0 * size.y) + 0.5, 0.0, 1.0);
		q.y -= (along - 0.5) * 2.0 * size.y;
		return (length(q) - mix(size.x, size.z, along)) * min(1.0, size.w);
	}
	if (shape == BLOCK) {
		float share = mix(1.0, size.w, clamp(q.y / size.y * 0.5 + 0.5, 0.0, 1.0));
		vec3 wall = abs(vec3(q.x / share, q.y, q.z / share)) - size.xyz + folds.x;
		float walls = (length(max(wall, 0.0)) + min(max(wall.x, max(wall.y, wall.z)), 0.0) - folds.x) * min(1.0, share);
		return folds.y > 0.5 ? max(walls, get_corner_cut(q, size.xyz, folds.y)) : walls;
	}
	if (shape == HOOP) {
		float stretch = size.z / size.x;
		return (length(vec2(length(vec2(q.x, q.z / stretch)) - size.x, q.y)) - size.y) * min(1.0, stretch);
	}
	if (shape == BLADE) {
		float up = clamp(q.y / size.y * 0.5 + 0.5, 0.0, 1.0);
		float width = size.x * (1.0 - smoothstep(1.0 - size.w, 1.0, up)) + 0.001;
		vec2 slope = normalize(vec2(size.z, width));
		return max(dot(abs(q.xz), slope) - width * slope.x, abs(q.y) - size.y);
	}
	if (shape == SPAR) {
		return get_spar(q, size, folds).x;
	}
	q.z /= size.w;
	float height = clamp(q.y / size.y * 0.5 + 0.5, 0.0, 1.0);
	float radius = mix(size.x, size.z, height);
	radius += get_fold(atan(q.z, q.x), height, folds) * (1.0 - height * 0.85);
	return max(length(q.xz) - radius, abs(q.y) - size.y) * min(1.0, size.w) * 0.75;
}

float melt(float a, float b, float radius) {
	if (radius <= 0.0) {
		return min(a, b);
	}
	float share = max(radius - abs(a - b), 0.0) / radius;
	return min(a, b) - share * share * radius * 0.25;
}

const int MOST_NEAR = 72;

struct Region {
	int pieces[MOST_NEAR];
	int count;
};

Region get_region(vec3 p, float around, float group) {
	Region region;
	region.count = 0;
	for (int i = 0; i < piece_count && region.count < MOST_NEAR; i++) {
		vec4 head = texelFetch(pieces, ivec2(0, i), 0);
		vec4 extra = texelFetch(pieces, ivec2(5, i), 0);
		if ((group >= 0.0 && abs(extra.z - group) > 0.5) || length(p - head.xyz) - extra.y > around) {
			continue;
		}
		vec4 mode = texelFetch(pieces, ivec2(4, i), 0);
		vec4 size = texelFetch(pieces, ivec2(2, i), 0);
		if (measure(int(head.w), unturn(texelFetch(pieces, ivec2(1, i), 0), p - head.xyz), size, mode.zw) * 0.7 < around + mode.x) {
			region.pieces[region.count] = i;
			region.count++;
		}
	}
	return region;
}

vec2 map(vec3 p, Region region) {
	float d = 1000.0;
	float nearest = 1000.0;
	float found = 0.0;
	for (int k = 0; k < region.count; k++) {
		int i = region.pieces[k];
		vec4 head = texelFetch(pieces, ivec2(0, i), 0);
		vec4 mode = texelFetch(pieces, ivec2(4, i), 0);
		float reach = texelFetch(pieces, ivec2(5, i), 0).y;
		if (length(p - head.xyz) - reach > abs(d) + mode.x) {
			continue;
		}
		vec4 turn = texelFetch(pieces, ivec2(1, i), 0);
		vec4 size = texelFetch(pieces, ivec2(2, i), 0);
		float other = measure(int(head.w), unturn(turn, p - head.xyz), size, mode.zw);
		if (mode.y > 0.5) {
			float cut = -melt(-d, other, mode.x);
			if (-other > d) {
				found = float(i);
				nearest = cut;
			}
			d = cut;
		} else {
			if (other < nearest || other < d) {
				found = float(i);
				nearest = other;
			}
			d = melt(d, other, mode.x);
		}
	}
	return vec2(d, found);
}

Piece get_piece(float found) {
	int i = int(found);
	vec4 head = texelFetch(pieces, ivec2(0, i), 0);
	vec4 paint = texelFetch(pieces, ivec2(3, i), 0);
	vec4 mode = texelFetch(pieces, ivec2(4, i), 0);
	vec4 extra = texelFetch(pieces, ivec2(5, i), 0);
	return Piece(head.xyz, int(head.w), texelFetch(pieces, ivec2(1, i), 0), texelFetch(pieces, ivec2(2, i), 0),
		paint.rgb, int(paint.w), mode.x, mode.y > 0.5, mode.zw, extra.x, extra.y);
}

vec3 get_local(Piece piece, vec3 p) {
	return unturn(piece.turn, p - piece.center);
}
