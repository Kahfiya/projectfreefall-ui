shader_type canvas_item;
uniform float intensity : hint_range(0.0,1.0) = 0.6;
uniform vec3 vignette_color : source_color = vec3(0.10, 0.07, 0.04);
void fragment() {
	vec2 uv = UV - 0.5;
	float v = 1.0 - smoothstep(0.3, 0.85, length(uv) * (1.0 + intensity));
	COLOR = vec4(vignette_color, 1.0 - v);
}
