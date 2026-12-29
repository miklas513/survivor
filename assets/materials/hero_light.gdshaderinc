global uniform vec3 hero_position;

const float HERO_LIGHT_REACH = 6.5;
const vec3 HERO_LIGHT_COLOR = vec3(1.0, 0.62, 0.30);

float get_hero_light(vec3 place) {
	vec3 away = place - hero_position;
	float share = clamp(1.0 - dot(away, away) / (HERO_LIGHT_REACH * HERO_LIGHT_REACH), 0.0, 1.0);
	return share * share;
}
