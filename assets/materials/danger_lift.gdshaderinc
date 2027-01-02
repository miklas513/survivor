uniform float lift = 0.45;

void vertex() {
	inside = VERTEX.xz / half_size;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	reach = get_reach(MODEL_MATRIX);
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 lifted = PROJECTION_MATRIX * vec4(view.xyz - normalize(view.xyz) * lift, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	POSITION.z = lifted.z / lifted.w * POSITION.w;
}

void fragment() {
	vec4 danger = get_danger();
	ALBEDO = danger.rgb;
	ALPHA = danger.a;
}
