shader_type canvas_item;
uniform sampler2D tek_layar : hint_screen_texture, repeat_disable, filter_nearest;
uniform float aberasi_jarak : hint_range(0.0, 10.0) = 0.0;
uniform vec2 arah_vektor = vec2(1.0, 0.0);
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 offset = arah_vektor * aberasi_jarak * 0.001;
	float r = texture(tek_layar, uv - offset).r;
	float g = texture(tek_layar, uv).g;
	float b = texture(tek_layar, uv + offset).b;
	COLOR = vec4(r, g, b, 1.0);
}
