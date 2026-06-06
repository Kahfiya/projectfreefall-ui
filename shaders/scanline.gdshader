shader_type canvas_item;
uniform float intensity : hint_range(0.0,1.0) = 0.08;
uniform float waktu_aktif;
void fragment() {
	float line = mod(FRAGCOORD.y + waktu_aktif * 20.0, 4.0);
	float scan = step(3.0, line) * intensity;
	COLOR = vec4(vec3(0.0), scan);
}
