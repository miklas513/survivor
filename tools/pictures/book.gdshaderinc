const vec3 BOOK_SIZE = vec3(0.56, 0.74, 0.16);

float get_book_cover(vec3 b) {
	float boards = block(vec3(b.x, b.y, abs(b.z) - BOOK_SIZE.z), vec3(BOOK_SIZE.xy, 0.036), 0.02);
	float spine = max(abs(length(vec2((b.x + BOOK_SIZE.x) * 1.6, b.z)) - BOOK_SIZE.z) - 0.036, max(b.x + BOOK_SIZE.x, abs(b.y) - BOOK_SIZE.y));
	float bands = max(abs(length(vec2((b.x + BOOK_SIZE.x) * 1.6, b.z)) - BOOK_SIZE.z - 0.02) - 0.045, max(b.x + BOOK_SIZE.x, abs(abs(b.y) - 0.36) - 0.045));
	return min(boards, min(spine, bands) * 0.8);
}

float get_book_pages(vec3 b) {
	return block(b + vec3(0.02, 0.0, 0.0), vec3(BOOK_SIZE.x - 0.04, BOOK_SIZE.y - 0.05, BOOK_SIZE.z), 0.01);
}

float get_book_corners(vec3 b) {
	vec2 from_corner = BOOK_SIZE.xy + 0.012 - vec2(b.x, abs(b.y));
	float triangle = max(from_corner.x + from_corner.y - 0.30, max(-from_corner.x, -from_corner.y));
	return max(triangle * 0.7, abs(abs(b.z) - BOOK_SIZE.z) - 0.052);
}

float get_book_frame(vec3 b) {
	vec2 q = abs(b.xy) - vec2(0.41, 0.59);
	return max(abs(max(q.x, q.y)) - 0.014, abs(b.z - BOOK_SIZE.z - 0.034) - 0.016);
}
