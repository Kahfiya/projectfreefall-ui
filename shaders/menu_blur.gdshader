shader_type canvas_item;
uniform sampler2D tek_layar : hint_screen_texture, repeat_disable, filter_linear;
uniform float kadar_blur : hint_range(0.0, 5.0) = 2.0;
void fragment() {
	COLOR = textureLod(tek_layar, SCREEN_UV, kadar_blur);
	COLOR.rgb *= 0.7;
}
