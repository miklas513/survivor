const float VIEW_WIDTH = 1.25;
const float VIEW_SOFTNESS = 0.7;
const float HERO_MIDDLE = 1.0;
const float LEAST_HEIGHT = 0.7;
const float LEAST_COVER = 0.22;

float get_dither(vec2 pixel) {
	return fract(52.9829189 * fract(dot(floor(pixel), vec2(0.06711056, 0.00583715))));
}

bool is_hiding_hero(vec3 spot, vec3 eye, vec2 pixel) {
	if (IN_SHADOW_PASS || spot.y < LEAST_HEIGHT) {
		return false;
	}
	vec3 hero = hero_position + vec3(0.0, HERO_MIDDLE, 0.0);
	vec3 way = hero - eye;
	float share = dot(spot - eye, way) / dot(way, way);
	if (share > 0.97) {
		return false;
	}
	float away = length(spot - eye - way * share);
	float cover = mix(LEAST_COVER, 1.0, smoothstep(VIEW_WIDTH - VIEW_SOFTNESS, VIEW_WIDTH, away));
	return cover < get_dither(pixel);
}
