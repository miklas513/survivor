float get_shard(vec3 s, float reach, float tail, float width) {
	vec2 q = abs(s.xz);
	float side = max(q.x * 0.866 + q.y * 0.5, q.y);
	float size = width * min(1.0, min((reach - s.y) / (reach * 0.62), (s.y + tail) / (tail * 0.75)));
	return (side - size) * 0.85;
}

Look get_crystal(vec3 tint, vec3 p, vec3 n, float edge) {
	Look look = get_gem(tint, p, n, 0.42);
	look.color = tint * mix(0.45, 1.0, cloud(p * 9.0));
	look.rough = 0.15;
	look.glow += (tint * 0.8 + 0.10) * edge * 0.35;
	return look;
}
