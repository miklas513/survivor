shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"
#include "../book.gdshaderinc"
#include "../flame.gdshaderinc"

const vec3 FRAME = vec3(0.0, 0.0, 0.90);
const float FALLOFF = 0.0;
const float LEATHER = 1.0;
const float PAGES = 2.0;
const float BRASS = 3.0;
const float FLAME = 4.0;

vec3 to_book(vec3 p) {
	return turn_x(turn_y(turn_z(p - vec3(0.05, 0.0, 0.0), 0.10), -0.52), 0.14);
}

float get_emblem(vec3 b) {
	vec3 f = vec3(b.x, b.y, (b.z - 0.20) * 1.4);
	float d = get_tongue(f, vec3(0.0, -0.18, 0.0), vec3(-0.22, 0.12, 0.0), vec3(0.05, 0.46, 0.0), 0.20);
	d = min(d, get_tongue(f, vec3(0.10, -0.18, 0.0), vec3(0.34, 0.02, 0.0), vec3(0.22, 0.24, 0.0), 0.13));
	return min(d, get_tongue(f, vec3(-0.10, -0.18, 0.0), vec3(-0.34, 0.0, 0.0), vec3(-0.25, 0.20, 0.0), 0.13)) * 0.7;
}

vec2 map(vec3 p) {
	vec3 b = to_book(p);
	vec2 found = vec2(get_book_cover(b), LEATHER);
	found = nearer(found, vec2(get_book_pages(b), PAGES));
	found = nearer(found, vec2(min(get_book_corners(b), get_book_frame(b)), BRASS));
	return nearer(found, vec2(get_emblem(b), FLAME));
}

float relief(vec3 p, float part) {
	if (part == PAGES) {
		return sin(to_book(p).z * 170.0 + cloud(p * 6.0) * 5.0) * 0.004;
	}
	if (part == FLAME) {
		return 0.0;
	}
	return part == BRASS ? get_metal_relief(p) : get_leather_relief(p) * 1.5;
}

Look paint(vec3 p, vec3 n, float part, float edge) {
	vec3 b = to_book(p);
	if (part == PAGES) {
		return matte(vec3(0.50, 0.38, 0.22) * mix(0.5, 1.2, cloud(p * 8.0)), 0.8);
	}
	if (part == BRASS) {
		return aged_metal(vec3(0.72, 0.46, 0.17), p, edge);
	}
	if (part == FLAME) {
		Look look = matte(vec3(0.0), 1.0);
		look.glow = get_fire(clamp(0.92 - (b.y + 0.24) * 1.05 - abs(b.x) * 0.9 + 0.25 * cloud(p * 9.0), 0.0, 1.0));
		return look;
	}
	Look look = aged_leather(vec3(0.30, 0.022, 0.022), p, edge);
	look.glow = vec3(0.42, 0.07, 0.006) * exp(-max(get_emblem(b), 0.0) * 13.0);
	return look;
}

#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
