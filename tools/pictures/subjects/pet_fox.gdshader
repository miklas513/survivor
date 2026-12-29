shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(0.02, 0.13, 0.72);
const float FALLOFF = 0.45;
const float TURN = 0.42;
const float SNOUT_WIDTH = 0.80;
const float EAR_LENGTH = 0.44;
const float EAR_TIPS = 1.0;
const float MASK = 0.25;
const float BROW_PATCH = 0.0;
const bool HAS_SCARF = false;
const vec3 DARK_COAT = vec3(0.16, 0.035, 0.008);
const vec3 LIGHT_COAT = vec3(0.66, 0.20, 0.035);
const vec3 DARK_BIB = vec3(0.28, 0.23, 0.19);
const vec3 LIGHT_BIB = vec3(0.90, 0.84, 0.75);

#include "../canine.gdshaderinc"
#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
