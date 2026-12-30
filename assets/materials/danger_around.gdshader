shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
stencil_mode read, compare_not_equal, 1;

#include "danger_look.gdshaderinc"
#include "danger_lift.gdshaderinc"
