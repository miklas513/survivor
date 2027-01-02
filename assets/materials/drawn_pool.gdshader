shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

uniform sampler2D picture : source_color, repeat_disable, filter_linear_mipmap;
uniform ivec2 cells = ivec2(1, 1);
uniform int frames = 1;
uniform float speed = 0.0;
uniform sampler2D fish : source_color, repeat_disable, filter_linear_mipmap;
uniform int fish_count = 0;
uniform float meters = 10.4;
uniform vec2 fish_size = vec2(1.7, 0.85);

const int FISH_FRAMES = 4;

varying flat float offset;

vec2 get_cell_uv(vec2 inside, int frame, ivec2 grid) {
	vec2 cell = clamp(inside, 0.004, 0.996);
	return (vec2(float(frame % grid.x), float(frame / grid.x)) + cell) / vec2(grid);
}

float get_fish(vec2 spot, int index, float time) {
	float number = float(index);
	float side = index % 2 == 0 ? 1.0 : -1.0;
	float turn = (time * (0.32 + number * 0.05) + number * 2.3) * side;
	float reach = 1.5 + number * 0.95;
	vec2 middle = vec2(sin(number * 4.1 + offset), cos(number * 2.7 + offset)) * 0.6;
	vec2 away = vec2(cos(turn), sin(turn));
	vec2 ahead = vec2(-away.y, away.x) * side;
	vec2 from_fish = spot - middle - away * reach;
	vec2 inside = vec2(dot(from_fish, ahead), dot(from_fish, vec2(-ahead.y, ahead.x))) / fish_size + 0.5;
	if (any(lessThan(inside, vec2(0.0))) || any(greaterThan(inside, vec2(1.0)))) {
		return 0.0;
	}
	int frame = int(mod(time * 5.0 + number, float(FISH_FRAMES)));
	return textureLod(fish, get_cell_uv(inside, frame, ivec2(FISH_FRAMES, 1)), 0.0).a;
}

void vertex() {
	offset = MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.71;
}

void fragment() {
	int frame = int(fract(TIME * speed / float(frames) + offset) * float(frames));
	vec2 grid = 1.0 / vec2(cells);
	vec4 look = textureGrad(picture, get_cell_uv(UV, frame, cells), dFdx(UV) * grid, dFdy(UV) * grid);
	float shade = 0.0;
	for (int index = 0; index < fish_count; index++) {
		shade = max(shade, get_fish((UV - 0.5) * meters, index, TIME + offset));
	}
	ALBEDO = mix(look.rgb, vec3(0.03, 0.13, 0.28), shade * 0.42);
	ALPHA = look.a;
}
