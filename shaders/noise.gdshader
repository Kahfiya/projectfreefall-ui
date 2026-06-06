shader_type canvas_item;
uniform float waktu_aktif;
uniform float intensity : hint_range(0.0,1.0) = 0.12;
float acak_nilai(vec2 co) { return fract(sin(dot(co, vec2(12.9898,78.233))) * 43758.5453); }
void fragment() {
	float n = acak_nilai(UV + waktu_aktif * 0.05);
	COLOR = vec4(vec3(n), intensity);
}
