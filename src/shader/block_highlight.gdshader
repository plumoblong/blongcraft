shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, diffuse_lambert, specular_disabled, unshaded;

uniform float min_alpha : hint_range(0.0, 1.0) = 0.0;
uniform float max_alpha : hint_range(0.0, 1.0) = 1.0;
uniform float speed     : hint_range(0.0, 10.0) = 1.0;

void fragment() {
	float t = (sin(TIME * speed) * 0.5 + 0.5); // 0.0 - 1.0
	ALBEDO = vec3(1.0);
	ALPHA  = mix(min_alpha, max_alpha, t);
}