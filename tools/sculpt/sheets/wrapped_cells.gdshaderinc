vec2 get_edges(vec2 uv, float cells, float seed, out vec2 nearest) {
	vec2 cell = floor(uv * cells);
	float first = 9.0;
	float second = 9.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 place = cell + vec2(float(x), float(y));
			vec2 id = mod(place, cells) + seed;
			float away = length(uv * cells - place - 0.1 - 0.8 * hash22(id));
			if (away < first) {
				second = first;
				first = away;
				nearest = id;
			} else {
				second = min(second, away);
			}
		}
	}
	return vec2(first, second);
}
