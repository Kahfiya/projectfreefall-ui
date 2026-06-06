shader_type canvas_item;

// Shader untuk soft glow di belakang logo - Wisnu
uniform vec4 warna_glow : source_color = vec4(2.8, 0.35, 0.35, 0.45);
uniform float kekuatan_glow : hint_range(0.1, 5.0) = 1.5;

void fragment() {
	// Buat koordinat UV relatif ke tengah, trus dipipihin vertikal biar bentuknya elips lebar
	vec2 uv_tengah = (UV - vec2(0.5, 0.5)) * vec2(1.0, 2.5);
	float jarak = length(uv_tengah);
	
	// Efek fade-out halus radial
	float alpha = clamp(1.0 - pow(jarak * 2.0, kekuatan_glow), 0.0, 1.0);
	
	COLOR = vec4(warna_glow.rgb, alpha * warna_glow.a);
}
