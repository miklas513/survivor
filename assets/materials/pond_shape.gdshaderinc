uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float water_size = 0.0;
uniform float water_reach = 0.07;

const float DRY = -9.0;
const float BEND_SIZE = 71.0;
const float BEND_WIDTH = 16.0;

float get_noise(vec2 spot) {
	return textureLod(noise, spot, 0.0).r - 0.5;
}

float get_pond_depth(vec2 spot) {
	if (water_size <= 0.0) {
		return DRY;
	}
	vec2 bend = vec2(get_noise(spot / BEND_SIZE + 0.13), get_noise(spot.yx / BEND_SIZE + 0.57));
	vec2 wide = (spot + bend * BEND_WIDTH) / water_size;
	float channel = abs(get_noise(wide));
	float pool = get_noise(wide.yx * 1.3 + 0.41);
	return 1.0 + (pool * 0.34 - channel) / water_reach;
}
