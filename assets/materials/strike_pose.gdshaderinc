const int STRIKE_PARTS = 8;
const int STRIKE_KINDS = 3;

instance uniform float strike = 0.0;
instance uniform int strike_kind = 0;

uniform vec2 strike_height = vec2(1.0, 3.2);
uniform float strike_sway = 0.0;
uniform vec3 part_joints[8];
uniform vec3 part_wind_ups[24];
uniform vec3 part_blows[24];
uniform vec4 body_wind_ups[3];
uniform vec4 body_blows[3];

mat3 around_up_axis(float angle) {
	return mat3(vec3(cos(angle), 0.0, -sin(angle)), vec3(0.0, 1.0, 0.0), vec3(sin(angle), 0.0, cos(angle)));
}

mat3 take_strike_pose(inout vec3 spot, vec4 inner_parts, vec4 outer_parts) {
	mat3 turn = mat3(1.0);
	float amount = abs(strike);
	if (amount < 0.001) {
		return turn;
	}
	float height = spot.y;
	float held = 0.0;
	for (int part = 0; part < STRIKE_PARTS; part++) {
		float share = part < 4 ? inner_parts[part] : outer_parts[part - 4];
		if (share < 0.002) {
			continue;
		}
		int index = strike_kind * STRIKE_PARTS + part;
		vec3 angles = (strike < 0.0 ? part_wind_ups[index] : part_blows[index]) * amount * share;
		mat3 swing = around_up_axis(angles.y) * around_front_axis(angles.z) * around_side_axis(angles.x);
		spot = swing * (spot - part_joints[part]) + part_joints[part];
		turn = swing * turn;
		held = max(held, share);
	}
	vec4 body = (strike < 0.0 ? body_wind_ups[strike_kind] : body_blows[strike_kind]) * amount;
	float reach = max(smoothstep(strike_height.x, strike_height.y, height), held);
	float sway = 1.0 + strike_sway * sin(spot.x * 4.0 + 1.0);
	mat3 lean = around_up_axis(body.y * reach) * around_side_axis(body.x * reach * sway);
	vec3 waist = vec3(0.0, strike_height.x, 0.0);
	spot = lean * (spot - waist) + waist;
	spot.yz += body.zw * max(smoothstep(0.0, strike_height.x, height), held);
	return lean * turn;
}
