shader_type canvas_item;
render_mode blend_disabled;

#include "../shapes.gdshaderinc"

const vec3 FRAME = vec3(-0.02, 0.10, 0.72);
const float FALLOFF = 0.45;
const float TURN = 0.60;
const float SNOUT_WIDTH = 1.0;
const float EAR_LENGTH = 0.36;
const float EAR_TIPS = 0.0;
const float MASK = 0.8;
const float BROW_PATCH = 0.8;
const bool HAS_SCARF = true;
const vec3 DARK_COAT = vec3(0.040, 0.041, 0.050);
const vec3 LIGHT_COAT = vec3(0.28, 0.275, 0.29);
const vec3 DARK_BIB = vec3(0.22, 0.195, 0.17);
const vec3 LIGHT_BIB = vec3(0.85, 0.79, 0.70);

#include "../canine.gdshaderinc"
#include "../light.gdshaderinc"

void fragment() {
	COLOR = render(UV);
}
