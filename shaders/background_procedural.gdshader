shader_type canvas_item;
uniform float waktu_aktif;
uniform vec2 res_layar = vec2(1920.0, 1080.0);
uniform vec2 arah_mouse = vec2(0.0);
uniform float kadar_debu : hint_range(0.0,1.0) = 0.15;
uniform float kadar_vig : hint_range(0.0,1.0) = 0.6;
uniform float kadar_bocor : hint_range(0.0,1.0) = 0.35;

vec3 atur_warna(vec3 col) {
	col = pow(max(col, vec3(0.0)), vec3(1.05, 1.0, 0.95));
	col.r += 0.08; col.g += 0.03; col.b -= 0.05;
	return clamp(col, 0.0, 1.0);
}
float buat_vignette(vec2 uv, float intensity) {
	vec2 d = uv - 0.5;
	return 1.0 - smoothstep(0.3, 0.9, length(d) * (1.0 + intensity));
}
float acak_nilai(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898,78.233))) * 43758.5453);
}
void fragment() {
	vec2 screen_uv = UV;
	vec2 mouse_uv = arah_mouse / res_layar;
	vec4 col = texture(TEXTURE, UV);
	col.rgb = atur_warna(col.rgb);
	float vig = buat_vignette(screen_uv, kadar_vig);
	col.rgb = mix(vec3(0.10, 0.07, 0.04), col.rgb, vig);
	float leak_d = distance(screen_uv, mouse_uv);
	float leak = smoothstep(0.4, 0.0, leak_d) * kadar_bocor;
	col.rgb += vec3(0.725,0.11,0.11) * leak * 0.4;
	float noise = acak_nilai(screen_uv + waktu_aktif * 0.1) * 0.04;
	col.rgb += noise;
	for (int i = 0; i < 4; i++) {
		float fi = float(i);
		vec2 duv = screen_uv * 3.0;
		duv.x += sin(waktu_aktif * 0.2 + fi) * 0.3;
		duv.y -= waktu_aktif * 0.08 * (0.5 + acak_nilai(vec2(fi, 0.0)));
		float d2 = acak_nilai(floor(duv * 80.0 + fi * 100.0));
		if (d2 > 0.95) col.rgb += vec3(0.77,0.64,0.35) * 0.4 * kadar_debu;
	}
	COLOR = col;
}
