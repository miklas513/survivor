uniform vec3 accent : source_color = vec3(0.21, 0.88, 1.0);

const vec3 INK = vec3(0.011, 0.014, 0.051);
const vec3 SHADE = vec3(0.34, 0.30, 0.62);

vec3 get_painted(vec3 key, vec3 body) {
	float rest = clamp(1.0 - key.r - key.g - key.b, 0.0, 1.0);
	return body * key.r + accent * key.g + INK * key.b + body * SHADE * rest;
}
