const vec3 FLASH_COLOR = vec3(0.95, 0.24, 0.12);
const float FLASH_COVER = 0.78;

vec3 cover_with_flash(vec3 color, float flash) {
	return mix(color, FLASH_COLOR + color * 0.35, flash * FLASH_COVER);
}
